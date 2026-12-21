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
//  The Original Code is fCE_PoEditor.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit fCE_PoEditor;
{$WARN SYMBOL_PLATFORM OFF} // Windows-only application

interface

uses
  // CE Units
  CE_LanguageUtils, CE_LanguageCodes, CE_ProcessUtils, fCE_PoEditor_NewForm,
  fCE_PoEditor_DeleteForm, CE_LanguageEngine, dCE_Images, CE_AppSettings,
  // VSTools
  MPCommonUtilities,
  // VT
  VirtualTrees, VirtualTrees.Types, VirtualTrees.BaseTree,
  // SpTBX, TBX, TB2000
  SpTBXTabs, SpTBXControls, SpTBXDkPanels,
  SpTBXItem, TB2Item, TB2ExtItems, SpTBXEditors, TB2Dock, TB2Toolbar,
  // System Units
  Windows, Messages, ShellAPI, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, ComCtrls, Buttons, ActnList, fCE_TabPage;

type
  PPOListItem = ^APOListItem;
  APOListItem = record
    PoItem: TCEPOItem;
  end;

  TCEPoEditor = class(TFrame)
    SpTBXDock1: TSpTBXDock;
    SpTBXToolbar1: TSpTBXToolbar;
    SpTBXItem2: TSpTBXItem;
    SpTBXItem3: TSpTBXItem;
    SpTBXSeparatorItem1: TSpTBXSeparatorItem;
    ActionList: TActionList;
    act_save: TAction;
    act_new: TAction;
    act_apply: TAction;
    TabControl: TSpTBXTabControl;
    SpTBXTabItem1: TSpTBXTabItem;
    WordsSheet: TSpTBXTabSheet;
    SpTBXTabItem2: TSpTBXTabItem;
    SettingsSheet: TSpTBXTabSheet;
    Translation_panel: TPanel;
    horz_splitter: TSpTBXSplitter;
    vert_splitter: TSpTBXSplitter;
    PoItemStrID_panel: TSpTBXPanel;
    PoItemStrMsg_panel: TSpTBXPanel;
    PoList_panel: TSpTBXPanel;
    PoList: TVirtualStringTree;
    PoItemStrID: TMemo;
    PoItemStrMsg: TMemo;
    SpTBXPanel1: TSpTBXPanel;
    SpTBXButton1: TSpTBXButton;
    TntLabel5: TLabel;
    TntLabel6: TLabel;
    LanguagesCombo: TSpTBXComboBox;
    TBControlItem1: TTBControlItem;
    TntLabel1: TLabel;
    TntLabel2: TLabel;
    TntLabel3: TLabel;
    TntLabel4: TLabel;
    label1: TLabel;
    label2: TLabel;
    LanguageList: TComboBox;
    label_pot_rev: TLabel;
    label_translation_rev: TLabel;
    edit_translators_name: TEdit;
    edit_translators_email: TEdit;
    edit_translation_version: TEdit;
    panel_startup: TSpTBXPanel;
    label_startup: TSpTBXLabel;
    SpTBXItem1: TSpTBXItem;
    SpTBXSeparatorItem2: TSpTBXSeparatorItem;
    SpTBXItem4: TSpTBXItem;
    act_close: TAction;
    SpTBXItem5: TSpTBXItem;
    SpTBXSeparatorItem3: TSpTBXSeparatorItem;
    SpTBXSeparatorItem4: TSpTBXSeparatorItem;
    act_delete: TAction;
    procedure act_applyExecute(Sender: TObject);
    procedure act_closeExecute(Sender: TObject);
    procedure act_deleteExecute(Sender: TObject);
    procedure act_newExecute(Sender: TObject);
    procedure act_saveExecute(Sender: TObject);
    procedure act_Update(Sender: TObject);
    procedure edit_translation_versionChange(Sender: TObject);
    procedure edit_translators_Change(Sender: TObject);
    procedure LanguageListChange(Sender: TObject);
    procedure LanguagesComboItemClick(Sender: TObject);
    procedure PoItemStrMsgChange(Sender: TObject);
    procedure PoItemStrMsgKeyDown(Sender: TObject; var Key: Word; Shift:
        TShiftState);
    procedure PoItemStrMsg_panelResize(Sender: TObject);
    procedure PoListChange(Sender: TBaseVirtualTree; Node: PVirtualNode);
    procedure PoListCompareNodes(Sender: TBaseVirtualTree; Node1, Node2:
        PVirtualNode; Column: TColumnIndex; var Result: Integer);
    procedure PoListEdited(Sender: TBaseVirtualTree; Node: PVirtualNode; Column:
        TColumnIndex);
    procedure PoListGetText(Sender: TBaseVirtualTree; Node: PVirtualNode; Column:
        TColumnIndex; TextType: TVSTTextType; var CellText: string);
    procedure PoListHeaderClick(Sender: TVTHeader; HitInfo: TVTHeaderHitInfo);
    procedure PoListKeyAction(Sender: TBaseVirtualTree; var CharCode: Word; var
        Shift: TShiftState; var DoDefault: Boolean);
    procedure PoListMouseDown(Sender: TObject; Button: TMouseButton; Shift:
        TShiftState; X, Y: Integer);
    procedure PoListMouseUp(Sender: TObject; Button: TMouseButton; Shift:
        TShiftState; X, Y: Integer);
    procedure PoListNewText(Sender: TBaseVirtualTree; Node: PVirtualNode; Column:
        TColumnIndex; NewText: string);
  private
    fActiveLanguage: WideString;
    fCurrentShift: TShiftState;
    fPOT_Rev: Integer;
    fDomainName: String;
    fIsApplyed: Boolean;
    fLocaleDir: WideString;
    fOnTranslateUI: TNotifyEvent;
    fTranslationRev: Integer;
    poFileList: TStrings;
    procedure ForgetTranslation(const AName: WideString);
    procedure SetActiveLanguage(const Value: WideString);
    procedure SetDomainName(const Value: String);
    procedure SetIsChanged(const Value: Boolean);
    procedure ShowLanguageInTitle;
    procedure SetLocaleDir(const Value: WideString);
    procedure SetPOT_Rev(const Value: Integer);
    { Private declarations }
  protected
    fActiveFile: WideString;
    fIsChanged: Boolean;
    HeaderInfo: TStrings;
    procedure AssignListFromPoFile;
    procedure ResetChanged;
  public
    POFile: TCEPOFile;
    POTFile: TCEPOFile;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function ConfirmSaveChanges: Boolean;
    procedure CreateTranslationFile(const AFileName, ALanguage, ASourceFile:
        WideString);
    procedure GetTranslations;
    procedure LoadFromFile(AFilePath: WideString);
    procedure MergePOT(APOTFile: TCEPOFile; DeleteNonExisting: Boolean = false);
    procedure SaveToFile(AFilePath: WideString);
    property ActiveLanguage: WideString read fActiveLanguage write
        SetActiveLanguage;
    property POT_Rev: Integer read fPOT_Rev write SetPOT_Rev;
    property IsChanged: Boolean read fIsChanged write SetIsChanged;
    property DomainName: String read fDomainName write SetDomainName;
    property IsApplyed: Boolean read fIsApplyed write fIsApplyed;
    property LocaleDir: WideString read fLocaleDir write SetLocaleDir;
    property TranslationRev: Integer read fTranslationRev write fTranslationRev;
    { Public declarations }
  published
    property OnTranslateUI: TNotifyEvent read fOnTranslateUI write fOnTranslateUI;
  end;

  // Claude: Language Editor layout, saved in settings.xml (section LanguageEditor).
  // A value of 0 means "never saved", and the built-in size is used.
  TCEPoEditorSettings = class(TPersistent)
  private
    fLeft, fTop, fWidth, fHeight: Integer;
    fMaximized: Boolean;
    fOriginalColumnWidth, fDetailHeight, fOriginalPaneWidth: Integer;
  published
    property Left: Integer read fLeft write fLeft;
    property Top: Integer read fTop write fTop;
    property Width: Integer read fWidth write fWidth;
    property Height: Integer read fHeight write fHeight;
    property Maximized: Boolean read fMaximized write fMaximized;
    property OriginalColumnWidth: Integer read fOriginalColumnWidth write fOriginalColumnWidth;
    property DetailHeight: Integer read fDetailHeight write fDetailHeight;
    property OriginalPaneWidth: Integer read fOriginalPaneWidth write fOriginalPaneWidth;
  end;

  TCEPoEditorForm = class(TForm)
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure HandleKeyPress(Sender: TObject; var Key: Char);
  public
    PoEditor: TCEPoEditor;
    constructor CreateNew(AOwner: TComponent; Dummy: Integer); override;
    function GetTargetPPI: Integer;
    procedure RestoreLayout;
    procedure StoreLayout;
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  end;

