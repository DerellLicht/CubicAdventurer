inherited CEOptionsPage_General: TCEOptionsPage_General
  object TntGroupBox1: TSpTBXGroupBox
    Left = 16
    Top = 12
    Width = 201
    Height = 121
    Caption = 'Tray Icon'
    TabOrder = 0
    DesignSize = (
      201
      121)
    object check_tray_enable: TSpTBXCheckBox
      AutoSize = False
      Left = 11
      Top = 22
      Width = 187
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Show'
      TabOrder = 0
      OnClick = HandleChange
    end
    object check_tray_minimize: TSpTBXCheckBox
      AutoSize = False
      Left = 27
      Top = 45
      Width = 171
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Minimize to tray'
      TabOrder = 1
      OnClick = HandleChange
    end
    object check_tray_close: TSpTBXCheckBox
      AutoSize = False
      Left = 27
      Top = 68
      Width = 171
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Close to tray'
      TabOrder = 2
      OnClick = HandleChange
    end
    object check_tray_start: TSpTBXCheckBox
      AutoSize = False
      Left = 27
      Top = 91
      Width = 171
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Start minimized to tray'
      TabOrder = 3
      OnClick = HandleChange
    end
  end
  object check_debuginfo: TSpTBXCheckBox
    AutoSize = False
    Left = 27
    Top = 152
    Width = 190
    Height = 17
    Caption = 'Show debug info'
    TabOrder = 3
    OnClick = HandleChange
  end
  object group_dfm: TSpTBXGroupBox
    Left = 233
    Top = 12
    Width = 192
    Height = 129
    Caption = 'Default File Manager'
    TabOrder = 2
    Visible = False
    object but_dfm_register: TSpTBXButton
      Left = 16
      Top = 30
      Width = 160
      Height = 25
      Caption = 'Register'
      TabOrder = 0
      OnClick = but_dfm_registerClick
    end
    object but_dfm_unregister: TSpTBXButton
      Left = 16
      Top = 70
      Width = 160
      Height = 25
      Caption = 'Unregister'
      TabOrder = 1
      OnClick = but_dfm_unregisterClick
    end
  end
  object check_dfm: TSpTBXCheckBox
    AutoSize = False
    Left = 233
    Top = 152
    Width = 192
    Height = 17
    Caption = 'Show Default File Manager'
    TabOrder = 1
    OnClick = check_dfmClick
  end
  object label_dfm_warning: TSpTBXLabel
    Left = 233
    Top = 175
    Width = 192
    Height = 124
    AutoSize = False
    Caption =
      'Experimental. Register makes CubicAdventurer the program Windows ' +
      'opens folders with. Only your own Windows account is changed. ' +
      'Unregister, or uninstalling the program, restores the old setting.' +
      #13#10#13#10 +
      'See the warnings about registry changes in the Tips and Tricks guide.'
    Wrapping = twWrap
  end
end
