inherited CEOptionsPage_Advanced: TCEOptionsPage_Advanced
  object Inspector: TJvInspector
    Left = 3
    Top = 30
    Width = 435
    Height = 279
    Divider = 200
    ItemHeight = 17
    TabStop = True
    TabOrder = 0
    OnItemValueChanged = InspectorItemValueChanged
  end
  object label_search: TSpTBXLabel
    Left = 3
    Top = 6
    Width = 40
    Height = 19
    Caption = 'Search:'
  end
  object edit_search: TSpTBXEdit
    Left = 56
    Top = 3
    Width = 200
    Height = 21
    TabOrder = 1
    OnChange = edit_searchChange
  end
  object SpTBXLabel1: TSpTBXLabel
    Left = 3
    Top = 314
    Width = 204
    Height = 19
    Caption = 'Warning: changes are made immediately!'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentFont = False
  end
end
