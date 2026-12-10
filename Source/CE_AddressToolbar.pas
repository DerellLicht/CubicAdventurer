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
//  The Original Code is CE_AddressToolbar.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit CE_AddressToolbar;
{$WARN SYMBOL_PLATFORM OFF} // Windows-only application

interface

uses
  // CE Units
  CE_Breadcrumb, fCE_FolderTreeForm, CE_VistaFuncs, CE_GlobalCtrl,
  CE_AppSettings, CE_Utils,
  // TB2K, TBX, SpTBX
  SpTBXEditors, SpTBXFormPopupMenu, SpTBXItem, SpTBXSkins, TB2Item,
  // VSTools
  MPShellUtilities, MPCommonObjects, MPCommonUtilities,
  // System Units
  Classes, SysUtils, Windows, Messages, Graphics, ExtCtrls, Controls,
  StdCtrls, Forms, Buttons, ImgList, ShlObj, Math;

type
  TSpTBXCustomItemHack = class(TSpTBXCustomItem);

  // Single-line edit used by the address bar. It is a TEdit (not a TMemo) because the
  // Windows AutoComplete service only works with single-line edit controls.
  TCE_AEdit = class(TEdit)
  private
    fOnValueChange: TNotifyEvent;
    fSizingToolbar: Boolean;
    procedure CNCommand(var Message: TWMCommand); message CN_COMMAND;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
  protected
    procedure CreateWnd; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyPress(var Key: Char); override;
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure AdjustSize; override;
  published
    property OnValueChange: TNotifyEvent read fOnValueChange write fOnValueChange;
  end;

  TCE_AIcon = class(TCustomControl)  
  private
    fIconIndex: Integer;
    procedure SetIconIndex(const Value: Integer);
  public
    procedure Paint; override;
    property IconIndex: Integer read fIconIndex write SetIconIndex;
  end;

  TCE_AButton = class(TSpeedButton)
  private
    fChecked: Boolean;
    fDropDownArrow: Boolean;
    fImageIndex: Integer;
    fImageList: TImageList;
    procedure SetChecked(const Value: Boolean);
  public
    procedure Paint; override;
    property Checked: Boolean read fChecked write SetChecked;
    property DropDownArrow: Boolean read fDropDownArrow write fDropDownArrow;
    property ImageIndex: Integer read fImageIndex write fImageIndex;
    property ImageList: TImageList read fImageList write fImageList;
  end;

  TCE_AFormPopupMenu = class(TSpTBXFormPopupMenu)
  private
    fPopupFormHeight: Integer;
    fPopupFormWidth: Integer;
  protected
    procedure InternalClosePopup(Sender: TObject; Selected: Boolean); override;
    function InternalPopup(X, Y: Integer; ForceFocus: Boolean; PopupControl:
        TControl = nil): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    property PopupFormHeight: Integer read fPopupFormHeight write fPopupFormHeight;
    property PopupFormWidth: Integer read fPopupFormWidth write fPopupFormWidth;
  end;

  TCEAddressBar = class(TCustomPanel, ICEPathChangeHandler)
  private
    fAutoSwitchToBreadcrumb: Boolean;
    fBreadcrumb: Boolean;
    procedure SetBreadcrumb(const Value: Boolean);
    procedure SpThemeChange(var Message: TMessage); message WM_SPSKINCHANGE;
  protected
    FolderForm: TCE_FolderTreeForm;
    RootNamespace: TNamespace;
    procedure DoValueChanged(Sender: TObject);
    procedure GlobalActivePageChange(OldPage, NewPage: TComponent); virtual;
        stdcall;
    procedure GlobalContentChange(Sender: TObject); virtual; stdcall;
    procedure GlobalFocusChanged(Sender: TObject; NewPath: WideString); stdcall;
    procedure GlobalPathChanged(Sender: TObject; NewPath: WideString); stdcall;
    procedure GlobalPIDLChanged(Sender: TObject; NewPIDL: PItemIDList); stdcall;
    procedure SetParent(AParent: TWinControl); override;
  public
    TextEditor: TCE_AEdit;
    Icon: TCE_AIcon;
    DropButton: TCE_AButton;
    BreadToggleButton: TCE_AButton;
    Breadcrumbs: TCEBreadcrumb;
    FolderPopupMenu: TCE_AFormPopupMenu;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure BrowseTo(APIDL: PItemIDList);
    procedure Initialize;
    procedure OnBreadBackgroundClick(Sender: TObject);
    procedure OnBreadToggleClick(Sender: TObject);
    procedure OnDropClick(Sender: TObject);
    procedure OnGetFormClass(Sender: TObject; var AFormClass: TCustomFormClass);
    procedure OnPopup(Sender: TObject);
    procedure OnTextEditorExit(ASender: TObject);
    procedure OnTextKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Paint; override;
    property AutoSwitchToBreadcrumb: Boolean read fAutoSwitchToBreadcrumb write
        fAutoSwitchToBreadcrumb;
  published
    property Breadcrumb: Boolean read fBreadcrumb write SetBreadcrumb;
  end;

  TCEAddressBarSettings = class(TPersistent)
  private
    function GetBreadcrumb: Boolean;
    procedure SetBreadcrumb(const Value: Boolean);
  public
    AddressBar: TCEAddressBar;
  published
    property Breadcrumb: Boolean read GetBreadcrumb write SetBreadcrumb;
  end;

  TCEAddressBarToolbar = class(TSpTBXToolWindow)
  protected
    procedure DoContextPopup(MousePos: TPoint; var Handled: Boolean); override;
  public
    AddressBar: TCEAddressBar;
    Settings: TCEAddressBarSettings;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

