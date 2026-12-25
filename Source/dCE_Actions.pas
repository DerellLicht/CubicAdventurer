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
//  The Original Code is dCE_Actions.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit dCE_Actions;
{$WARN SYMBOL_PLATFORM OFF} // Windows-only application

interface

uses
  // CE Units
  CE_GlobalCtrl,  dCE_Images, CE_TBActions, CE_Utils, CE_LanguageEngine,
  CE_SpTabBar, CE_AppSettings, CEJvDockVSNetStyleTBX,
  // PngControls
  PngImageList,
  // EasyListview & VSTools
  EasyListview, VirtualExplorerTree, MPCommonUtilities, MPShellUtilities,
  VirtualExplorerEasyListview, MPCommonObjects, 
  // JVCL
  JvDockControlForm,
  // SpTBX
  SpTBXSkins,
  // GraphicEx
  // GraphicEx,
  // System Units
  SysUtils, Classes, ActnList, ImgList, Controls, Windows, ExtCtrls, Forms,
  ShellAPI, AppEvnts, Messages, ShlObj, Clipbrd, Menus, DOM, Contnrs;

const
  MK_XBUTTON1 = $20;
  MK_XBUTTON2 = $40;

  WM_SingleInstance = WM_USER + 1;
  WM_MakeVisible = WM_USER + 100;
  WM_ExecuteAction = WM_USER + 101;

type
  TCustomVirtualExplorerEasyListviewHack = class(TCustomVirtualExplorerEasyListview);
  TDOMElementHack = class(TDOMElement);

  TCEHotkeySettings = class(TCECustomSettingStorage)
  private
    fActions: TActionList;
    fModifiedActions: TObjectList;
  protected
    property Actions: TActionList read fActions write fActions;
  public
    constructor Create; virtual;
    destructor Destroy; override;
    procedure Load(AAppStorage: TCEAppSettings; ANode: TDOMNode); override;
    procedure Save(AAppStorage: TCEAppSettings; ANode: TDOMNode); override;
    property ModifiedActions: TObjectList read fModifiedActions;
  end;

  TCEGlobalHotkeys = class(TCECustomSettingStorage)
  private
    fActions: TActionList;
    fIsRegistered: Boolean;
    fMsgHandle: HWND;
    function GetCount: Integer;
  protected
    fHotkeyActions: TObjectList;
    fHotkeys: TList;
  public
    constructor Create;
    destructor Destroy; override;
    function AddHotkey(AAction: TAction; AHotkey: TShortcut): Integer;
    function CanRegister(AAction: TAction; AHotkey: TShortcut): Boolean;
    procedure Clear;
    procedure DeleteHotkey(Index: Integer);
    procedure ExecuteHotkey(id: Integer);
    function GetAction(AIndex: Integer): TAction;
    function GetHotkey(AIndex: Integer): TShortcut; overload;
    function GetHotkey(AAction: TAction): TShortcut; overload;
    function GetHotkeys(AAction: TAction; AResults: TStrings): Integer;
    function IndexOf(AAction: TAction): Integer;
    procedure Load(AAppStorage: TCEAppSettings; ANode: TDOMNode); override;
    procedure RegisterAll;
    procedure Replace(AIndex: Integer; AAction: TAction; AHotkey: TShortcut);
    procedure Save(AAppStorage: TCEAppSettings; ANode: TDOMNode); override;
    procedure UnRegisterAll;
    property Actions: TActionList read fActions write fActions;
    property Count: Integer read GetCount;
    property IsRegistered: Boolean read fIsRegistered;
    property MsgHandle: HWND read fMsgHandle write fMsgHandle;
  end;
    
  TCEActions = class(TDataModule)
    ActionList: TActionList;
    act_gen_exit: TAction;
    act_gen_newwindow: TAction;
    act_gen_closewindow: TAction;
    act_gen_exitall: TAction;
    UpdateTimer: TTimer;
    act_navi_folderup: TAction;
    act_navi_refresh: TAction;
    act_view_folders: TAction;
    act_view_bookmark: TAction;
    act_view_large: TAction;
    act_view_small: TAction;
    act_view_list: TAction;
    act_view_details: TAction;
    act_view_thumbs: TAction;
    act_view_tiles: TAction;
    act_view_filmstrip: TAction;
    act_edit_copy: TAction;
    act_edit_cut: TAction;
    act_edit_paste: TAction;
    act_edit_delete: TAction;
    act_edit_selall: TAction;
    act_edit_invertsel: TAction;
    act_edit_properties: TAction;
    act_edit_rename: TAction;
    act_help_about: TAction;
    act_help_download: TAction;
    act_help_projectpage: TAction;
    act_view_quickview: TAction;
    act_edit_duplicate: TAction;
    act_navi_texteditor: TAction;
    act_navi_filesearch: TAction;
    ApplicationEvents: TApplicationEvents;
    act_tools_mapdrive: TAction;
    act_tools_disconnectdrive: TAction;
    act_navi_back: TCEToolbarAction;
    act_navi_forward: TCEToolbarAction;
    act_edit_newfile: TCEToolbarAction;
    act_edit_copypath: TCEToolbarAction;
    act_view_showhints: TAction;
    act_tools_showcustomizer: TAction;
    act_view_hiddenfiles: TAction;
    act_edit_newfolder: TAction;
    act_view_showheaderalways: TAction;
    act_tools_cmd: TAction;
    act_view_filters: TAction;
    act_view_statusbar: TAction;
    act_view_fullscreen: TAction;
    BackgroundCMItems_up: TPopupMenu;
    BackgroundCMItems_down: TPopupMenu;
    View1: TMenuItem;
    LargeIcons1: TMenuItem;
    SmallIcons1: TMenuItem;
    List1: TMenuItem;
    Details1: TMenuItem;
    iles1: TMenuItem;
    humbnails1: TMenuItem;
    Filmstrip1: TMenuItem;
    N1: TMenuItem;
    Refresh1: TMenuItem;
    N2: TMenuItem;
    Paste1: TMenuItem;
    Properties1: TMenuItem;
    CopyPath1: TMenuItem;
    N3: TMenuItem;
    act_view_showextensions: TAction;
    N4: TMenuItem;
    act_edit_paste_shortcut: TAction;
    PasteShortcut1: TMenuItem;
    act_help_poedit_form: TAction;
    act_view_loadskin: TAction;
    act_tools_showoptions: TAction;
    act_sessions_new: TAction;
    act_sessions_detach: TAction;
    act_sessions_update: TAction;
    act_sessions_newwindow: TAction;
    act_sessions_append: TAction;
    act_sessions_autosave: TAction;
    act_sessions_group: TAction;
    act_sessions_close: TAction;
    act_sessions_save: TAction;
    act_sessions_manage: TAction;
    act_view_dropstack: TAction;
    MenuItem_ArragneBy: TMenuItem;
    act_view_arrangeby: TCEToolbarAction;
    act_view_viewstyle: TCEToolbarAction;
    act_view_groupby: TCEToolbarAction;
    MenuItem_GroupBy: TMenuItem;
    act_navi_scrollleft: TAction;
    act_navi_scrollright: TAction;
    act_view_alwaysontop: TAction;
    act_tabs_closetab: TAction;
    act_tabs_closeothertabs: TAction;
    act_tabs_addtab: TAction;
    act_tabs_duplicatetab: TAction;
    act_tabs_closeonleft: TAction;
    act_tabs_closeonright: TAction;
    act_gen_menu: TCEToolbarAction;
    act_navi_quickview: TAction;
    act_sessions_addhistoryitem: TAction;
    act_sessions_clearhistory: TAction;
    act_bookmarks_menu: TCEToolbarAction;
    act_sessions_menu: TCEToolbarAction;
    act_view_infobar: TAction;
    act_edit_create_symlink: TAction;
    CreateSymbolicLink1: TMenuItem;
    N5: TMenuItem;
    act_sessions_enablehistory: TAction;
    act_gen_showhide: TAction;
    act_tabs_undo: TCEToolbarAction;
    act_tabs_next: TAction;
    act_tabs_prev: TAction;
    act_focus_addressbar: TAction;
    act_filters_menu: TCEToolbarAction;
    act_filters_pattern: TCEToolbarAction;
    act_filters_clear: TAction;
    act_view_checkbox_selection: TAction;
    act_edit_undo_delete: TCEToolbarAction;
    act_tools_emptytrash: TAction;
    act_tools_systempower: TCEToolbarAction;
    act_view_lock_toolbars: TAction;
    act_navi_refresh_current: TAction;
    act_filters_strict: TAction;
    act_filters_exclude: TAction;
    NewFolder1: TMenuItem;
    act_help_restore_layout: TAction;
    act_tabs_menu: TCEToolbarAction;
    act_edit_newemptyfile: TAction;
    act_stack_open: TCEToolbarAction;
    act_stack_save: TCEToolbarAction;
    act_stack_remove: TAction;
    act_stack_clear: TAction;
    act_stack_allowmove: TAction;
    act_gen_makevisible: TAction;
    act_view_workspace: TAction;
    act_workspace_folder_up: TAction;
    act_workspace_back: TAction;
    act_workspace_forward: TAction;
    act_workspace_open: TAction;
    act_tabs_movehere: TAction;
    act_tabs_copyhere: TAction;
    act_view_lock_panels: TAction;
    procedure ActionExecute(Sender: TObject);
    procedure ApplicationEventsActivate(Sender: TObject);
    procedure UpdateTimerTimer(Sender: TObject);
    procedure ApplicationEventsMessage(var Msg: tagMSG; var Handled: Boolean);
    procedure BackgroundCMItems_upPopup(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fPageActionList: TActionList;
    { Private declarations }
  protected
    procedure DoAssigneByClick(Sender: TObject);
    procedure DoGroupByClick(Sender: TObject);
  public
    GlobalHotkeys: TCEGlobalHotkeys;
    HotkeySettings: TCEHotkeySettings;
    procedure AssignCustomToolbarActions;
    procedure DoGlobalContextMenuCmd(Namespace: TNamespace; Verb: string;
        MenuItemID: Integer;  var Handled: Boolean);
    procedure DoGlobalContextMenuShow(Namespace: TNamespace; Menu: hMenu; var
        Allow: Boolean);
    procedure HandleGlobalContextPopup(Sender: TObject; MousePos: TPoint; var
        Handled: Boolean);
    procedure UpdateAll;
    property PageActionList: TActionList read fPageActionList write
        fPageActionList;
    { Public declarations }
  end;


// Global
procedure ExecuteCEAction(ActionID: Integer);
procedure UpdateCEAction(ActionID: Integer; TargetAction: TAction);

procedure ExecuteEditCategory(ActionID: Integer);
procedure ExecuteSessionsCategory(ActionID: Integer);
procedure ExecuteTabsCategory(ActionID: Integer);
procedure ExecuteHelpCategory(ActionID: Integer);
procedure ExecuteNavigationCategory(ActionID: Integer);
procedure ExecuteQuickviewCategory(ActionID: Integer);
procedure ExecuteBookmarksCategory(ActionID: Integer);

// Action Updates
procedure UpdateGeneralCategory(ActionID: Integer; TargetAction: TAction);
procedure UpdateEditCategory(ActionID: Integer; TargetAction: TAction);
procedure UpdateSessionsCategory(ActionID: Integer; TargetAction: TAction);
procedure UpdateToolsCategory(ActionID: Integer; TargetAction: TAction);
procedure UpdateHelpCategory(ActionID: Integer; TargetAction: TAction);
procedure UpdateNavigationCategory(ActionID: Integer; TargetAction: TAction);
procedure UpdateQuickOptionsCategory(ActionID: Integer; TargetAction:
    TAction);
procedure UpdateBookmarksCategory(ActionID: Integer; TargetAction: TAction);

procedure MouseAction(var Msg: tagMSG; var Handled: Boolean);

function OpenFileInTab(FilePath: WideString; SelectTab: Boolean = true;
    ActivateApp: Boolean = false): TCESpTabItem;

function OpenFolderInTab(Sender: TObject; PIDL: PItemIDList; SelectTab: Boolean
    = true; ActivateApp: Boolean = false; ForceNewTab: Boolean = false;
    PaneNumber: Integer = 0): TCESpTabItem; overload;

function OpenFolderInTab(Sender: TObject; FilePath: WideString; SelectTab:
    Boolean = true; ActivateApp: Boolean = false; ForceNewTab: Boolean = false;
    PaneNumber: Integer = 0): TCESpTabItem; overload;

function MultipleWindowsAllowed: Boolean;

procedure ExecuteQuickOptionsCategory(ActionID: Integer);

procedure UpdateQuickviewCategory(ActionID: Integer; TargetAction: TAction);

function HandleCmdParams(Str: WideString): Boolean;

procedure ExecuteViewCategory(ActionID: Integer);

procedure UpdateViewCategory(ActionID: Integer; TargetAction: TAction);

procedure UpdateAllActions;

procedure HandleInputMessage(var Msg : TMessage; var Handled: Boolean);

procedure UpdateTabsCategory(ActionID: Integer; TargetAction: TAction);

procedure ExecuteToolsCategory(ActionID: Integer);

function ExecuteShortcut(Action: TAction): Boolean;

function FindActionByShortcut(AActionList: TActionList; AShortcut: TShortcut;
    AOffset: Integer = -1): TAction;

// Action Executes
procedure ExecuteGeneralCategory(ActionID: Integer);

function FindActionByName(AActionList: TActionList; AName: String): TAction;

procedure ExecuteFocusCategory(ActionID: Integer);

procedure ExecuteMiscCategory(ActionID: Integer);

procedure UpdateMiscCategory(ActionID: Integer; TargetAction: TAction);

procedure DoGlobalContextMenuShow(Sender: TObject; Namespace: TNamespace; Menu:
    hMenu; var Allow: Boolean);

procedure DoGlobalContextMenuCmd(Sender: TObject; Namespace: TNamespace; Verb:
    string; MenuItemID: Integer; var Handled: Boolean);

function HandleExeCommands: Boolean;

function OpenPIDLInTab(Sender: TObject; APIDL: PItemIDList; SelectTab: Boolean
    = true; ActivateApp: Boolean = false; ForceNewTab: Boolean = false):
    TCESpTabItem;

var
  CEActions: TCEActions;
  fDisableSingleInstanceTemporarily: DWORD = 0; // GetTickCount value (unsigned)

implementation

{$R *.dfm}

uses
  System.Actions, CE_FileUtils,
  Main, fCE_FolderPanel, fCE_QuickViewPanel, fCE_BookmarkPanel,
  fCE_FileView, CE_FileView, 
  CE_Bookmarks, CE_BookmarkTree, fCE_AboutBox,
  CE_ToolbarButtons, fCE_Customizer, fCE_TabPage, fCE_FiltersPanel,
  fCE_PoEditor, fCE_OptionsDialog, CE_Sessions, fCE_StackPanel,
  CE_BaseFileView, fCE_QuickViewTab, fCE_SearchPage, fCE_CreateSymlink,
  fCE_ArchivePanel, CE_CommonObjects, fCE_QuickView, CE_WideCompat,
  fCE_WorkspacePanel, VirtualShellNotifier, CE_SessionGroup;

{##############################################################################}

{*------------------------------------------------------------------------------
  On Module Create
-------------------------------------------------------------------------------}
procedure TCEActions.DataModuleCreate(Sender: TObject);
begin
  AssignCustomToolbarActions;
  // Hotkey Settings
  HotkeySettings:= TCEHotkeySettings.Create;
  HotkeySettings.Actions:= ActionList;
  GlobalAppSettings.AddItem('Hotkeys', HotkeySettings, false, false, '', '', false);
  // Global Hotkey Settings
  GlobalHotkeys:= TCEGlobalHotkeys.Create;
  GlobalHotkeys.Actions:= ActionList;
  GlobalHotkeys.MsgHandle:= MainForm.Handle;
  GlobalAppSettings.AddItem('GlobalHotkeys', GlobalHotkeys, false, false, '', '', false);
end;

{*------------------------------------------------------------------------------
  On Module Destroy
-------------------------------------------------------------------------------}
procedure TCEActions.DataModuleDestroy(Sender: TObject);
begin
  HotkeySettings.Free;
  GlobalHotkeys.Free;
end;

{*------------------------------------------------------------------------------
  Assign Custom Toolbar Actions
-------------------------------------------------------------------------------}
procedure TCEActions.AssignCustomToolbarActions;
begin
  act_navi_back.ItemClass:= TCEFileViewBackButton;
  act_navi_forward.ItemClass:= TCEFileViewForwardButton;
  act_edit_newfile.ItemClass:= TCENewFileButton;
  act_edit_copypath.ItemClass:= TCEFileViewCopyPathButton;
  act_view_arrangeby.ItemClass:= TCEArrangeByButton;
  act_view_viewstyle.ItemClass:= TCEViewStyleButton;
  act_view_groupby.ItemClass:= TCEGroupByButton;
  act_gen_menu.ItemClass:= TCEMainMenuButton;
  act_bookmarks_menu.ItemClass:= TCEBookmarksButton;
  act_sessions_menu.ItemClass:= TCESessionsButton;
  act_tabs_undo.ItemClass:= TCEClosedTabsListButton;
  act_filters_menu.ItemClass:= TCEFiltersMenuButton;
  act_filters_pattern.ItemClass:= TCEFilterPatternItem2;
  act_edit_undo_delete.ItemClass:= TCEUndoDeleteButton;
  act_tools_systempower.ItemClass:= TCESystemPowerButton;
  act_tabs_menu.ItemClass:= TCETabsButton;
  act_stack_open.ItemClass:= TCEStackOpenButton;
  act_stack_save.ItemClass:= TCEStackSaveButton;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Execute action (ALL CATEGORIES)
-------------------------------------------------------------------------------}
procedure TCEActions.ActionExecute(Sender: TObject);
var
  act: TAction;
begin
  act:= TAction(Sender);
  ExecuteCEAction(act.Tag);
  UpdateTimerTimer(Sender);
end;

{*------------------------------------------------------------------------------
  Get's called on Action Update timer (UPDATE ALL CATEGORIES)
-------------------------------------------------------------------------------}
procedure TCEActions.UpdateTimerTimer(Sender: TObject);
begin
  UpdateAll;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Execute Action.
-------------------------------------------------------------------------------}
procedure ExecuteCEAction(ActionID: Integer);
begin
  if csDestroying in MainForm.ComponentState then
  Exit;
  
  case ActionID of
    100..199: ExecuteGeneralCategory(ActionID);
    200..299: ExecuteEditCategory(ActionID);
    300..399: ExecuteViewCategory(ActionID);
    400..499: ExecuteToolsCategory(ActionID);
    500..599: ExecuteHelpCategory(ActionID);
    600..659: ExecuteNavigationCategory(ActionID);
    660..699: ExecuteTabsCategory(ActionID);
    700..799: ExecuteQuickviewCategory(ActionID);
    800..849: ExecuteBookmarksCategory(ActionID);
    850..899: ExecuteSessionsCategory(ActionID);
    900..949: ExecuteMiscCategory(ActionID);
    950..999: ExecuteFocusCategory(ActionID);
    1000..1100: ExecuteQuickOptionsCategory(ActionID);
  end;
