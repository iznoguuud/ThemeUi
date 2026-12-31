{**********************************************************}
{                                                          }
{     ThemeUi                                              }
{                                                          }
{     Copyright (c) 2026 iznoguuud                         }
{     Licensed under the MIT License: see LICENSE.txt      }
{     https://github.com/iznoguuud/ThemeUi                 }
{                                                          }
{**********************************************************}

unit ThemeUiDemo_frmMain;

interface

uses
  Windows, Messages, SysUtils, {$IFDEF UNICODE} UITypes, {$ENDIF} Classes, Graphics, Controls, Forms, Dialogs,
  Menus, ImgList, StdCtrls, ExtCtrls, ComCtrls, ToolWin, Buttons, Grids, CheckLst, ShellAPI, ThemeUi;

type
  // One that takes the colours of the theme itself, although its class is excluded: with a Tag of 1
  TRichEdit = class(ComCtrls.TRichEdit)
  private
    procedure WMSysColorChange(var Message: TMessage); message WM_SYSCOLORCHANGE;
  end;

  TfrmMain = class(TForm)
    ToolBar1: TToolBar;
    tbOpen: TToolButton;
    ToolButton1: TToolButton;
    tbPrevious: TToolButton;
    tbPlay: TToolButton;
    tbPause: TToolButton;
    tbNext: TToolButton;
    ToolButton2: TToolButton;
    tbFind: TToolButton;
    tbDriver: TToolButton;
    tbHelp: TToolButton;
    ToolButton3: TToolButton;
    cbTheme: TComboBox;
    ToolButton4: TToolButton;
    chkTint: TCheckBox;
    chkMessages: TCheckBox;
    chkBorder: TCheckBox;
    pnlBody: TPanel;
    Splitter1: TSplitter;
    pnlTree: TPanel;
    TreeView1: TTreeView;
    pgcPages: TPageControl;
    tsControls: TTabSheet;
    gbButtons: TGroupBox;
    SpeedButton1: TSpeedButton;
    SpeedButton2: TSpeedButton;
    btnDefault: TButton;
    btnPlain: TButton;
    btnOff: TButton;
    btnDialog: TButton;
    btnMessage: TButton;
    btnFile: TButton;
    BitBtn1: TBitBtn;
    gbChoices: TGroupBox;
    CheckBox1: TCheckBox;
    CheckBox2: TCheckBox;
    CheckBox3: TCheckBox;
    CheckBox4: TCheckBox;
    CheckBox5: TCheckBox;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    RadioButton3: TRadioButton;
    gbFields: TGroupBox;
    lblEdit1: TLabel;
    Edit1: TEdit;
    lblEdit2: TLabel;
    Edit2: TEdit;
    lblEdit3: TLabel;
    Edit3: TEdit;
    lblEdit4: TLabel;
    Edit4: TEdit;
    lblComboBox1: TLabel;
    ComboBox1: TComboBox;
    lblComboBox2: TLabel;
    ComboBox2: TComboBox;
    lblEdit5: TLabel;
    Edit5: TEdit;
    UpDown1: TUpDown;
    lblDateTimePicker1: TLabel;
    DateTimePicker1: TDateTimePicker;
    RadioGroup1: TRadioGroup;
    gbValues: TGroupBox;
    lblProgress: TLabel;
    ProgressBar1: TProgressBar;
    lblSlider: TLabel;
    TrackBar1: TTrackBar;
    lblScroll: TLabel;
    ScrollBar1: TScrollBar;
    lblNote: TLabel;
    lblOff: TLabel;
    Bevel1: TBevel;
    pnlRaised: TPanel;
    pnlLowered: TPanel;
    pnlFrame: TPanel;
    tsLists: TTabSheet;
    lblListBox: TLabel;
    ListBox1: TListBox;
    lblCheckList: TLabel;
    CheckListBox1: TCheckListBox;
    lblListOff: TLabel;
    ListBox2: TListBox;
    lblListView: TLabel;
    ListView1: TListView;
    lblGrid: TLabel;
    StringGrid1: TStringGrid;
    tsText: TTabSheet;
    lblMemo: TLabel;
    Memo1: TMemo;
    lblLight: TLabel;
    RichEdit1: TRichEdit;
    lblAdapts: TLabel;
    RichEdit2: TRichEdit;
    StatusBar1: TStatusBar;
    MainMenu1: TMainMenu;
    miFile: TMenuItem;
    miOpen: TMenuItem;
    miRecent: TMenuItem;
    miRecent1: TMenuItem;
    miRecent2: TMenuItem;
    N1: TMenuItem;
    miRecentClear: TMenuItem;
    miSave: TMenuItem;
    N2: TMenuItem;
    miExit: TMenuItem;
    miView: TMenuItem;
    miToolBar: TMenuItem;
    miStatusBar: TMenuItem;
    N3: TMenuItem;
    miSmall: TMenuItem;
    miMedium: TMenuItem;
    miLarge: TMenuItem;
    N4: TMenuItem;
    miPlaying: TMenuItem;
    miHelp: TMenuItem;
    miContents: TMenuItem;
    miAbout: TMenuItem;
    pmRecent: TPopupMenu;
    miPop1: TMenuItem;
    miPop2: TMenuItem;
    N5: TMenuItem;
    miPopFind: TMenuItem;
    ImageList1: TImageList;
    ImageListDisabled: TImageList;
    OpenDialog1: TOpenDialog;
    N6: TMenuItem;
    miThemes: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure cbThemeChange(Sender: TObject);
    procedure miThemesClick(Sender: TObject);
    procedure chkMessagesClick(Sender: TObject);
    procedure chkBorderClick(Sender: TObject);
    procedure btnDialogClick(Sender: TObject);
    procedure btnMessageClick(Sender: TObject);
    procedure btnFileClick(Sender: TObject);
    procedure miExitClick(Sender: TObject);
    procedure miAboutClick(Sender: TObject);
  end;

var
  frmMain: TfrmMain;

const
  // Of the command line
  ThemeParam = 'theme=';
  TintParam = 'tint=';
  MessagesParam = 'messages=';
  BorderParam = 'border=';

// The value of the command line's parameter Name, '' without it
function ParamOf(const Name: string): string;
// ... False: it is 0
function IsOn(const Name: string): Boolean;

implementation

uses
  ThemeUiDemo_frmDialog;

{$R *.dfm}

function ParamOf(const Name: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to ParamCount do
    if SameText(Copy(ParamStr(I), 1, Length(Name)), Name) then Result := Copy(ParamStr(I), Length(Name) + 1, MaxInt);
end;

function IsOn(const Name: string): Boolean;
begin
  Result := ParamOf(Name) <> '0';
end;

{ TRichEdit }

// The system colours are the theme's now. A text in clWindowText would be black: the control asks Windows itself
procedure TRichEdit.WMSysColorChange(var Message: TMessage);
begin
  inherited;
  if Tag <> 1 then Exit;
  Perform(CM_COLORCHANGED, 0, 0);
  SelectAll;
  SelAttributes.Color := ColorToRGB(clWindowText);
  SelLength := 0;
  Message.Result := 1;
end;

{ TfrmMain }

// The lists' contents; all else is in the form file
procedure TfrmMain.FormCreate(Sender: TObject);
const
  Images: array[0..4] of Integer = (0, 2, 7, 11, 6);
  Heads: array[0..3] of string = ('Name', 'Lap', 'Time', 'Note');
var
  Node: TTreeNode;
  I, J: Integer;
begin
  ThemeUi_FillMenu(miThemes);
  ThemeUi_GetThemes(cbTheme.Items);
  cbTheme.ItemIndex := cbTheme.Items.IndexOf(Painter.Theme);
  chkTint.OnClick := nil;       // it is set, not clicked
  chkTint.Checked := IsOn(TintParam);
  chkTint.OnClick := cbThemeChange;
  chkMessages.Checked := IsOn(MessagesParam);
  chkMessages.Enabled := Painter.OwnControls;   // System leaves the boxes as they are
  chkBorder.Checked := IsOn(BorderParam);
  chkBorder.Enabled := Painter.OwnControls;     // ... and the border
  StatusBar1.Panels[2].Text := 'Theme: ' + Painter.Theme;
  for I := 1 to 4 do
  begin
    Node := TreeView1.Items.Add(nil, Format('Group %d', [I]));
    for J := 1 to 4 do
      with TreeView1.Items.AddChild(Node, Format('Item %d.%d', [I, J])) do
      begin
        ImageIndex := Images[J];
        SelectedIndex := Images[J];
      end;
    if I < 3 then Node.Expand(False);
  end;
  TreeView1.Selected := TreeView1.Items[2];
  for I := 0 to 8 do
    with ListView1.Items.Add do
    begin
      Caption := Format('Entry %d', [I + 1]);
      ImageIndex := Images[I mod 5];
      SubItems.Add('A kind of thing');
      SubItems.Add(IntToStr(100 * I + 7));
      Checked := Odd(I);
    end;
  ListView1.Items[1].Selected := True;
  ListBox1.ItemIndex := 1;
  CheckListBox1.Checked[0] := True;
  CheckListBox1.ItemIndex := 2;
  for I := 0 to High(Heads) do StringGrid1.Cells[I, 0] := Heads[I];
  for I := 1 to StringGrid1.RowCount - 1 do
  begin
    StringGrid1.Cells[0, I] := Format('Driver %d', [I]);
    StringGrid1.Cells[1, I] := IntToStr(I);
    StringGrid1.Cells[2, I] := Format('1:2%d.50', [I mod 10]);
  end;
end;

// A theme and its options are chosen before the first form is made: the demo starts anew
procedure TfrmMain.cbThemeChange(Sender: TObject);
const
  Values: array[Boolean] of string = ('0', '1');
begin
  ShellExecute(0, nil, PChar(ParamStr(0)), PChar('"' + ThemeParam + cbTheme.Text + '" ' + TintParam +
    Values[chkTint.Checked] + ' ' + MessagesParam + Values[chkMessages.Checked] + ' ' +
    BorderParam + Values[chkBorder.Checked]), nil, SW_SHOWNORMAL);
  Close;
end;

// of the items ThemeUi_FillMenu made; a check box that changes does the rest
procedure TfrmMain.miThemesClick(Sender: TObject);
var
  Item: TMenuItem;
begin
  Item := TMenuItem(Sender);
  case TThemeChoice(Item.Tag) of
    tcTheme:
      begin
        cbTheme.ItemIndex := cbTheme.Items.IndexOf(StripHotkey(Item.Caption));
        cbThemeChange(Sender);
      end;
    tcTint: chkTint.Checked := Item.Checked;
    tcMessages: chkMessages.Checked := Item.Checked;
    tcBorder: chkBorder.Checked := Item.Checked;
  end;
end;

procedure TfrmMain.chkMessagesClick(Sender: TObject);
begin
  ThemeUi_SetMessageDialogs(chkMessages.Checked);
end;

procedure TfrmMain.chkBorderClick(Sender: TObject);
begin
  ThemeUi_SetBorder(chkBorder.Checked);
end;

procedure TfrmMain.btnDialogClick(Sender: TObject);
begin
  frmDialog.ShowModal;
end;

procedure TfrmMain.btnMessageClick(Sender: TObject);
begin
  MessageDlg('A message of the VCL (MessageDlg).', mtConfirmation, [mbYes, mbNo, mbCancel], 0);
end;

procedure TfrmMain.btnFileClick(Sender: TObject);
begin
  OpenDialog1.Execute;
end;

procedure TfrmMain.miExitClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmMain.miAboutClick(Sender: TObject);
begin
  Application.MessageBox('The themes of ThemeUi on the usual controls of the VCL.'#13#10 +
    'This box is one of Application.MessageBox.', 'About ThemeUi Demo', MB_OK or MB_ICONINFORMATION);
end;

end.