implementation

uses
  System.Types,
  dCE_Images, CE_LanguageEngine, CE_WideCompat;

const
  // SHAutoComplete flags (shlwapi.h), declared here so this unit does not depend on
  // which of them the Delphi ShlwApi unit happens to expose.
  CE_SHACF_FILESYS_DIRS = $00000020;          // complete folder names only
  CE_SHACF_AUTOSUGGEST_FORCE_ON = $10000000;  // show the drop-down list while typing

{*------------------------------------------------------------------------------
  Attaches the standard Windows AutoComplete drop-down to a single-line edit control.
  Windows draws the list, expands environment variables such as %appdata% and handles
  the keyboard and mouse. COM must be initialized (the VCL does this); if it is not, or
  the call fails for any other reason, the edit simply has no suggestions.
-------------------------------------------------------------------------------}
function CE_SHAutoComplete(hwndEdit: HWND; dwFlags: DWORD): HRESULT; stdcall;
    external 'shlwapi.dll' name 'SHAutoComplete';

{##############################################################################}

{*------------------------------------------------------------------------------
  Create an instance of TCE_AEdit
-------------------------------------------------------------------------------}
constructor TCE_AEdit.Create(AOwner: TComponent);
begin
  inherited;
  // The edit is aligned alClient inside the address bar; AdjustSize centers the text
  // vertically by setting top and bottom margins, so the VCL must not resize it.
  AutoSize:= false;
  Self.Margins.Left:= 0;
  Self.Margins.Top:= 0;
  Self.Margins.Bottom:= 0;
  Self.AlignWithMargins:= true;
  Self.TabOrder:= 3;
end;

{*------------------------------------------------------------------------------
  Center the text vertically. A single-line edit cannot do this itself (EM_SETRECT works
  only for multi-line edits), so the edit is made one text line high and the rest of the
  available height goes into equal top and bottom margins. The available height is
  Height + Margins.Top + Margins.Bottom while the edit is aligned alClient, so repeated
  calls give the same result; margins are assigned only when they change, which keeps
  the re-alignment this triggers from looping.

  Side effect: the toolbar holding the address bar is given the height of one text line
  (never less than 22), with breadcrumbs on or off. It must be able to shrink as well as
  grow: at startup the font is briefly scaled twice, and a height taken then has to be
  corrected on the next call (GitHub #19).
-------------------------------------------------------------------------------}
procedure TCE_AEdit.AdjustSize;

  // CA trace (temporary, CA-140): one line to DbgView
  procedure Say(const AText: string);
  begin
    OutputDebugString(PChar('CA trace ' + AText));
  end;

  // CA trace (temporary, CA-140): list a control's children and their heights
  procedure TraceChildren(const ALabel: string; AControl: TWinControl);
  var
    i: Integer;
    c: TControl;
  begin
    Say(Format('  %s %s height=%d client=%d min=%d',
        [ALabel, AControl.ClassName, AControl.Height, AControl.ClientHeight,
         AControl.Constraints.MinHeight]));
    for i:= 0 to AControl.ControlCount - 1 do
    begin
      c:= AControl.Controls[i];
      Say(Format('    %s name=%s vis=%d left=%d top=%d width=%d height=%d min=%d',
          [c.ClassName, c.Name, Ord(c.Visible), c.Left, c.Top, c.Width, c.Height,
           c.Constraints.MinHeight]));
    end;
  end;

  // CA trace (temporary, CA-140): the address bar, its toolbar and the dock row
  procedure Trace(ATextHeight: Integer);
  var
    tw: TSpTBXToolWindow;
  begin
    Say(Format('text=%d ppi=%d vis=%d', [ATextHeight, CurrentPPI, Ord(Visible)]));
    if (Parent <> nil) and (Parent.Parent is TSpTBXToolWindow) then
    begin
      tw:= TSpTBXToolWindow(Parent.Parent);
      TraceChildren('bar', Parent);
      Say(Format('  toolbar min=%d', [tw.MinClientHeight]));
      TraceChildren('toolbar', tw);
      if tw.Parent <> nil then
      begin
        TraceChildren('dock', tw.Parent);
      end;
    end;
  end;

var
  h, avail, m, gap, wanted: Integer;
  b: TBitmap;
begin
  if not Self.HasParent then
  Exit;
  b:= TBitmap.Create;
  try
    b.Canvas.Font.Assign(Font);
    h:= b.Canvas.TextHeight('Jj');
  finally
    b.Free;
  end;
  // 4 = the address bar's 1 pixel border plus its frame, top and bottom
  if (not fSizingToolbar) and (Parent <> nil) and (Parent.Parent is TSpTBXToolWindow) then
  begin
    // set the height itself: MinClientHeight does not size a docked toolbar
    wanted:= Max(h + 4, 22);
    if TSpTBXToolWindow(Parent.Parent).ClientHeight <> wanted then
    begin
      // the resize calls AdjustSize again; do not answer that by resizing again
      fSizingToolbar:= True;
      try
        TSpTBXToolWindow(Parent.Parent).ClientHeight:= wanted;
      finally
        fSizingToolbar:= False;
      end;
    end;
  end;
  // take the room from the address bar (less its 1 pixel border): the edit's own height
  // can be out of date while the bar is being resized
  if Parent <> nil then
  begin
    avail:= Parent.ClientHeight - 2;
  end
  else
  begin
    avail:= Height + Margins.Top + Margins.Bottom;
  end;
  m:= (avail - h) div 2;
  if m < 0 then
  begin
    m:= 0;
  end;
  // keep the text clear of the folder icon: 3 pixels at 100%, more when scaled
  gap:= MulDiv(3, CurrentPPI, 96);
  if Margins.Left <> gap then
  begin
    Margins.Left:= gap;
  end;
  if (Margins.Top <> m) or (Margins.Bottom <> m) then
  begin
    Margins.Top:= m;
    Margins.Bottom:= m;
  end;
  Trace(h);
end;

{*------------------------------------------------------------------------------
  CNCommand
-------------------------------------------------------------------------------}
procedure TCE_AEdit.CNCommand(var Message: TWMCommand);
begin
  inherited;  
  if Message.NotifyCode = EN_SETFOCUS then
  AdjustSize;  
end;

{*------------------------------------------------------------------------------
  Handle Key Down. Enter is acted on here, not in KeyPress: with the AutoComplete
  drop-down attached, the Enter character message never reaches KeyPress (DbgView
  showed KeyDown vk=13 but no KeyPress char=13), while the key-down still arrives.
-------------------------------------------------------------------------------}
procedure TCE_AEdit.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
  if Key = VK_RETURN then
  begin
    Key:= 0;
    if Assigned(fOnValueChange) then
    begin
      fOnValueChange(Self);
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Handle Key Press
-------------------------------------------------------------------------------}
procedure TCE_AEdit.KeyPress(var Key: Char);
begin
  if (Key = Char(VK_RETURN)) then
  begin
    // Navigation is done in KeyDown; only swallow the character (avoids the beep).
    Key:= #0;
  end
  else if Ord(Key) = 1 then
  begin
    Key:= #0;
    SelectAll;
  end
  else
  inherited KeyPress(Key);
end;

{*------------------------------------------------------------------------------
  Handle WMSetFocus message
-------------------------------------------------------------------------------}
procedure TCE_AEdit.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  self.SelectAll;
end;

{*------------------------------------------------------------------------------
  Create the window handle and attach AutoComplete to it. This is done here (not in the
  constructor) because the VCL can recreate the handle, and AutoComplete is attached to
  the handle, not to the Delphi object.
-------------------------------------------------------------------------------}
procedure TCE_AEdit.CreateWnd;
begin
  inherited;
  CE_SHAutoComplete(Handle, CE_SHACF_FILESYS_DIRS or CE_SHACF_AUTOSUGGEST_FORCE_ON);
end;

{*------------------------------------------------------------------------------
  Tell Windows this edit wants every key, as the old TMemo did (Tab excluded). A plain
  single-line edit does not claim Enter, so a docked toolbar or the form could treat it as
  a dialog key. This keeps the old TMemo behavior; it was not tested separately whether
  the address bar needs it.
-------------------------------------------------------------------------------}
procedure TCE_AEdit.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  inherited;
  Message.Result:= (Message.Result or DLGC_WANTALLKEYS) and not DLGC_WANTTAB;
end;

{*------------------------------------------------------------------------------
  Keep the text centered when the address bar changes height
-------------------------------------------------------------------------------}
procedure TCE_AEdit.Resize;
begin
  inherited;
  AdjustSize;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Paint Icon
-------------------------------------------------------------------------------}
procedure TCE_AIcon.Paint;
var
  r: TRect;
  x,y: Integer;