end;

{*------------------------------------------------------------------------------
  Update Action
-------------------------------------------------------------------------------}
procedure UpdateCEAction(ActionID: Integer; TargetAction: TAction);
begin
  case ActionID of
    100..199: UpdateGeneralCategory(ActionID, TargetAction);
    200..299: UpdateEditCategory(ActionID, TargetAction);
    300..399: UpdateViewCategory(ActionID, TargetAction);
    400..499: UpdateToolsCategory(ActionID, TargetAction);
    500..599: UpdateHelpCategory(ActionID, TargetAction);
    600..659: UpdateNavigationCategory(ActionID, TargetAction);
    660..699: UpdateTabsCategory(ActionID, TargetAction);
    700..799: UpdateQuickviewCategory(ActionID, TargetAction);
    800..849: UpdateBookmarksCategory(ActionID, TargetAction);
    850..899: UpdateSessionsCategory(ActionID, TargetAction);
    900..949: UpdateMiscCategory(ActionID, TargetAction);
    1000..1100: UpdateQuickOptionsCategory(ActionID, TargetAction);
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  File Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteGeneralCategory(ActionID: Integer);
begin
  case ActionID of
    100: begin
      Application.MainForm.Close; // Exit
    end;
    101: MainForm.ToggleVisibility;
    102: begin
      if Application.MainForm.CloseQuery then
      begin
        MainForm.Shutdown;
        MainForm.SaveSettingsOnClose:= false;
        fDisableSingleInstanceTemporarily:= GetTickCount;
        ExecShellEx(ParamStr(0), '', '', SW_SHOWNORMAL, false, false, true);
        Sleep(1000);
        Application.MainForm.Close;
      end;
    end;
    103: begin
      // New Window: start another copy of the program.  The action is enabled only while
      // Allow Multiple Windows is on (see UpdateGeneralCategory), so the new process is
      // not sent to this window.
      ExecShellEx(ParamStr(0), '', '', SW_SHOWNORMAL, false, false, true);
    end;
    104: MainForm.MakeVisible;
    105: begin
      // Exit All: close the other windows first (each saves its own state), then
      // this one. A window's own Close button closes only that window.
      // Claude: with windows managed as a group, any close does that and saves
      // the group first (CA-114)
      if not GroupModeActive then
      MainForm.CloseOtherWindows;
      Application.MainForm.Close;
    end;
    // Claude: close just this window of a managed group (CA-114)
    106: GroupCloseThisWindow;
  end;
end;

{*------------------------------------------------------------------------------
  File Category Update
-------------------------------------------------------------------------------}
procedure UpdateGeneralCategory(ActionID: Integer; TargetAction: TAction);
begin
  TargetAction.Enabled:= true;
  case ActionID of
    // New Window only makes sense when more than one window is allowed
    103: TargetAction.Enabled:= MultipleWindowsAllowed;
    105: TargetAction.Enabled:= MultipleWindowsAllowed;
    // without group management, Exit already closes only this window
    106: TargetAction.Enabled:= GroupModeActive;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Edit Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteEditCategory(ActionID: Integer);
var
  fileview: TCEFileView;
  NS: TNamespace;
  s: String;
