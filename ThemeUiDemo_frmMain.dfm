object frmMain: TfrmMain
  Left = 240
  Top = 110
  Width = 976
  Height = 690
  Caption = 'Sample.txt - ThemeUi Demo'
  Color = clBtnFace
  Constraints.MinHeight = 640
  Constraints.MinWidth = 940
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Menu = MainMenu1
  OldCreateOrder = False
  Position = poScreenCenter
  ShowHint = True
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object ToolBar1: TToolBar
    Left = 0
    Top = 0
    Width = 960
    Height = 27
    AutoSize = True
    BorderWidth = 1
    DisabledImages = ImageListDisabled
    EdgeBorders = [ebBottom]
    EdgeOuter = esNone
    Flat = True
    Images = ImageList1
    ParentColor = False
    TabOrder = 0
    Transparent = False
    Wrapable = False
    object tbOpen: TToolButton
      Left = 0
      Top = 0
      Hint = 'Open'
      Caption = 'Open'
      DropdownMenu = pmRecent
      ImageIndex = 0
      Style = tbsDropDown
    end
    object ToolButton1: TToolButton
      Left = 38
      Top = 0
      Width = 8
      Caption = 'ToolButton1'
      Style = tbsSeparator
    end
    object tbPrevious: TToolButton
      Left = 46
      Top = 0
      Hint = 'Previous'
      Caption = 'Previous'
      ImageIndex = 1
    end
    object tbPlay: TToolButton
      Left = 69
      Top = 0
      Hint = 'Play'
      Caption = 'Play'
      ImageIndex = 2
    end
    object tbPause: TToolButton
      Left = 92
      Top = 0
      Hint = 'Paused (stays down)'
      Caption = 'Paused (stays down)'
      Down = True
      ImageIndex = 4
      Style = tbsCheck
    end
    object tbNext: TToolButton
      Left = 115
      Top = 0
      Hint = 'Next (disabled)'
      Caption = 'Next (disabled)'
      Enabled = False
      ImageIndex = 3
    end
    object ToolButton2: TToolButton
      Left = 138
      Top = 0
      Width = 8
      Caption = 'ToolButton2'
      Style = tbsSeparator
    end
    object tbFind: TToolButton
      Left = 146
      Top = 0
      Hint = 'Find'
      Caption = 'Find'
      ImageIndex = 7
    end
    object tbDriver: TToolButton
      Left = 169
      Top = 0
      Hint = 'Checked and disabled'
      Caption = 'Checked and disabled'
      Down = True
      Enabled = False
      ImageIndex = 11
      Style = tbsCheck
    end
    object tbHelp: TToolButton
      Left = 192
      Top = 0
      Hint = 'Help'
      Caption = 'Help'
      ImageIndex = 5
    end
    object ToolButton3: TToolButton
      Left = 215
      Top = 0
      Width = 8
      Caption = 'ToolButton3'
      Style = tbsSeparator
    end
    object cbTheme: TComboBox
      Left = 223
      Top = 0
      Width = 150
      Height = 21
      Hint = 'Theme: of this program and of the others with ThemeUi that run'
      Style = csDropDownList
      DropDownCount = 16
      ItemHeight = 13
      TabOrder = 0
      OnChange = cbThemeChange
    end
    object ToolButton4: TToolButton
      Left = 373
      Top = 0
      Width = 8
      Caption = 'ToolButton4'
      Style = tbsSeparator
    end
    object chkTint: TCheckBox
      Left = 381
      Top = 0
      Width = 99
      Height = 22
      Hint = 'ThemeUi_SetTint'
      Caption = 'Tinted panes'
      TabOrder = 1
      OnClick = chkTintClick
    end
    object chkMessages: TCheckBox
      Left = 480
      Top = 0
      Width = 150
      Height = 22
      Hint = 
        'ThemeUi_SetMessageDialogs, for the message boxes opened from now' +
        ' on'
      Caption = 'Themed message boxes'
      TabOrder = 2
      OnClick = chkMessagesClick
    end
    object chkBorder: TCheckBox
      Left = 630
      Top = 0
      Width = 110
      Height = 22
      Hint = 'ThemeUi_SetBorder: the line Windows draws round a window'
      Caption = 'Window border'
      TabOrder = 3
      OnClick = chkBorderClick
    end
  end
  object pnlBody: TPanel
    Left = 0
    Top = 27
    Width = 960
    Height = 585
    Align = alClient
    BevelOuter = bvNone
    BorderWidth = 5
    TabOrder = 1
    object Splitter1: TSplitter
      Left = 215
      Top = 5
      Width = 5
      Height = 575
      ResizeStyle = rsUpdate
    end
    object pnlTree: TPanel
      Left = 5
      Top = 5
      Width = 210
      Height = 575
      Align = alLeft
      BevelOuter = bvNone
      BorderStyle = bsSingle
      TabOrder = 0
      object TreeView1: TTreeView
        Left = 0
        Top = 0
        Width = 206
        Height = 571
        Align = alClient
        BorderStyle = bsNone
        HideSelection = False
        Images = ImageList1
        Indent = 19
        ReadOnly = True
        TabOrder = 0
      end
    end
    object pgcPages: TPageControl
      Left = 220
      Top = 5
      Width = 735
      Height = 575
      ActivePage = tsControls
      Align = alClient
      TabOrder = 1
      object tsControls: TTabSheet
        Caption = 'Controls'
        object Bevel1: TBevel
          Left = 12
          Top = 398
          Width = 702
          Height = 2
          Shape = bsTopLine
        end
        object gbButtons: TGroupBox
          Left = 12
          Top = 8
          Width = 344
          Height = 120
          Caption = 'Buttons'
          TabOrder = 0
          object SpeedButton1: TSpeedButton
            Left = 124
            Top = 88
            Width = 96
            Height = 24
            Caption = 'SpeedButton'
          end
          object SpeedButton2: TSpeedButton
            Left = 232
            Top = 88
            Width = 96
            Height = 24
            GroupIndex = 1
            Down = True
            Caption = 'Down'
          end
          object btnDefault: TButton
            Left = 16
            Top = 24
            Width = 96
            Height = 25
            Caption = '&Default'
            Default = True
            TabOrder = 0
          end
          object btnPlain: TButton
            Left = 124
            Top = 24
            Width = 96
            Height = 25
            Caption = '&Plain'
            TabOrder = 1
          end
          object btnOff: TButton
            Left = 232
            Top = 24
            Width = 96
            Height = 25
            Caption = 'Disabled'
            Enabled = False
            TabOrder = 2
          end
          object btnDialog: TButton
            Left = 16
            Top = 56
            Width = 96
            Height = 25
            Caption = 'Dia&log...'
            TabOrder = 3
            OnClick = btnDialogClick
          end
          object btnMessage: TButton
            Left = 124
            Top = 56
            Width = 96
            Height = 25
            Caption = '&Message...'
            TabOrder = 4
            OnClick = btnMessageClick
          end
          object btnFile: TButton
            Left = 232
            Top = 56
            Width = 96
            Height = 25
            Caption = 'Open &file...'
            TabOrder = 5
            OnClick = btnFileClick
          end
          object BitBtn1: TBitBtn
            Left = 16
            Top = 88
            Width = 96
            Height = 24
            Caption = 'BitBtn'
            TabOrder = 6
          end
        end
        object gbChoices: TGroupBox
          Left = 370
          Top = 8
          Width = 344
          Height = 146
          Caption = 'Check boxes and radio buttons'
          TabOrder = 1
          object CheckBox1: TCheckBox
            Left = 16
            Top = 22
            Width = 150
            Height = 17
            Caption = '&Checked'
            Checked = True
            State = cbChecked
            TabOrder = 0
          end
          object CheckBox2: TCheckBox
            Left = 16
            Top = 44
            Width = 150
            Height = 17
            Caption = '&Unchecked'
            TabOrder = 1
          end
          object CheckBox3: TCheckBox
            Left = 16
            Top = 66
            Width = 150
            Height = 17
            AllowGrayed = True
            Caption = 'Partly'
            State = cbGrayed
            TabOrder = 2
          end
          object CheckBox4: TCheckBox
            Left = 16
            Top = 88
            Width = 150
            Height = 17
            Caption = 'Checked, disabled'
            Checked = True
            Enabled = False
            State = cbChecked
            TabOrder = 3
          end
          object CheckBox5: TCheckBox
            Left = 16
            Top = 108
            Width = 310
            Height = 30
            Caption = 
              'A caption that is too long for one line of the group box and goe' +
              's on in a second one'
            TabOrder = 4
            WordWrap = True
          end
          object RadioButton1: TRadioButton
            Left = 184
            Top = 22
            Width = 140
            Height = 17
            Caption = '&First'
            Checked = True
            TabOrder = 5
            TabStop = True
          end
          object RadioButton2: TRadioButton
            Left = 184
            Top = 44
            Width = 140
            Height = 17
            Caption = '&Second'
            TabOrder = 6
          end
          object RadioButton3: TRadioButton
            Left = 184
            Top = 66
            Width = 140
            Height = 17
            Caption = 'Disabled'
            Enabled = False
            TabOrder = 7
          end
        end
        object gbFields: TGroupBox
          Left = 12
          Top = 136
          Width = 344
          Height = 250
          Caption = 'Fields'
          TabOrder = 2
          object lblEdit1: TLabel
            Left = 16
            Top = 28
            Width = 22
            Height = 13
            Caption = 'Text'
          end
          object lblEdit2: TLabel
            Left = 16
            Top = 56
            Width = 46
            Height = 13
            Caption = 'Password'
          end
          object lblEdit3: TLabel
            Left = 16
            Top = 84
            Width = 49
            Height = 13
            Caption = 'Read-only'
          end
          object lblEdit4: TLabel
            Left = 16
            Top = 112
            Width = 40
            Height = 13
            Caption = 'Disabled'
            Enabled = False
          end
          object lblComboBox1: TLabel
            Left = 16
            Top = 140
            Width = 16
            Height = 13
            Caption = 'List'
          end
          object lblComboBox2: TLabel
            Left = 16
            Top = 168
            Width = 62
            Height = 13
            Caption = 'List with text'
          end
          object lblEdit5: TLabel
            Left = 16
            Top = 196
            Width = 37
            Height = 13
            Caption = 'Number'
          end
          object lblDateTimePicker1: TLabel
            Left = 16
            Top = 224
            Width = 23
            Height = 13
            Caption = 'Date'
          end
          object Edit1: TEdit
            Left = 112
            Top = 24
            Width = 216
            Height = 21
            TabOrder = 0
            Text = 'An edit field'
          end
          object Edit2: TEdit
            Left = 112
            Top = 52
            Width = 216
            Height = 21
            PasswordChar = '*'
            TabOrder = 1
            Text = 'secret'
          end
          object Edit3: TEdit
            Left = 112
            Top = 80
            Width = 216
            Height = 21
            Color = clBtnFace
            ReadOnly = True
            TabOrder = 2
            Text = 'Cannot be changed'
          end
          object Edit4: TEdit
            Left = 112
            Top = 108
            Width = 216
            Height = 21
            Enabled = False
            TabOrder = 3
            Text = 'Disabled'
          end
          object ComboBox1: TComboBox
            Left = 112
            Top = 136
            Width = 216
            Height = 21
            Style = csDropDownList
            ItemHeight = 13
            ItemIndex = 0
            TabOrder = 4
            Text = 'First item'
            Items.Strings = (
              'First item'
              'Second item'
              'Third item'
              'Fourth item'
              'Fifth item'
              'Sixth item'
              'Seventh item'
              'Eighth item'
              'Ninth item'
              'Tenth item'
              'Eleventh item'
              'Twelfth item')
          end
          object ComboBox2: TComboBox
            Left = 112
            Top = 164
            Width = 216
            Height = 21
            ItemHeight = 13
            TabOrder = 5
            Text = 'Type or choose'
            Items.Strings = (
              'Type or choose'
              'Something else')
          end
          object Edit5: TEdit
            Left = 112
            Top = 192
            Width = 60
            Height = 21
            TabOrder = 6
            Text = '12'
          end
          object UpDown1: TUpDown
            Left = 172
            Top = 192
            Width = 16
            Height = 21
            Associate = Edit5
            Position = 12
            TabOrder = 7
          end
          object DateTimePicker1: TDateTimePicker
            Left = 112
            Top = 220
            Width = 216
            Height = 21
            Date = 46386.000000000000000000
            Time = 46386.000000000000000000
            TabOrder = 8
          end
        end
        object RadioGroup1: TRadioGroup
          Left = 370
          Top = 162
          Width = 344
          Height = 52
          Caption = 'Radio group'
          Columns = 3
          ItemIndex = 1
          Items.Strings = (
            'Small'
            'Medium'
            'Large')
          TabOrder = 3
        end
        object gbValues: TGroupBox
          Left = 370
          Top = 222
          Width = 344
          Height = 164
          Caption = 'Values'
          TabOrder = 4
          object lblProgress: TLabel
            Left = 16
            Top = 28
            Width = 42
            Height = 13
            Caption = 'Progress'
          end
          object lblSlider: TLabel
            Left = 16
            Top = 62
            Width = 26
            Height = 13
            Caption = 'Slider'
          end
          object lblScroll: TLabel
            Left = 16
            Top = 104
            Width = 44
            Height = 13
            Caption = 'Scroll bar'
          end
          object lblNote: TLabel
            Left = 16
            Top = 134
            Width = 98
            Height = 13
            Caption = 'A note in clGrayText'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clGrayText
            Font.Height = -11
            Font.Name = 'Tahoma'
            Font.Style = []
            ParentFont = False
          end
          object lblOff: TLabel
            Left = 184
            Top = 134
            Width = 74
            Height = 13
            Caption = 'A disabled label'
            Enabled = False
          end
          object ProgressBar1: TProgressBar
            Left = 96
            Top = 26
            Width = 232
            Height = 17
            Position = 60
            TabOrder = 0
          end
          object TrackBar1: TTrackBar
            Left = 88
            Top = 54
            Width = 248
            Height = 38
            Position = 4
            TabOrder = 1
          end
          object ScrollBar1: TScrollBar
            Left = 96
            Top = 102
            Width = 232
            Height = 17
            PageSize = 0
            Position = 30
            TabOrder = 2
          end
        end
        object pnlRaised: TPanel
          Left = 12
          Top = 410
          Width = 170
          Height = 41
          Caption = 'Panel, raised'
          TabOrder = 5
        end
        object pnlLowered: TPanel
          Left = 194
          Top = 410
          Width = 162
          Height = 41
          BevelOuter = bvLowered
          Caption = 'Panel, lowered'
          TabOrder = 6
        end
        object pnlFrame: TPanel
          Left = 370
          Top = 410
          Width = 344
          Height = 41
          BevelOuter = bvNone
          BorderStyle = bsSingle
          Caption = 'Panel with a frame (bsSingle)'
          TabOrder = 7
        end
      end
      object tsLists: TTabSheet
        Caption = 'Lists'
        ImageIndex = 1
        object lblListBox: TLabel
          Left = 12
          Top = 8
          Width = 37
          Height = 13
          Caption = 'List box'
        end
        object lblCheckList: TLabel
          Left = 248
          Top = 8
          Width = 45
          Height = 13
          Caption = 'Check list'
        end
        object lblListOff: TLabel
          Left = 484
          Top = 8
          Width = 40
          Height = 13
          Caption = 'Disabled'
        end
        object lblListView: TLabel
          Left = 12
          Top = 186
          Width = 41
          Height = 13
          Caption = 'List view'
        end
        object lblGrid: TLabel
          Left = 12
          Top = 364
          Width = 19
          Height = 13
          Caption = 'Grid'
        end
        object ListBox1: TListBox
          Left = 12
          Top = 26
          Width = 224
          Height = 150
          ItemHeight = 13
          Items.Strings = (
            'Blackwood'
            'South City'
            'Fern Bay'
            'Autocross'
            'Kyoto Ring'
            'Westhill'
            'Aston'
            'Rockingham'
            'Layout Square'
            'Item 10'
            'Item 11'
            'Item 12'
            'Item 13')
          TabOrder = 0
        end
        object CheckListBox1: TCheckListBox
          Left = 248
          Top = 26
          Width = 224
          Height = 150
          ItemHeight = 15
          Items.Strings = (
            'One'
            'Two'
            'Three'
            'Four')
          TabOrder = 1
        end
        object ListBox2: TListBox
          Left = 484
          Top = 26
          Width = 230
          Height = 150
          Enabled = False
          ItemHeight = 13
          Items.Strings = (
            'Nothing to choose'
            'in here')
          TabOrder = 2
        end
        object ListView1: TListView
          Left = 12
          Top = 204
          Width = 702
          Height = 150
          Checkboxes = True
          Columns = <
            item
              Caption = 'Name'
              Width = 220
            end
            item
              Caption = 'Kind'
              Width = 160
            end
            item
              Alignment = taRightJustify
              Caption = 'Size'
              Width = 90
            end>
          HideSelection = False
          ReadOnly = True
          RowSelect = True
          SmallImages = ImageList1
          TabOrder = 3
          ViewStyle = vsReport
        end
        object StringGrid1: TStringGrid
          Left = 12
          Top = 382
          Width = 702
          Height = 140
          ColCount = 4
          DefaultColWidth = 160
          DefaultRowHeight = 19
          FixedCols = 0
          RowCount = 12
          Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goEditing]
          TabOrder = 4
        end
      end
      object tsText: TTabSheet
        Caption = 'Text'
        ImageIndex = 2
        object lblMemo: TLabel
          Left = 12
          Top = 8
          Width = 28
          Height = 13
          Caption = 'Memo'
        end
        object lblLight: TLabel
          Left = 12
          Top = 188
          Width = 265
          Height = 13
          Caption = 'Excluded, does not answer the message: it stays white'
        end
        object lblAdapts: TLabel
          Left = 12
          Top = 358
          Width = 299
          Height = 13
          Caption = 'Excluded too, but answers the message with 1: it adapts itself'
        end
        object Memo1: TMemo
          Left = 12
          Top = 26
          Width = 702
          Height = 150
          Lines.Strings = (
            'A memo with a scroll bar.'
            ''
            
              'Its colours are clWindow and clWindowText, which a dark theme re' +
              'places'
            'for the whole program: nothing is set for it in the form.'
            'Line 5'
            'Line 6'
            'Line 7'
            'Line 8'
            'Line 9'
            'Line 10'
            'Line 11'
            'Line 12'
            'Line 13'
            'Line 14'
            'Line 15'
            'Line 16'
            'Line 17'
            'Line 18'
            'Line 19'
            'Line 20'
            'Line 21'
            'Line 22'
            'Line 23'
            'Line 24'
            'Line 25'
            'Line 26'
            'Line 27'
            'Line 28'
            'Line 29'
            'Line 30')
          ScrollBars = ssVertical
          TabOrder = 0
        end
        object RichEdit1: TRichEdit
          Left = 12
          Top = 206
          Width = 702
          Height = 140
          Lines.Strings = (
            'ThemeUi_Exclude([TRichEdit])'
            ''
            
              'This one leaves WM_SYSCOLORCHANGE alone: it keeps Windows'#39' colou' +
              'rs.'
            'Line 4'
            'Line 5'
            'Line 6'
            'Line 7'
            'Line 8'
            'Line 9'
            'Line 10'
            'Line 11'
            'Line 12'
            'Line 13'
            'Line 14'
            'Line 15'
            'Line 16'
            'Line 17'
            'Line 18'
            'Line 19'
            'Line 20')
          ScrollBars = ssVertical
          TabOrder = 1
        end
        object RichEdit2: TRichEdit
          Tag = 1
          Left = 12
          Top = 376
          Width = 702
          Height = 140
          Lines.Strings = (
            'ThemeUi_Exclude([TRichEdit])'
            ''
            
              'This one handles WM_SYSCOLORCHANGE: it takes the new colours and' +
              ' answers 1.'
            'Line 4'
            'Line 5'
            'Line 6'
            'Line 7'
            'Line 8'
            'Line 9'
            'Line 10'
            'Line 11'
            'Line 12'
            'Line 13'
            'Line 14'
            'Line 15'
            'Line 16'
            'Line 17'
            'Line 18'
            'Line 19'
            'Line 20')
          ScrollBars = ssVertical
          TabOrder = 2
        end
      end
      object tsDisabled: TTabSheet
        Caption = 'Disabled'
        ImageIndex = 3
        object lblEnabled: TLabel
          Left = 12
          Top = 8
          Width = 38
          Height = 13
          Caption = 'Enabled'
        end
        object lblDisabled: TLabel
          Left = 375
          Top = 8
          Width = 40
          Height = 13
          Caption = 'Disabled'
        end
        inline fraEnabled: TfraControls
          Left = 0
          Top = 26
          Width = 363
          Height = 521
          TabOrder = 0
        end
        inline fraDisabled: TfraControls
          Left = 363
          Top = 26
          Width = 363
          Height = 521
          TabOrder = 1
        end
      end
    end
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 612
    Width = 960
    Height = 19
    Panels = <
      item
        Text = 'Ready'
        Width = 200
      end
      item
        Text = 'Line 1, column 1'
        Width = 160
      end
      item
        Width = 50
      end>
  end
  object MainMenu1: TMainMenu
    Images = ImageList1
    Left = 16
    Top = 40
    object miFile: TMenuItem
      Caption = '&File'
      object miOpen: TMenuItem
        Caption = '&Open...'
        ImageIndex = 0
        ShortCut = 16463
        OnClick = btnFileClick
      end
      object miRecent: TMenuItem
        Caption = '&Recent'
        object miRecent1: TMenuItem
          Caption = 'First file'
        end
        object miRecent2: TMenuItem
          Caption = 'Second file'
        end
        object N1: TMenuItem
          Caption = '-'
        end
        object miRecentClear: TMenuItem
          Caption = '&Clear the list'
        end
      end
      object miSave: TMenuItem
        Caption = '&Save'
        Enabled = False
        ShortCut = 16467
      end
      object N2: TMenuItem
        Caption = '-'
      end
      object miExit: TMenuItem
        Caption = 'E&xit'
        ImageIndex = 8
        ShortCut = 32883
        OnClick = miExitClick
      end
    end
    object miView: TMenuItem
      Caption = '&View'
      object miToolBar: TMenuItem
        Caption = '&Tool bar'
        Checked = True
      end
      object miStatusBar: TMenuItem
        Caption = '&Status bar'
      end
      object N3: TMenuItem
        Caption = '-'
      end
      object miSmall: TMenuItem
        Caption = 'S&mall'
        GroupIndex = 1
        RadioItem = True
      end
      object miMedium: TMenuItem
        Caption = 'Me&dium'
        Checked = True
        GroupIndex = 1
        RadioItem = True
      end
      object miLarge: TMenuItem
        Caption = '&Large (disabled)'
        Enabled = False
        GroupIndex = 1
        RadioItem = True
      end
      object N4: TMenuItem
        Caption = '-'
        GroupIndex = 1
      end
      object miPlaying: TMenuItem
        Caption = '&Playing (image, checked)'
        Checked = True
        GroupIndex = 1
        ImageIndex = 2
      end
      object miNewPage: TMenuItem
        Caption = '&New page'
        GroupIndex = 1
        OnClick = miNewPageClick
      end
    end
    object miHelp: TMenuItem
      Caption = '&Help'
      object miContents: TMenuItem
        Caption = '&Contents'
        ImageIndex = 5
        ShortCut = 112
      end
      object miAbout: TMenuItem
        Caption = '&About...'
        ImageIndex = 6
        OnClick = miAboutClick
      end
    end
  end
  object pmThemes: TPopupMenu
    Left = 80
    Top = 40
  end
  object pmRecent: TPopupMenu
    Images = ImageList1
    Left = 48
    Top = 40
    object miPop1: TMenuItem
      Caption = 'First file'
      Default = True
    end
    object miPop2: TMenuItem
      Caption = 'Second file'
    end
    object N5: TMenuItem
      Caption = '-'
    end
    object miPopFind: TMenuItem
      Caption = '&Find'
      ImageIndex = 7
    end
  end
  object ImageList1: TImageList
    Left = 80
    Top = 40
    Bitmap = {
      494C01010C000D00880010001000FFFFFFFF2110FFFFFFFFFFFFFFFF424D3600
      0000000000003600000028000000400000004000000001002000000000000040
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000211D1D446A5F5BD77E706CFF7E706CFF7E706CFF7E706CFF7E706CFF7E70
      6CFF7E706CFF706360E32B262458000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000625854C724211F4C00000000000000000000000000000000000000000000
      00000000000018151330706360E3000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000887E7ADE7E70
      6CFF7E706CFF7E706CFF7E706CFF7E706CFF7E706CFF7E706CFF7E706CFF7E70
      6CFF7E706CFF8B807CEF00000000000000000000000000000000000000000000
      00007E706CFF0000000000000000000000000000000000000000000000000000
      000000000000000000007E706CFF000000000000000000000000000000000000
      000000000000000000000604040C554B49AB0C0B091800000000000000000604
      040C554B49AB0C0B09180000000000000000000000000000000008070710574C
      4AAF0C0B0918000000000000000008070710574C4AAF0C0B0918000000000000
      00000000000000000000000000000000000000000000000000008A807DE6C6BF
      BDFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0EC
      EBFFD6CECDFF8B7F7BF300000000000000000000000000000000000000000000
      00007E706CFF0000000000000000000000000000000000000000000000000000
      000000000000000000007E706CFF000000000000000000000000000000000000
      0000000000000604040C605553C3473E3D8F00000000000000000604040C6055
      53C3473E3D8F000000000000000000000000000000000000000000000000473E
      3D8F6A5F5BD70C0B09180000000000000000473E3D8F6A5F5BD70C0B09180000
      00000000000000000000000000000000000000000000000000006661609C9D91
      8EFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0EC
      EBFFA89D9AFF78706FBC00000000000000000000000000000000000000000000
      00007E706CFF000000000000000000000000382CA4BF19134854000000000000
      000000000000000000007E706CFF000000000000000000000000000000000000
      00000604040C605553C3473E3D8F00000000000000000604040C605553C3473E
      3D8F000000000000000000000000000000000000000000000000000000000000
      0000473E3D8F6A5F5BD70C0B09180000000000000000473E3D8F6A5F5BD70C0B
      0918000000000000000000000000000000000000000000000000000000008B7F
      7BF3BAB2AFFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFC8C2
      BFFF877C79FB0B0A091000000000000000000000000000000000000000000000
      000000000000000000000000000000000000110E333C4637CDEF191348540000
      000000000000000000007E706CFF000000000000000000000000000000000604
      040C605553C3473E3D8F00000000000000000604040C605553C3473E3D8F0000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000473E3D8F6A5F5BD70C0B09180000000000000000473E3D8F6A5F
      5BD70C0B09180000000000000000000000000000000000000000000000002422
      22358A807CF1A19592FFC6BFBDFFDDD6D5FFDED9D7FFCAC3C1FFABA19EFF8A7F
      7CF62F2B2B4300000000000000000000000000000000000000001E185868261E
      6D80261E6D80261E6D80261E6D80261E6D80261E6D80352A9DB7493AD7FB130F
      364000000000000000007E706CFF0000000000000000000000000604040C6055
      53C3473E3D8F00000000000000000604040C605553C3473E3D8F000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000473E3D8F6A5F5BD70C0B09180000000000000000473E
      3D8F6A5F5BD70C0B091800000000000000000000000000000000000000000000
      0000050505086A6361A1857B79D88A7F7CF6897E7BF7887E7ADE6E6967AA0B0A
      091000000000000000000000000000000000000000000000000019144A58261E
      6D80261E6D80261E6D80261E6D80261E6D80261E6D803B2EAAC74738D0F30D0A
      293000000000000000007E706CFF00000000000000000000000002020204554B
      49AB554B49AB020202040000000002020204554B49AB554B49AB020202040000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000002020204554B49AB605553C30604040C0000000002020204554B
      49AB605553C30604040C00000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000191348544637CDEF110E333C0000
      000000000000000000007E706CFF000000000000000000000000000000000202
      0204554B49AB554B49AB020202040000000002020204554B49AB554B49AB0202
      0204000000000000000000000000000000000000000000000000000000000000
      000002020204554B49AB605553C30604040C0000000002020204554B49AB6055
      53C30604040C0000000000000000000000000000000000000000000000000000
      0000000000000B0A0910837A77D1847672FE837571FE867E7ADB0F0E0E170000
      0000000000000000000000000000000000000000000000000000000000000000
      00007E706CFF000000000000000000000000382CA4BF110E333C000000000000
      000000000000000000007E706CFF000000000000000000000000000000000000
      000002020204554B49AB554B49AB020202040000000002020204554B49AB554B
      49AB020202040000000000000000000000000000000000000000000000000202
      0204554B49AB605553C30604040C0000000002020204554B49AB605553C30604
      040C000000000000000000000000000000000000000000000000000000000000
      0000000000007F7674C79D918EFFDED9D7FFE4DEDDFFA69B98FF867E7ADB0000
      0000000000000000000000000000000000000000000000000000000000000000
      00007E706CFF0000000000000000000000000000000000000000000000000000
      000000000000000000007E706CFF000000000000000000000000000000000000
      00000000000002020204554B49AB554B49AB020202040000000002020204554B
      49AB554B49AB020202040000000000000000000000000000000002020204554B
      49AB605553C30604040C0000000002020204554B49AB605553C30604040C0000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000897D7AF9D7D1CFFFF0ECEBFFF0ECEBFFE4DEDDFF837571FE0000
      0000000000000000000000000000000000000000000000000000000000000000
      00007E706CFF0000000000000000000000000000000000000000000000000000
      000000000000000000007E706CFF000000000000000000000000000000000000
      0000000000000000000002020204453D3A8B0A09081400000000000000000202
      0204453D3A8B0A090814000000000000000000000000000000000604040C473E
      3D8F0604040C00000000000000000604040C473E3D8F0604040C000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000008A7F7CF6CFC9C7FFF0ECEBFFF0ECEBFFDED9D7FF847672FE0000
      0000000000000000000000000000000000000000000000000000000000000000
      00005B514EB7342F2E6C00000000000000000000000000000000000000000000
      000000000000262321506A5F5BD7000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000736C6AB3958986FFCFC9C7FFD6CECDFF9D918EFF817776CA0000
      0000000000000000000000000000000000000000000000000000000000000000
      00001A1716345B514EB77E706CFF7E706CFF7E706CFF7E706CFF7E706CFF7E70
      6CFF7E706CFF605553C3211D1D44000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000005050508736C6AB38A7F7CF6897E7BF77A7370C0050505080000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000C0B09183F3836806A5F5BD77C6E6AFB7E706CFF6C605CDB453D3A8B120F
      0E24000000000000000000000000000000000000000000000000000000000000
      000008070710413A37835D524FBB766865EF786A66F3605553C3453D3A8B0E0B
      0B1C000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000000000000000000000000000473E
      3D8F7E706CFF7E706CFF473E3D8F0000000000000000473E3D8F7E706CFF7E70
      6CFF473E3D8F0000000000000000000000000000000000000000000000002421
      1F4C726661E7473E3D8F181513300000000000000000120F0E24413A37837467
      64EB312B2964000000000000000000000000000000000000000000000000201C
      1B40706360E34B423F97231F1D48080707100604040C201C1B40433B39877467
      64EB282422540000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00001E19183C5D524FBB00000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF0000000000000000000000000000000000000000231F1D486E61
      5FDF18151330000000000000000000000000000000000000000000000000120F
      0E246A5F5BD7312B2964000000000000000000000000000000001C1917386E61
      5FDF201C1B400000000000000000000000000000000000000000000000001815
      13306A5F5BD72824225400000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000001E19
      183C726661E71E19183C00000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF0000000000000000000000000000000008070710726661E71A17
      16340000000000000000000000001612122C1C19173800000000000000000000
      0000120F0E24746764EB120F0E2400000000000000000604040C6E615FDF2421
      1F4C000000000000000000000000594F4BB3665A57CF00000000000000000000
      000018151330746764EB0E0B0B1C000000000000000000000000000000000202
      0204383231745B514EB7786A66F36E615FDF4F45439F211D1D441E19183C7266
      61E71E19183C0000000000000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF00000000000000000000000000000000342F2E6C514845A30000
      00000000000000000000000000003A353278453D3A8B00000000000000000000
      000000000000413A3783453D3A8B0000000000000000342F2E6C534A46A70000
      00000000000000000000000000007E706CFF7E706CFF00000000000000000000
      000000000000433B3987453D3A8B00000000000000000000000002020204554B
      49AB594F4BB3231F1D480604040C100E0E202F2A2960716460E5766865EF1E19
      183C000000000000000000000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF000000000000000000000000000000005D524FBB211D1D440000
      0000000000000000000000000000120F0E24120F0E2400000000000000000000
      000000000000120F0E246C605CDB0000000000000000514845A32F2A29600000
      00000000000000000000000000007E706CFF7E706CFF00000000000000000000
      000000000000201C1B40605553C30000000000000000000000004F45439F554B
      49AB02020204000000000000000000000000000000001514132B716460E5211D
      1D44000000000000000000000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF00000000000000000000000000000000706360E30E0B0B1C0000
      0000000000000000000000000000231F1D486C605CDB0C0B0918000000000000
      000000000000000000007E706CFF00000000000000006A5F5BD7141210280000
      00000000000000000000000000007E706CFF7E706CFF00000000000000000000
      0000000000000604040C786A66F3000000000000000004040308766865EF0404
      03080000000000000000000000000000000000000000000000002F2A29604F45
      439F000000000000000000000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF000000000000000000000000000000006C605CDB100E0E200000
      00000000000000000000000000000000000036312E706A5F5BD7040403080000
      000000000000000000007C6E6AFB0000000000000000665A57CF181513300000
      000000000000000000000000000049413E93574C4AAF00000000000000000000
      00000000000008070710766865EF0000000000000000201C1B405F5350BF0000
      0000000000000000000000000000000000000000000000000000100E0E206E61
      5FDF000000000000000000000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF000000000000000000000000000000005B514EB7262321500000
      00000000000004040308120F0E240000000000000000645955CB262321500000
      000000000000181513306A5F5BD700000000000000004D44429B322E2C680000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000231F1D485D524FBB00000000000000002B262458534A46A70000
      00000000000000000000000000000000000000000000000000000604040C786A
      66F3000000000000000000000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF000000000000000000000000000000002F2A2960574C4AAF0000
      0000000000000A090814766865EF1A171634100E0E20746764EB1C1917380000
      000000000000473E3D8F3F3836800000000000000000312B29645B514EB70000
      0000000000000000000000000000594F4BB3665A57CF00000000000000000000
      0000000000004B423F97413A378300000000000000000C0B0918726661E70000
      0000000000000000000000000000000000000000000000000000231F1D485B51
      4EB7000000000000000000000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF00000000000000000000000000000000040403086E615FDF231F
      1D48000000000000000028242254665A57CF6A5F5BD73F383680000000000000
      00001A171634746764EB0C0B0918000000000000000002020204665A57CF2F2A
      296000000000000000000000000049413E93574C4AAF00000000000000000000
      0000201C1B40706360E308070710000000000000000000000000685C59D32B26
      2458000000000000000000000000000000000000000002020204594F4BB33832
      3174000000000000000000000000000000000000000000000000000000007E70
      6CFF00000000000000007E706CFF00000000000000007E706CFF000000000000
      00007E706CFF00000000000000000000000000000000000000001A1716347063
      60E3231F1D480000000000000000000000000000000000000000000000001E19
      183C706360E324211F4C00000000000000000000000000000000141210287063
      60E32F2A29600000000000000000000000000000000000000000000000002421
      1F4C706360E3201C1B4000000000000000000000000000000000141210287063
      60E32B26245800000000000000000000000004040308554B49AB554B49AB0202
      0204000000000000000000000000000000000000000000000000000000003631
      2E707E706CFF7E706CFF36312E70000000000000000036312E707E706CFF7E70
      6CFF36312E700000000000000000000000000000000000000000000000001A17
      16346E615FDF574C4AAF26232150100E0E20100E0E20211D1D44514845A37266
      61E7231F1D480000000000000000000000000000000000000000000000001412
      1028665A57CF5B514EB7322E2C68181513301612122C2F2A2960534A46A76E61
      5FDF1C1917380000000000000000000000000000000000000000000000001412
      1028685C59D3726661E7554B49AB5F5350BF766865EF4F45439F020202040000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000040403082F2A29605B514EB76C605CDB6E615FDF5D524FBB342F2E6C0807
      0710000000000000000000000000000000000000000000000000000000000000
      000002020204312B29644D44429B665A57CF685C59D3514845A3342F2E6C0604
      040C000000000000000000000000000000000000000000000000000000000000
      0000000000000C0B091828242254201C1B400404030800000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000000000000000211D1D446A5F5BD77E70
      6CFF7E706CFF7E706CFF706360E32B2624580000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000000000000000625854C79C9594CAF0EC
      EBFFF0ECEBFFF0ECEBFFB6B1AFD8706360E30000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000002244
      1579264F188A0A17062C00000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000000000005D58568C847672FE7E70
      6CFF7E706CFF7E706CFF7E706CFF7E706CFF000000007E706CFFF0ECEBFF9B8F
      8CFF9B8F8CFFF0ECEBFFF0ECEBFF7E706CFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000000000000000000011290A4C5D99
      48F29AC48CFD418B28F72C591A9F050A02140000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000000000000000897E7BF7DDD6D5FFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFF000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFF7E706CFF0000000000000000000000000000
      0000665A57CF00000000000000000000000000000000000000000604040C5B51
      4EB72623215000000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFE8F5E5FF84B372F83E8726F31C3E107201020104000000000000
      0000000000000000000000000000000000000000000000000000000000002623
      21505B514EB70604040C0000000000000000000000000000000000000000665A
      57CF00000000000000000000000000000000000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFF000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFF7E706CFF0000000000000000000000000000
      00007E706CFF000000000000000000000000000000000604040C605553C3554B
      49AB0202020400000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFF3FCF2FFF3FCF2FFD6EAD1FF629D4EF43E7E26E2102609480000
      0000000000000000000000000000000000000000000000000000000000000202
      0204554B49AB605553C30604040C000000000000000000000000000000007E70
      6CFF00000000000000000000000000000000000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFF2C2C2C305B514EB7857C7CC1F0EC
      EBFFF0ECEBFFF0ECEBFF989191C86A5F5BD70000000000000000000000000000
      00007E706CFF0000000000000000000000000604040C605553C3554B49AB0202
      02040000000000000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFBDDAB4FF4B8F33F4346C
      21C1081304240000000000000000000000000000000000000000000000000000
      000002020204554B49AB605553C30604040C0000000000000000000000007E70
      6CFF00000000000000000000000000000000000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFF8281818B1A1716345B514EB77E70
      6CFF7E706CFF7E706CFF605553C3211D1D440000000000000000000000000000
      00007E706CFF00000000000000000604040C605553C3554B49AB020202040000
      00000000000000000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF0FAEFFF9AC4
      8CFD408927F62750188F00000000000000000000000000000000000000000000
      00000000000002020204554B49AB605553C30604040C00000000000000007E70
      6CFF00000000000000000000000000000000000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFECE8E7FB8281818B2C2C2C300000
      0000000000000000000000000000000000000000000000000000000000000000
      00007E706CFF00000000020202045F5350BF554B49AB02020204000000000000
      00000000000000000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FC
      F2FFE2F1DEFF5D9948F211290A4C000000000000000000000000000000000000
      0000000000000000000002020204554B49AB605553C30604040C000000007E70
      6CFF00000000000000000000000000000000000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFF7E706CFF000000000000000000000000000000000000
      00007E706CFF0000000000000000473E3D8F605553C30604040C000000000000
      00000000000000000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FC
      F2FFD3E9CEFF52913AF10E20083C000000000000000000000000000000000000
      000000000000000000000604040C605553C3554B49AB02020204000000007E70
      6CFF00000000000000000000000000000000000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFF7E706CFF000000000000000000000000000000000000
      00007E706CFF000000000000000000000000473E3D8F605553C30604040C0000
      00000000000000000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFE8F5E5FF81B1
      6FF83E8726F31A3A0E6A00000000000000000000000000000000000000000000
      0000000000000604040C605553C3554B49AB0202020400000000000000007E70
      6CFF00000000000000000000000000000000000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0ECEBFFF0EC
      EBFFF0ECEBFFCCC5C3FF897D7AF9000000000000000000000000000000000000
      00007E706CFF00000000000000000000000000000000473E3D8F605553C30604
      040C0000000000000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFF3FCF2FFF3FCF2FFF3FCF2FFF0FAEFFFA2C996FD418928F72A59
      189E040802100000000000000000000000000000000000000000000000000000
      00000604040C605553C3554B49AB020202040000000000000000000000007E70
      6CFF00000000000000000000000000000000000000007E706CFFF0ECEBFFF0EC
      EBFFF0ECEBFFF0ECEBFFF0ECEBFFBEB5B3FF7E706CFF7E706CFF7E706CFF7E70
      6CFF7E706CFF8A807CF1504B4A76000000000000000000000000000000000000
      00007E706CFF0000000000000000000000000000000000000000473E3D8F6055
      53C30604040C00000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFF3FCF2FFF3FCF2FFC2DEBAFF4F9136F4367023C70A17062C0000
      0000000000000000000000000000000000000000000000000000000000000604
      040C605553C3554B49AB02020204000000000000000000000000000000007E70
      6CFF00000000000000000000000000000000000000008B7F7BF3D4CDCBFFF0EC
      EBFFF0ECEBFFF0ECEBFFBEB5B3FF897D7AF9211F1D2E00000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000574C4AAF000000000000000000000000000000000000000000000000473E
      3D8F2824225400000000000000000000000000000000000000001E44108097C3
      89FFF3FCF2FFD9EBD5FF68A155F43E8125E6132A0A5000000000000000000000
      0000000000000000000000000000000000000000000000000000000000002824
      2254514845A3020202040000000000000000000000000000000000000000574C
      4AAF00000000000000000000000000000000000000004C484770897D79FA7E70
      6CFF7E706CFF7E706CFF8B7F7BF3211F1D2E0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000000000000000000000000E20083C5594
      40F086B575F8408727F42045127C020401080000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000001837
      0D681C400F78060C031800000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000424D3E000000000000003E000000
      2800000040000000400000000100010000000000000200000000000000000000
      000000000000000000000000FFFFFF0000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000FFFFFFFFFFFFFFFFF001FFFFFFFFFFFF
      F3F9FFFFFFFFC003F7FDFC63C63FC003F7FDF8C7E31FC003F73DF18FF18FE003
      FF1DE31FF8C7E007C00DC63FFC63F00FC00DC21FF843FFFFFF1DE10FF087F81F
      F73DF087E10FF81FF7FDF843C21FF81FF7FDFC63C63FF81FF3F9FFFFFFFFF81F
      F001FFFFFFFFF81FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00FF00FFFFF
      E187E187E007FFF3EDB7C7E3C7E3FFE3EDB78E718E71E007EDB79E799E79C00F
      EDB79E799E79C78FEDB79E3D9E798FCFEDB79F1D9E799FCFEDB799999FF99FCF
      EDB798199E799FCFEDB78C318E71CF8FEDB7C7E3C7E3C70FE187E007E007E01F
      FFFFF00FF00FF87FFFFFFFFFFFFFFFFFFF80FFFFFFFFFFFFFF80FFFFE3FFFFFF
      8080FFFFC0FFFFFF8080F7C7C03FE3EF8080F787C01FE1EF8000F70FC007F0EF
      8000F61FC003F86F801FF43FC001FC2F8001F63FC001FC2F8001F71FC003F86F
      8001F78FC007F0EF8001F7C7C01FE1EF807FF7E7C07FE3EF80FFFFFFC0FFFFFF
      FFFFFFFFE3FFFFFFFFFFFFFFFFFFFFFF00000000000000000000000000000000
      000000000000}
  end
  object ImageListDisabled: TImageList
    Left = 112
    Top = 40
    Bitmap = {
      494C01010C000D00880010001000FFFFFFFF2110FFFFFFFFFFFFFFFF424D3600
      0000000000003600000028000000400000004000000001002000000000000040
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000E0E0E222F2F2F6C37373780373737803737378037373780373737803737
      378037373780313131721313132C000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00002B2B2B641010102600000000000000000000000000000000000000000000
      0000000000000A0A0A1831313172000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000000000000000000000003E3E3E6F3737
      3780373737803737378037373780373737803737378037373780373737803737
      3780373737804040407800000000000000000000000000000000000000000000
      0000373737800000000000000000000000000000000000000000000000000000
      0000000000000000000037373780000000000000000000000000000000000000
      0000000000000000000002020206252525560505050C00000000000000000202
      0206252525560505050C00000000000000000000000000000000030303082626
      26580505050C000000000000000003030308262626580505050C000000000000
      00000000000000000000000000000000000000000000000000003F3F3F735F5F
      5F80757575807575758075757580757575807575758075757580757575807575
      7580666666803F3F3F7A00000000000000000000000000000000000000000000
      0000373737800000000000000000000000000000000000000000000000000000
      0000000000000000000037373780000000000000000000000000000000000000
      000000000000020202062B2B2B621F1F1F480000000000000000020202062B2B
      2B621F1F1F480000000000000000000000000000000000000000000000001F1F
      1F482F2F2F6C0505050C00000000000000001F1F1F482F2F2F6C0505050C0000
      00000000000000000000000000000000000000000000000000003030304E4848
      4880757575807575758075757580757575807575758075757580757575807575
      75804E4E4E803838385E00000000000000000000000000000000000000000000
      000037373780000000000000000000000000282828601111112A000000000000
      0000000000000000000037373780000000000000000000000000000000000000
      0000020202062B2B2B621F1F1F480000000000000000020202062B2B2B621F1F
      1F48000000000000000000000000000000000000000000000000000000000000
      00001F1F1F482F2F2F6C0505050C00000000000000001F1F1F482F2F2F6C0505
      050C000000000000000000000000000000000000000000000000000000003F3F
      3F7A585858807575758075757580757575807575758075757580757575806060
      60803D3D3D7E0505050800000000000000000000000000000000000000000000
      0000000000000000000000000000000000000C0C0C1E323232781111112A0000
      0000000000000000000037373780000000000000000000000000000000000202
      02062B2B2B621F1F1F480000000000000000020202062B2B2B621F1F1F480000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000001F1F1F482F2F2F6C0505050C00000000000000001F1F1F482F2F
      2F6C0505050C0000000000000000000000000000000000000000000000001111
      111A3F3F3F784A4A4A805F5F5F806A6A6A806C6C6C8061616180505050803F3F
      3F7B161616220000000000000000000000000000000000000000151515341B1B
      1B401B1B1B401B1B1B401B1B1B401B1B1B401B1B1B402626265C3535357E0D0D
      0D20000000000000000037373780000000000000000000000000020202062B2B
      2B621F1F1F480000000000000000020202062B2B2B621F1F1F48000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000001F1F1F482F2F2F6C0505050C00000000000000001F1F
      1F482F2F2F6C0505050C00000000000000000000000000000000000000000000
      000002020204313131503D3D3D6C3F3F3F7B3F3F3F7C3E3E3E6F343434550505
      05080000000000000000000000000000000000000000000000001212122C1B1B
      1B401B1B1B401B1B1B401B1B1B401B1B1B401B1B1B402A2A2A643333337A0A0A
      0A18000000000000000037373780000000000000000000000000000000022525
      2556252525560000000200000000000000022525255625252556000000020000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000002252525562B2B2B620202020600000000000000022525
      25562B2B2B620202020600000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000001111112A323232780C0C0C1E0000
      0000000000000000000037373780000000000000000000000000000000000000
      0002252525562525255600000002000000000000000225252556252525560000
      0002000000000000000000000000000000000000000000000000000000000000
      000000000002252525562B2B2B62020202060000000000000002252525562B2B
      2B62020202060000000000000000000000000000000000000000000000000000
      000000000000050505083C3C3C683A3A3A7F3A3A3A7F3E3E3E6E0707070C0000
      0000000000000000000000000000000000000000000000000000000000000000
      000037373780000000000000000000000000282828600C0C0C1E000000000000
      0000000000000000000037373780000000000000000000000000000000000000
      0000000000022525255625252556000000020000000000000002252525562525
      2556000000020000000000000000000000000000000000000000000000000000
      0002252525562B2B2B62020202060000000000000002252525562B2B2B620202
      0206000000000000000000000000000000000000000000000000000000000000
      0000000000003B3B3B64484848806C6C6C806E6E6E804D4D4D803E3E3E6E0000
      0000000000000000000000000000000000000000000000000000000000000000
      0000373737800000000000000000000000000000000000000000000000000000
      0000000000000000000037373780000000000000000000000000000000000000
      0000000000000000000225252556252525560000000200000000000000022525
      2556252525560000000200000000000000000000000000000000000000022525
      25562B2B2B62020202060000000000000002252525562B2B2B62020202060000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000003E3E3E7C6868688075757580757575806E6E6E803A3A3A7F0000
      0000000000000000000000000000000000000000000000000000000000000000
      0000373737800000000000000000000000000000000000000000000000000000
      0000000000000000000037373780000000000000000000000000000000000000
      00000000000000000000000000021E1E1E460404040A00000000000000000000
      00021E1E1E460404040A00000000000000000000000000000000020202061F1F
      1F48020202060000000000000000020202061F1F1F4802020206000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000003F3F3F7B6464648075757580757575806C6C6C803A3A3A7F0000
      0000000000000000000000000000000000000000000000000000000000000000
      00002828285C1717173600000000000000000000000000000000000000000000
      000000000000111111282F2F2F6C000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000003636365A444444806464648066666680484848803B3B3B650000
      0000000000000000000000000000000000000000000000000000000000000000
      00000B0B0B1A2828285C37373780373737803737378037373780373737803737
      3780373737802B2B2B620E0E0E22000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000020202043636365A3F3F3F7B3F3F3F7C39393960020202040000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000505050C1B1B1B402F2F2F6C3636367E373737802F2F2F6E1E1E1E460707
      0712000000000000000000000000000000000000000000000000000000000000
      0000030303081C1C1C422929295E343434783535357A2B2B2B621E1E1E460606
      060E000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000001F1F
      1F4837373780373737801F1F1F4800000000000000001F1F1F48373737803737
      37801F1F1F480000000000000000000000000000000000000000000000001010
      1026323232741F1F1F480A0A0A180000000000000000070707121C1C1C423333
      3376151515320000000000000000000000000000000000000000000000000E0E
      0E20313131722121214C0F0F0F2403030308020202060E0E0E201D1D1D443333
      33761212122A0000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000C0C0C1E2929295E00000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      00003737378000000000000000000000000000000000000000000F0F0F243131
      31700A0A0A180000000000000000000000000000000000000000000000000707
      07122F2F2F6C15151532000000000000000000000000000000000C0C0C1C3131
      31700E0E0E200000000000000000000000000000000000000000000000000A0A
      0A182F2F2F6C1212122A00000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000C0C
      0C1E323232740C0C0C1E00000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      0000373737800000000000000000000000000000000003030308323232740B0B
      0B1A000000000000000000000000090909160C0C0C1C00000000000000000000
      0000070707123333337607070712000000000000000002020206313131701010
      10260000000000000000000000002727275A2D2D2D6800000000000000000000
      00000A0A0A18333333760606060E000000000000000000000000000000000000
      00021919193A2828285C3535357A31313170232323500E0E0E220C0C0C1E3232
      32740C0C0C1E0000000000000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      0000373737800000000000000000000000000000000017171736242424520000
      00000000000000000000000000001A1A1A3C1E1E1E4600000000000000000000
      0000000000001C1C1C421E1E1E46000000000000000017171736242424540000
      0000000000000000000000000000373737803737378000000000000000000000
      0000000000001D1D1D441E1E1E46000000000000000000000000000000022525
      25562727275A0F0F0F2402020206070707101515153031313172343434780C0C
      0C1E000000000000000000000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      000037373780000000000000000000000000000000002929295E0E0E0E220000
      0000000000000000000000000000070707120707071200000000000000000000
      000000000000070707122F2F2F6E000000000000000024242452151515300000
      0000000000000000000000000000373737803737378000000000000000000000
      0000000000000E0E0E202B2B2B62000000000000000000000000232323502525
      255600000002000000000000000000000000000000000A0A0A16313131720E0E
      0E22000000000000000000000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      00003737378000000000000000000000000000000000313131720606060E0000
      00000000000000000000000000000F0F0F242F2F2F6E0505050C000000000000
      000000000000000000003737378000000000000000002F2F2F6C080808140000
      0000000000000000000000000000373737803737378000000000000000000000
      000000000000020202063535357A000000000000000001010104343434780101
      0104000000000000000000000000000000000000000000000000151515302323
      2350000000000000000000000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      000037373780000000000000000000000000000000002F2F2F6E070707100000
      000000000000000000000000000000000000181818382F2F2F6C010101040000
      000000000000000000003636367E00000000000000002D2D2D680A0A0A180000
      00000000000000000000000000002020204A2626265800000000000000000000
      000000000000030303083434347800000000000000000E0E0E202A2A2A600000
      0000000000000000000000000000000000000000000000000000070707103131
      3170000000000000000000000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      000037373780000000000000000000000000000000002828285C111111280000
      000000000000010101040707071200000000000000002C2C2C66111111280000
      0000000000000A0A0A182F2F2F6C00000000000000002222224E161616340000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000F0F0F242929295E00000000000000001313132C242424540000
      0000000000000000000000000000000000000000000000000000020202063535
      357A000000000000000000000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      0000373737800000000000000000000000000000000015151530262626580000
      0000000000000404040A343434780B0B0B1A07070710333333760C0C0C1C0000
      0000000000001F1F1F481B1B1B400000000000000000151515322828285C0000
      00000000000000000000000000002727275A2D2D2D6800000000000000000000
      0000000000002121214C1C1C1C4200000000000000000505050C323232740000
      00000000000000000000000000000000000000000000000000000F0F0F242828
      285C000000000000000000000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      0000373737800000000000000000000000000000000001010104313131700F0F
      0F2400000000000000001212122A2D2D2D682F2F2F6C1B1B1B40000000000000
      00000B0B0B1A333333760505050C0000000000000000000000022D2D2D681515
      15300000000000000000000000002020204A2626265800000000000000000000
      00000E0E0E2031313172030303080000000000000000000000002E2E2E6A1313
      132C0000000000000000000000000000000000000000000000022727275A1919
      193A000000000000000000000000000000000000000000000000000000003737
      3780000000000000000037373780000000000000000037373780000000000000
      00003737378000000000000000000000000000000000000000000B0B0B1A3131
      31720F0F0F240000000000000000000000000000000000000000000000000C0C
      0C1E313131721010102600000000000000000000000000000000080808143131
      3172151515300000000000000000000000000000000000000000000000001010
      1026313131720E0E0E2000000000000000000000000000000000080808143131
      31721313132C0000000000000000000000000101010425252556252525560000
      0002000000000000000000000000000000000000000000000000000000001818
      1838373737803737378018181838000000000000000018181838373737803737
      3780181818380000000000000000000000000000000000000000000000000B0B
      0B1A31313170262626581111112807070710070707100E0E0E22242424523232
      32740F0F0F240000000000000000000000000000000000000000000000000808
      08142D2D2D682828285C161616340A0A0A180909091615151530242424543131
      31700C0C0C1C0000000000000000000000000000000000000000000000000808
      08142E2E2E6A32323274252525562A2A2A603434347823232350000000020000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000001010104151515302828285C2F2F2F6E313131702929295E171717360303
      0308000000000000000000000000000000000000000000000000000000000000
      000000000002151515322222224E2D2D2D682E2E2E6A24242452171717360202
      0206000000000000000000000000000000000000000000000000000000000000
      0000000000000505050C1212122A0E0E0E200101010400000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000000000000E0E0E222F2F2F6C3737
      37803737378037373780313131721313132C0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000000000002B2B2B644A4A4A657575
      758075757580757575805858586C313131720000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000001818
      183C1C1C1C450808081600000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000000000002C2C2C463A3A3A7F3737
      3780373737803737378037373780373737800000000037373780757575804747
      4780474747807575758075757580373737800000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000000000000000000000000E0E0E263C3C
      3C795656567E3232327C202020500303030A0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000000000003F3F3F7C6A6A6A807575
      7580757575807575758075757580757575800000000037373780757575807575
      7580757575807575758075757580373737800000000000000000000000000000
      00002D2D2D680000000000000000000000000000000000000000020202062828
      285C111111280000000000000000000000000000000000000000181818405656
      56807B7B7B80767676804C4C4C7C3030307A1616163900000002000000000000
      0000000000000000000000000000000000000000000000000000000000001111
      11282828285C0202020600000000000000000000000000000000000000002D2D
      2D68000000000000000000000000000000000000000037373780757575807575
      7580757575807575758075757580757575800000000037373780757575807575
      7580757575807575758075757580373737800000000000000000000000000000
      00003737378000000000000000000000000000000000020202062B2B2B622525
      2556000000020000000000000000000000000000000000000000181818405656
      56807B7B7B807B7B7B807B7B7B806F6F6F803F3F3F7A2E2E2E710D0D0D240000
      0000000000000000000000000000000000000000000000000000000000000000
      0002252525562B2B2B6202020206000000000000000000000000000000003737
      3780000000000000000000000000000000000000000037373780757575807575
      758075757580757575807575758075757580151515182828285C3E3E3E607575
      75807575758075757580484848642F2F2F6C0000000000000000000000000000
      000037373780000000000000000000000000020202062B2B2B62252525560000
      0002000000000000000000000000000000000000000000000000181818405656
      56807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B80656565803535357A2727
      2760060606120000000000000000000000000000000000000000000000000000
      000000000002252525562B2B2B62020202060000000000000000000000003737
      3780000000000000000000000000000000000000000037373780757575807575
      758075757580757575807575758075757580404040460B0B0B1A2828285C3737
      378037373780373737802B2B2B620E0E0E220000000000000000000000000000
      0000373737800000000000000000020202062B2B2B6225252556000000020000
      0000000000000000000000000000000000000000000000000000181818405656
      56807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B807A7A7A805656
      567E3131317B1D1D1D4800000000000000000000000000000000000000000000
      00000000000000000002252525562B2B2B620202020600000000000000003737
      3780000000000000000000000000000000000000000037373780757575807575
      7580757575807575758075757580757575807474747E40404046151515180000
      0000000000000000000000000000000000000000000000000000000000000000
      00003737378000000000000000022A2A2A602525255600000002000000000000
      0000000000000000000000000000000000000000000000000000181818405656
      56807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B807B7B
      7B80747474803C3C3C790E0E0E26000000000000000000000000000000000000
      0000000000000000000000000002252525562B2B2B6202020206000000003737
      3780000000000000000000000000000000000000000037373780757575807575
      7580757575807575758075757580757575807575758075757580757575807575
      7580757575807575758037373780000000000000000000000000000000000000
      00003737378000000000000000001F1F1F482B2B2B6202020206000000000000
      0000000000000000000000000000000000000000000000000000181818405656
      56807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B807B7B
      7B806E6E6E80373737780B0B0B1E000000000000000000000000000000000000
      00000000000000000000020202062B2B2B622525255600000002000000003737
      3780000000000000000000000000000000000000000037373780757575807575
      7580757575807575758075757580757575807575758075757580757575807575
      7580757575807575758037373780000000000000000000000000000000000000
      0000373737800000000000000000000000001F1F1F482B2B2B62020202060000
      0000000000000000000000000000000000000000000000000000181818405656
      56807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B807B7B7B80767676804B4B
      4B7C3030307A1414143500000000000000000000000000000000000000000000
      000000000000020202062B2B2B62252525560000000200000000000000003737
      3780000000000000000000000000000000000000000037373780757575807575
      7580757575807575758075757580757575807575758075757580757575807575
      758075757580626262803E3E3E7C000000000000000000000000000000000000
      000037373780000000000000000000000000000000001F1F1F482B2B2B620202
      0206000000000000000000000000000000000000000000000000181818405656
      56807B7B7B807B7B7B807B7B7B807B7B7B807A7A7A805959597E3232327C2020
      204F030303080000000000000000000000000000000000000000000000000000
      0000020202062B2B2B6225252556000000020000000000000000000000003737
      3780000000000000000000000000000000000000000037373780757575807575
      75807575758075757580757575805A5A5A803737378037373780373737803737
      3780373737803F3F3F782525253B000000000000000000000000000000000000
      00003737378000000000000000000000000000000000000000001F1F1F482B2B
      2B62020202060000000000000000000000000000000000000000181818405656
      56807B7B7B807B7B7B807B7B7B80676767803737377A29292964080808160000
      0000000000000000000000000000000000000000000000000000000000000202
      02062B2B2B622525255600000002000000000000000000000000000000003737
      378000000000000000000000000000000000000000003F3F3F7A666666807575
      758075757580757575805A5A5A803E3E3E7C0F0F0F1700000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000262626580000000000000000000000000000000000000000000000001F1F
      1F481212122A0000000000000000000000000000000000000000181818405656
      56807B7B7B80707070804141417A2E2E2E730F0F0F2800000000000000000000
      0000000000000000000000000000000000000000000000000000000000001212
      122A242424520000000200000000000000000000000000000000000000002626
      26580000000000000000000000000000000000000000232323383E3E3E7D3737
      378037373780373737803F3F3F7A0F0F0F170000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000000000000000000000000B0B0B1E3939
      39784E4E4E7C3131317A1818183E010101040000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000001313
      13341616163C0404040C00000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000424D3E000000000000003E000000
      2800000040000000400000000100010000000000000200000000000000000000
      000000000000000000000000FFFFFF0000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000FFFFFFFFFFFFFFFFF001FFFFFFFFFFFF
      F3F9FFFFFFFFC003F7FDFC63C63FC003F7FDF8C7E31FC003F73DF18FF18FE003
      FF1DE31FF8C7E007C00DC63FFC63F00FC00DC21FF843FFFFFF1DE10FF087F81F
      F73DF087E10FF81FF7FDF843C21FF81FF7FDFC63C63FF81FF3F9FFFFFFFFF81F
      F001FFFFFFFFF81FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00FF00FFFFF
      E187E187E007FFF3EDB7C7E3C7E3FFE3EDB78E718E71E007EDB79E799E79C00F
      EDB79E799E79C78FEDB79E3D9E798FCFEDB79F1D9E799FCFEDB799999FF99FCF
      EDB798199E799FCFEDB78C318E71CF8FEDB7C7E3C7E3C70FE187E007E007E01F
      FFFFF00FF00FF87FFFFFFFFFFFFFFFFFFF80FFFFFFFFFFFFFF80FFFFE3FFFFFF
      8080FFFFC0FFFFFF8080F7C7C03FE3EF8080F787C01FE1EF8000F70FC007F0EF
      8000F61FC003F86F801FF43FC001FC2F8001F63FC001FC2F8001F71FC003F86F
      8001F78FC007F0EF8001F7C7C01FE1EF807FF7E7C07FE3EF80FFFFFFC0FFFFFF
      FFFFFFFFE3FFFFFFFFFFFFFFFFFFFFFF00000000000000000000000000000000
      000000000000}
  end
  object OpenDialog1: TOpenDialog
    Left = 144
    Top = 40
  end
end
