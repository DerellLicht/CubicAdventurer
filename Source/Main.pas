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
//  The Original Code is Main.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit Main;
{$WARN SYMBOL_PLATFORM OFF} // Windows-only application

interface

uses
  // CubicCore
  ccStrings,
  // CE Frames   
  fCE_ExtAppPage, fCE_FiltersPanel, fCE_BookmarkPropDlg,
  fCE_DockHostForm, fCE_DockableForm, fCE_TabPage, fCE_FileView, CE_SkinColors,
  fCE_FolderPanel, fCE_QuickViewPanel, fCE_BookmarkPanel, fCE_Customizer,
  fCE_PoEditor,
  // CE Data Modules
  dCE_Actions, dCE_Images, dCE_Input,
  // CE Units
  CE_Layout, CE_Utils, CE_GlobalCtrl, CE_AddressToolbar,
  CE_DriveBar, CE_BookmarkBar, CE_StatusBar, CE_VistaFuncs, CE_Breadcrumb,
  CE_ToolbarButtons, CE_TBActions, CE_LanguageCodes, CE_LanguageEngine,
  CE_LanguageUtils, CE_Sessions, CE_SpTabBar,
  CE_AppSettings, CE_Toolbar, AppCommand,
  CEJvDockVSNetStyleTBX,
  // Toolbar2000
  TB2Dock, TB2Item, TB2Toolbar, TB2ToolWindow, TB2ExtItems,
  // SpTBX
  SpTBXItem, SpTBXEditors, SpTBXTabs, SpTBXControls, SpTBXSkins,
  // VSTools
  VirtualShellNewMenu, EasyListview, VirtualExplorerEasyListview,
  MPCommonObjects, VirtualShellNotifier, VirtualResources, MPShellTypes,
  VirtualTrees, VirtualTrees.Types, VirtualTrees.BaseTree, MPShellUtilities, MPCommonUtilities, MPDataObject,
  // JVCL
  JvComponentBase, JvTrayIcon,
  // System Units
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, ShellAPI, Menus, ShlObj, ActiveX,
  ImgList, Registry, AppEvnts, ActnList, Math,
  Contnrs;