begin
  fileview:= nil;
  if CEWorkspacePanel.FileView.Focused then
  fileview:= CEWorkspacePanel.FileView
  else if GlobalPathCtrl.ActivePage is TCEFileViewPage then
  fileview:= TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView;

  if CEFolderPanel.FolderTree.Focused then
  begin
    case ActionID of
      201: CEFolderPanel.FolderTree.CopyToClipBoard;
      202: CEFolderPanel.FolderTree.CutToClipBoard;
      203: CEFolderPanel.FolderTree.PasteFromClipboard;
      204: CEFolderPanel.FolderTree.DeleteSelectedNodes;
      208: if CEFolderPanel.FolderTree.FocusedNode <> nil then
           CEFolderPanel.FolderTree.EditNode(CEFolderPanel.FolderTree.FocusedNode, -1);
      213: CEFolderPanel.FolderTree.PasteShortcutFromClipboard;
    end;
  end
  else if assigned(fileview) then
  begin
    if fileview.Focused then
    begin
      case ActionID of
        201: fileview.CopyToClipboard;
        202: fileview.CutToClipboard;
        203: fileview.PasteFromClipboard;
        204: fileview.SelectedFilesDelete;
        208: if fileview.Selection.FocusedItem <> nil then
             fileview.Selection.FocusedItem.Edit;
        209: begin
               fileview.CopyToClipboard;
               fileview.PasteFromClipboard;
             end;
        213: fileview.PasteShortcutFromClipboard;
      end;
    end;
  end;

  if assigned(fileview) then
  begin
    case ActionID of
      205: fileview.Selection.SelectAll;
      206: fileview.Selection.Invert;
      207: begin
             if fileview.ValidateNamespace(fileview.Selection.First, NS) then
             NS.ShowPropertySheetMulti(MainForm, fileview.SelectedToNamespaceArray, false)
             else
             fileview.RootFolderNamespace.ShowPropertySheet(MainForm);
           end;
      211: begin
             try
               if fileview.Selection.Count > 1 then
               Clipboard.AsText:= fileview.SelectedPaths.Text
               else if fileview.Selection.Count = 1 then
               Clipboard.AsText:= fileview.SelectedPath
               else
               Clipboard.AsText:= IncludeTrailingBackslash(fileview.RootFolderNamespace.NameForParsing);
             except
               s:= SysErrorMessage(GetLastError);
               MessageBox(0, PChar(s), 'Clipboard error!', MB_ICONERROR or MB_OK);
             end;
           end;
      212: fileview.CreateNewFolder;
      214: ShowCreateSymlinkDialog(fileview.RootFolderNamespace.NameForParsing, '');
      215: CERecycleBinCtrl.RestoreLastDeleted;
      217: fileview.CreateEmptyFile;
    end;
  end;

end;

{*------------------------------------------------------------------------------
  Edit Category Update
-------------------------------------------------------------------------------}
procedure UpdateEditCategory(ActionID: Integer; TargetAction: TAction);
var
  fileview: TCEFileView;
  NS: TNamespace;
begin
  TargetAction.Enabled:= false;
  fileview:= nil;
  if CEWorkspacePanel.FileView.Focused then
  fileview:= CEWorkspacePanel.FileView
  else if GlobalPathCtrl.ActivePage is TCEFileViewPage then
  fileview:= TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView;
  // FolderTree focused
  if CEFolderPanel.FolderTree.Focused then
  begin
    case ActionID of
      201,202,204: begin
        TargetAction.Enabled:= CEFolderPanel.FolderTree.SelectedCount > 0;
      end;
      203,213: TargetAction.Enabled:= ClipboardContainsShellFormats;
      208: begin
             if CEFolderPanel.FolderTree.FocusedNode <> nil then
             begin
               if CEFolderPanel.FolderTree.ValidateNamespace(CEFolderPanel.FolderTree.FocusedNode, NS) then
               TargetAction.Enabled:= NS.CanRename
               else
               TargetAction.Enabled:= false
             end;
           end;
    end;
  end
  // FileView focused
  else if assigned(fileview) then
  begin
    if fileview.Focused then
    begin
      case ActionID of
        201,202,204,209:
          TargetAction.Enabled:=  fileview.Selection.Count > 0;
        203,213: TargetAction.Enabled:= ClipboardContainsShellFormats;
        208: begin
               if fileview.Selection.FocusedItem <> nil then
               begin
                 if fileview.ValidateNamespace(fileview.Selection.FocusedItem, NS) then
                 TargetAction.Enabled:= NS.CanRename
                 else
                 TargetAction.Enabled:= false
               end;
             end;
      end;
    end;
  end;

  if assigned(fileview) then
  begin
    case ActionID of
      205,206,207,210,211,212,217: TargetAction.Enabled:= true;
      214: TargetAction.Enabled:= (Win32Platform = VER_PLATFORM_WIN32_NT) and (Win32MajorVersion > 4);
      215: TargetAction.Enabled:= not CERecycleBinCtrl.IsRecycleBinEmpty;
    end;
  end;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  Focus Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteFocusCategory(ActionID: Integer);
begin
  case ActionID of
    951: if MainForm.AddressBarToolbar.Visible then
         begin
           if MainForm.AddressBarToolbar.AddressBar.Breadcrumb then
           begin
             MainForm.AddressBarToolbar.AddressBar.AutoSwitchToBreadcrumb:= true;
             MainForm.AddressBarToolbar.AddressBar.Breadcrumb:= false;
           end;
           MainForm.AddressBarToolbar.AddressBar.TextEditor.SetFocus;
           MainForm.AddressBarToolbar.AddressBar.TextEditor.SelectAll;
         end;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  View Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteViewCategory(ActionID: Integer);
begin
  case ActionID of
    300: MainForm.StatusBar.Visible:= not MainForm.StatusBar.Visible;
    301: if GetFormVisible(CEFolderPanel) then HideDockForm(CEFolderPanel) else ShowDockForm(CEFolderPanel);
    302: if GetFormVisible(CEBookmarkPanel) then HideDockForm(CEBookmarkPanel) else ShowDockForm(CEBookmarkPanel);
    303: if GetFormVisible(CEQuickviewPanel) then HideDockForm(CEQuickviewPanel) else ShowDockForm(CEQuickviewPanel);
    304: if GetFormVisible(CEFiltersPanel) then HideDockForm(CEFiltersPanel) else ShowDockForm(CEFiltersPanel);
    305: if GetFormVisible(CEStackPanel) then HideDockForm(CEStackPanel) else ShowDockForm(CEStackPanel);
//    306: if GetFormVisible(CEArchiverPanel) then HideDockForm(CEArchiverPanel) else ShowDockForm(CEArchiverPanel);
    307: if GetFormVisible(CEWorkspacePanel) then HideDockForm(CEWorkspacePanel) else ShowDockForm(CEWorkspacePanel);

    330: MainForm.ShowHint:= not MainForm.ShowHint;
    332: begin
      GlobalFileViewSettings.HiddenFiles:= not GlobalFileViewSettings.HiddenFiles;
      CEFolderPanel.FolderTree.HiddenFiles:= GlobalFileViewSettings.HiddenFiles;
    end;
    333: GlobalFileViewSettings.ShowHeaderAlways:= not GlobalFileViewSettings.ShowHeaderAlways;
    334: GlobalFileViewSettings.ShowExtensions:= not GlobalFileViewSettings.ShowExtensions;
    335: if MainForm.FormStyle = fsStayOnTop then
         MainForm.FormStyle:= fsNormal
         else
         MainForm.FormStyle:= fsStayOnTop;
    336: GlobalFileViewSettings.ShowInfoBar:= not GlobalFileViewSettings.ShowInfoBar;
    337: GlobalFileViewSettings.CheckBoxSelection:= not GlobalFileViewSettings.CheckBoxSelection;
    351..358: if GlobalPathCtrl.ActivePage is TCEFileViewPage then
              begin
                TCEFileViewPage(GlobalPathCtrl.ActivePage).ViewStyle:= TEasyListStyle(Ord(ActionID - 351));
              end;
    370: MainForm.Fullscreen:= not MainForm.Fullscreen;
    371: MainForm.OpenSkin;
    390: MainForm.LockToolbars:= not MainForm.LockToolbars;
    391: CE_LockPanels:= not CE_LockPanels;
  end;
end;

{*------------------------------------------------------------------------------
  View Category Update
-------------------------------------------------------------------------------}
procedure UpdateViewCategory(ActionID: Integer; TargetAction: TAction);
begin
  TargetAction.Enabled:= true;
  case ActionID of
    300: TargetAction.Checked:= MainForm.StatusBar.Visible;
    301: TargetAction.Checked:= CEFolderPanel.IsVisible;
    302: TargetAction.Checked:= CEBookmarkPanel.IsVisible;
    303: TargetAction.Checked:= CEQuickviewPanel.IsVisible;
    304: TargetAction.Checked:= CEFiltersPanel.IsVisible;
    305: TargetAction.Checked:= CEStackPanel.IsVisible;
//    306: TargetAction.Checked:= CEArchiverPanel.IsVisible;
    307: TargetAction.Checked:= CEWorkspacePanel.IsVisible;
    330: TargetAction.Checked:= MainForm.ShowHint;
    332: TargetAction.Checked:= GlobalFileViewSettings.HiddenFiles;
    333: TargetAction.Checked:= GlobalFileViewSettings.ShowHeaderAlways;
    334: TargetAction.Checked:= GlobalFileViewSettings.ShowExtensions;
    335: TargetAction.Checked:= MainForm.FormStyle = fsStayOnTop;
    336: TargetAction.Checked:= GlobalFileViewSettings.ShowInfoBar;
    337: TargetAction.Checked:= GlobalFileViewSettings.CheckBoxSelection;
    351..358: if GlobalPathCtrl.ActivePage is TCEFileViewPage then
              begin
                if ActionID = (Ord(TCEFileViewPage(GlobalPathCtrl.ActivePage).ViewStyle) + 351) then
                begin
                  TargetAction.Checked:= true;
                  CEActions.act_view_viewstyle.ImageIndex:= TargetAction.ImageIndex;
                end
                else
                TargetAction.Checked:= false;
              end
              else
              begin
                TargetAction.Enabled:= false;
                TargetAction.Checked:= false;
              end;
    370: TargetAction.Checked:= MainForm.Fullscreen;
    372..374: TargetAction.Enabled:= GlobalPathCtrl.ActivePage is TCEFileViewPage;
    390: TargetAction.Checked:= MainForm.LockToolbars;
    391: TargetAction.Checked:= CE_LockPanels;
  end;
end;



