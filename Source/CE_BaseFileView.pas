//******************************************************************************
//  CubicExplorer                                                                             
//  Version: 0.90                                                                             
//                                                                                            
//  The contents of this file are subject to the Mozilla Public License                       
//  Version 1.1 (the "License"); you may not use this file except in                          
//  compliance with the License. You may obtain a copy of the License at                      
//  http://www.mozilla.org/MPL/                                                               
//                                                                                            
//  Software distributed under the License is distributed on an "AS IS"
//  basis, WITHOUT WARRANTY OF ANY KIND, either express or implied. See the
//  License for the specific language governing rights and limitations                        
//  under the License.                                                                        
//                                                                                            
//  The Original Code is CE_BaseFileView.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit CE_BaseFileView;

interface

uses
  // CE Units
  CE_VistaFuncs, CE_Utils,
  // Jvcl
  JvBalloonHint,
  // Easy Listview
  EasyListview,
  // VSTools
  MPCommonObjects, MPCommonUtilities, MPShellUtilities,
  VirtualExplorerEasyListview, VirtualResources,
  VirtualExplorerTree,  VirtualShellHistory,
  VirtualShellNewMenu, VirtualThumbnails, VirtualShellNotifier,
  // SpTBXLib
  SpTBXItem, SpTBXSkins, TB2Item,
  // Graphics32
  GR32, StdCtrls,
  // VT
  VirtualTrees, VirtualTrees.Types, VirtualTrees.BaseTree,
  // System Units
  Windows, Messages, SysUtils, Classes, Controls, ExtCtrls, Forms,
  Graphics, Menus, ShellAPI, Math, ShlObj, ActiveX, CommCtrl, System.Types;

type
  TNamespaceHack = class(TNamespace);

  TEasyEditManagerHack = class(TEasyEditManager);

  TCEStringEditor = class(TEasyStringEditor)
  protected
  public
    function SetEditorFocus: Boolean; override;
  end;

  TCEMemoEditor = class(TEasyMemoEditor)
  public
    function SetEditorFocus: Boolean; override;
  end;

  TCECustomFileView = class(TVirtualExplorerEasyListview, IShellBrowser, IOleWindow)
  private
    fCheckBoxSelection: Boolean;
    fCheckChanging: Boolean;
    fExtColumnIndex: Integer;
    FContextMenuItem: TEasyItem;
    fContextMenuShowing: Boolean;
    TmpScrollStep,TmpScrollSize, TmpScrollCountSize: Integer;
    ScrollDown: Boolean;
    ScrollAnimTimer: TTimer;
    fFullSizeColumn: Integer;
    fScrollSize: Integer;
    fScrollStep: Integer;
    fShowExtension: Boolean;
    fSmoothScroll: Boolean;
    fUsePNGAlpha: Boolean;
    fHintLinkPath: string;    // shortcut under the mouse (tooltip cache)
    fHintLinkTarget: string;  // its target path
    fDragPIDLs: array of PItemIDList; // Claude: items being dragged (CA-134)
    procedure SetFullSizeColumn(const Value: Integer);
    procedure SpSkinChange(var Message: TMessage); message WM_SPSKINCHANGE;
  protected
    fHideShortcutExtension: Boolean;
    function BrowseObject(pidl: PItemIDList; flags: UINT): HResult; stdcall;
    procedure CEColumnHeaderMenuItemClick(Sender: TObject);
    procedure CEColumnSettingCallback(Sender: TObject);
    procedure UseRealShortcutName(NS: TNamespace);
    procedure UpdateShortcutHint(const WindowPt: TPoint);
    procedure WMMouseMove(var Msg: TWMMouseMove); message WM_MOUSEMOVE;
    procedure HandleContextMenuAfterCmdCallback(Namespace: TNamespace; Verb:
        string; MenuItemID: Integer; Successful: Boolean);
    procedure HandleContextMenuCmdCallback(Namespace: TNamespace; Verb: string;
        MenuItemID: Integer; var Handled: Boolean);
    procedure HandleContextMenuShowCallback(Namespace: TNamespace; Menu: hMenu; var
        Allow: Boolean);
    function ContextSensitiveHelp(fEnterMode: BOOL): HResult; stdcall;
    procedure DoColumnContextMenu(HitInfo: TEasyHitInfoColumn; WindowPoint: TPoint;
        var Menu: TPopupMenu); override;
    procedure DoColumnCustomView(Column: TEasyColumn; var ViewClass:
        TEasyViewColumnClass); override;
    procedure DoColumnSizeChanging(Column: TEasyColumn; Size, NewSize: Integer; var
        Allow: Boolean); override;
    procedure DoColumnVisibilityChanged(Column: TEasyColumn); override;
    procedure DoCustomColumnAdd; override;
    procedure DoCustomColumnGetCaption(Column: TExplorerColumn; Item:
        TExplorerItem; var Caption: string); override;
    // TODO(revival): author's EasyListview patch (OnGroupCheckChanged) not in upstream; reapply, then restore.
    // procedure DoGroupCheckChanged(Group: TEasyGroup); override;
    procedure DoItemCheckChanged(Item: TEasyItem); override;
    function DoItemCompare(Column: TEasyColumn; Group: TEasyGroup; Item1:
        TEasyItem; Item2: TEasyItem): Integer; override;
    procedure DoItemContextMenu(HitInfo: TEasyHitInfoItem; WindowPoint: TPoint; var
        Menu: TPopupMenu; var Handled: Boolean); override;
    procedure DoGroupCustomView(Group: TEasyGroup; ViewStyle: TEasyListStyle;
        var View: TEasyViewGroupClass); override;
    procedure DoItemCustomView(Item: TEasyItem; ViewStyle: TEasyListStyle; var
        View: TEasyViewItemClass); override;
    procedure DoItemCreateEditor(Item: TEasyItem; var Editor: IEasyCellEditor);
        override;
    procedure DoItemEditBegin(Item: TEasyItem; var Column: Integer; var Allow:
        Boolean); override;
    procedure DoItemEdited(Item: TEasyItem; var NewValue: Variant; var Accept:
        Boolean); override;
    procedure DoItemGetCaption(Item: TEasyItem; Column: NativeInt; var ACaption:
        string); override;
    procedure DoItemGetEditCaption(Item: TEasyItem; Column: TEasyColumn; var
        Caption: string); override;
    procedure DoItemPaintText(Item: TEasyItem; Position: Integer; ACanvas:
        TCanvas); override;
    procedure DoItemSelectionsChanged; override;
    procedure DoItemSetCaption(Item: TEasyItem; Column: NativeInt; const Caption:
        string); override;
    procedure DoItemThumbnailDraw(Item: TEasyItem; ACanvas: TCanvas; ARect: TRect;
        AlphaBlender: TEasyAlphaBlender; var DoDefault: Boolean); override;
    procedure DoKeyAction(var CharCode: Word; var Shift: TShiftState; var
        DoDefault: Boolean); override;
    procedure DoClipboardCut(var MarkAsCut, Handled: Boolean); override;
    procedure DoOLEDragEnd(ADataObject: IDataObject; DragResult:
        TCommonOLEDragResult; ResultEffect: TCommonDropEffects; KeyStates:
        TCommonKeyStates); override;
    procedure FreeDragPIDLs;
    procedure DoOLEDragStart(ADataObject: IDataObject; var AvailableEffects:
        TCommonDropEffects; var AllowDrag: Boolean); override;
    procedure DoLetterSearch(ALetter: WideChar); virtual;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos:
        TPoint): Boolean; override;
    procedure DoPaintHeaderBkGnd(ACanvas: TCanvas; ARect: TRect; var Handled:
        Boolean); override;
    procedure DoScroll(DeltaX, DeltaY: Integer); override;
    procedure DoShellNotify(ShellEvent: TVirtualShellEvent); override;
    function EnableModelessSB(Enable: BOOL): HResult; stdcall;
    function GetControlWindow(ID: UINT; out Wnd: HWND): HResult; stdcall;
    function GetViewStateStream(Mode: DWORD; out Stream: IStream): HResult; stdcall;
    // IOLEWindow
    function GetWindow(out wnd: HWnd): HResult; stdcall;
    procedure HandleMouseDown(Button: TCommonMouseButton; Msg: TWMMouse); override;
    procedure HandleMouseUp(Button: TCommonMouseButton; Msg: TWMMouse); override;
    // IShellBrowser
    function InsertMenusSB(hMenuShared: HMENU; out MenuWidths:
        TOleMenuGroupWidths): HResult; stdcall;
    function OnViewWindowActive(var ShellView: IShellView): HResult; stdcall;
    function QueryActiveShellView(var ShellView: IShellView): HResult; stdcall;
    function RemoveMenusSB(hMenuShared: HMENU): HResult; stdcall;
    function SendControlMsg(ID, Msg: UINT; wParm: WPARAM; lParm: LPARAM; var Rslt:
        LResult): HResult; stdcall;
    procedure SetCheckBoxSelection(const Value: Boolean); virtual;
    function SetMenuSB(hMenuShared: HMENU; hOleMenuReserved: HOLEMENU;
        hwndActiveObject: HWND): HResult; stdcall;
    function SetStatusTextSB(StatusText: POleStr): HResult; stdcall;
    function SetToolbarItems(TBButton: PTBButton; nButtons, uFlags: UINT): HResult;
        stdcall;
    function TranslateAcceleratorSB(Msg: PMsg; ID: Word): HResult; stdcall;
    procedure WMMenuSelect(var Msg: TWMMenuSelect); message WM_MENUSELECT;
    procedure WMSize(var Msg: TWMSize); override;
    property ExtColumnIndex: Integer read fExtColumnIndex write fExtColumnIndex;
  public
    BalloonHint: TJvBalloonHint;
  private
    // Claude: what the open rename box was started on (CA-089).
    // fEditItem is only compared with other pointers until it is found in the list.
    fEditItem: TEasyItem;
    fEditPath: string;
    fEditOnDisk: Boolean;
    function EditTargetUnchanged(Item: TEasyItem): Boolean;
    procedure CancelStaleRename;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure OnScrollAnimTimer(Sender: TObject);
    procedure ResizeColumns(ChangingColumn: TEasyColumn = nil; NewSize: Integer =
        0);
    procedure ShowHeaderSelector;
    property CheckBoxSelection: Boolean read fCheckBoxSelection write
        SetCheckBoxSelection;
    property ContextMenuShowing: Boolean read fContextMenuShowing;
    property FullSizeColumn: Integer read fFullSizeColumn write SetFullSizeColumn;
    property HideShortcutExtension: Boolean read fHideShortcutExtension write
        fHideShortcutExtension;
    property ScrollSize: Integer read fScrollSize write fScrollSize;
    property ScrollStep: Integer read fScrollStep write fScrollStep;
    property ShowExtension: Boolean read fShowExtension write fShowExtension;
    property SmoothScroll: Boolean read fSmoothScroll write fSmoothScroll;
    property UsePNGAlpha: Boolean read fUsePNGAlpha write fUsePNGAlpha;
  end;

  TCEViewColumn = class(TEasyViewColumn)
  private
    fCEFileView: TCECustomFileView;
  protected
  public
    constructor Create(AnOwner: TCustomEasyListview); override;
    destructor Destroy; override;
    procedure LoadTextFont(Column: TEasyColumn; ACanvas: TCanvas); override;
    procedure PaintBkGnd(Column: TEasyColumn; ACanvas: TCanvas; HeaderType: TEasyHeaderType; RectArray: TEasyRectArrayObject); override;
  end;