type
  TMainFormSettings = class;

  TMainForm = class(TForm)
    TopToolDock: TSpTBXDock;
    RightToolDock: TSpTBXDock;
    BottomToolDock: TSpTBXDock;
    LeftToolDock: TSpTBXDock;
    MainToolbar: TCEToolbar;
    MainPanel: TPanel;
    fileMenuItem: TSpTBXSubmenuItem;
    editMenuItem: TSpTBXSubmenuItem;
    viewMenuItem: TSpTBXSubmenuItem;
    toolsMenuItem: TSpTBXSubmenuItem;
    helpMenuItem: TSpTBXSubmenuItem;
    ViewToolbar: TCEToolbar;
    SpTBXItem3: TSpTBXItem;
    SpTBXItemNewWindow: TSpTBXItem;
    SpTBXItemCloseWindow: TSpTBXItem;
    SpTBXItemExitAll: TSpTBXItem;
    SpTBXItemDownload: TSpTBXItem;
    SpTBXSubmenuItem6: TSpTBXSubmenuItem;
    SpTBXItem4: TSpTBXItem;
    SpTBXSeparatorItem1: TSpTBXSeparatorItem;
    SpTBXItem6: TSpTBXItem;
    SpTBXSeparatorItem5: TSpTBXSeparatorItem;
    SpTBXItem7: TSpTBXItem;
    SpTBXItem8: TSpTBXItem;
    SpTBXItem9: TSpTBXItem;
    SpTBXItem17: TSpTBXItem;
    SpTBXItem19: TSpTBXItem;
    SpTBXItem20: TSpTBXItem;
    SpTBXItem21: TSpTBXItem;
    SpTBXItem22: TSpTBXItem;
    SpTBXItem23: TSpTBXItem;
    SpTBXItem24: TSpTBXItem;
    SpTBXItem25: TSpTBXItem;
    SpTBXSeparatorItem7: TSpTBXSeparatorItem;
    SpTBXSeparatorItem8: TSpTBXSeparatorItem;
    SpTBXSeparatorItem9: TSpTBXSeparatorItem;
    SpTBXItem1: TSpTBXItem;
    toolbarsMenuItem: TSpTBXSubmenuItem;
    SpTBXSeparatorItem4: TSpTBXSeparatorItem;
    sub_panels: TSpTBXSubmenuItem;
    SpTBXItem18: TSpTBXItem;
    SpTBXItem26: TSpTBXItem;
    SpTBXItem27: TSpTBXItem;
    SpTBXItem28: TSpTBXItem;
    SpTBXItem29: TSpTBXItem;
    SpTBXItem30: TSpTBXItem;
    SpTBXItem31: TSpTBXItem;
    SpTBXItem32: TSpTBXItem;
    SpTBXItem33: TSpTBXItem;
    SpTBXItem34: TSpTBXItem;
    NavigationToolbar: TCEToolbar;
    SpTBXItem36: TSpTBXItem;
    SpTBXItem37: TSpTBXItem;
    SpTBXItem38: TSpTBXItem;
    SpTBXItem39: TSpTBXItem;
    SpTBXItem40: TSpTBXItem;
    SpTBXSeparatorItem10: TSpTBXSeparatorItem;
    SpTBXItem41: TSpTBXItem;
    SpTBXItem42: TSpTBXItem;
    SpTBXItem43: TSpTBXItem;
    SpTBXSeparatorItem13: TSpTBXSeparatorItem;
    SpTBXSeparatorItem14: TSpTBXSeparatorItem;
    SpTBXItem48: TSpTBXItem;
    SpTBXItem49: TSpTBXItem;
    bookmarkMenuItem: TSpTBXSubmenuItem;
    SpTBXItem54: TSpTBXItem;
    SpTBXItem55: TSpTBXItem;
    SpTBXSeparatorItem16: TSpTBXSeparatorItem;
    AlphaSubmenuItem: TSpTBXSubmenuItem;
    SpTBXItem57: TSpTBXItem;
    SpTBXItem58: TSpTBXItem;
    SpTBXItem59: TSpTBXItem;
    SpTBXItem60: TSpTBXItem;
    SpTBXItem61: TSpTBXItem;
    SpTBXItem62: TSpTBXItem;
    SpTBXItem63: TSpTBXItem;
    SpTBXItem64: TSpTBXItem;
    SpTBXItem65: TSpTBXItem;
    SpTBXItem66: TSpTBXItem;
    EditToolbar: TCEToolbar;
    SpTBXItem67: TSpTBXItem;
    SpTBXItem68: TSpTBXItem;
    SpTBXItem69: TSpTBXItem;
    SpTBXItem70: TSpTBXItem;
    SpTBXSeparatorItem3: TSpTBXSeparatorItem;
    SpTBXItem71: TSpTBXItem;
    SpTBXItem44: TSpTBXItem;
    SpTBXItem50: TSpTBXItem;
    SpTBXItem53: TSpTBXItem;
    ToolbarPopupMenu: TSpTBXPopupMenu;
    SpTBXItem52: TSpTBXItem;
    SpTBXItem56: TSpTBXItem;
    SpTBXItem74: TSpTBXItem;
    StartUpTimer: TTimer;
    SpTBXItem81: TSpTBXItem;
    LanguageMenuItem: TSpTBXSubmenuItem;
    SpTBXSeparatorItem20: TSpTBXSeparatorItem;
    SkinGroupItem: TSpTBXSkinGroupItem;
    SpTBXSeparatorItem21: TSpTBXSeparatorItem;
    SpTBXItem82: TSpTBXItem;
    SpTBXItem84: TSpTBXItem;
    sessionsMenuItem: TSpTBXSubmenuItem;
    sessionNewWindowMenuItem: TSpTBXSubmenuItem;
    sessionAppendMenuItem: TSpTBXSubmenuItem;
    sessionAutoSaveItem: TSpTBXItem;
    sessionGroupItem: TSpTBXItem;
    sessionCloseItem: TSpTBXItem;
    SpTBXItem51: TSpTBXItem;
    SpTBXSeparatorItem18: TSpTBXSeparatorItem;
    SpTBXItem72: TSpTBXItem;
    SpTBXItem73: TSpTBXItem;
    SpTBXItem76: TSpTBXItem;
    SpTBXSeparatorItem6: TSpTBXSeparatorItem;
    SpTBXItem77: TSpTBXItem;
    SpTBXItem78: TSpTBXItem;
    SpTBXItem86: TSpTBXItem;
    SpTBXItem10: TSpTBXItem;
    SpTBXItem11: TSpTBXItem;
    TabPopupMenu: TSpTBXPopupMenu;
    SpTBXItem12: TSpTBXItem;
    SpTBXItem13: TSpTBXItem;
    SpTBXItem14: TSpTBXItem;
    SpTBXSeparatorItem24: TSpTBXSeparatorItem;
    SpTBXItem15: TSpTBXItem;
    SpTBXItem16: TSpTBXItem;
    SpTBXItem89: TSpTBXItem;
    MainMenuPopupMenu: TSpTBXPopupMenu;
    SpTBXItem90: TSpTBXItem;
    ApplicationEvents: TApplicationEvents;
    SpTBXItem94: TSpTBXItem;
    SpTBXItem95: TSpTBXItem;
    sessionNewMenuItem: TSpTBXItem;
    sessionDetachMenuItem: TSpTBXItem;
    sessionUpdateMenuItem: TSpTBXItem;
    SpTBXSeparatorItem26: TSpTBXSeparatorItem;
    sessionHistoryMenuItem: TSpTBXSubmenuItem;
    SpTBXSeparatorItem27: TSpTBXSeparatorItem;
    SpTBXItem47: TSpTBXItem;
    SpTBXItem85: TSpTBXItem;
    SpTBXSeparatorItem22: TSpTBXSeparatorItem;
    SpTBXItem87: TSpTBXItem;
    SpTBXItem88: TSpTBXItem;
    SpTBXSeparatorItem23: TSpTBXSeparatorItem;
    TrayIcon: TJvTrayIcon;
    TrayPopupMenu: TSpTBXPopupMenu;
    SpTBXItem92: TSpTBXItem;
    SpTBXSeparatorItem25: TSpTBXSeparatorItem;
    SpTBXSeparatorItem2: TSpTBXSeparatorItem;
    sub_closed_tab_list: TSpTBXSubmenuItem;
    SpTBXSeparatorItem19: TSpTBXSeparatorItem;
    SpTBXSubmenuItem1: TSpTBXSubmenuItem;
    SpTBXSeparatorItem28: TSpTBXSeparatorItem;
    SpTBXItem45: TSpTBXItem;
    SpTBXSeparatorItem11: TSpTBXSeparatorItem;
    SpTBXItem46: TSpTBXItem;
    AutoUpdateTimer: TTimer;
    SpTBXSeparatorItem30: TSpTBXSeparatorItem;
    SpTBXItem98: TSpTBXItem;
    but_reset_layout: TSpTBXItem;
    SpTBXItem83: TSpTBXItem;
    SpTBXSeparatorItem31: TSpTBXSeparatorItem;
    panel_curtain: TPanel;
    SpTBXSeparatorItem32: TSpTBXSeparatorItem;
    PanelsPopupMenu: TSpTBXPopupMenu;
    SpTBXItem99: TSpTBXItem;
    sep_tabs_copymove: TSpTBXSeparatorItem;
    SpTBXItem93: TSpTBXItem;
    SpTBXItem100: TSpTBXItem;
    SpTBXSeparatorItem17: TSpTBXSeparatorItem;
    item_lock_panels: TSpTBXItem;
    procedure AutoUpdateTimerTimer(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure TransparencyClick(Sender: TObject);
    procedure TransparencyPopup(Sender: TTBCustomItem; FromLink: Boolean);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormShow(Sender: TObject);
    procedure LanguageMenuItemPopup(Sender: TTBCustomItem; FromLink: Boolean);
    procedure StartUpTimerTimer(Sender: TObject);
    procedure FormShortCut(var Msg: TWMKey; var Handled: Boolean);
    procedure sub_closed_tab_listPopup(Sender: TTBCustomItem; FromLink: Boolean);
    procedure TabPopupMenuPopup(Sender: TObject);
    procedure TntFormResize(Sender: TObject);
    procedure TrayIconClick(Sender: TObject; Button: TMouseButton; Shift:
        TShiftState; X, Y: Integer);
    procedure TrayIconMouseUp(Sender: TObject; Button: TMouseButton; Shift:
        TShiftState; X, Y: Integer);
    procedure TrayPopupMenuPopup(Sender: TObject);
  private
    fFullscreen: Boolean;
    fActiveLanguage: WideString;
    fCEIsClosing: Boolean;
    fLanguageList: TStrings;
    fLockToolbars: Boolean;
    fOldWindowState: TWindowState;
    fPanels: TComponentList;
    fPathInTitle: Boolean;
    fShowDebugInfo: Boolean;
    fPosSaveTimer: TTimer;
    fAssocTimer: TTimer; // Claude: retries the file type change rebuild
    // Claude: GitHub #45. Set once the window is shown, and while the warning is pending
    fDpiWarnArmed: Boolean;
    fDpiWarnPending: Boolean;
    fSkinFiles: TStringList;
    fSaveSettingsOnClose: Boolean;
    fUpdatingCount: Integer;
    fHiddenInTray: Boolean;
    procedure SetFullscreen(const Value: Boolean);
    procedure SetActiveLanguage(const Value: WideString);
    procedure SetLockToolbars(const Value: Boolean);
    procedure SetPathInTitle(const Value: Boolean);
    procedure HideToTray(AMinimizeFirst: Boolean);
  protected
    fIsReady: Boolean;
    procedure ForceIconCachRebuild;
    procedure GetLanguageList;
    procedure GetSkinsFromFolder(AFolderPath: WideString);
    function AddSkinFile(const AFileName: string): string;
    procedure ForgetSkinFile(const ASkinName: string);
    function CopySkinToFolder(const ASource, ASkinName: string): string;
    procedure ConvertCustomActions(Root: TTBCustomItem; Recursive: Boolean = true);
    procedure InitLanguage;
    procedure LanguageItemClick(Sender: TObject);
    procedure TrayToggleClick(Sender: TObject);
    procedure WMDeviceChange(var Message: TMessage); message WM_DEVICECHANGE;
    procedure WMPowerBroadcast(var Message: TMessage); message WM_POWERBROADCAST;
    procedure WMShellNotify(var Msg: TMessage); message WM_SHELLNOTIFY;
    procedure WMSpSkinChange(var Message: TMessage); message WM_SPSKINCHANGE;
    procedure WMSyscommand(var Message: TWmSysCommand); message WM_SYSCOMMAND;
    procedure WMExitSizeMove(var Message: TMessage); message WM_EXITSIZEMOVE;
    procedure PosSaveTimerTick(Sender: TObject);
    procedure SchedulePositionSave;
    procedure AssocTimerTick(Sender: TObject);
    procedure CreateParams(var Params: TCreateParams); override;
    procedure HandleTabSetOleDrop(ASender: TCESpTabSet; ADropTab: TCESpTabItem;
        const dataObj: IDataObject; grfKeyState: Longint; pt: TPoint; var dwEffect:
        Longint; var hr: HResult);
    procedure WMAppCommand(var Message: TWMAppCommand); message WM_APPCOMMAND;
    procedure WMHotkey(var Message: TMessage); message WM_HOTKEY;
    // Claude: receives the session group messages (CA-114)
    procedure WndProc(var Message: TMessage); override;
    procedure FormAfterMonitorDpiChanged(Sender: TObject; OldDPI, NewDPI: Integer);
    procedure WMDpiWarning(var Message: TMessage); message WM_APP + 145;
  public
    DockHostForm: TCEDockHostForm;
    Layouts: TCELayoutController;
    TabSet: TCESpTabSet;
    AddressBarToolbar: TCEAddressBarToolbar;
    DriveToolbar: TCEDriveToolbar;
    BookmarkToolbar: TCEBookmarkToolbar;
    SessionsToolbar: TCESessionsToolbar;
    Settings: TMainFormSettings;
    StatusBar: TCEStatusBar;
    procedure BeginUIUpdate;
    procedure DoCustomTranslate;
    procedure EndUIUpdate;
    procedure InitializeUI;
    procedure FinalizeUI;
    procedure MakeVisible;
    procedure MenuItemTranslateHandler(Obj:TObject; var IsIgnored: Boolean);
    procedure OpenSkin;
    function GetSkinFileName(const ASkinName: string): string;
    procedure ApplySharedSkin(const ASkinName, AFileName: string);
    procedure SaveSettingsNow;
    procedure Shutdown;
    procedure UpdateTitle;
    procedure SetShowDebugInfo(const Value: Boolean);
    procedure CloseOtherWindows;
    procedure StartUp;
    procedure ToggleVisibility;
    procedure TranslateUI(Sender: TObject);
    procedure UseEditorLanguage(const AName: WideString);
    procedure ForgetLanguage(const AName: WideString);
    function CloseUnsavedLanguageEditor: Boolean;
    property Fullscreen: Boolean read fFullscreen write SetFullscreen;
    property ActiveLanguage: WideString read fActiveLanguage write
        SetActiveLanguage;
    property LockToolbars: Boolean read fLockToolbars write SetLockToolbars;
    property Panels: TComponentList read fPanels write fPanels;
    property PathInTitle: Boolean read fPathInTitle write SetPathInTitle;
    property SaveSettingsOnClose: Boolean read fSaveSettingsOnClose write
        fSaveSettingsOnClose;
  published
    property CEIsClosing: Boolean read fCEIsClosing;
    property IsReady: Boolean read fIsReady;
  end;

  TCEStartupType = (stNormal, stSession, stLastSession);

  TMainFormSettings = class(TPersistent)
  private
    fAutoCheckUpdates: Boolean;
    fCloseToTray: Boolean;
    fExitOnLastTabClose: Boolean;
    fHeight: Integer;
    fLeft: Integer;
    fMinimizeToTray: Boolean;
    fShowCmd: Integer;
    fAllowMultipleWindows: Boolean;
    fStartInTray: Boolean;
    fStartupType: TCEStartupType;
    fTop: Integer;
    fWidth: Integer;
    function GetAlphaBlend: Integer;
    function GetAlwaysOnTop: Boolean;
    function GetLanguage: WideString;
    function GetPathInTitle: Boolean;
    function GetShowHint: Boolean;
    function GetSkin: string;
    function GetUseSkinColors: Boolean;
    function GetAutoLoadSession: WideString;
    function GetChangeCurrentDirVar: Boolean;
    function GetLockToolbars: Boolean;
    function GetProxyAddress: WideString;
    function GetProxyPassword: String;
    function GetProxyUsername: String;
    function GetShowTray: Boolean;
    function GetUseProxy: Boolean;
    function GetUseSystemProxy: Boolean;
    procedure SetAlphaBlend(const Value: Integer);
    procedure SetAlwaysOnTop(const Value: Boolean);
    procedure SetLanguage(const Value: WideString);
    procedure SetPathInTitle(const Value: Boolean);
    function GetShowDebugInfo: Boolean;
    procedure SetShowDebugInfo(const Value: Boolean);
    procedure SetShowHint(const Value: Boolean);
    procedure SetSkin(const Value: string);
    procedure SetUseSkinColors(const Value: Boolean);
    procedure SetAutoLoadSession(const Value: WideString);
    procedure SetChangeCurrentDirVar(const Value: Boolean);
    procedure SetLockToolbars(const Value: Boolean);
    procedure SetProxyAddress(const Value: WideString);
    procedure SetProxyPassword(const Value: String);
    procedure SetProxyUsername(const Value: String);
    procedure SetShowTray(const Value: Boolean);
    procedure SetUseProxy(const Value: Boolean);
    procedure SetUseSystemProxy(const Value: Boolean);
  protected
    fWow64Enabled: Boolean;
    function GetFullscreen: Boolean;
    function GetLockPanels: Boolean;
    procedure SetFullscreen(const Value: Boolean);
    procedure SetLockPanels(const Value: Boolean);
    procedure SetWow64Enabled(const Value: Boolean);
  public
    Form: TMainForm;
    FirstRun: Boolean;
    FirstRunScaleNum: Integer;
    FirstRunScaleDen: Integer;
    constructor Create;
    procedure UpdatePositionInfo;
    procedure ApplyPositionInfo(AHideForm: Boolean = false; ACascade: Boolean = true);
  published
    property AlphaBlend: Integer read GetAlphaBlend write SetAlphaBlend;
    property AlwaysOnTop: Boolean read GetAlwaysOnTop write SetAlwaysOnTop;
    property AutoCheckUpdates: Boolean read fAutoCheckUpdates write
        fAutoCheckUpdates;
    property Left: Integer read fLeft write fLeft;
    property Top: Integer read fTop write fTop;
    property Width: Integer read fWidth write fWidth;
    property Height: Integer read fHeight write fHeight;
    property Language: WideString read GetLanguage write SetLanguage;
    property PathInTitle: Boolean read GetPathInTitle write SetPathInTitle;
    property ShowCmd: Integer read fShowCmd write fShowCmd;
    property ShowDebugInfo: Boolean read GetShowDebugInfo write SetShowDebugInfo;
    property ShowHint: Boolean read GetShowHint write SetShowHint;
    property Skin: string read GetSkin write SetSkin;
    property UseSkinColors: Boolean read GetUseSkinColors write SetUseSkinColors;
    property AutoLoadSession: WideString read GetAutoLoadSession write
        SetAutoLoadSession;
    property ChangeCurrentDirVar: Boolean read GetChangeCurrentDirVar write
        SetChangeCurrentDirVar;
    property CloseToTray: Boolean read fCloseToTray write fCloseToTray;
    property ExitOnLastTabClose: Boolean read fExitOnLastTabClose write
        fExitOnLastTabClose;
    property Fullscreen: Boolean read GetFullscreen write SetFullscreen;
    property LockPanels: Boolean read GetLockPanels write SetLockPanels;
    property LockToolbars: Boolean read GetLockToolbars write SetLockToolbars;
    property MinimizeToTray: Boolean read fMinimizeToTray write fMinimizeToTray;
    property ProxyAddress: WideString read GetProxyAddress write SetProxyAddress;
    property ProxyPassword: String read GetProxyPassword write SetProxyPassword;
    property ProxyUsername: String read GetProxyUsername write SetProxyUsername;
    property ShowTray: Boolean read GetShowTray write SetShowTray;
    property StartInTray: Boolean read fStartInTray write fStartInTray;
    property AllowMultipleWindows: Boolean read fAllowMultipleWindows write
        fAllowMultipleWindows;
    property StartupType: TCEStartupType read fStartupType write fStartupType;
    property UseProxy: Boolean read GetUseProxy write SetUseProxy;
    property UseSystemProxy: Boolean read GetUseSystemProxy write SetUseSystemProxy;
    property Wow64Enabled: Boolean read fWow64Enabled write SetWow64Enabled;
  end;

// Claude: is Wnd the main window of another running copy of this program?
function IsOtherCopyWindow(Wnd: HWND): Boolean;

var
  MainForm: TMainForm;
  
implementation

uses
  {$IFDEF madExcept}madExcept,{$ENDIF} Clipbrd, CE_Stacks, MPResources,
  fCE_OptionsDialog, fCE_StackPanel, CE_Consts, CE_CommonObjects,
  CE_ElevatedActions, CE_FileUtils, CE_WideCompat, fCE_TextEditorOptions,
  fCE_WorkspacePanel, CE_SessionGroup, ComCtrls, System.Generics.Collections,
  System.UITypes, DateUtils;

{$R *.dfm}

// Claude: turn on tooltips (tboShowHint) for AItem and every entry below it.
// Entries without a hint show nothing.
procedure ShowMenuHints(AItem: TTBCustomItem);
var
  i: Integer;
begin
  AItem.Options:= AItem.Options + [tboShowHint];
  for i:= 0 to AItem.Count - 1 do
  begin
    ShowMenuHints(AItem.Items[i]);
  end;
end;

{*------------------------------------------------------------------------------
  BeginUIUpdate
-------------------------------------------------------------------------------}
procedure TMainForm.BeginUIUpdate;
begin
  fUpdatingCount:= fUpdatingCount + 1;
  if fUpdatingCount > 1 then
  Exit;
  //LockWindowUpdate(GetDesktopWindow); // this should be used for drag operations only!
  SendMessage(MainForm.DockHostForm.Handle, WM_SETREDRAW, 0,0);
  Self.TopToolDock.BeginUpdate;
  Self.RightToolDock.BeginUpdate;
  Self.BottomToolDock.BeginUpdate;
  Self.LeftToolDock.BeginUpdate;
  Self.MainToolbar.BeginUpdate;
end;

{*------------------------------------------------------------------------------
  EndUIUpdate
-------------------------------------------------------------------------------}
procedure TMainForm.EndUIUpdate;
begin
  if fUpdatingCount = 0 then
  Exit;
  fUpdatingCount:= fUpdatingCount - 1;
  if fUpdatingCount > 0 then
  Exit;

  DockHostForm.DockServer.LeftDockPanel.DockManager.ResetBounds(true);
  DockHostForm.DockServer.TopDockPanel.DockManager.ResetBounds(true);
  DockHostForm.DockServer.BottomDockPanel.DockManager.ResetBounds(true);
  DockHostForm.DockServer.RightDockPanel.DockManager.ResetBounds(true);

  Self.TopToolDock.EndUpdate;
  Self.RightToolDock.EndUpdate;
  Self.BottomToolDock.EndUpdate;
  Self.LeftToolDock.EndUpdate;
  Self.MainToolbar.EndUpdate;
  //LockWindowUpdate(0);
  SendMessage(MainForm.DockHostForm.Handle, WM_SETREDRAW, 1,0);
  RedrawWindow(MainForm.Handle, nil, 0, RDW_ERASE or RDW_FRAME or RDW_INVALIDATE or RDW_ALLCHILDREN);
end;

{*------------------------------------------------------------------------------
  Calculate a first-run scale factor from the display DPI, capped so the default
  window fits the work area. It is applied to the bundled defaults only.
-------------------------------------------------------------------------------}
procedure CalculateDefaultScale(APPI, AWorkWidth, AWorkHeight, ADefaultWidth,
    ADefaultHeight: Integer; out ANum, ADen: Integer);
begin
  if APPI <= 0 then
    APPI:= 96;
  ANum:= APPI;
  ADen:= 96;
  if (ADefaultWidth > 0) and (AWorkWidth > 0) and
     (Int64(ADefaultWidth) * ANum > Int64(AWorkWidth) * ADen) then
  begin
    ANum:= AWorkWidth;
    ADen:= ADefaultWidth;
  end;
  if (ADefaultHeight > 0) and (AWorkHeight > 0) and
     (Int64(ADefaultHeight) * ANum > Int64(AWorkHeight) * ADen) then
  begin
    ANum:= AWorkHeight;
    ADen:= ADefaultHeight;
  end;
  if (ANum <= 0) or (ADen <= 0) then
  begin
    ANum:= 96;
    ADen:= 96;
  end;
end;

{*------------------------------------------------------------------------------
  Read the bundled default MainForm size. Used to scale the bundled default
  layout whenever it is loaded, not only on the first run.
-------------------------------------------------------------------------------}
function GetDefaultMainFormSize(out AWidth, AHeight: Integer): Boolean;
var
  defaults: TCEAppSettings;
begin
  Result:= false;
  AWidth:= 0;
  AHeight:= 0;
  defaults:= TCEAppSettings.Create;
  try
    if defaults.LoadFromResource(hInstance, 'DEFAULT_SETTINGS_DATA') then
    begin
      AWidth:= StrToIntDef(defaults.GetStoredValue('MainForm', 'Width', '0'), 0);
      AHeight:= StrToIntDef(defaults.GetStoredValue('MainForm', 'Height', '0'), 0);
      Result:= (AWidth > 0) and (AHeight > 0);
    end;
  finally
    defaults.Free;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called when MainForm is created.
-------------------------------------------------------------------------------}
procedure TMainForm.FormCreate(Sender: TObject);
begin
  // Claude: GitHub #45
  OnAfterMonitorDpiChanged:= FormAfterMonitorDpiChanged;

  // show curtain
  // - we added the curtain panel in design time because otherwise toolbars will
  //  flash on screen before the curtain is drawn.
  panel_curtain.BringToFront;
  
  // Fix date formating bug in Delphi
  if IsWindowsVista then
  begin
    SetThreadLocale(LOCALE_USER_DEFAULT);
    GetFormatSettings;
  end;

  // (Removed: the hack that hid Application.Handle and made it a toolwindow.
  //  CubicAdventurer.dpr now sets Application.MainFormOnTaskbar := true, so the
  //  main form is the only window with a taskbar button.)

  // create instance
  fLanguageList:= TStringList.Create;
  fLanguageList.NameValueSeparator:= '=';
    // mainform settings
  Settings:= TMainFormSettings.Create;
  Settings.Form:= Self;
  GlobalAppSettings.AddItem('MainForm', Settings, true, true);
  // Claude: CA-123: told whenever the skin changes (any way it is chosen), so the file
  // views can take the new skin's colors
  SkinManager.AddSkinNotification(Self);

  fPanels:= TComponentList.Create(false);

  // init values
  fIsReady:= false;
  fUpdatingCount:= 0;
  fCEIsClosing:= false;
  fPathInTitle:= false;
  // Option off (the default) shows the program name and version; loading the
  // settings calls SetPathInTitle only when the option is turned on.
  Caption:= GetAppTitleStr;
  Application.Title:= Caption;
  TrayIcon.Hint:= Caption;
  // Delayed save of the window position and size (see SchedulePositionSave)
  fPosSaveTimer:= TTimer.Create(Self);
  fPosSaveTimer.Enabled:= false;
  fPosSaveTimer.Interval:= 1000;
  fPosSaveTimer.OnTimer:= PosSaveTimerTick;
  // Claude: delayed rebuild after a file type change (see AssocTimerTick)
  fAssocTimer:= TTimer.Create(Self);
  fAssocTimer.Enabled:= false;
  fAssocTimer.Interval:= 500;
  fAssocTimer.OnTimer:= AssocTimerTick;
  fSaveSettingsOnClose:= true;
  StackDirPath:= SettingsDirPath + 'Stacks\';

  SetVistaFont(Self.Font);
  Self.OnContextPopup:= CEActions.HandleGlobalContextPopup;

  // VSTools stuff
  ChangeNotifier.RegisterShellChangeNotify(Self);

  if Assigned(MP_SHSetInstanceExplorer) then
  MP_SHSetInstanceExplorer(ExplorerThreadInstance);
  if Assigned(MP_SHSetThreadRef) then
  MP_SHSetThreadRef(ExplorerThreadInstance);