{##############################################################################}

{*------------------------------------------------------------------------------
  Tools Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteToolsCategory(ActionID: Integer);
var
  ws: WideString;
begin
  case ActionID of
    401: ShowCustomizer(MainForm);
    402: ShowOptionsDialog;
    451: WNetConnectionDialog(MainForm.Handle, RESOURCETYPE_DISK);
    452: WNetDisconnectDialog(MainForm.Handle, RESOURCETYPE_DISK);
    453: EmptyRecycleBin;
    454: begin
           if GlobalPathCtrl.ActivePage is TCEFileViewPage then
           ws:= TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.RootFolderNamespace.NameForParsing;
           if not DirectoryExists(ws) then
           ws:= '';
           ShellExecuteW(0,'open','cmd.exe','',PWideChar(ws), SW_SHOW);
         end;
  end;
end;

{*------------------------------------------------------------------------------
  Tools Category Update
-------------------------------------------------------------------------------}
procedure UpdateToolsCategory(ActionID: Integer; TargetAction: TAction);
begin
  TargetAction.Enabled:= true;
  case ActionID of
    453: begin
      TargetAction.Enabled:= not CERecycleBinCtrl.IsRecycleBinEmpty;
      if TargetAction.Enabled then
      TargetAction.ImageIndex:= 24
      else
      TargetAction.ImageIndex:= 23;
    end;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Help Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteHelpCategory(ActionID: Integer);
var
  form: TCEPoEditorForm;
  h: HWND;
  i: Integer;
begin
  case ActionID of
    509: begin
      // Download Latest Version: open the releases page (installer and portable zip) in the
      // default browser.
      ShellExecuteW(0, 'open', 'https://github.com/DerellLicht/CubicAdventurer/releases/latest',
                    nil, nil, SW_SHOWNORMAL);
    end;
    510: begin
      // Project page: open the project's GitHub home page in the default browser
      // (the same address that the About dialog shows).
      ShellExecuteW(0, 'open', 'https://github.com/DerellLicht/CubicAdventurer',
                    nil, nil, SW_SHOWNORMAL);
    end;
    503: ShowAboutBox;
    504: begin
      // Claude: one editor window only, two could overwrite each other's work
      for i:= 0 to Screen.FormCount - 1 do
      begin
        if Screen.Forms[i] is TCEPoEditorForm then
        begin
          Screen.Forms[i].Show;
          Screen.Forms[i].BringToFront;
          Exit;
        end;
      end;
      form:= TCEPoEditorForm.CreateNew(MainForm,0);
      form.PoEditor.LocaleDir:= exePath + 'Locale\';
      form.PoEditor.OnTranslateUI:= MainForm.TranslateUI;
      if FileExists(exePath + 'Locale\default.pot') then
      form.PoEditor.POTFile.LoadFromFile(exePath + 'Locale\default.pot');
      form.PoEditor.TabControl.ActiveTabIndex:= 0;
      form.PoEditor.POT_Rev:= GetFileVersionBuild(ParamStr(0));
      form.PoEditor.ActiveLanguage:= MainForm.ActiveLanguage;
      form.RestoreLayout;
      form.Show;
    end;
    508: begin
      if assigned(CEOptionsDialog) and CEOptionsDialog.Visible then
      h:= CEOptionsDialog.Handle
      else
      h:= MainForm.Handle;
      if WideMessageBox(h, _('Restore Default Layout'),
                        _('Restore the default layout and theme? Your other settings are kept.'),
                        MB_ICONQUESTION or MB_YESNO) = idYes then
      begin
        // Claude: also go back to the theme of a new install (#50);
        // keep in step with <Skin> in Defaults\settings.xml
        SkinManager.SetSkin('Chrome');
        if assigned(CEOptionsDialog) then
        begin
          CEOptionsDialog.ThemeReset;
        end;
        MainForm.Layouts.LoadDefaultLayout;
        if assigned(MainForm.TabSet.ActiveTab) then
        begin
          MainForm.Layouts.LoadLayout(MainForm.TabSet.ActiveTab.Page.Layout,
                                      MainForm.TabSet.ActiveTab.Page.Settings.RememberInnerToolbarLayout,
                                      MainForm.TabSet.ActiveTab.Page.Settings.RememberOuterToolbarLayout,
                                      MainForm.TabSet.ActiveTab.Page.Settings.RememberPanelLayout,
                                      True);
        end;
      end;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Help Category Update
-------------------------------------------------------------------------------}
procedure UpdateHelpCategory(ActionID: Integer; TargetAction: TAction);
begin
  // no Help action needs special handling now (Version Manager was removed)
  TargetAction.Enabled:= true;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  Misc Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteMiscCategory(ActionID: Integer);
begin
  case ActionID of
    901: CEFiltersPanel.ClearFilters;
    902: CEFiltersPanel.Filters.UseWildcards:= not 
      CEFiltersPanel.Filters.UseWildcards;
    903: CEFiltersPanel.Filters.ExcludeFromResults:= not
      CEFiltersPanel.Filters.ExcludeFromResults;
    // stack
    923: CEStackPanel.StackTree.DeleteSelectedNodes;
    924: CEStackPanel.ClearList;
    925: CEStackPanel.StackTree.SafeOperationsOnly:= not CEStackPanel.StackTree.SafeOperationsOnly;
    // Workspace
    931: CEWorkspacePanel.FileView.GoFolderUp;
    932: CEWorkspacePanel.FileView.GoBackInHistory;
    933: CEWorkspacePanel.FileView.GoForwardInHistory;
    934: begin
      if GlobalPathCtrl.ActivePage is TCEFileViewPage then
      CEWorkspacePanel.FileView.BrowseToByPIDL(TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.RootFolderNamespace.AbsolutePIDL);
    end;
  end;
end;


{-------------------------------------------------------------------------------
  Update Misc Category
-------------------------------------------------------------------------------}
procedure UpdateMiscCategory(ActionID: Integer; TargetAction: TAction);
begin
  TargetAction.Enabled:= true;
  case ActionID of
    902: TargetAction.Checked:= CEFiltersPanel.Filters.UseWildcards;
    903: TargetAction.Checked:= CEFiltersPanel.Filters.ExcludeFromResults;
    // stack
    923: TargetAction.Enabled:= CEStackPanel.StackTree.SelectedCount > 0;
    924: TargetAction.Enabled:= CEStackPanel.StackTree.RootNode.ChildCount > 0;
    925: TargetAction.Checked:= not CEStackPanel.StackTree.SafeOperationsOnly;
    // Workspace
    932: TargetAction.Enabled:= CEWorkspacePanel.FileView.History.HasBackItems;
    933: TargetAction.Enabled:= CEWorkspacePanel.FileView.History.HasNextItems;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Navigation Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteNavigationCategory(ActionID: Integer);
var
  page: TCECustomTabPage;
  ws: WideString;
  ns: TNamespace;
  item: TEasyItem;
  quickview: TCEQuickViewPage;
begin
  case ActionID of
    601: begin
           ExecuteTabsCategory(663);
         end;
    602: begin
           MainForm.TabSet.CloseSelectedTab;
         end;
    603: begin
           if GlobalPathCtrl.ActivePage is TCEFileViewPage then
           TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.GoBackInHistory;
         end;
    604: begin
           if GlobalPathCtrl.ActivePage is TCEFileViewPage then
           TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.GoForwardInHistory;
         end;
    605: begin
           if GlobalPathCtrl.ActivePage is TCEFileViewPage then
           TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.GoFolderUp;
         end;
    606: if ShellNotifyManager.OkToDispatch then begin // Claude: not during a rename (CA-088)
           if GlobalPathCtrl.ActivePage is TCEFileViewPage then
           begin
             if GlobalFileViewSettings.Thumbnails.UseStorage then
             TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.ClearThumbnailCache; // refresh thumbnails
             TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.Rebuild(true);
           end;
           CEFolderPanel.FolderTree.Refresh;
           CEWorkspacePanel.FileView.Rebuild(true);
           MainForm.DriveToolbar.Populate;
           MainForm.StatusBar.UpdateLabels(true);
         end;
    607: begin
           ExecuteTabsCategory(664);
         end;
    608: MainForm.TabSet.ScrollLeft;
    609: MainForm.TabSet.ScrollRight;
    610: if ShellNotifyManager.OkToDispatch then begin // Claude: not during a rename (CA-088)
      if GlobalPathCtrl.ActivePage is TCEFileViewPage then
      TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.Rebuild;
    end;
    // Open Editor
    650: begin
           GlobalFileViewSettings.AssignFromActivePage;
           ws:= '';
           if (GlobalPathCtrl.ActivePage is TCEFileViewPage) then
           begin
             item:= TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.Selection.First;
             if TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.ValidateNamespace(item, ns) then
             begin
               if NS.FileSystem and not NS.Folder then
               begin
                 ws:= NS.NameForParsing;
               end;
             end;
           end
           else if (GlobalPathCtrl.ActivePage is TCESearchPage) then
           begin
             item:= TCESearchPage(GlobalPathCtrl.ActivePage).ResultView.Selection.First;
             if TCESearchPage(GlobalPathCtrl.ActivePage).ResultView.ValidateNamespace(item, ns) then
             begin
               if NS.FileSystem and not NS.Folder then
               begin
                 ws:= NS.NameForParsing;
               end;
             end;
           end;

           quickview:= TCEQuickViewPage(MainForm.TabSet.AddTab(TCEQuickViewPage, MainForm.TabSet.Settings.NewTabSelect).Page);
           quickview.QuickView.OpenTextFile(ws);
           if quickview.Visible then
           quickview.QuickView.SetFocusToMediaPlayer;
         end;
    // Open Search
    651: begin
           GlobalFileViewSettings.AssignFromActivePage;
           if GlobalPathCtrl.ActivePage is TCEFileViewPage then
           ws:= TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.RootFolderNamespace.NameForParsing;
           page:= TCECustomTabPage(MainForm.TabSet.AddTab(TCESearchPage, MainForm.TabSet.Settings.NewTabSelect).Page);
           if DirectoryExists(ws) then
           begin
             TCESearchPage(page).edit_location.Text:= ws;
           end;
         end;
    // Open QuickView
    652: begin
           GlobalFileViewSettings.AssignFromActivePage;
           ws:= '';
           if GlobalPathCtrl.ActivePage is TCEFileViewPage then
           begin
             item:= TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.Selection.First;
             if TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.ValidateNamespace(item, ns) then
             begin
               if NS.FileSystem and not NS.Folder then
               begin
                 ws:= NS.NameForParsing;
               end;
             end;
           end
           else if (GlobalPathCtrl.ActivePage is TCESearchPage) then
           begin
             item:= TCESearchPage(GlobalPathCtrl.ActivePage).ResultView.Selection.First;
             if TCESearchPage(GlobalPathCtrl.ActivePage).ResultView.ValidateNamespace(item, ns) then
             begin
               if NS.FileSystem and not NS.Folder then
               begin
                 ws:= NS.NameForParsing;
               end;
             end;
           end;
           
           quickview:= TCEQuickViewPage(MainForm.TabSet.AddTab(TCEQuickViewPage, MainForm.TabSet.Settings.NewTabSelect).Page);
           if ws <> '' then
           quickview.OpenFile(ws);
         end;
  end;
end;

{*------------------------------------------------------------------------------
  Navigation Category  Update
-------------------------------------------------------------------------------}
procedure UpdateNavigationCategory(ActionID: Integer; TargetAction: TAction);
var
  L,R: Boolean;
begin
  case ActionID of
    //602: TargetAction.Enabled:= MainForm.TabSet.TabCount > 1;
    603: if GlobalPathCtrl.ActivePage is TCEFileViewPage then
         TargetAction.Enabled:= TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.History.HasBackItems
         else
         TargetAction.Enabled:= false;
    604: if GlobalPathCtrl.ActivePage is TCEFileViewPage then
         TargetAction.Enabled:= TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.History.HasNextItems
         else
         TargetAction.Enabled:= false;
    605: if GlobalPathCtrl.ActivePage is TCEFileViewPage then
         TargetAction.Enabled:= (TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.RootFolderNamespace.Parent <> nil)
         else
         TargetAction.Enabled:= false;
    606,607: if GlobalPathCtrl.ActivePage is TCEFileViewPage then
         TargetAction.Enabled:= True
         else
         TargetAction.Enabled:= false;
    608, 609: begin
      MainForm.TabSet.ScrollState(L, R);
      if L or R then
      begin
        if not CEActions.act_navi_scrollleft.Visible then
        begin
          CEActions.act_navi_scrollleft.Visible:= true;
          CEActions.act_navi_scrollright.Visible:= true;
        end;
        CEActions.act_navi_scrollleft.Enabled:= L;
        CEActions.act_navi_scrollright.Enabled:= R;
      end
      else
      begin
        if CEActions.act_navi_scrollleft.Visible then
        begin
          CEActions.act_navi_scrollleft.Visible:= false;
          CEActions.act_navi_scrollright.Visible:= false;
        end;
      end;
    end;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Tabs Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteTabsCategory(ActionID: Integer);
var
  pidl: PItemIDList;
  SrcFileView, DestFileView: TCustomVirtualExplorerEasyListview;
begin
  if not assigned(MainForm.TabSet.ActivePopupTab) then
  begin
    MainForm.TabSet.ActivePopupTab:= MainForm.TabSet.GetActiveTab;
  end;

  case ActionID of
    // Close Tab
    661: MainForm.TabSet.CloseTab(MainForm.TabSet.ActivePopupTab);
    // Close Other Tabs
    662: MainForm.TabSet.CloseAllTabs(MainForm.TabSet.ActivePopupTab);
    // Add Tab
    663: begin
           GlobalFileViewSettings.AssignFromActivePage;
           if MainForm.TabSet.Settings.NewTabType = 1 then // Clone active tab
           begin
             if GlobalPathCtrl.ActivePage is TCEFileViewPage then
             begin
              if MainForm.TabSet.Toolbar.GetTabsCount(true) = 0 then
              pidl:= DrivesFolder.AbsolutePIDL
              else
              pidl:= TCEFileViewPage(GlobalPathCtrl.ActivePage).FileView.RootFolderNamespace.AbsolutePIDL
             end
             else
             pidl:= nil;
             OpenFolderInTab(nil, pidl, MainForm.TabSet.Settings.NewTabSelect, false, true);
           end
           else if MainForm.TabSet.Settings.NewTabType = 3 then // Open custom path
           begin
             OpenFolderInTab(nil, MainForm.TabSet.Settings.NewTabNamespace.AbsolutePIDL, MainForm.TabSet.Settings.NewTabSelect, false, true);
           end
           else // Open desktop
           begin
             OpenFolderInTab(nil, nil, MainForm.TabSet.Settings.NewTabSelect, false, true);
           end;
         end;
    // Duplicate Tab
    664: begin
           if assigned(MainForm.TabSet.ActivePopupTab) then
           begin
             if MainForm.TabSet.ActivePopupTab.Page is TCEFileViewPage then
             OpenFolderInTab(MainForm.TabSet.ActivePopupTab,
                             TCEFileViewPage(MainForm.TabSet.ActivePopupTab.Page).FileView.RootFolderNamespace.AbsolutePIDL, MainForm.TabSet.Settings.NewTabSelect, false, true);
           end;
         end;
    // Close Tabs on Left
    665: MainForm.TabSet.CloseTabsOnLeft(MainForm.TabSet.ActivePopupTab);
    // Close Tabs on Right
    666: MainForm.TabSet.CloseTabsOnRight(MainForm.TabSet.ActivePopupTab);
    // Undo Tab Close
    667: MainForm.TabSet.UndoTabClose;
    // Switch to Next Tab
    668: MainForm.TabSet.SelectNextTab(true);
    // Switch to Previous Tab
    669: MainForm.TabSet.SelectNextTab(false);
    // Copy/Move Selected Here
    671, 672: begin
       if assigned(MainForm.TabSet.ActivePopupTab) and
          ((MainForm.TabSet.ActiveTab.Page is TCEFileViewPage) or (MainForm.TabSet.ActiveTab.Page is TCESearchPage)) and
          (MainForm.TabSet.ActivePopupTab.Page is TCEFileViewPage) then
       begin
         if (MainForm.TabSet.ActiveTab.Page is TCESearchPage) then
         SrcFileView:= TCESearchPage(MainForm.TabSet.ActiveTab.Page).ResultView
         else
         SrcFileView:= TCEFileViewPage(MainForm.TabSet.ActiveTab.Page).FileView;
         
         DestFileView:= TCEFileViewPage(MainForm.TabSet.ActivePopupTab.Page).FileView;

         if ActionID = 672 then
         SrcFileView.CutToClipboard
         else
         SrcFileView.CopyToClipboard;

         DestFileView.PasteFromClipboard;
       end;
    end;
  end;

  MainForm.TabSet.ActivePopupTab:= nil; // popup has closed so set this to nil
end;

{*------------------------------------------------------------------------------
  Tabs Category  Update
-------------------------------------------------------------------------------}
procedure UpdateTabsCategory(ActionID: Integer; TargetAction: TAction);
var
  b: Boolean;
begin
  case ActionID of
    661..662,664: TargetAction.Enabled:= assigned(MainForm.TabSet.ActivePopupTab) or (MainForm.TabSet.GetActiveTab <> nil);
    667: TargetAction.Enabled:= MainForm.TabSet.CanUndoTabClose;
    671, 672: begin
      if assigned(MainForm.TabSet.ActivePopupTab) and assigned(MainForm.TabSet.ActiveTab) and (MainForm.TabSet.ActivePopupTab <> MainForm.TabSet.ActiveTab) then
      begin
        // TODO: hunting bug here, remove this!:
        b:= MainForm.TabSet.ActiveTab.Page is TCEFileViewPage;
        b:= b or (MainForm.TabSet.ActiveTab.Page is TCESearchPage);
        b:= b and (MainForm.TabSet.ActivePopupTab.Page is TCEFileViewPage);
        TargetAction.Visible:= b;

//        TargetAction.Visible:= ((MainForm.TabSet.ActiveTab.Page is TCEFileViewPage) or (MainForm.TabSet.ActiveTab.Page is TCESearchPage)) and
//                               (MainForm.TabSet.ActivePopupTab.Page is TCEFileViewPage);

        if TargetAction.Visible then
        begin
          if (MainForm.TabSet.ActiveTab.Page is TCEFileViewPage) then
          TargetAction.Enabled:= TCEFileViewPage(MainForm.TabSet.ActiveTab.Page).FileView.Selection.Count > 0
          else
          TargetAction.Enabled:= TCESearchPage(MainForm.TabSet.ActiveTab.Page).ResultView.Selection.Count > 0
        end;
      end
      else
      begin
        TargetAction.Visible:= false;
      end;
      MainForm.sep_tabs_copymove.Visible:= TargetAction.Visible;
    end;
    670: TargetAction.Enabled:= MainForm.TabSet.TabCount > 1;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Quickview Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteQuickviewCategory(ActionID: Integer);
begin

end;

{*------------------------------------------------------------------------------
  Quickview Category Update
-------------------------------------------------------------------------------}
procedure UpdateQuickviewCategory(ActionID: Integer; TargetAction: TAction);
begin

end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Bookmarks Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteBookmarksCategory(ActionID: Integer);
begin
/// TODO: What's going on here?

//
//  case ActionID of
//    801: MainForm.BookmarkTree.InsertBookmark(MainForm.BookmarkTree.FocusedNode,amAddChildLast,nil, 'Category', true);
//    802: begin
//           if GlobalPathCtrl.ActiveFileView <> nil then
//           begin
//             MainForm.BookmarkTree.InsertBookmark(MainForm.BookmarkTree.FocusedNode,
//                                                  amAddChildLast,
//                                                  PIDLMgr.CopyPIDL(GlobalPathCtrl.ActiveFileView.RootFolderNamespace.AbsolutePIDL));
//           end;
//         end;
//    803: MainForm.BookmarkTree.EditNode(MainForm.BookmarkTree.FocusedNode, 0);
//    804: begin
//           MainForm.BookmarkTree.SafeDeleteSelectedNodes;
//         end;
//  end;
end;

{*------------------------------------------------------------------------------
  Bookmarks Category Update
-------------------------------------------------------------------------------}
procedure UpdateBookmarksCategory(ActionID: Integer; TargetAction: TAction);
begin
  TargetAction.Enabled:= true;
end;


{##############################################################################}

{*------------------------------------------------------------------------------
  Start a new session: close all tabs (see TCESessions.CloseTabsForNewSession)
  and open a single tab at This PC (the Drives folder, the same on every
  Windows version). The new session is unnamed until the user saves it.
-------------------------------------------------------------------------------}
procedure StartNewSession;
begin
  if GlobalSessions.CloseTabsForNewSession then
  begin
    OpenFolderInTab(nil, DrivesFolder.AbsolutePIDL, true, false, true);
  end;
end;

{*------------------------------------------------------------------------------
  Session Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteSessionsCategory(ActionID: Integer);
begin
  case ActionID of
    851: GlobalSessions.SaveSessionDlg;
    852: GlobalSessions.ShowSessionManager;
    853: begin
      GlobalSessions.AddHistorySession;
      GlobalSessions.Flush;
    end;
    854: begin
      GlobalSessions.ClearHistory;
      GlobalSessions.Flush;
    end;
    855: GlobalSessions.AutoSaveHistory:= not GlobalSessions.AutoSaveHistory;
    856: StartNewSession;
    857: GlobalSessions.DetachSession;
    858: GlobalSessions.UpdateActiveSession;
    861: GlobalSessions.ToggleAutoSave;
    862: GlobalSessions.ToggleGroupMode;
    863: GroupCloseThisWindow;
  end;
end;

{*------------------------------------------------------------------------------
  Session Category Update
-------------------------------------------------------------------------------}
procedure UpdateSessionsCategory(ActionID: Integer; TargetAction: TAction);
begin
  TargetAction.Enabled:= true;
  if ActionID = 855 then
  TargetAction.Checked:= GlobalSessions.AutoSaveHistory;
  if ActionID = 861 then
  TargetAction.Checked:= GlobalSessions.AutoSave;
  // Claude: session groups need more than one window (CA-114)
  if ActionID = 862 then
  begin
    TargetAction.Enabled:= MultipleWindowsAllowed;
    TargetAction.Checked:= GlobalSessions.GroupMode and MultipleWindowsAllowed;
  end;
  // Claude: same as File > Close This Window Only, under the session name
  if ActionID = 863 then
  begin
    TargetAction.Enabled:= GroupModeActive;
  end;
  if (ActionID = 857) or (ActionID = 858) then
  begin
    // only meaningful while a saved session is active
    TargetAction.Enabled:= not GlobalSessions.PlainTabSetActive;
  end;
  // Open in New Window only makes sense when more than one window is allowed
  if ActionID = 859 then
  begin
    TargetAction.Enabled:= MultipleWindowsAllowed;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Mouse Input actions
-------------------------------------------------------------------------------}
procedure MouseAction(var Msg: tagMSG; var Handled: Boolean);
begin

// No need for this anymore, AppCommand is used instead.
//
//  if (Msg.message = 523) or (Msg.message = 525) then // Navigation buttons
//  begin
//    Shift:= Lo(Msg.wParam);
//    if Shift = MK_XBUTTON1 then  // back
//    ExecuteNavigationCategory(603)
//    else if Shift = MK_XBUTTON2 then // forward
//    ExecuteNavigationCategory(604);
//  end
end;

{*------------------------------------------------------------------------------
  Open file in a new tab
-------------------------------------------------------------------------------}
function OpenFileInTab(FilePath: WideString; SelectTab: Boolean = true;
    ActivateApp: Boolean = false): TCESpTabItem;
var
  quickview: TCEQuickViewPage;
begin
  Result:= nil;
  if FileExists(FilePath) then
  begin
    GlobalFileViewSettings.AssignFromActivePage;

    if GlobalQuickViewSettings.IsSupported(ExtractFileExt(FilePath), false) then
    begin
      Result:= MainForm.TabSet.AddTab(TCEQuickViewPage, SelectTab);
      quickview:= TCEQuickViewPage(Result.Page);
      quickview.OpenFile(FilePath);
      if quickview.Visible then
      quickview.QuickView.SetFocusToMediaPlayer;
    end
    else
    begin
      Result:= MainForm.TabSet.AddTab(TCEQuickViewPage, SelectTab);
      quickview:= TCEQuickViewPage(Result.Page);
      quickview.QuickView.OpenTextFile(FilePath);
      if quickview.Visible then
      quickview.QuickView.SetFocusToMediaPlayer;
    end;

    if ActivateApp then
    MainForm.MakeVisible;
  end;
end;

{*------------------------------------------------------------------------------
  Open Folder in a new tab
-------------------------------------------------------------------------------}
function OpenFolderInTab(Sender: TObject; FilePath: WideString; SelectTab:
    Boolean = true; ActivateApp: Boolean = false; ForceNewTab: Boolean = false;
    PaneNumber: Integer = 0): TCESpTabItem;
var
  PIDL: PItemIDList;
begin
  PIDL:= PathToPIDL(FilePath);

  Result:= OpenFolderInTab(Sender, PIDL, SelectTab, ActivateApp, ForceNewTab, PaneNumber);
end;

{*------------------------------------------------------------------------------
  Open Folder in a new tab
-------------------------------------------------------------------------------}
function OpenFolderInTab(Sender: TObject; PIDL: PItemIDList; SelectTab: Boolean
    = true; ActivateApp: Boolean = false; ForceNewTab: Boolean = false;
    PaneNumber: Integer = 0): TCESpTabItem;
var
  page: TCEFileViewPage;
  eItem: TExplorerItem;
  i: Integer;
  ns: TNamespace;
  isFolder: Boolean;
  browsePIDL: PItemIDList;
begin
  ns:= TNamespace.Create(PIDL, nil);
  ns.FreePIDLOnDestroy:= false;
  isFolder:= ns.FileSystem and ns.Folder;

  if not isFolder then
  begin
    browsePIDL:= FindBrowseableRootPIDL(ns);
  end
  else
  begin
    browsePIDL:= PIDLMgr.CopyPIDL(PIDL);
  end;

  try
    Result:= nil;
    GlobalFileViewSettings.AssignFromActivePage;
    if MainForm.TabSet.Settings.ReuseTabs and not ForceNewTab then
    begin
      for i:= 0 to MainForm.TabSet.Items.Count -1 do
      begin
        if MainForm.TabSet.Items.Items[i] is TCESpTabItem then
        begin
          Result:= TCESpTabItem(MainForm.TabSet.Items.Items[i]);
          if Result.Page is TCEFileViewPage then
          begin
            page:= TCEFileViewPage(Result.Page);
            if ILIsEqual(browsePIDL, page.FileView.RootFolderNamespace.AbsolutePIDL) then
            begin
              MainForm.TabSet.SelectTab(Result);
              if ActivateApp then
              MainForm.MakeVisible;
              break;
            end
            else
            Result:= nil;
          end
          else
          Result:= nil;
        end;
      end;
    end;

    if not assigned(Result) then
    begin
      Result:= MainForm.TabSet.AddTab(TCEFileViewPage, false, false);
      if assigned(Result) then
      begin
        page:= TCEFileViewPage(Result.Page);
        page.FileView.BeginHistoryUpdate;

        page.FileView.Selection.ClearAll;

        page.FileView.RootFolderCustomPIDL:= browsePIDL;

        if page.FileView.Selection.First <> nil then
        page.FileView.Selection.First.MakeVisible(emvMiddle);

        page.FileView.ClearHistory;
        page.FileView.History.Add(TNamespace.Create(PIDLMgr.CopyPIDL(browsePIDL),nil),true);
        page.FileView.EndHistoryUpdate;
        page.Active:= true;

        if SelectTab or (MainForm.TabSet.Toolbar.GetTabsCount(true) = 1) then
        MainForm.TabSet.SelectTab(Result);
        if ActivateApp then
        MainForm.MakeVisible;
      end;
    end;

    if not isFolder then
    begin
      if assigned(Result) then
      begin
        page:= TCEFileViewPage(Result.Page);
        eItem:= page.FileView.FindItemByPIDL(PIDL);
        if assigned(eItem) then
        begin
          page.FileView.Selection.ClearAll;
          eItem.Selected:= true;
          eItem.Focused:= true;
          eItem.MakeVisible(emvMiddle);
        end;
      end;
    end;

  finally
    ns.Free;
    PIDLMgr.FreeAndNilPIDL(browsePIDL);
  end;
end;

{*------------------------------------------------------------------------------
  May more than one window run?
-------------------------------------------------------------------------------}
function MultipleWindowsAllowed: Boolean;
begin
  // Options > Tabs > Allow Multiple Windows (off by default): when off, a second start
  // brings the running window forward.  When on, every start opens its own window.  The
  // windows share one set of settings files, so the last window closed writes them last.
  // Before the main form and its settings exist the default (one window) applies.
  Result:= false;
  if assigned(MainForm) and assigned(MainForm.Settings) then
  begin
    Result:= MainForm.Settings.AllowMultipleWindows;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Quick Options Category Execute
-------------------------------------------------------------------------------}
procedure ExecuteQuickOptionsCategory(ActionID: Integer);
begin
  //
end;

{*------------------------------------------------------------------------------
  Quick Options Category Update
-------------------------------------------------------------------------------}
procedure UpdateQuickOptionsCategory(ActionID: Integer; TargetAction:
    TAction);
begin
  //
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Handle Command Line input
-------------------------------------------------------------------------------}
function HandleCmdParams(Str: WideString): Boolean;
var
  list: TStrings;
  i: Integer;
  pidl: PItemIDList;
  path, path2: WideString;
  TabOpened: Boolean;
  IsShortcut: Boolean;
  IsFile: Boolean;
  IsIcon: Boolean;
  NS: TNamespace;