implementation

uses
  Main, CE_LanguageEngine, fCE_ColumnFormSpTBX, dCE_Actions, CE_FontFallback,
  CE_FileViewColors;

{*------------------------------------------------------------------------------
  Claude: delete shell items by absolute PIDL with IFileOperation, without a
  confirmation (used to finish a move: CA-134 drag, CA-135 cut and paste).
  Works for items that have no file path, such as zip contents.
-------------------------------------------------------------------------------}
procedure DeleteShellPIDLs(Owner: HWND; const PIDLs: array of PItemIDList);
var
  op: IFileOperation;
  name: PWideChar;
  item: IShellItem;
  i: Integer;
begin
  if (Length(PIDLs) > 0) and Succeeded(CoCreateInstance(CLSID_FileOperation, nil,
     CLSCTX_ALL, IFileOperation, op)) then
  begin
    if Owner <> 0 then
    begin
      op.SetOwnerWindow(Owner);
    end;
    // Claude: TEMPORARY while chasing the lost zip (CA-135 test, 2026-12-04):
    // Windows asks before deleting, so the dialog shows what CA is about to delete.
    op.SetOperationFlags(0);
    for i:= 0 to Length(PIDLs) - 1 do
    begin
      // Claude: TEMPORARY: log the full path to the IDE's Event Log
      if Succeeded(SHGetNameFromIDList(PIDLs[i], DWORD(SIGDN_DESKTOPABSOLUTEPARSING), name)) then
      begin
        OutputDebugString(PChar('CA delete: ' + string(name)));
        CoTaskMemFree(name);
      end;
      if Succeeded(SHCreateItemFromIDList(PIDLs[i], IShellItem, item)) then
      begin
        op.DeleteItem(item, nil);
      end;
    end;
    op.PerformOperations;
  end;
end;

{*------------------------------------------------------------------------------
  Claude: read the DWORD held in an HGLOBAL medium (drop effect formats).
-------------------------------------------------------------------------------}
function MediumDWord(const Medium: TStgMedium; out Value: DWORD): Boolean;
var
  p: PDWORD;
begin
  Result:= False;
  if (Medium.tymed = TYMED_HGLOBAL) and (Medium.hGlobal <> 0) then
  begin
    p:= GlobalLock(Medium.hGlobal);
    if Assigned(p) then
    begin
      Value:= p^;
      GlobalUnlock(Medium.hGlobal);
      Result:= True;
    end;
  end;
end;

type
  // Claude: clipboard object for a cut, so CA hears about "delete on paste" (CA-135).
  // It wraps the shell's own data object and adds CFSTR_PREFERREDDROPEFFECT = Move.
  TCECutDataObject = class(TVirtualEasyListviewDataObject)
  private
    fPIDLs: array of PItemIDList;
    fPerformed: DWORD;
  protected
    function SetData(const formatetc: TFormatEtc; var medium: TStgMedium;
        fRelease: BOOL): HResult; override;
  public
    constructor CreateCut(const NSA: TNamespaceArray);
    destructor Destroy; override;
  end;

{*------------------------------------------------------------------------------
  Claude: wrap the shell data object for NSA and remember the items' PIDLs.
-------------------------------------------------------------------------------}
constructor TCECutDataObject.CreateCut(const NSA: TNamespaceArray);
var
  i: Integer;
begin
  inherited Create;
  fPerformed:= DROPEFFECT_NONE;
  ShellDataObject:= NSA[0].DataObjectMulti(NSA);
  SetLength(fPIDLs, Length(NSA));
  for i:= 0 to Length(NSA) - 1 do
  begin
    fPIDLs[i]:= PIDLMgr.CopyPIDL(NSA[i].AbsolutePIDL);
  end;
end;

{*------------------------------------------------------------------------------
  Claude: free the remembered PIDLs.
-------------------------------------------------------------------------------}
destructor TCECutDataObject.Destroy;
var
  i: Integer;
begin
  for i:= 0 to Length(fPIDLs) - 1 do
  begin
    PIDLMgr.FreePIDL(fPIDLs[i]);
  end;
  inherited;
end;

{*------------------------------------------------------------------------------
  Claude: delete on paste (CA-135). The target sets CFSTR_PERFORMEDDROPEFFECT
  to Move when it only copied, then CFSTR_PASTESUCCEEDED when done; with both,
  the source must delete the originals ("Handling Shell Data Transfer
  Scenarios"). The delete is queued so the target's call returns first.
-------------------------------------------------------------------------------}
function TCECutDataObject.SetData(const formatetc: TFormatEtc; var medium:
    TStgMedium; fRelease: BOOL): HResult;
var
  v: DWORD;
  pidls: TArray<PItemIDList>;
  i: Integer;
begin
  if MediumDWord(medium, v) then
  begin
    if formatetc.cfFormat = RegisterClipboardFormat(CFSTR_PERFORMEDDROPEFFECT) then
    begin
      fPerformed:= v;
    end
    else if (formatetc.cfFormat = RegisterClipboardFormat(CFSTR_PASTESUCCEEDED)) and
            (v = DROPEFFECT_MOVE) and (fPerformed = DROPEFFECT_MOVE) and
            (Length(fPIDLs) > 0) then
    begin
      fPerformed:= DROPEFFECT_NONE; // only once
      SetLength(pidls, Length(fPIDLs));
      for i:= 0 to Length(fPIDLs) - 1 do
      begin
        pidls[i]:= PIDLMgr.CopyPIDL(fPIDLs[i]);
      end;
      TThread.ForceQueue(nil, procedure
        var
          j: Integer;
        begin
          DeleteShellPIDLs(0, pidls);
          for j:= 0 to Length(pidls) - 1 do
          begin
            PIDLMgr.FreePIDL(pidls[j]);
          end;
        end);
    end;
  end;
  Result:= inherited SetData(formatetc, medium, fRelease);
end;

{*------------------------------------------------------------------------------
  Get's called on set focus
-------------------------------------------------------------------------------}
function TCEStringEditor.SetEditorFocus: Boolean;
var
  l: Integer;
  edit: TEasyEdit;
  NS: TNamespace;
begin
  //inherited SetEditorFocus;
  Editor.SetFocus;
  edit:= (Editor as TEasyEdit);

  TCECustomFileView(self.Listview).ValidateNamespace(self.Item, NS);
  if assigned(NS) then
  begin
    if NS.Folder and (not NS.Browsable) then
    begin
      edit.SelectAll;
    end
    else if NS.FileSystem then
    begin
      l:= Length(ExtractFileExt(edit.Text));
      edit.SelStart:= 0;
      edit.SelLength:= Length(edit.Text) - l;
    end;
  end
  else
  begin
    edit.SelectAll;
  end;
  Result:= true;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Get's called on set focus
-------------------------------------------------------------------------------}
function TCEMemoEditor.SetEditorFocus: Boolean;
var
  l: Integer;
  edit: TEasyMemo;
  NS: TNamespace;
begin
  //inherited SetEditorFocus;
  Editor.SetFocus;
  edit:= (Editor as TEasyMemo);

  TCECustomFileView(self.Listview).ValidateNamespace(self.Item, NS);
  if assigned(NS) then
  begin
    if NS.Folder and (not NS.Browsable) then
    begin
      edit.SelectAll;
    end
    else if NS.FileSystem then
    begin
      l:= Length(ExtractFileExt(edit.Text));
      edit.SelStart:= 0;
      edit.SelLength:= Length(edit.Text) - l;
    end;
  end
  else
  begin
    edit.SelectAll;
  end;
  Result:= true;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Create TCECustomFileView.