end;

// Claude: session group messages from other windows (CA-114)
procedure TMainForm.WndProc(var Message: TMessage);
begin
  if not GroupHandleMessage(Message) then
  inherited WndProc(Message);
end;

{-------------------------------------------------------------------------------
  Create Params
-------------------------------------------------------------------------------}
procedure TMainForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.ExStyle := Params.ExStyle and not WS_EX_TOOLWINDOW or
    WS_EX_APPWINDOW;
end;

{*------------------------------------------------------------------------------
  Get's called when MainForm is destroyed.
-------------------------------------------------------------------------------}
procedure TMainForm.FormDestroy(Sender: TObject);
begin
  SkinManager.RemoveSkinNotification(Self);
  ChangeNotifier.UnRegisterShellChangeNotify(Self);
  fAssocTimer.Enabled:= false;

  fIsReady:= false;
  CEActions.UpdateTimer.Enabled:= false;

  // finalize UI
  FinalizeUI;

  // free instances
  fLanguageList.Free;
  fSkinFiles.Free;
  Settings.Free;
  fPanels.Free;
end;

{*------------------------------------------------------------------------------
  Initialize MainForm UI.
-------------------------------------------------------------------------------}
procedure TMainForm.InitializeUI;
begin
  SetDesktopIconFonts(Font);
  // Create Data Modules
  CEActions:= TCEActions.Create(self);
  CE_Images:= TCE_Images.Create(self);
  CE_Images.ApplyPPI(Self.CurrentPPI);
  CEInput:= TCEInput.Create(self);

  // Assign settings
  GlobalAppSettings.AddItem('TextEditor', GlobalTextEditorSettings, true);

  // Create/Init layout controller
  Layouts:= TCELayoutController.Create(nil);
  // Create/Init DockingFrame
  DockHostForm:= TCEDockHostForm.Create(self);
  DockHostForm.Name:= 'DockHost';
  DockHostForm.Parent:= MainPanel;
  DockHostForm.Align:= alClient;
  DockHostForm.Show;

  // Setup MainMenuPopup
  MainMenuPopupMenu.LinkSubitems:= MainToolbar.Items;

  // Create TabSet
  TabSet:= TCESpTabSet.Create(nil);
  tabSet.OnOleDrop:= HandleTabSetOleDrop;
  TabSet.Parent:= MainPanel;
  // Claude: tabs on multiple rows is the default. This needs the parent window, so it is
  // done here and not in the TCESpTabSet constructor. A settings.xml that stores MultiRow
  // (written by 1.09 and later) overrides it when loaded.
  TabSet.CEMultiRow:= true;
  TabSet.Align:= alTop;
  TabSet.Name:= 'TabBar';
  TabSet.Toolbar.Caption:= _('Tabs');
  TabSet.Toolbar.Name:= 'TabToolbar';
  TabSet.TabDragReorder:= true;
  TabSet.TabPageHost:= DockHostForm.CenterPanel;
  TabSet.LayoutController:= Layouts;
  TabSet.Toolbar.Customizable:= true;
  TabSet.Images:= CE_Images.SmallIcons;
  //TabSet.TabPopupMenu:= TabPopupMenu;
  TabSet.PopupMenu:= TabPopupMenu;
  GlobalFocusCtrl.CtrlList.Add(TabSet.Toolbar);

  //TCESpTabToolbar(TabSet.Toolbar).OnMouseWheel:= GlobalFocusCtrl.DoMouseWheel;

  // Create FolderCombo Toolbar
  AddressBarToolbar:= TCEAddressBarToolbar.Create(self);
  AddressBarToolbar.Name:= 'AddressBarToolbar';
  AddressBarToolbar.Caption:= _('Address Bar');
  AddressBarToolbar.DockableTo:= [TB2Dock.dpTop, TB2Dock.dpBottom];
  AddressBarToolbar.Visible:= false;
  AddressBarToolbar.CurrentDock:= TopToolDock;
  AddressBarToolbar.Tag:= 1;
  // Create DriveToolbar
  DriveToolbar:= TCEDriveToolbar.Create(self);
  DriveToolbar.Name:= 'DriveToolbar';
  DriveToolbar.Caption:= _('Drives');
  DriveToolbar.Stretch:= true;
  DriveToolbar.ChevronMoveItems:= false;
  DriveToolbar.Visible:= false;
  DriveToolbar.CurrentDock:= TopToolDock;
  DriveToolbar.Populate;
  DriveToolbar.PopupMenu:= ToolbarPopupMenu;
  DriveToolbar.Tag:= 1;
  // Create BookmarkBar
  BookmarkToolbar:= TCEBookmarkToolbar.Create(self);
  BookmarkToolbar.Name:= 'BookmarkToolbar';
  BookmarkToolbar.Caption:= _('Bookmarks');
  BookmarkToolbar.Stretch:= true;
  BookmarkToolbar.ChevronMoveItems:= false;
  BookmarkToolbar.Visible:= false;
  BookmarkToolbar.CurrentDock:= TopToolDock;
  BookmarkToolbar.PopupMenu:= ToolbarPopupMenu;
  BookmarkToolbar.Tag:= 1;
  // Create SessionsBar
  SessionsToolbar:= TCESessionsToolbar.Create(self);
  SessionsToolbar.Name:= 'SessionsToolbar';
  SessionsToolbar.Caption:= _('Sessions');
  SessionsToolbar.Stretch:= true;
  SessionsToolbar.ChevronMoveItems:= false;
  SessionsToolbar.Visible:= false;
  SessionsToolbar.CurrentDock:= TopToolDock;
  SessionsToolbar.PopupMenu:= ToolbarPopupMenu;
  SessionsToolbar.Tag:= 1;
  // Create Status bar
  StatusBar:= TCEStatusBar.Create(Self);
  StatusBar.Name:= 'StatusBar';
  StatusBar.Parent:= Self;
  panel_curtain.BringToFront; // bring curtain over statusbar
  StatusBar.Initialize;
  StatusBar.PopupMenu:= MainMenuPopupMenu;
  GlobalPathCtrl.RegisterNotify(StatusBar);
  // Add Layout items
  CELayoutItems.Add(MainToolbar);
  CELayoutItems.Add(NavigationToolbar);
  CELayoutItems.Add(ViewToolbar);
  CELayoutItems.Add(AddressBarToolbar);
  CELayoutItems.Add(DriveToolbar);
  CELayoutItems.Add(BookmarkToolbar);
  CELayoutItems.Add(SessionsToolbar);
  CELayoutItems.Add(EditToolbar);
  CELayoutItems.Add(TabSet);
  CELayoutItems.Add(StatusBar);
  // Add Toolbar Docks
  CEToolbarDocks.Add(LeftToolDock);
  CEToolbarDocks.Add(TopToolDock);
  CEToolbarDocks.Add(RightToolDock);
  CEToolbarDocks.Add(BottomToolDock);
  CEToolbarDocks.Add(DockHostForm.LeftGroupToolDock, true);
  CEToolbarDocks.Add(DockHostForm.TopGroupToolDock, true);
  CEToolbarDocks.Add(DockHostForm.RightGroupToolDock, true);
  CEToolbarDocks.Add(DockHostForm.BottomGroupToolDock, true);

  // Add Session menu items
  sessionsMenuItem.Add(TCESessionsMenuItem.Create(self));
  sessionNewWindowMenuItem.Add(TCESessionsMenuItem.CreateWithMode(self, true, false));
  sessionAppendMenuItem.Add(TCESessionsMenuItem.CreateWithMode(self, false, true));
  sessionHistoryMenuItem.Add(TCESessionHistoryMenuItem.Create(self));
  // Claude: a menu entry shows its hint as a tooltip only with tboShowHint
  ShowMenuHints(sessionsMenuItem);
  ShowMenuHints(toolsMenuItem);

  // Add custom menu items
  MainToolbar.BeginUpdate;
  try
    ConvertCustomActions(MainToolbar.Items);
  finally
    MainToolbar.EndUpdate;
  end;  

  // Enable transparency control?
  case GetWinVersion of
    wvWin2000, wvWinXP, wvWin2003, wvWinVista: AlphaSubmenuItem.Visible:= true;
  end;

  InitLanguage;
end;

{*------------------------------------------------------------------------------
  Finalize MainForm UI.
-------------------------------------------------------------------------------}
procedure TMainForm.FinalizeUI;
begin
  TabSet.Free;
  Layouts.Free;
  DockHostForm.Free;
end;

{-------------------------------------------------------------------------------
  ForceIconCachRebuild
-------------------------------------------------------------------------------}
procedure TMainForm.ForceIconCachRebuild;
var
  Reg: TRegistry;
  LargeIconSize: integer;
begin
  Reg := TRegistry.Create;
  try
    try
      Reg.Access:= KEY_READ or KEY_WRITE;
      Reg.RootKey := HKEY_CURRENT_USER;
      if Reg.OpenKey('\Control Panel\Desktop\WindowMetrics', False) then
      begin
        FlushImageLists;
        { Flush the Icon Cache by changing the size of the icons }
        if Reg.ValueExists('Shell Icon Size') then
          LargeIconSize := StrToInt(Reg.ReadString('Shell Icon Size'))
        else
          LargeIconSize := GetSystemMetrics(SM_CXICON);
        Reg.WriteString('Shell Icon Size', IntToStr(LargeIconSize + 1));
        SendMessage(Handle, WM_SETTINGCHANGE, SPI_SETNONCLIENTMETRICS, LPARAM(PChar('WindowMetrics')));
        FileIconInit(True); // Flush the cached Icons
        Reg.WriteString('Shell Icon Size', IntToStr(LargeIconSize));
        SendMessage(Handle, WM_SETTINGCHANGE, SPI_SETNONCLIENTMETRICS, LPARAM(PChar('WindowMetrics')));
        FileIconInit(True); // Flush the cached Icons
      end;
    except // Quiet failure
    end
  finally
    Reg.Free;
  end
end;

{*------------------------------------------------------------------------------
  Load default startup settings.
-------------------------------------------------------------------------------}
procedure TMainForm.StartUp;

  procedure enumToolbar(item: TSpTBXItem);
  var
    i2: Integer;
    chItem: TSpTBXItem;
  begin
    for i2:= 0 to item.Count - 1 do
    begin
      if item.Items[i2] is TSpTBXItem then
      begin
        chItem:= TSpTBXItem(item.Items[i2]);
        chItem.Caption:= '&' + chItem.Caption;
        if chItem.ClassType = TSpTBXSubmenuItem then
        enumToolbar(chItem);
      end;
    end;
  end;

var
  i: Integer;
  r, work: TRect;
  defW, defH: Integer;
  TabsOpened: Boolean;
  ws: WideString;
