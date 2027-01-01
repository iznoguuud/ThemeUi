{**********************************************************}
{                                                          }
{     ThemeUi                                              }
{                                                          }
{     Copyright (c) 2026 iznoguuud                         }
{     Licensed under the MIT License: see LICENSE.txt      }
{     https://github.com/iznoguuud/ThemeUi                 }
{                                                          }
{**********************************************************}

unit ThemeUiDemo_fraControls;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ImgList, StdCtrls, ExtCtrls, ComCtrls, Buttons, Grids,
  CheckLst;

type
  // One that takes the colours of the theme itself, although its class is excluded: with a Tag of 1
  TRichEdit = class(ComCtrls.TRichEdit)
  private
    procedure WMSysColorChange(var Message: TMessage); message WM_SYSCOLORCHANGE;
  end;

  // one control of each kind: the page Disabled has them twice
  TfraControls = class(TFrame)
    ListBox1: TListBox;
    CheckListBox1: TCheckListBox;
    TreeView1: TTreeView;
    ListView1: TListView;
    ListView2: TListView;
    StringGrid1: TStringGrid;
    Memo1: TMemo;
    RichEdit1: TRichEdit;
    Edit1: TEdit;
    Edit2: TEdit;
    ComboBox1: TComboBox;
    ComboBox2: TComboBox;
    DateTimePicker1: TDateTimePicker;
    ComboBox3: TComboBox;
    TrackBar1: TTrackBar;
    ProgressBar1: TProgressBar;
    Button1: TButton;
    BitBtn1: TBitBtn;
    SpeedButton1: TSpeedButton;
    CheckBox1: TCheckBox;
    RadioButton1: TRadioButton;
    Label1: TLabel;
    StaticText1: TStaticText;
    procedure ComboBox3DrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
  public
    procedure Fill(Images: TCustomImageList; Disabled: Boolean);
  end;

implementation

{$R *.dfm}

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

{ TfraControls }

// what is not in the form file: the contents that need Images, and a chosen row in each list
procedure TfraControls.Fill(Images: TCustomImageList; Disabled: Boolean);

  procedure FillView(View: TListView);
  var
    I: Integer;
  begin
    View.SmallImages := Images;
    View.LargeImages := Images;
    for I := 1 to 3 do
      with View.Items.Add do
      begin
        Caption := Format('Entry %d', [I]);
        ImageIndex := I;
        SubItems.Add(IntToStr(100 * I));
        Checked := I = 1;
      end;
    View.Items[1].Selected := True;
  end;

var
  Node: TTreeNode;
  I: Integer;
begin
  TreeView1.Images := Images;
  Node := TreeView1.Items.Add(nil, 'Tree view');
  for I := 1 to 2 do
    with TreeView1.Items.AddChild(Node, Format('Item %d', [I])) do
    begin
      ImageIndex := I;
      SelectedIndex := I;
    end;
  Node.Expand(False);
  TreeView1.Selected := TreeView1.Items[1];
  FillView(ListView1);
  FillView(ListView2);
  for I := 0 to StringGrid1.ColCount * StringGrid1.RowCount - 1 do
    StringGrid1.Cells[I mod StringGrid1.ColCount, I div StringGrid1.ColCount] := Format('Cell %d', [I + 1]);
  ListBox1.ItemIndex := 1;
  CheckListBox1.Checked[0] := True;
  CheckListBox1.ItemIndex := 1;
  if Disabled then
    for I := 0 to ControlCount - 1 do Controls[I].Enabled := False;
end;

// drawn by the program
procedure TfraControls.ComboBox3DrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
begin
  with TComboBox(Control) do
  begin
    Canvas.FillRect(Rect);
    Canvas.TextOut(Rect.Left + 2, Rect.Top + 1, Items[Index]);
  end;
end;

end.