var
  GlobalPoEditorSettings: TCEPoEditorSettings;

implementation

uses
  Main, CE_WideCompat, CE_VistaFuncs;

type
  TCustomFormAccess = class(TCustomForm);



{$R *.dfm}

procedure TrimList(AList: TStrings);
var
  i: Integer;
  nameW,valueW: WideString;
begin
  for i:= 0 to AList.Count - 1 do
  begin
    nameW:= AList.Names[i];
    valueW:= TrimLeft(AList.Values[nameW]);
    if (valueW <> '') then
    AList.Values[nameW]:= valueW;
  end;
end;

procedure AddSpaceToList(AList: TStrings);
var
  i: Integer;
begin
  for i:= 0 to AList.Count - 1 do
  begin
    // Claude: TrimLeft stops empty header fields gaining a space on every save
    AList.ValueFromIndex[i]:= ' ' + TrimLeft(AList.ValueFromIndex[i]);
  end;
end;

{*------------------------------------------------------------------------------
  Create an instance of TCEPoEditor
-------------------------------------------------------------------------------}
constructor TCEPoEditor.Create(AOwner: TComponent);
begin
  inherited;
  POList.NodeDataSize:= SizeOf(APOListItem);
  POFile:= TCEPOFile.Create;
  POTFile:= TCEPOFile.Create;
  HeaderInfo:= TStringList.Create;
  HeaderInfo.NameValueSeparator:= ':';
  // Init stuff
  GetLanguageNames(LanguageList.Items);
  LanguageList.Sorted:= true;
  fDomainName:= 'default';
  fActiveLanguage:= '';
  poFileList:= TStringList.Create;
  poFileList.NameValueSeparator:= '=';
  IsChanged:= false;
  IsApplyed:= true;
  TranslationRev:= 0;
  POT_Rev:= 0;
  CEGlobalTranslator.TranslateComponent(Self);
  POList.Header.Columns[0].Text:= _('Original');
  POList.Header.Columns[1].Text:= _('Translation');
end;

{*------------------------------------------------------------------------------
  Destroy TCEPoEditor
-------------------------------------------------------------------------------}
destructor TCEPoEditor.Destroy;
begin
  PoList.Clear;
  HeaderInfo.Free;
  poFileList.Free;
  POFile.Free;
  POTFile.Free;
  inherited;