begin
  Result:= false;
  list:= TStringList.Create;
  try
    list.Delimiter:= ',';
    list.StrictDelimiter:= true;
    list.DelimitedText:= Str;
    
    i:= 0;
    TabOpened:= false;
    IsShortcut:= false;
    IsFile:= false;
    IsIcon:= false;
    while i < list.Count do
    begin
      if IsSameText(list.Strings[i], '/idlist') and not TabOpened then
      begin
        i:= i + 1;
        if i < list.Count then
        begin
          pidl:= StringToPIDL(list.Strings[i]);
          if pidl <> nil then
          begin
            OpenFolderInTab(nil, pidl, true, true);
            Result:= true;
            TabOpened:= true;
          end;
        end;
        IsShortcut:= false;
        IsFile:= false;
        IsIcon:= false;
      end
      else if IsSameText(list.Strings[i], '/n') then
      begin
        TabOpened:= false;
        IsShortcut:= false;
        IsFile:= false;
        IsIcon:= false;
      end
      else if IsSameText(list.Strings[i], '/link') then
      begin
        TabOpened:= false;
        IsShortcut:= true;
        IsFile:= false;
        IsIcon:= false;
      end
      else if IsSameText(list.Strings[i], '/f') then
      begin
        TabOpened:= false;
        IsShortcut:= false;
        IsFile:= true;
        IsIcon:= false;
      end
      else if IsSameText(list.Strings[i], '/icon') then
      begin
        TabOpened:= false;
        IsShortcut:= false;
        IsFile:= false;
        IsIcon:= true;
      end
      else if SameText(Copy(list.Strings[i], 1, 9), '/session:') then
      begin
        // handled at startup (TCESessions.LoadSessionFromCommandLine); not a folder
      end
      else if list.Strings[i] <> '' then
      begin
        path:= list.Strings[i];
        if IsIcon then
        begin
          if not FileExists(path) then
          path:= DecodeRelativePath(path);
          if FileExists(path) then
          begin
            try
              Application.Icon.LoadFromFile(path);
            except
            end;
          end;
          IsIcon:= false;
        end
        else
        begin
          // Open File
          if IsFile then
          begin
            if not FileExists(path) then
            path:= DecodeRelativePath(path);
            if FileExists(path) then
            begin
              OpenFileInTab(path, true, false);
              Result:= true;
              TabOpened:= true;
            end;
            IsFile:= false;
          end;
          // Open Shortcut
          if IsShortcut then
          begin
            if not FileExists(path) then
            path:= DecodeRelativePath(path);
            if FileExists(path) then
            begin
              NS:= TNamespace.CreateFromFileName(path);
              try
                if NS.Link then
                begin
                  OpenFolderInTab(nil, NS.ShellLink.TargetIDList, true, false);
                  Result:= true;
                  TabOpened:= true;
                end;
              finally
                NS.Free;
              end;
            end;
            IsShortcut:= false;
          end;
          // Open normal folder
          if not TabOpened then
          begin
            ReplaceSystemVariablePath(path);
            
            if path[1] = ':' then
            begin

              // Open Control Panel in explorer.exe. CE won't work properly with Vista+ control panels.
              if IsWindowsVista and (Pos(WideString('::{26EE0668-A00A-44D7-9371-BEB064C98683}'), path) = 1) then
              begin
                path:= 'shell:' + path;
                path2:= WideExpandEnviromentString('%windir%\explorer.exe');
                ShellExecuteW(0, 'open', PWideChar(path2), PWideChar(path), '', SW_SHOWNORMAL);
                Result:= false;
              end
              else
              begin
                OpenFolderInTab(nil, path, true, false);
                Result:= true;
                TabOpened:= true;
              end;
            end
            else
            begin
              if not DirExistsVET(path, false) then
              path:= DecodeRelativePath(path);
              if DirExistsVET(path, false) then
              begin
                OpenFolderInTab(nil, path, true, false);
                Result:= true;
                TabOpened:= true;
              end
            end;
          end;
        end;
      end;
      i:= i + 1;
    end;
  finally
    list.Free;
  end;