-------------------------------------------------------------------------------}
constructor TCECustomFileView.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  SetVistaFont(Header.Font);
  fFullSizeColumn:= -1;
  self.BevelInner:= bvNone;
  self.BevelOuter:= bvNone;
  self.Options:= [
                  eloBrowseExecuteFolder,          // Browse the folder instead of opening it on Windows Explorer
                  eloBrowseExecuteFolderShortcut,  // Browse the folder shortcut instead of opening it on Windows Explorer
                  //eloBrowseExecuteZipFolder,       // Browse the zip folder instead of opening it
                  eloExecuteOnDblClick,            // Browse or execute on double click
                  //eloHideRecycleBin,               // Hides the RecycleBin
                  //eloThreadedEnumeration,          // Uses a thread to enumerate the items in a view before showing them
                  eloThreadedImages,               // Use a thread to retrieve the item's icons
                  //eloThreadedDetails,              // Use threaded detail extraction if the Column reports it is slow
                  //eloQueryInfoHints,               // Show the popup shell information tip when hovering over items
                  eloShellContextMenus,            // Show the shell context menus for the items
                  eloChangeNotifierThread,         // Control tracks changes in the shell
                  eloTrackChangesInMappedDrives,   // When the shell notifies the control of a change any mapped drives are included in the refresh
                  eloNoRebuildIconListOnAssocChange, // In XP Rebuilding the IconList can cause the icons on the desktop to be rearranged
                  //eloRemoveContextMenuShortCut,    // Removes the Shortcut item from the context menu.  Used mainly when in the explorer Treeview to be consistent with Explorer
                  //eloPerFolderStorage,             // Saves the state of each folder (grouping, columns state etc)
                  //eloUseColumnOnByDefaultFlag,     // Checks to see if the column handler is "on by default" and makes the column visible if it is.  Some handlers misuse this so make it an option
                  //eloFullFlushItemsOnChangeNotify, // Enabled the best possible updating of item information (especially in Details mode such as when file size changes). When enabled the TNamespace is recreated for each item with the fresh PIDL.  Great for full update, bad for performance.
                  eloGhostHiddenFiles              // Draws the image blended (ghosted) if the item is hidden
                  ];
  self.DragManager.Enabled:= true;
  self.Header.Visible:= true;
  self.Header.Height:= 18;
  self.ShowInactive:= false;
  self.EditManager.Enabled:= true;
  self.EditManager.Color:= clWindow;
  self.EditManager.Font.Color:= clWindowText;
  self.Selection.MultiSelect:= true;
  self.Selection.EnableDragSelect:= true;
  self.Selection.FullRowSelect:= true;
  self.ThumbsManager.UseFoldersShellExtraction:= true;
  self.ThumbsManager.UseShellExtraction:= true;
  self.ThumbsManager.UseExifThumbnail:= true;
  self.ThumbsManager.UseSubsampling:= true;
  self.UsePNGAlpha:= false;
  self.ShowGroupMargins:= false;
  self.Grouped:= false;
  self.IncrementalSearch.Enabled:= true;
  self.IncrementalSearch.StartType:= eissFocusedNode;

  self.BackGround.Caption:= _('Empty folder');
  self.BackGround.CaptionAlignment:= taCenter;
  self.BackGround.CaptionShowOnlyWhenEmpty:= true;
  self.BackGround.CaptionSingleLine:= true;
  self.BackGround.CaptionShow:= true;

  self.CompressedFile.Hilight:= true;
  self.CompressedFile.Font.Assign(self.Font);

  self.Scrollbars.SnapHorzView:= true;

  self.FileSizeFormat:= vfsfExplorer;
  
  BalloonHint:= TJvBalloonHint.Create(self);
  BalloonHint.Options:= [];
  BalloonHint.DefaultBalloonPosition:= bpLeftUp;

  SkinManager.AddSkinNotification(Self);

  fScrollSize:= 80;
  fScrollStep:= 10;
  fSmoothScroll:= false;
  fHideShortcutExtension:= false;  // links show '.lnk' when Show file extensions is on
  CheckBoxSelection:= false;
  
  ScrollAnimTimer:= TTimer.Create(Self);
  ScrollAnimTimer.Enabled:= false;
  ScrollAnimTimer.Interval:= 10;
  ScrollAnimTimer.OnTimer:= OnScrollAnimTimer;
end;

{*------------------------------------------------------------------------------
  Destroy TCECustomFileView
-------------------------------------------------------------------------------}
destructor TCECustomFileView.Destroy;
begin
  SkinManager.RemoveSkinNotification(Self);
  inherited;
end;