end;

{*------------------------------------------------------------------------------
  Apply translation
-------------------------------------------------------------------------------}
procedure TCEPoEditor.act_applyExecute(Sender: TObject);
begin
  if fActiveFile <> '' then
  begin
    try
      if IsChanged then
      SaveToFile(fActiveFile);
    finally
      if assigned(fOnTranslateUI) then fOnTranslateUI(Self);
      IsApplyed:= true;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Claude: the Close button works like the window's X: the form's close query
  asks about unsaved changes and saves the window layout
-------------------------------------------------------------------------------}
procedure TCEPoEditor.act_closeExecute(Sender: TObject);
begin
  GetParentForm(Self).Close;
end;

{-------------------------------------------------------------------------------
  Claude: send a file to the Recycle Bin. Windows warns first if the drive has
  none and the file would be gone for good. Returns False if the file is still
  there; AAborted is True when that is because the user said no to Windows.
--------------------------------------------------------------------------------}
function RecycleFile(AOwner: HWND; const AFileName: String;
    out AAborted: Boolean): Boolean;
const
  cWantNukeWarning = $4000;   // FOF_WANTNUKEWARNING
var
  op: TSHFileOpStruct;
  from: String;
begin
  // the list of names ends with two nulls
  from:= AFileName + #0#0;
  FillChar(op, SizeOf(op), 0);
  op.Wnd:= AOwner;
  op.wFunc:= FO_DELETE;
  op.pFrom:= PChar(from);
  op.fFlags:= FOF_ALLOWUNDO or FOF_NOCONFIRMATION or FOF_SILENT or
              cWantNukeWarning;
  Result:= (SHFileOperation(op) = 0) and not op.fAnyOperationsAborted;
  AAborted:= op.fAnyOperationsAborted;
  Result:= Result and not FileExists(AFileName);
end;

{-------------------------------------------------------------------------------
  Claude: delete a translation chosen in a dialog, after a Yes/No question.
  Its folder is removed too if nothing else is in it.
--------------------------------------------------------------------------------}
procedure TCEPoEditor.act_deleteExecute(Sender: TObject);
var
  lang, fileName, msg: String;
  aborted: Boolean;
begin
  if not ShowDeleteTranslationDlg(LanguagesCombo.Items, lang) then
  Exit;
  fileName:= poFileList.Values[lang];
  if fileName = '' then
  Exit;
  // StringReplace, not Format: a translation that lost its %s must not fail
  msg:= StringReplace(_('The language file for %s will be deleted. Is that your intent?'),
                      '%s', lang, []);
  if (lang = fActiveLanguage) and IsChanged then
  msg:= msg + sLineBreak + sLineBreak + _('Its unsaved changes will be lost.');
  if WideMessageBox(Handle, _('Delete Language File'), msg,
     MB_ICONWARNING or MB_YESNO or MB_DEFBUTTON2) <> idYes then
  Exit;
  if not RecycleFile(Handle, fileName, aborted) then
  begin
    if not aborted then
    WideMessageBox(Handle, _('Delete Language File'),
      _('The language file could not be deleted.'), MB_ICONERROR or MB_OK);
    Exit;
  end;
  // succeeds only if the folder is empty
  RemoveDir(ExtractFileDir(fileName));
  ForgetTranslation(lang);
end;

{-------------------------------------------------------------------------------
  Claude: take a deleted translation out of the editor and CA. If it was the one
  being edited, the editor goes back to its starting screen; otherwise the open
  translation and its unsaved changes are left alone.
--------------------------------------------------------------------------------}
procedure TCEPoEditor.ForgetTranslation(const AName: WideString);
var
  index: Integer;
begin
  if AName = fActiveLanguage then
  begin
    // this also drops the unsaved changes and reads the list again
    GetTranslations;
    TabControl.Visible:= false;
    panel_startup.Visible:= true;
  end
  else
  begin
    index:= poFileList.IndexOfName(AName);
    if index > -1 then
    poFileList.Delete(index);
    index:= LanguagesCombo.Items.IndexOf(AName);
    if index > -1 then
    LanguagesCombo.Items.Delete(index);
    LanguagesCombo.ItemIndex:= LanguagesCombo.Items.IndexOf(fActiveLanguage);
  end;
  // if CA was using it, CA goes back to English
  MainForm.ForgetLanguage(AName);
  // again, in case CA's language just changed
  ShowLanguageInTitle;
end;

{*------------------------------------------------------------------------------
  Claude: if there are unsaved changes, ask whether to save them. Returns False
  if the user cancels, and the caller must then keep the current translation.
-------------------------------------------------------------------------------}
function TCEPoEditor.ConfirmSaveChanges: Boolean;
var
  res: Integer;
begin
  Result:= true;
  if IsChanged then
  begin
    // Claude: the title comes first. It names the editor, because this box can
    // appear away from the editor window, for instance when CA is exiting
    res:= WideMessageBox(Handle, _('Language Editor') + ': ' + _('data changed'),
                         _('Save changes before closing?'),
                         MB_ICONQUESTION or MB_YESNOCANCEL);
    if res = idYes then
    SaveToFile(fActiveFile)
    else if res = idCancel then
    Result:= false;
  end;
end;

{*------------------------------------------------------------------------------
  Claude: forget the "unsaved changes" state (a translation was just loaded, or
  the list was cleared). SetIsChanged ignores calls while no file is loaded.
-------------------------------------------------------------------------------}
procedure TCEPoEditor.ResetChanged;
begin
  fIsChanged:= false;
  fIsApplyed:= true;
