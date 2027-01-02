# ThemeUi

**The themes of Visual Studio 2026 for Delphi's VCL: one unit, named once in the `.dpr`, with no change to your forms.**

`ThemeUi.pas` draws the menus, tool bars, lists, frames, buttons, tabs, status bars and dialogs of a whole program in one of 14 themes: seven light and six dark ones, and a flat look in Windows' own colours. [Your own](#your-own-themes) take two colours. As long as you choose none, it does nothing at all. It works with Delphi 7 and with RAD Studio (Win32 and Win64), and needs no other unit, component or DLL.

**Switches on the fly**: [another theme](#another-theme-in-a-running-program) comes at once in the running program, without a new start, and [all running programs with ThemeUi](#one-theme-for-all-programs) change with it.

**Extremely optimized, fast and flicker free**: [how](#fast-and-flicker-free).

![The demo in the theme Dark](.screenshots/dark.png)

## Quick start

1. Copy `ThemeUi.pas` into your project.
2. Name it in the `.dpr`, before the units of your forms, and choose a theme before the first form is made:

```pascal
program MyProgram;

uses
  Forms,
  ThemeUi in 'ThemeUi.pas',
  MainForm in 'MainForm.pas' {frmMain};

{$R *.res}

begin
  Application.Initialize;
  ThemeUi_UseTheme('Moonlight Glow');
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
```

That is all: every form of the program has the theme, and so have the VCL's own forms and the controls your program makes later. The same call [changes the theme while the program runs](#another-theme-in-a-running-program).

Without a call of `ThemeUi_UseTheme` nothing is hooked, drawn or changed: the program is as without the unit, but for the [buttons](#buttons-on-the-title-bar) you put on a title bar yourself. So a setting that switches the themes off only has to leave out the call.

A theme needs a manifest for Windows' common controls 6 (*Enable runtime themes* in RAD Studio's project options).

## The themes

| Kind | Themes |
|---|---|
| A flat look in Windows' own colours, with square corners | System |
| Light | Light, Cool Breeze, Icy Mint, Sunny Day, Mango Paradise, Silky Pink, Bubblegum |
| Dark | Dark, Cool Slate, Juicy Plum, Moonlight Glow, Mystical Forest, Spicy Red |

`ThemeUi_GetThemes(ComboBox1.Items)` fills a list with the names, `Painter.Theme` is the one in use (`Painter` is `nil` without one).

![The dark themes: Dark, Cool Slate, Juicy Plum, Moonlight Glow, Mystical Forest, Spicy Red](.screenshots/dark-themes.png)

![The light themes: Light, Cool Breeze, Icy Mint, Sunny Day, Mango Paradise, Silky Pink, Bubblegum and System](.screenshots/light-themes.png)

The colours are those of Visual Studio's theme files. One thing differs by choice: **in the themes with a colour the panes, dialogs and menus have a tint of the window's**, the dark ones half of it, the light ones less, where Visual Studio's are nearly grey and nearly white. The constants `PaneTint`, `LightPaneTint` and `LightMenuTint` in `ThemeUi.pas` set how much.

With `ThemeUi_SetTint(False)`, called before `ThemeUi_UseTheme`, all of these are white, in the dark themes too, whose window alone is dark then: its title bar, tool bar and status bar. The headers of lists and the tabs are white with them, sliders and read-only fields grey as in *System*. *System* and *Light* stay as they are:

![Lists in the theme Cool Breeze without the tint](.screenshots/white-panes.png)

![The theme Juicy Plum without the tint: white panes in a dark window](.screenshots/white-panes-dark.png)

## Your own themes

A theme is a name and two to four colours. All else is worked out from them, and whether it is a light or a dark theme from its ground.

| Colour | Of what |
|---|---|
| `Ground` | The window: its title bar with the menu, the gaps between the panes. It has to be there |
| `Accent` | What is chosen or has the focus: the default button, check marks, frames. It has to be there |
| `Pane` | Lists, trees, edit fields, framed panels and dialogs. Without it: made of `Ground` |
| `Menu` | The menus. Without it: made of `Ground` |

`Pane` and `Menu` have to be dark with a dark ground and light with a light one, as one colour of text is for all.

**As a file**, so that the users of your program can add some too: `Deep Ocean.ini` is the theme *Deep Ocean*.

```ini
; a remark
Ground=#06363F
Accent=#5FD3C6
```

Load the files of a folder before you choose the theme. A file with a mistake is left out, and the result says why:

```pascal
Problems := ThemeUi_AddThemes(ExtractFilePath(ParamStr(0)) + 'Themes');
if not ThemeUi_UseTheme(ChosenName) then ThemeUi_UseTheme('Dark');   // its file can be gone
```

**In code**, with Delphi's colours (`$BBGGRR`):

```pascal
ThemeUi_AddTheme('Deep Ocean', $3F3606, $C6D35F);
ThemeUi_UseTheme('Deep Ocean');
```

One with the name of a theme there is takes that one's place; *System* stays as it is.

## What it does

- **Window**: a form with a menu has the menu bar in its title bar, as Visual Studio has, with the program's icon and the name of the document. A dialog has its caption in large letters on its own ground.
- **Buttons on the title bar**, if you add some: [a sign, a text or a menu](#buttons-on-the-title-bar) beside Windows' own, on a dialog too.
- **Message boxes**: those of `MessageDlg`, `ShowMessage` and `TTaskDialog`, in Windows' own layout with the theme's panels, texts and buttons, and those of `MessageBox` and `Application.MessageBox`, which look the same.
- **Menus**: every main and popup menu, with images, shortcuts, check marks, rounded corners and a soft shadow.
- **Tool bars, status bars, tabs, push buttons and group boxes** in the theme's shapes and colours, `TBitBtn` and `TSpeedButton` too.
- **Panels and bevels**: the same rounded frame in the place of the raised and sunken edges.
- **Lists, trees, grids, memos and framed panels**: a rounded frame that shows the focus, and the theme's selected row.
- **Edit fields, combo boxes and date fields** with the same frame, and a combo box's open list with the same rows.
- **Check boxes, radio buttons, sliders and progress bars** in the theme's accent colour, not in the one Windows has; the marks of check lists and list views too.
- **What is disabled**: lists, trees and grids on a darker or greyer ground with grey texts and no selected row, fields and memos with grey texts, also where the program draws the rows or cells itself (the rows of a list view it draws keep its colours).
- **Scroll bars**, those of a combo box's list too, **spin buttons, the header of a list view and what is selected** in the theme's colours.

![A dialog in the theme Juicy Plum](.screenshots/dialog.png)

![Message boxes in the themes Juicy Plum and Cool Breeze](.screenshots/message-boxes.png)

In the dark themes also:

- **Windows' system colours are dark ones for your program**: `clWindow`, `clWindowText`, `clBtnFace` and the like need no change, neither in your forms nor in components that draw with them.
- **Images** of the forms' image lists have their lightness turned round, so that icons made for a light ground can be seen. One with a light outline is for a dark ground already and stays.

![Lists in the theme Moonlight Glow](.screenshots/moonlight-glow.png)

## Fast and flicker free

- **Drawn in one piece**: what the unit draws is made in a bitmap first and copied to the window when it is ready, so no half-drawn control is seen.
- **Only what changes is painted**: while a window is sized, the controls of a tab page that keep their size are not painted again.
- **Nothing is made twice**: bitmaps, brushes, fonts, rounded corners and the turned icons are kept and used again.
- **No white flash**: a dark window becomes visible when all of it is painted.
- **Another theme in one step**: the windows are seen as they were until the new theme is there.

## Functions

| Function | What it does |
|---|---|
| `ThemeUi_UseTheme(Name)` | Chooses the theme, before the first form is made or [in the running program](#another-theme-in-a-running-program). `False`: there is none of that name |
| `ThemeUi_ShareTheme(Value, OnChange)` | `False`: the program keeps its theme when [another program with ThemeUi](#one-theme-for-all-programs) changes its own, and tells the others nothing. `OnChange(Theme, Options)` comes after it has taken another program's; it can be left out |
| `ThemeUi_SetTheme(Name, Options, Ask)` | Another theme [by a new start of the program](#by-a-new-start), with the settings that are on, of `[toTinted, toMessageDialogs, toBorder]`. It asks the user first. `Ask` can be left out; `False`: without the question |
| `ThemeUi_Param(Name)` | The value of `Name=<value>` on the program's command line, an empty text without it |
| `ThemeUi_GetThemes(Names)` | The names of all themes, those added too |
| `ThemeUi_FillMenu(Item, OnApplyTheme, Settings)` | Makes [a submenu of all themes and three settings](#a-menu-of-the-themes) under a menu item; `OnApplyTheme(Theme, Options)` gets what was chosen. `Settings` can be left out: only those named are shown, as `[toTinted, toBorder]`, none with `[]` |
| `ThemeUi_AddTheme(Name, Ground, Accent, Pane, Menu)` | Adds a [theme of your own](#your-own-themes); `Pane` and `Menu` can be left out |
| `ThemeUi_AddThemes(Folder)` | Adds those of the files `*.ini` in a folder, and tells what is wrong with the ones left out |
| `ThemeUi_SetTint(Value)` | `False`: the panes, dialogs and menus are white, without a tint of the window's colour, in a dark theme too; from the next `ThemeUi_UseTheme` on. `ThemeUi_CanTint(Name)` tells whether that changes a theme |
| `ThemeUi_IsDark(Name)` | Whether a theme is a dark one, also while another is in use |
| `ThemeUi_SetMessageDialogs(Value)` | `False`: the message boxes opened from then on are Windows' own, without the theme, as they always are in *System* |
| `ThemeUi_SetCaptions(Value)` | `False`: dialogs keep Windows' title bar instead of the large caption |
| `ThemeUi_SetBorder(Value)` | `False`: in the themes with colours windows, dialogs and message boxes have no line round them. Without this call they have the one Windows 11 draws, in Windows' colours for an active window and one that is not. For the windows there already too |
| `ThemeUi_Exclude([Classes])` | Controls of these classes, and those in them, keep Windows' own colours in a dark or a tinted theme |
| `TThemeUiCaptionButton` | The class of [a button on a form's title bar](#buttons-on-the-title-bar). Needs no theme |
| `ThemeUi_DpiOf(Wnd)` | The DPI Windows lays out a window for: [a control that draws itself](#a-control-that-draws-itself-at-every-dpi) goes by it. Needs no theme |
| `ThemeUi_AtDpi(Size, Dpi)` | A size in pixels at 96 dpi, at another DPI |

### Another theme in a running program

Call `ThemeUi_UseTheme` again, whenever you like: in the event of a menu item or a combo box, or in a dialog with settings that is open. All forms change at once, without a new start:

```pascal
ThemeUi_UseTheme('Cool Breeze');

ThemeUi_SetTint(False);              // another tint: with the theme in use
ThemeUi_UseTheme(Painter.Theme);
```

- The change comes once the key or the click that led to it has been dealt with. Until then `Painter` is the former theme's.
- What your program has set stays: the theme takes back only what it has given itself, and only where nobody has changed it since.
- Every form gets `WM_SYSCOLORCHANGE`, as when the colours of Windows change. Handle it where your program keeps colours of its own.
- A form that is hidden takes the new theme as it is shown again.

#### One theme for all programs

When the user changes the theme or its tint in one program, all running programs with ThemeUi change with it, whatever compiler made them. That needs no call. They take a theme they do not have with its colours, and a program in the background stays there.

To keep the theme for the next start as well, name a method that gets it, which can be the one of [your menu](#a-menu-of-the-themes):

```pascal
ThemeUi_ShareTheme(True, ApplyTheme);    // in the main form's OnCreate
ThemeUi_ShareTheme(False);               // or: this program goes its own way
```

- The theme is there already when the method gets it. That it calls `ThemeUi_UseTheme` does no harm: with the theme in use that does nothing.
- Only the theme and its tint are shared. Message boxes and the border stay each program's own choice.
- A program that is started later begins with the theme it chooses itself.
- What a program chooses before its first form is shown changes no other.

#### By a new start

`ThemeUi_SetTheme` has the program start again for the theme instead. It asks the user, closes the main form, whose `OnCloseQuery` can still refuse, and starts the program with the parameters it had and these:

```
"theme=Cool Breeze" tint=1 messages=1 border=0
```

```pascal
ThemeUi_SetTheme('Cool Breeze', [toTinted, toMessageDialogs]);         // tinted panes, themed message boxes, no border
ThemeUi_SetTheme('Cool Breeze', [toTinted, toMessageDialogs], False);  // the same without the question
```

The result is `False` when there is no such theme, the user said no, or something in the program refused its end: it goes on as it was then. The `.dpr` reads the parameters:

```pascal
ThemeUi_SetTint(ThemeUi_Param('tint') <> '0');
ThemeUi_SetMessageDialogs(ThemeUi_Param('messages') <> '0');
ThemeUi_SetBorder(ThemeUi_Param('border') <> '0');
if not ThemeUi_UseTheme(ThemeUi_Param('theme')) then ThemeUi_UseTheme('Dark');
```

To have the theme at every later start too, keep it in your program's own settings, once the result is `True`.

### A menu of the themes

`ThemeUi_FillMenu` fills a menu item with all themes, each with its colours and the one in use checked, as Visual Studio has it. Under a line are the settings *Tinted panes*, *Themed message boxes* and *Window border*. Call it once, after the themes are added, with the method that gets what was chosen:

```pascal
procedure TfrmMain.FormCreate(Sender: TObject);
begin
  ThemeUi_FillMenu(miThemes, ApplyTheme);
end;

procedure TfrmMain.ApplyTheme(const Theme: string; Options: TThemeOptions);
begin
  ThemeUi_SetTint(toTinted in Options);
  ThemeUi_UseTheme(Theme);
  SaveTheme(Theme, Options);        // yours: for the next start
end;
```

The method gets the theme and all settings as they are with the choice. A theme and the tint are brought by the two calls above, which do nothing when they are in use already. The message boxes and the border have changed before the method is called. The theme in use calls it too. In *System*, which has neither themed message boxes nor a border of its own, these two are disabled. Items `miThemes` has already stay under the themes. The colours are drawn while a theme is in use.

### Buttons on the title bar

A `TThemeUiCaptionButton` is a button of your own on a form's title bar, left of *minimize*, *maximize* and *close*. It looks and works as those do, in every theme and without one: in the title row, on a dialog's caption and on Windows' own title bar.

![A button on the title bar with the menu of the themes](.screenshots/caption-buttons.png)

Make it with the form, which frees it. The first one is beside Windows' buttons, each further one left of it:

```pascal
procedure TfrmMain.FormCreate(Sender: TObject);
begin
  ThemeUi_FillMenu(pmThemes.Items, ApplyTheme);     // pmThemes: a TPopupMenu of the form
  with TThemeUiCaptionButton.Create(Self) do        // a sign
  begin
    Caption := 'Settings';                          // for a Windows without the sign's font
    Glyph := WideChar($E713);
    OnClick := SettingsClick;
  end;
  with TThemeUiCaptionButton.Create(Self) do        // a text and an arrow, which open a menu
  begin
    Caption := 'Theme';
    DropArrow := True;
    Menu := pmThemes;
  end;
end;
```

| Property | |
|---|---|
| `Caption` | Its text. An `&` is not shown, as in any caption: write `&&` for one. It stays as you set it: for the name of the theme in use set it to `Painter.Theme` |
| `EmptyText` | Shown in grey while `Caption` is empty |
| `DropArrow` | `True`: an arrow right of the text |
| `Glyph` | A sign of Windows' icon font [Segoe MDL2 Assets](https://learn.microsoft.com/windows/apps/design/style/segoe-ui-symbol-font), shown instead of the text and the arrow. Before Windows 10 the text is shown |
| `OnClick`, `Action` | What a click does. An action gives the button its `Caption`, `Enabled` and `Visible` too |
| `Menu` | A popup menu that a click opens under the button, instead of `OnClick` and `Action`. The method `DropDown` opens it from your code |
| `Enabled` | `False`: grey, and a click does nothing |
| `Visible` | `False`: not there, and the ones left of it move up |
| `MinWidth`, `MaxWidth` | Limits of its width, in heights of its text; 0, as at first: none. A text that is too long ends in three dots |
| `Order` | Its place: the lowest is beside Windows' buttons. 0 at first; those with the same one are in the order they were made |

- While the title bar has no room for all of them beside the caption, the left ones go away. They come back with the room.
- They have the size the window's DPI asks for, but on a dialog's large caption, which has one size at every DPI.
- A popup menu has the theme when it is there before the form is shown first, as one from the form designer is.

**A button that shows something else** is a class of your own with two methods: how wide it is, and what is drawn, in the colour `Ink` alone. `Changed` shows it anew. With a `Caption`, which is not shown then, its ink is that of the other buttons; without one it is grey.

```pascal
type
  TLevelButton = class(TThemeUiCaptionButton)
  private
    FLevel: Integer;   // 0 to 100
    procedure SetLevel(Value: Integer);
  protected
    function ContentWidth(DC: HDC; Dpi: Integer): Integer; override;
    procedure DrawContent(DC: HDC; R: TRect; Ink: TColor; Dpi: Integer); override;
  public
    property Level: Integer read FLevel write SetLevel;
  end;

procedure TLevelButton.SetLevel(Value: Integer);
begin
  FLevel := Value;
  Changed;
end;

function TLevelButton.ContentWidth(DC: HDC; Dpi: Integer): Integer;
begin
  Result := ThemeUi_AtDpi(70, Dpi);
end;

procedure TLevelButton.DrawContent(DC: HDC; R: TRect; Ink: TColor; Dpi: Integer);
var
  Brush: HBRUSH;
begin
  Brush := CreateSolidBrush(ColorToRGB(Ink));
  InflateRect(R, -ThemeUi_AtDpi(8, Dpi), -ThemeUi_AtDpi(8, Dpi));
  FrameRect(DC, R, Brush);
  R.Right := R.Left + MulDiv(R.Right - R.Left, FLevel, 100);
  FillRect(DC, R, Brush);
  DeleteObject(Brush);
end;
```

### A control that is left out, or adapts itself

A rich edit, a code editor or a chart can have colours of its own that do not fit. Name its class in the `.dpr`:

```pascal
ThemeUi_Exclude([TRichEdit, TMyEditor]);
```

Before such a control is shown first, and with each theme that comes later, it gets the message `WM_SYSCOLORCHANGE`, with the theme's system colours already in force:

- It does nothing: it keeps Windows' own colours, black on white.
- It takes the new colours and answers with `1`: it is treated as any other control from then on.

```pascal
procedure TMyEditor.WMSysColorChange(var Message: TMessage);
begin
  inherited;
  ApplyColors;           // asks for clWindow, clWindowText ... again
  Message.Result := 1;
end;
```

### A control that draws itself, at every DPI

The menus and the title row have the size the window's DPI asks for. A control of your own that draws itself can go by the same two functions, with a theme or without one:

```pascal
Dpi := ThemeUi_DpiOf(Handle);
RowHeight := ThemeUi_AtDpi(46, Dpi);          // 46 px at 96 dpi, 58 at 120, 92 at 192
Canvas.Font.Height := ThemeUi_AtDpi(-13, Dpi);
```

The DPI is Windows' own for that window, not the form's `PixelsPerInch`: Delphi 7's VCL leaves that as it is when the window goes to another monitor. Windows sends the control `WM_DPICHANGED_AFTERPARENT` (`$02E3`) then: work the sizes out again and repaint.

## The demo

`ThemeUiDemo.dpr` has the usual controls of the VCL on three pages, a fourth with one of each kind enabled and disabled side by side, a dialog, and a box on the tool bar with all themes, those of its folder `Themes` too (*Deep Ocean*). The title bar has four buttons of its own: one with the menu of the themes and the three settings of the tool bar, *Message*, and signs for the dialog and the about box; the dialog has one too. *Tinted panes* on the tool bar switches the tint of their panes, *Themed message boxes* the theme of the message boxes, at once: *Message...* opens one of `MessageDlg`, *Help > About* one of `Application.MessageBox`. *Window border* takes the line round the windows away, at once too. The theme and the tint change in the running program, and *View > New page* makes a page with controls in it. `ThemeUiDemo.exe "theme=Cool Breeze" tint=0` starts it in one, without the tint; `messages=0` leaves the message boxes to Windows, `border=0` leaves out the border.

## Who is using it

- [LfsUI](https://lfsui.io): LfsUI Studio, LfsUI Runner and LfsUI Player, for making and running in-game screens and scripts for the racing simulator Live for Speed.

## Requirements

- **Delphi 7 or RAD Studio.** It is built and looked at with Delphi 7 (with its own VCL and with that of [D7 Studio](https://github.com/iznoguuud/d7studio)) and RAD Studio 37.0, Win32 and Win64. Versions between them are not tried.
- **Windows 11** for all of it. The menu bar in the title bar and the captions of the dialogs need it; an older Windows keeps its own title bars. The dark parts drawn by Windows need Windows 10 1903 or newer. It is tried on Windows 11 only.

## Limits

- A main menu that a form gets after it was shown is in the theme's colours, but under Windows' title bar, until the next theme comes.
- These stay as Windows draws them, light in the dark themes too: the message boxes of a DLL or of another thread, those of `MessageBox` with a help button or an icon of the program's own, the calendar a date field opens, a form's own scroll bars, and the selected text in an edit field.
- The dark styles of Windows' controls have no documentation, so a later Windows can change them.
- RAD Studio's VCL styles are not used, and not meant to be used with it.

## License

[MIT](LICENSE.txt). The images of the demo are made from JetBrains' IntelliJ Platform icons, under the Apache License 2.0: see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

ThemeUi is not made or endorsed by Microsoft. Visual Studio and Windows are trademarks of Microsoft.
