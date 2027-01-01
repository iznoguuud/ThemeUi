object frmDialog: TfrmDialog
  Left = 320
  Top = 220
  BorderStyle = bsDialog
  Caption = 'A dialog'
  ClientHeight = 232
  ClientWidth = 380
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poMainFormCenter
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object gbServer: TGroupBox
    Left = 12
    Top = 12
    Width = 356
    Height = 170
    Caption = 'Server'
    TabOrder = 0
    object lblName: TLabel
      Left = 16
      Top = 28
      Height = 13
      Caption = 'Name'
    end
    object lblKind: TLabel
      Left = 16
      Top = 58
      Height = 13
      Caption = 'Kind'
    end
    object lblNote: TLabel
      Left = 100
      Top = 112
      Width = 240
      Height = 39
      AutoSize = False
      Caption = 'A dialog has its caption in large letters on its own ground, as those of Visual Studio.'
      WordWrap = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGrayText
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
    end
    object edtName: TEdit
      Left = 100
      Top = 24
      Width = 240
      Height = 21
      TabOrder = 0
      Text = 'My server'
    end
    object cbKind: TComboBox
      Left = 100
      Top = 54
      Width = 240
      Height = 21
      Style = csDropDownList
      ItemHeight = 13
      ItemIndex = 0
      TabOrder = 1
      Text = 'This computer'
      Items.Strings = (
        'This computer'
        'Another one')
    end
    object chkHost: TCheckBox
      Left = 100
      Top = 86
      Width = 240
      Height = 17
      Caption = 'Host mode'
      Checked = True
      State = cbChecked
      TabOrder = 2
    end
  end
  object btnOK: TButton
    Left = 204
    Top = 194
    Width = 78
    Height = 25
    Caption = 'OK'
    Default = True
    ModalResult = 1
    TabOrder = 1
  end
  object btnCancel: TButton
    Left = 290
    Top = 194
    Width = 78
    Height = 25
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 2
  end
end