end;

{-------------------------------------------------------------------------------
  Update All Actions
-------------------------------------------------------------------------------}
procedure UpdateAllActions;
begin
  if assigned(CEActions) then
  CEActions.UpdateAll
end;

{-------------------------------------------------------------------------------
  Handle Input message
-------------------------------------------------------------------------------}
procedure HandleInputMessage(var Msg : TMessage; var Handled: Boolean);
var
  ws: WideString;
begin
  case msg.Msg of
    // Single instance question
    WM_SingleInstance: begin
      if ((GetTickCount - fDisableSingleInstanceTemporarily) > 30000) and not MultipleWindowsAllowed then
      Msg.Result:= 0
      else
      Msg.Result:= -1;
      Handled:= true;
    end;
    // Copy Data for command line parameters
    WM_COPYDATA: begin
      ws:= PWideChar(TWMCopyData(Msg).CopyDataStruct.lpData);
      TWMCopyData(Msg).Result:= 0;
      HandleCmdParams(ws);
      Handled:= true;
    end;
    // Make CE Visible
    WM_MakeVisible: begin
      MainForm.MakeVisible;
    end;
    // Execute Action
    WM_ExecuteAction: begin
      ExecuteCEAction(Msg.WParam);
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Execute Shortcuts

  Claude: GitHub #8 item 2 (CA-132). The Enabled state of the actions is only
  refreshed by UpdateTimer (every 500 ms). A key pressed shortly after the
  selection or focus changed (for example Delete right after a dropped file
  appears) found the action still disabled and was silently dropped. If the
  action is disabled, refresh its state first, so the key press is judged by
  the current state, not by one up to 500 ms old. Only the actions of the main
  action list are refreshed, since their Tag is the action ID.
-------------------------------------------------------------------------------}
function ExecuteShortcut(Action: TAction): Boolean;
begin
  if assigned(Action) then
  begin
    if (not Action.Enabled) and (Action.Tag > 0) and
       (Action.ActionList = CEActions.ActionList) then
    begin
      UpdateCEAction(Action.Tag, Action);
    end;
    Result:= Action.Execute;
  end
  else
  begin
    Result:= false;
  end;
end;

{-------------------------------------------------------------------------------
  Find Action by shortcut
-------------------------------------------------------------------------------}
function FindActionByShortcut(AActionList: TActionList; AShortcut: TShortcut;
    AOffset: Integer = -1): TAction;
var
  i,i2: Integer;
  act: TAction;
begin
  Result:= nil;
  for i:= 0 to AActionList.ActionCount-1 do
  begin
    act:= TAction(AActionList.Actions[i]);
    if act.ShortCut = AShortcut then
    begin
      Result:= act;
      break;
    end
    else
    begin
      for i2:= 0 to act.SecondaryShortCuts.Count - 1 do
      begin
        if TShortCut(NativeInt(act.SecondaryShortCuts.Objects[i2])) = AShortcut then
        begin
          Result:= act;
          break;
        end;
      end;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  FindActionByName
-------------------------------------------------------------------------------}
function FindActionByName(AActionList: TActionList; AName: String): TAction;
var
  i: Integer;
begin
  Result:= nil;
  for i:= 0 to AActionList.ActionCount-1 do
  begin
    if AActionList.Actions[i].Name = AName then
    begin
      Result:= TAction(AActionList.Actions[i]);
      break;
    end;
  end;
end;

