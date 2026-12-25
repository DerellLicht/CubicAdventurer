// Claude: session groups (CA-114), Sessions > Manage Open Sessions as a Group.
//
// Each window is a separate process. When one of them is closed in this mode, it
// takes the lead: it checks that no other window is busy, has every window write
// its own record (session name, tabs, position) to a small file, joins those into
// sessiongroup.xml, and then closes the other windows one at a time, so they
// never write the settings files together. At the next start the first window
// starts all the others at once (starting only reads those files), and the last
// one to come up puts the windows back in their stacking order.

unit CE_SessionGroup;

interface

uses
  Windows, Messages, SysUtils, Classes, Forms;

// true when this copy was started by another one, to restore a record
function GroupMemberStart: Boolean;
// true when the setting is on and can be used
function GroupModeActive: Boolean;
// File > Close This Window Only: closes this window and leaves the others open
procedure GroupCloseThisWindow;
// Called from the main form's CloseQuery. False: this window must stay open.
function GroupBeforeClose: Boolean;
// the close was cancelled after GroupBeforeClose had allowed it
procedure GroupCloseCancelled;
// handles the messages the windows send each other; true if Msg was one of them
function GroupHandleMessage(var Msg: TMessage): Boolean;
// this window's theme changed: tell the other open windows
procedure GroupThemeChanged;
// Start-up: decides whether this window restores a record of the saved group
procedure GroupStartUp;
function GroupRestoring: Boolean;
// sets the window position saved in the record
procedure GroupRestorePosition(AHideForm: Boolean);
// opens the record's tabs; false if there is nothing to open
function GroupRestoreTabs: Boolean;
// in the first window: starts the windows for all the other records
procedure GroupStartOtherWindows;
// this window has finished starting; the last one restores the stacking order
procedure GroupWindowUp;

implementation

uses
  // fcl-xml
  DOM, XMLRead, XMLWrite, WideSupport,
  // CE units
  Main, CE_Sessions, CE_Utils, CE_WideCompat, CE_LanguageEngine, dCE_Actions,
  fCE_PoEditor, ShellAPI, Controls, ExtCtrls,
  // theme sharing
  SpTBXSkins, EasyListview, VirtualTrees.BaseTree;

const
  GroupFileName = 'sessiongroup.xml';
  GroupSwitch = '/group:';
  // window property: this window is on its way out
  ClosingPropName = 'CubicAdventurer.Closing';
  // window property: restored and up; the value is its record number plus 1
  RestoredPropName = 'CubicAdventurer.Restored';
  // wParam of the group message
  gcCheck = 1;   // can this window be closed?
  gcRecord = 2;  // write your record file
  gcSaved = 3;   // the group has been saved (Windows is shutting down)
  gcClose = 4;   // close, without saving the group again
  gcRaise = 5;   // bring the window in lParam to the front
  // replies to gcCheck and gcRecord
  grOk = 1;
  grBusy = 2;
  ReplyTimeout = 5000;

type
  TWindowArray = array of HWND;

var
  fGroupMessage: UINT = 0;
  fLeading: Boolean = false;      // this window has saved the group and is closing
  fFollowing: Boolean = false;    // another window told this one to close
  fClosingAlone: Boolean = false; // only this window is to close
  fSavedElsewhere: Boolean = false;
  fMutex: THandle = 0;
  fRestoreDoc: TXMLDocument = nil;
  fRestoreNode: TDOMElement = nil;
  fRestoreIndex: Integer = -1;
  fRestoreCount: Integer = 0;

function GroupModeActive: Boolean;
begin
  Result:= assigned(MainForm) and not ReadOnlySettings and MultipleWindowsAllowed
      and GlobalSessions.GroupMode;
end;

// the file one window writes its record to
function RecordFileName(AWnd: HWND): WideString;
begin
  Result:= SettingsDirPath + 'sessiongroup-' + IntToHex(Int64(AWnd), 8) + '.tmp';
end;