begin
  r:= BoundsRect;
  x:= 2;
  y:= Round((r.Bottom - r.Top - 16) / 2);
  Canvas.Brush.Color:= Color;
  Canvas.FillRect(Canvas.ClipRect);
  if fIconIndex < 0 then
  Exit;  
  SmallSysImages.Draw(Canvas,x,y,fIconIndex);
end;

{*------------------------------------------------------------------------------
  Set Icon Index
-------------------------------------------------------------------------------}
procedure TCE_AIcon.SetIconIndex(const Value: Integer);
begin
  fIconIndex:= Value;
  Paint;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Paint Button
-------------------------------------------------------------------------------}
procedure TCE_AButton.Paint;
var
  r: TRect;
  x,y,s: Integer;
begin
  r:= ClientRect;
  CurrentSkin.PaintBackground(Canvas, r, skncDock, sknsNormal, True, false);
  CurrentSkin.PaintBackground(Canvas, r, skncToolbar, sknsNormal, True, False);
  if (FState in [bsDown, bsExclusive]) or fChecked then
  begin
    SpDrawXPButton(Self, Canvas, r, true, true, true, false, false, false, CurrentPPI);
  end
  else
  begin
    SpDrawXPButton(Self, Canvas, r, true, false, false, false, false, false, CurrentPPI);
  end;
  if fDropDownArrow then
  begin
    s:= 3;
    x:= r.Left +  Round(ClientWidth / 2);
    y:= Round((ClientHeight-s) / 2);
    SpDrawArrow(Canvas, x,y, clBlack, true, false, 3);
  end
  else if assigned(fImageList) and (fImageIndex > -1) then
  begin
    x:= Round((ClientWidth - fImageList.Width) / 2);
    y:= Round((ClientHeight - fImageList.Height) / 2);
    fImageList.Draw(Canvas, x, y, fImageIndex, true);
  end;
