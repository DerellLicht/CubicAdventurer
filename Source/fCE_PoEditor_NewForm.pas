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
//  The Original Code is fCE_PoEditor_NewForm.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit fCE_PoEditor_NewForm;

interface

uses
  // CE Units
  CE_LanguageCodes, CE_LanguageEngine,
  FileCtrl,
  // System Units
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls;

type
  TCENewTranslationDlg = class(TForm)
    TntLabel1: TLabel;
    edit_path: TEdit;
    Path: TLabel;
    but_browser: TButton;
    but_create: TButton;
    but_cancel: TButton;
    Bevel1: TBevel;
    LanguageList: TComboBox;
    procedure FormCreate(Sender: TObject);
    procedure but_browserClick(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure LanguageListChange(Sender: TObject);
    procedure edit_pathChange(Sender: TObject);
  private
    { Private declarations }
  public
    LocalePath: WideString;
    { Public declarations }
  end;

function ShowNewTranslationDlg(LocalePath: WideString; var Language:
    WideString; var Path: WideString): Boolean;

implementation

uses
  Main, CE_WideCompat;

{$R *.dfm}

{*------------------------------------------------------------------------------
  Show NewTranslation Dialog
-------------------------------------------------------------------------------}
function ShowNewTranslationDlg(LocalePath: WideString; var Language:
    WideString; var Path: WideString): Boolean;
var
  dlg1: TCENewTranslationDlg;
begin
  dlg1:= TCENewTranslationDlg.Create(nil);
  try
    dlg1.LocalePath:= LocalePath;
    dlg1.PopupParent:= MainForm;
    Result:= dlg1.ShowModal = mrOK;
    if Result then
    begin
      Language:= Trim(dlg1.LanguageList.Text);
      Path:= dlg1.edit_path.Text;
    end;
  finally
    dlg1.Free;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  On Create
-------------------------------------------------------------------------------}
procedure TCENewTranslationDlg.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  CEGlobalTranslator.TranslateComponent(Self);
  GetLanguageNames(LanguageList.Items);
  for i:= 0 to LanguageList.Items.Count - 1 do
  begin
    LanguageList.Items.Objects[i]:= Pointer(i);
  end;
  LanguageList.Sorted:= true;
  edit_pathChange(nil);
end;

// Claude: Create needs both a language name and a folder
procedure TCENewTranslationDlg.edit_pathChange(Sender: TObject);
begin
  but_create.Enabled:= (Trim(edit_path.Text) <> '') and
    (Trim(LanguageList.Text) <> '');
end;

{*------------------------------------------------------------------------------
  On but_browser Click
-------------------------------------------------------------------------------}
procedure TCENewTranslationDlg.but_browserClick(Sender: TObject);
var
  ws: WideString;
begin
  if WideSelectDirectory('Select folder', LocalePath, ws) then
  begin
    edit_path.Text:= ws;
  end;
end;

{-------------------------------------------------------------------------------
  On Form KeyPress
-------------------------------------------------------------------------------}
procedure TCENewTranslationDlg.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if (Key = #27) then
  but_cancel.Click;
end;

{*------------------------------------------------------------------------------
  Claude: can AName be used as a new language name? It becomes a folder name,
  and CA's language list cannot hold a name containing '='.
-------------------------------------------------------------------------------}
function IsValidLanguageName(const AName: String): Boolean;
var
  i: Integer;
begin
  // a trailing period is dropped by Windows; this also rejects '.' and '..'
  Result:= (AName <> '') and (AName[Length(AName)] <> '.');
  for i:= 1 to Length(AName) do
  begin
    if (AName[i] < ' ') or (Pos(AName[i], '\/:*?"<>|=') > 0) then
    begin
      Result:= false;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  On LanguageList Change

  Claude: runs when a name is typed or picked. A listed language uses its code
  as the folder name, a typed one uses the name itself. An unusable name clears
  the path, which grays out Create.
-------------------------------------------------------------------------------}
procedure TCENewTranslationDlg.LanguageListChange(Sender: TObject);
var
  s: String;
  i: Integer;
begin
  s:= Trim(LanguageList.Text);
  i:= LanguageList.Items.IndexOf(s);
  if i > -1 then
  s:= GetLanguageCode(Integer(LanguageList.Items.Objects[i]))
  else if not IsValidLanguageName(s) then
  s:= '';

  if s <> '' then
  edit_path.Text:= LocalePath + s + '\'
  else
  edit_path.Text:= '';
end;

end.
