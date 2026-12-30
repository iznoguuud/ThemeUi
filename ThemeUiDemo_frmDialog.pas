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
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls;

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
  end;

var
  frmDialog: TfrmDialog;

implementation

{$R *.dfm}

end.