end;

{*------------------------------------------------------------------------------
  Set Checked
-------------------------------------------------------------------------------}
procedure TCE_AButton.SetChecked(const Value: Boolean);
begin
  fChecked:= Value;
  Paint;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Create an instance of TCE_AFormPopupMenu
-------------------------------------------------------------------------------}
constructor TCE_AFormPopupMenu.Create(AOwner: TComponent);
begin
  inherited;
  fPopupFormWidth:= 200;
  fPopupFormHeight:= 200;
end;

{-------------------------------------------------------------------------------
  Handle Close Popup
-------------------------------------------------------------------------------}
procedure TCE_AFormPopupMenu.InternalClosePopup(Sender: TObject; Selected:
    Boolean);
begin
  //
end;

{*------------------------------------------------------------------------------
  Handle Popup
-------------------------------------------------------------------------------}
function TCE_AFormPopupMenu.InternalPopup(X, Y: Integer; ForceFocus: Boolean;
    PopupControl: TControl = nil): Boolean;
begin
  Result:= False;
  //ClickedItem := nil;
  SetPopupPoint(Point(X, Y));
  if Assigned(FPopupForm) then
  begin
    if FPopupForm.Parent <> FWrapperForm then
    begin
      FPopupForm.Parent:= FWrapperForm;
      FPopupForm.Align:= alClient;
      FPopupForm.BorderStyle:= bsNone;
      FPopupForm.Visible:= True;
    end;
    //FPopupForm.Color:= CurrentTheme.GetViewColor(PVT_POPUPMENU);
    fPopupFormHeight:= FPopupForm.Height;

    if Assigned(OnPopup) then OnPopup(Self);
    if Assigned(PopupControl) then
      FWrapperForm.RollDown(PopupControl, fPopupFormWidth, fPopupFormHeight, False, PopupFocus)
    else
      FWrapperForm.RollDown(X, Y, fPopupFormWidth, fPopupFormHeight, PopupFocus);
    Result:= True;  
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Create an instance of TCEAddressBar
-------------------------------------------------------------------------------}
constructor TCEAddressBar.Create(AOwner: TComponent);
begin
  inherited;
  self.BorderWidth:= 1;
  TextEditor:= TCE_AEdit.Create(nil);
  Icon:= TCE_AIcon.Create(nil);
  Icon.Color:= clWindow;
  DropButton:= TCE_AButton.Create(nil);
  BreadToggleButton:= TCE_AButton.Create(nil);
  Breadcrumbs:= TCEBreadcrumb.Create(nil);
  Breadcrumbs.Settings:= GlobalBreadcrumbSettings;
  Breadcrumbs.OnBackgroundClick:= OnBreadBackgroundClick;

  FolderPopupMenu:= TCE_AFormPopupMenu.Create(nil);
  FolderPopupMenu.OnPopup:= OnPopup;
  FolderPopupMenu.BorderStyle:= pbsSizeableRightBottom;
  FolderPopupMenu.PopupFocus:= true;
  FolderPopupMenu.OnGetPopupFormClass:= OnGetFormClass;
  FolderForm:= TCE_FolderTreeForm.Create(nil);
  FolderForm.CloseOnChange:= true;
  FolderForm.ChangeGlobalPathOnChange:= true;
  FolderPopupMenu.PopupForm:= FolderForm;
  SkinManager.AddSkinNotification(Self);

  RootNamespace:= TNamespace.Create(nil,nil);
  GlobalPathCtrl.RegisterNotify(self);
