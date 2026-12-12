inherited CEOptionsPage_Tabs: TCEOptionsPage_Tabs
  object group_startup: TSpTBXGroupBox
    Left = 16
    Top = 8
    Width = 201
    Height = 122
    Caption = 'On Startup'
    TabOrder = 0
    DesignSize = (
      201
      122)
    object radio_default: TSpTBXRadioButton
      AutoSize = False
      Left = 11
      Top = 24
      Width = 187
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Open default tab'
      TabOrder = 0
      OnClick = radioClick
    end
    object radio_lasttime: TSpTBXRadioButton
      AutoSize = False
      Left = 11
      Top = 47
      Width = 187
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Continue from last time'
      TabOrder = 1
      OnClick = radioClick
    end
    object radio_session: TSpTBXRadioButton
      AutoSize = False
      Left = 11
      Top = 70
      Width = 187
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Load session'
      TabOrder = 2
      OnClick = radioClick
    end
    object combo_sessions: TComboBox
      Left = 27
      Top = 93
      Width = 162
      Height = 21
      Style = csDropDownList
      ItemHeight = 13
      TabOrder = 3
      OnChange = HandleChange
    end
  end
  object NewTabGroup: TSpTBXGroupBox
    Left = 233
    Top = 8
    Width = 192
    Height = 122
    Caption = 'Open new tab as'
    TabOrder = 1
    DesignSize = (
      192
      122)
    object radio_newtab_1: TSpTBXRadioButton
      AutoSize = False
      Left = 8
      Top = 24
      Width = 181
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Copy of active tab'
      Checked = True
      TabOrder = 0
      TabStop = True
      OnClick = radio_newtab_1Click
    end
    object radio_newtab_2: TSpTBXRadioButton
      AutoSize = False
      Left = 8
      Top = 47
      Width = 181
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Desktop'
      TabOrder = 1
      OnClick = radio_newtab_1Click
    end
    object radio_newtab_3: TSpTBXRadioButton
      AutoSize = False
      Left = 8
      Top = 70
      Width = 181
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Custom...'
      TabOrder = 2
      OnClick = radio_newtab_1Click
    end
    object edit_newtab: TEdit
      Left = 8
      Top = 93
      Width = 110
      Height = 21
      Anchors = [akLeft, akTop, akRight]
      Enabled = False
      TabOrder = 3
      OnChange = HandleChange
    end
    object but_newtab: TSpTBXButton
      Left = 122
      Top = 93
      Width = 62
      Height = 21
      Anchors = [akTop, akRight]
      Caption = 'Browse...'
      Enabled = False
      TabOrder = 4
      OnClick = but_newtabClick
    end
  end
  object check_multiwin: TSpTBXCheckBox
    AutoSize = False
    Left = 16
    Top = 140
    Width = 409
    Height = 17
    Caption = 'Allow Multiple Windows'
    TabOrder = 2
    OnClick = check_multiwinClick
  end
  object check_newtab_switch: TSpTBXCheckBox
    AutoSize = False
    Left = 16
    Top = 162
    Width = 409
    Height = 17
    Caption = 'New Tab command: switch to the new tab'
    TabOrder = 3
    OnClick = HandleChange
  end
  object check_opentab_switch: TSpTBXCheckBox
    AutoSize = False
    Left = 16
    Top = 184
    Width = 409
    Height = 17
    Caption = 'Opening a folder or file in a new tab: switch to it'
    TabOrder = 4
    OnClick = HandleChange
  end
  object check_reusetabs_switch: TSpTBXCheckBox
    AutoSize = False
    Left = 16
    Top = 206
    Width = 409
    Height = 17
    Caption = 'Opening a folder in a new tab: use an existing tab if one already shows it'
    TabOrder = 5
    OnClick = HandleChange
  end
  object check_nexttocur_switch: TSpTBXCheckBox
    AutoSize = False
    Left = 16
    Top = 228
    Width = 409
    Height = 17
    Caption = 'Open new tab next to current'
    TabOrder = 6
    OnClick = HandleChange
  end
  object check_autofit_switch: TSpTBXCheckBox
    AutoSize = False
    Left = 16
    Top = 250
    Width = 409
    Height = 17
    Caption = 'Fit tabs to labels'
    TabOrder = 7
    OnClick = HandleChange
  end
  object check_multirow: TSpTBXCheckBox
    AutoSize = False
    Left = 16
    Top = 272
    Width = 409
    Height = 17
    Caption = 'Show tabs on multiple rows'
    TabOrder = 8
    OnClick = check_multirowClick
  end
  object check_dblclick_switch: TSpTBXCheckBox
    AutoSize = False
    Left = 16
    Top = 294
    Width = 409
    Height = 17
    Caption = 'Close tab on double click'
    TabOrder = 9
    OnClick = HandleChange
  end
  object check_exit: TSpTBXCheckBox
    AutoSize = False
    Left = 16
    Top = 316
    Width = 409
    Height = 17
    Caption = 'Exit program when last tab is closed'
    TabOrder = 10
    OnClick = HandleChange
  end
end
