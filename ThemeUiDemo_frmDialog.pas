{**********************************************************}
{                                                          }
{     ThemeUi                                              }
{                                                          }
{     Copyright (c) 2026 iznoguuud                         }
{     Licensed under the MIT License: see LICENSE.txt      }
{     https://github.com/iznoguuud/ThemeUi                 }
{                                                          }
{**********************************************************}

unit ThemeUiDemo_frmDialog;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, StdCtrls, ThemeUi;

type
  TfrmDialog = class(TForm)
    gbServer: TGroupBox;
    lblName: TLabel;
    lblKind: TLabel;
    lblNote: TLabel;
    edtName: TEdit;
    cbKind: TComboBox;
    chkHost: TCheckBox;
    btnOK: TButton;
    btnCancel: TButton;
    procedure FormCreate(Sender: TObject);
  private
    procedure HelpClick(Sender: TObject);
  end;

var
  frmDialog: TfrmDialog;

implementation

{$R *.dfm}

// a dialog can have buttons on its caption too
procedure TfrmDialog.FormCreate(Sender: TObject);
begin
  with TThemeUiCaptionButton.Create(Self) do
  begin
    Caption := 'Help';
    Glyph := WideChar($E897);
    OnClick := HelpClick;
  end;
end;

procedure TfrmDialog.HelpClick(Sender: TObject);
begin
  ShowMessage('A button on the caption of the dialog.');
end;

end.