procedure SetClosingMark(AClosing: Boolean);
begin
  if AClosing then
  begin
    SetProp(MainForm.Handle, ClosingPropName, THandle(1));
  end
  else
  begin
    RemoveProp(MainForm.Handle, ClosingPropName);
  end;
end;

// EnumWindows callback: collect the windows of the group, topmost first. This
// window is included; windows already on their way out are not.
function EnumGroupProc(Wnd: HWND; Param: LPARAM): BOOL; stdcall;
var
  list: ^TWindowArray;
begin
  list:= Pointer(Param);
  if ((Wnd = MainForm.Handle) or IsOtherCopyWindow(Wnd)) and
     (GetProp(Wnd, ClosingPropName) = 0) then
  begin
    SetLength(list^, Length(list^) + 1);
    list^[High(list^)]:= Wnd;
  end;
  Result:= true;
end;

function GetGroupWindows: TWindowArray;
begin
  SetLength(Result, 0);
  EnumWindows(@EnumGroupProc, LPARAM(@Result));
end;

// Sends a group message to another window and returns its reply, or 0 if it did
// not answer in time.
function AskWindow(AWnd: HWND; ACommand: Integer; AParam: LPARAM = 0): Integer;
var
  reply: DWORD_PTR;
begin
  reply:= 0;
  if SendMessageTimeout(AWnd, fGroupMessage, ACommand, AParam,
      SMTO_ABORTIFHUNG or SMTO_NORMAL, ReplyTimeout, @reply) = 0 then
  begin
    Result:= 0;
  end
  else
  begin
    Result:= Integer(reply);
  end;
end;

// True when this window should not be closed from outside: still starting, a
// dialog or file operation open, or unsaved changes in the Language Editor.
function ThisWindowBusy: Boolean;
var
  i: Integer;
begin
  // (an open modal dialog disables the main window)
  Result:= not MainForm.IsReady or not IsWindowEnabled(MainForm.Handle) or (FindDialogWindow <> 0);
  for i:= 0 to Screen.FormCount - 1 do
  begin
    if (Screen.Forms[i] is TCEPoEditorForm) and TCEPoEditorForm(Screen.Forms[i]).PoEditor.IsChanged then
    begin
      Result:= true;
    end;
  end;
end;

// Writes an XML document whose root is already built
procedure SaveXml(ADoc: TXMLDocument; const APath: WideString);
var
  stream: TStream;
begin
  stream:= TWideFileStream.Create(APath, fmCreate);
  try
    WriteXML(ADoc.DocumentElement, stream);
  finally
    stream.Free;
  end;
end;

// Writes this window's record: session name, tabs as they are now, and the
// position and size. Returns false if the file could not be written.
function WriteOwnRecord: Boolean;
var
  doc: TXMLDocument;
  root: TDOMElement;
  placement: TWindowPlacement;
  showCmd: Integer;
begin
  Result:= false;
  try
    doc:= TXMLDocument.Create;
    try
      root:= doc.CreateElement('Window');
      doc.AppendChild(root);
      if not GlobalSessions.PlainTabSetActive then
      begin
        root.AttribStrings['session']:= GlobalSessions.ActiveSession.Name;
      end;
      placement.Length:= SizeOf(TWindowPlacement);
      if GetWindowPlacement(MainForm.Handle, @placement) then
      begin
        // a minimized (or tray) window comes back normal or maximized
        showCmd:= SW_SHOWNORMAL;
        if (placement.showCmd = SW_SHOWMAXIMIZED) or
           (IsIconic(MainForm.Handle) and (placement.flags and WPF_RESTORETOMAXIMIZED <> 0)) then
        begin
          showCmd:= SW_SHOWMAXIMIZED;
        end;
        root.AttribStrings['left']:= IntToStr(placement.rcNormalPosition.Left);
        root.AttribStrings['top']:= IntToStr(placement.rcNormalPosition.Top);
        root.AttribStrings['width']:= IntToStr(placement.rcNormalPosition.Right - placement.rcNormalPosition.Left);
        root.AttribStrings['height']:= IntToStr(placement.rcNormalPosition.Bottom - placement.rcNormalPosition.Top);
        root.AttribStrings['showcmd']:= IntToStr(showCmd);
      end;
      root.AppendChild(GlobalSessions.CreateGroupTabs(doc));
      SaveXml(doc, RecordFileName(MainForm.Handle));
      Result:= true;
    finally
      doc.Free;
    end;
  except
    on E: Exception do
    begin
      OutputDebugString(PChar('CA group: cannot write window record: ' + E.Message));
    end;
  end;
