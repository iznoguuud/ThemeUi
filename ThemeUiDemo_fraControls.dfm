object fraControls: TfraControls
  Left = 0
  Top = 0
  Width = 363
  Height = 521
  TabOrder = 0
  object SpeedButton1: TSpeedButton
    Left = 242
    Top = 462
    Width = 108
    Height = 25
    Caption = 'SpeedButton'
  end
  object Label1: TLabel
    Left = 186
    Top = 498
    Width = 26
    Height = 13
    Caption = 'Label'
  end
  object ListBox1: TListBox
    Left = 12
    Top = 0
    Width = 164
    Height = 84
    ItemHeight = 13
    Items.Strings = (
      'List box'
      'South City'
      'Fern Bay'
      'Autocross'
      'Kyoto Ring'
      'Westhill'
      'Aston'
      'Rockingham')
    TabOrder = 0
  end
  object CheckListBox1: TCheckListBox
    Left = 186
    Top = 0
    Width = 164
    Height = 84
    ItemHeight = 15
    Items.Strings = (
      'Check list'
      'Two'
      'Three')
    TabOrder = 1
  end
  object TreeView1: TTreeView
    Left = 12
    Top = 92
    Width = 164
    Height = 84
    HideSelection = False
    ReadOnly = True
    Indent = 19
    TabOrder = 2
  end
  object ListView1: TListView
    Left = 186
    Top = 92
    Width = 164
    Height = 84
    Checkboxes = True
    Columns = <
      item
        Caption = 'List view'
        Width = 90
      end
      item
        Alignment = taRightJustify
        Caption = 'Size'
      end>
    HideSelection = False
    ReadOnly = True
    RowSelect = True
    TabOrder = 3
    ViewStyle = vsReport
  end
  object ListView2: TListView
    Left = 12
    Top = 184
    Width = 164
    Height = 84
    Columns = <>
    HideSelection = False
    ReadOnly = True
    TabOrder = 4
  end
  object StringGrid1: TStringGrid
    Left = 186
    Top = 184
    Width = 164
    Height = 84
    ColCount = 3
    DefaultColWidth = 52
    DefaultRowHeight = 19
    FixedCols = 0
    RowCount = 4
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine]
    ScrollBars = ssNone
    TabOrder = 5
  end
  object Memo1: TMemo
    Left = 12
    Top = 276
    Width = 164
    Height = 60
    Lines.Strings = (
      'A memo'
      'with a scroll bar'
      'and some'
      'lines of text'
      'in it')
    ScrollBars = ssVertical
    TabOrder = 6
  end
  object RichEdit1: TRichEdit
    Tag = 1
    Left = 186
    Top = 276
    Width = 164
    Height = 60
    Lines.Strings = (
      'A rich edit that takes'
      'the theme'#39's colours')
    TabOrder = 7
  end
  object Edit1: TEdit
    Left = 12
    Top = 344
    Width = 164
    Height = 21
    TabOrder = 8
    Text = 'An edit field'
  end
  object Edit2: TEdit
    Left = 186
    Top = 344
    Width = 164
    Height = 21
    Color = clBtnFace
    ReadOnly = True
    TabOrder = 9
    Text = 'Read-only'
  end
  object ComboBox1: TComboBox
    Left = 12
    Top = 372
    Width = 164
    Height = 21
    Style = csDropDownList
    ItemHeight = 13
    ItemIndex = 0
    TabOrder = 10
    Text = 'A list'
    Items.Strings = (
      'A list'
      'Second item')
  end
  object ComboBox2: TComboBox
    Left = 186
    Top = 372
    Width = 164
    Height = 21
    ItemHeight = 13
    TabOrder = 11
    Text = 'A list with text'
    Items.Strings = (
      'A list with text'
      'Second item')
  end
  object DateTimePicker1: TDateTimePicker
    Left = 12
    Top = 400
    Width = 164
    Height = 21
    Date = 46386.000000000000000000
    Time = 46386.000000000000000000
    TabOrder = 12
  end
  object ComboBox3: TComboBox
    Left = 186
    Top = 400
    Width = 164
    Height = 22
    Style = csOwnerDrawFixed
    ItemHeight = 16
    ItemIndex = 0
    TabOrder = 13
    Text = 'Drawn by the program'
    OnDrawItem = ComboBox3DrawItem
    Items.Strings = (
      'Drawn by the program'
      'Second item')
  end
  object TrackBar1: TTrackBar
    Left = 12
    Top = 430
    Width = 164
    Height = 26
    Position = 4
    TabOrder = 14
    TickStyle = tsNone
  end
  object ProgressBar1: TProgressBar
    Left = 186
    Top = 434
    Width = 164
    Height = 16
    Position = 60
    TabOrder = 15
  end
  object Button1: TButton
    Left = 12
    Top = 462
    Width = 108
    Height = 25
    Caption = 'Button'
    TabOrder = 16
  end
  object BitBtn1: TBitBtn
    Left = 127
    Top = 462
    Width = 108
    Height = 25
    Caption = 'BitBtn'
    TabOrder = 17
  end
  object CheckBox1: TCheckBox
    Left = 12
    Top = 496
    Width = 82
    Height = 17
    Caption = 'Check box'
    Checked = True
    State = cbChecked
    TabOrder = 18
  end
  object RadioButton1: TRadioButton
    Left = 98
    Top = 496
    Width = 82
    Height = 17
    Caption = 'Radio'
    Checked = True
    TabOrder = 19
    TabStop = True
  end
  object StaticText1: TStaticText
    Left = 270
    Top = 498
    Width = 54
    Height = 17
    Caption = 'Static text'
    TabOrder = 20
  end
end
