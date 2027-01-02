{**********************************************************}
{                                                          }
{     ThemeUi                                              }
{                                                          }
{     Copyright (c) 2026 iznoguuud                         }
{     Licensed under the MIT License: see LICENSE.txt      }
{     https://github.com/iznoguuud/ThemeUi                 }
{                                                          }
{**********************************************************}

program ThemeUiDemo;

// The usual controls of the VCL in the themes of ThemeUi:
//   ThemeUiDemo.exe [theme=<name>] [tint=0] [messages=0] [border=0] [share=0]
// Without a theme Dark; tint: ThemeUi_SetTint, messages: ThemeUi_SetMessageDialogs, border: ThemeUi_SetBorder,
// share: ThemeUi_ShareTheme (share=0: the demo keeps its theme when another program changes its own).
// The themes of the folder Themes beside it are there too.

uses
  Dialogs,
  Forms,
  SysUtils,
  ComCtrls,
  ThemeUi in 'ThemeUi.pas',
  ThemeUiDemo_frmMain in 'ThemeUiDemo_frmMain.pas' {frmMain},
  ThemeUiDemo_fraControls in 'ThemeUiDemo_fraControls.pas' {fraControls: TFrame},
  ThemeUiDemo_frmDialog in 'ThemeUiDemo_frmDialog.pas' {frmDialog};

{$R *.res}

var
  Problems: string;

begin
  Application.Initialize;
  Application.Title := 'ThemeUi Demo';
  Problems := ThemeUi_AddThemes(ExtractFilePath(ParamStr(0)) + 'Themes');
  ThemeUi_SetTint(IsOn('tint'));
  ThemeUi_SetMessageDialogs(IsOn('messages'));
  ThemeUi_SetBorder(IsOn('border'));
  if not ThemeUi_UseTheme(ThemeUi_Param('theme')) then ThemeUi_UseTheme('Dark');
  // a rich edit has colours of its own in its text
  ThemeUi_Exclude([ComCtrls.TRichEdit]);
  Application.CreateForm(TfrmMain, frmMain);
  Application.CreateForm(TfrmDialog, frmDialog);
  if Problems <> '' then ShowMessage('Themes left out:' + sLineBreak + Problems);
  Application.Run;
end.
