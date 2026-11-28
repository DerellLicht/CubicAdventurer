//******************************************************************************
//  CubicAdventurer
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
//******************************************************************************

// Claude: the Language Editor's "which language file to delete?" dialog

unit fCE_PoEditor_DeleteForm;

interface

uses
  // CE Units
  CE_LanguageEngine,
  // System Units
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls;

type
  TCEDeleteTranslationDlg = class(TForm)
    label_language: TLabel;
    but_delete: TButton;
    but_cancel: TButton;
    Bevel1: TBevel;
    LanguageList: TComboBox;
    procedure FormCreate(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure LanguageListChange(Sender: TObject);
  end;

function ShowDeleteTranslationDlg(ALanguages: TStrings;
    var ALanguage: String): Boolean;

implementation

uses
  Main;

{$R *.dfm}

{-------------------------------------------------------------------------------
  Claude: let the user pick one of ALanguages. Returns True, with the name in
  ALanguage, if Delete was clicked. Nothing is deleted here.
--------------------------------------------------------------------------------}
function ShowDeleteTranslationDlg(ALanguages: TStrings;
    var ALanguage: String): Boolean;
var
  dlg: TCEDeleteTranslationDlg;
begin
  dlg:= TCEDeleteTranslationDlg.Create(nil);
  try
    dlg.PopupParent:= MainForm;
    dlg.LanguageList.Items.Assign(ALanguages);
    Result:= (dlg.ShowModal = mrOK) and (dlg.LanguageList.ItemIndex > -1);
    if Result then
    ALanguage:= dlg.LanguageList.Items[dlg.LanguageList.ItemIndex];
  finally
    dlg.Free;
  end;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  Claude: translate the dialog. Nothing is picked at first, so Delete is grayed.
--------------------------------------------------------------------------------}
procedure TCEDeleteTranslationDlg.FormCreate(Sender: TObject);
begin
  CEGlobalTranslator.TranslateComponent(Self);
  LanguageListChange(nil);
end;

{-------------------------------------------------------------------------------
  Claude: Esc cancels
--------------------------------------------------------------------------------}
procedure TCEDeleteTranslationDlg.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #27 then
  begin
    but_cancel.Click;
  end;
end;

procedure TCEDeleteTranslationDlg.LanguageListChange(Sender: TObject);
begin
  but_delete.Enabled:= LanguageList.ItemIndex > -1;
end;

end.