{*------------------------------------------------------------------------------
  Assign a custom ColumnView
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoColumnCustomView(Column: TEasyColumn; var
    ViewClass: TEasyViewColumnClass);
begin
  ViewClass:= TCEViewColumn;
end;

{*------------------------------------------------------------------------------
  Claude: is the item about to be renamed still the one the rename started on?
  True only if the item is still in this list, still has the path saved by
  DoItemEditBegin and, if that path was on disk then, is still on disk.
  The pointer is looked up in the list before anything is read through it.
  The disk test is needed because shell notices wait while a rename is open,
  so a list item can still show a file that another program has renamed.
  Items with no path on disk (inside a zip file, for example) skip that test.
-------------------------------------------------------------------------------}
function TCECustomFileView.EditTargetUnchanged(Item: TEasyItem): Boolean;
var
  current: TEasyItem;
  NS: TNamespace;
begin
  Result:= false;
  if (Item = nil) or (Item <> fEditItem) then
  begin
    Exit;
  end;

  current:= Groups.FirstItem;
  while (current <> nil) and (current <> Item) do
  begin
    current:= Groups.NextItem(current);
  end;
  if current = nil then
  begin
    Exit;
  end;

  if not ValidateNamespace(current, NS) then
  begin
    Exit;
  end;
  if not SameText(NS.NameForParsing, fEditPath) then
  begin
    Exit;
  end;

  Result:= not fEditOnDisk or FileExists(fEditPath) or DirectoryExists(fEditPath);
end;

{*------------------------------------------------------------------------------
  Claude: close the rename box without renaming and say why (CA-089).
  Does not use the list item, which may no longer exist.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.CancelStaleRename;
var
  r: TRect;
  p: TPoint;
begin
  if assigned(EditManager.Editor) then
  begin
    GetWindowRect(EditManager.Editor.Handle, r);
    p.X:= r.Left + ((r.Right - r.Left) div 2);
    p.Y:= r.Top;
  end
  else
  begin
    p:= ClientToScreen(Point(0, 0));
  end;
  // Rejecting the name alone would keep the box open for another try
  EditManager.EndEdit;
  BalloonHint.ActivateHintPos(nil, p, 'Rename cancelled', 'The original item changed.'#13'Nothing was renamed.', 4000, ikError);
end;

{*------------------------------------------------------------------------------
  Get's called on item edit.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemEdited(Item: TEasyItem; var NewValue: Variant; var
    Accept: Boolean);

  function GetPopupPoint: TPoint;
  var
    r: TRect;
    RectArray: TEasyRectArrayObject;
  begin
    if assigned(Self.EditManager.Editor) then
    begin
      GetWindowRect(Self.EditManager.Editor.Handle,r);
      Result.Y:= r.Top;
      Result.X:= r.Left + ((r.Right - r.Left) div 2);
    end
    else
    begin
      Item.ItemRectArray(nil,nil,RectArray);
      Result.X:= RectArray.EditRect.Left + ((RectArray.EditRect.Right - RectArray.EditRect.Left) div 2);
      Result.Y:= RectArray.EditRect.Top;
      Result:= self.Scrollbars.MapViewToWindow(Result);
      Result:= self.ClientToScreen(Result);
    end;
  end;

var
  path: WideString;
  oldCaption: WideString;
  p: TPoint;
  NS: TNamespace;
begin
  // Claude: check first; everything below reads the item (CA-089)
  if not EditTargetUnchanged(Item) then
  begin
    Accept:= false;
    CancelStaleRename;
    Exit;
  end;

  inherited;

  // Hack around some bug in EasyListView. It adds 2 spaces into the file name for some reason.
  // (TntWideLastChar returned #0 for an empty caption, hence the explicit check.)
  if (item.Caption <> '') and (item.Caption[Length(item.Caption)] = ' ') then
  begin
    path:= NewValue + '  ';
  end
  else
  begin
    path:= NewValue;
  end;
  // end of hack

  self.ValidateNamespace(Item, NS);
  if NS.Folder and not NS.Browsable then
  oldCaption:= NS.NameForEditing // Folders
  else
  oldCaption:= NS.NameParseAddressInFolder;
  

  if AnsiCompareStr(path,oldCaption) = 0 then
  begin
    Exit;
  end
  else if AnsiCompareText(path,oldCaption) = 0 then
  begin
    Accept:= true;
    Exit;
  end;

  path:= self.RootFolderNamespace.NameForParsing +'\'+ NewValue;

  if NS.Folder and not NS.Browsable then
  begin
    if NewValue = '' then
    begin
      Accept:= false;
      p:= GetPopupPoint;
      BalloonHint.ActivateHintPos(nil, p,'Name can''t be empty.', 'Please choose another '#13'or press ESC to Cancel',2000, ikError);
    end
    else if DirectoryExists(path) then
    begin
      Accept:= false;
      p:= GetPopupPoint;
      BalloonHint.ActivateHintPos(nil, p,'Duplicate folder name','Please choose another '#13'or press ESC to Cancel',2000, ikError);
    end
    else
    begin
      Accept:= true;
    end;
  end
  else if NS.FileSystem then
  begin
    if NewValue = '' then
    begin
      Accept:= false;
      p:= GetPopupPoint;
      BalloonHint.ActivateHintPos(nil, p,'Name can''t be empty.', 'Please choose another '#13'or press ESC to Cancel',2000, ikError);
    end
    else if FileExists(path) then
    begin
      Accept:= false;
      p:= GetPopupPoint;
      BalloonHint.ActivateHintPos(nil, p,'Duplicate file name','Please choose another '#13'or press ESC to Cancel',2000, ikError);
    end
    else
      Accept:= true;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called when Header background is painted.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoPaintHeaderBkGnd(ACanvas: TCanvas; ARect: TRect; var
    Handled: Boolean);
begin
  inherited;
  SpDrawXPHeader(Self, ACanvas, ARect, false, false, CurrentPPI);
  Handled:= true;
end;

{-------------------------------------------------------------------------------
  Get's called in mouse button down.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.HandleMouseDown(Button: TCommonMouseButton; Msg:
    TWMMouse);
begin
  inherited;
end;

{*------------------------------------------------------------------------------
  Get's called in mouse button up.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.HandleMouseUp(Button: TCommonMouseButton; Msg: TWMMouse);
var
  Pt: TPoint;
  KeyState: TCommonKeyStates;
  GroupHitInfo: TEasyGroupHitTestInfoSet;
  ItemHitInfo: TEasyItemHitTestInfoSet;
  Group: TEasyGroup;
  Item: TEasyItem;
  CtlDown, ShiftDown, DoDefaultItemUp: Boolean;
begin
  Group := nil;
  KeyState := KeyToKeyStates(Msg.Keys);
  CtlDown := cksControl in KeyState;
  ShiftDown := cksShift in KeyState;
  Pt := Scrollbars.MapWindowToView(Msg.Pos);

  if ([ebcsLButtonDown, ebcsRButtonDown, ebcsMButtonDown] * States <> []) then
  begin
    if (ebcsGroupExpandPending in States) or (ebcsCheckboxClickPending in States) or
       (ebcsDragSelecting in States) or (ebcsDragging in States) then
    begin
      inherited;
    end
    else
    begin
      Item := ClickTestItem(Pt, Group, KeyState, ItemHitInfo);
      if Assigned(Item) then
      begin
        DoDefaultItemUp := True;
        DoItemMouseUp(Item, Button, DoDefaultItemUp);
        if DoDefaultItemUp then
        begin
          DoItemClick(Item, KeyToKeyStates(Msg.Keys), ItemHitInfo);
          if not Item.SelectionHitPt(Pt, eshtClickselect) then
            Selection.ClearAll
          else
          begin
            // Allow MultiSelect
            if Selection.MultiSelect then
            begin
              if not (ShiftDown or CtlDown) and (not Item.Selected or (Button = cmbLeft)) then
                Selection.ClearAllExcept(Item)
              else
              begin
                if CtlDown then
                begin
                  TEasyEditManagerHack(EditManager).StopAutoEditTimer;
                  Item.Focused := True;
                  if not ShiftDown then
                  Item.Selected:= not Item.Selected;
                end
              end
            end
          end
        end
      end
      else
      begin
        Group := ClickTestGroup(Pt, KeyToKeyStates(Msg.Keys), GroupHitInfo);
        if Assigned(Group) then
          DoGroupClick(Group, KeyToKeyStates(Msg.Keys), GroupHitInfo);
        Selection.ClearAll
      end
    end
  end;
end;

{*------------------------------------------------------------------------------
  Resize FullSized Column
-------------------------------------------------------------------------------}
procedure TCECustomFileView.ResizeColumns(ChangingColumn: TEasyColumn = nil;
    NewSize: Integer = 0);
var
  i, w: Integer;
  col: TEasyColumn;
begin
  if csDestroying in self.ComponentState then
  Exit;
  
  if (fFullSizeColumn < 0) or (fFullSizeColumn >= Self.Header.Columns.Count) then
  Exit;
  
  w:= 0;
  for i:= 0 to Self.Header.Columns.Count - 1 do
  begin
    col:= Self.Header.Columns.Columns[i];
    if col = ChangingColumn then
    begin
      Inc(w, NewSize);
    end
    else if col.Visible and (col.Index <> fFullSizeColumn) then
    begin
      Inc(w, col.Width);
    end;
  end;
  col:= Self.Header.Columns.Columns[fFullSizeColumn];
  if col.Visible and self.Active then
  col.Width:= Max(self.ClientWidth - w, 50);
end;

{*------------------------------------------------------------------------------
  Set FullSizeColumn Index
-------------------------------------------------------------------------------}
procedure TCECustomFileView.SetFullSizeColumn(const Value: Integer);
begin
  fFullSizeColumn:= Value;
  ResizeColumns;
end;

{*------------------------------------------------------------------------------
  Get's called on column resize.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoColumnSizeChanging(Column: TEasyColumn; Size,
    NewSize: Integer; var Allow: Boolean);
begin
  ResizeColumns(Column, NewSize);
  inherited;
end;

{*------------------------------------------------------------------------------
  Get's called on column visibility change.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoColumnVisibilityChanged(Column: TEasyColumn);
begin
  ResizeColumns;
end;

{*------------------------------------------------------------------------------
  Get's called on Item Context menu popup.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemContextMenu(HitInfo: TEasyHitInfoItem;
    WindowPoint: TPoint; var Menu: TPopupMenu; var Handled: Boolean);
var
  b, showM: Boolean;
begin
  Handled:= false;
  if Self.EditManager.Editing then
  begin
    if ehtOnLabel in HitInfo.HitInfo then
    begin
      Handled:= true;
      Exit;
    end;
  end;

  showM:= (HitInfo.HitInfo * [ehtOnText, ehtOnIcon]  <> []);

  Handled:= not showM;
  if Assigned(OnItemContextMenu) then
    OnItemContextMenu(Self, HitInfo, WindowPoint, Menu, Handled);
  showM:= not Handled;

  if showM then
  begin
    b:= ShellNotifySuspended;
    ShellNotifySuspended:= True;
    FContextMenuItem := HitInfo.Item;
    try
      fContextMenuShowing:= true;
      try
        TExplorerItem(HitInfo.Item).Namespace.ShowContextMenuMulti(Self, HandleContextMenuCmdCallback,
          HandleContextMenuShowCallback, HandleContextMenuAfterCmdCallback, SelectedToNamespaceArray, @WindowPoint,
          nil, '', TExplorerItem(HitInfo.Item).Namespace);
      except
      end;
      Handled:= True
    finally
      FContextMenuItem := nil;
      fContextMenuShowing:= false;
      ShellNotifySuspended:= b;
    end
  end;

  Handled:= showM;
//
//  if Assigned(OnItemContextMenu) then
//    OnItemContextMenu(Self, HitInfo, WindowPoint, Menu, Handled);
end;

{*------------------------------------------------------------------------------
  Get's called on size change.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.WMSize(var Msg: TWMSize);
begin
  inherited;
  ResizeColumns;
end;

{*------------------------------------------------------------------------------
  Create editor
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemCreateEditor(Item: TEasyItem; var Editor:
    IEasyCellEditor);
begin
  if Assigned(OnItemCreateEditor) then
    OnItemCreateEditor(Self, Item, Editor);
  if not Assigned(Editor) then
  begin
    if (View in MULTILINEVIEWS) and (View <> elsTile) then
      Editor := TCEMemoEditor.Create
    else
      Editor := TCEStringEditor.Create;
  end
end;

{*------------------------------------------------------------------------------
  Make the cached item name of a shortcut include its extension.

  Windows never includes ".lnk" in the display names it hands out, and
  TNamespace.NameInFolder caches that plain name the first time anyone asks for
  it. Several callers ask before DoItemGetCaption runs (the cell width
  calculation in TCEFileView.DoEnumFolder, sorting, grouping), so the caption
  code never got to build the name itself and the extension stayed hidden even
  with "Show file extensions" on.

  This replaces the cached name with the real file name for shortcuts. It does
  nothing unless extensions are shown and HideShortcutExtension is off, and it
  leaves Recycle Bin items alone (their file names are not the shown names).
-------------------------------------------------------------------------------}
procedure TCECustomFileView.UseRealShortcutName(NS: TNamespace);
var
  realName: string;
begin
  if fShowExtension and (not fHideShortcutExtension) and assigned(NS) and NS.FileSystem and NS.Link and
     (not (assigned(NS.Parent) and NS.Parent.IsRecycleBin)) then
  begin
    realName:= NS.NameParseAddressInFolder;
    if realName <> '' then
    begin
      TNamespaceHack(NS).FShellCache.Data.InFolderName:= realName;
      Include(TNamespaceHack(NS).FShellCache.ShellCacheFlags, scInFolderName);
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Read the target of a shortcut (.lnk) file with the standard Windows
  IShellLink interface.

  Returns the target path stored in the shortcut (environment variables
  expanded), or '' if the file can't be read or the shortcut has no file system
  target (Control Panel items, for example). The shortcut is not resolved (no
  disk search, no dialogs), so this never waits on a missing network drive.
-------------------------------------------------------------------------------}
function GetShortcutTargetPath(const LinkPath: string): string;
var
  link: IShellLinkW;
  persist: IPersistFile;
  buf: array[0..MAX_PATH] of WideChar;
  findData: TWin32FindDataW;
begin
  Result:= '';
  if Succeeded(CoCreateInstance(CLSID_ShellLink, nil, CLSCTX_INPROC_SERVER, IShellLinkW, link)) then
  begin
    persist:= link as IPersistFile;
    if Succeeded(persist.Load(PWideChar(LinkPath), STGM_READ)) then
    begin
      buf[0]:= #0;
      FillChar(findData, SizeOf(findData), 0);
      if Succeeded(link.GetPath(PWideChar(@buf[0]), MAX_PATH, findData, 0)) then
      begin
        Result:= PWideChar(@buf[0]);
      end;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Show a shortcut's target path as its tooltip.

  The library builds an item's tooltip starting from this control's Hint text
  and only asks Windows for its own info tip when that text is empty. So while
  the mouse is over a shortcut item, Hint is set to the shortcut's target path,
  and it is cleared when the mouse is anywhere else. Windows' tooltip text is
  replaced for shortcuts only; every other item is unchanged.

  The target is read once per shortcut and kept until the mouse leaves it.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.UpdateShortcutHint(const WindowPt: TPoint);
var
  viewPt: TPoint;
  item: TEasyItem;
  hitInfo: TEasyItemHitTestInfoSet;
  NS: TNamespace;
  linkPath: string;
begin
  linkPath:= '';
  try
    viewPt:= Scrollbars.MapWindowToView(WindowPt);
    item:= Groups.ItemByPoint(viewPt);
    if assigned(item) then
    begin
      item.HitTestAt(viewPt, hitInfo);
      if not (ehtOnClickSelectBounds in hitInfo) then
      begin
        item:= nil;
      end;
    end;
    if assigned(item) and ValidateNamespace(item, NS) then
    begin
      if NS.FileSystem and NS.Link and (not (assigned(NS.Parent) and NS.Parent.IsRecycleBin)) then
      begin
        linkPath:= NS.NameForParsing;
      end;
    end;
  except
    linkPath:= '';
  end;

  if linkPath = '' then
  begin
    fHintLinkPath:= '';
    fHintLinkTarget:= '';
  end
  else if linkPath <> fHintLinkPath then
  begin
    fHintLinkPath:= linkPath;
    fHintLinkTarget:= GetShortcutTargetPath(linkPath);
  end;

  if Hint <> fHintLinkTarget then
  begin
    Hint:= fHintLinkTarget;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called when the mouse moves. Keeps the tooltip text of shortcuts current.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.WMMouseMove(var Msg: TWMMouseMove);
begin
  inherited;
  UpdateShortcutHint(Point(Msg.XPos, Msg.YPos));
end;

{*------------------------------------------------------------------------------
  Get's called when item caption is needed.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemGetCaption(Item: TEasyItem; Column: NativeInt;
    var ACaption: string);
var
  NS: TNamespaceHack;
begin
  if Column = 0 then
  begin
    if Self.ValidateNamespace(Item, TNamespace(NS)) then
    begin
      // shortcuts: the shell's cached name has no '.lnk'; see UseRealShortcutName
      UseRealShortcutName(NS);
      if not (scInFolderName in NS.ShellCache.ShellCacheFlags) then
      begin
        // Normal files
        if NS.FileSystem and not (NS.Folder and not NS.Browsable) then
        begin
          // Show Extension
          if fShowExtension then 
          begin
            // Recycle bin item
            if (fHideShortcutExtension and NS.Link) or (assigned(NS.Parent) and NS.Parent.IsRecycleBin) then
            NS.FShellCache.Data.InFolderName:= ExtractFileName(NS.DisplayNameOf(SHGDN_NORMAL))
            // Normal file
            else
            begin
              NS.FShellCache.Data.InFolderName:= NS.DisplayNameOf(SHGDN_INFOLDER or SHGDN_FORPARSING);
            end;
          end
          // Hide Extension
          else 
          begin
            // Recycle bin item
            if assigned(NS.Parent) and NS.Parent.IsRecycleBin then
            NS.FShellCache.Data.InFolderName:= WideStripExt(ExtractFileName(NS.DisplayNameOf(SHGDN_NORMAL)))
            // Normal file
            else
            begin
              NS.FShellCache.Data.InFolderName:= WideStripExt(NS.DisplayNameOf(SHGDN_INFOLDER or SHGDN_FORPARSING));
              if NS.FShellCache.Data.InFolderName = '' then
              NS.FShellCache.Data.InFolderName:= NS.DisplayNameOf(SHGDN_INFOLDER or SHGDN_FORPARSING);
            end;
          end;
        end
        // Everything else
        else
        begin
          NS.FShellCache.Data.InFolderName:= NS.DisplayNameOf(SHGDN_INFOLDER or SHGDN_NORMAL);
          if NS.FShellCache.Data.InFolderName = '' then
          NS.FShellCache.Data.InFolderName:= NS.DisplayNameOf(SHGDN_INFOLDER or SHGDN_FORPARSING);
        end;
        Include(NS.FShellCache.ShellCacheFlags, scInFolderName);
      end;
      ACaption:= NS.NameInFolder;
   end;
  end
  else
  begin
    inherited;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called when item text is being painted.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemPaintText(Item: TEasyItem; Position: Integer;
    ACanvas: TCanvas);
var
  folderColor: TColor;
begin
  if assigned(Item) and assigned(TExplorerItem(Item).Namespace) then
  begin
    inherited;
    // use a fallback font when the current font lacks glyphs for the name
    CE_ApplyFontFallback(ACanvas, Item.Caption);
    // folder text color (set last, so it wins over an extension color).
    // Applied to selected items too, like extension colors on files; otherwise
    // selected folders fell back to the (black) selection text color.
    if CE_GetFolderTextColor(Item, folderColor) then
    begin
      ACanvas.Font.Color:= folderColor;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called when the group view class is chosen.
  Swaps in the group view that follows the active theme.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoGroupCustomView(Group: TEasyGroup; ViewStyle:
    TEasyListStyle; var View: TEasyViewGroupClass);
begin
  inherited;
  CE_ColorizeGroupView(View);
end;

{*------------------------------------------------------------------------------
  Get's called when the item view class is chosen.
  Swaps in the item views that paint the attribute background colors.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemCustomView(Item: TEasyItem; ViewStyle:
    TEasyListStyle; var View: TEasyViewItemClass);
begin
  inherited;
  CE_ColorizeItemView(ViewStyle, View);
end;

{*------------------------------------------------------------------------------
  Get's called when thumbnail is drawn (used to draw PNG image with alpha)
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemThumbnailDraw(Item: TEasyItem; ACanvas:
    TCanvas; ARect: TRect; AlphaBlender: TEasyAlphaBlender; var DoDefault:
    Boolean);

  // Returns true when any pixel of the bitmap has a non-zero alpha value.
  // Walks each scanline with a PColor32 pointer. PColor32Array is declared
  // as array[0..0], so indexing it with x > 0 raises ERangeError whenever
  // range checking is on (Debug configuration), once per painted thumbnail.
  function HasAlpha(bitmap: TBitmap32): Boolean;
  var
    y,x: Integer;
    pix: PColor32;
  begin
    Result:= false;
    for y:= 0 to bitmap.Height - 1 do
    begin
      pix:= PColor32(bitmap.ScanLine[y]);
      for x:= 0 to bitmap.Width - 1 do
      begin
        if ((pix^ shr 24) > 0) then
        begin
          Result:= true;
          exit;
        end;
        Inc(pix);
      end;
    end;
  end;

var
  bit,bit2: TBitmap32;
  info: TThumbInfo;
  NS: TNamespace;
  OldSubSampling: Boolean;
begin
  if not fUsePNGAlpha then
  begin
    inherited;
    Exit;
  end;

  ValidateNamespace(Item,NS);
  if assigned(NS) then
  begin
    if CompareText(NS.Extension, '.png') <> 0 then
    begin
      inherited;
      Exit;
    end
    else
    begin
      OldSubSampling:= ThumbsManager.UseSubsampling;
      ThumbsManager.UseSubsampling:= false;
    end;
  end
  else
  begin
    inherited;
    Exit;
  end;

  if TExplorerItem(Item).ThumbInfo = nil then
  inherited;

  info:= TExplorerItem(Item).ThumbInfo;
  if assigned(info) then
  begin
    bit:= TBitmap32.Create;
    bit.DrawMode:= dmBlend;
    bit2:= Tbitmap32.Create;
    bit2.DrawMode:= dmBlend;
    try
      bit.SetSize(info.ThumbSize.X,info.ThumbSize.Y);
      info.Draw(bit.Canvas,bit.BoundsRect,talCenter);
      if HasAlpha(bit) then
      begin
        bit2.SetSize(ARect.Right-ARect.Left, ARect.Bottom-ARect.Top);
        bit2.Clear(Color32(Color));
        bit2.Draw(Round((bit2.Width - bit.Width) / 2),Round((bit2.Height - bit.Height) / 2),bit);
        bit2.DrawTo(ACanvas.Handle,ARect,bit2.BoundsRect);
        DoDefault:= false;
      end
      else
      begin
        inherited;
      end;
    finally
      bit.Free;
      bit2.Free;
      ThumbsManager.UseSubsampling:= OldSubSampling;
    end;
  end
  else
    ThumbsManager.UseSubsampling:= OldSubSampling;
end;

{*------------------------------------------------------------------------------
  Claude: cut items that have no file path (zip contents) through our own
  clipboard object, so the paste can tell CA to delete them (CA-135). Ordinary
  files keep Windows' own Cut, where the target moves them itself.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoClipboardCut(var MarkAsCut, Handled: Boolean);
var
  NSA: TNamespaceArray;
  i: Integer;
  needOwn: Boolean;
  obj: TCECutDataObject;
  inf: IDataObject;
  fmt: TFormatEtc;
  med: TStgMedium;
  p: PDWORD;
begin
  inherited;
  if Handled or (Selection.Count = 0) then
  begin
    Exit;
  end;
  NSA:= SelectedToNamespaceArray;
  needOwn:= False;
  for i:= 0 to Length(NSA) - 1 do
  begin
    if not NSA[i].CanMove then
    begin
      Exit; // let the library refuse it as before
    end;
    if not NSA[i].FileSystem then
    begin
      needOwn:= True;
    end;
  end;
  if not needOwn or not NSA[0].VerifyPIDLRelationship(NSA, True) then
  begin
    Exit;
  end;
  obj:= TCECutDataObject.CreateCut(NSA);
  inf:= obj;
  if not Assigned(obj.ShellDataObject) then
  begin
    Exit;
  end;
  fmt.cfFormat:= RegisterClipboardFormat(CFSTR_PREFERREDDROPEFFECT);
  fmt.ptd:= nil;
  fmt.dwAspect:= DVASPECT_CONTENT;
  fmt.lindex:= -1;
  fmt.tymed:= TYMED_HGLOBAL;
  FillChar(med, SizeOf(med), 0);
  med.tymed:= TYMED_HGLOBAL;
  med.hGlobal:= GlobalAlloc(GMEM_MOVEABLE, SizeOf(DWORD));
  p:= GlobalLock(med.hGlobal);
  p^:= DROPEFFECT_MOVE;
  GlobalUnlock(med.hGlobal);
  inf.SetData(fmt, med, True);
  if Succeeded(OleSetClipboard(inf)) then
  begin
    Handled:= True;
    MarkAsCut:= True;
  end;
end;

{*------------------------------------------------------------------------------
  Claude: free the PIDLs recorded at drag start.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.FreeDragPIDLs;
var
  i: Integer;
begin
  for i:= 0 to Length(fDragPIDLs) - 1 do
  begin
    PIDLMgr.FreePIDL(fDragPIDLs[i]);
  end;
  SetLength(fDragPIDLs, 0);
end;

{*------------------------------------------------------------------------------
  Claude: finish an unoptimized move (CA-134).
  A target that cannot move the items itself (for example out of a zip) copies
  them, returns Move and sets CFSTR_PERFORMEDDROPEFFECT to Move; the source must
  then delete the originals ("Handling Shell Data Transfer Scenarios"). After an
  optimized move the performed effect is not Move, and nothing is deleted.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoOLEDragEnd(ADataObject: IDataObject; DragResult:
    TCommonOLEDragResult; ResultEffect: TCommonDropEffects; KeyStates:
    TCommonKeyStates);
var
  fmt: TFormatEtc;
  med: TStgMedium;
  p: PDWORD;
  performed: DWORD;
begin
  try
    inherited;
    performed:= DROPEFFECT_NONE;
    if (DragResult = cdrDrop) and (cdeMove in ResultEffect) and Assigned(ADataObject) then
    begin
      fmt.cfFormat:= RegisterClipboardFormat(CFSTR_PERFORMEDDROPEFFECT);
      fmt.ptd:= nil;
      fmt.dwAspect:= DVASPECT_CONTENT;
      fmt.lindex:= -1;
      fmt.tymed:= TYMED_HGLOBAL;
      if Succeeded(ADataObject.GetData(fmt, med)) then
      begin
        p:= GlobalLock(med.hGlobal);
        if Assigned(p) then
        begin
          performed:= p^;
          GlobalUnlock(med.hGlobal);
        end;
        ReleaseStgMedium(med);
      end;
    end;
    if performed = DROPEFFECT_MOVE then
    begin
      DeleteShellPIDLs(Handle, fDragPIDLs);
    end;
  finally
    FreeDragPIDLs;
  end;
end;

{*------------------------------------------------------------------------------
  Claude: offer only the drag effects every selected item supports (CA-133).
  The library offers Copy, Move and Link for everything; items inside a zip
  do not support Link. The shell's SFGAO_CANCOPY/CANMOVE/CANLINK attributes
  are what Explorer uses for the same decision.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoOLEDragStart(ADataObject: IDataObject; var
    AvailableEffects: TCommonDropEffects; var AllowDrag: Boolean);
var
  NSA: TNamespaceArray;
  i: Integer;
begin
  inherited;
  if AllowDrag and (Selection.Count > 0) then
  begin
    NSA:= SelectedToNamespaceArray;
    for i:= 0 to Length(NSA) - 1 do
    begin
      if not NSA[i].CanCopy then
      begin
        Exclude(AvailableEffects, cdeCopy);
      end;
      if not NSA[i].CanMove then
      begin
        Exclude(AvailableEffects, cdeMove);
      end;
      if not NSA[i].CanLink then
      begin
        Exclude(AvailableEffects, cdeLink);
      end;
    end;
    AllowDrag:= AvailableEffects <> [];
    // Claude: remember the items, for deleting them after an unoptimized move (CA-134)
    FreeDragPIDLs;
    SetLength(fDragPIDLs, Length(NSA));
    for i:= 0 to Length(NSA) - 1 do
    begin
      fDragPIDLs[i]:= PIDLMgr.CopyPIDL(NSA[i].AbsolutePIDL);
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Handle Key press
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoKeyAction(var CharCode: Word; var Shift:
    TShiftState; var DoDefault: Boolean);
begin
  case CharCode of
    VK_F5: DoDefault:= false;  
  end;
  
  inherited;// DoKeyAction;
end;

{*------------------------------------------------------------------------------
  Do Letter Search
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoLetterSearch(ALetter: WideChar);
var
  SearchBuffer,CompareStr: WideString;
  i: Integer;
  item: TEasyItem;
  CompareResult: Integer;
begin
  SearchBuffer:= ALetter;

  if assigned(Self.Selection.FocusedItem) then
  begin
    CompareStr:= Self.Selection.FocusedItem.Caption;
    SetLength(CompareStr, Length(SearchBuffer));

    CompareResult:= AnsiCompareText(SearchBuffer, CompareStr);

    if CompareResult <> 0 then
    item:= Self.Groups.FirstItem
    else
    item:= Self.Selection.FocusedItem;
  end
  else
  begin
    item:= Self.Groups.FirstItem;
  end;

  if not assigned(item) then
  exit;
  
  CompareResult:= -1;

  for i:= item.Index to Self.ItemCount-1 do
  begin
    CompareStr := Self.Items.Items[i].Caption;
    SetLength(CompareStr, Length(SearchBuffer));

    CompareResult:= AnsiCompareText(SearchBuffer, CompareStr);

    if CompareResult = 0 then
    begin
      if Self.Selection.FocusedItem <> Self.Items.Items[i] then
      begin
        if Self.Selection.Count > 0 then
        Self.Selection.ClearAll;

        Self.Selection.FocusedItem:= Self.Items.Items[i];
        Self.Items.Items[i].Selected:= true;
        Self.Items.Items[i].MakeVisible(emvAuto);
        break;
      end;
    end;
  end;
  if CompareResult <> 0 then
  begin
    for i:= 0 to item.Index do
    begin
      CompareStr := Self.Items.Items[i].Caption;
      SetLength(CompareStr, Length(SearchBuffer));

      CompareResult:= AnsiCompareText(SearchBuffer, CompareStr);

      if CompareResult = 0 then
      begin
        if Self.Selection.FocusedItem <> Self.Items.Items[i] then
        begin
          if Self.Selection.Count > 0 then
          Self.Selection.ClearAll;

          Self.Selection.FocusedItem:= Self.Items.Items[i];
          Self.Items.Items[i].Selected:= true;
          Self.Items.Items[i].MakeVisible(emvAuto);
          break;
        end;
      end;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called on mouse wheel scroll.
-------------------------------------------------------------------------------}
function TCECustomFileView.DoMouseWheel(Shift: TShiftState; WheelDelta:
    Integer; MousePos: TPoint): Boolean;
var
  handled: Boolean;
  delta: Integer;
begin
  handled:= false;
  
  if assigned(OnMouseWheel) then
  OnMouseWheel(Self, Shift, WheelDelta, MousePos, handled);

  Result:= true;

  if handled then Exit;
  
  if not fSmoothScroll then
  begin
    if (Self.View = elsFilmstrip) or (Self.View = elsList) then
    begin
      case Self.View of
        elsList: delta:= Self.CellSizes.List.Width;
        elsFilmstrip: delta:= Self.CellSizes.Filmstrip.Width;
        else
        delta:= fScrollSize;
      end;

      if WheelDelta > 0 then
      self.Scrollbars.Scroll(-delta,0)
      else if WheelDelta < 0 then
      self.Scrollbars.Scroll(delta,0);
    end
    else
    begin
      if WheelDelta > 0 then
      self.Scrollbars.Scroll(0,-fScrollSize)
      else if WheelDelta < 0 then
      self.Scrollbars.Scroll(0,fScrollSize);
    end;
    Exit;
  end;

  if WheelDelta = 0 then
  Exit;

  if WheelDelta > 0 then  // Up Scroll
  begin
    if ScrollAnimTimer.Enabled and ScrollDown then
    begin
      ScrollAnimTimer.Enabled:= false;
      TmpScrollSize:= 0;
      TmpScrollStep:= 0;
      TmpScrollCountSize:= 0;
    end;
    ScrollDown:= false;
  end
  else if WheelDelta < 0 then // Down scroll
  begin
    if ScrollAnimTimer.Enabled and not ScrollDown then
    begin
      ScrollAnimTimer.Enabled:= false;
      TmpScrollSize:= 0;
      TmpScrollStep:= 0;
      TmpScrollCountSize:= 0;
    end;
    ScrollDown:= true;
  end;

  Inc(TmpScrollStep,fScrollStep);
  Inc(TmpScrollSize,fScrollSize);
  
  if not ScrollAnimTimer.Enabled then
  begin
    OnScrollAnimTimer(self);
    ScrollAnimTimer.Enabled:= true;
  end;
end;

{*------------------------------------------------------------------------------
  Animate scroll bars
-------------------------------------------------------------------------------}
procedure TCECustomFileView.OnScrollAnimTimer(Sender: TObject);
begin
  Inc(TmpScrollCountSize, TmpScrollStep);
  if (Self.View = elsFilmstrip) or (Self.View = elsList) then
  begin
    if ScrollDown then
    self.Scrollbars.Scroll(TmpScrollStep,0)
    else
    self.Scrollbars.Scroll(-TmpScrollStep,0);
  end
  else
  begin
    if ScrollDown then
    self.Scrollbars.Scroll(0,TmpScrollStep)
    else
    self.Scrollbars.Scroll(0,-TmpScrollStep);
  end;
  
  if TmpScrollCountSize >= TmpScrollSize then
  begin
    ScrollAnimTimer.Enabled:= false;
    TmpScrollCountSize:= 0;
    TmpScrollSize:= 0;
    TmpScrollStep:= 0;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called when SpTBX skin is changed.
-------------------------------------------------------------------------------}
procedure TCECustomFileView.SpSkinChange(var Message: TMessage);
begin
  Repaint;
end;

{*------------------------------------------------------------------------------
  Get Item Edit Caption
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemGetEditCaption(Item: TEasyItem; Column:
    TEasyColumn; var Caption: string);
var
  NS: TNamespace;
begin
  NS:= TExplorerItem(Item).Namespace;

  if NS.FileSystem and not (NS.Folder and not NS.Browsable) then
  Caption:= NS.NameParseAddressInFolder // Files  (This is done because extensions might be cut when using NameForEditing).
  else
  Caption:= NS.NameForEditing; // Everything else
end;


{*------------------------------------------------------------------------------
  Set Item Caption
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemSetCaption(Item: TEasyItem; Column: NativeInt;
    const Caption: string);
const
  ALL_FOLDERS = SHCONTF_FOLDERS or SHCONTF_NONFOLDERS or SHCONTF_INCLUDEHIDDEN or SHGDN_FORPARSING;
var
  P, NewPIDL: PItemIDList;
  OldCursor: TCursor;
  NS: TNamespace;
  ParentWnd: HWND;
begin
  if Column < 1 then
  begin
    NS:= TExplorerItem(Item).Namespace;

    if NS.CanRename and Assigned(NS.ParentShellFolder) then
    begin
      OldCursor := Screen.Cursor;
      Screen.Cursor := crHourglass;
      try
      { The shell frees the PIDL so we need a copy }
        P:= PIDLMgr.CopyPIDL(NS.RelativePIDL);
        NewPIDL:= nil;

        ParentWnd:= 0;
        if MP_UseModalDialogs then
        ParentWnd:= GetActiveWindow;

        if Succeeded(NS.ParentShellFolder.SetNameOf(ParentWnd, P, PWideChar(Caption), ALL_FOLDERS, NewPIDL)) then
        begin
          if Assigned(NewPIDL) then
          begin
            TNamespaceHack(NS).ReplacePIDL(NewPIDL, NS.Parent);
          end
        end
      finally
        Screen.Cursor := OldCursor
      end
    end;

    TExplorerItem(Item).Namespace.InvalidateCache;
  end
end;

{*------------------------------------------------------------------------------
  Called on Item Edit Begin
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemEditBegin(Item: TEasyItem; var Column:
    Integer; var Allow: Boolean);
var
  NS: TNamespace;
begin
  inherited;
  fEditItem:= nil;
  if Column = 0 then
  begin
    NS:= TExplorerItem(Item).Namespace;
    Allow:= NS.CanRename;
    // Claude: remember what is being renamed (see EditTargetUnchanged)
    fEditItem:= Item;
    fEditPath:= NS.NameForParsing;
    fEditOnDisk:= FileExists(fEditPath) or DirectoryExists(fEditPath);
  end;
end;

{*------------------------------------------------------------------------------
  Handle WMMenuSelect message
-------------------------------------------------------------------------------}
procedure TCECustomFileView.WMMenuSelect(var Msg: TWMMenuSelect);
var
  ChildMenu: hMenu;
begin
  if Assigned(FContextMenuItem) then
  begin
    if HiWord(Longword( TMessage( Msg).wParam)) and MF_POPUP <> 0 then
      ChildMenu := GetSubMenu(LongWord( TMessage( Msg).lParam), LoWord(Longword( TMessage( Msg).wParam)))
    else
      ChildMenu := 0;
    DoContextMenuSelect((FContextMenuItem as TExplorerItem).Namespace, LoWord(Longword( TMessage( Msg).wParam)), ChildMenu,
      HiWord(Longword( TMessage( Msg).wParam)) and MF_MOUSESELECT <> 0);
  end
end;

{-------------------------------------------------------------------------------
  Handle ContextMenuAfterCmdCallback
-------------------------------------------------------------------------------}
procedure TCECustomFileView.HandleContextMenuAfterCmdCallback(Namespace:
    TNamespace; Verb: string; MenuItemID: Integer; Successful: Boolean);
begin
  DoContextMenuAfterCmd(Namespace, Verb, MenuItemID, Successful);
end;

{-------------------------------------------------------------------------------
  Handle ContextMenuCmdCallback
-------------------------------------------------------------------------------}
procedure TCECustomFileView.HandleContextMenuCmdCallback(Namespace: TNamespace;
    Verb: string; MenuItemID: Integer; var Handled: Boolean);
begin
  if Assigned(Parent) then
  Handled:= DoContextMenuCmd(Namespace, Verb, MenuItemID)
  else
  Handled:= False;

  if not Handled then
  DoGlobalContextMenuCmd(Self, Namespace, Verb, MenuItemID, Handled);
end;

{-------------------------------------------------------------------------------
  Handle ContextMenuShowCallback
-------------------------------------------------------------------------------}
procedure TCECustomFileView.HandleContextMenuShowCallback(Namespace:
    TNamespace; Menu: hMenu; var Allow: Boolean);

  function IndexIsSeparator(Index: Integer): Boolean;
  var
    MenuInfo: TMenuItemInfo;
  begin
    ZeroMemory(@MenuInfo, SizeOf(MenuInfo));
    MenuInfo.cbSize := SizeOf(MenuInfo);
    MenuInfo.fMask := MIIM_TYPE;
    GetMenuItemInfo(Menu, Index, True, MenuInfo);
    Result :=  MenuInfo.fType and MFT_SEPARATOR  <> 0
  end;

var
  i: Integer;
  S: string;
  Done: Boolean;
begin
  if Assigned(Parent) then
  begin
    if eloRemoveContextMenuShortCut in Options then
    begin
      Done := False;
      i := 0;
      while not Done and (i < GetMenuItemCount(Menu)) do
      begin
        S := Namespace.ContextMenuVerb(GetMenuItemID(Menu, i));
        if S = 'link' then
        begin
          DeleteMenu(Menu, i, MF_BYPOSITION);
          if IndexIsSeparator(i - 1) then
          begin
            if (GetMenuItemCount(Menu) = i) or IndexIsSeparator(i) then
              DeleteMenu(Menu, i - 1, MF_BYPOSITION)
          end;
          Done := True
        end;
        Inc(i)
      end
    end;

    DoGlobalContextMenuShow(Self, Namespace, Menu, Allow);

    Allow:= DoContextMenuShow(Namespace, Menu);
  end
  else
    Allow := False
end;

{*------------------------------------------------------------------------------
  BEGIN of IShellBrowser implementation
-------------------------------------------------------------------------------}
// IShellBrowser.BrowseObject
function TCECustomFileView.BrowseObject(pidl: PItemIDList; flags: UINT):
    HResult;
begin
  BrowseToByPIDL(pidl, True);
  Result:= S_OK
end;

procedure TCECustomFileView.CEColumnHeaderMenuItemClick(Sender: TObject);
var
  Item: TTBCustomItem;
  Count: Integer;
begin
  Item:= Sender as TTBCustomItem;
  Count:= TTBPopupMenu(ColumnHeaderMenu).Items.Count; // Items is not polymorphic

  if Item.Tag = Count - 1 then
  begin
    ShowHeaderSelector;
  end
  else
  begin
    Header.Columns[Item.Tag].Visible := not Item.Checked;
    DoColumnStructureChange;
  end
end;

procedure TCECustomFileView.CEColumnSettingCallback(Sender: TObject);
begin
  UpdateColumnsFromDialog((Sender as TCEFormColumnSettings).VSTColumnNames);
end;

// IShellBrowser.EnableModelessSB
function TCECustomFileView.EnableModelessSB(Enable: BOOL): HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.GetControlWindow
function TCECustomFileView.GetControlWindow(ID: UINT; out Wnd: HWND): HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.GetViewStateStream
function TCECustomFileView.GetViewStateStream(Mode: DWORD; out Stream:
    IStream): HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.InsertMenusSB
function TCECustomFileView.InsertMenusSB(hMenuShared: HMENU; out MenuWidths:
    TOleMenuGroupWidths): HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.OnViewWindowActive
function TCECustomFileView.OnViewWindowActive(var ShellView: IShellView):
    HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.QueryActiveShellView
function TCECustomFileView.QueryActiveShellView(var ShellView: IShellView):
    HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.RemoveMenusSB
function TCECustomFileView.RemoveMenusSB(hMenuShared: HMENU): HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.SendControlMsg
function TCECustomFileView.SendControlMsg(ID, Msg: UINT; wParm: WPARAM; lParm:
    LPARAM; var Rslt: LResult): HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.SetMenuSB
function TCECustomFileView.SetMenuSB(hMenuShared: HMENU; hOleMenuReserved:
    HOLEMENU; hwndActiveObject: HWND): HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.SetStatusTextSB
function TCECustomFileView.SetStatusTextSB(StatusText: POleStr): HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.SetToolbarItems
function TCECustomFileView.SetToolbarItems(TBButton: PTBButton; nButtons,
    uFlags: UINT): HResult;
begin
  Result:= E_NOTIMPL;
end;
// IShellBrowser.TranslateAcceleratorSB
function TCECustomFileView.TranslateAcceleratorSB(Msg: PMsg; ID: Word): HResult;
begin
  Result:= E_NOTIMPL;
end;
{*------------------------------------------------------------------------------
  END of IShellBrowser implementation
-------------------------------------------------------------------------------}

{*------------------------------------------------------------------------------
  BEGIN of IOleWindow implementation
-------------------------------------------------------------------------------}
// IOleWindow.GetWindow
function TCECustomFileView.GetWindow(out wnd: HWnd): HResult;
begin
  if HandleAllocated then
  begin
    wnd:= Handle;
    Result:= S_OK;
  end
  else
    Result:= E_NOTIMPL;
end;
// IOleWindow.ContextSensitiveHelp
function TCECustomFileView.ContextSensitiveHelp(fEnterMode: BOOL): HResult;
begin
  Result:= E_NOTIMPL;
end;

{-------------------------------------------------------------------------------
  DoColumnContextMenu (Hack to use SpTBX popup and translated settings form)
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoColumnContextMenu(HitInfo: TEasyHitInfoColumn;
    WindowPoint: TPoint; var Menu: TPopupMenu);
var
  i, MenuItemCount: Integer;
  item: TSpTBXItem;
  sep: TSpTBXSeparatorItem;
  MenuItem: TTBRootItem;
begin
  if not Assigned(Menu) then
  begin
    if assigned(ColumnHeaderMenu) then
    begin
      ColumnHeaderMenu.Free;
      ColumnHeaderMenu:= nil;
    end;

    ColumnHeaderMenu:= TSpTBXPopupMenu.Create(Self);
    Menu:= ColumnHeaderMenu;
    MenuItem:= TSpTBXPopupMenu(ColumnHeaderMenu).Items;
    MenuItem.Clear;
    MenuItemCount:= ColumnMenuItemCount;
    if MenuItemCount > RootFolderNamespace.DetailsSupportedColumns then
    MenuItemCount:= RootFolderNamespace.DetailsSupportedColumns;
    // Add columns
    for i:= 0 to MenuItemCount - 1 do
    begin
      item:= TSpTBXItem.Create(ColumnHeaderMenu);
      item.Caption:= RootFolderNamespace.DetailsColumnTitle(i);
      item.Checked:= Header.Columns[i].Visible;
      item.OnClick:= CEColumnHeaderMenuItemClick;
      item.Tag:= i;
      MenuItem.Add(item)
    end;
    // Add separator
    sep:= TSpTBXSeparatorItem.Create(ColumnHeaderMenu);
    sep.Tag:= MenuItemCount;
    MenuItem.Add(sep);
    // Add "More..." item
    item:= TSpTBXItem.Create(ColumnHeaderMenu);
    item.Caption:= _('More...');
    item.Tag:= MenuItemCount + 1;
    item.OnClick:= CEColumnHeaderMenuItemClick;
    MenuItem.Add(item)
  end;
end;

{-------------------------------------------------------------------------------
  Do CustomColumnAdd
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoCustomColumnAdd;
var
  col: TEasyColumn;
begin
  if Self.RootFolderNamespace.FileSystem then
  begin
    col:= AddColumnProc;
    col.Width:= 100;
    col.Caption:= 'Extension';
    col.Visible:= False;
    ExtColumnIndex:= col.Index;
  end
  else
  ExtColumnIndex:= -1;
  inherited;
end;

{-------------------------------------------------------------------------------
  Do CustomColumnGetCaption
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoCustomColumnGetCaption(Column: TExplorerColumn;
    Item: TExplorerItem; var Caption: string);
begin
  if Column.Index = ExtColumnIndex then
  begin
    if (not Item.Namespace.Folder) then
    Caption:= Item.Namespace.Extension
    else if AnsiSameText(Item.Namespace.Extension, '.ZIP') then
    Caption:= Item.Namespace.Extension;
  end
  else
  begin
    inherited DoCustomColumnGetCaption(Column, Item, Caption);
  end;
end;

{-------------------------------------------------------------------------------
  Do GroupCheckChanged
-------------------------------------------------------------------------------}
// TODO(revival): disabled until the author's EasyListview patch is reapplied.
(*
procedure TCECustomFileView.DoGroupCheckChanged(Group: TEasyGroup);
begin
  inherited;
  if CheckBoxSelection then
  Self.DoItemSelectionsChanged;
end;
*)

{-------------------------------------------------------------------------------
  Do ItemCheckChanged
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemCheckChanged(Item: TEasyItem);
begin
  inherited;
  if CheckBoxSelection then
  begin
    Item.Selected:= Item.Checked;
    if Item.Checked then
    Self.Selection.FocusedItem:= Item;
  end;
end;

{-------------------------------------------------------------------------------
  Do ItemCompare
-------------------------------------------------------------------------------}
function TCECustomFileView.DoItemCompare(Column: TEasyColumn; Group:
    TEasyGroup; Item1: TEasyItem; Item2: TEasyItem): Integer;
var
  ColIndex: Integer;
  DoDefault, IsFolder1, IsFolder2: Boolean;
  NS1, NS2: TNamespace;
begin
  ColIndex:= 0;

  DoDefault:= True;
  if Assigned(OnItemCompare) then
  Result:= OnItemCompare(Self, Column, Group, Item1, Item2, DoDefault)
  else
  Result:= 0;

  if DoDefault then
  begin
    if Assigned(Column) then
    ColIndex:= Column.Index;

    NS1:= TExplorerItem(Item1).Namespace;
    NS2:= TExplorerItem(Item2).Namespace;
    if SortFolderFirstAlways then
    begin
      IsFolder1:= NS1.Folder and not TExplorerItem(Item1).Namespace.Browsable;
      IsFolder2:= NS2.Folder and not TExplorerItem(Item2).Namespace.Browsable;

      if IsFolder1 xor IsFolder2 then
      begin
        if IsFolder1 then
        Result:= -1
        else
        Result:= 1;
      end
      else
      begin
        if IsFolder1 and IsFolder2 then
        begin
          Result:= NS2.ComparePIDL(NS1.RelativePIDL, False, ColIndex)
        end
        else
        begin
          if (ColIndex = 2) and IsWinVista then
          Result:= AnsiCompareText(WideString(NS1.DetailsOf(2)), WideString( NS2.DetailsOf(2)))
          else if (ColIndex = ExtColumnIndex) then
          Result:= StrComp(PWidechar(Item1.Captions[ColIndex]), PWideChar(Item2.Captions[ColIndex]))
          else
          Result:= NS2.ComparePIDL(NS1.RelativePIDL, False, ColIndex);
        end;
        // Secondary level of sorting is on the Name
        if (Result = 0) and (ColIndex > 0) then
        Result:= NS2.ComparePIDL(NS1.RelativePIDL, False, 0);

        if (ColIndex > -1) and (Column.SortDirection = esdDescending) then
        Result:= -Result
      end
    end
    else
    begin
      if (ColIndex = ExtColumnIndex) then
      Result:= StrComp(PWidechar(Item1.Captions[ColIndex]), PWideChar(Item2.Captions[ColIndex]))
      else
      Result:= NS2.ComparePIDL(NS1.RelativePIDL, False, ColIndex);

      // Secondary level of sorting is on the Name
      if (Result = 0) and (ColIndex > 0) then
      Result:= NS2.ComparePIDL(NS1.RelativePIDL, False, 0);

      if (ColIndex > -1) and (Column.SortDirection = esdDescending) then
      Result:= -Result
    end
  end;
end;

{-------------------------------------------------------------------------------
  Do ItemSelectionsChanged
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoItemSelectionsChanged;
var
  item: TEasyItem;
begin
  inherited;
  if CheckBoxSelection and (Self.UpdateCount = 0) then
  begin
    Self.BeginUpdate;
    fCheckChanging:= true;
    try
      item:= Self.Groups.FirstItem;
      while assigned(item) do
      begin
        item.Checked:= item.Selected;
        item:= Self.Groups.NextItem(item);
      end;
    finally
      Self.EndUpdate(false);
      fCheckChanging:= false;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Do Scroll
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoScroll(DeltaX, DeltaY: Integer);
begin
  if EditManager.Editing then
  EditManager.EndEdit;
  inherited;
end;

{-------------------------------------------------------------------------------
  Do ShellNotify
-------------------------------------------------------------------------------}
procedure TCECustomFileView.DoShellNotify(ShellEvent: TVirtualShellEvent);
begin
  inherited;
  if not ShellEvent.Handled then
  begin
    if ShellEvent.ShellNotifyEvent = vsneAssoccChanged then
    begin
      ShellEvent.Handled:= true;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Set CheckBoxSelection
-------------------------------------------------------------------------------}
procedure TCECustomFileView.SetCheckBoxSelection(const Value: Boolean);
begin
  if fCheckBoxSelection <> Value then
  begin
    fCheckBoxSelection:= Value;
    Self.Groups.BeginUpdate(False);
    try
      if fCheckBoxSelection then
      begin
        Self.PaintInfoItem.CheckType:= ectBox;
        Self.PaintInfoGroup.CheckType:= ectBox;
      end
      else
      begin
        Self.PaintInfoItem.CheckType:= ectNone;
        Self.PaintInfoGroup.CheckType:= ectNone;
      end;
    finally
      Self.Groups.EndUpdate;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  ShowHeaderSelector
-------------------------------------------------------------------------------}
procedure TCECustomFileView.ShowHeaderSelector;

  function IsDuplicate(VST: TVirtualStringTree; Text: WideString): Boolean;
  var
    ColData: PColumnData;
    Node: PVirtualNode;
  begin
    Result := False;
    Node := VST.GetFirst;
    while not Result and Assigned(Node) do
    begin
      ColData := VST.GetNodeData(Node);
      Result := StrComp(PWideChar(ColData^.Title), PWideChar( Text)) = 0;
      Node := VST.GetNext(Node)
    end
  end;

var
  ColumnSettings: TCEFormColumnSettings;
  ColumnNames: TVirtualStringTree;
  ColData: PColumnData;
  BackupHeader: TMemoryStream;
  i, j: Integer;
begin
  ColumnSettings:= TCEFormColumnSettings.Create(nil);

  BackupHeader := TMemoryStream.Create;
  ColumnNames := ColumnSettings.VSTColumnNames;
  ColumnNames.BeginUpdate;
  try
    for i := 0 to Header.Columns.Count - 1 do
    begin
      j := 0;
      { Create the nodes ordered in columns items relative position }
      while (j < Header.Columns.Count) and (Header.Columns[j].Position <> i) do
        Inc(j);
      if (Header.Columns[j].Caption <> '') and not IsDuplicate(ColumnNames, Header.Columns[j].Caption) then
      begin
        ColData := ColumnNames.GetNodeData(ColumnNames.AddChild(nil));
        ColData.Title := Header.Columns[j].Caption;
        ColData.Enabled :=  Header.Columns[j].Visible;
        ColData.Width := Header.Columns[j].Width;
        ColData.ColumnIndex := Header.Columns[j].Index;
      end
    end;
    Header.SaveToStream(BackupHeader);
    BackupHeader.Seek(0, soFromBeginning);
  finally
    ColumnNames.EndUpdate;
  end;

  ColumnSettings.OnVETUpdate:= CEColumnSettingCallback;
  if ColumnSettings.ShowModal = mrOk then
  begin
    UpdateColumnsFromDialog(ColumnNames);
    DoColumnStructureChange;
  end else
  begin
    BeginUpdate;
    try
      Header.LoadFromStream(BackupHeader);
    finally
      EndUpdate
    end
  end;

  BackupHeader.Free;
  ColumnSettings.Release;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Create TCEViewColumn
-------------------------------------------------------------------------------}
constructor TCEViewColumn.Create(AnOwner: TCustomEasyListview);
begin
  inherited Create(AnOwner);
  fCEFileView:= TCECustomFileView(AnOwner);
end;

{*------------------------------------------------------------------------------
  Destroy TCEViewColumn
-------------------------------------------------------------------------------}
destructor TCEViewColumn.Destroy;
begin
  inherited Destroy;
end;

{*------------------------------------------------------------------------------
  Gets called when Text Font is loaded.
-------------------------------------------------------------------------------}
procedure TCEViewColumn.LoadTextFont(Column: TEasyColumn; ACanvas: TCanvas);
var
  state: TSpTBXSkinStatesType;
begin
  inherited LoadTextFont(Column, ACanvas);

  if Column.PaintMouseHovering then
  state:= sknsHotTrack
  else if Column.Clicking then
  state:= sknsPushed
  else
  state:= sknsNormal;
  ACanvas.Font.Color:= SkinManager.CurrentSkin.GetTextColor(Column.OwnerListview, skncHeader, state);
end;

{*------------------------------------------------------------------------------
  Gets called when BkGnd is painted.
-------------------------------------------------------------------------------}
procedure TCEViewColumn.PaintBkGnd(Column: TEasyColumn;
  ACanvas: TCanvas; HeaderType: TEasyHeaderType;
  RectArray: TEasyRectArrayObject);
begin
  inherited;
  SpDrawXPHeader(Column.OwnerListview, ACanvas, RectArray.BoundsRect, Column.PaintMouseHovering, Column.Clicking, Column.OwnerListview.CurrentPPI);
end;

end.