begin
  //Wow64Enabled:= IsWindows64;

  // Do panel startup
  for i:= 0 to Panels.Count - 1 do
  begin
    if Panels.Items[i] is TCECustomDockableForm then
    begin
      TCECustomDockableForm(Panels.Items[i]).DoStartUp;
    end;
  end;

  // Populate menu items
  CELayoutItems.PopulateMenuItem(toolbarsMenuItem);
  CELayoutItems.PopulateMenuItem(ToolbarPopupMenu.Items);  

  // Load skins
  GetSkinsFromFolder(exePath + 'Skins\');
  SkinGroupItem.Recreate;

  // Load Sessions
  if FileExists(SettingsDirPath + 'sessions.xml') then
  GlobalSessions.LoadFromFile(SettingsDirPath + 'sessions.xml')
  else
  GlobalSessions.LoadFromFile(exePath + 'sessions.xml');
  SessionsToolbar.Recreate;
  
  // Set PerFolder Storage path
  GlobalFileViewSettings.StorageFilePath:= SettingsDirPath + 'perfolder.dat';

  // Load Settings
  GlobalFileViewSettings.BeginUpdate;
  try
    if FileExists(SettingsDirPath + 'settings.xml') then
    GlobalAppSettings.LoadFromFile(SettingsDirPath + 'settings.xml')
    else if FileExists(exePath + 'settings.xml') then
    GlobalAppSettings.LoadFromFile(exePath + 'settings.xml')
    else
    begin
      Settings.FirstRun:= true;
      GlobalAppSettings.LoadFromResource(hInstance, 'DEFAULT_SETTINGS_DATA');
      r.Left:= Settings.Left;
      r.Top:= Settings.Top;
      r.Right:= Settings.Left + Settings.Width;
      r.Bottom:= Settings.Top + Settings.Height;
      work:= Screen.MonitorFromRect(r, mdNearest).WorkareaRect;
      CalculateDefaultScale(MainForm.CurrentPPI, work.Width, work.Height,
        Settings.Width, Settings.Height,
        Settings.FirstRunScaleNum, Settings.FirstRunScaleDen);
      GlobalFileViewSettings.ScaleDefaultGeometry(
        Settings.FirstRunScaleNum, Settings.FirstRunScaleDen);
      Layouts.DefaultScaleNum:= Settings.FirstRunScaleNum;
      Layouts.DefaultScaleDen:= Settings.FirstRunScaleDen;
    end;
  finally
    GlobalFileViewSettings.EndUpdate(true);
  end;
  if Assigned(GlobalFileViewSettings) and Assigned(CEFolderPanel) then
    CEFolderPanel.FolderTree.ApplyViewFont(GlobalFileViewSettings.Font);
  // Claude: up to 1.09 this setting was "Single Instance Only", stored as
  // SingleInstance with the opposite meaning (CA-120).  Convert it once; the
  // next save writes only AllowMultipleWindows.
  if not GlobalAppSettings.HasStoredValue('MainForm', 'AllowMultipleWindows') and
     GlobalAppSettings.HasStoredValue('MainForm', 'SingleInstance') then
  begin
    Settings.AllowMultipleWindows:= not StrToBoolDef(
        GlobalAppSettings.GetStoredValue('MainForm', 'SingleInstance', 'True'), true);
  end;
  // "Start minimized to tray" only applies while the tray icon is shown,
  // otherwise there would be no way to bring the window back.
  fHiddenInTray:= Settings.StartInTray and TrayIcon.Active;
  // Claude: session groups (CA-114): is this window one of a saved group?
  GroupStartUp;
  // Claude: the first window starts the others now, so they load alongside it
  GroupStartOtherWindows;
  if GroupRestoring then
  GroupRestorePosition(fHiddenInTray)
  else
  Settings.ApplyPositionInfo(fHiddenInTray);
  if not fHiddenInTray then
  begin
    MainForm.Show;
  end;

  // Load Bookmarks
  CEBookmarkPanel.BookmarkMenuItems.Add(BookmarkToolbar.Items);
  CEBookmarkPanel.BookmarkMenuItems.Add(bookmarkMenuItem);
  if FileExists(SettingsDirPath + 'bookmarks.xml') then
  CEBookmarkPanel.BookmarksPath:= SettingsDirPath + 'bookmarks.xml'
  else
  CEBookmarkPanel.BookmarksPath:= exePath + 'bookmarks.xml';
  CEBookmarkPanel.LoadBookmarks;
  CEBookmarkPanel.BookmarksPath:= SettingsDirPath + 'bookmarks.xml';

  // Scale the bundled default layout whenever it is used (missing/corrupt
  // layout.xml or Restore Default Layout), even outside the first run.
  if not Settings.FirstRun then
  begin
    if GetDefaultMainFormSize(defW, defH) then
    begin
      work:= Screen.MonitorFromWindow(MainForm.Handle, mdNearest).WorkareaRect;
      CalculateDefaultScale(MainForm.CurrentPPI, work.Width, work.Height,
        defW, defH, Layouts.DefaultScaleNum, Layouts.DefaultScaleDen);
    end
    else
    begin
      Layouts.DefaultScaleNum:= MainForm.CurrentPPI;
      Layouts.DefaultScaleDen:= 96;
    end;
  end;

  // Load Layouts
  Layouts.AutoSave:= false;
  if FileExists(SettingsDirPath + 'layout.xml') then
  Layouts.LoadFromFile(SettingsDirPath + 'layout.xml')
  else
  Layouts.LoadFromFile(exePath + 'layout.xml');
  Layouts.LoadSettingsForToolbars;
  Layouts.FilePath:= SettingsDirPath + 'layout.xml';

  // Claude: a window of a saved group opens the tabs it had (CA-114)
  if GroupRestoring then
  TabsOpened:= GroupRestoreTabs
  else
  // "/session:<name>" (Sessions > Open in New Window): load that session
  TabsOpened:= GlobalSessions.LoadSessionFromCommandLine;
  if (ParamCount > 0) and not GroupRestoring then
  begin
    for i:= 1 to ParamCount do
    begin
      ws:= ws + ParamStr(i);
      if i < ParamCount then
      ws:= ws + ',';
    end;
    if HandleCmdParams(ws) then
    begin
      TabsOpened:= true;
    end;
  end;

  // Claude: On Startup is not used while windows are managed as a group; with
  // nothing to restore, the "at least one tab" step below opens a default tab
  if not TabsOpened and not GroupModeActive then
  begin
    case Settings.StartupType of
      stNormal: CEActions.act_tabs_addtab.Execute;
      stSession: GlobalSessions.LoadAutoSession;
      stLastSession: GlobalSessions.LoadLastTimeSession;
    end;
  end;

  // Atleast one tab has to be open
  if TabSet.TabCount = 0 then
  begin
    CEActions.act_tabs_addtab.Execute;
  end;

  // remember the tabs as opened, so an unchanged tab set can be recognised at exit
  GlobalSessions.MarkTabsBaseline;

  if Application.MainForm.AlphaBlendValue < 255 then
  Application.MainForm.AlphaBlend:= true;

  fIsReady:= true;

  // Start Update timer
  CEActions.UpdateTimer.Enabled:= true;



  // Testing stuff!!!
  if DebugHook <> 0 then
  begin

  end;
end;

{*------------------------------------------------------------------------------
  A delayed Startup code.
-------------------------------------------------------------------------------}
procedure TMainForm.StartUpTimerTimer(Sender: TObject);
begin
  StartUpTimer.Enabled:= false;
  EndUIUpdate;

  if GlobalPathCtrl.ActivePage is TCEFileViewPage then
  TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.SetFocus;

  if fHiddenInTray then
  begin
    // make sure nothing has shown the window during startup
    HideToTray(false);
  end;

  // Load Startup Stack
  CEStackPanel.LoadStartupStack;

  if Settings.AutoCheckUpdates then
  AutoUpdateTimer.Enabled:= true;
  
  // destroy curtain
  panel_curtain.Free;
  panel_curtain:= nil;

  // Claude: this window is up (CA-114)
  GroupWindowUp;
end;

{-------------------------------------------------------------------------------
  On AutoUpdateTimer.Timer
-------------------------------------------------------------------------------}
procedure TMainForm.AutoUpdateTimerTimer(Sender: TObject);
begin
  // Auto-update support was removed (revival); the timer is kept only because Main.dfm references it.
  AutoUpdateTimer.Enabled:= false;
end;

{*------------------------------------------------------------------------------
  Get's called before shutdown
-------------------------------------------------------------------------------}
procedure TMainForm.Shutdown;
var
  i: Integer;
begin
  // Claude: a Language Editor still open at exit gets no close event
  for i:= 0 to Screen.FormCount - 1 do
  begin
    if Screen.Forms[i] is TCEPoEditorForm then
    TCEPoEditorForm(Screen.Forms[i]).StoreLayout;
  end;

  if not ReadOnlySettings and SaveSettingsOnClose then
  begin
    if GlobalFileViewSettings.PerFolderSettings then
    GlobalFileViewSettings.SaveStorage;

    GlobalSessions.SaveToFile(SettingsDirPath + 'sessions.xml');

    Settings.UpdatePositionInfo;
    GlobalAppSettings.SaveToFile(SettingsDirPath + 'settings.xml');

    Layouts.SaveSettingsForToolbars;
    Layouts.SaveToFile(SettingsDirPath + 'layout.xml');
  end;
end;

{*------------------------------------------------------------------------------
  Save settings.xml right now, without waiting for the program to exit.
  Called after Options OK / Apply, so a changed option survives a hard kill
  (make stop, Task Manager, crash). Honors the same guards as Shutdown: nothing
  is written when the settings folder is read-only or when saving is switched
  off. The window position is refreshed first, as Shutdown does.
  Sessions, layout.xml and bookmarks are not touched here; they have their own
  save paths.
-------------------------------------------------------------------------------}
procedure TMainForm.SaveSettingsNow;
begin
  if not ReadOnlySettings and SaveSettingsOnClose then
  begin
    Settings.UpdatePositionInfo;
    GlobalAppSettings.SaveToFile(SettingsDirPath + 'settings.xml');
  end;
end;

{*------------------------------------------------------------------------------
  Restart the countdown for saving the window position and size.
  Moving or resizing a window produces a stream of events; the one-second
  timer fires only after the last one, so a drag causes a single write.
  Ignored while starting up or closing (Shutdown saves everything then).
-------------------------------------------------------------------------------}
procedure TMainForm.SchedulePositionSave;
begin
  if not fIsReady or fCEIsClosing then
  begin
    Exit;
  end;
  fPosSaveTimer.Enabled:= false;
  fPosSaveTimer.Enabled:= true;
end;

{*------------------------------------------------------------------------------
  Claude: rebuild all file view tabs after a file type change (CA-088).
  A rebuild frees every list item. If that happens while a rename box is open,
  the box keeps a pointer to a freed item, and the typed name can be applied to
  a different file or folder, or the program can crash. OkToDispatch is false
  while a file list or the Folders tree is renaming, dragging or showing a
  context menu; the timer then stays on and tries again.
-------------------------------------------------------------------------------}
procedure TMainForm.AssocTimerTick(Sender: TObject);
var
  i: Integer;
  item: TCESpTabItem;
begin
  if fCEIsClosing then
  begin
    fAssocTimer.Enabled:= false;
    Exit;
  end;
  if not ShellNotifyManager.OkToDispatch then
  begin
    Exit;
  end;

  // Off while working, so the message processing below cannot re-enter
  fAssocTimer.Enabled:= false;
  ForceIconCachRebuild;
  Application.ProcessMessages;
  // A rename may have started while messages were processed
  if not ShellNotifyManager.OkToDispatch then
  begin
    fAssocTimer.Enabled:= true;
    Exit;
  end;

  // Rebuild all fileview tabs
  for i:= 0 to TabSet.Items.Count - 1 do
  begin
    if TabSet.Items.Items[i] is TCESpTabItem then
    begin
      item:= TCESpTabItem(TabSet.Items.Items[i]);
      if item.Page is TCEFileViewPage then
      begin
        TCEFileViewPage(item.Page).FileView.Rebuild(true);
      end;
    end;
  end;
  // refresh foldertree
  CEFolderPanel.FolderTree.Refresh;
end;

{*------------------------------------------------------------------------------
  Position save timer. The window position is written to settings.xml only when
  the window is in an ordinary state: not minimized, not hidden in the tray and
  not full screen (the saved position must be the one to restore at the next start).
-------------------------------------------------------------------------------}
procedure TMainForm.PosSaveTimerTick(Sender: TObject);
begin
  fPosSaveTimer.Enabled:= false;
  if not fIsReady or fCEIsClosing or fHiddenInTray or fFullscreen or IsIconic(Handle) then
  begin
    Exit;
  end;
  SaveSettingsNow;
end;

{*------------------------------------------------------------------------------
  Windows sends WM_EXITSIZEMOVE once when a drag-move or drag-resize ends.
-------------------------------------------------------------------------------}
procedure TMainForm.WMExitSizeMove(var Message: TMessage);
begin
  inherited;
  SchedulePositionSave;
end;

{*------------------------------------------------------------------------------
  Get's called on MainForm Close.
-------------------------------------------------------------------------------}
procedure TMainForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Shutdown;
end;

{*------------------------------------------------------------------------------
  Claude: before CA exits, close a Language Editor that has unsaved changes.
  Closing it asks Yes / No / Cancel, the same as its own Close button. Returns
  False if the user cancels, and CA must then stay open. An editor with nothing
  to save is left alone.
-------------------------------------------------------------------------------}
function TMainForm.CloseUnsavedLanguageEditor: Boolean;
var
  i: Integer;
  form: TCEPoEditorForm;
begin
  Result:= true;
  for i:= Screen.FormCount - 1 downto 0 do
  begin
    if Screen.Forms[i] is TCEPoEditorForm then
    begin
      form:= TCEPoEditorForm(Screen.Forms[i]);
      if form.PoEditor.IsChanged then
      begin
        // CA may be minimized or in the tray, which hides the editor too
        MakeVisible;
        form.Show;
        form.BringToFront;
        form.Close;
        // still unsaved means the close was cancelled
        Result:= not form.PoEditor.IsChanged;
        Exit;
      end;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called on MainForm CloseQuery.
-------------------------------------------------------------------------------}
procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  h: HWND;
begin
  // Close options dialog
  if assigned(CEOptionsDialog) then
  CEOptionsDialog.Close;

  // Check if dialogs are present. If so, show a warning.
  h:= FindDialogWindow;
  if h <> 0 then
  begin
    BringWindowToTop(h);
    if WideMessageBox(h, _('Dialog found!'),
                      _('File operation might be still running!')+#13#10+_('Are you sure you want to quit?'),
                      MB_ICONQUESTION or MB_YESNO) <> idYes then
    begin      
      CanClose:= false;
      GroupCloseCancelled;
      Exit;
    end;
  end;

  // Claude: do this before anything is saved or closed, so Cancel changes nothing
  if not CloseUnsavedLanguageEditor then
  begin
    CanClose:= false;
    GroupCloseCancelled;
    Exit;
  end;

  // Claude: session groups (CA-114): save the group and close the other windows
  if not GroupBeforeClose then
  begin
    CanClose:= false;
    Exit;
  end;

  fCEIsClosing:= true;
  CEActions.UpdateTimer.Enabled:= false;

  if assigned(CEOptionsDialog) then
  begin
    CEOptionsDialog.Release;
    CEOptionsDialog:= nil;
  end;

  if GlobalPathCtrl.ActivePage is TCEFileViewPage then
  GlobalFileViewSettings.AssignColumnSettingsFrom(TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView);  

  // Other windows may have saved sessions.xml since we last looked: take over
  // their changes before ours go in, so the file keeps both.
  GlobalSessions.SyncFromDisk;

  if assigned(GlobalSessions.ActiveSession) then
  begin
    if GlobalSessions.AutoSave and not GlobalSessions.ActiveSessionIsHistory then
    GlobalSessions.SaveActiveSession;
  end;
  
  // History snapshots are for a plain (unnamed) tab set only. With a saved
  // session active, nothing goes to History; the session's name is recorded
  // in sessions.xml instead (see TCESessions.StoreActiveName).
  // A plain tab set that is still as it was when loaded adds nothing to History.
  if GlobalSessions.PlainTabSetActive and not GlobalSessions.TabsUnchangedSinceLoad then
  begin
    if GlobalSessions.AutoSaveHistory then
    GlobalSessions.AddHistorySession
    else if (Settings.StartupType = stLastSession) and not GroupModeActive then
    GlobalSessions.AddHistorySession(true);
  end;

  if GlobalPathCtrl.ActivePage is TCECustomTabPage then
  Layouts.SaveCurrentLayout;

  CanClose:= TabSet.CloseAllTabs;
  if not CanClose then
  begin
    CEActions.UpdateTimer.Enabled:= true;
    fCEIsClosing:= false;
    GroupCloseCancelled;
  end;
