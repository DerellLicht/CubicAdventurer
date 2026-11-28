object CEHotkeyChartDlg: TCEHotkeyChartDlg
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Free Hotkeys'
  ClientHeight = 417
  ClientWidth = 860
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object Chart: TPaintBox
    Left = 12
    Top = 8
    Width = 836
    Height = 340
    OnDblClick = ChartDblClick
    OnMouseDown = ChartMouseDown
    OnMouseLeave = ChartMouseLeave
    OnMouseMove = ChartMouseMove
    OnPaint = ChartPaint
  end
  object label_detail: TLabel
    Left = 12
    Top = 358
    Width = 836
    Height = 13
    AutoSize = False
  end
  object but_use: TButton
    Left = 692
    Top = 382
    Width = 75
    Height = 25
    Caption = 'Use'
    Enabled = False
    ModalResult = 1
    TabOrder = 0
  end
  object but_close: TButton
    Left = 773
    Top = 382
    Width = 75
    Height = 25
    Cancel = True
    Caption = 'Close'
    ModalResult = 2
    TabOrder = 1
  end
end