{##############################################################################}
// Global context menu items

{-------------------------------------------------------------------------------
  Do GlobalContextMenuShow
-------------------------------------------------------------------------------}
procedure DoGlobalContextMenuShow(Sender: TObject; Namespace: TNamespace; Menu:
    hMenu; var Allow: Boolean);

  // Insert a text item into the shell context menu (Unicode only; the 1582
  // original also had an ANSI branch for Windows 9x which is gone).
  procedure DoInsertMenuItem(const ACaption: WideString; AID: Cardinal; APos: Cardinal = 0);
  var
    infoW: TMenuItemInfoW;
  begin
    FillChar(infoW, SizeOf(infoW), #0);
    infoW.cbSize:= SizeOf(infoW);
    infoW.fMask:= MIIM_TYPE or MIIM_ID or MIIM_STATE;
    infoW.fType:= MFT_STRING;
    infoW.dwTypeData:= PWideChar(ACaption);
    infoW.cch:= Length(ACaption) + 1;
    infoW.wID:= AID;
    InsertMenuItemW(Menu, APos, true, infoW);
  end;

var
  infoA: TMenuItemInfoA;
  ws: WideString;
  pos: Integer;
begin
  pos:= 0;
  if Namespace.FileSystem then
  begin
    // Add "Open in new tab" item
    ws:= _('Open in new tab');
    DoInsertMenuItem(ws, 664, pos);
    pos:= pos + 1;

    if Namespace.Folder then
    begin
      // Add "Open in Workspace" item
      ws:= _('Open in Workspace');
      DoInsertMenuItem(ws, 934, pos);
      pos:= pos + 1;
    end;

    // Add Separator
    FillChar(infoA, SizeOf(infoA), #0);
    infoA.cbSize:= SizeOf(infoA);
    infoA.fMask:= MIIM_TYPE or MIIM_ID;
    infoA.fType:= MFT_SEPARATOR;
    InsertMenuItemA(Menu, pos, true, infoA);
  end;
end;

{-------------------------------------------------------------------------------
  Do GlobalContextMenuCmd
-------------------------------------------------------------------------------}
procedure DoGlobalContextMenuCmd(Sender: TObject; Namespace: TNamespace; Verb:
    string; MenuItemID: Integer; var Handled: Boolean);
var
  item: TEasyItem;
  ns: TNamespace;
begin
  // Handle "Open in new tab"
  if MenuItemID = 664 then
  begin
    // quick hack to open multiple folders!
    if (Sender is TCECustomFileView) and
       (TCECustomFileView(Sender).Selection.Count > 0) then
    begin
      item:= TCECustomFileView(Sender).Selection.First;
      while assigned(item) do
      begin
        if TCECustomFileView(Sender).ValidateNamespace(item, ns) then
        begin
          if ns.Folder then
          begin
            OpenFolderInTab(Sender, ns.AbsolutePIDL,
              MainForm.TabSet.Settings.OpenTabSelect);
          end
          else if ns.FileSystem then
          begin
            //if ns.Link then
            //ns.ShellLink.
            OpenFileInTab(ns.NameForParsing, MainForm.TabSet.Settings.OpenTabSelect);
          end;
        end;
        item:= TCECustomFileView(Sender).Selection.Next(item);
      end;
    end
    else
    OpenFolderInTab(Sender, Namespace.AbsolutePIDL, MainForm.TabSet.Settings.OpenTabSelect);
  end
  // Handle "Open in Workspace" item
  else if MenuItemID = 934 then
  begin
    CEWorkspacePanel.FileView.BrowseToByPIDL(Namespace.AbsolutePIDL);
  end;
end;

{-------------------------------------------------------------------------------
  Handle Exe Commands (Runs before UI has been created!
    If Result=true, CE will terminate after this function)
-------------------------------------------------------------------------------}
function HandleExeCommands: Boolean;
var
  doShell: Boolean;
  ws, path: WideString;
  index, count: Integer;
begin
  Result:= false;
  // "/unregister" (run by the uninstaller): remove the Default File Manager entry and
  // exit without starting the program.
  for index:= 1 to ParamCount do
  begin
    if SameText(ParamStr(index), '/unregister') then
    begin
      UnRegisterDefaultFileManager(CE_DefaultFileManagerName);
      Result:= true;
      Exit; // -->
    end;
  end;

  if IsWindowsVista then // NOTICE: at the moment there's nothing to do prior to vista.
  begin
    doShell:= false;
    count:= ParamCount;
    for index:= 1 to count do
    begin
      ws:= ParamStr(index);
      if not doShell then
      begin
        if ws = '/shell' then
        begin
          doShell:= true;
        end;
      end
      else
      begin
        if IsWindowsVista then
        begin
          // Control Panel
          if (Pos(WideString('::{26EE0668-A00A-44D7-9371-BEB064C98683}'), ws) = 1) or
             (Pos(WideString('::{21EC2020-3AEA-1069-A2DD-08002B30309D}'), ws) = 1) then
          begin
            path:= WideExpandEnviromentString('%windir%\explorer.exe');
            ws:= 'shell:' + ws;
            ShellExecuteW(0, 'open', PWideChar(path), PWideChar(ws), '', SW_SHOWNORMAL);
            Result:= true;
          end;
        end;
      end;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  OpenPIDLInTab
-------------------------------------------------------------------------------}
function OpenPIDLInTab(Sender: TObject; APIDL: PItemIDList; SelectTab: Boolean
    = true; ActivateApp: Boolean = false; ForceNewTab: Boolean = false):
    TCESpTabItem;
var
  ns: TNamespace;
begin
  Result:= nil;
  if not assigned(APIDL) then
  Exit;

  ns:= TNamespace.Create(APIDL, nil);
  try
    ns.FreePIDLOnDestroy:= false;
    if ns.FileSystem and not ns.Folder then
    Result:= OpenFileInTab(ns.NameForParsing, SelectTab, ActivateApp)
    else
    Result:= OpenFolderInTab(Sender, APIDL, SelectTab, ActivateApp, ForceNewTab);
  finally
    ns.Free;
  end;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  On Application Activate
-------------------------------------------------------------------------------}
procedure TCEActions.ApplicationEventsActivate(Sender: TObject);
begin
  //UpdateAll;  // why is this called here?
end;

{*------------------------------------------------------------------------------
  Application Messages
-------------------------------------------------------------------------------}
procedure TCEActions.ApplicationEventsMessage(var Msg: tagMSG;
  var Handled: Boolean);
begin
  // Do nothing for now
//  case Msg.message of
//    512..525: MouseAction(Msg, Handled);
//  end;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  On BackgroundCMItems_up Popup
-------------------------------------------------------------------------------}
procedure TCEActions.BackgroundCMItems_upPopup(Sender: TObject);
var
  item: TMenuItem;
  page: TCEFileViewPage;
  col: TEasyColumn;
begin
  if GlobalPathCtrl.ActivePage is TCEFileViewPage then
  begin
    MenuItem_ArragneBy.Clear;
    page:= TCEFileViewPage(GlobalPathCtrl.ActivePage);
    col:= page.FileView.Header.FirstVisibleColumn;
    while assigned(col) do
    begin
      item:= BackgroundCMItems_up.CreateMenuItem;
      item.Caption:= col.Caption;
      item.OnClick:= DoAssigneByClick;
      item.Tag:= NativeInt(col);
      item.RadioItem:= true;
      if col.SortDirection <> esdNone then
      item.Checked:= true;
      MenuItem_ArragneBy.Add(item);
      col:= page.FileView.Header.NextVisibleColumn(col);
    end;
    item:= BackgroundCMItems_up.CreateMenuItem;
    item.Caption:= '-';
    item.Tag:= 0;
    MenuItem_ArragneBy.Add(item);

    item:= BackgroundCMItems_up.CreateMenuItem;
    item.Caption:= _('More...');
    item.Tag:= -1;
    item.OnClick:= DoAssigneByClick;
    MenuItem_ArragneBy.Add(item);

    // Group By
      // Sho in Groups
    MenuItem_GroupBy.Clear;
    item:= BackgroundCMItems_up.CreateMenuItem;
    item.Caption:= _('Show in Groups');
    item.Checked:= page.FileView.Grouped;
    item.Tag:= -2;
    item.OnClick:= DoGroupByClick;
    MenuItem_GroupBy.Add(item);
      // separator
    item:= BackgroundCMItems_up.CreateMenuItem;
    item.Caption:= '-';
    item.Tag:= 0;
    MenuItem_GroupBy.Add(item);
      // group by items
    col:= page.FileView.Header.FirstVisibleColumn;
    while assigned(col) do
    begin
      item:= BackgroundCMItems_up.CreateMenuItem;
      item.Caption:= col.Caption;
      item.OnClick:= DoGroupByClick;
      item.Tag:= NativeInt(col);
      item.RadioItem:= true;
      item.Checked:= page.FileView.GroupingColumn = col.Index;
      MenuItem_GroupBy.Add(item);
      col:= page.FileView.Header.NextVisibleColumn(col);
    end;
      // separator
    item:= BackgroundCMItems_up.CreateMenuItem;
    item.Caption:= '-';
    item.Tag:= 0;
    MenuItem_GroupBy.Add(item);

    item:= BackgroundCMItems_up.CreateMenuItem;
    item.Caption:= _('More...');
    item.Tag:= -1;
    item.OnClick:= DoGroupByClick;
    MenuItem_GroupBy.Add(item);
  end;
end;

{-------------------------------------------------------------------------------
  Do AssigneBy Click
-------------------------------------------------------------------------------}
procedure TCEActions.DoAssigneByClick(Sender: TObject);
var
  item: TMenuItem;
  col, tmpCol: TEasyColumn;
  view: TCECustomFileView;
begin
  item:= TMenuItem(Sender);
  if item.Tag = -1 then
  begin
    if GlobalPathCtrl.ActivePage is TCEFileViewPage then
    begin
      TCEFileViewPage(GlobalPathCtrl.ActivePage).ShowHeaderSelector;
    end;
  end
  else
  begin
    col:= TEasyColumn(item.Tag);
    view:= TCECustomFileView(col.OwnerListview);
    view.BeginUpdate;
    try
      tmpCol:= view.Header.FirstColumn;
      while assigned(tmpCol) do
      begin
        if tmpCol <> col then
        tmpCol.SortDirection:= esdNone
        else
        tmpCol.SortDirection:= esdAscending;
        tmpCol:= view.Header.NextColumn(tmpCol);
      end;
    finally
      view.EndUpdate(true);
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Do GlobalContextMenuCmd
-------------------------------------------------------------------------------}
procedure TCEActions.DoGlobalContextMenuCmd(Namespace: TNamespace; Verb:
    string; MenuItemID: Integer;  var Handled: Boolean);
begin
  dCE_Actions.DoGlobalContextMenuCmd(MainForm, Namespace, Verb, MenuItemID, Handled);
end;


{-------------------------------------------------------------------------------
  Do GlobalContextMenuShow
-------------------------------------------------------------------------------}
procedure TCEActions.DoGlobalContextMenuShow(Namespace: TNamespace; Menu:
    hMenu; var Allow: Boolean);
begin
  dCE_Actions.DoGlobalContextMenuShow(MainForm, Namespace, Menu, Allow);
end;

{-------------------------------------------------------------------------------
  Do GroupBy Click
-------------------------------------------------------------------------------}
procedure TCEActions.DoGroupByClick(Sender: TObject);
var
  item: TMenuItem;
  col: TEasyColumn;
  page: TCEFileViewPage;
begin
  if GlobalPathCtrl.ActivePage is TCEFileViewPage then
  page:= TCEFileViewPage(GlobalPathCtrl.ActivePage)
  else
  Exit;
  
  item:= TMenuItem(Sender);
  if item.Tag = -2 then
  begin
    page.FileView.Grouped:= not page.FileView.Grouped;
  end
  else if item.Tag = -1 then
  begin
    page.ShowHeaderSelector;
  end
  else
  begin
    col:= TEasyColumn(item.Tag);
    if assigned(col) then
    page.FileView.GroupingColumn:= col.Index;
  end;
end;

{-------------------------------------------------------------------------------
  Handle Global ContextPopup
-------------------------------------------------------------------------------}
procedure TCEActions.HandleGlobalContextPopup(Sender: TObject; MousePos:
    TPoint; var Handled: Boolean);
begin
  if Sender = MainForm then
  begin
    MousePos:= MainForm.ClientToScreen(MousePos);
    MainForm.PanelsPopupMenu.Popup(MousePos.X, MousePos.Y);
  end;
  Handled:= true;
end;

{-------------------------------------------------------------------------------
  Update All actions
-------------------------------------------------------------------------------}
procedure TCEActions.UpdateAll;
var
  act: TAction;
  i: Integer;