end;

{*------------------------------------------------------------------------------
  On Transparency popup
-------------------------------------------------------------------------------}
procedure TMainForm.TransparencyPopup(Sender: TTBCustomItem;
  FromLink: Boolean);
begin
  if not Self.AlphaBlend then
  Sender.Items[0].Checked:= true
  else
  begin
    case Self.AlphaBlendValue of
      255: Sender.Items[0].Checked:= true;
      229..254: Sender.Items[1].Checked:= true;
      204..228: Sender.Items[2].Checked:= true;
      178..203: Sender.Items[3].Checked:= true;
      153..177: Sender.Items[4].Checked:= true;
      127..152: Sender.Items[5].Checked:= true;
      102..126: Sender.Items[6].Checked:= true;
      76..101: Sender.Items[7].Checked:= true;
      51..75: Sender.Items[8].Checked:= true;
      0..50: Sender.Items[9].Checked:= true;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Set transparency
-------------------------------------------------------------------------------}
procedure TMainForm.TransparencyClick(Sender: TObject);
var
  i: Integer;
begin
  i:= TSpTBXItem(Sender).Tag;
  case i of
    0: begin
         Self.AlphaBlend:= false;
         Self.AlphaBlendValue:= 255;
       end;
    1..9: begin
            Self.AlphaBlendValue:= 255 - Round(25.5 * i);
            Self.AlphaBlend:= true;
          end;
  end;
end;

{*------------------------------------------------------------------------------
  Set Fullscreen
-------------------------------------------------------------------------------}
procedure TMainForm.SetFullscreen(const Value: Boolean);
begin
  fFullscreen:= Value;
  if fFullscreen then
  begin
    Self.Hide;
    try
      fOldWindowState:= Self.WindowState;
      Self.BorderStyle:= bsNone;
      if Self.WindowState = wsMaximized then
      Self.WindowState:= wsNormal;
      Self.WindowState:= wsMaximized;
    finally
      Self.Show;
    end;
  end
  else
  begin
    Self.BorderStyle:= bsSizeable;
    Self.WindowState:= fOldWindowState;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called on Form show
-------------------------------------------------------------------------------}
procedure TMainForm.FormShow(Sender: TObject);
begin
  // Claude: GitHub #45. Scaling changes during startup are not the user's doing.
  fDpiWarnArmed:= true;

  if fUpdatingCount > 1 then
  Exit;
  
  DockHostForm.DockServer.LeftDockPanel.DockManager.ResetBounds(true);
  DockHostForm.DockServer.TopDockPanel.DockManager.ResetBounds(true);
  DockHostForm.DockServer.BottomDockPanel.DockManager.ResetBounds(true);
  DockHostForm.DockServer.RightDockPanel.DockManager.ResetBounds(true);

  // TODO: SpTabSet is visible even when hidden bug. Make proper fix.
  if not TabSet.Visible then
  begin
    TabSet.Visible:= true;
    TabSet.Visible:= false;
  end;
end;

// Claude: GitHub #45. Windows changed this window's scaling (the setting was
// changed, or the window moved to a monitor with other scaling). Only post a
// message here: a message box must not open while the window is still resizing.
procedure TMainForm.FormAfterMonitorDpiChanged(Sender: TObject; OldDPI,
  NewDPI: Integer);
begin
  if fDpiWarnArmed and (not fDpiWarnPending) and (OldDPI <> NewDPI) then
  begin
    fDpiWarnPending:= true;
    PostMessage(Handle, WM_APP + 145, 0, 0);
  end;
end;

// Claude: GitHub #45. Ask for a restart, after every scaling change. Changes made
// while the box is already open do not stack up more boxes.
// Note: WideMessageBox takes the title first, then the message.
procedure TMainForm.WMDpiWarning(var Message: TMessage);
begin
  WideMessageBox(Handle, 'CubicAdventurer',
    _('The display scaling has changed.') + #13#10 +
    _('Please close and reopen CubicAdventurer.'),
    MB_ICONWARNING or MB_OK);
  fDpiWarnPending:= false;
end;

{*------------------------------------------------------------------------------
  Get Language List
-------------------------------------------------------------------------------}
procedure TMainForm.GetLanguageList;
var
  i: Integer;
  item: TSpTBXItem;
  sep: TSpTBXSeparatorItem;
begin
  fLanguageList.Clear;
  LanguageMenuItem.Clear;
  // Get Language List
  GetPOLanguageList(exePath + 'Locale\', 'default', fLanguageList);

  // Disable Language menu if there is no translations
  // Claude: and enable it again, as the editor can delete and create them
  LanguageMenuItem.Enabled:= fLanguageList.Count > 0;
  // Add default menu items
  item:= TSpTBXItem.Create(self);
  item.Caption:= _('English (default)');
  item.OnClick:= LanguageItemClick;
  item.Tag:= -1;
  LanguageMenuItem.Add(item);
  sep:= TSpTBXSeparatorItem.Create(self);
  LanguageMenuItem.Add(sep);
  // Loop through language list
  for i:= 0 to fLanguageList.Count - 1 do
  begin
    // Add language menu items
    item:= TSpTBXItem.Create(self);
    item.Caption:= fLanguageList.Names[i];
    item.OnClick:= LanguageItemClick;
    item.Tag:= i;
    LanguageMenuItem.Add(item);
  end;
end;

{*------------------------------------------------------------------------------
  Add a skin file to the SkinManager and remember which file the skin came from.
  Returns the skin name (the Name= value inside the file, which is not always the
  file name). The Display options page uses the file name to find the optional
  preview picture that sits next to the skin (same name, .png extension).
-------------------------------------------------------------------------------}
function TMainForm.AddSkinFile(const AFileName: string): string;
begin
  Result:= SkinManager.AddSkinFromFile(AFileName);
  if Result <> '' then
  begin
    if fSkinFiles = nil then
    begin
      fSkinFiles:= TStringList.Create;
      // skin names can contain spaces and dots; '|' cannot be part of a file path
      fSkinFiles.NameValueSeparator:= '|';
      fSkinFiles.CaseSensitive:= false;
    end;
    fSkinFiles.Values[Result]:= AFileName;
  end;
end;

{*------------------------------------------------------------------------------
  Get the file name a skin was loaded from. Returns an empty string for skins that
  have no file (Default) or if the name is unknown.
-------------------------------------------------------------------------------}
function TMainForm.GetSkinFileName(const ASkinName: string): string;
begin
  Result:= '';
  if fSkinFiles <> nil then
  begin
    Result:= fSkinFiles.Values[ASkinName];
  end;
end;

{*------------------------------------------------------------------------------
  Get Skins From folder
-------------------------------------------------------------------------------}
procedure TMainForm.GetSkinsFromFolder(AFolderPath: WideString);
var
  SearchRec: TSearchRec;
  list: TStrings;
  path: WideString;
  i: Integer;
begin
  AFolderPath:= IncludeTrailingPathDelimiter(AFolderPath);
  if DirectoryExists(AFolderPath) then
  begin
    list:= TStringList.Create;
    try
      path:= AFolderPath + '*.skn';
      if FindFirst(Path, faAnyFile, SearchRec) = 0 then
      begin
        try
          repeat
            if (SearchRec.Name <> '.') and (SearchRec.Name <> '..') then
            list.Add(SearchRec.Name);
          until FindNext(SearchRec) <> 0;
        finally
          FindClose(SearchRec);
        end;
      end;
      for i:= 0 to List.Count - 1 do
      begin
        path:= AFolderPath + list.Strings[i];
        if FileExists(path) then
        AddSkinFile(path);
      end;
    finally
      list.Free;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Convert custom toolbar actions
-------------------------------------------------------------------------------}
procedure TMainForm.ConvertCustomActions(Root: TTBCustomItem; Recursive:
    Boolean = true);

  procedure EnumItem(Item: TTBCustomItem);
  var
    chItem, newItem: TTBCustomItem;
    i, index: Integer;
  begin
    if assigned(Item) then
    begin
      for i:= 0 to Item.Count - 1 do
      begin
        chItem:= Item.Items[i];
        if chItem.Action is TCEToolbarAction then
        begin
          newItem:= TCEToolbarAction(chItem.Action).ItemClass.Create(Item);
          newItem.Action:= chItem.Action;
          index:= Item.IndexOf(chItem);
          FreeAndNil(chItem);
          Item.Insert(index, newItem);
        end;
        if Recursive then
        EnumItem(chItem);
      end;
    end;
  end;

begin
  EnumItem(Root);
end;

{-------------------------------------------------------------------------------
  DoCustomTranslate
-------------------------------------------------------------------------------}
procedure TMainForm.DoCustomTranslate;
begin
  // TabBar Left/Right arrow hints
  TCESpTabToolbar(TabSet.Toolbar).LeftArrow.Hint:= _('Show more tabs');
  TCESpTabToolbar(TabSet.Toolbar).RightArrow.Hint:= TCESpTabToolbar(TabSet.Toolbar).LeftArrow.Hint;

  // VSTools strings
  S_WARNING:= _('Warning');
  S_OPEN:= _('Open');

  STR_GROUPMODIFIEDHOUR:= _('Last hour');
  STR_GROUPMODIFIEDTODAY:= _('Last twenty-four hours');
  STR_GROUPMODIFIEDTHISWEEK:= _('This week');
  STR_GROUPMODIFIEDTWOWEEKS:= _('Two weeks ago');
  STR_GROUPMODIFIEDTHREEWEEKS:= _('Three weeks ago');
  STR_GROUPMODIFIEDMONTH:= _('A month ago');
  STR_GROUPMODIFIEDTWOMONTHS:= _('Two months ago');
  STR_GROUPMODIFIEDTHREEMONTHS:= _('Three months ago');
  STR_GROUPMODIFIEDFOURMONTHS:= _('Four months ago');
  STR_GROUPMODIFIEDFIVEMONTHS:= _('Five months ago');
  STR_GROUPMODIFIEDSIXMONTHS:= _('Six months ago');
  STR_GROUPMODIFIEDEARLIERTHISYEAR:= _('Earlier this year');
  STR_GROUPMODIFIEDLONGTIMEAGO:= _('A long time ago');

  STR_GROUPSIZEZERO:= _('Zero');
  STR_GROUPSIZETINY:= _('Tiny');
  STR_GROUPSIZESMALL:= _('Small');
  STR_GROUPSIZEMEDIUM:= _('Medium');
  STR_GROUPSIZELARGE:= _('Large');
  STR_GROUPSIZEGIGANTIC:= _('Gigantic');
  STR_GROUPSIZESYSFOLDER:= _('System Folders');
  STR_GROUPSIZEFOLDER:= _('Folders');

  STR_FILE_SIZE_IN_KB:= _('KB');
  STR_FILE_SIZE_IN_MB:= _('MB');
  STR_FILE_SIZE_IN_TB:= _('TB');
  STR_ZERO_KB:= '0 ' + STR_FILE_SIZE_IN_KB;
  STR_ONE_KB:= '1 ' + STR_FILE_SIZE_IN_KB;

  StatusBar.UpdateLabels(false);
  StatusBar.ShowLanguage(ActiveLanguage);
end;

{*------------------------------------------------------------------------------
  Initialize Language stuff
-------------------------------------------------------------------------------}
procedure TMainForm.InitLanguage;
begin
  GetLanguageList;
  // Add Ignore items
  CEGlobalTranslator.RegisterIgnoredClass(TFont);

  // Add Include items
  CEGlobalTranslator.UseIncludeList:= true;
  CEGlobalTranslator.IncludeInheritedAlso:= true;
  CEGlobalTranslator.IncludeClasses.Add(TAction);
  CEGlobalTranslator.IncludeClasses.Add(TSpTBXItem);
  CEGlobalTranslator.IncludeClasses.Add(TMenuItem);
  CEGlobalTranslator.IncludeClasses.Add(TSpTBXTabItem);
  CEGlobalTranslator.IncludeClasses.Add(TLabel);
  CEGlobalTranslator.IncludeClasses.Add(TButton);
  CEGlobalTranslator.IncludeClasses.Add(TCheckBox);
  CEGlobalTranslator.IncludeClasses.Add(TGroupBox);
  CEGlobalTranslator.IncludeClasses.Add(TSpTBXButton);
  CEGlobalTranslator.IncludeClasses.Add(TForm);
  CEGlobalTranslator.IncludeClasses.Add(TTBCustomDockableWindow);
  CEGlobalTranslator.IncludeClasses.Add(TRadioButton);
  CEGlobalTranslator.IncludeClasses.Add(TSpTBXCheckBox);
  CEGlobalTranslator.IncludeClasses.Add(TSpTBXGroupBox);
  CEGlobalTranslator.IncludeClasses.Add(TSpTBXRadioGroup);
  CEGlobalTranslator.IncludeClasses.Add(TSpTBXRadioButton);
  CEGlobalTranslator.IncludeClasses.Add(TSpTBXLabel);
  CEGlobalTranslator.IncludeClasses.Add(TSpTBXLabelItem);
  CEGlobalTranslator.IncludeClasses.Add(TTabSheet);

  //CEGlobalTranslator.IgnoredProperties.Add('Name'); <-- name is ignored always
  //CEGlobalTranslator.IgnoredProperties.Add('Category'); <-- hotkeys list shows the category for actions so keep it translated.
  CEGlobalTranslator.IgnoredProperties.Add('HelpKeyword');
  CEGlobalTranslator.IgnoredProperties.Add('ImeName');
  CEGlobalTranslator.RegisterIgnoredClassHandler(TSpTBXItem, MenuItemTranslateHandler);
end;

