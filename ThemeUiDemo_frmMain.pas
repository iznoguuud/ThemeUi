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
  Menus, ImgList, StdCtrls, ExtCtrls, ComCtrls, ToolWin, Buttons, Grids, CheckLst, ThemeUi,
  ThemeUiDemo_fraControls;

type
  TRichEdit = ThemeUiDemo_fraControls.TRichEdit;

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
    tsDisabled: TTabSheet;
    lblEnabled: TLabel;
    lblDisabled: TLabel;
    fraEnabled: TfraControls;
    fraDisabled: TfraControls;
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
    pmThemes: TPopupMenu;
    procedure FormCreate(Sender: TObject);
    procedure cbThemeChange(Sender: TObject);
    procedure chkTintClick(Sender: TObject);
    procedure chkMessagesClick(Sender: TObject);
    procedure chkBorderClick(Sender: TObject);
    procedure btnDialogClick(Sender: TObject);
    procedure btnMessageClick(Sender: TObject);
    procedure btnFileClick(Sender: TObject);
    procedure miExitClick(Sender: TObject);
    procedure miAboutClick(Sender: TObject);
  private
    procedure AddCaptionButtons;
    procedure ShowTint(Value: Boolean);
    procedure StartAgain;
    procedure ApplyTheme(const Theme: string; Options: TThemeOptions; RequiresRestart: Boolean);
  end;

var
  frmMain: TfrmMain;

// False: the command line's parameter Name is 0
function IsOn(const Name: string): Boolean;

implementation

uses
  ThemeUiDemo_frmDialog;

{$R *.dfm}


function IsOn(const Name: string): Boolean;
begin
  Result := ThemeUi_Param(Name) <> '0';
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
  ThemeUi_FillMenu(pmThemes.Items, ApplyTheme);
  AddCaptionButtons;
  ThemeUi_GetThemes(cbTheme.Items);
  cbTheme.ItemIndex := cbTheme.Items.IndexOf(Painter.Theme);
  ShowTint(IsOn('tint'));
  chkMessages.Checked := IsOn('messages');
  chkMessages.Enabled := Painter.OwnControls;   // System leaves the boxes as they are
  chkBorder.Checked := IsOn('border');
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
  fraEnabled.Fill(ImageList1, False);
  fraDisabled.Fill(ImageList1, True);
end;

// On the title bar, from the right: two signs, a text and a box with the theme in use, which drops the menu of all
procedure TfrmMain.AddCaptionButtons;

  function Add(const Text: string; OnClick: TNotifyEvent): TThemeUiCaptionButton;
  begin
    Result := TThemeUiCaptionButton.Create(Self);
    Result.Caption := Text;
    Result.OnClick := OnClick;
  end;

begin
  Add('About', miAboutClick).Glyph := WideChar($E897);
  Add('Dialog', btnDialogClick).Glyph := WideChar($E713);
  Add('Message', btnMessageClick);
  with Add(Painter.Theme, nil) do
  begin
    Menu := pmThemes;
    DropArrow := True;
    MinWidth := 7;
  end;
end;

// the check box is set, not clicked
procedure TfrmMain.ShowTint(Value: Boolean);
begin
  chkTint.OnClick := nil;
  chkTint.Checked := Value;
  chkTint.OnClick := chkTintClick;
end;

// the theme and the tint are chosen before the first form is made: without a new start the tool bar shows those in use
procedure TfrmMain.StartAgain;
var
  Options: TThemeOptions;
begin
  Options := [];
  if chkTint.Checked then Include(Options, toTinted);
  if chkMessages.Checked then Include(Options, toMessageDialogs);
  if chkBorder.Checked then Include(Options, toBorder);
  if ThemeUi_SetTheme(cbTheme.Text, Options) then Exit;
  cbTheme.ItemIndex := cbTheme.Items.IndexOf(Painter.Theme);
  ShowTint(IsOn('tint'));
end;

procedure TfrmMain.cbThemeChange(Sender: TObject);
begin
  if cbTheme.Text <> Painter.Theme then StartAgain;
end;

procedure TfrmMain.chkTintClick(Sender: TObject);
begin
  StartAgain;
end;

// chosen in the menu ThemeUi_FillMenu made: the tool bar shows the same
procedure TfrmMain.ApplyTheme(const Theme: string; Options: TThemeOptions; RequiresRestart: Boolean);
begin
  cbTheme.ItemIndex := cbTheme.Items.IndexOf(Theme);
  ShowTint(toTinted in Options);
  chkMessages.Checked := toMessageDialogs in Options;
  chkBorder.Checked := toBorder in Options;
  if RequiresRestart then StartAgain;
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