end;

{*------------------------------------------------------------------------------
  Claude: write a new translation file with every entry filled in, so it works
  as it is and entries can be changed one at a time. Texts are copied from
  ASourceFile as saved on disk. With no source file, and for entries the source
  has not translated, the English text is used. The header is new.
-------------------------------------------------------------------------------}
procedure TCEPoEditor.CreateTranslationFile(const AFileName, ALanguage,
    ASourceFile: WideString);
var
  newFile, source: TCEPOFile;
  header: TStrings;
  i, index: Integer;

  procedure AddMissing(AFrom: TCEPOFile);
  var
    n: Integer;
  begin
    for n:= 0 to AFrom.Count - 1 do
    begin
      if (AFrom[n].MsgID <> '') and (newFile.IndexOf(AFrom[n].MsgID) < 0) then
      begin
        newFile.Add.MsgID:= AFrom[n].MsgID;
      end;
    end;
  end;

begin
  newFile:= TCEPOFile.Create;
  source:= TCEPOFile.Create;
  header:= TStringList.Create;
  try
    if ASourceFile <> '' then
    begin
      source.LoadFromFile(ASourceFile, false);
      source.Sort;
      source.Pack;
    end;
    // the master list first, then any extra entries the source file has
    if assigned(POTFile) then
    begin
      AddMissing(POTFile);
    end;
    AddMissing(source);
    newFile.Sort;
    for i:= 0 to newFile.Count - 1 do
    begin
      index:= source.IndexOf(newFile[i].MsgID);
      if (index > -1) and (source[index].MsgStr <> '') then
      begin
        newFile[i].MsgStr:= source[index].MsgStr;
      end
      else
      begin
        newFile[i].MsgStr:= newFile[i].MsgID;
      end;
    end;

    header.Add('Project-Id-Version: 1.0');
    header.Add('MIME-Version: 1.0');
    header.Add('Content-Type: text/plain; charset=UTF-8');
    header.Add('Content-Transfer-Encoding: 8bit');
    header.Add('CE-POT-Version: 0');
    header.Add('CE-Language: ' + ALanguage);
    newFile.Header.MsgStr:= EscapeString(header.Text);
    newFile.SaveToFile(AFileName, false);
  finally
    header.Free;
    source.Free;
    newFile.Free;
  end;
end;

{*------------------------------------------------------------------------------
  Create new translation
-------------------------------------------------------------------------------}
procedure TCEPoEditor.act_newExecute(Sender: TObject);
var
  lang: WideString;
  path: WideString;
  ws: WideString;
  sourceFile: WideString;
  i: Integer;
begin
  if not ConfirmSaveChanges then
  Exit;
  // Claude: the translation open now (if any) is what the new one starts from.
  // Remember it here; reloading the list below forgets it.
  sourceFile:= fActiveFile;
  if ShowNewTranslationDlg(fLocaleDir, lang, path) then
  begin
    if not DirectoryExists(path) then
    ForceDirectories(path);
    // Save PO
    ws:= IncludeTrailingBackslash(path) + DomainName + '.po';
    // Claude: never replace an existing translation with the empty template
    if FileExists(ws) then
    begin
      WideMessageBox(Handle, _('Create New Translation'),
        _('A translation with this name already exists. It will be opened; nothing was overwritten.'),
        MB_ICONINFORMATION or MB_OK);
    end
    else
    CreateTranslationFile(ws, lang, sourceFile);
    // Load to UI
    GetTranslations;
    for i:= 0 to poFileList.Count-1 do
    begin
      if CompareText(poFileList.ValueFromIndex[i], ws) = 0 then
      begin
        TabControl.ActiveTabIndex:= 0;
        ActiveLanguage:= poFileList.Names[i];
        break;
      end;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Save translatio
-------------------------------------------------------------------------------}
procedure TCEPoEditor.act_saveExecute(Sender: TObject);
begin
  if fActiveFile <> '' then
  begin
    SaveToFile(fActiveFile);
  end;
end;

{*------------------------------------------------------------------------------
  On action update
-------------------------------------------------------------------------------}
procedure TCEPoEditor.act_Update(Sender: TObject);
begin
  if Sender = act_save then
  act_save.Enabled:= IsChanged
  else if Sender = act_delete then
  act_delete.Enabled:= LanguagesCombo.Items.Count > 0
  else if Sender = act_apply then
  act_apply.Enabled:= not IsApplyed;
end;

{*------------------------------------------------------------------------------
  Assign List From PoFile
-------------------------------------------------------------------------------}
procedure TCEPoEditor.AssignListFromPoFile;
var
  data: PPOListItem;
  node: PVirtualNode;
  i: Integer;
begin
  PoList.Clear;
  PoList.BeginUpdate;
  try
    for i:= 0 to POFile.Count - 1 do
    begin
      node:= PoList.AddChild(nil);
      data:= PoList.GetNodeData(node);
      data.PoItem:= POFile.Items[i];
    end;
  finally
    PoList.SortTree(PoList.Header.SortColumn, PoList.Header.SortDirection, false);
    PoList.EndUpdate;
  end;
end;

{*------------------------------------------------------------------------------
  Version info change
-------------------------------------------------------------------------------}
procedure TCEPoEditor.edit_translation_versionChange(Sender: TObject);
begin
  HeaderInfo.Values['Project-Id-Version']:= edit_translation_version.Text;
  IsChanged:= true;
end;