{*------------------------------------------------------------------------------
  Get's called when language menu is opened
-------------------------------------------------------------------------------}
procedure TMainForm.LanguageMenuItemPopup(Sender: TTBCustomItem; FromLink:
    Boolean);
var
  i: Integer;
  id: Integer;
begin
  GEtLanguageList;
  id:= fLanguageList.IndexOfName(ActiveLanguage);
  for i:= 0 to LanguageMenuItem.Count - 1 do
  begin
    if id = LanguageMenuItem.Items[i].Tag then
    LanguageMenuItem.Items[i].Checked:= true
    else
    LanguageMenuItem.Items[i].Checked:= false;
  end;
end;

{*------------------------------------------------------------------------------
  Get's called when language menu item is clicked
-------------------------------------------------------------------------------}
procedure TMainForm.LanguageItemClick(Sender: TObject);
var
  i: Integer;
begin
  i:= TTBItem(Sender).Tag;
  if (i = -1) or (i >= fLanguageList.Count) then
  begin
    ActiveLanguage:= '';
  end
  else
  begin
    ActiveLanguage:= fLanguageList.Names[i];
  end;
end;

{*------------------------------------------------------------------------------
  MenuItem Translate Handler
-------------------------------------------------------------------------------}
procedure TMainForm.MenuItemTranslateHandler(Obj:TObject; var IsIgnored:
    Boolean);
begin
  IsIgnored:= TSpTBXItem(Obj).Action <> nil;  
end;

// Claude: the Name= value in a skin file, or '' if it has none or cannot be read
function ReadSkinName(const AFileName: string): string;
var
  lines: TStringList;
begin
  Result:= '';
  lines:= TStringList.Create;
  try
    try
      lines.LoadFromFile(AFileName);
      Result:= lines.Values['Name '];
      if Result = '' then
      begin
        Result:= lines.Values['Name'];
      end;
      Result:= Trim(Result);
    except
      Result:= '';
    end;
  finally
    lines.Free;
  end;
end;

// Claude: true if both files can be read and hold the same bytes
function SameFileBytes(const AFile1, AFile2: string): Boolean;
var
  one, two: TMemoryStream;
begin
  one:= TMemoryStream.Create;
  two:= TMemoryStream.Create;
  try
    try
      one.LoadFromFile(AFile1);
      two.LoadFromFile(AFile2);
      Result:= (one.Size = two.Size) and CompareMem(one.Memory, two.Memory, one.Size);
    except
      Result:= false;
    end;
  finally
    two.Free;
    one.Free;
  end;
end;

// Claude: forget a theme that came from a file, so it can be read again (SpTBXLib
// ignores a name it already has). Built-in themes are left alone.
procedure TMainForm.ForgetSkinFile(const ASkinName: string);
var
  entry: TSpTBXSkinsListEntry;
  i: Integer;
begin
  if not SkinManager.SkinsList.TryGetValue(ASkinName, entry) or
      Assigned(entry.SkinClass) then
  begin
    Exit;
  end;
  // switch away first: SetSkin does nothing if the name is already current
  if SameText(SkinManager.CurrentSkinName, ASkinName) then
  begin
    SkinManager.SetSkin('Default');
  end;
  SkinManager.SkinsList.Remove(ASkinName);
  if fSkinFiles <> nil then
  begin
    i:= fSkinFiles.IndexOfName(ASkinName);
    if i >= 0 then
    begin
      fSkinFiles.Delete(i);
    end;
  end;
end;

// Claude: copy a theme file and its picture (if any) into the Skins folder, the
// only folder read at startup. Returns the file to load: the copy, or ASource if
// copying failed. Returns '' if the user chose not to replace an existing file.
function TMainForm.CopySkinToFolder(const ASource, ASkinName: string): string;
var
  folder, target, targetName, picSource, picTarget: string;
  changed: Boolean;
begin
  folder:= exePath + 'Skins\';
  // a theme already in the folder under another file name keeps that file
  target:= GetSkinFileName(ASkinName);
  if not SameText(ExtractFilePath(target), folder) then
  begin
    target:= folder + ExtractFileName(ASource);
  end;
  Result:= target;
  if SameText(ASource, target) then
  begin
    Exit;
  end;

  targetName:= '';
  changed:= not SameFileBytes(ASource, target);
  if changed and FileExists(target) then
  begin
    targetName:= ReadSkinName(target);
    if MessageDlg(Format(_('Replace "%s" (theme "%s") in the Skins folder?'),
        [ExtractFileName(target), targetName]), mtConfirmation,
        [mbYes, mbNo], 0) <> mrYes then
    begin
      Result:= '';
      Exit;
    end;
  end;

  ForceDirectories(folder);
  if changed and not Windows.CopyFile(PChar(ASource), PChar(target), false) then
  begin
    MessageDlg(_('The theme could not be copied to the Skins folder, so it will not be remembered after a restart.'),
        mtWarning, [mbOK], 0);
    Result:= ASource;
    Exit;
  end;

  picSource:= ChangeFileExt(ASource, '.png');
  picTarget:= ChangeFileExt(target, '.png');
  if FileExists(picSource) then
  begin
    Windows.CopyFile(PChar(picSource), PChar(picTarget), false);
  end
  else if changed then
  begin
    // an old picture would be wrong; Options > Display makes a new one
    SysUtils.DeleteFile(picTarget);
  end;

  // the replaced file held a different theme, which is now gone
  if (targetName <> '') and not SameText(targetName, ASkinName) then
  begin
    ForgetSkinFile(targetName);
  end;
end;

// Claude: switch to the theme another window chose. Its file is read again, so a
// newly loaded or changed theme is picked up too.
procedure TMainForm.ApplySharedSkin(const ASkinName, AFileName: string);
begin
  if (AFileName <> '') and FileExists(AFileName) then
  begin
    ForgetSkinFile(ASkinName);
    AddSkinFile(AFileName);
  end;
  SkinManager.SetSkin(ASkinName);
  SkinGroupItem.Recreate;
end;

{-------------------------------------------------------------------------------
  OpenSkin
  Claude: the chosen theme is copied into the Skins folder and loaded from there.
-------------------------------------------------------------------------------}
procedure TMainForm.OpenSkin;
var
  open: TOpenDialog;
  skinName, fileName: string;
  entry: TSpTBXSkinsListEntry;
begin
  open:= TOpenDialog.Create(nil);
  open.InitialDir:= exePath + 'Skins\';
  open.Filter:= 'Skin File|*.skn|All Files|*.*';
  try
    if not open.Execute then
    begin
      Exit;
    end;
    skinName:= ReadSkinName(open.FileName);
    if skinName = '' then
    begin
      Exit;
    end;
    if SkinManager.SkinsList.TryGetValue(skinName, entry) and
        Assigned(entry.SkinClass) then
    begin
      MessageDlg(Format(_('"%s" is a built-in theme, which a file cannot replace.'),
          [skinName]), mtInformation, [mbOK], 0);
    end
    else begin
      fileName:= CopySkinToFolder(open.FileName, skinName);
      if fileName = '' then
      begin
        Exit;
      end;
      ForgetSkinFile(skinName);
      skinName:= AddSkinFile(fileName);
    end;
    SkinManager.SetSkin(skinName);
    SkinGroupItem.Recreate;
  finally
    open.Free;
  end;
end;

{*------------------------------------------------------------------------------
  Set Language
-------------------------------------------------------------------------------}
procedure TMainForm.SetActiveLanguage(const Value: WideString);
var
  ws: WideString;
begin
  ws:= fLanguageList.Values[Value];
  if ws = '' then
  begin
    CEGlobalTranslator.ResetToOld(false);
    fActiveLanguage:= '';
    DoCustomTranslate;
  end
  else
  begin
    CEGlobalTranslator.LoadPOFromFile(ws);
    TranslateUI(self);
    fActiveLanguage:= Value;
    DoCustomTranslate;
  end;
end;

{*------------------------------------------------------------------------------
  Handle suspend events
-------------------------------------------------------------------------------}
procedure TMainForm.WMPowerBroadcast(var Message: TMessage);
begin
  case Message.WParam of
    PBT_APMSUSPEND: begin
      Layouts.SaveSettingsForToolbars;
      Layouts.SaveCurrentLayout;
      Layouts.SaveToFile(SettingsDirPath + 'layout.xml');
    end;
  end;
  Message.Result:= 1;
  inherited;
end;

{*------------------------------------------------------------------------------
  On Device Change (CD Insert/Eject)
-------------------------------------------------------------------------------}
procedure TMainForm.WMDeviceChange(var Message: TMessage);
begin
  inherited;

  if not fIsReady then
  Exit;

  if (Message.wParam = $8000) or (Message.wParam = $8004) then
  begin
    //CEActions.act_navi_refresh.Execute;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: switch CA to the language now open in the Language Editor, the same as
  choosing it under View > Language. The list is read again first, because the
  language may have just been created. An unknown name changes nothing.
--------------------------------------------------------------------------------}
procedure TMainForm.UseEditorLanguage(const AName: WideString);
begin
  if (AName = '') or (AName = ActiveLanguage) then
  Exit;
  GetLanguageList;
  if fLanguageList.Values[AName] <> '' then
  ActiveLanguage:= AName;
end;

{-------------------------------------------------------------------------------
  Claude: a language file was deleted in the Language Editor. If CA was using
  that language, switch to English; then rebuild the View > Language menu.
--------------------------------------------------------------------------------}
procedure TMainForm.ForgetLanguage(const AName: WideString);
begin
  if AName = ActiveLanguage then
  ActiveLanguage:= '';
  GetLanguageList;
end;

{-------------------------------------------------------------------------------
  Translate UI
--------------------------------------------------------------------------------}
procedure TMainForm.TranslateUI(Sender: TObject);
begin
  BeginUIUpdate;
  CEGlobalTranslator.TranslatedCount:= 0;

  if Sender is TCEPoEditor then
  begin
    if fActiveLanguage <> '' then
    CEGlobalTranslator.LoadPOFromFile(fLanguageList.Values[fActiveLanguage]);
  end;

  if CEGlobalTranslator.IsTranslated then
  CEGlobalTranslator.ReTranslateAll
  else
  begin
    CEGlobalTranslator.TranslateComponent(Self);
  end;
  CEGlobalTranslator.TranslateComponent(CEQuickViewPanel.QuickView);
  // Claude: after Apply in the Language Editor, also refresh the text set from code
  if Sender is TCEPoEditor then
  DoCustomTranslate;
  EndUIUpdate;
end;

{-------------------------------------------------------------------------------
  Make MainForm visible

  Brings the window back from the tray or the taskbar and puts it in front.
  The first show after "Start minimized to tray" goes through Visible, so the
  form's OnShow handling runs as it would for a normal start.
-------------------------------------------------------------------------------}
procedure TMainForm.MakeVisible;
begin
  if fHiddenInTray then
  begin
    fHiddenInTray:= false;
    if not Visible then
    begin
      Visible:= true;
    end
    else if IsIconic(Handle) then
    begin
      ShowWindow(Handle, SW_RESTORE);
    end
    else
    begin
      ShowWindow(Handle, SW_SHOW);
    end;
  end
  else if IsIconic(Handle) then
  begin
    ShowWindow(Handle, SW_RESTORE);
  end;
  SetForegroundWindow(Handle);
end;

{-------------------------------------------------------------------------------
  Set Path In Title
-------------------------------------------------------------------------------}
procedure TMainForm.SetPathInTitle(const Value: Boolean);
begin
  if fPathInTitle <> value then
  begin
    fPathInTitle:= Value;
    if fPathInTitle then
    begin
      Caption:= GlobalPathCtrl.GlobalPathCaption;
      Application.Title:= Caption;
      TrayIcon.Hint:= 'CubicAdventurer: ' + GlobalPathCtrl.GlobalPathCaption;
    end
    else
    begin
      UpdateTitle;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: when this program was built, as local time. The linker stamps it into
  the program's own header; the file date is used if that stamp is not a real one.
-------------------------------------------------------------------------------}
function BuildDateTimeStr: string;
const
  FirstValidStamp = 1577836800;  // 2020-01-01
var
  nt: PImageNtHeaders;
  built: TDateTime;
begin
  nt:= PImageNtHeaders(PByte(HInstance) + PImageDosHeader(HInstance)^._lfanew);
  if nt^.FileHeader.TimeDateStamp >= FirstValidStamp then
  begin
    built:= UnixToDateTime(nt^.FileHeader.TimeDateStamp, false);
  end
  else if not FileAge(ParamStr(0), built) then
  begin
    Result:= 'build date unknown';
    Exit;
  end;
  Result:= 'built ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', built);
end;

procedure TMainForm.SetShowDebugInfo(const Value: Boolean);
begin
  if fShowDebugInfo <> Value then
  begin
    fShowDebugInfo:= Value;
    UpdateTitle;
  end;
end;

{*------------------------------------------------------------------------------
  Window title when "Show Path in Title bar" is off: the program name and
  version, with the name of the active saved session in front of it
  ("Entertain Me - CubicAdventurer v1.04"), so that several windows can be told
  apart in the taskbar previews. A plain tab set (also one loaded from History)
  gets no session name. The separator is a plain hyphen on purpose. Does nothing
  while the path is shown in the title.
-------------------------------------------------------------------------------}
procedure TMainForm.UpdateTitle;
var
  s: string;
begin
  if fPathInTitle then
  begin
    Exit;
  end;
  s:= GetAppTitleStr;
  if assigned(GlobalSessions) and assigned(GlobalSessions.ActiveSession) and not GlobalSessions.ActiveSessionIsHistory then
  begin
    s:= GlobalSessions.ActiveSession.Name + ' - ' + s;
  end;
  if fShowDebugInfo then
  begin
    s:= s + ' (' + BuildDateTimeStr + ')';
  end;
  Caption:= s;
  Application.Title:= s;
  // the tray icon tip follows the title, so several tray icons can be told apart
  TrayIcon.Hint:= s;
end;

{*------------------------------------------------------------------------------
  Handle WMShellNotify messages
-------------------------------------------------------------------------------}
procedure TMainForm.WMShellNotify(var Msg: TMessage);
var
  ShellEventList: TVirtualShellEventList;
  ShellEvent: TVirtualShellEvent;
  List: TList;
  i, Count, i2: Integer;
  item: TCESpTabItem;