begin
  UpdateTimer.Enabled:= false;

  if MainForm.CEIsClosing then
  Exit;
  
  try
    for i:= 0 to ActionList.ActionCount - 1 do
    begin
      act:= TAction(ActionList.Actions[i]);
      UpdateCEAction(act.Tag, act);
    end;
  finally
    UpdateTimer.Enabled:= true;
  end;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  Create an instance of TCEHotkeySettings
-------------------------------------------------------------------------------}
constructor TCEHotkeySettings.Create;
begin
  inherited;
  fModifiedActions:= TObjectList.Create(false);
end;

{-------------------------------------------------------------------------------
  Destroy TCEHotkeySettings
-------------------------------------------------------------------------------}
destructor TCEHotkeySettings.Destroy;
begin
  fModifiedActions.Free;
  inherited;
end;

{-------------------------------------------------------------------------------
  Load
-------------------------------------------------------------------------------}
procedure TCEHotkeySettings.Load(AAppStorage: TCEAppSettings; ANode: TDOMNode);
var
  chNode: TDOMNode;
  act: TAction;
  i: Integer;
  s: TShortcut;
  list: TStrings;
begin
  if not assigned(Actions) then
  Exit;
  
  if ANode.HasChildNodes then
  begin
    fModifiedActions.Clear;

    // load shortcuts
    list:= TStringList.Create;
    try
      list.Delimiter:= ',';
      // get action node
      chNode:= ANode.FirstChild;
      while assigned(chNode) do
      begin
        // find action
        act:= FindActionByName(Actions, chNode.NodeName);
        if assigned(act) then
        begin
          // clear default shortcuts
          act.ShortCut:= 0;
          act.SecondaryShortCuts.Clear;
          fModifiedActions.Add(act);
          // add shortcuts
          list.DelimitedText:= chNode.TextContent;
          for i:= 0 to list.Count - 1 do
          begin
            s:= StrToIntDef(list.Strings[i], 0);
            if (i = 0) or (act.ShortCut = 0) then
            act.ShortCut:= s
            else
            begin
              if s <> 0 then
              act.SecondaryShortCuts.AddObject(ShortCutToText(s), TObject(NativeInt(s)));
            end;
          end;
        end;
        // get next action node
        chNode:= chNode.NextSibling;
      end;
    finally
      list.Free;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Save
-------------------------------------------------------------------------------}
procedure TCEHotkeySettings.Save(AAppStorage: TCEAppSettings; ANode: TDOMNode);
var
  chNode: TDOMNode;
  act: TAction;
  i,i2: Integer;
  s: String;
begin
  if assigned(Actions) then
  begin
    // clear all first
    TDOMElementHack(ANode).FreeChildren;
    // loop modified actions
    for i:= 0 to ModifiedActions.Count - 1 do
    begin
      act:= TAction(ModifiedActions.Items[i]);
      // create node with action's name
      chNode:= AAppStorage.XML.CreateElement(act.Name);
      ANode.AppendChild(chNode);
      if act.ShortCut <> 0 then
      begin
        // convert shortcuts to string: '32,144,98...'
        s:= IntToStr(act.ShortCut);
        for i2:= 0 to act.SecondaryShortCuts.Count - 1 do
        s:= s + ',' + IntToStr(act.SecondaryShortCuts.ShortCuts[i2]);
        // add shortcuts to node's text content
        chNode.TextContent:= s;
      end;
    end;
  end;
end;



{##############################################################################}

{-------------------------------------------------------------------------------
  Create an instance of TCEGlobalHotkeys
-------------------------------------------------------------------------------}
constructor TCEGlobalHotkeys.Create;
begin
  inherited;
  fHotkeyActions:= TObjectList.Create(false);
  fHotkeys:= TList.Create;
end;

{-------------------------------------------------------------------------------
  Destroy TCEGlobalHotkeys
-------------------------------------------------------------------------------}
destructor TCEGlobalHotkeys.Destroy;
begin
  Clear;
  fHotkeys.Free;
  fHotkeyActions.Free;
  inherited;
end;

{-------------------------------------------------------------------------------
  Add Hotkey (Return index if RegisterHotKey succeeded, else -1)
-------------------------------------------------------------------------------}
function TCEGlobalHotkeys.AddHotkey(AAction: TAction; AHotkey:
    TShortcut): Integer;
begin
  Result:= -1;
  if IsRegistered then
  Raise Exception.CreateFmt('Unregister hotkeys before modifying list!', []);

  if assigned(AAction) and (AHotkey <> 0) then
  begin
    Result:= fHotkeyActions.Add(AAction);
    fHotkeys.Add(Pointer(NativeInt(AHotkey)));
  end;
end;

{-------------------------------------------------------------------------------
  Can Register (returns true if can register)
-------------------------------------------------------------------------------}
function TCEGlobalHotkeys.CanRegister(AAction: TAction; AHotkey: TShortcut):
    Boolean;
var
  key: Word;
  shift: TShiftState;
  i: Integer;
begin
  Result:= false;
  if assigned(AAction) and (AHotkey <> 0) then
  begin
    // Check if hotkey is already on the list
    for i:= 0 to fHotkeys.Count - 1 do
    begin
      if AHotkey = TShortcut(NativeInt(fHotkeys.Items[i])) then
      Exit;
    end;
    // Register Hotkey
    ShortCutToKey(AHotkey, key, shift);
    if RegisterHotKey(MsgHandle, Integer(NativeUInt(AAction) and $BFFF), ShiftState2Modifier(shift), key) then
    begin
      Result:= true;
      UnregisterHotKey(MsgHandle, Integer(NativeUInt(AAction) and $BFFF));
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Clear
-------------------------------------------------------------------------------}
procedure TCEGlobalHotkeys.Clear;
begin
  UnRegisterAll;
  fHotkeyActions.Clear;
  fHotkeys.Clear;
end;

{-------------------------------------------------------------------------------
  Delete Hotkey
-------------------------------------------------------------------------------}
procedure TCEGlobalHotkeys.DeleteHotkey(Index: Integer);
begin
  if IsRegistered then
  Raise Exception.CreateFmt('Unregister hotkeys before modifying list!', []);
  
  if (Index > -1) and (Index < fHotkeyActions.Count) then
  begin
    fHotkeyActions.Delete(Index);
    fHotkeys.Delete(Index);
  end;
end;

{-------------------------------------------------------------------------------
  Execute Hotkey
-------------------------------------------------------------------------------}
procedure TCEGlobalHotkeys.ExecuteHotkey(id: Integer);
begin
  if (id > -1) and (id < fHotkeyActions.Count) then
  begin
    TAction(fHotkeyActions.Items[id]).Execute;
  end;
end;

{-------------------------------------------------------------------------------
  Get Action
-------------------------------------------------------------------------------}
function TCEGlobalHotkeys.GetAction(AIndex: Integer): TAction;
begin
  Result:= TAction(fHotkeyActions.Items[AIndex]);
end;

{-------------------------------------------------------------------------------
  Get Count
-------------------------------------------------------------------------------}
function TCEGlobalHotkeys.GetCount: Integer;
begin
  Result:= fHotkeyActions.Count;
end;

{-------------------------------------------------------------------------------
  Get Hotkey (by index)
-------------------------------------------------------------------------------}
function TCEGlobalHotkeys.GetHotkey(AIndex: Integer): TShortcut;
begin
  Result:= TShortcut(NativeInt(fHotkeys.Items[AIndex]));
end;

{-------------------------------------------------------------------------------
  Get Hotkey (by action)
-------------------------------------------------------------------------------}
function TCEGlobalHotkeys.GetHotkey(AAction: TAction): TShortcut;
var
  i: Integer;
begin
  Result:= 0;
  i:= fHotkeyActions.IndexOf(AAction);
  if i > -1 then
  Result:= TShortcut(NativeInt(fHotkeys.Items[i]));
end;

{-------------------------------------------------------------------------------
  Get Hotkeys (Returns number of hotkeys found. Object field in the list will contain index of the hotkey)
-------------------------------------------------------------------------------}
function TCEGlobalHotkeys.GetHotkeys(AAction: TAction; AResults: TStrings):
    Integer;
var
  i: Integer;
begin
  Result:= 0;
  if assigned(AResults) then
  begin
    AResults.Clear;
    for i:= 0 to fHotkeyActions.Count - 1 do
    begin
      if AAction = fHotkeyActions.Items[i] then
      begin
        AResults.AddObject(ShortCutToText(TShortcut(NativeInt(fHotkeys.Items[i]))), TObject(NativeInt(i)));
      end;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Index Of
-------------------------------------------------------------------------------}
function TCEGlobalHotkeys.IndexOf(AAction: TAction): Integer;
begin
  Result:= fHotkeyActions.IndexOf(AAction);
end;

{-------------------------------------------------------------------------------
  Replace
-------------------------------------------------------------------------------}
procedure TCEGlobalHotkeys.Replace(AIndex: Integer; AAction: TAction; AHotkey:
    TShortcut);
begin
  if IsRegistered then
  Raise Exception.CreateFmt('Unregister hotkeys before modifying list!', []);
  
  fHotkeyActions.Items[AIndex]:= AAction;
  fHotkeys.Items[AIndex]:= Pointer(NativeInt(AHotkey));
end;

{-------------------------------------------------------------------------------
  Load
-------------------------------------------------------------------------------}
procedure TCEGlobalHotkeys.Load(AAppStorage: TCEAppSettings; ANode:
    TDOMNode);
var
  chNode: TDOMNode;
  act: TAction;
begin
  if not assigned(Actions) then
  Exit;
  
  UnRegisterAll;
  
  if ANode.HasChildNodes then
  begin
    // Clear default shortcuts
    Clear;
    // get action node
    chNode:= ANode.FirstChild;
    while assigned(chNode) do
    begin
      // find action
      act:= FindActionByName(Actions, chNode.NodeName);
      if assigned(act) then
      begin
        // add hotkey
        AddHotkey(act, StrToIntDef(chNode.TextContent, 0));
      end;
      // get next action node
      chNode:= chNode.NextSibling;
    end;
  end;
  RegisterAll;
end;

{-------------------------------------------------------------------------------
  Save
-------------------------------------------------------------------------------}
procedure TCEGlobalHotkeys.Save(AAppStorage: TCEAppSettings; ANode:
    TDOMNode);
var
  chNode: TDOMNode;
  i: Integer;
begin
  // clear all first
  TDOMElementHack(ANode).FreeChildren;
  // loop actions
  for i:= 0 to fHotkeyActions.Count - 1 do
  begin
    // create node with action's name
    chNode:= AAppStorage.XML.CreateElement(TAction(fHotkeyActions.Items[i]).Name);
    ANode.AppendChild(chNode);
    // add hotkey to text content
    chNode.TextContent:= IntToStr(Integer(NativeInt(fHotkeys.Items[i])));
  end;
end;

{-------------------------------------------------------------------------------
  Register All
-------------------------------------------------------------------------------}
procedure TCEGlobalHotkeys.RegisterAll;
var
  i: Integer;
  key: Word;
  shift: TShiftState;
begin
  if not IsRegistered then
  begin
    for i:= 0 to fHotkeyActions.Count - 1 do
    begin
      ShortCutToKey(TShortcut(NativeInt(fHotkeys.Items[i])), key, shift);
      RegisterHotKey(MsgHandle, i, ShiftState2Modifier(shift), key);
    end;
    fIsRegistered:= true;
  end;
end;

{-------------------------------------------------------------------------------
  UnRegister All
-------------------------------------------------------------------------------}
procedure TCEGlobalHotkeys.UnRegisterAll;
var
  i: Integer;
begin
  if IsRegistered then
  begin
    for i:= 0 to fHotkeyActions.Count - 1 do
    begin
      UnregisterHotKey(MsgHandle, i);
    end;
    fIsRegistered:= false;
  end;
end;

end.