{*------------------------------------------------------------------------------
  Translator info change
-------------------------------------------------------------------------------}
procedure TCEPoEditor.edit_translators_Change(Sender: TObject);
begin
  if edit_translators_email.Text <> '' then
  HeaderInfo.Values['Last-Translator']:= edit_translators_name.Text + ' <' + edit_translators_email.Text + '>'
  else
  HeaderInfo.Values['Last-Translator']:= edit_translators_name.Text;
  IsChanged:= true;
end;

{*------------------------------------------------------------------------------
  Get Translations
    -Enum Locale directory and add translations to LanguagesCombo.
-------------------------------------------------------------------------------}
procedure TCEPoEditor.GetTranslations;
var
  i: Integer;
begin
  LanguagesCombo.Items.Clear;
  poFileList.Clear;
  PoList.Clear;
  PoItemStrID.Clear;
  PoItemStrMsg.Clear;
  fActiveFile:= '';
  fActiveLanguage:= '';
  ShowLanguageInTitle;
  ResetChanged;
  GetPOLanguageList(fLocaleDir, fDomainName, poFileList);
  for i:= 0 to poFileList.Count - 1 do
  LanguagesCombo.Items.Add(poFileList.Names[i]);
end;

{*------------------------------------------------------------------------------
  On LanguageList Change
-------------------------------------------------------------------------------}
procedure TCEPoEditor.LanguageListChange(Sender: TObject);
begin
  HeaderInfo.Values['CE-Language']:= LanguageList.Text;
  IsChanged:= true;
end;

{*------------------------------------------------------------------------------
  Claude: open the translation picked in the combo box. Unsaved changes in the
  current one are offered for saving first; Cancel puts the combo back.
-------------------------------------------------------------------------------}
procedure TCEPoEditor.LanguagesComboItemClick(Sender: TObject);
var
  index: Integer;
begin
  index:= LanguagesCombo.ItemIndex;
  if index > -1 then
  begin
    if poFileList.Names[index] = fActiveLanguage then
    Exit;
    if ConfirmSaveChanges then
    ActiveLanguage:= poFileList.Names[index]
    else
    LanguagesCombo.ItemIndex:= LanguagesCombo.Items.IndexOf(fActiveLanguage);
  end;
end;

{*------------------------------------------------------------------------------
  Load PO file
-------------------------------------------------------------------------------}
procedure TCEPoEditor.LoadFromFile(AFilePath: WideString);
var
  ws: WideString;
  i,i2: Integer;
begin
  PoList.Clear;
  if not FileExists(AFilePath) then
  Exit;
  fActiveFile:= AFilePath;
  ShowLanguageInTitle;
  POFile.LoadFromFile(AFilePath);
  // Header info
  HeaderInfo.Clear;
  HeaderInfo.Text:= UnescapeString(POFile.Header.MsgStr);
  TrimList(HeaderInfo);
  edit_translators_name.OnChange:= nil;
  edit_translators_email.OnChange:= nil;
  edit_translation_version.OnChange:= nil;
  LanguageList.OnChange:= nil;
  try
    // Translator's name and email
    ws:= HeaderInfo.Values['Last-Translator'];
    i:= Pos(WideString('<'), ws);
    if i = 0 then
    begin
      edit_translators_name.Text:= ws;
      edit_translators_email.Text:= '';
    end
    else
    begin
      // Claude: the name may be empty, so do not index the character before '<'
      edit_translators_name.Text:= TrimRight(Copy(ws, 1, i-1));

      i:= i+1;
      i2:= Pos(WideString('>'), ws);
      if i2 > i then
      edit_translators_email.Text:= Copy(ws, i, i2-i)
      else
      edit_translators_email.Text:= '';
    end;
    // Version
    edit_translation_version.Text:= HeaderInfo.Values['Project-Id-Version'];
    // Language
    // Claude: a name typed in the New dialog is not in the stock list; add it
    ws:= HeaderInfo.Values['CE-Language'];
    if (ws <> '') and (LanguageList.Items.IndexOf(ws) < 0) then
    LanguageList.Items.Add(ws);
    LanguageList.ItemIndex:= LanguageList.Items.IndexOf(ws);
    // CE Translation version
    TranslationRev:= StrToIntDef(HeaderInfo.Values['CE-POT-Version'], 0);

    //if TranslationRev < POT_Rev then
    //begin
      MergePOT(POTFile);
      HeaderInfo.Values['CE-POT-Version']:= IntToStr(POT_Rev);
    //end;
    
    label_translation_rev.Caption:= IntToStr(TranslationRev);
  finally
    ResetChanged;
    POFile.Sort;
    POFile.Pack;
    AssignListFromPoFile;
    edit_translators_name.OnChange:= edit_translators_Change;
    edit_translators_email.OnChange:= edit_translators_Change;
    edit_translation_version.OnChange:= edit_translation_versionChange;
    LanguageList.OnChange:= LanguageListChange;
    TabControl.Visible:= true;
    panel_startup.Visible:= false;
  end;
end;

{*------------------------------------------------------------------------------
  Merge POT 
-------------------------------------------------------------------------------}
procedure TCEPoEditor.MergePOT(APOTFile: TCEPOFile; DeleteNonExisting: Boolean
    = false);
var
  i: Integer;
begin
  if assigned(APOTFile) then
  begin
    for i:= 0 to APOTFile.Count - 1 do
    begin
      if POFile.IndexOf(APOTFile[i].MsgId) < 0 then
        if APOTFile[i].MsgId <> '' then
        POFile.Add.Assign(APOTFile[i]);
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Save PO file
-------------------------------------------------------------------------------}
procedure TCEPoEditor.SaveToFile(AFilePath: WideString);
var
  list: TStrings;