end;

{*------------------------------------------------------------------------------
  Destroy TCEAddressBar instance
-------------------------------------------------------------------------------}
destructor TCEAddressBar.Destroy;
begin
  if assigned(RootNamespace) then
  FreeAndNil(RootNamespace);
  if assigned(FolderForm) then
  FolderForm.Free;
  
  SkinManager.RemoveSkinNotification(Self);
  FolderPopupMenu.Free;
  Breadcrumbs.Free;
  DropButton.Free;
  BreadToggleButton.Free;
  Icon.Free;
  TextEditor.Free;
  inherited;
end;

{*------------------------------------------------------------------------------
  Initialize child objects
-------------------------------------------------------------------------------}
procedure TCEAddressBar.Initialize;
begin
  TextEditor.Parent:= self;
  TextEditor.Align:= alClient;
  TextEditor.BorderStyle:= bsNone;
  TextEditor.OnValueChange:= DoValueChanged;
  TextEditor.OnKeyDown:= OnTextKeyDown;
  TextEditor.OnExit:= OnTextEditorExit;

  Icon.Parent:= self;
  Icon.Align:= alLeft;
  Icon.Width:= 20;
  Icon.Color:= TextEditor.Color;

  BreadToggleButton.Parent:= self;
  BreadToggleButton.Align:= alRight;
  BreadToggleButton.Color:= TextEditor.Color;
  BreadToggleButton.OnClick:= OnBreadToggleClick;

  DropButton.Parent:= self;
  DropButton.Align:= alRight;
  DropButton.Color:= TextEditor.Color;
  DropButton.DropDownArrow:= true;
  DropButton.Left:= BreadToggleButton.BoundsRect.Right;
  DropButton.OnClick:= OnDropClick;

  Breadcrumbs.Parent:= self;
  Breadcrumbs.Align:= alClient;
  Breadcrumbs.Visible:= false;
  Breadcrumbs.ShowBorder:= false;
  Breadcrumbs.SeparatorSize:= 1;