end;

// Joins the record files into sessiongroup.xml. AWindows is topmost first; the
// file lists the bottom window first, so that the top one is restored last and
// ends up on top again. The old file is replaced only when the new one is complete.
function SaveGroupFile(const AWindows: TWindowArray): Boolean;
var
  doc, part: TXMLDocument;
  root: TDOMElement;
  i: Integer;
  path, newPath: WideString;
begin
  Result:= false;
  try
    doc:= TXMLDocument.Create;
    try
      root:= doc.CreateElement('SessionGroup');
      doc.AppendChild(root);
      for i:= High(AWindows) downto 0 do
      begin
        part:= nil;
        try
          ReadXMLFile(part, RecordFileName(AWindows[i]));
          // ImportNode is not implemented in fcl-xml
          root.AppendChild(part.DocumentElement.CloneNode(true, doc));
        finally
          part.Free;
        end;
      end;
      path:= SettingsDirPath + GroupFileName;
      newPath:= path + '.new';
      SaveXml(doc, newPath);
      Result:= MoveFileExW(PWideChar(newPath), PWideChar(path), MOVEFILE_REPLACE_EXISTING);
    finally
      doc.Free;
    end;
  except
    on E: Exception do
    begin
      OutputDebugString(PChar('CA group: cannot save the group: ' + E.Message));
    end;
  end;
end;

procedure DeleteRecordFiles(const AWindows: TWindowArray);
var
  i: Integer;
begin
  for i:= 0 to High(AWindows) do
  begin
    DeleteFileW(PWideChar(RecordFileName(AWindows[i])));
  end;
end;

// Only one window at a time may save the group (the taskbar's "Close all
// windows" closes them all at once). The name includes the program's path, so
// two installed copies do not block each other.
function TakeLead: Boolean;
var
  name: string;
  waitResult: DWORD;
