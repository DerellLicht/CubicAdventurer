object CEDeleteTranslationDlg: TCEDeleteTranslationDlg
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Delete Language File'
  ClientHeight = 117
  ClientWidth = 358
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  FormStyle = fsStayOnTop
  KeyPreview = True
  OldCreateOrder = False
  Position = poMainFormCenter
  OnCreate = FormCreate
  OnKeyPress = FormKeyPress
  DesignSize = (
    358
    117)
  PixelsPerInch = 96
  TextHeight = 13
  object Bevel1: TBevel
    Left = 8
    Top = 8
    Width = 342
    Height = 66
    Anchors = [akLeft, akTop, akRight, akBottom]
    Shape = bsFrame
  end
  object label_language: TLabel
    Left = 20
    Top = 16
    Width = 113
    Height = 13
    Caption = 'Language file to delete'
  end
  object but_delete: TButton
    Left = 194
    Top = 84
    Width = 75
    Height = 25
    Anchors = [akRight, akBottom]
    Caption = 'Delete'
    Enabled = False
    ModalResult = 1
    TabOrder = 1
  end
  object but_cancel: TButton
    Left = 275
    Top = 84
    Width = 75
    Height = 25
    Anchors = [akRight, akBottom]
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 2
  end
  object LanguageList: TComboBox
    Left = 20
    Top = 35
    Width = 317
    Height = 21
    Style = csDropDownList
    ItemHeight = 13
    Sorted = True
    TabOrder = 0
    OnChange = LanguageListChange
  end
end