begin
  list:= TStringList.Create;
  try
    list.Assign(HeaderInfo);
    AddSpaceToList(list);
    POFile.Header.MsgStr:= EscapeString(list.Text);
    POFile.SaveToFile(AFilePath, false);
    IsChanged:= false;
  finally
    list.Free;
  end;
end;

{*------------------------------------------------------------------------------
  On PoItemStrMsg Change
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoItemStrMsgChange(Sender: TObject);
var
  data: PPOListItem;
begin
  if PoList.FocusedNode <> nil then
  begin
    data:= PoList.GetNodeData(PoList.FocusedNode);
    data.PoItem.MsgStr:= PoItemStrMsg.Lines.Text;
    PoList.RepaintNode(PoList.FocusedNode);
    IsChanged:= true;
  end;
end;

{*------------------------------------------------------------------------------
  On PoItemStrMsg KeyDown
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoItemStrMsgKeyDown(Sender: TObject; var Key: Word;
    Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    if PoList.FocusedNode <> nil then
    begin
      if assigned(PoList.FocusedNode.NextSibling) then
      begin
        PoList.Selected[PoList.FocusedNode.NextSibling]:= true;
        PoList.FocusedNode:= PoList.FocusedNode.NextSibling;
      end;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  PoItemStrMsg_panel Resize
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoItemStrMsg_panelResize(Sender: TObject);
var
  r: TRect;
  ppi: Integer;
begin
  ppi:= TWinControl(Sender).CurrentPPI;
  if ppi <= 0 then
  ppi:= 96;
  r:= TWinControl(Sender).ClientRect;
  r.Left:= r.Left + MulDiv(5, ppi, 96);
  r.Top:= r.Top + MulDiv(24, ppi, 96);
  r.Bottom:= r.Bottom - MulDiv(5, ppi, 96);
  r.Right:= r.Right - MulDiv(5, ppi, 96);
  if Sender = PoItemStrMsg_panel then
  PoItemStrMsg.BoundsRect:= r
  else
  PoItemStrId.BoundsRect:= r;
end;

{*------------------------------------------------------------------------------
  On PoList Change
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoListChange(Sender: TBaseVirtualTree; Node:
    PVirtualNode);
var
  data: PPOListItem;
begin
  PoItemStrMsg.OnChange:= nil;
  try
    if Node = nil then
    begin
      PoItemStrID.Lines.Text:= '';
      PoItemStrMsg.Lines.Text:= '';
    end
    else
    begin
      data:= PoList.GetNodeData(Node);
      PoItemStrID.Lines.Text:= data.PoItem.MsgID;
      PoItemStrMsg.Lines.Text:= data.PoItem.MsgStr;
      PoItemStrMsg.SelStart:= Length(PoItemStrMsg.Lines.Text);
    end;
  finally
    PoItemStrMsg.OnChange:= PoItemStrMsgChange;
  end;
end;

{*------------------------------------------------------------------------------
  Compare Nodes
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoListCompareNodes(Sender: TBaseVirtualTree; Node1,
    Node2: PVirtualNode; Column: TColumnIndex; var Result: Integer);
var
  data1, data2: PPOListItem;
begin
  data1:= PoList.GetNodeData(Node1);
  data2:= PoList.GetNodeData(Node2);
  if Column = 0 then
  Result:= AnsiCompareText(data1.PoItem.MsgID, data2.PoItem.MsgID)
  else
  Result:= AnsiCompareText(data1.PoItem.MsgStr, data2.PoItem.MsgStr);
end;

{*------------------------------------------------------------------------------
  On PoList Edited
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoListEdited(Sender: TBaseVirtualTree; Node:
    PVirtualNode; Column: TColumnIndex);
begin
  if not PoList.Selected[Node] then
  PoList.FocusedNode:= PoList.GetFirstSelected;
end;

{*------------------------------------------------------------------------------
  On PoList GetText
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoListGetText(Sender: TBaseVirtualTree; Node:
    PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType; var CellText:
    string);
var
  data: PPOListItem;
begin
  data:= PoList.GetNodeData(Node);
  if Column = 0 then
  begin
    CellText:= data.PoItem.MsgID;
  end
  else if Column = 1 then
  begin
    CellText:= data.PoItem.MsgStr;
  end;
end;

{*------------------------------------------------------------------------------
  On PoList HeaderClick
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoListHeaderClick(Sender: TVTHeader; HitInfo: TVTHeaderHitInfo);
begin
  if HitInfo.Button = mbLeft then
  begin
    if Sender.SortColumn > NoColumn then
    Sender.Columns[Sender.SortColumn].Options:= Sender.Columns[Sender.SortColumn].Options + [coParentColor];

    if (Sender.SortColumn = NoColumn) or (Sender.SortColumn <> HitInfo.Column) then
    begin
      Sender.SortColumn:= HitInfo.Column;
      Sender.SortDirection:= sdAscending;
    end
    else
    begin
      if Sender.SortDirection = sdAscending then
      Sender.SortDirection := sdDescending
      else
      Sender.SortDirection := sdAscending;
    end;
    TBaseVirtualTree(Sender.Treeview).SortTree(Sender.SortColumn, Sender.SortDirection, False);
  end;
end;

{*------------------------------------------------------------------------------
  On PoList KeyAction
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoListKeyAction(Sender: TBaseVirtualTree; var CharCode:
    Word; var Shift: TShiftState; var DoDefault: Boolean);
var
  data: PPOListItem;
  i: Integer;
  node: PVirtualNode;
begin
  if (CharCode = VK_DELETE) and (Shift = []) and (not Sender.IsEditing) and
     (Sender.FocusedNode <> nil) then
  begin
    data:= PoList.GetNodeData(Sender.FocusedNode);
    for i:= 0 to POFile.Count - 1 do
    begin
      if POFile.Items[i] = data.PoItem then
      begin
        // Claude: pick the neighbour first (the last row has no next one), and
        // remove the row before freeing the entry it points to
        node:= Sender.GetNextSibling(Sender.FocusedNode);
        if node = nil then
        node:= Sender.GetPreviousSibling(Sender.FocusedNode);
        Sender.DeleteNode(Sender.FocusedNode);
        POFile.Delete(i);
        if node <> nil then
        begin
          Sender.FocusedNode:= node;
          Sender.Selected[node]:= true;
        end;
        PoListChange(Sender, node);
        IsChanged:= true;
        break;
      end;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  On PoList MouseDown
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoListMouseDown(Sender: TObject; Button: TMouseButton;
    Shift: TShiftState; X, Y: Integer);
begin
  fCurrentShift:= Shift;
end;

{*------------------------------------------------------------------------------
  On PoList MouseUp
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoListMouseUp(Sender: TObject; Button: TMouseButton;
    Shift: TShiftState; X, Y: Integer);
var
  info: THitInfo;
begin
  if fCurrentShift = [ssLeft, ssDouble] then
  begin
    PoList.GetHitTestInfoAt(X,Y,true,info);
    if assigned(info.HitNode) then
    PoList.EditNode(info.HitNode, 1);
  end;
  fCurrentShift:= [];
end;

{*------------------------------------------------------------------------------
  On PoList NewText
-------------------------------------------------------------------------------}
procedure TCEPoEditor.PoListNewText(Sender: TBaseVirtualTree; Node:
    PVirtualNode; Column: TColumnIndex; NewText: string);
var
  data: PPOListItem;
begin
  data:= PoList.GetNodeData(Node);
  if Column = 1 then
  begin
    data.PoItem.MsgStr:= NewText;
    IsChanged:= true;
  end;
  if assigned(Node.NextSibling) then
  begin
    PoList.Selected[Node.NextSibling]:= true;
  end;
end;

{*------------------------------------------------------------------------------
  Set Active Language
-------------------------------------------------------------------------------}
procedure TCEPoEditor.SetActiveLanguage(const Value: WideString);
begin
  // Claude: '' (English, the default) or an unknown name leaves the editor as is
  if poFileList.Values[Value] = '' then
  Exit;
  fActiveLanguage:= Value;
  LoadFromFile(poFileList.Values[Value]);
  LanguagesCombo.ItemIndex:= LanguagesCombo.Items.IndexOf(Value);
  // Claude: CA follows the editor, so Apply shows the edits
  MainForm.UseEditorLanguage(Value);
  // again, so the title is in the language just selected
  ShowLanguageInTitle;
end;

{*------------------------------------------------------------------------------
  Claude: show in the window title which language is being edited
-------------------------------------------------------------------------------}
procedure TCEPoEditor.ShowLanguageInTitle;
var
  form: TCustomForm;
  title: String;
begin
  form:= GetParentForm(Self);
  if form = nil then
  Exit;
  title:= _('Language Editor');
  if fActiveLanguage <> '' then
  title:= title + ' - ' + fActiveLanguage;
  TForm(form).Caption:= title;
end;

{*------------------------------------------------------------------------------
  SetDomainName
-------------------------------------------------------------------------------}
procedure TCEPoEditor.SetDomainName(const Value: String);
begin
  fDomainName:= Value;
  GetTranslations;
end;

{*------------------------------------------------------------------------------
  Set IsChanged
-------------------------------------------------------------------------------}
procedure TCEPoEditor.SetIsChanged(const Value: Boolean);
begin
  if (fIsChanged <> Value) and (fActiveFile <> '') then
  begin
    fIsChanged:= Value;
    IsApplyed:= false;
  end;
end;

{*------------------------------------------------------------------------------
  SetLocaleDir
-------------------------------------------------------------------------------}
procedure TCEPoEditor.SetLocaleDir(const Value: WideString);
begin
  fLocaleDir:= Value;
  GetTranslations;
end;

{*------------------------------------------------------------------------------
  Set POT_Rev
-------------------------------------------------------------------------------}
procedure TCEPoEditor.SetPOT_Rev(const Value: Integer);
begin
  fPOT_Rev:= Value;
  label_pot_rev.Caption:= IntToStr(POT_Rev);
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  CreateNew
-------------------------------------------------------------------------------}
constructor TCEPoEditorForm.CreateNew(AOwner: TComponent; Dummy: Integer);
var
  ppi: Integer;
begin
  inherited;
  Self.OnClose:= FormClose;
  Self.OnCloseQuery:= FormCloseQuery;
  Self.OnKeyPress:= HandleKeyPress;
  Self.KeyPreview:= true;
  Self.Caption:= _('Language Editor');
  Self.Position:= poMainFormCenter;
  // Claude: this form has no DFM; set the 96-DPI design font and size that a
  // DFM form would carry (Segoe UI 9pt, the Windows default, or Tahoma 8pt if
  // it is missing), then scale it to the monitor it opens on.
  Self.Font.Name:= ResolveFontName(VistaFont, XPFont);
  if SameText(Self.Font.Name, VistaFont) then
  Self.Font.Height:= -12
  else
  Self.Font.Height:= -11;
  Self.Width:= 420;
  Self.Height:= 500;
  PoEditor:= TCEPoEditor.Create(self);
  PoEditor.Parent:= Self;
  PoEditor.Align:= alClient;
  PoEditor.TabControl.ActiveTabIndex:= 0;
  ppi:= GetTargetPPI;
  if ppi <> 96 then
  TCustomFormAccess(Self).ScaleForPPI(ppi);
  Self.Width:= MulDiv(420, ppi, 96);
  Self.Height:= MulDiv(500, ppi, 96);
end;

{-------------------------------------------------------------------------------
  Claude: DPI of the monitor the editor will open on (the saved position if it
  is still on a monitor, otherwise the main window's monitor).
-------------------------------------------------------------------------------}
function TCEPoEditorForm.GetTargetPPI: Integer;
var
  monitor: TMonitor;
  r: TRect;
begin
  monitor:= nil;
  with GlobalPoEditorSettings do
  begin
    if (Width > 0) and (Height > 0) then
    begin
      r:= Bounds(Left, Top, Width, Height);
      monitor:= Screen.MonitorFromRect(r, mdNull);
    end;
  end;
  if monitor = nil then
  monitor:= Screen.MonitorFromWindow(Application.MainFormHandle, mdNearest);
  if monitor = nil then
  monitor:= Screen.PrimaryMonitor;
  if monitor <> nil then
  Result:= monitor.PixelsPerInch
  else
  Result:= 96;
  if Result <= 0 then
  Result:= 96;
end;

{-------------------------------------------------------------------------------
  CreateParams
-------------------------------------------------------------------------------}
procedure TCEPoEditorForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WndParent:= Application.MainFormHandle;
end;

{-------------------------------------------------------------------------------
  On FormClose
-------------------------------------------------------------------------------}
procedure TCEPoEditorForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:= caFree;
end;

{-------------------------------------------------------------------------------
  On FormCloseQuery
-------------------------------------------------------------------------------}
procedure TCEPoEditorForm.FormCloseQuery(Sender: TObject; var CanClose:
    Boolean);
begin
  CanClose:= PoEditor.ConfirmSaveChanges;
  // Claude: after "No" the changes are discarded, so do not ask again
  if CanClose then
  begin
    PoEditor.ResetChanged;
    StoreLayout;
    MainForm.SaveSettingsNow;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: apply the saved layout; call before Show. The saved position is used
  only if it still touches a monitor, otherwise the window opens centered on
  the main window as before.
-------------------------------------------------------------------------------}
procedure TCEPoEditorForm.RestoreLayout;
var
  placement: TWindowPlacement;
  r: TRect;
begin
  with GlobalPoEditorSettings do
  begin
    if (Width > 0) and (Height > 0) then
    begin
      r:= Bounds(Left, Top, Width, Height);
      if Screen.MonitorFromRect(r, mdNull) <> nil then
      begin
        Self.Position:= poDesigned;
        placement.length:= SizeOf(placement);
        if GetWindowPlacement(Self.Handle, @placement) then
        begin
          placement.showCmd:= SW_HIDE;
          placement.rcNormalPosition:= r;
          SetWindowPlacement(Self.Handle, @placement);
        end;
        if Maximized then
        Self.WindowState:= wsMaximized;
      end;
    end;
    if OriginalColumnWidth > 0 then
    PoEditor.PoList.Header.Columns[0].Width:= OriginalColumnWidth;
    if DetailHeight > 0 then
    PoEditor.Translation_panel.Height:= DetailHeight;
    if OriginalPaneWidth > 0 then
    PoEditor.PoItemStrID_panel.Width:= OriginalPaneWidth;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: remember the current layout. The position and size are those of the
  un-maximized window, so restoring from maximized works after a restart.
-------------------------------------------------------------------------------}
procedure TCEPoEditorForm.StoreLayout;
var
  placement: TWindowPlacement;
begin
  with GlobalPoEditorSettings do
  begin
    placement.length:= SizeOf(placement);
    if GetWindowPlacement(Self.Handle, @placement) then
    begin
      Left:= placement.rcNormalPosition.Left;
      Top:= placement.rcNormalPosition.Top;
      Width:= placement.rcNormalPosition.Right - placement.rcNormalPosition.Left;
      Height:= placement.rcNormalPosition.Bottom - placement.rcNormalPosition.Top;
      Maximized:= IsZoomed(Self.Handle);
    end;
    OriginalColumnWidth:= PoEditor.PoList.Header.Columns[0].Width;
    DetailHeight:= PoEditor.Translation_panel.Height;
    OriginalPaneWidth:= PoEditor.PoItemStrID_panel.Width;
  end;
end;

{-------------------------------------------------------------------------------
  On Form KeyPress
-------------------------------------------------------------------------------}
procedure TCEPoEditorForm.HandleKeyPress(Sender: TObject; var Key: Char);
begin
  // Claude: while a cell is being edited, Esc cancels the edit, not the window
  if (Key = #27) and (not PoEditor.PoList.IsEditing) then
  Self.Close;
end;

initialization
  GlobalPoEditorSettings:= TCEPoEditorSettings.Create;
  // save every value (the 4th argument: without it plain integers are skipped);
  // the last argument keeps the section off the Options > Advanced page
  GlobalAppSettings.AddItem('LanguageEditor', GlobalPoEditorSettings, false, true, '', '', false);

finalization
  GlobalPoEditorSettings.Free;

end.