begin
  ShellEventList:= TVirtualShellEventList(Msg.wParam);
  List:= ShellEventList.LockList;
  try
    Count:= List.Count;
    for i:= 0 to Count - 1 do
    begin
      ShellEvent:= TVirtualShellEvent(List.Items[i]);
      case ShellEvent.ShellNotifyEvent of
        vsneAssoccChanged: begin
          // Claude: do not rebuild here; a rename may be open (see AssocTimerTick)
          fAssocTimer.Enabled:= true;
        end;

        vsneDriveRemoved, vsneMediaRemoved: begin
          // Clear all tabs using removed drive
          i2:= 0;
          while i2 < TabSet.Items.Count do
          begin
            if TabSet.Items.Items[i2] is TCESpTabItem then
            begin
              item:= TCESpTabItem(MainForm.TabSet.Items.Items[i2]);
              if item.Page is TCEFileViewPage then
              begin
                if TCEFileViewPage(item.Page).FileView.RootFolderNamespace.IsParentByPIDL(ShellEvent.PIDL1, false) then
                begin
                  if item.CloseTab then
                  begin
                    i2:= i2 - 1;
                  end;
                end;
              end;
            end;            
            i2:= i2 + 1;
          end;
        end;

        vsneUpdateDir: begin
          // refresh recycle bin empty state
          CERecycleBinCtrl.QueIsEmptyCheck;
        end;
      end;
    end;
  finally
    ShellEventList.UnlockList;
    ShellEventList.Release;
  end;
end;

{*------------------------------------------------------------------------------
  The skin changed (CA-123). The file views get their colors from the skin when
  "Use colors from theme" is on, so have them apply their settings again. Nothing
  happens while the program is only trying skins for preview pictures, or before
  the views exist (they take the colors when they are made).
-------------------------------------------------------------------------------}
procedure TMainForm.WMSpSkinChange(var Message: TMessage);
begin
  // the theme is applied now, so there is no pending choice any more
  CE_PendingSkinName:= '';
  if CE_SkinColorsPaused then
  begin
    Exit;
  end;
  GroupThemeChanged;
  if Assigned(GlobalFileViewSettings) and Assigned(CEFolderPanel) then
  begin
    GlobalFileViewSettings.SendChanges;
  end;
end;

{-------------------------------------------------------------------------------
  Handle WM_SysCommand (fix Vista issues)
-------------------------------------------------------------------------------}
procedure TMainForm.WMSyscommand(var Message: TWmSysCommand);
begin
  case (Message.CmdType and $FFF0) of
    SC_MINIMIZE:
    begin
      if TrayIcon.Active and Settings.MinimizeToTray then
      begin
        HideToTray(true);
      end
      else
      begin
        ShowWindow(Handle, SW_MINIMIZE);
      end;
      Message.Result:= 0;
    end;
    SC_RESTORE:
    begin
      if fHiddenInTray then
      begin
        MakeVisible;
      end
      else
      begin
        ShowWindow(Handle, SW_RESTORE);
      end;
      Message.Result:= 0;
    end;
    SC_CLOSE:
    begin
      if TrayIcon.Active and Settings.CloseToTray then
      begin
        HideToTray(false);
      end
      else
      begin
        Self.Close;
      end;
      Message.Result:= 0;
    end
  else
    inherited;
  end;
end;

{-------------------------------------------------------------------------------
  On Shortcut
-------------------------------------------------------------------------------}
procedure TMainForm.FormShortCut(var Msg: TWMKey; var Handled: Boolean);

  function DoExecuteAction(AShortcut: TShortcut; AActionList: TActionList): Boolean;
  var
    i,i2: Integer;
    action: TAction;
  begin
    Result:= false;
    if assigned(AActionList) then
    begin
      for i:= 0 to AActionList.ActionCount-1 do
      begin
        action:= TAction(AActionList.Actions[i]);
        if action.ShortCut = AShortcut then
        begin
          if ExecuteShortcut(action) then
          begin
            Result:= true;
            break;
          end;
        end
        else
        begin
          for i2:= 0 to action.SecondaryShortCuts.Count - 1 do
          begin
            if TShortCut(NativeInt(action.SecondaryShortCuts.Objects[i2])) = AShortcut then
            begin
              if ExecuteShortcut(action) then
              begin
                Result:= true;
                break;
              end;
            end;
          end;
        end;
      end;
    end;
  end;

var
  AShortcut: TShortcut;
begin
  Handled:= false;
  AShortcut:= Shortcut(Msg.CharCode, KeyDataToShiftState(Msg.KeyData));

  if assigned(GlobalPathCtrl.ActivePage) then
  Handled:= DoExecuteAction(AShortcut, TCECustomTabPage(GlobalPathCtrl.ActivePage).PageActionList);
  if not Handled then
  Handled:= DoExecuteAction(AShortcut, CEActions.ActionList);
end;

{-------------------------------------------------------------------------------
  Handle TabSet.OleDrop
-------------------------------------------------------------------------------}
procedure TMainForm.HandleTabSetOleDrop(ASender: TCESpTabSet; ADropTab:
    TCESpTabItem; const dataObj: IDataObject; grfKeyState: Longint; pt: TPoint;
    var dwEffect: Longint; var hr: HResult);
var
  hd: TCommonShellIDList;
  i: Integer;
begin
  // open new tab(s)
  if not assigned(ADropTab) and assigned(dataObj) then
  begin
    dwEffect:= DROPEFFECT_LINK;
    hd:= TCommonShellIDList.Create;
    try
      hd.LoadFromDataObject(dataObj);
      for i:= 0 to hd.PIDLCount-1 do
      begin
        OpenPIDLInTab(TabSet, hd.AbsolutePIDL(i), TabSet.Settings.OpenTabSelect);
      end;
    finally
      hd.Free;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Set Lock Toolbars
-------------------------------------------------------------------------------}
procedure TMainForm.SetLockToolbars(const Value: Boolean);
var
  i: Integer;
begin
  fLockToolbars:= Value;
  for i:= 0 to CEToolbarDocks.OuterDocks.Count-1 do
  begin
    TTBDock(CEToolbarDocks.OuterDocks.Items[i]).AllowDrag:= not fLockToolbars;
  end;
  for i:= 0 to CEToolbarDocks.InnerDocks.Count-1 do
  begin
    TTBDock(CEToolbarDocks.InnerDocks.Items[i]).AllowDrag:= not fLockToolbars;
  end;
end;

{-------------------------------------------------------------------------------
  Toggle Visibility (Restore/Minimize)

  Hidden in the tray or minimized to the taskbar: bring the window back.
  Otherwise hide it to the tray (Minimize to tray) or minimize it.
-------------------------------------------------------------------------------}
procedure TMainForm.ToggleVisibility;
begin
  if fHiddenInTray or IsIconic(Handle) then
  begin
    MakeVisible;
  end
  else if TrayIcon.Active and Settings.MinimizeToTray then
  begin
    HideToTray(true);
  end
  else
  begin
    ShowWindow(Handle, SW_MINIMIZE);
  end;
end;

{-------------------------------------------------------------------------------
  Hide MainForm to the tray

  Plain Win32 calls. The main form owns the taskbar button
  (Application.MainFormOnTaskbar), so hiding the form also removes its taskbar
  button. With AMinimizeFirst the form is minimized before it is hidden, so
  restoring it returns to the previous state (normal or maximized).
-------------------------------------------------------------------------------}
procedure TMainForm.HideToTray(AMinimizeFirst: Boolean);
begin
  if AMinimizeFirst then
  begin
    ShowWindow(Handle, SW_MINIMIZE);
  end;
  ShowWindow(Handle, SW_HIDE);
  fHiddenInTray:= true;
end;

{-------------------------------------------------------------------------------
  On TrayIcon.Click
-------------------------------------------------------------------------------}
procedure TMainForm.TrayIconClick(Sender: TObject; Button: TMouseButton; Shift:
    TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  ToggleVisibility;
end;

{-------------------------------------------------------------------------------
  On TrayIcon.MouseUp
-------------------------------------------------------------------------------}
procedure TMainForm.TrayIconMouseUp(Sender: TObject; Button: TMouseButton;
    Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (MainForm.WindowState = wsNormal) then
  MakeVisible;
end;

{-------------------------------------------------------------------------------
  On WM_Hotkey Message
-------------------------------------------------------------------------------}
procedure TMainForm.WMHotkey(var Message: TMessage);
begin
  CEActions.GlobalHotkeys.ExecuteHotkey(Message.WParam);
  inherited;
end;

{-------------------------------------------------------------------------------
  On sub_closed_tab_list.Popup
-------------------------------------------------------------------------------}
procedure TMainForm.sub_closed_tab_listPopup(Sender: TTBCustomItem; FromLink:
    Boolean);
begin
  TabSet.PopulateUndoList(Sender);
end;

{-------------------------------------------------------------------------------
  On TabPopupMenu.Popup
-------------------------------------------------------------------------------}
procedure TMainForm.TabPopupMenuPopup(Sender: TObject);
begin
  sub_closed_tab_list.Enabled:= TabSet.CanUndoTabClose;
  CEActions.UpdateAll;
end;

{-------------------------------------------------------------------------------
  On TMainForm.Resize
-------------------------------------------------------------------------------}
procedure TMainForm.TntFormResize(Sender: TObject);
begin
  // resize curtain
  if assigned(panel_curtain) then
  panel_curtain.BoundsRect:= ClientRect;
  SchedulePositionSave;
end;

{-------------------------------------------------------------------------------
  On TrayPopupMenu.Popup

  Rebuilt on every popup: Show / Hide main window (default item), separator,
  Exit. The first item does what a left click on the icon does, so its caption
  follows the window state.
-------------------------------------------------------------------------------}
procedure TMainForm.TrayPopupMenuPopup(Sender: TObject);
var
  item: TSpTBXItem;
begin
  TrayPopupMenu.Items.Clear;
  // show or hide main window
  item:= TSpTBXItem.Create(TrayPopupMenu);
  if fHiddenInTray or IsIconic(Handle) then
  begin
    item.Caption:= _('Show main window');
  end
  else
  begin
    item.Caption:= _('Hide main window');
  end;
  item.Options:= [tboDefault];
  item.OnClick:= TrayToggleClick;
  TrayPopupMenu.Items.Add(item);
  // separator
  TrayPopupMenu.Items.Add(TSpTBXSeparatorItem.Create(TrayPopupMenu));
  // exit
  item:= TSpTBXItem.Create(TrayPopupMenu);
  item.Action:= CEActions.act_gen_exit;
  TrayPopupMenu.Items.Add(item);
end;

{-------------------------------------------------------------------------------
  On "Show main window" / "Hide main window" in the tray menu: same as a left
  click on the tray icon
-------------------------------------------------------------------------------}
procedure TMainForm.TrayToggleClick(Sender: TObject);
begin
  ToggleVisibility;
end;

{-------------------------------------------------------------------------------
  On WM_APPCOMMAND message
-------------------------------------------------------------------------------}
procedure TMainForm.WMAppCommand(var Message: TWMAppCommand);
begin
  Message.Result:= 1;
  case Message.Cmd of
    APPCOMMAND_BROWSER_BACKWARD: CEActions.act_navi_back.Execute;
    APPCOMMAND_BROWSER_FORWARD: CEActions.act_navi_forward.Execute;
    APPCOMMAND_BROWSER_SEARCH: CEActions.act_navi_filesearch.Execute;
    else
    begin
      Message.Result:= 0;
      inherited;
    end;
  end;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  Create an instance of TMainFormSettings
-------------------------------------------------------------------------------}
constructor TMainFormSettings.Create;
begin
  inherited;
  fLeft:= 50;
  fTop:= 50;
  fHeight:= 540;
  FirstRunScaleNum:= 96;
  FirstRunScaleDen:= 96;
  fWidth:= 960;
  fShowCmd:= 1;
  fStartupType:= stNormal;
  fMinimizeToTray:= false;
  fCloseToTray:= false;
  fStartInTray:= false;
  fAllowMultipleWindows:= false; // one window at a time, as in 0.98 to 1.02
  fExitOnLastTabClose:= false;
  fAutoCheckUpdates:= false;
  fWow64Enabled:= false;
end;
{-------------------------------------------------------------------------------
  Get PositionInfo
-------------------------------------------------------------------------------}
procedure TMainFormSettings.UpdatePositionInfo;
var
  Placement: TWindowPlacement;
  r: TRect;
begin
  Placement.Length := SizeOf(TWindowPlacement);
  GetWindowPlacement(MainForm.Handle, @Placement);
  r:= Placement.rcNormalPosition;
  Left:= r.Left;
  Top:= r.Top;
  Width:= Max(r.Right - r.Left, 50);
  Height:= Max(r.Bottom - r.Top, 50);
  ShowCmd:= Placement.showCmd;
end;

const
  CA_PROCESS_QUERY_LIMITED_INFORMATION = $1000;
  // horizontal step between stacked windows, in pixels (see CascadeFromOtherWindow)
  CA_CASCADE_DX = 150;

function CA_QueryProcessImageName(hProcess: THandle; dwFlags: DWORD; lpExeName: PWideChar;
    var lpdwSize: DWORD): BOOL; stdcall; external kernel32 name 'QueryFullProcessImageNameW';

type
  TOtherWindowSearch = record
    Found: Boolean;
    Place: TWindowPlacement;
  end;
  POtherWindowSearch = ^TOtherWindowSearch;

{-------------------------------------------------------------------------------
  Is Wnd the main window of another running copy of this program (not this
  window)?  Class names such as TMainForm are common, so the program is checked too.
-------------------------------------------------------------------------------}
function IsOtherCopyWindow(Wnd: HWND): Boolean;
var
  cls: array[0..255] of Char;
  pid: DWORD;
  proc: THandle;
  buf: array[0..MAX_PATH] of Char;
  len: DWORD;
begin
  Result:= false;
  if Wnd = MainForm.Handle then
  begin
    Exit;
  end;
  if (GetClassName(Wnd, cls, Length(cls)) = 0) or (string(cls) <> MainForm.ClassName) then
  begin
    Exit;
  end;
  GetWindowThreadProcessId(Wnd, pid);
  proc:= OpenProcess(CA_PROCESS_QUERY_LIMITED_INFORMATION, false, pid);
  if proc = 0 then
  begin
    Exit;
  end;
  try
    len:= Length(buf);
    Result:= CA_QueryProcessImageName(proc, 0, buf, len) and SameText(string(buf), ParamStr(0));
  finally
    CloseHandle(proc);
  end;
end;

{-------------------------------------------------------------------------------
  EnumWindows callback: is this a visible main window of another running copy of
  this program?  If so, remember its placement and stop.  The first one found is
  the topmost, so a third window cascades from the second.
-------------------------------------------------------------------------------}
function EnumOtherWindowsProc(Wnd: HWND; Param: LPARAM): BOOL; stdcall;
var
  search: POtherWindowSearch;
begin
  Result:= true;
  search:= POtherWindowSearch(Param);
  if IsWindowVisible(Wnd) and IsOtherCopyWindow(Wnd) then
  begin
    search.Place.Length:= SizeOf(TWindowPlacement);
    if GetWindowPlacement(Wnd, @search.Place) then
    begin
      search.Found:= true;
      Result:= false;
    end;
  end;
end;

type
  TCloseList = record
    Count: Integer;
    Wnds: array[0..63] of HWND;
  end;
  PCloseList = ^TCloseList;

{-------------------------------------------------------------------------------
  EnumWindows callback: collect every other copy's main window (hidden ones
  too, such as a window sitting in the tray).
-------------------------------------------------------------------------------}
function EnumCloseListProc(Wnd: HWND; Param: LPARAM): BOOL; stdcall;
var
  list: PCloseList;