end;

{*------------------------------------------------------------------------------
  Set Parent
-------------------------------------------------------------------------------}
procedure TCEAddressBar.SetParent(AParent: TWinControl);
begin
  inherited;
  if AParent <> nil then
  Initialize;
end;

{*------------------------------------------------------------------------------
  Paint
-------------------------------------------------------------------------------}
procedure TCEAddressBar.Paint;
var
  r: TRect;
begin
  inherited;
  Canvas.Brush.Color:= clWindow;
  r:= BoundsRect;
  Canvas.FillRect(r);
  SpDrawXPEditFrame(Self, Canvas, r, true, true, false, false, CurrentPPI);
end;

{*------------------------------------------------------------------------------
  Change RootNamespace
-------------------------------------------------------------------------------}
procedure TCEAddressBar.BrowseTo(APIDL: PItemIDList);
begin
  if assigned(RootNamespace) then
  FreeAndNil(RootNamespace);

  if not TextEditor.Focused then
  TextEditor.AdjustSize;

  RootNamespace:= TNamespace.Create(PIDLMgr.CopyPIDL(APIDL),nil);
  TextEditor.Text:= RootNamespace.NameParseAddress;
  Icon.IconIndex:= RootNamespace.GetIconIndex(false, icSmall);
end;

{*------------------------------------------------------------------------------
  Change Value
-------------------------------------------------------------------------------}
procedure TCEAddressBar.DoValueChanged(Sender: TObject);
var
  ws: WideString;
  error: WideString;
  PIDL: PItemIDList;
  errCode: Cardinal;
begin
  ws:= Trim(TextEditor.Text);
  if ws = '' then
  Exit;

  ReplaceSystemVariablePath(ws);

  if IsUNC(ws) then
  begin
    ws:= ExcludeTrailingBackslash(ws);
    errCode:= UseConnection(ws, Application.MainFormHandle);
    if errCode <> NO_ERROR then
    begin
      if errCode <> ERROR_CANCELLED then
      begin
        error:= SysErrorMessage(GetLastError);
        WideMessageBox(Application.MainFormHandle, _('Connection error!'), error, MB_ICONERROR or MB_OK);
      end;
      exit;
    end;
  end;

  PIDL:= PathToPIDL(ws);

  if assigned(PIDL) then
  begin
    if assigned(RootNamespace) then
    FreeAndNil(RootNamespace);

    RootNamespace:= TNamespace.Create(PIDL, nil);
    TextEditor.Text:= RootNamespace.NameParseAddress;
    TextEditor.SetSelStart(Length(TextEditor.Text));
    Icon.IconIndex:= RootNamespace.GetIconIndex(false, icSmall);
    GlobalPathCtrl.ChangeGlobalPathPIDL(Self, RootNamespace.AbsolutePIDL);
    OnTextEditorExit(Sender);
  end;