begin
  if fMutex = 0 then
  begin
    name:= 'CubicAdventurer.GroupClose.' +
        StringReplace(AnsiLowerCase(ParamStr(0)), '\', '/', [rfReplaceAll]);
    fMutex:= CreateMutex(nil, false, PChar(Copy(name, 1, MAX_PATH - 1)));
  end;
  waitResult:= WaitForSingleObject(fMutex, 0);
  Result:= (waitResult = WAIT_OBJECT_0) or (waitResult = WAIT_ABANDONED);
end;

procedure DropLead;
begin
  if fMutex <> 0 then
  begin
    ReleaseMutex(fMutex);
  end;
end;

// Waits until AWnd is gone, or ATimeout milliseconds have passed. A window that
// is closing may send a message to this one and wait for the reply (when focus
// moves between windows, for one), so sent messages must still be answered here;
// a plain Sleep stalls both. Clicks, keys and posted messages stay in the queue.
procedure WaitForWindowGone(AWnd: HWND; ATimeout: Cardinal);
const
  // PM_QS_SENDMESSAGE: handle sent messages only
  SentOnly = QS_SENDMESSAGE shl 16;
var
  start: Cardinal;
  noHandle: THandle;
  msg: TMsg;
begin
  noHandle:= 0;
  start:= GetTickCount;
  while IsWindow(AWnd) and (GetTickCount - start < ATimeout) do
  begin
    // wakes early when a message is sent to this window
    MsgWaitForMultipleObjects(0, noHandle, false, 50, QS_SENDMESSAGE);
    // this call delivers the waiting sent messages
    PeekMessage(msg, 0, 0, 0, PM_NOREMOVE or SentOnly);
  end;
end;

// Closes the other windows one after another, waiting up to 10 seconds for each,
// so that no two of them write the settings files at the same moment.
procedure CloseMembers(const AWindows: TWindowArray);
var
  i: Integer;
begin
  for i:= High(AWindows) downto 0 do
  begin
    if AWindows[i] <> MainForm.Handle then
    begin
      PostMessage(AWindows[i], fGroupMessage, gcClose, 0);
      WaitForWindowGone(AWindows[i], 10000);
    end;
  end;
end;

procedure ShowBusyMessage(ABusyWindow: HWND);
begin
  if ABusyWindow <> MainForm.Handle then
  begin
    SetForegroundWindow(ABusyWindow);
  end;
  WideMessageBox(MainForm.Handle, _('Session group'),
      _('Another window is busy, so no window was closed. Finish what it is doing, then close again.'),
      MB_ICONINFORMATION or MB_OK);
end;

// The window closed this way is not saved in a group, so it drops out when the
// others are closed later. The only window left closes the normal way, which
// saves it as the group.
procedure GroupCloseThisWindow;
begin
  fClosingAlone:= Length(GetGroupWindows) > 1;
  MainForm.Close;
end;

// See the interface. When Windows is shutting down, it closes each window
// itself: the first one asked saves the group, nothing is ever refused, and the
// others are told not to save a smaller group.
function GroupBeforeClose: Boolean;
var
  windowList: TWindowArray;
  i: Integer;
  shuttingDown: Boolean;
begin
  Result:= true;
  if fFollowing or fLeading or fClosingAlone then
  begin
    SetClosingMark(true);
    Exit;
  end;
  // another window may have switched the mode on or off
  GlobalSessions.SyncFromDisk;
  if not GroupModeActive then
  begin
    Exit;
  end;
  shuttingDown:= GetSystemMetrics(SM_SHUTTINGDOWN) <> 0;
  if shuttingDown and fSavedElsewhere then
  begin
    Exit;
  end;
  if not TakeLead then
  begin
    // another window is saving the group and will tell this one to close
    Result:= shuttingDown;
    Exit;
  end;

  windowList:= GetGroupWindows;
  if not shuttingDown then
  begin
    for i:= 0 to High(windowList) do
    begin
      if (windowList[i] <> MainForm.Handle) and (AskWindow(windowList[i], gcCheck) <> grOk) then
      begin
        ShowBusyMessage(windowList[i]);
        DropLead;
        Result:= false;
        Exit;
      end;
    end;
  end;

  for i:= 0 to High(windowList) do
  begin
    if windowList[i] = MainForm.Handle then
    begin
      Result:= WriteOwnRecord;
    end
    else
    begin
      Result:= AskWindow(windowList[i], gcRecord) = grOk;
    end;
    if not Result then
    begin
      Break;
    end;
  end;
  if Result then
  begin
    Result:= SaveGroupFile(windowList);
  end;
  DeleteRecordFiles(windowList);

  if not Result then
  begin
    DropLead;
    if shuttingDown then
    begin
      Result:= true;
    end
    else
    begin
      WideMessageBox(MainForm.Handle, _('Session group'),
          _('The session group could not be saved, so no window was closed.'),
          MB_ICONERROR or MB_OK);
    end;
    Exit;
  end;

  fLeading:= true;
  SetClosingMark(true);
  if shuttingDown then
  begin
    for i:= 0 to High(windowList) do
    begin
      if windowList[i] <> MainForm.Handle then
      begin
        AskWindow(windowList[i], gcSaved);
      end;
    end;
  end
  else
  begin
    CloseMembers(windowList);
  end;
end;

procedure GroupCloseCancelled;
begin
  if fLeading then
  begin
    DropLead;
  end;
  fLeading:= false;
  fFollowing:= false;
  fClosingAlone:= false;
  SetClosingMark(false);
end;

// Claude: keeping the theme the same in all open windows. Each window is its own
// process and they share one settings file, so without this the theme found at the
// next start is that of whichever window saved last.
type
  // EditManager is protected in TCustomEasyListview; this gives access to it
  TEasyListviewAccess = class(TCustomEasyListview);

  TThemeShare = class
    class procedure SendTick(Sender: TObject);
    class procedure ApplyTick(Sender: TObject);
  end;

const
  // marks our WM_COPYDATA messages
  ThemeDataId = $43415448;

var
  fSendTimer: TTimer = nil;
  fApplyTimer: TTimer = nil;
  fThemeText: string = '';        // received: name, line feed, skin file
  fApplyingTheme: Boolean = false;

// true while a name is being edited in a list or tree inside AControl
function HasOpenEditor(AControl: TWinControl): Boolean;
var
  i: Integer;
  child: TControl;
begin
  Result:= false;
  for i:= 0 to AControl.ControlCount - 1 do
  begin
    child:= AControl.Controls[i];
    if ((child is TCustomEasyListview) and TEasyListviewAccess(child).EditManager.Editing) or
        ((child is TBaseVirtualTree) and TBaseVirtualTree(child).IsEditing) or
        ((child is TWinControl) and HasOpenEditor(TWinControl(child))) then
    begin
      Result:= true;
      Break;
    end;
  end;
end;

// true when a new theme has to wait: see ThisWindowBusy, plus a name being
// edited or the mouse in use (dragging, or a menu open)
function ThemeMustWait: Boolean;
var
  i: Integer;
begin
  Result:= ThisWindowBusy or (GetCapture <> 0);
  i:= 0;
  while (not Result) and (i < Screen.FormCount) do
  begin
    Result:= HasOpenEditor(Screen.Forms[i]);
    Inc(i);
  end;
end;

function NewTimer(AInterval: Integer; AOnTimer: TNotifyEvent): TTimer;
begin
  Result:= TTimer.Create(MainForm);
  Result.Enabled:= false;
  Result.Interval:= AInterval;
  Result.OnTimer:= AOnTimer;
end;

// Called on every theme change in this window. The sending is left to a timer, so
// that several changes in a row (reloading a theme file) are sent once.
procedure GroupThemeChanged;
begin
  if fApplyingTheme or (not assigned(MainForm)) or (not MainForm.IsReady) then
  begin
    Exit;
  end;
  // a choice made here is newer than one still waiting to be applied
  if assigned(fApplyTimer) then
  begin
    fApplyTimer.Enabled:= false;
  end;
  if not assigned(fSendTimer) then
  begin
    fSendTimer:= NewTimer(100, TThemeShare.SendTick);
  end;
  fSendTimer.Enabled:= false;
  fSendTimer.Enabled:= true;
end;

class procedure TThemeShare.SendTick(Sender: TObject);
var
  windows: TWindowArray;
  data: TCopyDataStruct;
  text: string;
  reply: DWORD_PTR;
  i: Integer;
begin
  fSendTimer.Enabled:= false;
  windows:= GetGroupWindows;
  if Length(windows) < 2 then
  begin
    Exit;
  end;
  text:= SkinManager.CurrentSkinName;
  text:= text + #10 + MainForm.GetSkinFileName(text);
  data.dwData:= ThemeDataId;
  data.cbData:= (Length(text) + 1) * SizeOf(Char);
  data.lpData:= PChar(text);
  for i:= 0 to High(windows) do
  begin
    if windows[i] <> MainForm.Handle then
    begin
      SendMessageTimeout(windows[i], WM_COPYDATA, WPARAM(MainForm.Handle),
          LPARAM(@data), SMTO_ABORTIFHUNG or SMTO_NORMAL, ReplyTimeout, @reply);
    end;
  end;
  // so that a window opened from now on starts with this theme
  MainForm.SaveSettingsNow;
end;

// a theme sent by another window: remember it, and apply it from a timer
function ReceiveTheme(var Msg: TMessage): Boolean;
var
  data: PCopyDataStruct;
begin
  Result:= false;
  if Msg.Msg <> WM_COPYDATA then
  begin
    Exit;
  end;
  data:= PCopyDataStruct(Msg.LParam);
  if (data.dwData <> ThemeDataId) or (data.cbData < SizeOf(Char)) then
  begin
    Exit;
  end;
  SetString(fThemeText, PChar(data.lpData), data.cbData div SizeOf(Char) - 1);
  if not assigned(fApplyTimer) then
  begin
    fApplyTimer:= NewTimer(250, TThemeShare.ApplyTick);
  end;
  fApplyTimer.Enabled:= true;
  Msg.Result:= 1;
  Result:= true;
end;

// tries again on each tick until this window is free
class procedure TThemeShare.ApplyTick(Sender: TObject);
var
  p: Integer;
begin
  if ThemeMustWait then
  begin
    Exit;
  end;
  fApplyTimer.Enabled:= false;
  p:= Pos(#10, fThemeText);
  if p = 0 then
  begin
    Exit;
  end;
  fApplyingTheme:= true;
  try
    MainForm.ApplySharedSkin(Copy(fThemeText, 1, p - 1), Copy(fThemeText, p + 1, MaxInt));
  finally
    fApplyingTheme:= false;
  end;
end;

function GroupHandleMessage(var Msg: TMessage): Boolean;
begin
  if ReceiveTheme(Msg) then
  begin
    Result:= true;
    Exit;
  end;
  Result:= (fGroupMessage <> 0) and (Msg.Msg = fGroupMessage);
  if not Result then
  begin
    Exit;
  end;
  Msg.Result:= grOk;
  case Msg.WParam of
    gcCheck: begin
      if ThisWindowBusy then
      begin
        Msg.Result:= grBusy;
      end;
    end;
    gcRecord: begin
      if not MainForm.IsReady or not WriteOwnRecord then
      begin
        Msg.Result:= grBusy;
      end;
    end;
    gcSaved: fSavedElsewhere:= true;
    // only the process in the foreground may move the focus to another window
    gcRaise: SetForegroundWindow(HWND(Msg.LParam));
    gcClose: begin
      fFollowing:= true;
      PostMessage(MainForm.Handle, WM_CLOSE, 0, 0);
    end;
  end;
end;

// Loads record AIndex of the saved group; leaves fRestoreNode nil if there is none
procedure LoadRecord(AIndex: Integer);
var
  node: TDOMNode;
  i: Integer;
begin
  if not FileExists(SettingsDirPath + GroupFileName) then
  begin
    Exit;
  end;
  try
    ReadXMLFile(fRestoreDoc, SettingsDirPath + GroupFileName);
    i:= 0;
    node:= fRestoreDoc.DocumentElement.FirstChild;
    while assigned(node) do
    begin
      if node.NodeName = 'Window' then
      begin
        if i = AIndex then
        begin
          fRestoreNode:= TDOMElement(node);
          fRestoreIndex:= AIndex;
        end;
        Inc(i);
      end;
      node:= node.NextSibling;
    end;
    fRestoreCount:= i;
  except
    on E: Exception do
    begin
      OutputDebugString(PChar('CA group: cannot read the saved group: ' + E.Message));
    end;
  end;
end;

function GroupMemberStart: Boolean;
begin
  Result:= (ParamCount = 1) and SameText(Copy(ParamStr(1), 1, Length(GroupSwitch)), GroupSwitch);
end;

// The group is restored by a start without parameters while no other window is
// open. "/group:<n>" is how that first window starts the others.
procedure GroupStartUp;
var
  index: Integer;
begin
  if not GroupModeActive then
  begin
    Exit;
  end;
  if (ParamCount = 0) and (Length(GetGroupWindows) <= 1) then
  begin
    LoadRecord(0);
  end
  else if GroupMemberStart then
  begin
    index:= StrToIntDef(Copy(ParamStr(1), Length(GroupSwitch) + 1, MaxInt), -1);
    if index > 0 then
    begin
      LoadRecord(index);
    end;
  end;
end;

function GroupRestoring: Boolean;
begin
  Result:= assigned(fRestoreNode);
end;

// A position that is completely off screen is moved into view by Windows
// (SetWindowPlacement, used by ApplyPositionInfo).
procedure GroupRestorePosition(AHideForm: Boolean);
begin
  with MainForm.Settings do
  begin
    Left:= StrToIntDef(fRestoreNode.AttribStrings['left'], Left);
    Top:= StrToIntDef(fRestoreNode.AttribStrings['top'], Top);
    Width:= StrToIntDef(fRestoreNode.AttribStrings['width'], Width);
    Height:= StrToIntDef(fRestoreNode.AttribStrings['height'], Height);
    ShowCmd:= StrToIntDef(fRestoreNode.AttribStrings['showcmd'], SW_SHOWNORMAL);
    ApplyPositionInfo(AHideForm, false);
  end;
end;

function GroupRestoreTabs: Boolean;
var
  node: TDOMNode;
begin
  Result:= false;
  node:= fRestoreNode.FirstChild;
  while assigned(node) do
  begin
    if node.NodeName = 'Tabs' then
    begin
      GlobalSessions.LoadGroupTabs(fRestoreNode.AttribStrings['session'], TDOMElement(node));
      Result:= MainForm.TabSet.TabCount > 0;
      Exit;
    end;
    node:= node.NextSibling;
  end;
end;

procedure GroupStartOtherWindows;
var
  i: Integer;
  args: string;
begin
  if fRestoreIndex <> 0 then
  begin
    Exit;
  end;
  for i:= 1 to fRestoreCount - 1 do
  begin
    args:= GroupSwitch + IntToStr(i);
    ShellExecute(0, 'open', PChar(ParamStr(0)), PChar(args),
        PChar(ExtractFilePath(ParamStr(0))), SW_SHOWNORMAL);
  end;
end;

// Puts the restored windows back in their saved stacking order, which is the
// record order (bottom first). Does nothing until all of them are up. The focus
// is moved to the top one only if one of the group's windows has it now.
procedure ArrangeRestoredWindows(ACount: Integer);
var
  windowList, ordered: TWindowArray;
  foreground, top: HWND;
  i, position: Integer;
  oursInFront: Boolean;
begin
  windowList:= GetGroupWindows;
  SetLength(ordered, ACount);
  for i:= 0 to High(windowList) do
  begin
    position:= Integer(NativeInt(GetProp(windowList[i], RestoredPropName)));
    if (position >= 1) and (position <= ACount) then
    begin
      ordered[position - 1]:= windowList[i];
    end;
  end;
  for i:= 0 to ACount - 1 do
  begin
    if ordered[i] = 0 then
    begin
      Exit;
    end;
  end;
  top:= ordered[ACount - 1];
  foreground:= GetForegroundWindow;
  oursInFront:= false;
  for i:= 0 to ACount - 1 do
  begin
    oursInFront:= oursInFront or (ordered[i] = foreground);
  end;
  if oursInFront and (foreground <> top) and IsWindowVisible(top) then
  begin
    AskWindow(foreground, gcRaise, LPARAM(top));
  end;
  // each window goes directly below the one saved above it
  for i:= ACount - 2 downto 0 do
  begin
    SetWindowPos(ordered[i], ordered[i + 1], 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
  end;
end;

procedure GroupWindowUp;
begin
  if fRestoreIndex >= 0 then
  begin
    SetProp(MainForm.Handle, RestoredPropName, THandle(fRestoreIndex + 1));
    ArrangeRestoredWindows(fRestoreCount);
  end;
  fRestoreIndex:= -1;
  fRestoreNode:= nil;
  FreeAndNil(fRestoreDoc);
end;

initialization
  fGroupMessage:= RegisterWindowMessage('CubicAdventurer.SessionGroup');

finalization
  FreeAndNil(fRestoreDoc);
  if fMutex <> 0 then
  begin
    CloseHandle(fMutex);
  end;

end.