begin
  list:= PCloseList(Param);
  if (list.Count <= High(list.Wnds)) and IsOtherCopyWindow(Wnd) then
  begin
    list.Wnds[list.Count]:= Wnd;
    Inc(list.Count);
  end;
  Result:= true;
end;

{-------------------------------------------------------------------------------
  Close Other Windows (File > Exit All)

  Asks every other window of this program to close, as if its Close button had
  been used, so each saves its own session and settings. WM_CLOSE (not the
  title bar's Close command) is used so that a window set to "close to tray"
  really closes. Then waits, for up to 10 seconds, until they are gone, so
  that two windows do not write sessions.xml at the same moment.
-------------------------------------------------------------------------------}
procedure TMainForm.CloseOtherWindows;
var
  list: TCloseList;
  i: Integer;
  waited: Integer;
  anyLeft: Boolean;
begin
  list.Count:= 0;
  EnumWindows(@EnumCloseListProc, LPARAM(@list));
  for i:= 0 to list.Count - 1 do
  begin
    PostMessage(list.Wnds[i], WM_CLOSE, 0, 0);
  end;
  waited:= 0;
  repeat
    anyLeft:= false;
    for i:= 0 to list.Count - 1 do
    begin
      if IsWindow(list.Wnds[i]) then
      begin
        anyLeft:= true;
      end;
    end;
    if anyLeft then
    begin
      Sleep(50);
      Inc(waited, 50);
    end;
  until not anyLeft or (waited >= 10000);
end;

{-------------------------------------------------------------------------------
  Stack a new window above and to the right of the one already open
  When another window of this program is showing, the saved position would put
  the new window exactly on top of it.  Place it CA_CASCADE_DX pixels to the
  right of that window and one title bar height higher (the other window's real
  position, not the one saved at its last exit), so every title bar stays
  readable and a wide screen is used well.  When the new window would not fit on
  the screen (past the right edge or above the top), start again at the top-left
  corner of the work area.
-------------------------------------------------------------------------------}
procedure CascadeFromOtherWindow(var R: TRect);
var
  search: TOtherWindowSearch;
  off, w, h: Integer;
  work: TRect;
  other: TRect;
begin
  search.Found:= false;
  EnumWindows(@EnumOtherWindowsProc, LPARAM(@search));
  if not search.Found or (search.Place.showCmd = SW_SHOWMAXIMIZED) then
  begin
    Exit;
  end;
  other:= search.Place.rcNormalPosition;
  off:= GetSystemMetrics(SM_CYCAPTION) + GetSystemMetrics(SM_CYSIZEFRAME);
  w:= R.Right - R.Left;
  h:= R.Bottom - R.Top;
  R.Left:= other.Left + CA_CASCADE_DX;
  R.Top:= other.Top - off;
  R.Right:= R.Left + w;
  R.Bottom:= R.Top + h;
  work:= Screen.MonitorFromRect(R, mdNearest).WorkareaRect;
  if (R.Right > work.Right) or (R.Top < work.Top) or (R.Bottom > work.Bottom) then
  begin
    R.Left:= work.Left;
    R.Top:= work.Top;
    R.Right:= R.Left + w;
    R.Bottom:= R.Top + h;
  end;
end;

{-------------------------------------------------------------------------------
  SetP ositionInfo
-------------------------------------------------------------------------------}
procedure TMainFormSettings.ApplyPositionInfo(AHideForm: Boolean = false; ACascade: Boolean = true);
var
  Placement: TWindowPlacement;
  r: TRect;
  work: TRect;
  w, h: Integer;
begin
  r.Left:= Left;
  r.Top:= Top;
  if FirstRun and (MainForm <> nil) then
  begin
    // The embedded defaults are scaled once to the display DPI, capped to fit
    // the work area; saved windows keep their stored pixel size.
    r.Left:= MulDiv(Left, FirstRunScaleNum, FirstRunScaleDen);
    r.Top:= MulDiv(Top, FirstRunScaleNum, FirstRunScaleDen);
    w:= Max(MulDiv(Width, FirstRunScaleNum, FirstRunScaleDen), 50);
    h:= Max(MulDiv(Height, FirstRunScaleNum, FirstRunScaleDen), 50);
    r.Right:= r.Left + w;
    r.Bottom:= r.Top + h;
    work:= Screen.MonitorFromRect(r, mdNearest).WorkareaRect;
    if w > work.Width then
      w:= work.Width;
    if h > work.Height then
      h:= work.Height;
    if r.Left + w > work.Right then
      r.Left:= work.Right - w;
    if r.Top + h > work.Bottom then
      r.Top:= work.Bottom - h;
    if r.Left < work.Left then
      r.Left:= work.Left;
    if r.Top < work.Top then
      r.Top:= work.Top;
    r.Right:= r.Left + w;
    r.Bottom:= r.Top + h;
  end
  else
  begin
    r.Right:= Left + Max(Width, 50);
    r.Bottom:= Top + Max(Height, 50);
  end;
  // Claude: a window of a saved group goes exactly where it was (CA-114)
  if ACascade then
  CascadeFromOtherWindow(r);
  Placement.Length := SizeOf(TWindowPlacement);
  GetWindowPlacement(MainForm.Handle, @Placement);
  Placement.rcNormalPosition:= r;
  if AHideForm then
  Placement.showCmd:= SW_HIDE
  else
  Placement.showCmd:= ShowCmd;
  if Placement.showCmd = SW_SHOWMINIMIZED then
  Placement.showCmd:= SW_SHOWNORMAL;
  SetWindowPlacement(MainForm.Handle, @Placement);
end;

{-------------------------------------------------------------------------------
  Get/Set AlphaBlend value
-------------------------------------------------------------------------------}
function TMainFormSettings.GetAlphaBlend: Integer;
begin
  Result:= MainForm.AlphaBlendValue;
end;
procedure TMainFormSettings.SetAlphaBlend(const Value: Integer);
begin
  MainForm.AlphaBlendValue:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set Language
-------------------------------------------------------------------------------}
function TMainFormSettings.GetLanguage: WideString;
begin
  Result:= MainForm.ActiveLanguage;
end;
procedure TMainFormSettings.SetLanguage(const Value: WideString);
begin
  MainForm.ActiveLanguage:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set Skin
-------------------------------------------------------------------------------}
function TMainFormSettings.GetSkin: string;
begin
  Result:= SkinManager.CurrentSkinName;
end;
procedure TMainFormSettings.SetSkin(const Value: string);
begin
  SkinManager.SetSkin(Value);
end;

{-------------------------------------------------------------------------------
  Get/Set UseSkinColors (CA-123, Options > Display "Use colors from theme").
  The value lives in CE_SkinColors; the file views pick it up when they apply
  their settings (the Display page asks them to after changing it).
-------------------------------------------------------------------------------}
function TMainFormSettings.GetUseSkinColors: Boolean;
begin
  Result:= CE_UseSkinColors;
end;
procedure TMainFormSettings.SetUseSkinColors(const Value: Boolean);
begin
  CE_UseSkinColors:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set ShowHint
-------------------------------------------------------------------------------}
function TMainFormSettings.GetShowHint: Boolean;
begin
  Result:= MainForm.ShowHint;
end;
procedure TMainFormSettings.SetShowHint(const Value: Boolean);
begin
  MainForm.ShowHint:= Value;
end;

// Claude: Options > General > Show debug info
function TMainFormSettings.GetShowDebugInfo: Boolean;
begin
  Result:= MainForm.fShowDebugInfo;
end;

procedure TMainFormSettings.SetShowDebugInfo(const Value: Boolean);
begin
  MainForm.SetShowDebugInfo(Value);
end;

{-------------------------------------------------------------------------------
  Get/Set PathInTitle
-------------------------------------------------------------------------------}
function TMainFormSettings.GetPathInTitle: Boolean;
begin
  Result:= MainForm.PathInTitle;
end;
procedure TMainFormSettings.SetPathInTitle(const Value: Boolean);
begin
  MainForm.PathInTitle:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set AlwaysOnTop
-------------------------------------------------------------------------------}
function TMainFormSettings.GetAlwaysOnTop: Boolean;
begin
  Result:= MainForm.FormStyle = fsStayOnTop;
end;
procedure TMainFormSettings.SetAlwaysOnTop(const Value: Boolean);
begin
  if Value then
  MainForm.FormStyle:= fsStayOnTop
  else
  MainForm.FormStyle:= fsNormal;
end;

{-------------------------------------------------------------------------------
  Get/Set StartupSession
-------------------------------------------------------------------------------}
function TMainFormSettings.GetAutoLoadSession: WideString;
begin
  if assigned(GlobalSessions.AutoLoadSession) then
  Result:= GlobalSessions.AutoLoadSession.Name
  else
  Result:= '';
end;
procedure TMainFormSettings.SetAutoLoadSession(const Value: WideString);
begin
  GlobalSessions.AutoLoadSession:= GlobalSessions.Sessions.FindSession(Value);
end;

{-------------------------------------------------------------------------------
  Get/Set ShowTray
-------------------------------------------------------------------------------}
function TMainFormSettings.GetShowTray: Boolean;
begin
  Result:= MainForm.TrayIcon.Active;
end;
procedure TMainFormSettings.SetShowTray(const Value: Boolean);
begin
  // never leave the window hidden in the tray when the tray icon is turned off
  if not Value and MainForm.fHiddenInTray then
  begin
    MainForm.MakeVisible;
  end;

  MainForm.TrayIcon.Active:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set ProxyAddress
-------------------------------------------------------------------------------}
function TMainFormSettings.GetProxyAddress: WideString;
begin
  Result:= CE_ProxyAddress;
end;
procedure TMainFormSettings.SetProxyAddress(const Value: WideString);
begin
  CE_ProxyAddress:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set UseProxy
-------------------------------------------------------------------------------}
function TMainFormSettings.GetUseProxy: Boolean;
begin
  Result:= CE_UseProxy;
end;
procedure TMainFormSettings.SetUseProxy(const Value: Boolean);
begin
  CE_UseProxy:= Value
end;

{-------------------------------------------------------------------------------
  Get/Set UseSystemProxy
-------------------------------------------------------------------------------}
function TMainFormSettings.GetUseSystemProxy: Boolean;
begin
  Result:= CE_UseSystemProxy;
end;
procedure TMainFormSettings.SetUseSystemProxy(const Value: Boolean);
begin
  CE_UseSystemProxy:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set ProxyUsername
-------------------------------------------------------------------------------}
function TMainFormSettings.GetProxyUsername: String;
begin
  Result:= CE_ProxyUsername;
end;
procedure TMainFormSettings.SetProxyUsername(const Value: String);
begin
  CE_ProxyUsername:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set ProxyPassword
-------------------------------------------------------------------------------}
function TMainFormSettings.GetProxyPassword: String;
begin
  Result:= CE_ProxyPassword;
end;
procedure TMainFormSettings.SetProxyPassword(const Value: String);
begin
  CE_ProxyPassword:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set LockToolbars
-------------------------------------------------------------------------------}
function TMainFormSettings.GetLockToolbars: Boolean;
begin
  Result:= Form.LockToolbars;
end;
procedure TMainFormSettings.SetLockToolbars(const Value: Boolean);
begin
  Form.LockToolbars:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set ChangeCurrentDirVar
-------------------------------------------------------------------------------}
function TMainFormSettings.GetChangeCurrentDirVar: Boolean;
begin
  Result:= GlobalPathCtrl.ChangeCurrentDirVar;
end;
procedure TMainFormSettings.SetChangeCurrentDirVar(const Value: Boolean);
begin
  GlobalPathCtrl.ChangeCurrentDirVar:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set Fullscreen
-------------------------------------------------------------------------------}
function TMainFormSettings.GetFullscreen: Boolean;
begin
  Result:= Form.Fullscreen;
end;
procedure TMainFormSettings.SetFullscreen(const Value: Boolean);
begin
  Form.Fullscreen:= Value;
end;

{-------------------------------------------------------------------------------
  Get/Set LockPanels
-------------------------------------------------------------------------------}
function TMainFormSettings.GetLockPanels: Boolean;
begin
  Result:= CE_LockPanels;
end;
procedure TMainFormSettings.SetLockPanels(const Value: Boolean);
begin
  CE_LockPanels:= Value;
end;

{-------------------------------------------------------------------------------
  Set Wow64Enabled
-------------------------------------------------------------------------------}
procedure TMainFormSettings.SetWow64Enabled(const Value: Boolean);
begin
  fWow64Enabled:= Value;
  if IsWindows64 then
  MPCommonUtilities.Wow64Enabled:= fWow64Enabled;
end;

{##############################################################################}

{$IFDEF madExcept}
procedure LayoutExceptHandler(const exceptIntf : IMEException; var handled : boolean);
begin
  exceptIntf.BugReportHeader['user name']:= '';          // for privacy
  exceptIntf.BugReportHeader['registered owner']:= '';   // for privacy
  exceptIntf.BugReportHeader['computer name']:= '';      // for privacy
  exceptIntf.BugReportHeader['system up time']:= '';     // for privacy
  exceptIntf.BugReportHeader['free disk space']:= '';    // for privacy
  exceptIntf.BugReportHeader['compiled with']:= '';
end;

initialization
  RegisterExceptionHandler(LayoutExceptHandler, stDontSync);

{$ENDIF}

end.