end;

{*------------------------------------------------------------------------------
  Get's called when Active page has changed
-------------------------------------------------------------------------------}
procedure TCEAddressBar.GlobalActivePageChange(OldPage, NewPage: TComponent);
begin
  // Override from descendant
end;

{*------------------------------------------------------------------------------
  Get's called when global content has changed
-------------------------------------------------------------------------------}
procedure TCEAddressBar.GlobalContentChange(Sender: TObject);
begin
  // Override from descendant
end;

{*------------------------------------------------------------------------------
  Get's called on global focus change.
-------------------------------------------------------------------------------}
procedure TCEAddressBar.GlobalFocusChanged(Sender: TObject; NewPath:
    WideString);
begin
  // Do nothing
end;

{*------------------------------------------------------------------------------
  Get's called on global path change (string)
-------------------------------------------------------------------------------}
procedure TCEAddressBar.GlobalPathChanged(Sender: TObject; NewPath: WideString);
var
  apidl: PItemIDList;
begin
  apidl:= PathToPIDL(NewPath);
  try
    GlobalPIDLChanged(Sender, apidl);
  finally
    if assigned(apidl) then
    PIDLMgr.FreeAndNilPIDL(apidl);
  end;
end;

{*------------------------------------------------------------------------------
  Get's called on global path change (PIDL)
-------------------------------------------------------------------------------}
procedure TCEAddressBar.GlobalPIDLChanged(Sender: TObject; NewPIDL:
    PItemIDList);
begin
  BrowseTo(NewPIDL);
end;

{-------------------------------------------------------------------------------
  On BreadBackgroundClick
-------------------------------------------------------------------------------}
procedure TCEAddressBar.OnBreadBackgroundClick(Sender: TObject);
begin
  AutoSwitchToBreadcrumb:= true;
  Breadcrumb:= false;
  TextEditor.SetFocus;
  TextEditor.SelectAll;
end;

{*------------------------------------------------------------------------------
  On BreadToggleButton Click
-------------------------------------------------------------------------------}
procedure TCEAddressBar.OnBreadToggleClick(Sender: TObject);
begin
  Breadcrumb:= not Breadcrumb;
  if not Breadcrumb then
  begin
    TextEditor.SetFocus;
    TextEditor.SelectAll;
  end;
end;

{*------------------------------------------------------------------------------
  On Popup
-------------------------------------------------------------------------------}
procedure TCEAddressBar.OnPopup(Sender: TObject);
begin
  if assigned(FolderForm) then
  begin
    FolderForm.CloseOnChange:= true;
    FolderForm.ChangeGlobalPathOnChange:= true;
    if assigned(RootNamespace) then
    FolderForm.FolderTree.BrowseToByPIDL(RootNamespace.AbsolutePIDL, true, true, false, true);
  end;
end;

{*------------------------------------------------------------------------------
  On DropButton Click
-------------------------------------------------------------------------------}
procedure TCEAddressBar.OnDropClick(Sender: TObject);
var
  p: TPoint;
begin
  FolderPopupMenu.PopupFormWidth:= Self.Width;
  p.X:= 0;
  p.Y:= Self.Height;
  p:= Self.ClientToScreen(p);
  FolderPopupMenu.Popup(p.X, p.Y);
end;

{-------------------------------------------------------------------------------
  On Get Form Class
-------------------------------------------------------------------------------}
procedure TCEAddressBar.OnGetFormClass(Sender: TObject; var AFormClass:
    TCustomFormClass);
