inherited CE_OptionsPage_Display_FileView: TCE_OptionsPage_Display_FileView
  object TntPageControl1: TSpTBXTabControl
    Left = 3
    Top = 3
    Width = 435
    Height = 330
    ActiveTabIndex = 0
    OnActiveTabChange = TntPageControl1ActiveTabChange
    HiddenItems = <>
    object tab_options: TSpTBXTabItem
      Caption = 'Options'
      Checked = True
    end
    object tab_display: TSpTBXTabItem
      Caption = 'Display'
    end
    object tab_colors: TSpTBXTabItem
      Caption = 'Colors'
    end
    object tab_attrs: TSpTBXTabItem
      Caption = 'Attributes'
    end
    object sheet_options: TSpTBXTabSheet
      Left = 0
      Top = 23
      Width = 435
      Height = 307
      ImageIndex = -1
      TabItem = 'tab_options'
      object check_selectprev: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 11
        Width = 401
        Height = 17
        Caption = 'Select previous folder'
        TabOrder = 0
        OnClick = HandleChange
      end
      object check_autoselect: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 30
        Width = 401
        Height = 17
        Caption = 'Select first item automatically'
        TabOrder = 1
        OnClick = HandleChange
      end
      object check_autosize_liststyle: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 49
        Width = 401
        Height = 17
        Caption = 'Auto size cells in list view style.'
        TabOrder = 2
        OnClick = HandleChange
      end
      object check_sortfoldersfirst: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 68
        Width = 401
        Height = 17
        Caption = 'Always sort folders first.'
        TabOrder = 3
        OnClick = HandleChange
      end
      object check_infotips: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 87
        Width = 401
        Height = 17
        Caption = 'Show Tooltips'
        TabOrder = 4
        OnClick = HandleChange
      end
      object check_singleclick: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 106
        Width = 401
        Height = 17
        Caption = 'Single click browsing'
        TabOrder = 5
        OnClick = HandleChange
      end
      object check_perfolder: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 125
        Width = 401
        Height = 17
        Caption = 'Use per folder settings'
        TabOrder = 6
        OnClick = HandleChange
      end
      object check_remember_thumbs: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 144
        Width = 401
        Height = 17
        Caption = 'Remember thumbnails'
        TabOrder = 8
        OnClick = HandleChange
      end
      object check_hiddenfiles: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 163
        Width = 401
        Height = 17
        Caption = 'Show hidden files'
        TabOrder = 9
        OnClick = HandleChange
      end
      object check_showext: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 182
        Width = 401
        Height = 17
        Caption = 'Show file extensions'
        TabOrder = 10
        OnClick = HandleChange
      end
      object check_attr_always: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 201
        Width = 401
        Height = 17
        Caption = 'Always show Attributes column in Details view'
        TabOrder = 11
        OnClick = HandleChange
      end
      object check_attr_ndir: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 220
        Width = 401
        Height = 17
        Caption = 'NDIR-compatible attributes display'
        TabOrder = 12
        OnClick = HandleChange
      end
    end
    object sheet_display: TSpTBXTabSheet
      Left = 0
      Top = 23
      Width = 435
      Height = 307
      ImageIndex = -1
      TabItem = 'tab_display'
      object TntLabel1: TLabel
        Left = 192
        Top = 74
        Width = 76
        Height = 13
        Caption = 'File size format:'
      end
      object TntLabel3: TLabel
        Left = 16
        Top = 212
        Width = 82
        Height = 13
        Caption = 'Background color'
      end
      object combo_sizeformat: TComboBox
        Left = 192
        Top = 93
        Width = 145
        Height = 21
        Style = csDropDownList
        ItemHeight = 13
        TabOrder = 0
        OnChange = HandleChange
      end
      object color_background: TColorBox
        DropDownCount = 16
        Left = 16
        Top = 231
        Width = 145
        Height = 22
        DefaultColorColor = clWindow
        Selected = clDefault
        Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
        ItemHeight = 16
        TabOrder = 1
        OnSelect = color_backgroundSelect
      end
      object check_use_skin_colors: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 264
        Width = 400
        Height = 17
        Caption = 'Use text colors from theme'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 12
        OnClick = check_use_skin_colorsClick
      end
      object TntGroupBox1: TSpTBXGroupBox
        Left = 16
        Top = 14
        Width = 159
        Height = 178
        Caption = 'Font'
        TabOrder = 2
        DesignSize = (
          159
          178)
        object TntLabel14: TLabel
          Left = 16
          Top = 118
          Width = 29
          Height = 13
          Caption = 'Color:'
        end
        object but_font: TSpTBXButton
          Left = 16
          Top = 87
          Width = 127
          Height = 25
          Anchors = [akLeft, akTop, akRight]
          Caption = 'Font'
          TabOrder = 0
          OnClick = but_fontClick
        end
        object color_font: TColorBox
          DropDownCount = 16
          Left = 24
          Top = 137
          Width = 119
          Height = 22
          DefaultColorColor = clWindowText
          NoneColorColor = clNone
          Selected = clDefault
          Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
          Anchors = [akLeft, akTop, akRight]
          ItemHeight = 16
          TabOrder = 1
          OnSelect = color_fontSelect
        end
        object panel_font: TPanel
          StyleElements = [seBorder]
          Left = 8
          Top = 24
          Width = 143
          Height = 49
          Anchors = [akLeft, akTop, akRight]
          BevelOuter = bvNone
          Color = clWindow
          ParentBackground = False
          TabOrder = 2
        end
      end
      object check_gridlines: TSpTBXCheckBox
        AutoSize = False
        Left = 192
        Top = 22
        Width = 232
        Height = 17
        Caption = 'Show gridlines'
        Hint = 'Applies to Details view only'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 3
        OnClick = HandleChange
      end
      object check_fullrowselect: TSpTBXCheckBox
        AutoSize = False
        Left = 192
        Top = 45
        Width = 232
        Height = 17
        Caption = 'Highlight row completely'
        Hint = 'Applies to Details view only'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 4
        OnClick = HandleChange
      end
    end
    object sheet_colors: TSpTBXTabSheet
      Left = 0
      Top = 23
      Width = 435
      Height = 307
      ImageIndex = -1
      TabItem = 'tab_colors'
      object TntLabel2: TLabel
        Left = 16
        Top = 278
        Width = 408
        Height = 17
        AutoSize = False
        Caption = 'Use comma separated list of extensions. For example: txt,doc,rtf'
        Enabled = False
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Tahoma'
        Font.Style = [fsItalic]
        ParentFont = False
        WordWrap = True
      end
      object but_add: TSpTBXButton
        Left = 16
        Top = 247
        Width = 81
        Height = 25
        Caption = 'Add'
        TabOrder = 0
        OnClick = but_addClick
      end
      object but_delete: TSpTBXButton
        Left = 136
        Top = 247
        Width = 81
        Height = 25
        Caption = 'Delete'
        TabOrder = 1
        OnClick = but_deleteClick
      end
      object color_extension: TColorBox
        DropDownCount = 16
        Left = 231
        Top = 113
        Width = 154
        Height = 22
        DefaultColorColor = clWindowText
        Selected = clDefault
        Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
        ItemHeight = 16
        TabOrder = 2
        OnSelect = HandleExtColorChange
      end
      object list_exts: TVirtualStringTree
        Left = 16
        Top = 40
        Width = 201
        Height = 201
        Header.AutoSizeIndex = 0
        Header.DefaultHeight = 17
        Header.Font.Charset = DEFAULT_CHARSET
        Header.Font.Color = clWindowText
        Header.Font.Height = -11
        Header.Font.Name = 'Tahoma'
        Header.Font.Style = []
        Header.Options = [hoAutoResize, hoColumnResize, hoDrag, hoShowSortGlyphs]
        LineStyle = lsSolid
        TabOrder = 3
        TreeOptions.MiscOptions = [toAcceptOLEDrop, toEditable, toFullRepaintOnResize, toInitOnSave, toToggleOnDblClick, toWheelPanning, toEditOnClick]
        TreeOptions.PaintOptions = [toShowButtons, toShowDropmark, toShowHorzGridLines, toShowTreeLines, toThemeAware, toUseBlendedImages]
        TreeOptions.SelectionOptions = [toFullRowSelect]
        OnEditCancelled = list_extsEditCancelled
        OnEdited = list_extsEdited
        OnFocusChanged = list_extsFocusChanged
        OnFreeNode = list_extsFreeNode
        OnGetText = list_extsGetText
        OnNewText = list_extsNewText
        Columns = <
          item
            Position = 0
            Width = 197
          end>
      end
      object check_ext_bold: TSpTBXCheckBox
        AutoSize = False
        Left = 231
        Top = 52
        Width = 193
        Height = 17
        Caption = 'Bold'
        TabOrder = 4
        OnClick = HandleExtColorChange
      end
      object check_ext_italic: TSpTBXCheckBox
        AutoSize = False
        Left = 231
        Top = 71
        Width = 193
        Height = 17
        Caption = 'Italic'
        TabOrder = 5
        OnClick = HandleExtColorChange
      end
      object check_ext_underline: TSpTBXCheckBox
        AutoSize = False
        Left = 231
        Top = 90
        Width = 193
        Height = 17
        Caption = 'Underline'
        TabOrder = 6
        OnClick = HandleExtColorChange
      end
      object check_extension_colors: TSpTBXCheckBox
        AutoSize = False
        Left = 16
        Top = 17
        Width = 408
        Height = 17
        Caption = 'Use extension colors'
        TabOrder = 7
        OnClick = HandleChange
      end
      object check_ext_bg: TSpTBXCheckBox
        AutoSize = False
        Left = 231
        Top = 150
        Width = 193
        Height = 17
        Caption = 'Enable background color'
        Enabled = False
        TabOrder = 8
        OnClick = HandleExtColorChange
      end
      object color_extension_bg: TColorBox
        DropDownCount = 16
        Left = 231
        Top = 172
        Width = 154
        Height = 22
        DefaultColorColor = clWindow
        Enabled = False
        Selected = clDefault
        Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
        ItemHeight = 16
        TabOrder = 9
        OnSelect = HandleExtColorChange
      end
    end
    object sheet_attrs: TSpTBXTabSheet
      Left = 0
      Top = 23
      Width = 435
      Height = 307
      ImageIndex = -1
      TabItem = 'tab_attrs'
      object label_attr_hint: TLabel
        Left = 16
        Top = 17
        Width = 408
        Height = 17
        AutoSize = False
        Caption = 'Choose Default to turn a color off.'
        Enabled = False
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Tahoma'
        Font.Style = [fsItalic]
        ParentFont = False
        WordWrap = True
      end
      object label_folder_color: TLabel
        Left = 16
        Top = 59
        Width = 200
        Height = 13
        Caption = 'Folder text color'
      end
      object color_folder: TColorBox
        DropDownCount = 16
        Left = 231
        Top = 55
        Width = 154
        Height = 22
        DefaultColorColor = clWindowText
        Selected = clDefault
        Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
        ItemHeight = 16
        TabOrder = 0
        OnSelect = HandleChange
      end
      object label_folder_selbg: TLabel
        Left = 16
        Top = 89
        Width = 200
        Height = 13
        Caption = 'Selected folder and file background'
      end
      object color_folder_selbg: TColorBox
        DropDownCount = 16
        Left = 231
        Top = 85
        Width = 154
        Height = 22
        DefaultColorColor = clHighlight
        Selected = clDefault
        Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
        ItemHeight = 16
        TabOrder = 1
        OnSelect = HandleChange
      end
      object label_system_bg: TLabel
        Left = 16
        Top = 124
        Width = 200
        Height = 13
        Caption = 'System attribute background'
      end
      object color_attr_system: TColorBox
        DropDownCount = 16
        Left = 231
        Top = 120
        Width = 154
        Height = 22
        DefaultColorColor = clWindow
        Selected = clDefault
        Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
        ItemHeight = 16
        TabOrder = 2
        OnSelect = HandleChange
      end
      object label_readonly_bg: TLabel
        Left = 16
        Top = 159
        Width = 200
        Height = 13
        Caption = 'Read-only attribute background'
      end
      object color_attr_readonly: TColorBox
        DropDownCount = 16
        Left = 231
        Top = 155
        Width = 154
        Height = 22
        DefaultColorColor = clWindow
        Selected = clDefault
        Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
        ItemHeight = 16
        TabOrder = 3
        OnSelect = HandleChange
      end
      object label_hidden_bg: TLabel
        Left = 16
        Top = 194
        Width = 200
        Height = 13
        Caption = 'Hidden attribute background'
      end
      object color_attr_hidden: TColorBox
        DropDownCount = 16
        Left = 231
        Top = 190
        Width = 154
        Height = 22
        DefaultColorColor = clWindow
        Selected = clDefault
        Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
        ItemHeight = 16
        TabOrder = 4
        OnSelect = HandleChange
      end
      object label_combined_bg: TLabel
        Left = 16
        Top = 229
        Width = 200
        Height = 13
        Caption = 'Combined attribute background'
      end
      object color_attr_combined: TColorBox
        DropDownCount = 16
        Left = 231
        Top = 225
        Width = 154
        Height = 22
        DefaultColorColor = clWindow
        Selected = clDefault
        Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbIncludeDefault, cbCustomColor, cbPrettyNames]
        ItemHeight = 16
        TabOrder = 5
        OnSelect = HandleChange
      end
      object label_attr_note: TLabel
        Left = 16
        Top = 270
        Width = 408
        Height = 28
        AutoSize = False
        Caption = 'A file with more than one of the System, Read-only and Hidden attributes uses the combined background color.'
        Enabled = False
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Tahoma'
        Font.Style = [fsItalic]
        ParentFont = False
        WordWrap = True
      end
    end
  end
  object FontDlg: TFontDialog
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = []
    Options = [fdEffects, fdApplyButton]
    OnApply = FontDlgApply
    Left = 376
    Top = 18
  end
end