begin
  AFormClass:= nil;
end;

{-------------------------------------------------------------------------------
  On TextEditor Exit
-------------------------------------------------------------------------------}
procedure TCEAddressBar.OnTextEditorExit(ASender: TObject);
begin
  if AutoSwitchToBreadcrumb then
  begin
    Breadcrumb:= true;
    AutoSwitchToBreadcrumb:= false;
  end;
end;

{*------------------------------------------------------------------------------
  On TextEditor Key Down
-------------------------------------------------------------------------------}
procedure TCEAddressBar.OnTextKeyDown(Sender: TObject; var Key: Word; Shift:
    TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    if assigned(RootNamespace) then
    TextEditor.Text:= RootNamespace.NameParseAddress;
    TextEditor.SetSelStart(Length(TextEditor.Text));
    OnTextEditorExit(Sender);
  end;
end;

{*------------------------------------------------------------------------------
  Set Breadcrumb
-------------------------------------------------------------------------------}
procedure TCEAddressBar.SetBreadcrumb(const Value: Boolean);
begin
  fBreadcrumb:= Value;
  // the edit's font sets the toolbar height, so set it in both modes
  TextEditor.ParentFont:= false;
  SetMenuFonts(TextEditor.Font, TextEditor.CurrentPPI);
  TextEditor.AdjustSize;
  if fBreadcrumb then
  begin
    Breadcrumbs.Visible:= true;
    TextEditor.Visible:= false;
    Icon.Visible:= false;
    BreadToggleButton.Checked:= true;
  end
  else
  begin
    TextEditor.Visible:= true;
    TextEditor.AdjustSize;
    Icon.Visible:= true;
    Breadcrumbs.Visible:= false;
    BreadToggleButton.Checked:= false;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called on TBX theme change
-------------------------------------------------------------------------------}
procedure TCEAddressBar.SpThemeChange(var Message: TMessage);
begin
  Paint;
  Icon.Paint;
  TextEditor.AdjustSize;
  DropButton.Paint;
  BreadToggleButton.Paint;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Create instance of TCEAddressBarToolbar
-------------------------------------------------------------------------------}
constructor TCEAddressBarToolbar.Create(AOwner: TComponent);
begin
  inherited;
  ParentFont:= false;
  SetMenuFonts(Font);
  Parent:= TWinControl(AOwner);
  Self.MinClientWidth:= 50;
  self.Stretch:= true;
  AddressBar:= TCEAddressBar.Create(self);
  AddressBar.Parent:= self;
  AddressBar.Align:= alClient;
  AddressBar.BreadToggleButton.ImageList:= CE_Images.MiscImages;
  AddressBar.BreadToggleButton.ImageIndex:= 0;
  self.MinClientHeight:= Max(AddressBar.Breadcrumbs.Constraints.MinHeight,20);
  self.ClientHeight:= 22;

  Settings:= TCEAddressBarSettings.Create;
  Settings.AddressBar:= AddressBar;

  GlobalAppSettings.AddItem('AddressBar', Settings, false);
end;

{-------------------------------------------------------------------------------
  Destroy TCEAddressBarToolbar
-------------------------------------------------------------------------------}
destructor TCEAddressBarToolbar.Destroy;
begin
  Settings.Free;
  inherited;
end;

{-------------------------------------------------------------------------------
  Do ContextPopup
-------------------------------------------------------------------------------}
procedure TCEAddressBarToolbar.DoContextPopup(MousePos: TPoint; var Handled:
    Boolean);
begin
  inherited;
  Handled:= true;//AddressBar.Breadcrumbs.IndexByPos(MousePos.X-2, MousePos.Y-2) > -1;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  Get/Set Breadcrumb
-------------------------------------------------------------------------------}
function TCEAddressBarSettings.GetBreadcrumb: Boolean;
begin
  Result:= AddressBar.Breadcrumb;
end;
procedure TCEAddressBarSettings.SetBreadcrumb(const Value: Boolean);
begin
  AddressBar.Breadcrumb:= Value;
end;


end.
