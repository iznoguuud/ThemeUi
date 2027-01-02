{**********************************************************}
{                                                          }
{     ThemeUi                                              }
{                                                          }
{     Copyright (c) 2026 iznoguuud                         }
{     Licensed under the MIT License: see LICENSE.txt      }
{     https://github.com/iznoguuud/ThemeUi                 }
{                                                          }
{**********************************************************}

unit ThemeUi;

// The themes of a program: the menus, bars, lists, frames and buttons of all its forms, the VCL's own dialogs too,
// drawn in a flat look in Windows' own colours (System), in the colours of a theme of Visual Studio 2026 or in those of
// a theme of your own (ThemeUi_AddTheme, ThemeUi_AddThemes). The unit is named once, in the .dpr, before the forms'
// units. ThemeUi_UseTheme chooses the theme, before the first form is made or in the running program. Without that call
// nothing is hooked or drawn: the program is as without this unit.
//
// Each form is hooked as its window is made, its controls just before it is shown first, one that is made later before
// it is painted (TFormHook.TakeLate): Hooks lists the controls and the class that hooks each. The hooks draw with
// Painter: a TThemePainter is System, a TColorPainter, over it, the themes with colours of their own.
//
// Another theme in the running program (ChangeTheme): each form gives back what the theme gave its controls
// (TFormHook.TakeBack), which a TOwnLook on each of them remembers, and takes the new painter's (TakeAll). The hooks
// stay; what one has made by the painter it makes again in Renew. Those for the themes with colours alone are idle in
// System. A form that is not shown takes the new theme as it is shown again.
//
// All running programs with this unit and the same ThemeUi_SetIdentifier change together (TellOthers): the one where
// the theme is chosen writes it, its colours and its tint, into memory they share, and posts a message to a window each
// of them has for that.
//
// In every theme:
// - Menus: every TMenu of the form owner-drawn, the form's window procedure hooked (its menu bar) and the VCL's
//   PopupList (every popup menu). A column for the images (a checked item's on a box), a box under the mouse, the
//   shortcut at the right, a default item in bold. Each item is drawn in a bitmap and copied in one piece (no flicker).
// - Tool bars: every TToolBar of the form hooked, its buttons custom drawn: a box under the mouse and on one pressed or
//   checked (checked: while disabled too, fainter); the bar draws only the images (its own edges and background left
//   out). A bar with Transparent off is filled with its Color, one with it on shows its parent. Its Images and
//   DisabledImages are used for the disabled items and buttons of every menu and tool bar with the same Images, those
//   of the forms shown after it too.
// - Lists: the theme's selected row in every TListBox (a standard one made owner-drawn; one that draws its rows itself,
//   by an OnDrawItem or as a class of its own, gets them with their ground drawn, never selected and with a clear
//   brush: only its text is seen), but for System in a TCheckListBox too, and in the row-selecting report TListViews
//   whose drawing the program leaves alone (the row under the mouse stays the list view's own). A disabled list, tree
//   or grid is grey: its ground, its texts and its check boxes, no row marked selected (but for System in a
//   TCheckListBox). A disabled field or memo has grey texts alone.
// - Status bars: the panels' texts on the bar's Color.
// - The frame of lists, trees, grids, memos and of every TCustomPanel with BorderStyle bsSingle is drawn here, in the
//   accent colour with the focus inside, in the place of the sunken edge.
//
// System: Windows' colours and square corners. The accent box is light under the mouse, strong when chosen, pressed or
// checked; a tool bar's drop-down arrow is Windows' own, but for a disabled button's (Windows' looks enabled); the
// EdgeBorders of a tool bar are 1 px lines, as those of a status bar along its top and between its panels.
//
// The themes with colours:
// - The window: a tinted ground, Windows 11's title bar on it, Windows' line round it (ThemeUi_SetBorder). A form with
//   a menu has one row in its place: the icon, the menu bar, the name of the document in a box and the window's
//   buttons. A dialog, or a form shown as one (modal), is white, with its caption in large letters on the same white
//   in the title bar's place (ThemeUi_SetCaptions). A control whose Color is clBtnFace gets the ground's.
// - Tool bars: one on the form is a lighter, rounded bar on the ground; one inside a pane has its colour. The box
//   under the mouse is rounded, a shade darker than its ground; a checked button has a tint and an edge of the accent
//   colour. A drop-down button has one box over both its parts, also while its menu is open; its arrow's part is darker
//   under the mouse.
// - Panes: what has a frame has a rounded one. The gaps between them are the form's: BorderWidth, the bars between
//   the panes.
// - The selected row of a list or a tree: the same shade, with a short bar at its left, of the accent colour or, on a
//   dark ground, of the texts'.
// - Menus: a light ground, round corners and a soft shadow, a rounded box, shortcuts in grey, arrows as chevrons, a
//   small check mark without a box.
// - Status bars: dark, with white text.
// - Push buttons: rounded, the default one in the accent colour, the others nearly white with a faint edge; a TBitBtn
//   and a TSpeedButton too, one that stays down as a checked button of a tool bar.
// - The raised and sunken edges of panels, and a TBevel's box: the rounded frame of the panes.
// - Group boxes: a rounded frame in a faint line.
// - Check boxes and radio buttons, those of lists too: their marks in the accent colour (Mark).
// - Edit fields, combo boxes and date fields: the frame of a list, in a tint of the accent colour (FrameTint), in the
//   accent colour itself with the focus. A combo box's open list has it too, and the theme's selected row (TDropList).
// - Windows' task dialogs, which MessageDlg and ShowMessage open too, and MessageBox here: its own layout, the panels,
//   texts, buttons and marks in the theme's colours. comctl32.dll, which draws them, has its calls for Windows' styles
//   led here (BeginTasks).
// - Sliders and progress bars: in the accent colour. What else Windows draws, in its own greys and blues, comes out in
//   the theme's colours (Tint, TintPixels): combo boxes, spin buttons, the VCL's own calls (DrawPart).
// - A scroll bar is Windows', but seen is a window over it that draws it in the control's own ground (TBarCovers). A
//   list view's header is drawn here.
// - What is selected has a tint of the accent colour: the program's imports of GetSysColor and GetSysColorBrush lead
//   here. Panes and menus have a tint of the window's colour, and all of Windows' system colours are the theme's,
//   but in Light, whose window is grey, and after ThemeUi_SetTint(False).
// - ThemeUi_Exclude names the classes left out of that. Each control of them gets WM_SYSCOLORCHANGE before it is shown:
//   with the result 1 it says that it has taken the theme's colours, else it keeps Windows' own.
//
// TThemeUiCaptionButton, with any theme or none: a button on a form's title bar, beside Windows' own. What is drawn
// here, the title row and a dialog's caption, has it drawn in; Windows' title bar, which no program can draw into, has
// a see-through window over it that shows the buttons (TCaptionBar). The mouse is the form's in both.
//
// The dark ones of them (Painter.Dark):
// - Windows' system colours are dark ones for all code of the program: its imports of GetSysColor and GetSysColorBrush
//   lead here, so clWindow, clBtnFace and the like need no change in a form or a component.
// - What Windows draws itself gets its dark styles first (combo boxes, spin buttons).
// - Panes and menus have half of the window's ground in them (PaneTint); without the tint such a theme is a
//   light one (Painter.Dark is False) in a dark window: what lies on that has its inks by the ground it is on (ShadeOn,
//   TextOn, GrayOn, AccentOn), a tool bar there turned images of its own (TImagesCopy).
// - The images of the forms' image lists have their lightness turned round, but for one with a light outline, which
//   is for a dark ground already.

interface

uses
  {$IF CompilerVersion >= 33} System.Messaging, {$IFEND}        // first: TMessage is that of Messages
  Windows, Messages, Classes, Graphics, Controls, Forms, Menus, StdCtrls, ComCtrls;

type
  // The colours, sizes and shapes the hooks draw with, here those of System
  TThemePainter = class
  private
    FTheme: string;
    FDark: Boolean;
    FTinted: Boolean;                        // its panes have a tint: ThemeUi_SetTint
    FWhite: Boolean;                         // without: they are white, headers and tabs too
    FListLine: TColor;                       // ListLine's, clNone until it is asked for
    function ListLine(Control: TWinControl): TColor;
  public
    MenuColor, BarColor: TColor;             // the ground of the menus, of a form's menu bar
    TextColor, KeyColor, GrayColor: TColor;  // the menus' texts, their shortcuts, what is disabled
    DisabledColor: TColor;                   // the ground of a disabled list
    Accent: TColor;                          // of what is chosen or has the focus
    BarTextColor, BarGrayColor, BarAccent: TColor;   // the same on the window's own ground: see TextOn
    HeaderColor: TColor;                     // the ground of a list's or a grid's header
    FrameColor: TColor;                      // the line round a list or a field without the focus (not System's)
    Gutter: Integer;                         // a menu's column for the images
    TextX: Integer;                          // where an item's text starts
    LineX, LineRoom: Integer;                // a separator's line: its start, what it leaves at the right
    ArrowRoom, KeyRoom: Integer;             // right of the text (the submenu arrow), of the shortcut
    BoxInset: Integer;                       // beside the box of the item under the mouse
    BoxStrong: Boolean;                      // that box is a strong one
    CheckBoxed: Boolean;                     // a check mark stands on a strong box, as a checked item's image does
    CheckHeight: Integer;                    // of the check mark
    CheckInset: Integer;                     // what a checked item's box leaves of the images' column at each side
    RowIndent: Integer;                      // what a list box's rows have before their text
    ItemPad, LineHeight: Integer;            // an item's height without its text's, a separator's
    BarPadX, BarPadY: Integer;               // beside a menu bar item's text, its height without the text's
    BarGap: Integer;                         // between a menu bar item's box and its menu
    BarLead: Integer;                        // free room before a menu bar's first item, which the painter fills itself
    BarRise, BarSink: Integer;               // how far a menu bar item's box reaches over and under the item
    BarDrop: Integer;                        // how much lower than Windows has it a menu bar item's menu opens
    GrayInactive: Boolean;                   // a menu bar's texts are grey while its window is not active
    MenuPad: Integer;                        // over a menu's first item and under its last one
    ThemeArrows: Boolean;                    // the drop-down buttons' arrows are Windows' own, but for disabled ones
    ArrowColor: TColor;                      // of those arrows
    ButtonGap: Integer;                      // what a tool button's box leaves of it at the left and the right
    ComboHeight: Integer;                    // of a combo box on a tool bar; 0: as it is
    Separator: Integer;                      // the width of a tool bar's separator, when it has the default one
    PressedStrong: Boolean;                  // a button pressed, or with its menu open, has a strong box
    StatusLines: Boolean;                    // the lines along a status bar's top and between its panels
    FrameWidth: Integer;                     // of what Frame draws, at 96 dpi (FrameOf); round a list its ground fills
                                             // the rest of the edge
    OwnControls: Boolean;                    // a tree's selected row, tab controls, push buttons and group boxes are
                                             // drawn by Row, Tabs, Button and GroupBox, else by Windows
    constructor Create(const Theme: string);
    // Ground is that of a dark window round white panes, which has other colours than these
    function OnBar(Ground: TColor): Boolean;
    // of a text, of a disabled one, of what is chosen, on Ground
    function TextOn(Ground: TColor): TColor;
    function GrayOn(Ground: TColor): TColor;
    function AccentOn(Ground: TColor): TColor;
    // Control, of Form, was hooked (Form itself too): its own colours changed for the theme's
    procedure Adapt(Form: TCustomForm; Control: TControl); virtual;
    // before Form handles Message; True: it is dealt with, the form does not get it
    function TakeMessage(Form: TCustomForm; var Message: TMessage): Boolean; virtual;
    // after Form has handled Message
    procedure FormMessage(Form: TCustomForm; var Message: TMessage); virtual;
    // The box under the mouse on Ground (Strong: chosen, pressed, checked), half see-through on it when Disabled
    procedure Box(DC: HDC; const R: TRect; Strong: Boolean; Ground: TColor = clWindow;
      Disabled: Boolean = False); virtual;
    // the box of a drop-down button (R: all of it) with the mouse over its arrow: only the arrow's part is seen
    procedure ArrowBox(DC: HDC; const R: TRect; Ground: TColor); virtual;
    // the selected row of a list on Ground, its texts in Ink
    procedure Row(DC: HDC; const R: TRect; Ground: TColor; Ink: TColor = clWhite); virtual;
    // a menu bar's item under the mouse, or with its menu open
    procedure MenuBarItem(DC: HDC; const R: TRect; Open: Boolean); virtual;
    // after the window of a menu, Wnd, has handled a message
    procedure MenuMessage(Wnd: HWND; Msg: UINT; LParam: LPARAM); virtual;
    // Form's window is there and has had another theme, or is new in one with colours
    procedure TakeWindow(Form: TCustomForm); virtual;
    // Form was given a menu, or lost it, after it was shown, and its title is not as it has to be: FitTitle makes it so
    function IsTitleLate(Form: TCustomForm): Boolean; virtual;
    procedure FitTitle(Form: TCustomForm); virtual;
    // over the frame Windows drew round the menu Wnd (DC: the window's)
    procedure MenuFrame(DC: HDC; Wnd: HWND); virtual;
    // after the window of a task dialog, Wnd, has handled a message
    procedure TaskMessage(Wnd: HWND; Msg: UINT; WParam: WPARAM); virtual;
    // a small arrow round X, Y, pointing down or right, as large as Dpi has it
    procedure Arrow(DC: HDC; X, Y: Integer; Down: Boolean; Color: TColor; Dpi: Integer = 96); virtual;
    // the separators on Ground
    function LineColor(Ground: TColor): TColor; virtual;
    // the ground and the edges of Bar, whose window is R
    procedure ToolBar(DC: HDC; Bar: TToolBar; const R: TRect); virtual;
    // what Bar's window has beside its client area on each side; False: what its BorderWidth and its edges give
    function ToolBarRoom(Bar: TToolBar; out Room: TRect): Boolean; virtual;
    // how much lower than Windows has them Form's menu bar items are drawn
    function BarDown(Form: TCustomForm): Integer; virtual;
    // the caption drawn in a dialog at the form's new DPI; Sized: Windows told a size for it
    procedure FitCaption(Form: TCustomForm; Sized: Boolean); virtual;
    // a tab control with its tabs in one row at the top, and the ground of its pages
    procedure Tabs(DC: HDC; Control: TCustomTabControl); virtual;
    // a push button, whose window is R
    procedure Button(DC: HDC; Control: TButton; const R: TRect; Hot, Pressed: Boolean); virtual;
    // the mark of a check box or a Radio button in R, by its state of Windows' styles (CBS_..., RBS_...); OnBar: on the
    // window's own ground, where that is a dark one round white panes
    procedure Mark(DC: HDC; const R: TRect; Radio: Boolean; State: Integer; OnBar: Boolean = False); virtual;
    // the frame and the caption of a group box, over the VCL's own: what is inside the frame is drawn already
    procedure GroupBox(DC: HDC; Control: TCustomGroupBox); virtual;
    // the size grip of a status bar, whose client area is R, on Ground
    procedure Grip(DC: HDC; const R: TRect; Ground: TColor); virtual;
    // the frame round Control, whose window is R (Active: the focus is in it)
    procedure Frame(DC: HDC; Control: TWinControl; const R: TRect; Active: Boolean); virtual;
    property Theme: string read FTheme;      // its name
    property Dark: Boolean read FDark;       // light texts on dark panes
    property Tinted: Boolean read FTinted;   // by ThemeUi_SetTint
  end;

var
  // Of the theme in use, for all forms; nil without one
  Painter: TThemePainter;

// The names of all themes: System, the light ones, the dark ones, then those added
procedure ThemeUi_GetThemes(Names: TStrings);

type
  // The settings of ThemeUi_SetTint, ThemeUi_SetMessageDialogs and ThemeUi_SetBorder: in the set are those that are on
  TThemeOption = (toTinted, toMessageDialogs, toBorder);
  TThemeOptions = set of TThemeOption;
  // Theme and Options as they are with what was chosen: for ThemeUi_SetTint and ThemeUi_UseTheme, and for the program
  // to keep. They can be in use already
  TApplyThemeEvent = procedure(const Theme: string; Options: TThemeOptions) of object;

// All themes as a submenu of Item, each with its colours, the one in use checked: Light, Dark, the others by their
// names, System; under a line those of the TThemeOptions that are among Settings; all of it over the items Item has
// already. Call it once, after the themes are added. OnApplyTheme comes with each choice. To bring another theme or the
// tint is left to the event; the theme in use is there already: one kept for the next start is taken back. It comes too
// once another program's theme is in use here (ThemeUi_UseTheme)
procedure ThemeUi_FillMenu(Item: TMenuItem; OnApplyTheme: TApplyThemeEvent;
  Settings: TThemeOptions = [toTinted, toMessageDialogs, toBorder]);

// A theme of your own, before it is chosen; it takes the place of one of that name. Ground is the window's, which makes
// it a light theme or a dark one, Accent the colour of what is chosen or has the focus. Pane, of the lists, the edit
// fields and the framed panels, and Menu are made of Ground when they are left out. An exception tells what is wrong
procedure ThemeUi_AddTheme(const Name: string; Ground, Accent: TColor; Pane: TColor = clNone; Menu: TColor = clNone);

// The files *.ini of Folder, which need not be there, as themes with the files' names. Their lines are Ground=#RRGGBB
// and Accent=#RRGGBB, Pane and Menu too when wanted, and remarks after a semicolon. The result tells what is wrong with
// the files left out, a line for each
function ThemeUi_AddThemes(const Folder: string): string;

// The theme for all forms, before the first one is made or in the running program. There it comes once the key or the
// click that led here has been dealt with: Painter is the former theme's until then. Each form gets WM_SYSCOLORCHANGE
// with it, as when Windows' own colours change. Call it with the theme in use for another ThemeUi_SetTint, or for
// another theme of that name (ThemeUi_AddTheme); without one of these it does nothing then. All other running programs
// with the same ThemeUi_SetIdentifier take the theme and the tint too, with the colours of a theme they do not have.
// False: there is no theme Name, and nothing has changed
function ThemeUi_UseTheme(const Name: string): Boolean;

// The programs that change their theme together are those with the same Identifier, in capitals or not: call it before
// ThemeUi_UseTheme. Without this call, or with '', it is 'themeui'. One that no other program has keeps this one's
// theme to itself
procedure ThemeUi_SetIdentifier(const Identifier: string);

// Whether a dialog has its caption in large letters on its own ground in the themes with colours (it has without this
// call), or Windows' title bar in the theme's ground; for the dialogs shown first from then on
procedure ThemeUi_SetCaptions(Value: Boolean);

// Whether a window, a dialog or a message box has the line Windows 11 draws round it in the themes with colours too, in
// Windows' colours for one that is active and one that is not (it has it without this call), or none; for the windows
// there already too
procedure ThemeUi_SetBorder(Value: Boolean);

// Whether the panes, dialogs and menus of a theme have a tint of the window's colour (they have it without this call),
// or are white, in a dark theme too: its window alone is dark then; from the next ThemeUi_UseTheme on. System and a
// light theme with a grey window stay as they are
procedure ThemeUi_SetTint(Value: Boolean);
// True for a theme on which that has an effect
function ThemeUi_CanTint(const Name: string): Boolean;

// True for a dark theme, in use or not
function ThemeUi_IsDark(const Name: string): Boolean;

// Whether message boxes have the colours of a theme with colours (they have them without this call), or are Windows'
// own: those of MessageDlg and ShowMessage, as all of Windows' task dialogs, and those the program opens by MessageBox
// or Application.MessageBox; for those opened from then on
procedure ThemeUi_SetMessageDialogs(Value: Boolean);

// The controls of these classes, with those in them, keep Windows' own colours in a theme that replaces them, a dark or
// a tinted one, but for one that answers WM_SYSCOLORCHANGE with 1, which comes with each theme; for the forms shown
// first from then on
procedure ThemeUi_Exclude(const Classes: array of TControlClass);

// For what draws itself, with any theme or none:
// the DPI Windows lays out the window Wnd for: the system's in a program that does not follow each monitor's
function ThemeUi_DpiOf(Wnd: HWND): Integer;
// Size, in px at 96 dpi, at Dpi
function ThemeUi_AtDpi(Size, Dpi: Integer): Integer;

type
  // A button on the title bar of a form, TThemeUiCaptionButton.Create(Form), left of Windows' own (minimize, maximize,
  // close); it looks and works as those do, with any theme or none. A click, pressed and let go on it, drops its Menu
  // under it, else runs its Action or OnClick. It shows its Caption and the DropArrow, or a Glyph. It goes away, with
  // those left of it, while the title bar has no room for it, and is freed with the form. Caption, Enabled, Visible,
  // Action and OnClick are as those of any control
  TThemeUiCaptionButton = class(TControl)
  private
    FOrder, FMinWidth, FMaxWidth: Integer;
    FMenu: TPopupMenu;
    FDropArrow: Boolean;
    FGlyph: WideChar;
    FEmptyText: string;
    FPlace: TRect;                           // from the window's corner, empty while it has none
    FFreed: ^Boolean;                        // while its menu is open: DropDown's, which the button's end is told by
    FClosedAt: Cardinal;                     // when that closed, 0 once the mouse was pressed after it
    FLevel: Integer;                         // how far the box under the mouse has faded in, to 255
    procedure SetOrder(Value: Integer);
    procedure SetMinWidth(Value: Integer);
    procedure SetMaxWidth(Value: Integer);
    procedure SetMenu(Value: TPopupMenu);
    procedure SetDropArrow(Value: Boolean);
    procedure SetGlyph(Value: WideChar);
    procedure SetEmptyText(const Value: string);
    function ShowsGlyph: Boolean;
    function ShownText: string;
    function InkOn(Ground, Ink: TColor): TColor;
    function IsOpen: Boolean;
    function TakesPress: Boolean;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure WndProc(var Message: TMessage); override;
    // For a button that shows something else: its width at Dpi, with the room at its sides, and what it shows in R, in
    // Ink alone, which is grey without a Caption; DC has the font of the texts. Changed shows it anew
    function ContentWidth(DC: HDC; Dpi: Integer): Integer; virtual;
    procedure DrawContent(DC: HDC; R: TRect; Ink: TColor; Dpi: Integer); virtual;
    procedure Changed;
  public
    constructor Create(AOwner: TComponent); override;   // AOwner: the form
    destructor Destroy; override;
    procedure Click; override;
    // opens Menu under the button
    procedure DropDown;
    // the lowest is beside Windows' buttons, 0 without this; of equal ones the one made first
    property Order: Integer read FOrder write SetOrder;
    property Menu: TPopupMenu read FMenu write SetMenu;
    // an arrow right of the text
    property DropArrow: Boolean read FDropArrow write SetDropArrow;
    // a sign of Windows' icon font, Segoe MDL2 Assets, in the place of the text and the arrow; #0: none. Before Windows
    // 10, which has no such font, the Caption is shown
    property Glyph: WideChar read FGlyph write SetGlyph;
    // shown in grey while Caption is empty
    property EmptyText: string read FEmptyText write SetEmptyText;
    // limits of its width, in heights of its text; 0: none
    property MinWidth: Integer read FMinWidth write SetMinWidth;
    property MaxWidth: Integer read FMaxWidth write SetMaxWidth;
    property Caption;
    property OnClick;
  end;

implementation

uses
  Types, {$IFDEF UNICODE} UITypes, {$ENDIF} SysUtils, Math, ImgList, Grids, CheckLst, ToolWin, CommCtrl,
  ExtCtrls, Buttons, Themes, UxTheme, ShellAPI, Consts, Dialogs;

const
  Opacity: array[Boolean] of Single = (1, 0.5);   // of what is drawn for something enabled, disabled
  DWMWA_CLOAK = 13;           // the window is shown, but not to be seen
  NoAccel = $0100;            // ODS_NOACCEL: a menu item's letter is not underlined
  ShortcutGap = 32;           // between the text and the shortcut
  SwatchSize = 14;            // of a theme's colours in a menu
  GridHeader = 20;            // the height of a grid's first row, at 96 dpi
  Radius = 4;                 // of every rounded corner
  MarkLeft = 4;               // before a check list's check boxes, at 96 dpi: clear of the bar of the selected row
  CheckGap = 2;               // between two of them, there too
  CS_DROPSHADOW = $00020000;
  SM_CXPADDEDBORDER = 92;
  WM_DPICHANGED = $02E0;
  WM_DPICHANGED_BEFOREPARENT = $02E2;
  WM_DPICHANGED_AFTERPARENT = $02E3;
  WM_GETDPISCALEDSIZE = $02E4;
  CaptionPadX = 6;            // beside the widest text under a tool bar's images, in its button's box
  CaptionPadY = 10;           // over and under image and text together (Windows' own: 6)
  TBCDRF_NOBACKGROUND = $00400000;

  TB_GETITEMDROPDOWNRECT = WM_USER + 103;
  TVM_GETITEMSTATE = TV_FIRST + 39;

  Aligns: array[TAlignment] of Cardinal = (DT_LEFT, DT_RIGHT, DT_CENTER);

type
  // the pixels of a bitmap of PixelDC's, a row after the other from the top: $RRGGBB
  TPixels = array[0..MaxInt div SizeOf(Cardinal) - 1] of Cardinal;
  PPixels = ^TPixels;

  // a drawing made in a bitmap and copied in one piece
  TBuffer = record
    DC, Target: HDC;
    R: TRect;
    Bits: PPixels;             // of R's upper left corner, for GdiFlush first ...
    Stride: Integer;           // ... and how many pixels further the next row is
  end;
  // copied to the target, mixed with what is there by the pixels' opacity, or left out
  TBufferEnd = (beCopy, beMix, beDrop);

  // draws a window's border; R: the window's rectangle from 0, 0
  TDrawBorder = procedure(DC: HDC; const R: TRect) of object;

  // a control's window procedure hooked, owned by the control
  TThemeHook = class(TComponent)
  private
    FControl: TControl;
    FOldProc: TWndMethod;
    FColorsOnly: Boolean;        // for the themes with colours: idle in System ...
    FLeftOut: Boolean;           // ... and, but for a frame, while the control is left out of the theme (Dress)
    function IsIdle: Boolean;
  protected
    // the painter is another theme's; Resized: one with other sizes too, System after one with colours or the reverse
    procedure Renew(Resized: Boolean); virtual;
    procedure Take(var Message: TMessage); virtual;
    function TakeBarColor(const Message: TMessage): Boolean;
    procedure DrawListRow(var Message: TMessage; Ground: TColor; Items: TStrings; Mark: Integer = 0);
    procedure SendOld(DC: HDC; Msg: Cardinal; LParam: LPARAM = 0);
    procedure WndProc(var Message: TMessage); virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;
  TThemeHookClass = class of TThemeHook;

  // a form: its menus, and its controls hooked as it is shown first, those made later as they come
  TFormHook = class(TThemeHook)
  private
    FTaken: Boolean;             // its controls have the theme: from its first showing on
    FHidden: Boolean;            // shown, but not to be seen yet
    FAgain: Boolean;             // the theme it takes next comes after another one
    FRenew: Boolean;             // what has a window was told the colours of a former theme, hooked by it or not
    FResized: Boolean;           // the theme it takes next has other sizes than the one it had
    FNoted: Boolean;             // KeepSelection has run for a change of the DPI that is about to come ...
    FKept: Boolean;              // ... which has come: its are to be selected once more, by a timer
    FScaling: Boolean;           // the form handles a change of its DPI
    FLate: TList;                // controls that came after that, until TakeLate; nil: none came yet
    procedure TakeForm;
    procedure TakeAll(Control: TControl);
    procedure TakePart(Part: TComponent);
    procedure RenewPart(Part: TComponent);
    procedure TakeBack(Resized: Boolean);
    procedure GiveBack(Part: TComponent);
    procedure FitPart(Part: TComponent);
    procedure FitForm;
    procedure KeepSelection(Part: TComponent);
    procedure SelectAgain(Part: TComponent);
    procedure AddLate(Control: TControl);
    procedure TakeLate;
    procedure ShowPainted(var Message: TMessage);
    procedure ShowNow;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure WndProc(var Message: TMessage); override;
  public
    destructor Destroy; override;
  end;

  // the size of a tool bar's buttons, hooked before the bar is shown first
  TToolSizeHook = class(TThemeHook)
  protected
    procedure WndProc(var Message: TMessage); override;
  end;

  TToolBarHook = class(TThemeHook)
  private
    FHotArrow: Integer;          // the button whose drop-down arrow is under the mouse, -1 for none
    function ArrowRect(Index: Integer; out R: TRect): Boolean;
    procedure SetHotArrow(Index: Integer);
    procedure TrackArrow(X, Y: Integer);
    procedure DrawEdges(DC: HDC; const R: TRect);
    procedure SetBuffered;
    procedure FitRoom;
    function CaptionsBelow: Boolean;
  protected
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  // a control whose frame the painter draws, with the control's own ground inside the line: Windows gives a memo a
  // field's faint edge, and has a white pixel inside a list box's line, whatever the list's Color is
  TFrameHook = class(TThemeHook)
  private
    FActive: Boolean;            // the focus is in the control
    FRoom: Integer;              // what its window has for the frame: FrameSize as that was worked out
    procedure DrawFrame(DC: HDC; const R: TRect);
    procedure PaintFrame;
  protected
    function HasFrame: Boolean; virtual;
    function FrameSize: Integer; virtual;
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TListBoxHook = class(TFrameHook)
  private
    FStandard: Boolean;          // made owner-drawn here: its texts are drawn here too, without an OnDrawItem
    procedure DrawChecked(var Message: TMessage; Ground: TColor);
    procedure TakeClick(var Message: TWMMouse);
  protected
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TListViewHook = class(TFrameHook)
  private
    FDrawn: Boolean;             // the program draws nothing in this painting
    procedure FitMargins;
    procedure DrawMarks;
    procedure KeepImages;
    procedure DrawColumns(DC: HDC; Top, Bottom: Integer);
    procedure DrawRow(DC: HDC; Row: Integer; Selected, Hot: Boolean);
    function DrawHeader(var Message: TMessage): Boolean;
  protected
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  // the frame, and the selected rows with OwnControls
  TTreeViewHook = class(TFrameHook)
  private
    procedure SetBuffered;
    procedure DrawRow(DC: HDC; Item: HTREEITEM; const Row: TRect);
  protected
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  // a list, a tree or a grid: its ground while it is disabled, by its brush, which its frame and its scroll bars go by
  // too
  TPaneHook = class(TThemeHook)
  private
    procedure TakeGround;
  protected
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  // a control painted here alone, in one piece
  TPaintedHook = class(TThemeHook)
  private
    procedure LeaveCovered(DC, Target: HDC);
  protected
    procedure PaintOld(DC: HDC; Ground: TColor; Msg: Cardinal = WM_PAINT);
    procedure Paint(DC: HDC); virtual; abstract;
    procedure Finish(const B: TBuffer); virtual;      // what is left to do with the pixels
    function PaintsPart: Boolean; virtual;          // Paint and Finish read no pixels: what is not seen is left out
    procedure WndProc(var Message: TMessage); override;
  end;

  // A disabled rich edit. In a theme with colours it is painted as an enabled one, then made fainter: Windows gives it
  // the system's ground. In System, and left out of a theme, it stays Windows' own, but not as RAD Studio's VCL paints
  // it: that sets the system colours of the whole desktop meanwhile, to have its ground white
  TRichHook = class(TPaintedHook)
  private
    {$IFDEF UNICODE}
    FTold: HWND;                 // its window, once that has been told it is enabled
    {$ELSE}
    FZoom: Integer;              // the DPI FitZoom enlarged the texts for, 0: none
    procedure FitZoom;
    procedure PaintFainter(var Message: TMessage);
    {$ENDIF}
    function Fainter: Boolean;
    function Own: Boolean;
  protected
    {$IFDEF UNICODE}
    procedure Paint(DC: HDC); override;
    {$ENDIF}
    procedure Finish(const B: TBuffer); override;
    procedure WndProc(var Message: TMessage); override;
  end;

  // the grid's own painting, then its lines and its header's texts again
  TGridHook = class(TPaintedHook)
  protected
    procedure Paint(DC: HDC); override;
    procedure Finish(const B: TBuffer); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TStatusBarHook = class(TPaintedHook)
  protected
    procedure Paint(DC: HDC); override;
    procedure WndProc(var Message: TMessage); override;
  end;

  // one that is the ground of the controls on it, painted here only when Own says so
  TGroundHook = class(TPaintedHook)
  private
    FPainting: Boolean;
  protected
    function Own: Boolean; virtual; abstract;
    procedure PaintWhole(DC: HDC);
    function IsPlain(const R: TRect): Boolean; virtual;         // there is only its Color at R
    function PaintsPart: Boolean; override;
    procedure WndProc(var Message: TMessage); override;
  end;

  TTabsHook = class(TGroundHook)
  protected
    function Own: Boolean; override;
    procedure Paint(DC: HDC); override;
  end;

  // the VCL's painting, with the labels on the box, then the painter's frame and caption
  TGroupBoxHook = class(TGroundHook)
  protected
    function Own: Boolean; override;
    function IsPlain(const R: TRect): Boolean; override;
    procedure Paint(DC: HDC); override;
  end;

  TButtonHook = class(TThemeHook)
  protected
    procedure WndProc(var Message: TMessage); override;
  end;

  // a check box or a radio button: its mark is the painter's, and Windows would draw its text black in a dark theme
  TCheckHook = class(TPaintedHook)
  protected
    procedure Paint(DC: HDC); override;
    procedure WndProc(var Message: TMessage); override;
  end;

  // a TStaticText with OwnControls: on its parent's ground Windows draws its text black, a disabled one's with a white
  // edge
  TStaticHook = class(TPaintedHook)
  protected
    procedure Paint(DC: HDC); override;
    procedure WndProc(var Message: TMessage); override;
  end;

  // A page of a tab control, of one colour: its own with OwnControls, else that of Windows' style. The VCL has Windows
  // draw its ground, for which Delphi 7's has the form draw its own there first, and has all of a page, with every
  // control on it, painted anew at each size
  TPageHook = class(TThemeHook)
  private
    FKept: Boolean;              // the window class is without the styles that do the latter
    FGround: TColor;             // what Windows draws, clNone: not asked for yet
    function IsPlain: Boolean;
    function Ground(Anew: Boolean): TColor;
    procedure KeepPainted;
  protected
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  // a slider, whose thumb Windows draws blue, and its channel light
  TTrackHook = class(TThemeHook)
  protected
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  end;

  // a control painted by Windows, whose greys then become the theme's; a combo box or a date field gets the theme's
  // frame
  TTintedHook = class(TPaintedHook)
  private
    FActive: Boolean;            // it was painted with the focus, or its list open
    function IsActive: Boolean;
    function HasEdge: Boolean;
    procedure EnlargeSign(const B: TBuffer; const R: TRect; const Codes: array of Word; Size: Integer);
    procedure EnlargeSigns(const B: TBuffer);
  protected
    function Empty: TColor; virtual;      // what Windows leaves of the control
    procedure Change(Row: PPixels; Count: Integer); virtual;
    procedure Paint(DC: HDC); override;
    procedure Finish(const B: TBuffer); override;
    procedure WndProc(var Message: TMessage); override;
  end;

  // the height of a combo box on a tool bar, in every theme, and the text in the middle of that
  TToolComboHook = class(TPaintedHook)
  private
    FAround: Integer;            // the box's height without its field's, 0 before it has a window
    FDepth: Integer;             // messages at work, one inside another
    FSized: Boolean;             // one of them can have changed the box's height
    FKeeping: Boolean;           // KeepHeight is at work
    function DrawsRows: Boolean;
    function FieldHeight: Integer;
    procedure TakeAround;
    procedure KeepHeight;
    procedure TakeOwnHeight;
    procedure TakePlace(var Place: TWindowPos);
    procedure PlaceEdit;
    procedure Fit;
    function DrawsField: Boolean;
  protected
    procedure Paint(DC: HDC); override;
    procedure Finish(const B: TBuffer); override;
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TDropList = class;

  // a combo box: painted into a bitmap Windows would show its field selected while it has the focus
  TComboHook = class(TTintedHook)
  private
    FPainting: Boolean;
    FField: TDrawItemStruct;     // of a field the program draws, kept until the rest is tinted (hwndItem 0: none)
    FList: TDropList;            // nil without a window
    procedure TakeList;
  protected
    procedure Paint(DC: HDC); override;
    procedure Finish(const B: TBuffer); override;
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

  // one Windows has no dark style for: in a dark theme its lightness is turned round too
  TTurnedHook = class(TTintedHook)
  private
    procedure FitFont;
  protected
    function Empty: TColor; override;
    procedure Change(Row: PPixels; Count: Integer); override;
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  // In a theme with colours: a control's scroll bars and the corner between them, each drawn in a window of its own
  // that lies over it, beside the control's: Windows paints a bar whenever it likes to, but not where another window
  // lies. The mouse goes through to the bar, which scrolls as ever
  TBarKind = (dbVertical, dbHorizontal, dbCorner);
  TBarPart = (bpNone, bpFirst, bpThumb, bpLast);     // under the mouse: the arrow at the start, the one at the end
  TBarCovers = class
  private
    FControl: TWinControl;
    FBars: array[TBarKind] of record
      Wnd: HWND;                 // 0: not needed yet, or gone with the parent's window
      Info: TScrollBarInfo;
      Hot: TBarPart;
    end;
    FGround: TColor;             // Ground, as the windows were painted last
    FSeen: Boolean;              // one of the windows can be shown
    FFollowing: Boolean;         // Follow is at work: what it does sends messages it would be called for
    FHeld: Boolean;              // a mouse button is down on a bar: what is under the mouse stays so
    FOff: Boolean;               // the bars are Windows' own: in System, and of a control left out of the theme
    function Ground: TColor;
    function Find(Kind: TBarKind; Style: Longint; out Info: TScrollBarInfo): Boolean;
    procedure Paint(Kind: TBarKind; DC: HDC; const Info: TScrollBarInfo);
    procedure PaintWindow(Wnd: HWND; DC: HDC);
    procedure SetHot(Kind: TBarKind; X, Y: Integer);
    procedure ClearHot;
  protected
    function Window: HWND; virtual;       // whose bars they are, 0 for none yet
  public
    constructor Create(Control: TWinControl);
    destructor Destroy; override;
    // the windows shown, moved and painted as the bars are now; Raised: the control's place among its neighbours is
    // another one
    procedure Follow(Raised: Boolean = False); virtual;
    procedure BeforeMessage(var Message: TMessage);
    procedure AfterMessage(var Message: TMessage);
  end;

  // A combo box's list, which is no control: dropped down it is a window of the desktop's. Its line and its rows are
  // the theme's, its scroll bars covered as all others
  TDropList = class(TBarCovers)
  private
    FList: HWND;
    FProc, FOldProc: Pointer;    // the list's window procedure, and the one it had
    FOwnRows: Boolean;           // the program draws none of its rows: they are drawn here
    function CallOld(Msg: UINT; WParam: WPARAM; LParam: LPARAM): LRESULT;
    procedure PassOn(var Message: TMessage);
    procedure DrawEdge(DC: HDC; const R: TRect);
    procedure PaintRows(DC: HDC);
    procedure Quietly(var Message: TMessage);
    procedure WndProc(var Message: TMessage);
  protected
    function Window: HWND; override;
  public
    constructor Create(Combo: TWinControl; List: HWND);
    destructor Destroy; override;
    procedure Follow(Raised: Boolean = False); override;
  end;

  // over the control's other hooks: its scroll bars, in a dark theme Windows' dark style for its window, and the system
  // colours it is given while it handles a message
  TDressHook = class(TThemeHook)
  private
    FBars: TBarCovers;           // nil for a form, and for what has no window
    FDarkStyle: Boolean;         // its window has Windows' dark style
    procedure SetStyle;
  protected
    procedure Renew(Resized: Boolean); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

  // the frame alone, on a panel with bsSingle
  TPanelHook = class(TFrameHook)
  protected
    function HasFrame: Boolean; override;
    function FrameSize: Integer; override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  // the raised and sunken edges of a panel, which the VCL draws on two sides each in another colour: a frame instead
  TPanelEdgeHook = class(TPaintedHook)
  protected
    procedure Paint(DC: HDC); override;
    procedure WndProc(var Message: TMessage); override;
  end;

  // the same of a TBevel, whose lines alone are the theme's too
  TBevelHook = class(TThemeHook)
  protected
    procedure WndProc(var Message: TMessage); override;
  end;

  // one whose caption the VCL paints in the system's colours
  TCaptionHook = class(TThemeHook)
  protected
    procedure PaintIn(var Message: TMessage; Ink, Light, Shade: TColor);
  end;

  // a TBitBtn or a TSpeedButton: the VCL paints it, by Windows' style of a push button, which DrawPart draws
  TOwnButtonHook = class(TCaptionHook)
  protected
    procedure WndProc(var Message: TMessage); override;
  end;

  // a label, which the VCL draws raised while it is disabled
  TLabelHook = class(TCaptionHook)
  protected
    procedure WndProc(var Message: TMessage); override;
  end;

  // every popup menu of the program, one made later too, is drawn here
  TThemePopupList = class(TPopupList)
  protected
    procedure Notify(Ptr: Pointer; Action: TListNotification); override;
    procedure WndProc(var Message: TMessage); override;
  end;

  // a colour a control had of its own, and the one the theme has given it, clNone for none; OfParent: its own one is
  // its parent's
  TOwnColor = record
    Own, Given: TColor;
    OfParent: Boolean;
  end;

  // On each control of a form with the theme: what it had of its own before the theme gave it something else, which is
  // taken back for another theme. What the program has changed since stays
  TOwnLook = class(TComponent)
  private
    FTaken: Boolean;                     // the control has its hooks
    FColor, FInk: TOwnColor;             // its Color, that of its font
    FSize: TPoint;                       // SizeOfLook's ...
    FDpi: Integer;                       // ... with the form laid out for this DPI, 0: it has its own
    FFitted, FFittedDpi: Integer;        // the width FitWidth gave last, and for which DPI
    FBorder, FBorderDpi: Integer;        // BorderOf's, for this DPI; 0: not asked for yet
    FBorderGiven: Integer;               // what FitBorder made of it
    FStyle: Integer;                     // StyleOfLook's, -1: it has its own
    FSelected: LRESULT;                  // what was selected in a combo box's text: TFormHook.KeepSelection
    procedure TakeBack(Resized: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
  end;

  // the image lists this unit remembers, as long as they are there
  TKnownImages = class(TComponent)
  private
    FFor, FDisabled: TCustomImageList;   // a tool bar's images and those it has for disabled buttons
    procedure Pair(List, Disabled: TCustomImageList);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

  // an item of ThemeUi_FillMenu's: a theme, with its colours in the place of an image, or a setting
  TThemeItem = class(TMenuItem)
  private
    FGround, FAccent: TColor;            // clNone: a theme without colours of its own, or none
    FTheme: string;                      // '' for a setting ...
    FOption: TThemeOption;               // ... which is this one
    FOnApply: TApplyThemeEvent;
    function InUse: Boolean;
    procedure DrawSwatch(DC: HDC; const R: TRect);
  public
    destructor Destroy; override;
    procedure Click; override;
    procedure InitiateAction; override;
  end;

  TMenuItemAccess = class(TMenuItem);
  TControlAccess = class(TControl);
  TWinControlAccess = class(TWinControl);
  TPanelAccess = class(TCustomPanel);
  TTreeViewAccess = class(TCustomTreeView);
  TGridAccess = class(TCustomGrid);
  TFormAccess = class(TCustomForm);

{$IFNDEF UNICODE}
type
  LONG_PTR = Longint;

function GetWindowLongPtr(Wnd: HWND; Index: Integer): LONG_PTR;
begin
  Result := GetWindowLong(Wnd, Index);
end;

function SetWindowLongPtr(Wnd: HWND; Index: Integer; Value: LONG_PTR): LONG_PTR;
begin
  Result := SetWindowLong(Wnd, Index, Value);
end;

function SetWindowLongPtrW(Wnd: HWND; Index: Integer; Value: LONG_PTR): LONG_PTR;
begin
  Result := SetWindowLongW(Wnd, Index, Value);
end;
{$ENDIF}

const
  LastSysColor = 30;           // COLOR_MENUBAR
  ByOpacity: TBlendFunction = (BlendOp: AC_SRC_OVER; BlendFlags: 0; SourceConstantAlpha: 255;
    AlphaFormat: 1 {AC_SRC_ALPHA});
  WindowsGround = $28;         // the grey that stands for the ground of Windows' dark styles
  ComboGround = $383838;       // that of its combo box ...
  FieldGrounds: array[Boolean] of TColor = (ComboGround, $333333);   // ... and of its field; True: csDropDownList
  DarkStyle = 'DarkMode_Explorer';               // Windows' dark styles, which no document tells: the usual one ...
  DarkBarStyle = 'DarkMode_DarkTheme';           // ... and that of a progress bar
  StyleLib = 'uxtheme.dll';    // Windows' styles
  TaskProp = 'ThemeUi.Task';   // of a task dialog's windows: the window procedure each had

type
  // the classes of Windows' styles whose data are remembered: of check boxes and buttons, of flat buttons, of a task
  // dialog's parts, of its texts
  TPartClass = (pcButton, pcToolBar, pcTask, pcTaskText);

var
  SysColors: array[0..LastSysColor] of TColor;   // in the place of Windows', which clNone leaves
  LightNow: Boolean;           // a control left out of the theme handles a message: Windows' colours
  WindowsSysColor: function(Index: Integer): DWORD; stdcall;          // GetSysColor and GetSysColorBrush, as they
  WindowsSysBrush: function(Index: Integer): HBRUSH; stdcall;         // are; nil: the program calls them itself
  WindowsFocusRect: function(DC: HDC; const R: TRect): BOOL; stdcall;
  Dots: HBRUSH;                // black and white squares for ThemeFocusRect (NeedDots) ...
  DotSize: Integer;            // ... and how large each is
  PartData: array of record    // IsData's
    Data: HTHEME;              // 0: the place is free
    Kind: TPartClass;
    Count: Integer;            // how often it is open: Windows gives one handle for the same data
  end;
  TaskWnd: HWND;               // the window of a task dialog that handles a message, 0 for none
  OwnButton: TControl;         // the TBitBtn or TSpeedButton that paints itself, nil for none
  WindowsThemeData: function(Wnd: HWND; Classes: LPCWSTR): HTHEME; stdcall;   // OpenThemeData
  WindowsCloseData: function(Data: HTHEME): HRESULT; stdcall;                 // CloseThemeData
  WindowsDrawPart: function(Data: HTHEME; DC: HDC; Part, State: Integer; const R: TRect; Clip: PRect): HRESULT;
    stdcall;                   // DrawThemeBackground
  WindowsPartColor: function(Data: HTHEME; Part, State, Prop: Integer; out Color: COLORREF): HRESULT;
    stdcall;                   // GetThemeColor
  // what the parts of a task dialog need too: OpenThemeDataForDpi, DrawThemeBackgroundEx, DrawThemeText,
  // DrawThemeTextEx, GetThemeColor (nil: they are left as Windows has them)
  WindowsThemeDataForDpi: function(Wnd: HWND; Classes: LPCWSTR; Dpi: UINT): HTHEME; stdcall;
  ControlsThemeData: function(Wnd: HWND; Classes: LPCWSTR): HTHEME; stdcall;  // OpenThemeData, as comctl32.dll calls it
  WindowsDrawPartEx: function(Data: HTHEME; DC: HDC; Part, State: Integer; const R: TRect; Options: Pointer): HRESULT;
    stdcall;
  WindowsDrawText: function(Data: HTHEME; DC: HDC; Part, State: Integer; Text: LPCWSTR; Count: Integer;
    Flags, Flags2: DWORD; const R: TRect): HRESULT; stdcall;
  WindowsDrawTextEx: function(Data: HTHEME; DC: HDC; Part, State: Integer; Text: LPCWSTR; Count: Integer;
    Flags: DWORD; const R: TRect; Options: Pointer): HRESULT; stdcall;
  WindowsThemeColor: function(Data: HTHEME; Part, State, Prop: Integer; out Color: COLORREF): HRESULT; stdcall;
  TasksBegun: Boolean;         // BeginTasks has run
  {$IFNDEF UNICODE}
  WindowsProcAddress: function(Module: HMODULE; Name: PAnsiChar): Pointer; stdcall;    // GetProcAddress
  {$ENDIF}
  WindowsMessageBoxA: function(Wnd: HWND; Text, Caption: PAnsiChar; Flags: UINT): Integer; stdcall;
  WindowsMessageBoxW: function(Wnd: HWND; Text, Caption: PWideChar; Flags: UINT): Integer; stdcall;
  Excluded: array of TControlClass;              // ThemeUi_Exclude's
  Tints: array[0..2, Byte] of Byte;              // red, green and blue of the theme for each grey of Windows'
  KnownImages: TKnownImages;

  Brushes: array of record     // BrushOf's
    Color: TColor;
    Handle: HBRUSH;
  end;
  Buffers: array of record     // BeginBuffer's bitmaps, one for each drawing begun inside another
    DC: HDC;
    Bits: PPixels;
    Width, Height: Integer;
  end;
  BuffersUsed: Integer;
  Fonts: array of record       // KeptFont's
    Face: string;
    Height, Weight: Integer;
    ClearType: Boolean;
    Handle: HFONT;
  end;
  MenuFonts: array[Boolean] of TFont;   // MenuFont's; True: the bold one
  // Of Windows 10 and 8.1, nil in an older one: GetDpiForWindow, GetSystemMetricsForDpi, GetDpiForMonitor
  WindowDpi: function(Wnd: HWND): UINT; stdcall;
  MetricsForDpi: function(Index: Integer; Dpi: UINT): Integer; stdcall;
  MonitorDpi: function(Monitor: THandle; Kind: Integer; out X, Y: UINT): HRESULT; stdcall;
  // of Windows 10, nil in an older one: AdjustWindowRectExForDpi
  FrameForDpi: function(var R: TRect; Style: DWORD; Menu: BOOL; ExStyle: DWORD; Dpi: UINT): BOOL; stdcall;
  BarAtWork: TControl;         // the tool bar that handles a message, nil for none: see ControlMetric
  LateMessage: UINT;           // to a form: what waits for it, controls for TFormHook.TakeLate
  // of Windows 8.1, nil in an older one: LogicalToPhysicalPointForPerMonitorDPI
  ScreenPoint: function(Wnd: HWND; var P: TPoint): BOOL; stdcall;
  WindowsBuild: DWORD;         // Windows' build number: 10240 is the first Windows 10
  LargeCaptions: Boolean = True;   // ThemeUi_SetCaptions'
  PanesTinted: Boolean = True;     // ThemeUi_SetTint's
  WindowBorder: Boolean = True;    // ThemeUi_SetBorder's
  ThemedTasks: Boolean = True;     // ThemeUi_SetMessageDialogs's
  AskedTheme: string;              // the one in use, or on its way; '' too when there is another one of that name now
  AskedTint: Boolean;              // the PanesTinted it was asked for with
  CreationHook: HHOOK;         // the thread's window creation, for the forms' and the menus' windows
  MenuOldProc: Pointer;        // the menus' window class's procedure
  BarOpen: Boolean;            // a menu of a menu bar is open ...
  BarItem: TRect;              // ... under this item (screen)
  BarShift: TPoint;            // ... whose text begins so far right of it, but for BarPadX; BarDrop at the form's DPI

// Color in the place of Windows' system colours Indexes; with clNone they stay as they are
procedure TakeColor(const Indexes: array of Integer; Color: TColor);
var
  I: Integer;
begin
  if Color = clNone then Exit;
  Color := ColorToRGB(Color);
  for I := Low(Indexes) to High(Indexes) do SysColors[Indexes[I]] := Color;
end;

// A moved towards B by T, 0 to 1
function Blend(A, B: TColor; T: Single): TColor;
begin
  A := ColorToRGB(A);
  B := ColorToRGB(B);
  Result := RGB(Round(GetRValue(A) + (GetRValue(B) - GetRValue(A)) * T),
    Round(GetGValue(A) + (GetGValue(B) - GetGValue(A)) * T),
    Round(GetBValue(A) + (GetBValue(B) - GetBValue(A)) * T));
end;

// a ground for light text
function IsDark(Ground: TColor): Boolean;
begin
  Ground := ColorToRGB(Ground);
  Result := 3 * GetRValue(Ground) + 6 * GetGValue(Ground) + GetBValue(Ground) < 10 * 128;
end;

// black or white, whichever is seen on Ground
function InkOn(Ground: TColor): TColor;
const
  Inks: array[Boolean] of TColor = (clBlack, clWhite);
begin
  Result := Inks[IsDark(Ground)];
end;

// what lies on Ground in its ink, by its opacity
function Inked(Ground: TColor; Opacity: Single): TColor;
begin
  Result := Blend(Ground, InkOn(Ground), Opacity);
end;

function CaptionColor(Control: TControl; Ground: TColor): TColor; forward;
function CaptionFlags(Control: TWinControl): Cardinal; forward;
function FocusShown(Control: TWinControl): Boolean; forward;
function HasColor(Ground: TColor): Boolean; forward;
function PixelDC(W, H: Integer; out Bits: PPixels): HDC; forward;
procedure FreeWithBitmap(DC: HDC); forward;
procedure RoundBox(DC: HDC; const R: TRect; Inside, Edge, Outside: TColor; Line: Integer = 1); forward;
function SetDwmValue(Wnd: HWND; Attribute, Value: DWORD): Boolean; forward;
procedure TurnPixels(Bits: PPixels; Count: Integer; Opaque: Boolean); forward;
function Tint(Color: TColor): TColor; forward;
procedure TintPixels(Bits: PPixels; Count: Integer; Opaque: Boolean; Accent: TColor); forward;
procedure PartButtonColors(State: Integer; out Outside, Inside, Edge, Ink: TColor); forward;
function DrawPart(Data: HTHEME; DC: HDC; Part, State: Integer; const R: TRect; Clip: PRect): HRESULT; stdcall; forward;
function PartOf(Owner: TComponent; Part: TComponentClass): TComponent; forward;
function OwnColorOf(Control: TControl): TColor; forward;
function TasksThemed: Boolean; forward;
function ScaledFor(Control: TControl; Size: Integer): Integer; forward;
function IsExcluded(Control: TControl): Boolean; forward;
function LaidOutFor(Control: TControl): Integer; forward;
procedure ResizeWindow(Form: TCustomForm; Style: Longint; Width, Height: Integer); forward;
function ImagesFor(List: TCustomImageList; Turned: Boolean; Dpi: Integer): TCustomImageList; forward;

procedure Fill(DC: HDC; const R: TRect; Color: TColor);
begin
  SetBkColor(DC, ColorToRGB(Color));
  ExtTextOut(DC, 0, 0, ETO_OPAQUE, @R, nil, 0, nil);
end;

// R filled with Inside, with an edge of Line px
procedure FillBox(DC: HDC; const R: TRect; Inside, Edge: TColor; Line: Integer = 1);
begin
  Fill(DC, R, Edge);
  Fill(DC, Rect(R.Left + Line, R.Top + Line, R.Right - Line, R.Bottom - Line), Inside);
end;

// what is drawn next is seen in R alone, or only Outside it, until RestoreDC with the result
function ClipTo(DC: HDC; const R: TRect; Outside: Boolean = False): Integer;
begin
  Result := SaveDC(DC);
  if Outside then ExcludeClipRect(DC, R.Left, R.Top, R.Right, R.Bottom)
  else IntersectClipRect(DC, R.Left, R.Top, R.Right, R.Bottom);
end;

// ... or in a ring along R's edges alone, Width px wide
function ClipRing(DC: HDC; R: TRect; Width: Integer): Integer;
begin
  InflateRect(R, -Width, -Width);
  Result := ClipTo(DC, R, True);
end;

// a brush of Color that nobody frees: Windows' own of a system colour, else one kept until the program ends
function BrushOf(Color: TColor): HBRUSH;
var
  I: Integer;
begin
  if Color < 0 then
  begin
    Result := GetSysColorBrush(Color and $FF);
    Exit;
  end;
  I := 0;
  while (I < Length(Brushes)) and (Brushes[I].Color <> Color) do Inc(I);
  if I = Length(Brushes) then
  begin
    SetLength(Brushes, I + 1);
    Brushes[I].Color := Color;
    Brushes[I].Handle := CreateSolidBrush(Color);
  end;
  Result := Brushes[I].Handle;
end;

procedure TextLines(DC: HDC; const S: string; R: TRect; Flags: Cardinal; Color: TColor);
begin
  SetTextColor(DC, ColorToRGB(Color));
  SetBkMode(DC, TRANSPARENT);
  DrawText(DC, PChar(S), Length(S), R, Flags);
end;

// one line in the middle of R's height
procedure Text(DC: HDC; const S: string; const R: TRect; Flags: Cardinal; Color: TColor);
begin
  TextLines(DC, S, R, Flags or DT_SINGLELINE or DT_VCENTER, Color);
end;

// One line with its capitals in the middle of R's height, as the signs beside it are. DT_VCENTER has the font's cell
// there, whose room over the capitals is larger than that under them: the larger the font, the lower is its text. An
// odd pixel is over the capitals, so that they end where a sign one pixel higher does
procedure CapitalText(DC: HDC; const S: string; R: TRect; Flags: Cardinal; Color: TColor);
var
  TM: TTextMetric;
  Capital: TGlyphMetrics;
  Same: TMat2;
begin
  FillChar(Same, SizeOf(Same), 0);
  Same.eM11.value := 1;
  Same.eM22.value := 1;
  GetTextMetrics(DC, TM);
  // a font without outlines has no such metrics
  if GetGlyphOutline(DC, Ord('H'), GGO_METRICS, Capital, 0, nil, Same) = GDI_ERROR then
  begin
    Text(DC, S, R, Flags, Color);
    Exit;
  end;
  R.Top := (R.Top + R.Bottom + Integer(Capital.gmBlackBoxY) + 1) div 2 - TM.tmAscent;
  TextLines(DC, S, R, Flags or DT_SINGLELINE, Color);
end;

// the dotted line of the keyboard's focus, by ThemeFocusRect in a theme with colours
procedure FocusLine(DC: HDC; const R: TRect);
begin
  SetTextColor(DC, 0);
  SetBkColor(DC, $FFFFFF);
  DrawFocusRect(DC, R);
end;

// Wnd gets WM_NCMOUSELEAVE once
procedure TrackLeave(Wnd: HWND);
var
  Track: Windows.TTrackMouseEvent;
begin
  Track.cbSize := SizeOf(Track);
  Track.dwFlags := TME_LEAVE or $10 {TME_NONCLIENT};
  Track.hwndTrack := Wnd;
  Track.dwHoverTime := 0;
  TrackMouseEvent(Track);
end;

// S in DC's font, with the DT_ flags of its drawing
function TextWidth(DC: HDC; const S: string; Flags: Cardinal): Integer;
var
  R: TRect;
begin
  R := Rect(0, 0, 0, 0);
  if S <> '' then DrawText(DC, PChar(S), Length(S), R, DT_CALCRECT or DT_SINGLELINE or Flags);
  Result := R.Right;
end;

function TextHeight(DC: HDC): Integer;
var
  TM: TTextMetric;
begin
  GetTextMetrics(DC, TM);
  Result := TM.tmHeight;
end;

// that of a text in Font
function LineHeight(Font: TFont): Integer;
var
  DC: HDC;
begin
  DC := GetDC(0);
  SelectObject(DC, Font.Handle);
  Result := TextHeight(DC);
  ReleaseDC(0, DC);
end;

// a font Height px high, kept until the program ends
function KeptFont(const Face: string; Height, Weight: Integer; ClearType: Boolean = True): HFONT;
const
  Qualities: array[Boolean] of DWORD = (ANTIALIASED_QUALITY, 5 {CLEARTYPE_QUALITY});
var
  I: Integer;
begin
  I := 0;
  while (I < Length(Fonts)) and ((Fonts[I].Height <> Height) or (Fonts[I].Weight <> Weight) or
    (Fonts[I].ClearType <> ClearType) or (Fonts[I].Face <> Face)) do Inc(I);
  if I = Length(Fonts) then
  begin
    SetLength(Fonts, I + 1);
    Fonts[I].Face := Face;
    Fonts[I].Height := Height;
    Fonts[I].Weight := Weight;
    Fonts[I].ClearType := ClearType;
    Fonts[I].Handle := CreateFont(-Height, 0, 0, 0, Weight, 0, 0, 0, DEFAULT_CHARSET, OUT_DEFAULT_PRECIS,
      CLIP_DEFAULT_PRECIS, Qualities[ClearType], DEFAULT_PITCH, PChar(Face));
  end;
  Result := Fonts[I].Handle;
end;

// a sign of Windows 10 and 11's icon font in the middle of R, Height px high; ClearType: its edges are in colours
procedure Glyph(DC: HDC; Code: Word; Height: Integer; R: TRect; Color: TColor; ClearType: Boolean = True);
var
  Old: HFONT;
  W: WideChar;
begin
  Old := SelectObject(DC, KeptFont('Segoe MDL2 Assets', Height, FW_NORMAL, ClearType));
  SetBkMode(DC, TRANSPARENT);
  SetTextColor(DC, ColorToRGB(Color));
  W := WideChar(Code);
  DrawTextW(DC, @W, 1, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  SelectObject(DC, Old);
end;

// a drawing of R on Target begun, on Result.DC with Target's coordinates, and copied to it by EndBuffer. The bitmap is
// one kept, as large as the largest drawing so far, with an earlier one still in it: all of R is to be drawn
function BeginBuffer(Target: HDC; const R: TRect): TBuffer;
begin
  if BuffersUsed = Length(Buffers) then SetLength(Buffers, BuffersUsed + 1);
  with Buffers[BuffersUsed] do
  begin
    if (DC = 0) or (R.Right - R.Left > Width) or (R.Bottom - R.Top > Height) then
    begin
      Width := Max(R.Right - R.Left, Width);
      Height := Max(R.Bottom - R.Top, Height);
      if DC <> 0 then FreeWithBitmap(DC);
      DC := PixelDC(Max(Width, 1), Max(Height, 1), Bits);
    end;
    Result.DC := DC;
    Result.Bits := Bits;
    Result.Stride := Max(Width, 1);
  end;
  Inc(BuffersUsed);
  Result.Target := Target;
  Result.R := R;
  SaveDC(Result.DC);
  SetWindowOrgEx(Result.DC, R.Left, R.Top, nil);
end;

procedure EndBuffer(const B: TBuffer; How: TBufferEnd = beCopy);
begin
  with B, B.R do
    case How of
      beCopy: BitBlt(Target, Left, Top, Right - Left, Bottom - Top, DC, Left, Top, SRCCOPY);
      beMix: AlphaBlend(Target, Left, Top, Right - Left, Bottom - Top, DC, Left, Top, Right - Left, Bottom - Top,
        ByOpacity);
    end;
  RestoreDC(B.DC, 1);          // as it was made: none of the drawing's fonts stays in it
  Dec(BuffersUsed);
end;

// the pixels of B's row Y, from 0 on
function RowOf(const B: TBuffer; Y: Integer): PPixels;
begin
  Result := @B.Bits[Y * B.Stride];
end;

// a TColor as a pixel, and back
function Swapped(Color: Integer): Integer;
begin
  Result := RGB(GetBValue(Color), GetGValue(Color), GetRValue(Color));
end;

// what B has in R, drawn on the ground From, on Ground instead, and as far from it as Strength says, 0 to 1
procedure ChangeGround(const B: TBuffer; R: TRect; From, Ground: TColor; Strength: Single);
var
  New: array[0..2, Byte] of Byte;   // blue, green and red, as a pixel has them
  I, K, X, Y, Was, Wanted: Integer;
  Row: PPixels;
begin
  if not IntersectRect(R, R, B.R) then Exit;
  From := ColorToRGB(From);
  Ground := ColorToRGB(Ground);
  for K := 0 to 2 do
  begin
    Was := (From shr (16 - 8 * K)) and $FF;
    Wanted := (Ground shr (16 - 8 * K)) and $FF;
    for I := 0 to 255 do New[K, I] := EnsureRange(Round(Wanted + (I - Was) * Strength), 0, 255);
  end;
  GdiFlush;                    // the pixels are there
  for Y := R.Top - B.R.Top to R.Bottom - B.R.Top - 1 do
  begin
    Row := RowOf(B, Y);
    for X := R.Left - B.R.Left to R.Right - B.R.Left - 1 do
      Row[X] := New[0, Row[X] and $FF] or New[1, (Row[X] shr 8) and $FF] shl 8 or
        New[2, (Row[X] shr 16) and $FF] shl 16;
  end;
end;

// the client area of the window Wnd and (Window) all of it, both from the window's corner, as GetWindowDC draws
function ClientPlace(Wnd: HWND; out Window: TRect): TRect;
begin
  GetWindowRect(Wnd, Window);
  Windows.GetClientRect(Wnd, Result);
  MapWindowPoints(Wnd, 0, Result, 2);
  OffsetRect(Result, -Window.Left, -Window.Top);
  OffsetRect(Window, -Window.Left, -Window.Top);
end;

function ThemeUi_AtDpi(Size, Dpi: Integer): Integer;
begin
  Result := MulDiv(Size, Dpi, 96);
end;

function ThemeUi_DpiOf(Wnd: HWND): Integer;
begin
  Result := 0;
  if Assigned(WindowDpi) then Result := WindowDpi(Wnd);
  if Result = 0 then Result := Screen.PixelsPerInch;
end;

// that of the monitor at P
function DpiAt(const P: TPoint): Integer;
var
  X, Y: UINT;
begin
  if Assigned(MonitorDpi) and (MonitorDpi(Screen.MonitorFromPoint(P).Handle, 0, X, Y) = S_OK) then Result := Y
  else Result := Screen.PixelsPerInch;
end;

// GetSystemMetrics, which tells those for the system's DPI alone, for Dpi
function MetricAt(Index, Dpi: Integer): Integer;
begin
  if Assigned(MetricsForDpi) then Result := MetricsForDpi(Index, Dpi) else Result := GetSystemMetrics(Index);
end;

// the border of the window Wnd drawn by Draw: Width px all round, or with 0 all but its client area
procedure PaintBorder(Wnd: HWND; Width: Integer; Draw: TDrawBorder);
var
  DC: HDC;
  R, C: TRect;
  B: TBuffer;
begin
  C := ClientPlace(Wnd, R);
  if Width > 0 then
  begin
    C := R;
    InflateRect(C, -Width, -Width);
  end;
  DC := GetWindowDC(Wnd);
  ExcludeClipRect(DC, C.Left, C.Top, C.Right, C.Bottom);
  B := BeginBuffer(DC, R);
  ExcludeClipRect(B.DC, C.Left, C.Top, C.Right, C.Bottom);   // Draw fills all of R
  Draw(B.DC, R);
  EndBuffer(B);
  ReleaseDC(Wnd, DC);
end;

// a control is about to be drawn by the program
function IsCustomDraw(const Message: TMessage): Boolean;
begin
  Result := (Message.Msg = CN_NOTIFY) and (TWMNotify(Message).NMHdr^.code = NM_CUSTOMDRAW);
end;

// Windows is about to draw all of Control: B is begun for it, and Windows draws nothing. Nothing is asked of Control at
// another message: one that comes as its window is destroyed would have the VCL make a new one
function TakeDraw(Control: TControl; var Message: TMessage; out B: TBuffer): Boolean;
var
  CD: PNMCustomDraw;
begin
  CD := PNMCustomDraw(TWMNotify(Message).NMHdr);
  Result := IsCustomDraw(Message) and (CD^.dwDrawStage = CDDS_PREPAINT);
  if not Result then Exit;
  B := BeginBuffer(CD^.hdc, Control.ClientRect);
  Message.Result := CDRF_SKIPDEFAULT;
end;

{ TThemePainter }

constructor TThemePainter.Create(const Theme: string);
begin
  inherited Create;
  FTheme := Theme;
  FListLine := clNone;
  MenuColor := clWindow;
  BarColor := clWindow;
  TextColor := clMenuText;
  KeyColor := clMenuText;
  GrayColor := clGrayText;
  DisabledColor := clBtnFace;
  Accent := clHighlight;
  BarTextColor := TextColor;
  BarGrayColor := GrayColor;
  BarAccent := Accent;
  HeaderColor := Blend(clWindow, clHighlight, 0.08);
  Gutter := 26;
  TextX := 32;
  LineX := 28;
  ArrowRoom := 24;
  KeyRoom := 24;
  BoxStrong := True;
  CheckBoxed := True;
  CheckHeight := 16;
  CheckInset := 2;
  ItemPad := 7;
  LineHeight := 9;
  BarPadX := 10;
  BarPadY := 6;
  GrayInactive := True;
  ThemeArrows := True;
  ArrowColor := clBtnText;
  PressedStrong := True;
  StatusLines := True;
  FrameWidth := 1;
end;

function TThemePainter.OnBar(Ground: TColor): Boolean;
begin
  Result := IsDark(Ground) <> FDark;
end;

function TThemePainter.TextOn(Ground: TColor): TColor;
begin
  if OnBar(Ground) then Result := BarTextColor else Result := TextColor;
end;

function TThemePainter.GrayOn(Ground: TColor): TColor;
begin
  if OnBar(Ground) then Result := BarGrayColor else Result := GrayColor;
end;

function TThemePainter.AccentOn(Ground: TColor): TColor;
begin
  if OnBar(Ground) then Result := BarAccent else Result := Accent;
end;

procedure TThemePainter.Adapt(Form: TCustomForm; Control: TControl);
begin
end;

function TThemePainter.TakeMessage(Form: TCustomForm; var Message: TMessage): Boolean;
begin
  Result := False;
end;

procedure TThemePainter.FormMessage(Form: TCustomForm; var Message: TMessage);
begin
  if (Message.Msg = WM_THEMECHANGED) or (Message.Msg = WM_SYSCOLORCHANGE) then FListLine := clNone;
end;

// an edge of the accent colour darkened round a tint of it
procedure TThemePainter.Box(DC: HDC; const R: TRect; Strong: Boolean; Ground: TColor; Disabled: Boolean);
const
  Tint: array[Boolean] of Single = (0.12, 0.25);
begin
  FillBox(DC, R, Blend(Ground, clHighlight, Tint[Strong] * Opacity[Disabled]),
    Blend(Ground, Blend(clBtnText, clHighlight, 0.7), Opacity[Disabled]));
end;

procedure TThemePainter.ArrowBox(DC: HDC; const R: TRect; Ground: TColor);
begin
  Box(DC, R, False, Ground);
end;

procedure TThemePainter.Row(DC: HDC; const R: TRect; Ground, Ink: TColor);
begin
  Box(DC, R, True, Ground);
end;

// open: a frame open at the bottom towards its menu; under the mouse: the accent box
procedure TThemePainter.MenuBarItem(DC: HDC; const R: TRect; Open: Boolean);
begin
  if Open then
  begin
    Fill(DC, R, clBtnShadow);
    Fill(DC, Rect(R.Left + 1, R.Top + 1, R.Right - 1, R.Bottom), MenuColor);
  end
  else
    Box(DC, R, False, BarColor);
end;

// the shadow is Windows' own: a theme with colours takes it from the window class
procedure TThemePainter.MenuMessage(Wnd: HWND; Msg: UINT; LParam: LPARAM);
begin
  if Msg = WM_CREATE then SetClassLong(Wnd, GCL_STYLE, GetClassLong(Wnd, GCL_STYLE) or CS_DROPSHADOW);
end;

procedure TThemePainter.TaskMessage(Wnd: HWND; Msg: UINT; WParam: WPARAM);
begin
end;

// the top edge of a menu's frame under the open bar item in the menu's ground: the item's frame goes on into the menu
procedure TThemePainter.MenuFrame(DC: HDC; Wnd: HWND);
var
  W: TRect;
  L, R: Integer;
begin
  if not BarOpen then Exit;
  GetWindowRect(Wnd, W);
  if Abs(W.Top - BarItem.Bottom) > 1 then Exit;   // a submenu, or a menu elsewhere
  L := Max(BarItem.Left + 1, W.Left + 1);
  R := Min(BarItem.Right - 1, W.Right - 1);
  if R > L then Fill(DC, Rect(L - W.Left, 0, R - W.Left, 1), MenuColor);
end;

// a solid triangle, 7 px wide and 4 deep at 96 dpi
procedure TThemePainter.Arrow(DC: HDC; X, Y: Integer; Down: Boolean; Color: TColor; Dpi: Integer);
var
  I, Deep, Start: Integer;
begin
  Deep := ThemeUi_AtDpi(4, Dpi);
  Start := -(Deep div 2);
  for I := 0 to Deep - 1 do
    if Down then Fill(DC, Rect(X - Deep + 1 + I, Y + Start + I, X + Deep - I, Y + Start + 1 + I), Color)
    else Fill(DC, Rect(X + Start + I, Y - Deep + 1 + I, X + Start + 1 + I, Y + Deep - I), Color);
end;

function TThemePainter.LineColor(Ground: TColor): TColor;
begin
  Result := Blend(Ground, clBtnShadow, 0.6);
end;

procedure TThemePainter.ToolBar(DC: HDC; Bar: TToolBar; const R: TRect);
var
  Color: TColor;
begin
  Fill(DC, R, Bar.Color);
  if Bar.EdgeInner = esNone then Exit;
  Color := LineColor(clBtnFace);
  if ebLeft in Bar.EdgeBorders then Fill(DC, Rect(R.Left, R.Top, R.Left + 1, R.Bottom), Color);
  if ebTop in Bar.EdgeBorders then Fill(DC, Rect(R.Left, R.Top, R.Right, R.Top + 1), Color);
  if ebRight in Bar.EdgeBorders then Fill(DC, Rect(R.Right - 1, R.Top, R.Right, R.Bottom), Color);
  if ebBottom in Bar.EdgeBorders then Fill(DC, Rect(R.Left, R.Bottom - 1, R.Right, R.Bottom), Color);
end;

function TThemePainter.BarDown(Form: TCustomForm): Integer;
begin
  Result := 0;
end;

procedure TThemePainter.FitCaption(Form: TCustomForm; Sized: Boolean);
begin
end;

function TThemePainter.ToolBarRoom(Bar: TToolBar; out Room: TRect): Boolean;
begin
  Result := False;
end;

procedure TThemePainter.Tabs(DC: HDC; Control: TCustomTabControl);
begin
end;

procedure TThemePainter.Button(DC: HDC; Control: TButton; const R: TRect; Hot, Pressed: Boolean);
begin
end;

procedure TThemePainter.Mark(DC: HDC; const R: TRect; Radio: Boolean; State: Integer; OnBar: Boolean);
begin
end;

procedure TThemePainter.GroupBox(DC: HDC; Control: TCustomGroupBox);
begin
end;

// dots in a triangle
procedure TThemePainter.Grip(DC: HDC; const R: TRect; Ground: TColor);
var
  I, J: Integer;
begin
  for J := 0 to 2 do
    for I := 0 to J do
      Fill(DC, Bounds(R.Right - 4 - 4 * I, R.Bottom - 12 + 4 * J, 2, 2), clBtnShadow);
end;

// the line Windows' theme draws round a list
function TThemePainter.ListLine(Control: TWinControl): TColor;
var
  Data: HTHEME;
  Color: COLORREF;
begin
  if FListLine = clNone then
  begin
    FListLine := clBtnShadow;
    if {$IFDEF UNICODE}StyleServices.Enabled{$ELSE}ThemeServices.ThemesEnabled{$ENDIF} then
    begin
      Data := OpenThemeData(Control.Handle, 'ListView');
      if Data <> 0 then
      begin
        if GetThemeColor(Data, 0, 0, TMT_BORDERCOLOR, Color) = S_OK then FListLine := Color;
        CloseThemeData(Data);
      end;
    end;
  end;
  Result := FListLine;
end;

// what Control shows at its edges: the colour of its brush, which is its Color unless the control gave it another; a
// clear brush has none
function GroundOf(Control: TControl): TColor;
begin
  if (Control is TWinControl) and (TWinControl(Control).Brush.Style = bsSolid) then
    Result := TWinControl(Control).Brush.Color
  else
    Result := TControlAccess(Control).Color;
end;

// how thick the line of the focus is round Control
function FocusSize(Control: TControl): Integer;
begin
  Result := Max(ScaledFor(Control, 1), 1);
end;

// the painter's FrameWidth for Control: with room for that line, also while there is a thin one
function FrameOf(Control: TControl): Integer;
begin
  Result := Painter.FrameWidth + FocusSize(Control) - 1;
end;

// ListLine, or the accent colour: Windows has none for the focus
procedure TThemePainter.Frame(DC: HDC; Control: TWinControl; const R: TRect; Active: Boolean);
begin
  if Active then FillBox(DC, R, GroundOf(Control), clHighlight, FocusSize(Control))
  else FillBox(DC, R, GroundOf(Control), ListLine(Control));
end;

// a list's texts, grey while it is disabled
function RowColor(List: TControl): TColor;
begin
  if List.Enabled then Result := TControlAccess(List).Font.Color else Result := Painter.GrayColor;
end;

// the ground of a list, a tree or a grid: its Color, while it is disabled the theme's, but for one left out of that
function PaneColor(Control: TControl): TColor;
begin
  if Control.Enabled or LightNow then Result := TControlAccess(Control).Color else Result := Painter.DisabledColor;
end;

// what the caption of a label or a static text lies on: both are Transparent without this style
function CaptionGround(Control: TControl): TColor;
begin
  if csOpaque in Control.ControlStyle then Result := TControlAccess(Control).Color
  else Result := TControlAccess(Control.Parent).Color;
end;

// the accent colour in what shows a value, grey while that is disabled
function ValueColor(Control: TControl): TColor;
begin
  if Control.Enabled then Result := Painter.Accent else Result := ColorToRGB(clBtnShadow);
end;

function IsBarItem(Item: TMenuItem): Boolean;
begin
  Result := (Item.Parent <> nil) and (Item.Parent.Parent = nil) and (Item.GetParentMenu is TMainMenu);
end;

// what a menu bar's first item has before it, at Dpi
function LeadOf(Item: TMenuItem; Dpi: Integer): Integer;
var
  I: Integer;
begin
  Result := 0;
  if not IsBarItem(Item) then Exit;
  for I := 0 to Item.MenuIndex - 1 do
    if Item.Parent[I].Visible then Exit;
  Result := ThemeUi_AtDpi(Painter.BarLead, Dpi);
end;

// an item's text and shortcut: a caption's text after a tab is a key the control handles itself
procedure ItemTexts(Item: TMenuItem; var S, Key: string);
var
  P: Integer;
begin
  S := Item.Caption;
  Key := '';
  P := Pos(#9, S);
  if P > 0 then
  begin
    Key := Copy(S, P + 1, MaxInt);
    S := Copy(S, 1, P - 1);
  end;
  if Item.Count > 0 then Key := ''
  else if Item.ShortCut <> 0 then Key := ShortCutToText(Item.ShortCut);
end;

// the menus' font at Dpi, Bold for a default item: that of Screen is for the system's DPI
function MenuFont(Dpi: Integer; Bold: Boolean = False): HFONT;
var
  Font: TFont;
  Height: Integer;
begin
  Font := Screen.MenuFont;
  Height := MulDiv(Font.Height, Dpi, Screen.PixelsPerInch);
  if Bold or (Height <> Font.Height) then
  begin
    if MenuFonts[Bold] = nil then MenuFonts[Bold] := TFont.Create;
    Font := MenuFonts[Bold];
    if (Font.Height <> Height) or (Font.Name <> Screen.MenuFont.Name) then
    begin
      Font.Assign(Screen.MenuFont);
      if Bold then Font.Style := [fsBold];
      Font.Height := Height;
    end;
  end;
  Result := Font.Handle;
end;

// the same for the texts of TThemeUiCaptionButtons, kept: several DPIs are in use at once
function CaptionFontAt(Dpi: Integer): HFONT;
begin
  Result := KeptFont(Screen.MenuFont.Name, MulDiv(Abs(Screen.MenuFont.Height), Dpi, Screen.PixelsPerInch), FW_NORMAL);
end;

// what the first and the last item shown in a menu have over and under them, at Dpi
procedure ItemPads(Item: TMenuItem; Dpi: Integer; out Over, Under: Integer);
var
  I: Integer;
begin
  Over := ThemeUi_AtDpi(Painter.MenuPad, Dpi);
  Under := Over;
  if (Item.Parent = nil) or (Painter.MenuPad = 0) then Exit;
  for I := 0 to Item.Parent.Count - 1 do
    if Item.Parent[I].Visible then
      if I < Item.MenuIndex then Over := 0
      else if I > Item.MenuIndex then Under := 0;
end;

procedure Measure(Item: TMenuItem; Dpi: Integer; var W, H: UINT);
var
  DC: HDC;
  S, Key: string;
  TW, KW, TH, Over, Under: Integer;
begin
  if Item.IsLine then
  begin
    W := 16;
    H := ThemeUi_AtDpi(Painter.LineHeight, Dpi);
    Exit;
  end;
  ItemTexts(Item, S, Key);
  DC := GetDC(0);
  try
    SelectObject(DC, MenuFont(Dpi, Item.Default));
    TH := TextHeight(DC);
    TW := TextWidth(DC, S, 0);
    KW := TextWidth(DC, Key, DT_NOPREFIX);
  finally
    ReleaseDC(0, DC);
  end;
  if IsBarItem(Item) then
  begin
    W := TW + 2 * ThemeUi_AtDpi(Painter.BarPadX, Dpi) + LeadOf(Item, Dpi);
    H := TH + ThemeUi_AtDpi(Painter.BarPadY, Dpi) + ThemeUi_AtDpi(Painter.BarGap, Dpi);
  end
  else
  begin
    W := ThemeUi_AtDpi(Painter.TextX, Dpi) + TW;
    if KW > 0 then Inc(W, ThemeUi_AtDpi(ShortcutGap, Dpi) + KW + ThemeUi_AtDpi(Painter.KeyRoom, Dpi))
    else Inc(W, ThemeUi_AtDpi(Painter.ArrowRoom, Dpi));
    ItemPads(Item, Dpi, Over, Under);
    H := TH + ThemeUi_AtDpi(Painter.ItemPad, Dpi) + Over + Under;
  end;
  // Windows adds its check column to an owner-drawn item: this at 96 dpi, more at a larger DPI, but less than the
  // metric is there, and for a popup menu at the DPI of its owner. An item is a little too wide then, but its text
  // never cut off
  Dec(W, MetricAt(SM_CXMENUCHECK, 96) - 1);
end;

{ TThemeItem }

function ThemeInUse: string;
begin
  if Painter = nil then Result := '' else Result := Painter.Theme;
end;

function OptionsInUse: TThemeOptions;
begin
  Result := [];
  if PanesTinted then Include(Result, toTinted);
  if ThemedTasks then Include(Result, toMessageDialogs);
  if WindowBorder then Include(Result, toBorder);
end;

var
  ThemeMenus: TList;           // System's item of each menu that is there, for its event; nil: no menu was made

destructor TThemeItem.Destroy;
begin
  if ThemeMenus <> nil then ThemeMenus.Remove(Self);
  inherited Destroy;
end;

function TThemeItem.InUse: Boolean;
begin
  if FTheme <> '' then Result := SameText(FTheme, ThemeInUse) else Result := FOption in OptionsInUse;
end;

procedure TThemeItem.Click;
var
  Theme: string;
  Options: TThemeOptions;
begin
  inherited Click;
  if not Enabled then Exit;
  Theme := FTheme;
  Options := OptionsInUse;
  if Theme = '' then
  begin
    Theme := ThemeInUse;
    if InUse then Exclude(Options, FOption) else Include(Options, FOption);
    case FOption of
      toMessageDialogs: ThemeUi_SetMessageDialogs(FOption in Options);
      toBorder: ThemeUi_SetBorder(FOption in Options);
    end;
  end;
  if Assigned(FOnApply) then FOnApply(Theme, Options);
end;

// the menu opens: the program can have changed a setting itself
procedure TThemeItem.InitiateAction;
begin
  inherited InitiateAction;
  Checked := InUse;
  // System leaves the message boxes and the border as they are
  if FTheme = '' then Enabled := (FOption = toTinted) or (Painter <> nil) and Painter.OwnControls;
end;

// the window's ground in the accent colour, as Visual Studio has it; one with a colour has a small box in the corner
// that tells whether it is a light or a dark theme
procedure TThemeItem.DrawSwatch(DC: HDC; const R: TRect);
const
  Insides: array[Boolean] of TColor = (clWhite, $1E1E1E);        // by IsDark
  Edges: array[Boolean] of TColor = (clBlack, $DCDCDC);
var
  Dark: Boolean;
begin
  FillBox(DC, R, FGround, FAccent);
  if not HasColor(FGround) then Exit;
  Dark := IsDark(FGround);
  FillBox(DC, Rect((R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2, R.Right, R.Bottom), Insides[Dark], Edges[Dark]);
end;

procedure Draw(Item: TMenuItem; Dpi: Integer; DC: HDC; R: TRect; State: UINT);
const
  Checks: array[Boolean] of Word = ($E73E, $E915);   // the check mark, the radio bullet
var
  Disabled, Checked, HasImage, HasSwatch: Boolean;
  Ground, Fore, KeyFore: TColor;
  Flags: Cardinal;
  CR: TRect;
  S, Key: string;
  Images: TCustomImageList;
  Style: UINT;
  Font: HFONT;
  Over, Under, Gutter, TextX, ArrowRoom, Inset, Size: Integer;
begin
  Disabled := State and (ODS_DISABLED or ODS_GRAYED) <> 0;
  Checked := State and ODS_CHECKED <> 0;
  if IsBarItem(Item) then Ground := Painter.BarColor else Ground := Painter.MenuColor;
  Fore := Painter.TextOn(Ground);
  KeyFore := Painter.KeyColor;
  if Disabled or Painter.GrayInactive and (State and ODS_INACTIVE <> 0) then
  begin
    Fore := Painter.GrayOn(Ground);
    KeyFore := Fore;
  end;
  Flags := 0;
  if State and NoAccel <> 0 then Flags := DT_HIDEPREFIX;
  Font := MenuFont(Dpi, Item.Default);
  SelectObject(DC, Font);
  ItemTexts(Item, S, Key);
  if IsBarItem(Item) then
  begin
    Fill(DC, R, Ground);
    Dec(R.Bottom, ThemeUi_AtDpi(Painter.BarGap, Dpi));
    if not Disabled and (State and (ODS_SELECTED or ODS_HOTLIGHT) <> 0) then
      Painter.MenuBarItem(DC, R, State and ODS_SELECTED <> 0);
    CapitalText(DC, S, R, Flags or DT_CENTER, Fore);
    Exit;
  end;
  Fill(DC, R, Ground);
  ItemPads(Item, Dpi, Over, Under);
  Inc(R.Top, Over);
  Dec(R.Bottom, Under);
  if Item.IsLine then
  begin
    Fill(DC, Rect(R.Left + ThemeUi_AtDpi(Painter.LineX, Dpi), (R.Top + R.Bottom) div 2,
      R.Right - ThemeUi_AtDpi(Painter.LineRoom, Dpi), (R.Top + R.Bottom) div 2 + 1),
      Painter.LineColor(Painter.MenuColor));
    Exit;
  end;
  Gutter := ThemeUi_AtDpi(Painter.Gutter, Dpi);
  TextX := ThemeUi_AtDpi(Painter.TextX, Dpi);
  ArrowRoom := ThemeUi_AtDpi(Painter.ArrowRoom, Dpi);
  Inset := ThemeUi_AtDpi(Painter.BoxInset, Dpi);
  if (State and ODS_SELECTED <> 0) and not Disabled then
    Painter.Box(DC, Rect(R.Left + Inset, R.Top, R.Right - Inset, R.Bottom), Painter.BoxStrong, Painter.MenuColor);
  Inset := ThemeUi_AtDpi(Painter.CheckInset, Dpi);
  CR := Rect(R.Left + Inset, R.Top + ThemeUi_AtDpi(2, Dpi), R.Left + Gutter - Inset, R.Bottom - ThemeUi_AtDpi(2, Dpi));
  Images := Item.GetImageList;
  HasImage := (Images <> nil) and (Item.ImageIndex >= 0) and (Item.ImageIndex < Images.Count);
  HasSwatch := (Item is TThemeItem) and (TThemeItem(Item).FGround <> clNone);
  if Checked and (HasSwatch or HasImage or Painter.CheckBoxed) then
    Painter.Box(DC, CR, True, Painter.MenuColor, Disabled);
  if HasSwatch then
  begin
    Size := ThemeUi_AtDpi(SwatchSize, Dpi);
    TThemeItem(Item).DrawSwatch(DC, Bounds(R.Left + (Gutter - Size) div 2, R.Top + (R.Bottom - R.Top - Size) div 2,
      Size, Size));
  end
  else if HasImage then
  begin
    Style := ILD_TRANSPARENT;
    if Disabled then
      if Images = KnownImages.FFor then Images := KnownImages.FDisabled
      else Style := Style or ILD_BLEND50;
    Images := ImagesFor(Images, False, Dpi);
    ImageList_Draw(Images.Handle, Item.ImageIndex, DC, R.Left + (Gutter - Images.Width) div 2,
      R.Top + (R.Bottom - R.Top - Images.Height) div 2, Style);
  end
  else if Checked then
    Glyph(DC, Checks[Item.RadioItem], ThemeUi_AtDpi(Painter.CheckHeight, Dpi), CR, Fore);
  SelectObject(DC, Font);
  CapitalText(DC, S, Rect(R.Left + TextX, R.Top, R.Right - ArrowRoom, R.Bottom), Flags or DT_LEFT, Fore);
  if Key <> '' then
    CapitalText(DC, Key, Rect(R.Left + TextX, R.Top, R.Right - ThemeUi_AtDpi(Painter.KeyRoom, Dpi), R.Bottom),
      DT_RIGHT or DT_NOPREFIX, KeyFore);
  // a submenu's arrow, centred in its room (Windows' own is clipped off: HandleMenuMessage)
  if Item.Count > 0 then
    Painter.Arrow(DC, R.Right - ArrowRoom div 2, (R.Top + R.Bottom) div 2, False, KeyFore, Dpi);
end;

// a menu's ground, for SetMenuInfo
function GroundInfo(Color: TColor): TMenuInfo;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.cbSize := SizeOf(Result);
  Result.fMask := MIM_BACKGROUND;
  Result.hbrBack := BrushOf(Color);
end;

// Form's menu bar does not have its ground yet: a new menu, or one the VCL has made again
function NeedsBar(Form: TCustomForm): Boolean;
var
  Now: TMenuInfo;
begin
  Now := GroundInfo(Painter.BarColor);
  Result := (Form.Menu <> nil) and Form.HandleAllocated and GetMenuInfo(Form.Menu.Handle, Now) and
    (Now.hbrBack <> GroundInfo(Painter.BarColor).hbrBack);
end;

// Form's menu bar on its ground, drawn again only when its menu does not have it yet: the VCL calls for this at
// each change of any item, one in a closed submenu too, and draws a bar whose own items changed itself
procedure ShowBar(Form: TCustomForm);
begin
  if not NeedsBar(Form) then Exit;
  SetMenuInfo(Form.Menu.Handle, GroundInfo(Painter.BarColor));
  DrawMenuBar(Form.Handle);
end;

// the items of Form's menu, or the popup menus' without one: True when one was measured or drawn
function HandleMenuMessage(var Message: TMessage; Form: TCustomForm): Boolean;

  function Find(ID: UINT; out Dpi: Integer): TMenuItem;
  var
    I: Integer;
  begin
    Result := nil;
    Dpi := 0;
    if (Form <> nil) and (Form.Menu <> nil) then
    begin
      Result := Form.Menu.FindItem(ID, fkCommand);
      Dpi := ThemeUi_DpiOf(Form.Handle);     // the menu's WindowHandle is 0 while the VCL gives the window its menu
    end
    else
      for I := 0 to PopupList.Count - 1 do
      begin
        Result := TPopupMenu(PopupList[I]).FindItem(ID, fkCommand);
        if Result = nil then Continue;
        Dpi := DpiAt(TPopupMenu(PopupList[I]).PopupPoint);
        Exit;
      end;
  end;

var
  Item: TMenuItem;
  Dpi: Integer;
  B: TBuffer;
  R: TRect;
begin
  Result := False;
  case Message.Msg of
    WM_INITMENUPOPUP:
      if HiWord(Message.LParam) = 0 then   // not the window menu
        SetMenuInfo(HMENU(Message.WParam), GroundInfo(Painter.MenuColor));
    WM_MEASUREITEM:
      with PMeasureItemStruct(Message.LParam)^ do
        if CtlType = ODT_MENU then
        begin
          Item := Find(itemID, Dpi);
          Result := Item <> nil;
          if Result then Measure(Item, Dpi, itemWidth, itemHeight);
        end;
    WM_DRAWITEM:
      with PDrawItemStruct(Message.LParam)^ do
        if CtlType = ODT_MENU then
        begin
          Item := Find(itemID, Dpi);
          Result := Item <> nil;
          if Result then
          begin
            R := rcItem;
            if IsBarItem(Item) then
            begin
              Inc(R.Left, LeadOf(Item, Dpi));
              Dec(R.Top, ThemeUi_AtDpi(Painter.BarRise, Dpi));
              Inc(R.Bottom, ThemeUi_AtDpi(Painter.BarSink, Dpi));
              OffsetRect(R, 0, Painter.BarDown(Form));
            end;
            B := BeginBuffer(hDC, R);
            Draw(Item, Dpi, B.DC, R, itemState);
            EndBuffer(B);
            // Windows draws a submenu's arrow after the item, white on a selected one: kept off the item
            if (Item.Count > 0) and not IsBarItem(Item) then
              with rcItem do ExcludeClipRect(hDC, Left, Top, Right, Bottom);
          end;
        end;
  end;
  if Result then Message.Result := 1;
end;

{ TKnownImages }

procedure TKnownImages.Pair(List, Disabled: TCustomImageList);
begin
  if List = nil then Exit;
  FFor := List;
  FDisabled := Disabled;
  List.FreeNotification(Self);
  Disabled.FreeNotification(Self);
end;

procedure TKnownImages.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then Exit;
  if (AComponent <> FFor) and (AComponent <> FDisabled) then Exit;
  FFor := nil;
  FDisabled := nil;
end;

{ TThemeHook }

constructor TThemeHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FControl := TControl(AOwner);
  FOldProc := FControl.WindowProc;
  FControl.WindowProc := Take;
end;

// A form still open as the program ends gets its last messages after the painter is gone, and one that frees itself
// (caFree) takes this hook with it: nothing is done with those
procedure TThemeHook.Take(var Message: TMessage);
begin
  if (Painter = nil) or (Message.Msg = CM_RELEASE) or IsIdle then FOldProc(Message) else WndProc(Message);
end;

// a message of painting to the VCL, or to Windows, on DC
procedure TThemeHook.SendOld(DC: HDC; Msg: Cardinal; LParam: LPARAM);
var
  M: TMessage;
begin
  FillChar(M, SizeOf(M), 0);
  M.Msg := Msg;
  M.WParam := WPARAM(DC);
  M.LParam := LParam;
  FOldProc(M);
end;

function TThemeHook.IsIdle: Boolean;
begin
  Result := FColorsOnly and (not Painter.OwnControls or FLeftOut and not (Self is TFrameHook));
end;

procedure TThemeHook.Renew(Resized: Boolean);
begin
end;

// A tool bar or a status bar has another Color: the VCL would make its window anew, which is painted here alone
function TThemeHook.TakeBarColor(const Message: TMessage): Boolean;
var
  Bar: TWinControlAccess;
begin
  Result := Message.Msg = CM_COLORCHANGED;
  if not Result then Exit;
  Bar := TWinControlAccess(FControl);
  Bar.Brush.Color := Bar.Color;
  Bar.NotifyControls(CM_PARENTCOLORCHANGED);
  Bar.Invalidate;
end;

destructor TThemeHook.Destroy;
var
  P: TWndMethod;
begin
  P := FControl.WindowProc;
  if TMethod(P).Data = Self then FControl.WindowProc := FOldProc;
  inherited Destroy;
end;

procedure TThemeHook.WndProc(var Message: TMessage);
begin
  FOldProc(Message);
end;

// the row on the DC of the list List, its text S
procedure DrawRowText(DC: HDC; List: TWinControl; const S: string; R: TRect; Color: TColor);
begin
  SelectObject(DC, TControlAccess(List).Font.Handle);
  Inc(R.Left, ScaledFor(List, Painter.RowIndent) + 2);
  Text(DC, S, R, DT_NOPREFIX, Color);
end;

// the width and the height of a check box or a radio button of Control, or in it, as Windows draws them. Not by
// GetThemePartSize: it tells 16 px for every DPI from 120 on, whose picture Windows then stretches
function MarkSize(Control: TControl): Integer;
begin
  Result := ScaledFor(Control, 13);
end;

// A list's CN_DRAWITEM: the theme's selected row, then the text of Items, or what the program draws (nil), which never
// gets the row selected. Mark: the state of the check box before the text (CBS_...), 0 for none
procedure TThemeHook.DrawListRow(var Message: TMessage; Ground: TColor; Items: TStrings; Mark: Integer);
var
  Size: Integer;
  Ink, Before: TColor;
  List: TWinControl;
  D: TDrawItemStruct;
  B: TBuffer;
  M: TMessage;
begin
  List := TWinControl(FControl);
  Before := List.Brush.Color;
  Ink := RowColor(List);
  D := PDrawItemStruct(Message.LParam)^;
  B := BeginBuffer(D.hDC, D.rcItem);
  Fill(B.DC, D.rcItem, Ground);
  if List.Enabled and (D.itemState and ODS_SELECTED <> 0) then Painter.Row(B.DC, D.rcItem, Ground, Ink);
  if Mark <> 0 then
  begin
    Size := MarkSize(List);
    Painter.Mark(B.DC, Bounds(D.rcItem.Left + ScaledFor(List, MarkLeft), (D.rcItem.Top + D.rcItem.Bottom - Size) div 2,
      Size, Size), False, Mark);
    Inc(D.rcItem.Left, ScaledFor(List, MarkLeft - 1) + Size);
    if (Mark - 1) and 3 = 3 then Ink := Painter.GrayColor;         // disabled
  end;
  try
    if Items <> nil then DrawRowText(B.DC, List, Items[D.itemID], D.rcItem, Ink)
    else
    begin
      Inc(D.rcItem.Left, ScaledFor(List, Painter.RowIndent));
      D.hDC := B.DC;
      D.itemState := D.itemState and not (ODS_SELECTED or ODS_FOCUS);
      M := Message;
      M.LParam := LPARAM(@D);
      // the list fills its rows with it
      List.Brush.Style := bsClear;
      FOldProc(M);
      // in the colours of an enabled one
      if not List.Enabled then ChangeGround(B, B.R, Ground, Ground, Opacity[True]);
    end;
  finally
    if Items = nil then List.Brush.Color := Before;
    EndBuffer(B);
  end;
  Message.Result := 1;
end;

// Control's window, when it is there already, works its border out again
procedure NewBorder(Control: TWinControl);
begin
  if Control.HandleAllocated then
    SetWindowPos(Control.Handle, 0, 0, 0, 0, 0,
      SWP_FRAMECHANGED or SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE);
end;

// the controls between a bar's buttons in their places, which the buttons' size changed, and centred; OnResize can fit
// them to the bar
procedure PlaceControls(Bar: TToolBar);
begin
  TWinControlAccess(Bar).Realign;
  TControlAccess(Bar).Resize;
end;

// Control is the one of its form that has the focus while the form is active, or that one is in it
function HoldsFocus(Control: TWinControl): Boolean;
var
  Form: TCustomForm;
begin
  Form := GetParentForm(Control);
  Result := (Form <> nil) and (Form.ActiveControl <> nil) and Control.ContainsControl(Form.ActiveControl);
end;

{ TToolSizeHook }

// The VCL takes a bar's old buttons away only after it has set the size of the new ones. With a drop-down button among
// them Windows adds its padding to the size, and the VCL keeps what it reads back: larger at each change of the DPI.
// Windows does it by itself too as the DPI changes: a VCL that does not follow the DPI would leave it so
procedure TToolSizeHook.WndProc(var Message: TMessage);
var
  Before: TControl;
begin
  if Message.Msg = WM_DPICHANGED_BEFOREPARENT then Exit;
  if Message.Msg = TB_SETBUTTONSIZE then
    while FControl.Perform(TB_DELETEBUTTON, 0, 0) <> 0 do ;
  Before := BarAtWork;
  BarAtWork := FControl;
  try
    inherited WndProc(Message);
  finally
    BarAtWork := Before;
  end;
end;

// GetSystemMetricsForDpi for comctl32.dll. A tool bar makes the arrow of its drop-down buttons as wide as a menu's
// check mark at the monitor's DPI: it gets that at the DPI its form is laid out for, which is another one where the VCL
// leaves the form as it is
function ControlMetric(Index: Integer; Dpi: UINT): Integer; stdcall;
begin
  if (Index = SM_CYMENUCHECK) and (BarAtWork <> nil) then Dpi := LaidOutFor(BarAtWork);
  Result := MetricsForDpi(Index, Dpi);
end;

{ TToolBarHook }

constructor TToolBarHook.Create(AOwner: TComponent);
var
  I: Integer;
  Room: TRect;
begin
  inherited Create(AOwner);
  FHotArrow := -1;
  with TToolBar(AOwner) do
  begin
    if DisabledImages <> nil then KnownImages.Pair(Images, DisabledImages)
    else if (Images <> nil) and (Images = KnownImages.FFor) then DisabledImages := KnownImages.FDisabled;
    {$IFDEF UNICODE}
    // clWindow, the default, is not in a form file: Delphi 7 loads the bar with it, RAD Studio with its parent's Color
    if not ParentColor and (Parent <> nil) and (Color = OwnColorOf(Parent)) then Color := clWindow;
    {$ENDIF}
    // one style only: the VCL keeps 1 px for an edge
    if EdgeOuter <> esNone then
    begin
      EdgeInner := esRaised;
      EdgeOuter := esNone;
    end;
    // Windows makes them as wide as the widest text and the padding: the width in the form file has another padding
    if CaptionsBelow then ButtonWidth := 1
    // A text or an image given to a drop-down button before the bar was shown first has the VCL set the width of the
    // form file, which is without the arrow: made anew they are as wide as Windows makes them
    else
      for I := 0 to ButtonCount - 1 do
        if Buttons[I].Style = tbsDropDown then
        begin
          Perform(CM_RECREATEWND, 0, 0);
          Break;
        end;
    if HandleAllocated then SetBuffered;
    if Painter.ToolBarRoom(TToolBar(AOwner), Room) then FitRoom;
    Invalidate;
  end;
end;

// the border is the painter's, and the bar's height with AutoSize
procedure TToolBarHook.FitRoom;
begin
  NewBorder(TToolBar(FControl));
  TControlAccess(FControl).AdjustSize;
end;

procedure TToolBarHook.Renew(Resized: Boolean);
begin
  if not Resized then Exit;
  // made anew: the room round their texts is the painter's
  if CaptionsBelow then TToolBar(FControl).ButtonWidth := 1;
  FitRoom;
  PlaceControls(TToolBar(FControl));
end;

procedure TToolBarHook.SetBuffered;
begin
  FControl.Perform(TB_SETEXTENDEDSTYLE, TBSTYLE_EX_DOUBLEBUFFER, TBSTYLE_EX_DOUBLEBUFFER);
end;

// the bar's buttons have their texts under the images
function TToolBarHook.CaptionsBelow: Boolean;
begin
  Result := TToolBar(FControl).ShowCaptions and not TToolBar(FControl).List;
end;

// where button Index has its drop-down arrow, False without one
function TToolBarHook.ArrowRect(Index: Integer; out R: TRect): Boolean;
var
  B: TTBButton;
begin
  Result := (FControl.Perform(TB_GETBUTTON, Index, LPARAM(@B)) <> 0) and (B.fsStyle and TBSTYLE_DROPDOWN <> 0) and
    (FControl.Perform(TB_GETITEMDROPDOWNRECT, Index, LPARAM(@R)) <> 0);
end;

// Windows draws a button again as the mouse comes to it, not as it goes from one of its parts to the other
procedure TToolBarHook.SetHotArrow(Index: Integer);

  procedure Redraw;
  var
    R: TRect;
  begin
    if (FHotArrow >= 0) and ArrowRect(FHotArrow, R) then InvalidateRect(TToolBar(FControl).Handle, @R, False);
  end;

begin
  if Index = FHotArrow then Exit;
  Redraw;
  FHotArrow := Index;
  Redraw;
end;

procedure TToolBarHook.TrackArrow(X, Y: Integer);
var
  I: Integer;
  P: TPoint;
  R: TRect;
begin
  P := Point(X, Y);
  I := FControl.Perform(TB_HITTEST, 0, LPARAM(@P));
  if (I < 0) or not ArrowRect(I, R) or not PtInRect(R, P) then I := -1;
  SetHotArrow(I);
end;

// the bar's border in the VCL's place, the lines and the ground of its BorderWidth, copied in one piece: over the VCL's
// own, darker edge a line would blink at each change of a button's image or text and each sizing
procedure TToolBarHook.DrawEdges(DC: HDC; const R: TRect);
begin
  Painter.ToolBar(DC, TToolBar(FControl), R);
end;

// a tool button's accent box, the bar then drawing its image and drop-down arrow, a disabled arrow again; once the bar
// is painted its separators again, a lighter line than the theme's. The bar paints through Windows' own buffer, its
// ground too, and nothing is erased on the screen: it would show empty until its buttons are drawn
procedure TToolBarHook.WndProc(var Message: TMessage);
var
  Bar: TToolBar;
  CD: PNMTBCustomDraw;
  DC: HDC;
  Room: TRect;

  // the bar as it is without buttons, in R
  procedure Ground(const R: TRect);
  var
    Saved: Integer;
    W: TRect;
  begin
    GetWindowRect(Bar.Handle, W);
    MapWindowPoints(0, Bar.Handle, W, 2);
    Saved := ClipTo(DC, R);
    Painter.ToolBar(DC, Bar, W);
    RestoreDC(DC, Saved);
  end;

  // the box of the button drawn now (at R), if its state has one; OverArrow: the mouse is over its drop-down arrow
  procedure Box(R: TRect; OverArrow: Boolean);
  var
    S: UINT;
  begin
    S := CD^.nmcd.uItemState;
    if S and CDIS_DISABLED <> 0 then S := S and CDIS_CHECKED;
    InflateRect(R, -Painter.ButtonGap, 0);
    if OverArrow and (S and (CDIS_HOT or CDIS_SELECTED) = CDIS_HOT) then
      Painter.ArrowBox(DC, R, Bar.Color)
    else if S and (CDIS_SELECTED or CDIS_CHECKED or CDIS_HOT) <> 0 then
      Painter.Box(DC, R, (S and CDIS_CHECKED <> 0) or Painter.PressedStrong and (S and CDIS_SELECTED <> 0), Bar.Color,
        CD^.nmcd.uItemState and CDIS_DISABLED <> 0);
  end;

  procedure DropDownArrow;
  var
    I, Saved: Integer;
    R, All: TRect;
    Color: TColor;
    Disabled: Boolean;
  begin
    Disabled := CD^.nmcd.uItemState and CDIS_DISABLED <> 0;
    if Painter.ThemeArrows and UseThemes and not Disabled then Exit;
    I := Bar.Perform(TB_COMMANDTOINDEX, CD^.nmcd.dwItemSpec, 0);
    if not ArrowRect(I, R) or (Bar.Perform(TB_GETITEMRECT, I, LPARAM(@All)) = 0) then Exit;
    Saved := ClipTo(DC, R);
    Ground(R);   // over the theme's arrow
    Box(All, I = FHotArrow);
    if Disabled then Color := Painter.GrayOn(Bar.Color) else Color := Painter.ArrowColor;
    Painter.Arrow(DC, (R.Left + R.Right) div 2 - 1, (R.Top + R.Bottom) div 2, True, Color,
      LaidOutFor(Bar));
    RestoreDC(DC, Saved);
  end;

  // A row that ends at a separator has it as a line below the row. Windows' rectangle of it is at the left of that row,
  // with the gap below, as high as the separator is wide; its own lines are at the row's end and in the gap
  procedure Separators;
  var
    I, Middle, RowEnd: Integer;
    B: TTBButton;
    R: TRect;
  begin
    RowEnd := 0;
    for I := 0 to Bar.Perform(TB_BUTTONCOUNT, 0, 0) - 1 do
      if (Bar.Perform(TB_GETBUTTON, I, LPARAM(@B)) <> 0) and (B.fsState and TBSTATE_HIDDEN = 0) and
        (Bar.Perform(TB_GETITEMRECT, I, LPARAM(@R)) <> 0) then
        if B.fsStyle and TBSTYLE_SEP = 0 then
          RowEnd := R.Right
        else if B.fsState and TBSTATE_WRAP <> 0 then
        begin
          Ground(Rect(RowEnd, R.Top, Bar.ClientWidth, R.Bottom));
          Ground(Rect(0, R.Bottom - (R.Right - R.Left), Bar.ClientWidth, R.Bottom));
          R := Rect(0, R.Bottom - (R.Right - R.Left), Bar.ClientWidth, R.Bottom);
          Middle := (R.Top + R.Bottom) div 2;
          Fill(DC, Rect(R.Left + 2, Middle, R.Right - 2, Middle + 1), Painter.LineColor(Bar.Color));
          RowEnd := 0;
        end
        else
        begin
          Fill(DC, R, Bar.Color);
          Middle := (R.Left + R.Right) div 2;   // the middle of an odd width
          // under a control on the bar it has one too, without a line: that would be seen through a check box
          if TObject(Bar.Buttons[I]) is TToolButton then
            Fill(DC, Rect(Middle, R.Top + 2, Middle + 1, R.Bottom - 2), Painter.LineColor(Bar.Color));
          RowEnd := R.Right;
        end;
  end;

begin
  case Message.Msg of
    WM_NCCALCSIZE:
      if Painter.ToolBarRoom(TToolBar(FControl), Room) then
      begin
        with PRect(Message.LParam)^ do
        begin
          Inc(Left, Room.Left);
          Inc(Top, Room.Top);
          Dec(Right, Room.Right);
          Dec(Bottom, Room.Bottom);
        end;
        Message.Result := 0;
        Exit;
      end;
    WM_ERASEBKGND:
      begin
        Message.Result := 1;
        Exit;
      end;
    WM_NCPAINT:
      begin
        PaintBorder(TToolBar(FControl).Handle, 0, DrawEdges);
        Message.Result := 0;
        Exit;
      end;
    // each time the buttons are made, also in a window made anew
    TB_SETBUTTONSIZE:
      if CaptionsBelow then
        FControl.Perform(TB_SETPADDING, 0, MakeLParam(2 * (CaptionPadX + Painter.ButtonGap), CaptionPadY));
  end;
  if TakeBarColor(Message) then Exit;
  if not IsCustomDraw(Message) then
  begin
    inherited WndProc(Message);
    case Message.Msg of
      WM_MOUSEMOVE: TrackArrow(TWMMouse(Message).XPos, TWMMouse(Message).YPos);
      WM_MOUSELEAVE: SetHotArrow(-1);
      CM_SHOWINGCHANGED: PlaceControls(TToolBar(FControl));
      // a bar with a BorderWidth or EdgeBorders loses the style when it is sized, the first time too
      WM_SIZE: SetBuffered;
    end;
    Exit;
  end;
  Bar := TToolBar(FControl);
  CD := PNMTBCustomDraw(TWMNotify(Message).NMHdr);
  DC := CD^.nmcd.hdc;
  Message.Result := CDRF_DODEFAULT;
  case CD^.nmcd.dwDrawStage of
    CDDS_PREPAINT:
      begin
        // an opaque bar's ground is its Color: the theme's background, or with ShowCaptions (TBSTYLE_TRANSPARENT)
        // the parent's, would show otherwise
        if not Bar.Transparent then Ground(Bar.ClientRect);
        Message.Result := CDRF_NOTIFYITEMDRAW or CDRF_NOTIFYPOSTPAINT;
      end;
    CDDS_POSTPAINT:
      Separators;
    CDDS_ITEMPREPAINT:
      begin
        Box(CD^.nmcd.rc, False);
        Message.Result := CDRF_NOTIFYPOSTPAINT or TBCDRF_NOBACKGROUND or TBCDRF_NOEDGES or TBCDRF_NOOFFSET;
      end;
    CDDS_ITEMPOSTPAINT:
      DropDownArrow;
  end;
end;

{ TFrameHook }

// the focus can be in a control that was made later, or that had no frame in another theme
constructor TFrameHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FActive := HoldsFocus(TWinControl(AOwner));
  FRoom := GetSystemMetrics(SM_CXEDGE);
end;

procedure TFrameHook.Renew(Resized: Boolean);
begin
  if not Resized then Exit;
  FActive := HoldsFocus(TWinControl(FControl));
  NewBorder(TWinControl(FControl));
end;

function TFrameHook.HasFrame: Boolean;
begin
  Result := GetWindowLong(TWinControl(FControl).Handle, GWL_EXSTYLE) and WS_EX_CLIENTEDGE <> 0;
end;

// all of the edge: what the painter's line leaves of it has the control's ground
function TFrameHook.FrameSize: Integer;
begin
  Result := Max(FrameOf(FControl), GetSystemMetrics(SM_CXEDGE));
end;

procedure TFrameHook.DrawFrame(DC: HDC; const R: TRect);
var
  Before: Boolean;
begin
  // the line and what is round it are the theme's, also of a control left out of it
  Before := LightNow;
  LightNow := False;
  Painter.Frame(DC, TWinControl(FControl), R, FActive);
  LightNow := Before;
end;

procedure TFrameHook.PaintFrame;
begin
  PaintBorder(TWinControl(FControl).Handle, FrameSize, DrawFrame);
end;

// the control paints its scroll bars alone, kept off the frame by the region: an edge of its own would blink under
// ours. All of that edge is kept off, also when the frame is narrower: the rest of it would lie over the controls
// inside, which are not painted again when this one only moves
procedure TFrameHook.WndProc(var Message: TMessage);
var
  Control: TWinControl;
  R: TRect;
  Given: WPARAM;
  Region: HRGN;
  Edge: Integer;
  Before: Boolean;
begin
  Control := TWinControl(FControl);
  if (Message.Msg = WM_NCPAINT) and HasFrame then
  begin
    // the form's DPI or the theme is another one since: this brings the message again
    if FRoom <> FrameSize then
    begin
      NewBorder(Control);
      if FRoom = FrameSize then Exit;
    end;
    GetWindowRect(Control.Handle, R);
    Edge := Max(FrameSize, GetSystemMetrics(SM_CXEDGE));
    InflateRect(R, -Edge, -Edge);
    Region := CreateRectRgnIndirect(R);
    Given := Message.WParam;
    Message.WParam := WPARAM(Region);
    inherited WndProc(Message);
    Message.WParam := Given;
    DeleteObject(Region);
    PaintFrame;
    Message.Result := 0;
    Exit;
  end;
  inherited WndProc(Message);
  // the first rectangle, of the one or the three given, has become the client area's: it begins at our frame, not at
  // Windows' edge; the scroll bars follow it
  if (Message.Msg = WM_NCCALCSIZE) and HasFrame then
  begin
    if GetWindowLong(Control.Handle, GWL_EXSTYLE) and WS_EX_CLIENTEDGE <> 0 then Edge := GetSystemMetrics(SM_CXEDGE)
    else Edge := GetSystemMetrics(SM_CXBORDER);
    FRoom := FrameSize;
    InflateRect(PRect(Message.LParam)^, Edge - FRoom, Edge - FRoom);
  end
  else if Message.Msg = CM_FOCUSCHANGED then
  begin
    // it comes to every control of the form
    Before := FActive;
    FActive := Control.ContainsControl(TCMFocusChanged(Message).Sender);
    if (FActive <> Before) and Control.HandleAllocated and HasFrame then PaintFrame;
  end
  // Windows had the frame painted before the controls in it had their new places
  else if (Message.Msg = WM_SIZE) and (Control.ControlCount > 0) and HasFrame then
    PaintFrame;
end;

{ TPaneHook }

constructor TPaneHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  if not FControl.Enabled then TakeGround;
end;

procedure TPaneHook.Renew(Resized: Boolean);
begin
  if not FControl.Enabled then TakeGround;
end;

// a tree is told its own, the others ask for the brush
procedure TPaneHook.TakeGround;
var
  Control: TWinControl;
begin
  if LightNow or FLeftOut then Exit;
  Control := TWinControl(FControl);
  Control.Brush.Color := PaneColor(Control);
  if not Control.HandleAllocated then Exit;
  if Control is TCustomTreeView then Control.Perform(TVM_SETBKCOLOR, 0, ColorToRGB(Control.Brush.Color));
  RedrawWindow(Control.Handle, nil, 0, RDW_INVALIDATE or RDW_ERASE or RDW_FRAME or RDW_ALLCHILDREN);
end;

procedure TPaneHook.WndProc(var Message: TMessage);
begin
  if (Message.Msg = WM_ERASEBKGND) and not FControl.Enabled and not LightNow then
  begin
    Fill(HDC(Message.WParam), FControl.ClientRect, PaneColor(FControl));
    Message.Result := 1;
    Exit;
  end;
  inherited WndProc(Message);
  case Message.Msg of
    CM_ENABLEDCHANGED: TakeGround;
    // the VCL has given it its Color again, or made its window anew
    CM_COLORCHANGED, CM_SHOWINGCHANGED: if not FControl.Enabled then TakeGround;
  end;
end;

{ TListBoxHook }

constructor TListBoxHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FStandard := (AOwner is TListBox) and (TListBox(AOwner).Style = lbStandard);
  with TListBox(AOwner) do
    if FStandard then
    begin
      Style := lbOwnerDrawFixed;
      // the box's edge above and below the text
      ItemHeight := LineHeight(Font) + 2;
    end;
  // a check list's rows are given their height again: see WndProc
  if (AOwner is TCheckListBox) and TCheckListBox(AOwner).HandleAllocated then
    FControl.Perform(LB_SETITEMHEIGHT, 0, FControl.Perform(LB_GETITEMHEIGHT, 0, 0));
end;

// a check list's row; a header and what the program draws are left to the VCL
procedure TListBoxHook.DrawChecked(var Message: TMessage; Ground: TColor);
const
  States: array[TCheckBoxState] of Integer = (CBS_UNCHECKEDNORMAL, CBS_CHECKEDNORMAL, CBS_MIXEDNORMAL);
var
  List: TCheckListBox;
  Index: Integer;
begin
  List := TCheckListBox(FControl);
  Index := PDrawItemStruct(Message.LParam)^.itemID;
  if not Painter.OwnControls or List.UseRightToLeftAlignment or List.Header[Index] or
    (List.Style <> lbStandard) and Assigned(List.OnDrawItem) then
    FOldProc(Message)
  else
    // 3 further on is the disabled one
    DrawListRow(Message, Ground, List.Items, States[List.State[Index]] + 3 * Ord(not List.Enabled or
      not List.ItemEnabled[Index]));
end;

// a click on a check box, which goes further right than the VCL has it: as one on the beginning of the VCL's
procedure TListBoxHook.TakeClick(var Message: TWMMouse);
var
  List: TCheckListBox;
  Index, X: Integer;
begin
  List := TCheckListBox(FControl);
  Index := List.ItemAtPos(Point(Message.XPos, Message.YPos), True);
  if (Index < 0) or not Painter.OwnControls or List.UseRightToLeftAlignment then Exit;
  X := List.ItemRect(Index).Left;
  if (Message.XPos > X) and (Message.XPos <= X + ScaledFor(List, MarkLeft) + MarkSize(List)) then Message.XPos := X + 1;
end;

procedure TListBoxHook.WndProc(var Message: TMessage);
var
  List: TListBox;
begin
  List := TListBox(FControl);
  if (FControl is TCheckListBox) and ((Message.Msg = WM_LBUTTONDOWN) or (Message.Msg = WM_LBUTTONDBLCLK)) then
    TakeClick(TWMMouse(Message));
  // RAD Studio's VCL gives a check list's rows the height of the text alone: the boxes would touch
  if (FControl is TCheckListBox) and (Message.Msg = LB_SETITEMHEIGHT) and Painter.OwnControls and
    (TCheckListBox(FControl).Style = lbStandard) then
    Message.LParam := Max(Message.LParam, MarkSize(FControl) + ScaledFor(FControl, CheckGap));
  if (Message.Msg <> CN_DRAWITEM) or (Integer(PDrawItemStruct(Message.LParam)^.itemID) < 0) then
    inherited WndProc(Message)
  else if FControl is TCheckListBox then DrawChecked(Message, PaneColor(List))
  else if Assigned(List.OnDrawItem) or not FStandard then DrawListRow(Message, PaneColor(List), nil)
  else DrawListRow(Message, PaneColor(List), List.Items);
  // the marks have another size now: the VCL gives the rows their height again with this
  if (Message.Msg = WM_DPICHANGED_AFTERPARENT) and (FControl is TCheckListBox) then
    FControl.Perform(CM_FONTCHANGED, 0, 0);
end;

{ TListViewHook }

const
  // the style the VCL gives its lists and trees
  ViewStyle: PWideChar = {$IF Defined(UNICODE) or Declared(ExplorerThemeViews)} 'Explorer' {$ELSE} nil {$IFEND};

constructor TListViewHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  if not TListView(AOwner).HandleAllocated then Exit;
  FitMargins;
  DrawMarks;
end;

// Windows gives the texts of a list that has never had a style of its own other margins than DrawRow: those of the
// selected row would not be in line with the others
procedure TListViewHook.FitMargins;
var
  Wnd: HWND;
begin
  if ViewStyle <> nil then Exit;
  Wnd := TListView(FControl).Handle;
  SetWindowTheme(Wnd, 'Explorer', nil);
  SetWindowTheme(Wnd, nil, nil);
end;

// Windows makes its images again with this, then they are drawn
procedure TListViewHook.Renew(Resized: Boolean);
begin
  inherited Renew(Resized);
  if TListView(FControl).HandleAllocated then FControl.Perform(WM_THEMECHANGED, 0, 0);
end;

// the list's check marks: Windows makes images of its own ones
procedure TListViewHook.DrawMarks;
var
  Images: HIMAGELIST;
  I, W, H: Integer;
  DC: HDC;
  Bits: PPixels;
  Bmp: HBITMAP;
  Size: Integer;
begin
  Images := HIMAGELIST(FControl.Perform(LVM_GETIMAGELIST, LVSIL_STATE, 0));
  if (Images = 0) or not TListView(FControl).Checkboxes or not Painter.OwnControls then Exit;
  ImageList_GetIconSize(Images, W, H);
  Size := Min(MarkSize(FControl), Min(W, H));
  for I := 0 to 1 do
  begin
    DC := PixelDC(W, H, Bits);
    Painter.Mark(DC, Bounds((W - Size) div 2, (H - Size) div 2, Size, Size), False,
      CBS_UNCHECKEDNORMAL + 4 * I);
    GdiFlush;
    Bmp := GetCurrentObject(DC, OBJ_BITMAP);
    DeleteDC(DC);              // the list takes no bitmap that is in one
    ImageList_Replace(Images, I, Bmp, 0);
    DeleteObject(Bmp);
  end;
end;

// Delphi 7's VCL tells the window of one change alone when an image list is its large and its small one: with another
// handle, as after a change of the DPI, the window would have that of a list that is gone for the small images
procedure TListViewHook.KeepImages;
var
  List: TListView;
begin
  List := TListView(FControl);
  if (List.SmallImages <> nil) and (List.SmallImages = List.LargeImages) and List.SmallImages.HandleAllocated and
    (HIMAGELIST(List.Perform(LVM_GETIMAGELIST, LVSIL_SMALL, 0)) <> List.SmallImages.Handle) then
    List.Perform(LVM_SETIMAGELIST, LVSIL_SMALL, LPARAM(List.SmallImages.Handle));
end;

// the lines between the columns, below their header, in the place of Windows' light blue ones
procedure TListViewHook.DrawColumns(DC: HDC; Top, Bottom: Integer);
var
  List: TListView;
  Head: HWND;
  I: Integer;
  R: TRect;
begin
  List := TListView(FControl);
  Head := HWND(List.Perform(LVM_GETHEADER, 0, 0));
  if not Painter.OwnControls or (List.ViewStyle <> vsReport) or not List.ShowColumnHeaders then Exit;
  for I := 0 to List.Columns.Count - 1 do
    if SendMessage(Head, HDM_GETITEMRECT, I, LPARAM(@R)) <> 0 then
    begin
      MapWindowPoints(Head, List.Handle, R, 2);
      // none beside the frame
      if R.Right < List.ClientWidth then
        Fill(DC, Rect(R.Right - 1, Top, R.Right, Bottom), Painter.LineColor(PaneColor(List)));
    end;
end;

// the row's check box, image and texts, where the list puts them, on its accent box (none in a disabled list), or on
// that of the row under the mouse; an item of a disabled list in another style than vsReport too
procedure TListViewHook.DrawRow(DC: HDC; Row: Integer; Selected, Hot: Boolean);
var
  List: TListView;
  Item: TListItem;
  I, Left: Integer;
  S: string;
  Place: TRect;

  // Part (LVIR_...) of column Col of the row
  function Part(Col, Part: Integer): TRect;
  begin
    Result := Rect(Part, Col, 0, 0);
    if Col = 0 then List.Perform(LVM_GETITEMRECT, Row, LPARAM(@Result))
    else List.Perform(LVM_GETSUBITEMRECT, Row, LPARAM(@Result));
  end;

  // image Index of the list's image list Kind (LVSIL_...) in the middle of the height of Place, at X, or 3 px before it
  procedure Image(Kind, Index, X: Integer; Before: Boolean; const Place: TRect);
  const
    Styles: array[Boolean] of UINT = (ILD_TRANSPARENT or ILD_BLEND50, ILD_TRANSPARENT);
  var
    Images: HIMAGELIST;
    W, H: Integer;
  begin
    Images := HIMAGELIST(List.Perform(LVM_GETIMAGELIST, Kind, 0));
    if (Images = 0) or (Index < 0) then Exit;
    ImageList_GetIconSize(Images, W, H);
    if Before then Dec(X, W + 3);
    ImageList_DrawEx(Images, Index, DC, X, (Place.Top + Place.Bottom - H) div 2, 0, 0, CLR_NONE,
      ColorToRGB(Painter.DisabledColor), Styles[List.Enabled]);
  end;

  procedure CheckMark(const Place: TRect);
  begin
    Image(LVSIL_STATE, List.Perform(LVM_GETITEMSTATE, Row, LVIS_STATEIMAGEMASK) shr 12 - 1, Part(0, LVIR_ICON).Left,
      True, Place);
  end;

  procedure Cell(const S: string; const R: TRect; Left, Right: Integer; Align: TAlignment);
  begin
    Text(DC, S, Rect(R.Left + Left, R.Top, R.Right - Right, R.Bottom),
      Aligns[Align] or DT_NOPREFIX or DT_END_ELLIPSIS, RowColor(List));
  end;

begin
  List := TListView(FControl);
  Item := List.Items[Row];
  SelectObject(DC, List.Font.Handle);
  if List.ViewStyle <> vsReport then
  begin
    Place := Part(0, LVIR_ICON);
    CheckMark(Place);
    if List.ViewStyle <> vsIcon then
    begin
      Image(LVSIL_SMALL, Item.ImageIndex, Place.Left, False, Place);
      Cell(Item.Caption, Part(0, LVIR_LABEL), 2, 0, taLeftJustify);
      Exit;
    end;
    if List.LargeImages <> nil then
      Image(LVSIL_NORMAL, Item.ImageIndex, (Place.Left + Place.Right - List.LargeImages.Width) div 2, False, Place);
    TextLines(DC, Item.Caption, Part(0, LVIR_LABEL), DT_CENTER or DT_WORDBREAK or DT_EDITCONTROL or DT_END_ELLIPSIS or
      DT_NOPREFIX, RowColor(List));
    Exit;
  end;
  if List.Enabled and Painter.OwnControls then Fill(DC, Part(0, LVIR_BOUNDS), List.Color);
  if List.Enabled and Selected then Painter.Row(DC, Part(0, LVIR_BOUNDS), List.Color, RowColor(List))
  else if List.Enabled and Hot then Painter.Box(DC, Part(0, LVIR_BOUNDS), False, List.Color);
  Place := Part(0, LVIR_BOUNDS);
  DrawColumns(DC, Place.Top, Place.Bottom);
  CheckMark(Place);
  Image(LVSIL_SMALL, Item.ImageIndex, Part(0, LVIR_ICON).Left, False, Place);
  Cell(Item.Caption, Part(0, LVIR_LABEL), 2, 2, taLeftJustify);
  for I := 1 to List.Columns.Count - 1 do
  begin
    S := '';
    Left := 6;
    if I <= Item.SubItems.Count then
    begin
      S := Item.SubItems[I - 1];
      if Item.SubItemImages[I - 1] >= 0 then
      begin
        Image(LVSIL_SMALL, Item.SubItemImages[I - 1], Part(I, LVIR_ICON).Left, False, Place);
        if List.SmallImages <> nil then Inc(Left, List.SmallImages.Width);
      end;
    end;
    Cell(S, Part(I, LVIR_LABEL), Left, 8, List.Columns[I].Alignment);
  end;
end;

// the header's columns, white and with black texts by Windows
function TListViewHook.DrawHeader(var Message: TMessage): Boolean;
const
  SortUp = $0400;              // HDF_SORTUP
  SortDown = $0200;            // HDF_SORTDOWN
  Signs: array[Boolean] of Word = ($E70D, $E70E);    // a chevron; True: up
  SignSize = 8;
  SignRoom = 16;
var
  List: TListView;
  Head: HWND;
  CD: PNMCustomDraw;
  R: TRect;
  Ground, Ink: TColor;
  Item: THDItem;
  Images: HIMAGELIST;
  I, W, H, Last: Integer;

  procedure FillPart(const R: TRect; Color: TColor);
  begin
    Fill(CD^.hdc, R, Color);
    if Painter.FWhite then
      Fill(CD^.hdc, Rect(R.Left, R.Bottom - 1, R.Right, R.Bottom), Painter.LineColor(clWindow));
  end;

begin
  Result := (Message.Msg = WM_NOTIFY) and (TWMNotify(Message).NMHdr^.code = NM_CUSTOMDRAW);
  if not Result then Exit;
  List := TListView(FControl);
  Head := HWND(List.Perform(LVM_GETHEADER, 0, 0));
  Result := TWMNotify(Message).NMHdr^.hwndFrom = Head;
  if not Result then Exit;
  CD := PNMCustomDraw(TWMNotify(Message).NMHdr);
  Message.Result := CDRF_DODEFAULT;
  case CD^.dwDrawStage of
    CDDS_PREPAINT: Message.Result := CDRF_NOTIFYITEMDRAW or CDRF_NOTIFYPOSTPAINT;
    CDDS_ITEMPREPAINT:
      begin
        I := CD^.dwItemSpec;
        if I >= List.Columns.Count then Exit;
        R := CD^.rc;
        Ground := Painter.HeaderColor;
        if CD^.uItemState and CDIS_SELECTED <> 0 then Ground := Blend(Ground, clWindowText, 0.12)
        else if CD^.uItemState and CDIS_HOT <> 0 then Ground := Blend(Ground, clWindowText, 0.06);
        FillPart(R, Ground);
        Fill(CD^.hdc, Rect(R.Right - 1, R.Top + 3, R.Right, R.Bottom - 3), Painter.LineColor(Ground));
        FillChar(Item, SizeOf(Item), 0);
        Item.Mask := HDI_FORMAT or HDI_IMAGE;
        SendMessage(Head, HDM_GETITEM, I, LPARAM(@Item));
        Inc(R.Left, 6);
        Dec(R.Right, 8);
        Images := HIMAGELIST(SendMessage(Head, HDM_GETIMAGELIST, 0, 0));
        if (Item.fmt and HDF_IMAGE <> 0) and (Images <> 0) then
        begin
          ImageList_GetIconSize(Images, W, H);
          ImageList_Draw(Images, Item.iImage, CD^.hdc, R.Left, (R.Top + R.Bottom - H) div 2, ILD_TRANSPARENT);
          Inc(R.Left, W + 4);
        end;
        if Item.fmt and (SortUp or SortDown) <> 0 then
        begin
          Last := ScaledFor(List, SignRoom);
          Glyph(CD^.hdc, Signs[Item.fmt and SortUp <> 0], ScaledFor(List, SignSize),
            Rect(R.Right - Last, R.Top, R.Right, R.Bottom), clGrayText, False);
          Dec(R.Right, Last);
        end;
        if List.Enabled then Ink := clWindowText else Ink := Painter.GrayColor;
        SelectObject(CD^.hdc, List.Font.Handle);
        Text(CD^.hdc, List.Columns[I].Caption, R, Aligns[List.Columns[I].Alignment] or DT_NOPREFIX or DT_END_ELLIPSIS,
          Ink);
        Message.Result := CDRF_SKIPDEFAULT;
      end;
    CDDS_POSTPAINT:
      begin
        // right of the last column
        Last := 0;
        for I := 0 to SendMessage(Head, HDM_GETITEMCOUNT, 0, 0) - 1 do
          if SendMessage(Head, HDM_GETITEMRECT, I, LPARAM(@R)) <> 0 then Last := Max(Last, R.Right);
        Windows.GetClientRect(Head, R);
        R.Left := Last;
        if R.Left < R.Right then FillPart(R, Painter.HeaderColor);
      end;
  end;
end;

// the selected row and a disabled list's rows are drawn here: a theme's own selection stays, whatever the state a
// custom draw gives back, and Windows draws a disabled list on its own light grey, in a dark theme too
procedure TListViewHook.WndProc(var Message: TMessage);
const
  HasGroups = LVM_FIRST + 175;      // LVM_ISGROUPVIEWENABLED
var
  List: TListView;
  CD: PNMLVCustomDraw;
  Row: Integer;
  Selected: Boolean;
  Empty, Head: TRect;
begin
  if Painter.OwnControls and DrawHeader(Message) then Exit;
  List := TListView(FControl);
  CD := PNMLVCustomDraw(TWMNotify(Message).NMHdr);
  if Message.Msg = WM_PAINT then KeepImages;
  // under what the program draws
  if not List.Enabled and IsCustomDraw(Message) and (CD^.nmcd.dwDrawStage = CDDS_PREPAINT) then
    Fill(CD^.nmcd.hdc, List.ClientRect, PaneColor(List));
  inherited WndProc(Message);
  if Message.Msg = WM_CREATE then FitMargins;      // a window made anew
  // Windows has made its images anew
  if (Message.Msg = WM_THEMECHANGED) or (Message.Msg = LVM_SETEXTENDEDLISTVIEWSTYLE) or
    (Message.Msg = WM_DPICHANGED_AFTERPARENT) then DrawMarks;
  if not IsCustomDraw(Message) then Exit;
  case CD^.nmcd.dwDrawStage of
    CDDS_PREPAINT:
      begin
        FDrawn := (Message.Result = CDRF_DODEFAULT) and ((List.ViewStyle = vsReport) and List.RowSelect or
          not List.Enabled and (List.Perform(HasGroups, 0, 0) = 0));
        if FDrawn then Message.Result := CDRF_NOTIFYITEMDRAW or CDRF_NOTIFYPOSTPAINT
        // the items' texts need their ground
        else if not List.Enabled and (Message.Result and CDRF_SKIPDEFAULT = 0) then
          Message.Result := Message.Result or CDRF_NOTIFYITEMDRAW;
      end;
    CDDS_POSTPAINT:
      if FDrawn and Painter.OwnControls and (List.ViewStyle = vsReport) then
      begin
        // under the last row the lines between the columns alone
        Empty := List.ClientRect;
        GetClientRect(HWND(List.Perform(LVM_GETHEADER, 0, 0)), Head);
        Empty.Top := Head.Bottom;
        if List.Items.Count > 0 then
        begin
          Head := Rect(LVIR_BOUNDS, 0, 0, 0);
          List.Perform(LVM_GETITEMRECT, List.Items.Count - 1, LPARAM(@Head));
          Empty.Top := Max(Empty.Top, Head.Bottom);
        end;
        if Empty.Top < Empty.Bottom then
        begin
          // a disabled list has its ground already, with what the program drew on it
          if List.Enabled then Fill(CD^.nmcd.hdc, Empty, List.Color);
          DrawColumns(CD^.nmcd.hdc, Empty.Top, Empty.Bottom);
        end;
      end;
    CDDS_ITEMPREPAINT:
      if FDrawn then
      begin
        Row := CD^.nmcd.dwItemSpec;
        Selected := (List.Perform(LVM_GETITEMSTATE, Row, LVIS_SELECTED) <> 0) and
          (List.Focused or not List.HideSelection);
        // with OwnControls all: Windows would draw blue lines between the columns
        if not List.Enabled or Selected or Painter.OwnControls then
        begin
          DrawRow(CD^.nmcd.hdc, Row, Selected, List.HotTrack and (CD^.nmcd.uItemState and CDIS_HOT <> 0));
          Message.Result := CDRF_SKIPDEFAULT;
        end;
      end
      else if not List.Enabled then
      begin
        CD^.clrTextBk := ColorToRGB(PaneColor(List));
        if Message.Result = CDRF_DODEFAULT then CD^.clrText := ColorToRGB(RowColor(List));
      end;
  end;
end;

{ TTreeViewHook }

constructor TTreeViewHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  if TWinControl(AOwner).HandleAllocated then SetBuffered;
end;

// Windows paints it in one piece, else it is erased first. D7 Studio's VCL has it so already
procedure TTreeViewHook.SetBuffered;
const
  Buffer = 4;                  // TVS_EX_DOUBLEBUFFER
begin
  FControl.Perform($112C {TVM_SETEXTENDEDSTYLE}, Buffer, Buffer);
end;

// the row's box, and on it its button, image and text where the tree puts them
procedure TTreeViewHook.DrawRow(DC: HDC; Item: HTREEITEM; const Row: TRect);
const
  ImageGap = 3;               // between an image and its text
  Glyphs: array[Boolean] of Integer = (GLPS_CLOSED, GLPS_OPENED);
var
  Tree: TTreeViewAccess;
  Node: TTVItem;
  Place, G: TRect;
  Caption: array[0..259] of Char;
  Images: HIMAGELIST;
  X, W, H: Integer;
  Data: HTHEME;
  Size: TSize;
begin
  Tree := TTreeViewAccess(FControl);
  FillChar(Node, SizeOf(Node), 0);
  Node.mask := TVIF_CHILDREN or TVIF_IMAGE or TVIF_STATE or TVIF_TEXT;
  Node.stateMask := TVIS_EXPANDED;
  Node.hItem := Item;
  Node.pszText := Caption;
  Node.cchTextMax := Length(Caption);
  Tree.Perform(TVM_GETITEM, 0, LPARAM(@Node));
  HTREEITEM(Pointer(@Place)^) := Item;
  Tree.Perform(TVM_GETITEMRECT, 1, LPARAM(@Place));
  Fill(DC, Row, Tree.Color);
  Painter.Row(DC, Row, Tree.Color, RowColor(Tree));
  X := Place.Left;
  Images := HIMAGELIST(Tree.Perform(TVM_GETIMAGELIST, TVSIL_NORMAL, 0));
  if Images <> 0 then
  begin
    ImageList_GetIconSize(Images, W, H);
    Dec(X, W + ImageGap);
    ImageList_Draw(Images, Node.iImage, DC, X, (Row.Top + Row.Bottom - H) div 2, ILD_TRANSPARENT);
  end;
  if Tree.ShowButtons and (Node.cChildren > 0) then
  begin
    Data := OpenThemeData(Tree.Handle, 'TreeView');
    if Data <> 0 then
    begin
      GetThemePartSize(Data, DC, TVP_GLYPH, GLPS_CLOSED, nil, TS_TRUE, Size);
      G := Bounds(X - (Tree.Indent + ImageGap + Size.cx) div 2, (Row.Top + Row.Bottom - Size.cy) div 2,
        Size.cx, Size.cy);
      DrawPart(Data, DC, TVP_GLYPH, Glyphs[Node.state and TVIS_EXPANDED <> 0], G, nil);
      CloseThemeData(Data);
    end;
  end;
  SelectObject(DC, Tree.Font.Handle);
  Text(DC, Caption, Rect(Place.Left + 2, Row.Top, Row.Right, Row.Bottom), DT_LEFT or DT_NOPREFIX, Tree.Font.Color);
end;

procedure TTreeViewHook.WndProc(var Message: TMessage);
var
  Tree: TTreeViewAccess;
  CD: PNMCustomDraw;
  B: TBuffer;
  Item: HTREEITEM;
begin
  // buffered it paints its ground too; a disabled one gets that of TPaneHook
  if (Message.Msg = WM_ERASEBKGND) and FControl.Enabled then
  begin
    Message.Result := 1;
    Exit;
  end;
  inherited WndProc(Message);
  if Message.Msg = WM_CREATE then SetBuffered;
  if not IsCustomDraw(Message) or FControl.Enabled and not Painter.OwnControls then Exit;
  Tree := TTreeViewAccess(FControl);
  CD := PNMCustomDraw(TWMNotify(Message).NMHdr);
  case CD^.dwDrawStage of
    CDDS_PREPAINT:
      if Message.Result = CDRF_DODEFAULT then Message.Result := CDRF_NOTIFYITEMDRAW;
    CDDS_ITEMPREPAINT:
      begin
        if not Tree.Enabled then
        begin
          // the VCL has the texts on its Color
          PNMTVCustomDraw(CD)^.clrTextBk := ColorToRGB(PaneColor(Tree));
          Exit;
        end;
        Item := HTREEITEM(CD^.dwItemSpec);
        if (Message.Result <> CDRF_DODEFAULT) or IsRectEmpty(CD^.rc) or
          (Tree.Perform(TVM_GETITEMSTATE, WPARAM(Item), TVIS_SELECTED) and TVIS_SELECTED = 0) or
          Tree.HideSelection and not Tree.Focused then Exit;
        B := BeginBuffer(CD^.hdc, CD^.rc);
        DrawRow(B.DC, Item, CD^.rc);
        EndBuffer(B);
        Message.Result := CDRF_SKIPDEFAULT;
      end;
  end;
end;

{ TRichHook }

// it has the theme's colours
function TRichHook.Fainter: Boolean;
begin
  Result := Painter.OwnControls and not FControl.Enabled and not LightNow;
end;

// it is painted here
function TRichHook.Own: Boolean;
begin
  Result := {$IFDEF UNICODE} not FControl.Enabled {$ELSE} Fainter {$ENDIF};
end;

procedure TRichHook.WndProc(var Message: TMessage);
begin
  if not Own or (Message.Msg = WM_ENABLE) and not Fainter then FOldProc(Message)
  else if Message.Msg <> WM_ENABLE then
    {$IFDEF UNICODE}
    inherited WndProc(Message);
    {$ELSE}
    if Message.Msg = WM_PAINT then PaintFainter(Message) else FOldProc(Message);
    {$ENDIF}
  {$IFNDEF UNICODE}
  case Message.Msg of
    WM_CREATE: FZoom := 0;
    WM_SETFONT, CM_FONTCHANGED: FitZoom;
  end;
  {$ENDIF}
  if Message.Msg = CM_ENABLEDCHANGED then FControl.Invalidate;
end;

{$IFNDEF UNICODE}
// Delphi 7's rich edit is told its font in points, of which it makes pixels for the system's DPI: its texts are
// enlarged as a whole for that of the form. Not when they are as large as the font already, nor when the program has
// enlarged them itself
procedure TRichHook.FitZoom;
const
  EM_GETZOOM = WM_USER + 224;
  EM_SETZOOM = WM_USER + 225;
var
  Edit: TCustomRichEdit;
  Part, Whole, Dpi, High: Integer;
begin
  Edit := TCustomRichEdit(FControl);
  if not Edit.HandleAllocated then Exit;
  Part := 0;
  Whole := 0;
  Edit.Perform(EM_GETZOOM, WPARAM(@Part), LPARAM(@Whole));
  if (Part <> Whole) and ((Part <> FZoom) or (Whole <> 96)) then Exit;
  Dpi := LaidOutFor(Edit);
  // in px: what it makes of its font without this
  High := MulDiv(Edit.DefAttributes.Size, Screen.PixelsPerInch, 72);
  if (Dpi <= 96) or (2 * 96 * Abs(TControlAccess(Edit).Font.Height) <= High * (96 + Dpi)) then Dpi := 0;
  if Dpi = FZoom then Exit;
  FZoom := Dpi;
  if Dpi = 0 then Edit.Perform(EM_SETZOOM, 0, 0) else Edit.Perform(EM_SETZOOM, Dpi, 96);
end;

// Delphi 7's older rich edit paints on its window alone: what it has painted there is changed after that, and no more,
// as the rest is fainter already
procedure TRichHook.PaintFainter(var Message: TMessage);
var
  Wnd: HWND;
  Region: HRGN;
  DC: HDC;
  B: TBuffer;
begin
  Wnd := TWinControl(FControl).Handle;
  Region := CreateRectRgn(0, 0, 0, 0);
  GetUpdateRgn(Wnd, Region, False);
  FOldProc(Message);
  DC := GetDC(Wnd);
  SelectClipRgn(DC, Region);
  B := BeginBuffer(DC, FControl.ClientRect);
  BitBlt(B.DC, 0, 0, B.R.Right, B.R.Bottom, DC, 0, 0, SRCCOPY);
  Finish(B);
  EndBuffer(B);
  ReleaseDC(Wnd, DC);
  DeleteObject(Region);
end;

{$ELSE}
procedure TRichHook.Paint(DC: HDC);
var
  Wnd: HWND;
begin
  Wnd := TWinControl(FControl).Handle;
  if (FTold = Wnd) <> Fainter then
  begin
    // one made disabled knows it by its style; after such a theme it is told that again
    if Fainter then FTold := Wnd else FTold := 0;
    SendOld(Ord(Fainter), WM_ENABLE);
  end;
  PaintOld(DC, TControlAccess(FControl).Color, WM_PRINTCLIENT);
end;
{$ENDIF}

procedure TRichHook.Finish(const B: TBuffer);
var
  Face, Text: Integer;
  Contrast: Single;
begin
  if Fainter then
  begin
    with TControlAccess(FControl) do ChangeGround(B, B.R, Color, Color, Opacity[True]);
    Exit;
  end;
  // Windows' own, on clBtnFace: on white, with the text as it is
  Face := GetGValue(ColorToRGB(clBtnFace));
  Text := GetGValue(ColorToRGB(clGrayText));
  Contrast := 1;
  if Face <> Text then Contrast := (GetGValue(ColorToRGB(clWindow)) - Text) / (Face - Text);
  ChangeGround(B, B.R, clBtnFace, clWindow, Contrast);
end;

{ TGridHook }

// the lines of the fixed cells are black, with raised edges: left out. The control that edits a cell lies on the grid
constructor TGridHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  with TGridAccess(AOwner) do
  begin
    Options := Options - [goFixedVertLine, goFixedHorzLine];
    if FixedRows > 0 then RowHeights[0] := ScaledFor(TControl(AOwner), GridHeader);
    SetWindowLong(Handle, GWL_STYLE, GetWindowLong(Handle, GWL_STYLE) or WS_CLIPCHILDREN);
  end;
end;

procedure TGridHook.Paint(DC: HDC);
var
  Grid: TGridAccess;
  Col, Row, Wide: Integer;
  Info: TGridDrawInfo;
  Chosen: TGridRect;

  // the line under a cell, one in a darker shade of its ground under the header, and the one at its right; none there
  // for the last column, which goes to the grid's edge
  procedure Lines(Row: Integer; Header: Boolean);
  var
    R: TRect;
    Ground, Under: TColor;
  begin
    R := Grid.BoxRect(Col, Row, Col, Row);
    if Header then
    begin
      Ground := Painter.HeaderColor;
      Under := Blend(Ground, clWindowText, 0.1);
      Fill(DC, R, Ground);
      Text(DC, Grid.GetEditText(Col, Row), Rect(R.Left + 2, R.Top, R.Right, R.Bottom), DT_NOPREFIX, clWindowText);
    end
    else
    begin
      Ground := Grid.Color;
      Under := Painter.LineColor(Ground);
    end;
    if Col < Grid.ColCount - 1 then
      Fill(DC, Rect(R.Right, R.Top, R.Right + Wide, R.Bottom), Painter.LineColor(Ground))
    else
    begin
      Fill(DC, Rect(R.Right, R.Top, Grid.ClientWidth, R.Bottom), Ground);
      R.Right := Grid.ClientWidth;
    end;
    Fill(DC, Rect(R.Left, R.Bottom, R.Right + Wide, R.Bottom + Wide), Under);
  end;

  // a chosen cell as the others are
  procedure Plain;
  var
    R: TRect;
  begin
    R := Grid.BoxRect(Col, Row, Col, Row);
    Grid.Canvas.Handle := DC;
    Grid.Canvas.Font := Grid.Font;
    Grid.Canvas.Brush.Color := Grid.Color;
    if Grid.DefaultDrawing then Grid.Canvas.FillRect(R);
    Grid.DrawCell(Col, Row, R, []);
    Grid.Canvas.Handle := 0;
    SelectObject(DC, Grid.Font.Handle);
  end;

begin
  Grid := TGridAccess(FControl);
  PaintOld(DC, TControlAccess(FControl).Color);
  SelectObject(DC, Grid.Font.Handle);
  Grid.CalcDrawInfo(Info);
  Wide := Max(Info.Vert.EffectiveLineWidth, 1);      // GridLineWidth, which RAD Studio's VCL scales with the DPI
  Chosen := Grid.Selection;
  for Col := Grid.LeftCol to Min(Grid.LeftCol + Grid.VisibleColCount, Grid.ColCount - 1) do
  begin
    if Grid.FixedRows > 0 then Lines(0, True);
    for Row := Grid.TopRow to Min(Grid.TopRow + Grid.VisibleRowCount, Grid.RowCount - 1) do
    begin
      if not Grid.Enabled and (Col >= Chosen.Left) and (Col <= Chosen.Right) and (Row >= Chosen.Top) and
        (Row <= Chosen.Bottom) then Plain;
      Lines(Row, False);
    end;
  end;
end;

// the program can have drawn the cells: a disabled grid's are made fainter as they are
procedure TGridHook.Finish(const B: TBuffer);
begin
  if not FControl.Enabled then
    ChangeGround(B, B.R, TControlAccess(FControl).Color, PaneColor(FControl), Opacity[True]);
end;

{ TStatusBarHook }

procedure TStatusBarHook.WndProc(var Message: TMessage);
begin
  if not TakeBarColor(Message) then inherited WndProc(Message);
end;

procedure TStatusBarHook.Paint(DC: HDC);
var
  Bar: TStatusBar;
  I: Integer;
  R, C: TRect;
  D: TDrawItemStruct;
begin
  Bar := TStatusBar(FControl);
  C := Bar.ClientRect;
  Fill(DC, C, Bar.Color);
  if Painter.StatusLines then Fill(DC, Rect(C.Left, C.Top, C.Right, C.Top + 1), Painter.LineColor(Bar.Color));
  SelectObject(DC, Bar.Font.Handle);
  if Bar.SimplePanel then
    Text(DC, Bar.SimpleText, Rect(C.Left + 2, C.Top, C.Right, C.Bottom), DT_NOPREFIX, Bar.Font.Color)
  else
    for I := 0 to Bar.Panels.Count - 1 do
      if Bar.Perform(SB_GETRECT, I, LPARAM(@R)) <> 0 then
      begin
        if Bar.Panels[I].Style = psOwnerDraw then
        begin
          FillChar(D, SizeOf(D), 0);
          D.itemID := I;
          D.hwndItem := Bar.Handle;
          D.hDC := DC;
          D.rcItem := R;
          Bar.Perform(CN_DRAWITEM, 0, LPARAM(@D));
        end
        else
          Text(DC, Bar.Panels[I].Text, Rect(R.Left + 2, C.Top, R.Right - 2, C.Bottom),
            Aligns[Bar.Panels[I].Alignment] or DT_NOPREFIX, Bar.Font.Color);
        if Painter.StatusLines and (I < Bar.Panels.Count - 1) then
          Fill(DC, Rect(R.Right, C.Top + 3, R.Right + 1, C.Bottom - 3), Painter.LineColor(Bar.Color));
      end;
  if (GetWindowLong(Bar.Handle, GWL_STYLE) and SBARS_SIZEGRIP <> 0) and not IsZoomed(GetParentForm(Bar).Handle) then
    Painter.Grip(DC, C, Bar.Color);
end;

{ TPaintedHook }

// the VCL's painting, or Windows' own, on Ground
procedure TPaintedHook.PaintOld(DC: HDC; Ground: TColor; Msg: Cardinal);
begin
  Fill(DC, FControl.ClientRect, Ground);
  if Msg = WM_PRINTCLIENT then SendOld(DC, Msg, PRF_CLIENT) else SendOld(DC, Msg);
end;

procedure TPaintedHook.Finish(const B: TBuffer);
begin
end;

function TPaintedHook.PaintsPart: Boolean;
begin
  Result := False;
end;

// What is drawn on DC leaves out the controls Target shows nothing under: they can cover nearly all of a large one.
// Windows leaves them out of what it has painted, but for what shows through a window with a shape of its own
procedure TPaintedHook.LeaveCovered(DC, Target: HDC);
var
  I: Integer;
  R: TRect;
begin
  with TWinControl(FControl) do
    for I := 0 to ControlCount - 1 do
      if (Controls[I] is TWinControl) and Controls[I].Visible then
      begin
        R := Controls[I].BoundsRect;
        if not RectVisible(Target, R) then ExcludeClipRect(DC, R.Left, R.Top, R.Right, R.Bottom);
      end;
end;

procedure TPaintedHook.WndProc(var Message: TMessage);
var
  Control: TWinControl;
  PS: TPaintStruct;
  DC: HDC;
  R: TRect;
  B: TBuffer;
begin
  Control := TWinControl(FControl);
  case Message.Msg of
    WM_ERASEBKGND:
      Message.Result := 1;
    WM_PAINT:
      begin
        DC := HDC(Message.WParam);
        if DC = 0 then DC := BeginPaint(Control.Handle, PS);
        if not PaintsPart or (GetClipBox(DC, R) = ERROR) then R := Control.ClientRect;
        B := BeginBuffer(DC, R);
        try
          if PaintsPart then LeaveCovered(B.DC, DC);
          Paint(B.DC);
          Finish(B);
        finally
          EndBuffer(B);
          if Message.WParam = 0 then EndPaint(Control.Handle, PS);
        end;
        Message.Result := 0;
      end;
  else
    inherited WndProc(Message);
  end;
end;

{ TGroundHook }

function TGroundHook.IsPlain(const R: TRect): Boolean;
begin
  Result := False;
end;

function TGroundHook.PaintsPart: Boolean;
begin
  Result := True;
end;

// all of it as the VCL or Windows draws it
procedure TGroundHook.PaintWhole(DC: HDC);
begin
  SendOld(DC, WM_ERASEBKGND, LPARAM(DC));
  SendOld(DC, WM_PAINT);
end;

// the controls on it, a tab control's pages too, have it paint their ground, by the messages for it and WM_PRINTCLIENT
procedure TGroundHook.WndProc(var Message: TMessage);
var
  DC: HDC;
  R: TRect;
  B: TBuffer;
begin
  case Message.Msg of
    WM_PAINT, WM_ERASEBKGND, WM_PRINTCLIENT:
      // what the VCL or Windows draws goes to the window in one piece too: they erase it first
      if not Own and ((Message.Msg = WM_PRINTCLIENT) or (Message.Msg = WM_ERASEBKGND) and
        (WindowFromDC(HDC(Message.WParam)) <> TWinControl(FControl).Handle)) then FOldProc(Message)
      else if Message.Msg = WM_PAINT then
      begin
        FPainting := True;
        try
          inherited WndProc(Message);
        finally
          FPainting := False;
        end;
      end
      else
      begin
        // not on its own window, where the whole is painted right after
        DC := HDC(Message.WParam);
        if not FPainting and (WindowFromDC(DC) <> TWinControl(FControl).Handle) then
        begin
          // in one piece on the window of a control: the VCL's own frame of a group box would be seen before ours
          if GetClipBox(DC, R) = NULLREGION then R := Rect(0, 0, 0, 0);
          if IsPlain(R) then Fill(DC, R, TControlAccess(FControl).Color)
          else if not IsRectEmpty(R) then
          begin
            FPainting := True;   // a graphic control on it asks for its ground too
            B := BeginBuffer(DC, R);
            try
              Paint(B.DC);
            finally
              EndBuffer(B);
              FPainting := False;
            end;
          end;
        end;
        Message.Result := 1;
      end;
  else
    inherited WndProc(Message);
  end;
end;

{ TTabsHook }

function TTabsHook.Own: Boolean;
begin
  Result := Painter.OwnControls and (GetWindowLong(TWinControl(FControl).Handle, GWL_STYLE) and
    (TCS_BOTTOM or TCS_VERTICAL or TCS_BUTTONS or TCS_MULTILINE or TCS_OWNERDRAWFIXED) = 0) and
    (FControl.Perform(TCM_GETIMAGELIST, 0, 0) = 0);
end;

procedure TTabsHook.Paint(DC: HDC);
begin
  if Own then Painter.Tabs(DC, TCustomTabControl(FControl)) else PaintWhole(DC);
end;

{ TGroupBoxHook }

function TGroupBoxHook.Own: Boolean;
begin
  Result := Painter.OwnControls;
end;

// Inside its frame, under its caption and beside its labels, as most controls are: an edit field asks for its ground a
// dozen times for one painting, each of which would be that of the whole box. Not for a class that can paint more
function TGroupBoxHook.IsPlain(const R: TRect): Boolean;
var
  Box: TWinControl;
  Common: TRect;
  I: Integer;
begin
  Box := TWinControl(FControl);
  Result := ((Box.ClassType = TGroupBox) or (Box.ClassType = TRadioGroup)) and (R.Left >= Radius) and
    (R.Top >= 2 * Abs(TControlAccess(Box).Font.Height)) and (R.Right <= Box.Width - Radius) and
    (R.Bottom <= Box.Height - Radius);
  for I := 0 to Box.ControlCount - 1 do
    Result := Result and ((Box.Controls[I] is TWinControl) or not Box.Controls[I].Visible or
      not IntersectRect(Common, R, Box.Controls[I].BoundsRect));
end;

procedure TGroupBoxHook.Paint(DC: HDC);
begin
  if not Own then
  begin
    PaintWhole(DC);
    Exit;
  end;
  PaintOld(DC, TControlAccess(FControl).Color);
  Painter.GroupBox(DC, TCustomGroupBox(FControl));
end;

{ TButtonHook }

// by Windows' custom draw: Windows follows the mouse, and paints the button again as its state changes
procedure TButtonHook.WndProc(var Message: TMessage);
var
  State: UINT;
  B: TBuffer;
begin
  inherited WndProc(Message);
  if not Painter.OwnControls or not TakeDraw(FControl, Message, B) then Exit;
  State := PNMCustomDraw(TWMNotify(Message).NMHdr)^.uItemState;
  Painter.Button(B.DC, TButton(FControl), B.R, State and CDIS_HOT <> 0, State and CDIS_SELECTED <> 0);
  EndBuffer(B);
end;

{ TCheckHook }

// Windows' own painting would have the parent painted under it first; what it draws besides WM_PAINT comes as a custom
// draw
procedure TCheckHook.WndProc(var Message: TMessage);
var
  B: TBuffer;
begin
  inherited WndProc(Message);
  if not TakeDraw(FControl, Message, B) then Exit;
  Paint(B.DC);
  EndBuffer(B);
end;

// the mark, in the size of Windows', then the caption, in several lines when the control's style says so
procedure TCheckHook.Paint(DC: HDC);
const
  Hot = $0200;                 // BST_HOT
  Gap = 4;                     // between the mark and the caption, at 96 dpi
var
  Control: TWinControl;
  R, Mark, Place: TRect;
  Look, State, Size, Room: Integer;
  Style, Flags: Cardinal;
  S: string;
begin
  Control := TWinControl(FControl);
  R := Control.ClientRect;
  Style := GetWindowLong(Control.Handle, GWL_STYLE);
  Fill(DC, R, TControlAccess(Control.Parent).Color);
  State := Control.Perform(BM_GETSTATE, 0, 0);
  Look := 1;
  if not Control.Enabled then Look := 4
  else if State and BST_PUSHED <> 0 then Look := 3
  else if State and Hot <> 0 then Look := 2;
  Inc(Look, 4 * (State and (BST_CHECKED or BST_INDETERMINATE)));
  Size := MarkSize(Control);
  Room := Size + ScaledFor(Control, Gap);
  Mark := Bounds(0, (R.Bottom - Size) div 2, Size, Size);
  Place := R;
  if Style and BS_LEFTTEXT <> 0 then
  begin
    OffsetRect(Mark, R.Right - Size, 0);
    Dec(Place.Right, Room);
  end
  else
    Inc(Place.Left, Room);
  Painter.Mark(DC, Mark, Control is TRadioButton, Look, Painter.OnBar(TControlAccess(Control.Parent).Color));
  S := TControlAccess(Control).Caption;
  if S = '' then Exit;
  SelectObject(DC, TControlAccess(Control).Font.Handle);
  Flags := CaptionFlags(Control) and not DT_CENTER;
  if Style and BS_MULTILINE <> 0 then Flags := Flags or DT_WORDBREAK else Flags := Flags or DT_SINGLELINE;
  R := Place;
  DrawText(DC, PChar(S), Length(S), R, Flags or DT_CALCRECT);
  OffsetRect(R, 0, (Place.Bottom - (R.Bottom - R.Top)) div 2 - R.Top);
  TextLines(DC, S, R, Flags, CaptionColor(Control, TControlAccess(Control.Parent).Color));
  if FocusShown(Control) then
  begin
    InflateRect(R, ScaledFor(Control, 2), ScaledFor(Control, 1));
    FocusLine(DC, R);
  end;
end;

{ TStaticHook }

procedure TStaticHook.WndProc(var Message: TMessage);
begin
  if not Painter.OwnControls then
  begin
    FOldProc(Message);
    Exit;
  end;
  inherited WndProc(Message);
  // Windows has drawn it at once
  if (Message.Msg = WM_SETTEXT) or (Message.Msg = WM_ENABLE) then FControl.Invalidate;
end;

procedure TStaticHook.Paint(DC: HDC);
var
  Control: TStaticText;
  Ground: TColor;
  Flags: Cardinal;
begin
  Control := TStaticText(FControl);
  Ground := CaptionGround(Control);
  Fill(DC, Control.ClientRect, Ground);
  Flags := CaptionFlags(Control) and not DT_CENTER or Aligns[Control.Alignment] or DT_WORDBREAK or DT_EXPANDTABS;
  if not Control.ShowAccelChar then Flags := Flags or DT_NOPREFIX;
  SelectObject(DC, Control.Font.Handle);
  TextLines(DC, Control.Caption, Control.ClientRect, Control.DrawTextBiDiModeFlags(Flags),
    CaptionColor(Control, Ground));
end;

{ TPageHook }

constructor TPageHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FGround := clNone;
  KeepPainted;
end;

procedure TPageHook.Renew(Resized: Boolean);
begin
  FGround := clNone;
  KeepPainted;
end;

// it has one colour: Windows' style has had a page in shades before Windows 10
function TPageHook.IsPlain: Boolean;
begin
  Result := Painter.OwnControls or (WindowsBuild >= 10240);
end;

// Anew: it can be another one since, as when the program has given the page a Color
function TPageHook.Ground(Anew: Boolean): TColor;
var
  X, Y: Integer;
  B: TBuffer;
begin
  if Painter.OwnControls then Result := TControlAccess(FControl).Color
  else
  begin
    if Anew or (FGround = clNone) then
    begin
      // a pixel in the middle, as the VCL draws it
      X := FControl.ClientWidth div 2;
      Y := FControl.ClientHeight div 2;
      B := BeginBuffer(0, Bounds(X, Y, 1, 1));
      SendOld(B.DC, WM_ERASEBKGND, LPARAM(B.DC));
      FGround := GetPixel(B.DC, X, Y);
      EndBuffer(B);
    end;
    Result := FGround;
  end;
end;

// of the window class, which all pages share
procedure TPageHook.KeepPainted;
const
  Styles = CS_HREDRAW or CS_VREDRAW;
var
  Wnd: HWND;
  Style: Integer;
begin
  if not FKept and not IsPlain or not TWinControl(FControl).HandleAllocated then Exit;
  FKept := IsPlain;
  Wnd := TWinControl(FControl).Handle;
  Style := GetClassLong(Wnd, GCL_STYLE);
  if FKept then Style := Style and not Styles else Style := Style or Styles;
  SetClassLong(Wnd, GCL_STYLE, Style);
end;

procedure TPageHook.WndProc(var Message: TMessage);
var
  DC: HDC;
begin
  if (Message.Msg <> WM_ERASEBKGND) and (Message.Msg <> WM_PRINTCLIENT) or not IsPlain then
  begin
    inherited WndProc(Message);
    if Message.Msg = WM_CREATE then KeepPainted;
    Exit;
  end;
  // the controls on it ask for it too, on their own windows
  DC := HDC(Message.WParam);
  Fill(DC, FControl.ClientRect, Ground((Message.Msg = WM_ERASEBKGND) and
    (WindowFromDC(DC) = TWinControl(FControl).Handle)));
  if (Message.Msg = WM_PRINTCLIENT) and not Painter.OwnControls then
    TWinControlAccess(FControl).PaintControls(DC, nil);
  Message.Result := 1;
end;

{ TTrackHook }

// Windows keeps a picture of the slider, which it draws anew with this
procedure TTrackHook.Renew(Resized: Boolean);
begin
  if TWinControl(FControl).HandleAllocated then FControl.Perform(WM_THEMECHANGED, 0, 0);
end;

procedure TTrackHook.WndProc(var Message: TMessage);
var
  CD: PNMCustomDraw;
begin
  inherited WndProc(Message);
  if not IsCustomDraw(Message) then Exit;
  CD := PNMCustomDraw(TWMNotify(Message).NMHdr);
  if CD^.dwDrawStage = CDDS_PREPAINT then Message.Result := CDRF_NOTIFYITEMDRAW
  else if CD^.dwDrawStage = CDDS_ITEMPREPAINT then
    case CD^.dwItemSpec of
      TBCD_CHANNEL, TBCD_THUMB:
        begin
          // on white panes the channel stays Windows' own, as in System
          if (CD^.dwItemSpec = TBCD_CHANNEL) and Painter.FWhite then Exit;
          if CD^.dwItemSpec = TBCD_CHANNEL then FillBox(CD^.hdc, CD^.rc, Painter.BarColor, Painter.FrameColor)
          else Fill(CD^.hdc, CD^.rc, ValueColor(FControl));
          Message.Result := CDRF_SKIPDEFAULT;
        end;
    end;
end;

type
  TComboInfo = record          // COMBOBOXINFO
    Size: DWORD;
    Item, Button: TRect;
    State: DWORD;
    Combo, Edit, List: HWND;
  end;

function ReadCombo(Combo: TControl; out Info: TComboInfo): Boolean;
begin
  FillChar(Info, SizeOf(Info), 0);
  Info.Size := SizeOf(Info);
  Result := Combo.Perform($0164 {CB_GETCOMBOBOXINFO}, 0, LPARAM(@Info)) <> 0;
end;

{ TTintedHook }

// Windows' blue and green are changed only where no text is: ClearType's edges have colours too
procedure TTintedHook.Change(Row: PPixels; Count: Integer);
var
  Accent: TColor;
begin
  if FControl is TProgressBar then Accent := ValueColor(FControl) else Accent := clNone;
  TintPixels(Row, Count, True, Accent);
end;

function TTintedHook.Empty: TColor;
begin
  if Painter.Dark then Result := RGB(WindowsGround, WindowsGround, WindowsGround) else Result := clWhite;
end;

procedure TTintedHook.Paint(DC: HDC);
begin
  PaintOld(DC, Empty, WM_PRINTCLIENT);
end;

// a combo box and a date field have a frame, which Windows draws grey, or white, in their client area
function TTintedHook.HasEdge: Boolean;
begin
  Result := (FControl is TCustomComboBox) or (FControl is TDateTimePicker);
end;

function TTintedHook.IsActive: Boolean;
var
  Wnd: HWND;
begin
  Wnd := TWinControl(FControl).Handle;
  Result := (GetFocus = Wnd) or IsChild(Wnd, GetFocus) or
    (FControl is TCustomComboBox) and (FControl.Perform(CB_GETDROPPEDSTATE, 0, 0) <> 0);
end;

// The sign Windows has drawn in the middle of R, a button, drawn as large as the form's DPI has it, in its colour and
// on its ground: Windows has one size for all. Codes: of the icon font, side by side. GdiFlush has been called
procedure TTintedHook.EnlargeSign(const B: TBuffer; const R: TRect; const Codes: array of Word; Size: Integer);
var
  Ground, Ink, Color: Integer;  // as pixels
  Old, Place: TRect;
  X, Y, I, Most, Far, Low, High: Integer;
  Row: PPixels;
begin
  Place := R;
  InflateRect(Place, -(R.Right - R.Left) div 6, -(R.Bottom - R.Top) div 6);
  if not IntersectRect(Place, Place, B.R) then Exit;
  Ground := RowOf(B, Place.Top - B.R.Top)[Place.Left - B.R.Left] and $FFFFFF;
  Ink := Ground;
  Most := 0;
  Old := Rect(MaxInt, MaxInt, 0, 0);
  for Y := Place.Top to Place.Bottom - 1 do
  begin
    Row := RowOf(B, Y - B.R.Top);
    for X := Place.Left to Place.Right - 1 do
    begin
      Color := Row[X - B.R.Left] and $FFFFFF;
      if Color = Ground then Continue;
      Old := Rect(Min(Old.Left, X), Min(Old.Top, Y), Max(Old.Right, X + 1), Max(Old.Bottom, Y + 1));
      Far := Abs(GetRValue(Color) - GetRValue(Ground)) + Abs(GetGValue(Color) - GetGValue(Ground)) +
        Abs(GetBValue(Color) - GetBValue(Ground));
      if Far <= Most then Continue;
      Most := Far;
      Ink := Color;
    end;
  end;
  if Most = 0 then Exit;
  Fill(B.DC, Old, Swapped(Ground));
  Size := ScaledFor(FControl, Size);
  Low := (Old.Left + Old.Right - Size * Length(Codes)) div 2;
  High := (Old.Top + Old.Bottom - Size) div 2;
  for I := 0 to Length(Codes) - 1 do
    Glyph(B.DC, Codes[I], Size, Bounds(Low + I * Size, High, Size, Size), Swapped(Ink), False);
end;

procedure TTintedHook.EnlargeSigns(const B: TBuffer);
const
  SignDown = $E70D;
  Calendar = $E787;
  Carets: array[Boolean, Boolean] of Word = (($EDD9, $EDDA), ($EDDB, $EDDC));    // left, right; up, down
type
  TPickerInfo = record         // DATETIMEPICKERINFO
    Size: DWORD;
    Check: TRect;
    CheckState: DWORD;
    Button: TRect;
    ButtonState: DWORD;
    Edit, UpDown, DropDown: HWND;
  end;
var
  Combo: TComboInfo;
  Picker: TPickerInfo;
  R: TRect;
  Upright, Second: Boolean;
begin
  if LaidOutFor(FControl) <= 96 then Exit;
  if FControl is TCustomComboBox then
  begin
    if ReadCombo(FControl, Combo) then EnlargeSign(B, Combo.Button, [SignDown], 8);
  end
  else if FControl is TDateTimePicker then
  begin
    FillChar(Picker, SizeOf(Picker), 0);
    Picker.Size := SizeOf(Picker);
    FControl.Perform($100E {DTM_GETDATETIMEPICKERINFO}, 0, LPARAM(@Picker));
    EnlargeSign(B, Picker.Button, [Calendar], 14);
  end
  else if FControl is TCustomUpDown then
  begin
    Upright := GetWindowLong(TWinControl(FControl).Handle, GWL_STYLE) and UDS_HORZ = 0;
    for Second := False to True do
    begin
      R := B.R;
      if Upright then
        if Second then R.Top := (R.Top + R.Bottom) div 2 else R.Bottom := (R.Top + R.Bottom) div 2
      else
        if Second then R.Left := (R.Left + R.Right) div 2 else R.Right := (R.Left + R.Right) div 2;
      EnlargeSign(B, R, [Carets[Upright, Second]], 6);
    end;
  end;
end;

procedure TTintedHook.Finish(const B: TBuffer);
var
  Control: TWinControl;
  Y, Saved: Integer;
begin
  GdiFlush;                    // the pixels are there
  for Y := 0 to B.R.Bottom - B.R.Top - 1 do Change(RowOf(B, Y), B.R.Right - B.R.Left);
  SelectClipRgn(B.DC, 0);      // Windows leaves that of a combo box's field, when the program draws it
  EnlargeSigns(B);
  if not HasEdge then Exit;
  Control := TWinControl(FControl);
  FActive := IsActive;
  // the frame of an edit field, whose corners go on with what is inside
  Control.Brush.Color := GetPixel(B.DC, B.R.Right - 4, B.R.Top + 3);
  Saved := ClipRing(B.DC, B.R, FrameOf(Control));
  Painter.Frame(B.DC, Control, B.R, FActive);
  RestoreDC(B.DC, Saved);
  Control.Brush.Color := TControlAccess(Control).Color;
end;

procedure TTintedHook.WndProc(var Message: TMessage);
begin
  inherited WndProc(Message);
  if (Message.Msg = CM_FOCUSCHANGED) and HasEdge and TWinControl(FControl).HandleAllocated then
    if IsActive <> FActive then FControl.Invalidate;
  if Message.Msg = CM_ENABLEDCHANGED then FControl.Invalidate;
end;

// the text of Combo, one without an edit, in the middle of its field, on what the box shows beside that
procedure DrawField(DC: HDC; Combo: TComboBox);
var
  Info: TComboInfo;
  S: string;
  Ground: TRect;
begin
  if not ReadCombo(Combo, Info) then Exit;
  // now and then Windows draws a line in another shade round the field
  Ground := Info.Item;
  InflateRect(Ground, 1, 1);
  Fill(DC, Ground, GetPixel(DC, Ground.Right, Info.Item.Top));
  if Combo.ItemIndex >= 0 then S := Combo.Items[Combo.ItemIndex] else S := '';
  SelectObject(DC, Combo.Font.Handle);
  // as far off the frame as at 96 dpi
  InflateRect(Info.Item, 1 - FocusSize(Combo), 1 - FocusSize(Combo));
  with Info.Item do
    Text(DC, S, Rect(Left + FocusSize(Combo), Top, Right, Bottom), DT_NOPREFIX, RowColor(Combo));
  if FocusShown(Combo) then FocusLine(DC, Info.Item);
end;

{ TToolComboHook }

constructor TToolComboHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  if not TWinControl(AOwner).HandleAllocated then Exit;
  TakeAround;
  if FControl.Parent is TToolBar then PlaceControls(TToolBar(FControl.Parent));
end;

procedure TToolComboHook.Renew(Resized: Boolean);
begin
  if Resized then Fit;
end;

procedure TToolComboHook.TakeAround;
var
  R: TRect;
begin
  GetWindowRect(TWinControl(FControl).Handle, R);
  FAround := R.Bottom - R.Top - FControl.Perform(CB_GETITEMHEIGHT, WPARAM(-1), 0);
  KeepHeight;
end;

// the program draws its rows, and tells their height
function TToolComboHook.DrawsRows: Boolean;
begin
  Result := GetWindowLong(TWinControl(FControl).Handle, GWL_STYLE) and
    (CBS_OWNERDRAWFIXED or CBS_OWNERDRAWVARIABLE) <> 0;
end;

// How high its field is to be, 0: as Windows has it. Windows makes the box 8 px higher than its text at every DPI:
// beside the buttons, which follow that, it would be too low
function TToolComboHook.FieldHeight: Integer;
const
  Room = 8;
begin
  Result := 0;
  if IsExcluded(FControl) then Exit;
  if Painter.ComboHeight > 0 then Result := ScaledFor(FControl, Painter.ComboHeight) - FAround
  else if (LaidOutFor(FControl) > 96) and not DrawsRows then
    Result := LineHeight(TControlAccess(FControl).Font) + ScaledFor(FControl, Room) - FAround;
end;

// On a tool bar the box is as high as the buttons: with each size, as when its list opens, Windows makes it as high as
// its font needs. The bar places its controls by giving them the height of its row first, for which Windows takes the
// height back: so not while it is being set, and in the midst of another message not after it either
procedure TToolComboHook.KeepHeight;
var
  Field: Integer;
  Bar: TToolBar;
  Waits: Boolean;
begin
  if FKeeping or not (FControl.Parent is TToolBar) or (FAround <= 0) or
    not TWinControl(FControl).HandleAllocated then Exit;
  Field := FieldHeight;
  if Field <= 0 then Exit;
  if FControl.Perform(CB_GETITEMHEIGHT, WPARAM(-1), 0) <> Field then
  begin
    Bar := TToolBar(FControl.Parent);
    Waits := csAlignmentNeeded in Bar.ControlState;
    Bar.DisableAlign;
    FKeeping := True;
    FControl.Perform(CB_SETITEMHEIGHT, WPARAM(-1), Field);
    FKeeping := False;
    if (FDepth > 0) and not Waits then Bar.ControlState := Bar.ControlState - [csAlignmentNeeded];
    Bar.EnableAlign;
  end;
  PlaceEdit;
end;

// the edit of a box that can be written in, as high as its text and in the middle: Windows has it fill the field, with
// the text at the top
procedure TToolComboHook.PlaceEdit;
var
  Info: TComboInfo;
  High: Integer;
begin
  if (TComboBox(FControl).Style <> csDropDown) or not ReadCombo(FControl, Info) or (Info.Edit = 0) then Exit;
  High := LineHeight(TControlAccess(FControl).Font);
  with Info.Item do
    if Bottom - Top > High then
      SetWindowPos(Info.Edit, 0, Left, Top + (Bottom - Top - High) div 2, Right - Left, High,
        SWP_NOZORDER or SWP_NOACTIVATE);
end;

// Windows' own box, but for a field that is higher than it needs: Windows has the text at its top, and nothing drawn
// beside an edit that does not fill it
function TToolComboHook.DrawsField: Boolean;
begin
  Result := (Painter.ComboHeight = 0) and (FControl.Parent is TToolBar) and
    (TComboBox(FControl).Style in [csDropDown, csDropDownList]) and (FieldHeight > 0);
end;

procedure TToolComboHook.Paint(DC: HDC);
begin
  PaintOld(DC, TControlAccess(FControl).Color);
end;

procedure TToolComboHook.Finish(const B: TBuffer);
begin
  if TComboBox(FControl).Style = csDropDown then Exit;
  SelectClipRgn(B.DC, 0);      // Windows leaves that of the field
  DrawField(B.DC, TComboBox(FControl));
end;

// The height the box has without a theme: what its font needs, or for one whose rows the program draws what that says
procedure TToolComboHook.TakeOwnHeight;
var
  Field: TMeasureItemStruct;
begin
  FControl.Perform(CM_FONTCHANGED, 0, 0);
  if not DrawsRows then Exit;
  FillChar(Field, SizeOf(Field), 0);
  Field.CtlType := ODT_COMBOBOX;
  Field.itemID := UINT(-1);
  FControl.Perform(CN_MEASUREITEM, 0, LPARAM(@Field));
  if Field.itemHeight > 0 then FControl.Perform(CB_SETITEMHEIGHT, WPARAM(-1), Field.itemHeight);
end;

// in another theme, or at another DPI
procedure TToolComboHook.Fit;
begin
  if not (FControl.Parent is TToolBar) or not TWinControl(FControl).HandleAllocated then Exit;
  if Painter.ComboHeight = 0 then TakeOwnHeight;
  KeepHeight;
  PlaceControls(TToolBar(FControl.Parent));
end;

// The bar gives the box the height of its row and puts it into the middle after that. Windows takes the height back, by
// way of the one its font needs: the box would jump at each sizing of the bar. So it gets its last place at once
procedure TToolComboHook.TakePlace(var Place: TWindowPos);
var
  R: TRect;
begin
  if (Place.flags and (SWP_NOMOVE or SWP_NOSIZE) <> 0) or not (FControl.Parent is TToolBar) or
    (TComboBox(FControl).Style = csSimple) or (Place.cy <> TToolBar(FControl.Parent).ButtonHeight) then Exit;
  GetWindowRect(Place.hwnd, R);
  if Place.cy <= R.Bottom - R.Top then Exit;
  Inc(Place.y, (Place.cy - (R.Bottom - R.Top)) div 2);
  Place.cy := R.Bottom - R.Top;
end;

procedure TToolComboHook.WndProc(var Message: TMessage);
begin
  if Message.Msg = WM_WINDOWPOSCHANGING then TakePlace(PWindowPos(Message.LParam)^);
  Inc(FDepth);
  try
    if ((Message.Msg = WM_PAINT) or (Message.Msg = WM_ERASEBKGND)) and not DrawsField then FOldProc(Message)
    else inherited WndProc(Message);
  finally
    Dec(FDepth);
  end;
  case Message.Msg of
    WM_CREATE: TakeAround;
    CN_COMMAND: KeepHeight;    // before the list gets its place under the box
    WM_SIZE, WM_THEMECHANGED, WM_SETFONT, CM_FONTCHANGED: FSized := True;
  end;
  // not while Windows is at it
  if not FSized or (FDepth > 0) then Exit;
  FSized := False;
  KeepHeight;
end;

{ TComboHook }

constructor TComboHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  if TWinControl(AOwner).HandleAllocated then TakeList;
end;

// the box can have got a new window while the hook was idle
procedure TComboHook.Renew(Resized: Boolean);
begin
  if not TWinControl(FControl).HandleAllocated then Exit;
  if not IsIdle and ((FList = nil) or (FList.Window = 0)) then TakeList;
  if FList <> nil then
  begin
    FList.FOff := IsIdle;
    FList.Follow(True);
  end;
end;

destructor TComboHook.Destroy;
begin
  FList.Free;
  inherited Destroy;
end;

procedure TComboHook.TakeList;
var
  Info: TComboInfo;
begin
  FreeAndNil(FList);
  if ReadCombo(FControl, Info) and (Info.List <> 0) then FList := TDropList.Create(TWinControl(FControl), Info.List);
end;

// By WM_PRINTCLIENT it would have the look of old. Its ground is one of Windows' own, white or a grey, while it is
// painted, as all else in it: they are tinted together
procedure TComboHook.Paint(DC: HDC);
begin
  FField.hwndItem := 0;
  FPainting := True;
  with TWinControl(FControl) do
  try
    if Painter.Dark then Brush.Color := ComboGround
    else if TControlAccess(FControl).Color = clWindow then Brush.Color := clWhite;
    PaintOld(DC, Empty);
  finally
    Brush.Color := TControlAccess(FControl).Color;
    FPainting := False;
  end;
end;

// a field that is no edit: the program draws it, or its text comes here, on what the field shows at its edge
procedure TComboHook.Finish(const B: TBuffer);
var
  Combo: TComboBox;
  M: TMessage;
begin
  inherited Finish(B);
  Combo := TComboBox(FControl);
  if FField.hwndItem <> 0 then
  begin
    FillChar(M, SizeOf(M), 0);
    M.Msg := CN_DRAWITEM;
    M.LParam := LPARAM(@FField);
    FField.hDC := B.DC;
    FOldProc(M);
    {$IFNDEF UNICODE}
    // RAD Studio's VCL has given the program a grey font
    if not Combo.Enabled then ChangeGround(B, FField.rcItem, Combo.Color, Combo.Color, Opacity[True]);
    {$ENDIF}
    Exit;
  end;
  if Combo.Style = csDropDownList then DrawField(B.DC, Combo);
end;

// the DPI the form of Control is laid out for
function LaidOutFor(Control: TControl): Integer;
var
  Form: TCustomForm;
begin
  Form := GetParentForm(Control);
  Result := 0;
  if Form <> nil then Result := TForm(Form).PixelsPerInch;
  if Result <= 0 then Result := 96;
end;

// Size, in px at 96 dpi, at that DPI
function ScaledFor(Control: TControl; Size: Integer): Integer;
begin
  Result := ThemeUi_AtDpi(Size, LaidOutFor(Control));
end;

procedure TComboHook.WndProc(var Message: TMessage);
const
  Field = $1000;               // ODS_COMBOBOXEDIT
begin
  if (Message.Msg = CN_DRAWITEM) and (PDrawItemStruct(Message.LParam)^.itemState and Field <> 0) then
  begin
    with PDrawItemStruct(Message.LParam)^ do itemState := itemState and not (ODS_SELECTED or ODS_FOCUS);
    if FPainting then
    begin
      FField := PDrawItemStruct(Message.LParam)^;
      Message.Result := 1;
      Exit;
    end;
  end
  else if Message.Msg = CN_DRAWITEM then
  begin
    // without a chosen row Windows asks for the focus of none: the VCL would draw its dotted line over the first
    if Integer(PDrawItemStruct(Message.LParam)^.itemID) >= 0 then
      DrawListRow(Message, TControlAccess(FControl).Color, nil);
    Message.Result := 1;
    Exit;
  end;
  inherited WndProc(Message);
  if Message.Msg = WM_CREATE then TakeList;
end;

{ TTurnedHook }

constructor TTurnedHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  if Painter.Dark then FitFont;
end;

// see WndProc
procedure TTurnedHook.FitFont;
begin
  if TWinControl(FControl).HandleAllocated then FControl.Perform(CM_FONTCHANGED, 0, 0);
end;

procedure TTurnedHook.Renew(Resized: Boolean);
begin
  FitFont;
end;

// ClearType's edges, whose colours are for a dark text, are left out
procedure TTurnedHook.WndProc(var Message: TMessage);
const
  Weights: array[Boolean] of Integer = (FW_NORMAL, FW_BOLD);
begin
  if (Message.Msg = WM_SETFONT) and Painter.Dark then
    with TControlAccess(FControl).Font do
      Message.WParam := WPARAM(KeptFont(Name, -Height, Weights[fsBold in Style], False));
  inherited WndProc(Message);
end;

function TTurnedHook.Empty: TColor;
begin
  Result := $FFFFFF;
end;

procedure TTurnedHook.Change(Row: PPixels; Count: Integer);
begin
  if Painter.Dark then TurnPixels(Row, Count, True);
  inherited Change(Row, Count);
end;

{ TBarCovers }

const
  BarClass = 'ThemeUi.Bar';
  BarKinds: array[Boolean] of TBarKind = (dbHorizontal, dbVertical);
  BarThumb = 8;                // the thumb's width, at 96 dpi
  BarSign = 8;                 // the arrows' size, there too
  // Visual Studio's colours of its dark theme, as opacities of white, in a light one of black, over the pane:
  // ScrollBarBackground, ScrollBarThumbBackground, ScrollBarArrowGlyph (the thumb's under the mouse too), that of a bar
  // without a thumb
  BarTrackShade = 0.028;
  BarThumbShade = 0.172;
  BarHotShade = 0.526;
  BarOffShade = 0.2;

function BarProc(Wnd: HWND; Msg: UINT; WParam: WPARAM; LParam: LPARAM): LRESULT; stdcall;
var
  PS: TPaintStruct;
begin
  Result := 0;
  case Msg of
    WM_NCHITTEST: Result := HTTRANSPARENT;
    WM_ERASEBKGND: Result := 1;
    WM_PAINT:
      begin
        BeginPaint(Wnd, PS);
        if Painter <> nil then TBarCovers(GetWindowLongPtr(Wnd, GWL_USERDATA)).PaintWindow(Wnd, PS.hdc);
        EndPaint(Wnd, PS);
      end;
  else
    Result := DefWindowProc(Wnd, Msg, WParam, LParam);
  end;
end;

// the window class Name, unless it is there already
procedure NeedClass(Name: PChar; Proc: Pointer);
var
  Cls: TWndClass;
begin
  if GetClassInfo(HInstance, Name, Cls) then Exit;
  FillChar(Cls, SizeOf(Cls), 0);
  Cls.lpfnWndProc := Proc;
  Cls.hInstance := HInstance;
  Cls.hCursor := LoadCursor(0, IDC_ARROW);
  Cls.lpszClassName := Name;
  Windows.RegisterClass(Cls);
end;

constructor TBarCovers.Create(Control: TWinControl);
begin
  inherited Create;
  FControl := Control;
  NeedClass(BarClass, @BarProc);
end;

destructor TBarCovers.Destroy;
var
  Kind: TBarKind;
begin
  for Kind := Low(Kind) to High(Kind) do
    if IsWindow(FBars[Kind].Wnd) then DestroyWindow(FBars[Kind].Wnd);
  inherited Destroy;
end;

function TBarCovers.Window: HWND;
begin
  if FControl.HandleAllocated then Result := FControl.Handle else Result := 0;
end;

// Info, of the bar Kind of Wnd or (Control) of a scroll bar's own window, as GetScrollBarInfo gives it: for the
// system's DPI. Made as Windows has the bar, for the window's
procedure FitBar(Wnd: HWND; Kind: TBarKind; Control: Boolean; var Info: TScrollBarInfo);
var
  Before, Button, Size: Integer;

  function Moved(Place: Integer): Integer;
  begin
    Result := Button + MulDiv(Place - Before, Size - 2 * Button, Size - 2 * Before);
  end;

begin
  if not Assigned(MetricsForDpi) then Exit;
  Before := Info.dxyLineButton;
  Button := MetricsForDpi(SM_CYVSCROLL, ThemeUi_DpiOf(Wnd));
  if (Button = Before) or (Button = GetSystemMetrics(SM_CYVSCROLL)) then Exit;
  // its side at the client area is where it is
  if Kind = dbVertical then
  begin
    if not Control then Info.rcScrollBar.Right := Info.rcScrollBar.Left + Button;
    Size := Info.rcScrollBar.Bottom - Info.rcScrollBar.Top;
  end
  else
  begin
    if not Control then Info.rcScrollBar.Bottom := Info.rcScrollBar.Top + Button;
    Size := Info.rcScrollBar.Right - Info.rcScrollBar.Left;
  end;
  Button := Min(Button, Size div 2);
  Info.dxyLineButton := Button;
  if (Info.xyThumbBottom <= Info.xyThumbTop) or (Size <= 2 * Before) then Exit;
  Info.xyThumbTop := Moved(Info.xyThumbTop);
  Info.xyThumbBottom := Moved(Info.xyThumbBottom);
end;

// what the bars lie on
function TBarCovers.Ground: TColor;
begin
  if FControl is TScrollBar then Result := TControlAccess(FControl.Parent).Color else Result := GroundOf(FControl);
end;

// where the control has the bar Kind (not the corner) now, False without one that is seen
function TBarCovers.Find(Kind: TBarKind; Style: Longint; out Info: TScrollBarInfo): Boolean;
const
  Styles: array[dbVertical..dbHorizontal] of Longint = (WS_VSCROLL, WS_HSCROLL);
  Objects: array[dbVertical..dbHorizontal] of Integer = (Integer(OBJID_VSCROLL), Integer(OBJID_HSCROLL));
var
  Which: Integer;
begin
  Which := Objects[Kind];
  if FControl is TScrollBar then
  begin
    Result := Kind = BarKinds[TScrollBar(FControl).Kind = sbVertical];
    Which := Integer(OBJID_CLIENT);
  end
  else
    Result := Style and Styles[Kind] <> 0;
  if not Result then Exit;
  FillChar(Info, SizeOf(Info), 0);
  Info.cbSize := SizeOf(Info);
  Result := GetScrollBarInfo(Window, Which, Info) and
    (Info.rgstate[0] and STATE_SYSTEM_INVISIBLE = 0) and not IsRectEmpty(Info.rcScrollBar);
  if Result then FitBar(Window, Kind, FControl is TScrollBar, Info);
end;

procedure TBarCovers.Follow(Raised: Boolean);
var
  Kind: TBarKind;
  Now: array[TBarKind] of TScrollBarInfo;
  Has: array[TBarKind] of Boolean;
  Style: Longint;
  Own, Parent, Over: HWND;
  New: Boolean;
  R: TRect;
begin
  Own := Window;
  if FFollowing or (Own = 0) then Exit;
  Style := GetWindowLong(Own, GWL_STYLE);
  // most controls have no bar, and this comes with each of their paintings
  if not FSeen and (FOff or (Style and (WS_VSCROLL or WS_HSCROLL) = 0) and not (FControl is TScrollBar)) then Exit;
  FFollowing := True;
  // painted again on another ground
  if Ground <> FGround then Raised := True;
  FGround := Ground;
  try
    for Kind := dbVertical to dbHorizontal do
      Has[Kind] := not FOff and (Style and WS_VISIBLE <> 0) and Find(Kind, Style, Now[Kind]);
    Has[dbCorner] := Has[dbVertical] and Has[dbHorizontal];
    if Has[dbCorner] then
    begin
      FillChar(Now[dbCorner], SizeOf(TScrollBarInfo), 0);
      with Now[dbVertical].rcScrollBar do
        Now[dbCorner].rcScrollBar := Rect(Left, Now[dbHorizontal].rcScrollBar.Top, Right,
          Now[dbHorizontal].rcScrollBar.Bottom);
    end;
    FSeen := Has[dbVertical] or Has[dbHorizontal];
    Parent := GetAncestor(Own, GA_PARENT);
    for Kind := Low(Kind) to High(Kind) do
      with FBars[Kind] do
      begin
        if (Wnd <> 0) and not IsWindow(Wnd) then Wnd := 0;
        if not Has[Kind] then
        begin
          if Wnd <> 0 then ShowWindow(Wnd, SW_HIDE);
          Continue;
        end;
        New := Raised;
        if Wnd = 0 then
        begin
          if Parent = GetDesktopWindow then
            // over all windows, as the list; it goes with the combo box's form
            Wnd := CreateWindowEx(WS_EX_TOPMOST or WS_EX_TOOLWINDOW or WS_EX_NOACTIVATE, BarClass, nil, WS_POPUP,
              0, 0, 0, 0, GetAncestor(FControl.Handle, GA_ROOT), 0, HInstance, nil)
          else
          begin
            // Windows then keeps off the control's neighbours as it paints the control's edge and bars
            SetWindowLong(Own, GWL_STYLE, Style or WS_CLIPSIBLINGS);
            Wnd := CreateWindowEx(0, BarClass, nil, WS_CHILD or WS_CLIPSIBLINGS, 0, 0, 0, 0, Parent, 0, HInstance, nil);
          end;
          SetWindowLongPtr(Wnd, GWL_USERDATA, LONG_PTR(Self));
          New := True;
        end
        else if GetAncestor(Wnd, GA_PARENT) <> Parent then
        begin
          // the control has moved to another one
          Windows.SetParent(Wnd, Parent);
          New := True;
        end;
        if GetWindowLong(Wnd, GWL_STYLE) and WS_VISIBLE = 0 then New := True;
        if not New and CompareMem(@Now[Kind], @Info, SizeOf(Info)) then Continue;
        Info := Now[Kind];
        R := Info.rcScrollBar;
        MapWindowPoints(0, Parent, R, 2);
        if New then
        begin
          // right over the control, under what lies over that already
          Over := GetWindow(Own, GW_HWNDPREV);
          if Over <> Wnd then
            SetWindowPos(Wnd, Over, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
        end;
        SetWindowPos(Wnd, 0, R.Left, R.Top, R.Right - R.Left, R.Bottom - R.Top,
          SWP_NOZORDER or SWP_NOACTIVATE or SWP_SHOWWINDOW);
        RedrawWindow(Wnd, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
      end;
  finally
    FFollowing := False;
  end;
end;

// the bar or corner Kind, as Info has it, at 0, 0 of DC
procedure TBarCovers.Paint(Kind: TBarKind; DC: HDC; const Info: TScrollBarInfo);
const
  ThumbShades: array[Boolean] of Single = (BarThumbShade, BarHotShade);
  Signs: array[dbVertical..dbHorizontal, Boolean] of Word = (($EDDB, $EDDC), ($EDD9, $EDDA));   // at the start, the end
var
  B: TBuffer;
  R, Thumb, First, Last: TRect;
  Track, Ink: TColor;
  Off: Boolean;
  Dpi, Wide: Integer;

  procedure Sign(AtEnd: Boolean; const Place: TRect; Part: TBarPart);
  var
    Color: TColor;
  begin
    if Off then Color := Inked(Ground, BarOffShade)
    else if FBars[Kind].Hot = Part then Color := InkOn(Ground)
    else Color := Inked(Ground, BarHotShade);
    Glyph(B.DC, Signs[Kind, AtEnd], ThemeUi_AtDpi(BarSign, Dpi), Place, Color, False);
  end;

begin
  R := Info.rcScrollBar;
  OffsetRect(R, -R.Left, -R.Top);
  Track := Inked(Ground, BarTrackShade);
  Dpi := ThemeUi_DpiOf(Window);
  Wide := ThemeUi_AtDpi(BarThumb, Dpi);
  B := BeginBuffer(DC, R);
  Fill(B.DC, R, Track);
  if Kind <> dbCorner then
    with Info do
    begin
      Off := (rgstate[0] and STATE_SYSTEM_UNAVAILABLE <> 0) or (xyThumbBottom <= xyThumbTop);
      First := R;
      Last := R;
      Thumb := R;
      if Kind = dbVertical then
      begin
        First.Bottom := dxyLineButton;
        Last.Top := R.Bottom - dxyLineButton;
        Thumb := Bounds((R.Right - Wide) div 2, xyThumbTop, Wide, xyThumbBottom - xyThumbTop);
      end
      else
      begin
        First.Right := dxyLineButton;
        Last.Left := R.Right - dxyLineButton;
        Thumb := Bounds(xyThumbTop, (R.Bottom - Wide) div 2, xyThumbBottom - xyThumbTop, Wide);
      end;
      Sign(False, First, bpFirst);
      Sign(True, Last, bpLast);
      if not Off then
      begin
        Ink := Inked(Ground, ThumbShades[FBars[Kind].Hot = bpThumb]);
        RoundBox(B.DC, Thumb, Ink, Ink, Track);
      end;
    end;
  EndBuffer(B);
end;

procedure TBarCovers.PaintWindow(Wnd: HWND; DC: HDC);
var
  Kind: TBarKind;
begin
  for Kind := Low(Kind) to High(Kind) do
    if FBars[Kind].Wnd = Wnd then Paint(Kind, DC, FBars[Kind].Info);
end;

// the mouse is at X, Y of the screen, over the bar
procedure TBarCovers.SetHot(Kind: TBarKind; X, Y: Integer);
var
  Part: TBarPart;
  At, Size: Integer;
begin
  if FHeld then Exit;
  with FBars[Kind], Info do
  begin
    if Kind = dbVertical then
    begin
      At := Y - rcScrollBar.Top;
      Size := rcScrollBar.Bottom - rcScrollBar.Top;
    end
    else
    begin
      At := X - rcScrollBar.Left;
      Size := rcScrollBar.Right - rcScrollBar.Left;
    end;
    if At < dxyLineButton then Part := bpFirst
    else if At >= Size - dxyLineButton then Part := bpLast
    else if (At >= xyThumbTop) and (At < xyThumbBottom) then Part := bpThumb
    else Part := bpNone;
    if Part = Hot then Exit;
    ClearHot;
    Hot := Part;
    if Wnd <> 0 then InvalidateRect(Wnd, nil, False);
  end;
end;

procedure TBarCovers.ClearHot;
var
  Kind: TBarKind;
begin
  if FHeld then Exit;
  for Kind := Low(Kind) to High(Kind) do
    if FBars[Kind].Hot <> bpNone then
    begin
      FBars[Kind].Hot := bpNone;
      if IsWindow(FBars[Kind].Wnd) then InvalidateRect(FBars[Kind].Wnd, nil, False);
    end;
end;

// Windows handles a button held on a bar in a loop of its own, until it is let go
procedure TBarCovers.BeforeMessage(var Message: TMessage);
begin
  if (Message.Msg = WM_NCLBUTTONDOWN) and ((Message.WParam = HTVSCROLL) or (Message.WParam = HTHSCROLL)) or
    (Message.Msg = WM_LBUTTONDOWN) and (FControl is TScrollBar) then FHeld := True;
end;

procedure TBarCovers.AfterMessage(var Message: TMessage);
var
  P: TPoint;
begin
  case Message.Msg of
    WM_NCMOUSEMOVE:
      if (Message.WParam = HTVSCROLL) or (Message.WParam = HTHSCROLL) then
      begin
        with TWMNCHitMessage(Message) do SetHot(BarKinds[HitTest = HTVSCROLL], XCursor, YCursor);
        TrackLeave(Window);
      end
      else
        ClearHot;
    WM_MOUSEMOVE:
      if FControl is TScrollBar then
      begin
        P := FControl.ClientToScreen(Point(TWMMouse(Message).XPos, TWMMouse(Message).YPos));
        SetHot(BarKinds[TScrollBar(FControl).Kind = sbVertical], P.X, P.Y);
      end
      else
        ClearHot;
    $02A2 {WM_NCMOUSELEAVE}, CM_MOUSELEAVE: ClearHot;
    WM_NCLBUTTONDOWN, WM_LBUTTONDOWN:
      if FHeld then
      begin
        FHeld := False;
        ClearHot;
        Follow;
      end;
    WM_WINDOWPOSCHANGED:
      Follow(PWindowPos(Message.LParam)^.flags and SWP_NOZORDER = 0);
    // whatever can have moved a thumb, or shown or taken away a bar
    WM_PAINT, WM_NCPAINT, WM_SIZE, WM_VSCROLL, WM_HSCROLL, WM_MOUSEWHEEL, WM_KEYDOWN, WM_CHAR, WM_STYLECHANGED,
      WM_ENABLE, CN_VSCROLL, CN_HSCROLL, SBM_SETSCROLLINFO, SBM_SETPOS, CM_SHOWINGCHANGED, CM_COLORCHANGED,
      CM_ENABLEDCHANGED: Follow;
  end;
end;

{ TDropList }

constructor TDropList.Create(Combo: TWinControl; List: HWND);
begin
  inherited Create(Combo);
  FList := List;
  FOwnRows := GetWindowLong(List, GWL_STYLE) and (LBS_OWNERDRAWFIXED or LBS_OWNERDRAWVARIABLE) = 0;
  FProc := Classes.MakeObjectInstance(WndProc);
  FOldProc := Pointer(SetWindowLongPtr(List, GWL_WNDPROC, LONG_PTR(FProc)));
end;

destructor TDropList.Destroy;
begin
  if (FList <> 0) and (Pointer(GetWindowLongPtr(FList, GWL_WNDPROC)) = FProc) then
    SetWindowLongPtr(FList, GWL_WNDPROC, LONG_PTR(FOldProc));
  Classes.FreeObjectInstance(FProc);
  inherited Destroy;
end;

function TDropList.Window: HWND;
begin
  Result := FList;
end;

function TDropList.CallOld(Msg: UINT; WParam: WPARAM; LParam: LPARAM): LRESULT;
begin
  Result := CallWindowProc(FOldProc, FList, Msg, WParam, LParam);
end;

procedure TDropList.PassOn(var Message: TMessage);
begin
  with Message do Result := CallOld(Msg, WParam, LParam);
end;

// until it is open, the list has a region; the message that comes with its end shows the bar
procedure TDropList.Follow(Raised: Boolean);
var
  Region: HRGN;
  Opening: Boolean;
begin
  Region := CreateRectRgn(0, 0, 0, 0);
  Opening := GetWindowRgn(FList, Region) <> 0;
  DeleteObject(Region);
  if not Opening then inherited Follow(Raised);
end;

// the line round the list, in the place of Windows' blue one
procedure TDropList.DrawEdge(DC: HDC; const R: TRect);
begin
  FillBox(DC, R, TControlAccess(FControl).Color, Painter.FrameColor);
end;

procedure TDropList.PaintRows(DC: HDC);
var
  Combo: TComboBox;
  B: TBuffer;
  R, Row: TRect;
  I, Chosen: Integer;
begin
  Combo := TComboBox(FControl);
  Windows.GetClientRect(FList, R);
  B := BeginBuffer(DC, R);
  Fill(B.DC, R, Combo.Color);
  Chosen := CallOld(LB_GETCURSEL, 0, 0);
  for I := CallOld(LB_GETTOPINDEX, 0, 0) to Combo.Items.Count - 1 do
  begin
    if (CallOld(LB_GETITEMRECT, I, LPARAM(@Row)) = LB_ERR) or (Row.Top >= R.Bottom) then Break;
    if I = Chosen then Painter.Row(B.DC, Row, Combo.Color, RowColor(Combo));
    DrawRowText(B.DC, Combo, Combo.Items[I], Row, RowColor(Combo));
  end;
  EndBuffer(B);
end;

// a message that can choose another row, or scroll: Windows would draw at once, in its own way
procedure TDropList.Quietly(var Message: TMessage);

  function Shown: Integer;
  begin
    Result := CallOld(LB_GETTOPINDEX, 0, 0) shl 16 + CallOld(LB_GETCURSEL, 0, 0);
  end;

var
  Before: Integer;
begin
  Before := Shown;
  CallOld(WM_SETREDRAW, 0, 0);
  PassOn(Message);
  if not IsWindow(FList) then Exit;
  CallOld(WM_SETREDRAW, 1, 0);
  if Shown <> Before then RedrawWindow(FList, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
end;

procedure TDropList.WndProc(var Message: TMessage);
var
  PS: TPaintStruct;
  P: TPoint;
  R, Edge: TRect;
  Info: TScrollBarInfo;
  Saved: Integer;

  function Off: Boolean;
  begin
    Result := (Painter = nil) or FOff;
  end;

begin
  if not Off then BeforeMessage(Message);
  if not Off and FOwnRows then
    case Message.Msg of
      WM_ERASEBKGND: Message.Result := 1;
      WM_PRINTCLIENT: PaintRows(HDC(Message.WParam));
      WM_PAINT:
        begin
          PaintRows(BeginPaint(FList, PS));
          EndPaint(FList, PS);
        end;
      WM_MOUSEMOVE, WM_TIMER, WM_KEYDOWN, WM_CHAR, WM_MOUSEWHEEL, WM_VSCROLL, LB_SETCURSEL, LB_SETTOPINDEX,
        LB_SETCARETINDEX, LB_SELECTSTRING: Quietly(Message);
      // in an open list the row is chosen already, and a click on its bar scrolls as long as the button is down
      WM_LBUTTONDOWN, WM_LBUTTONDBLCLK:
        if TComboBox(FControl).Style = csSimple then Quietly(Message) else PassOn(Message);
    else
      PassOn(Message);
    end
  else
    PassOn(Message);
  if Message.Msg = WM_NCDESTROY then FList := 0;
  if Off or (FList = 0) then Exit;
  case Message.Msg of
    // the list has the mouse while it is down: what is over its bar comes as if it were over its lines
    WM_MOUSEMOVE:
      begin
        P := Point(TWMMouse(Message).XPos, TWMMouse(Message).YPos);
        Windows.ClientToScreen(FList, P);
        if FSeen and PtInRect(FBars[dbVertical].Info.rcScrollBar, P) then
        begin
          SetHot(dbVertical, P.X, P.Y);
          Exit;
        end;
      end;
    WM_NCPAINT:
      PaintBorder(FList, 1, DrawEdge);
    // Windows slides a picture of the list open before the list itself is there
    WM_PRINT:
      if Message.LParam and PRF_NONCLIENT <> 0 then
      begin
        GetWindowRect(FList, R);
        Edge := Rect(0, 0, R.Right - R.Left, R.Bottom - R.Top);
        Saved := ClipRing(HDC(Message.WParam), Edge, 1);
        DrawEdge(HDC(Message.WParam), Edge);
        RestoreDC(HDC(Message.WParam), Saved);
        if Find(dbVertical, GetWindowLong(FList, GWL_STYLE), Info) then
        begin
          SaveDC(HDC(Message.WParam));
          with Info.rcScrollBar do OffsetViewportOrgEx(HDC(Message.WParam), Left - R.Left, Top - R.Top, nil);
          Paint(dbVertical, HDC(Message.WParam), Info);
          RestoreDC(HDC(Message.WParam), -1);
        end;
      end;
  end;
  AfterMessage(Message);
end;

{ TDressHook }

// a form's own bars, which has no neighbours, stay Windows'
constructor TDressHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  if (AOwner is TWinControl) and (TControl(AOwner).Parent <> nil) then FBars := TBarCovers.Create(TWinControl(AOwner));
end;

procedure TDressHook.Renew(Resized: Boolean);
begin
  if FBars <> nil then
  begin
    FBars.FOff := FLeftOut or not Painter.OwnControls;
    FBars.Follow(True);
  end;
  SetStyle;
end;

destructor TDressHook.Destroy;
begin
  FBars.Free;
  inherited Destroy;
end;

procedure TDressHook.WndProc(var Message: TMessage);
var
  Before: Boolean;
begin
  Before := LightNow;
  LightNow := FLeftOut;
  if FBars <> nil then FBars.BeforeMessage(Message);
  try
    inherited WndProc(Message);
  finally
    LightNow := Before;
  end;
  if FLeftOut then Exit;
  if FBars <> nil then FBars.AfterMessage(Message);
  if Message.Msg = WM_CREATE then
  begin
    FDarkStyle := False;       // that of a new window
    SetStyle;
  end;
end;

// By the names of Windows' own programs' styles, which no document tells; one it does not know changes nothing. In a
// light theme after a dark one the style it had
procedure TDressHook.SetStyle;
var
  Wnd: HWND;
  Info: TComboInfo;
  Dark: Boolean;

  procedure Give(Wnd: HWND; Style: PWideChar; Light: PWideChar = nil);
  begin
    if not Dark then Style := Light;
    SetWindowTheme(Wnd, Style, nil);
  end;

begin
  // a tool bar is drawn here, and would get other sizes with the style
  if not (FControl is TWinControl) or (FControl is TToolBar) or not TWinControl(FControl).HandleAllocated then Exit;
  Dark := Painter.Dark and not FLeftOut;
  if Dark = FDarkStyle then Exit;
  FDarkStyle := Dark;
  Wnd := TWinControl(FControl).Handle;
  if FControl is TCustomComboBox then
  begin
    Give(Wnd, 'DarkMode_CFD');
    if ReadCombo(FControl, Info) and (Info.List <> 0) then Give(Info.List, DarkStyle);
  end
  else if FControl is TListView then
  begin
    Give(Wnd, DarkStyle, ViewStyle);
    Give(HWND(FControl.Perform(LVM_GETHEADER, 0, 0)), 'DarkMode_ItemsView');
  end
  else if FControl is TCustomTreeView then
    Give(Wnd, DarkStyle, ViewStyle)
  else if FControl is TProgressBar then
    Give(Wnd, DarkBarStyle)
  else
    Give(Wnd, DarkStyle);
end;

{ TPanelHook }

constructor TPanelHook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  NewBorder(TCustomPanel(AOwner));
end;

// a panel with a BevelKind has its bevel in the border too: left to it
function TPanelHook.HasFrame: Boolean;
begin
  Result := (TPanelAccess(FControl).BorderStyle = bsSingle) and (TPanelAccess(FControl).BevelKind = bkNone);
end;

// its client area reaches the painter's frame, but with scroll bars: nothing is painted between a narrower line and
// them. A panel with a clear brush, a picture without a ground of one colour, reaches the line itself
function TPanelHook.FrameSize: Integer;
begin
  if GetWindowLong(TWinControl(FControl).Handle, GWL_STYLE) and (WS_HSCROLL or WS_VSCROLL) <> 0 then
    Result := inherited FrameSize
  else if TWinControl(FControl).Brush.Style = bsClear then
    Result := FocusSize(FControl)
  else
    Result := FrameOf(FControl);
end;

// in Control's client area R, on DC: the theme's frame, on what is beside it, with Inside in its line's corners; one
// too low or too narrow for corners is a line on Inside. What is further inside stays
procedure EdgeFrame(DC: HDC; Control: TControl; const R: TRect; Inside: TColor);
var
  Line: TRect;
  Saved: Integer;
begin
  if Min(R.Right - R.Left, R.Bottom - R.Top) < 3 * Painter.FrameWidth then
  begin
    Fill(DC, R, Inside);
    if R.Right - R.Left > R.Bottom - R.Top then
      Line := Bounds(R.Left, (R.Top + R.Bottom - 1) div 2, R.Right - R.Left, 1)
    else Line := Bounds((R.Left + R.Right - 1) div 2, R.Top, 1, R.Bottom - R.Top);
    Fill(DC, Line, Painter.FrameColor);
    Exit;
  end;
  Saved := ClipRing(DC, R, Painter.FrameWidth);
  RoundBox(DC, R, Inside, Painter.FrameColor, TControlAccess(Control.Parent).Color);
  RestoreDC(DC, Saved);
end;

{ TPanelEdgeHook }

// a control on it can have it paint its ground, on a DC of its own
procedure TPanelEdgeHook.WndProc(var Message: TMessage);
begin
  with TPanelAccess(FControl) do
    if Painter.OwnControls and (Parent <> nil) and ((BevelOuter <> bvNone) or (BevelInner <> bvNone)) and
      ((Message.Msg <> WM_ERASEBKGND) or (WindowFromDC(HDC(Message.WParam)) = Handle)) then
      inherited WndProc(Message)
    else
      FOldProc(Message);
end;

procedure TPanelEdgeHook.Paint(DC: HDC);
var
  Panel: TPanelAccess;
  R: TRect;
  Inside: TColor;

  // the VCL drew an edge At px inside the panel, by its two colours in the middle of the top and the bottom, or of the
  // left and the right; another class can draw no edge there, whatever its properties say
  function HasEdge(Bevel: TPanelBevel; At: Integer): Boolean;

    function Are(A, B: TColor): Boolean;
    var
      Light, Shade: TColor;
    begin
      Light := ColorToRGB(clBtnHighlight);
      Shade := ColorToRGB(clBtnShadow);
      Result := (A = Light) and (B = Shade) or (A = Shade) and (B = Light);
    end;

  begin
    Result := (Bevel <> bvNone) and
      (Are(GetPixel(DC, R.Right div 2, At), GetPixel(DC, R.Right div 2, R.Bottom - 1 - At)) or
      Are(GetPixel(DC, At, R.Bottom div 2), GetPixel(DC, R.Right - 1 - At, R.Bottom div 2)));
  end;

  // Width px all round, At px inside the panel, as what they are round
  procedure Clear(At, Width: Integer);
  var
    Ring: TRect;
    Saved: Integer;
  begin
    Ring := R;
    InflateRect(Ring, -At, -At);
    Saved := ClipRing(DC, Ring, Width);
    Fill(DC, Ring, Inside);
    RestoreDC(DC, Saved);
  end;

var
  Within, I: Integer;
  Outer, Inner: Boolean;
begin
  Panel := TPanelAccess(FControl);
  R := Panel.ClientRect;
  // its ground, which can be its parent's, then the VCL's painting
  SendOld(DC, WM_ERASEBKGND, LPARAM(DC));
  SendOld(DC, WM_PAINT);
  Within := Ord(Panel.BevelOuter <> bvNone) * Panel.BevelWidth + Panel.BorderWidth;
  Outer := HasEdge(Panel.BevelOuter, 0);
  Inner := HasEdge(Panel.BevelInner, Within);
  if not Outer and not Inner then Exit;
  I := Within + Ord(Panel.BevelInner <> bvNone) * Panel.BevelWidth;
  if (2 * I < R.Right) and (2 * I < R.Bottom) then Inside := GetPixel(DC, I, R.Bottom div 2)
  else Inside := TControlAccess(Panel.Parent).Color;
  if Inner then Clear(Within, Panel.BevelWidth);
  if Outer then Clear(0, Panel.BevelWidth);
  // one with bsSingle has its frame round all this
  if Panel.BorderStyle = bsNone then EdgeFrame(DC, Panel, R, Inside);
end;

{ TBevelHook }

procedure TBevelHook.WndProc(var Message: TMessage);
var
  DC: HDC;
  R: TRect;
begin
  if (Message.Msg <> WM_PAINT) or (Message.WParam = 0) or not Painter.OwnControls or (FControl.Parent = nil) then
  begin
    inherited WndProc(Message);
    Exit;
  end;
  DC := HDC(Message.WParam);
  R := FControl.ClientRect;
  Message.Result := 0;
  case TBevel(FControl).Shape of
    bsBox, bsFrame:
      begin
        EdgeFrame(DC, FControl, R, TControlAccess(FControl.Parent).Color);
        Exit;
      end;
    bsTopLine: R.Bottom := R.Top + 1;
    bsBottomLine: R.Top := R.Bottom - 1;
    bsLeftLine: R.Right := R.Left + 1;
    bsRightLine: R.Left := R.Right - 1;
  else
    Exit;                      // bsSpacer
  end;
  Fill(DC, R, Painter.LineColor(TControlAccess(FControl.Parent).Color));
end;

{ TCaptionHook }

// Message, of painting, with other system colours meanwhile, clNone for one that stays: Ink for a text; Light and Shade
// for a disabled one, which the VCL draws in both, in the light one 1 px lower and further right. That one is not seen
// in the ground's colour. RAD Studio's draws a label in the grey of texts alone
procedure TCaptionHook.PaintIn(var Message: TMessage; Ink, Light, Shade: TColor);
var
  Before: array[0..LastSysColor] of TColor;
begin
  Move(SysColors, Before, SizeOf(Before));
  TakeColor([COLOR_BTNTEXT, COLOR_WINDOWTEXT], Ink);
  TakeColor([COLOR_BTNHIGHLIGHT], Light);
  TakeColor([COLOR_BTNSHADOW, COLOR_GRAYTEXT], Shade);
  try
    inherited WndProc(Message);
  finally
    Move(Before, SysColors, SizeOf(Before));
  end;
end;

{ TLabelHook }

procedure TLabelHook.WndProc(var Message: TMessage);
var
  Ground: TColor;
begin
  if (Message.Msg <> WM_PAINT) or not Painter.OwnControls or FControl.Enabled or (FControl.Parent = nil) then
  begin
    inherited WndProc(Message);
    Exit;
  end;
  Ground := CaptionGround(FControl);
  PaintIn(Message, clNone, Ground, CaptionColor(FControl, Ground));
end;

{ TOwnButtonHook }

// the default button's text is in the ink for the accent colour
procedure TOwnButtonHook.WndProc(var Message: TMessage);
const
  Disabled = 4;                // PBS_DISABLED
var
  Before: TControl;
  Ink, Light, Shade, Outside, Edge: TColor;
begin
  if not Painter.OwnControls or (FControl.Parent = nil) or
    (Message.Msg <> WM_PAINT) and (Message.Msg <> CN_DRAWITEM) then
  begin
    inherited WndProc(Message);
    Exit;
  end;
  Before := OwnButton;
  OwnButton := FControl;
  Ink := clNone;
  Light := clNone;
  Shade := clNone;
  if not FControl.Enabled then
  begin
    PartButtonColors(Disabled, Outside, Light, Edge, Shade);
    // one without a box
    if (FControl is TSpeedButton) and TSpeedButton(FControl).Flat then Light := Outside;
  end
  else if (FControl is TBitBtn) and TBitBtn(FControl).Default then
    Ink := InkOn(Painter.Accent);
  try
    PaintIn(Message, Ink, Light, Shade);
  finally
    OwnButton := Before;
  end;
end;

{ TFormHook }

function MenuWndProc(Wnd: HWND; Msg: UINT; WParam: WPARAM; LParam: LPARAM): LRESULT; stdcall;
var
  DC: HDC;
begin
  Result := CallWindowProc(MenuOldProc, Wnd, Msg, WParam, LParam);
  if Painter = nil then Exit;
  // a menu right under its item of the bar, not a submenu or one that opens upwards
  if (Msg = WM_WINDOWPOSCHANGING) and BarOpen then
    with PWindowPos(LParam)^ do
      if (flags and SWP_NOMOVE = 0) and (Abs(y - BarItem.Bottom) <= 1) and (x < BarItem.Right) then
      begin
        Inc(x, BarShift.X);
        Inc(y, BarShift.Y);
      end;
  Painter.MenuMessage(Wnd, Msg, LParam);
  if Msg = WM_NCPAINT then
  begin
    DC := GetWindowDC(Wnd);
    Painter.MenuFrame(DC, Wnd);
    ReleaseDC(Wnd, DC);
  end
  else if (Msg = WM_PRINT) and (LParam and PRF_NONCLIENT <> 0) then
    Painter.MenuFrame(HDC(WParam), Wnd);
end;

// what Owner has of the class Part, nil without one, and as the owner is destroyed
function PartOf(Owner: TComponent; Part: TComponentClass): TComponent;
var
  I: Integer;
begin
  Result := nil;
  I := 0;
  while (Result = nil) and (I < Owner.ComponentCount) do
  begin
    if Owner.Components[I] is Part then Result := Owner.Components[I];
    Inc(I);
  end;
end;

function HasHook(Control: TControl; Hook: TThemeHookClass): Boolean;
begin
  Result := PartOf(Control, Hook) <> nil;
end;

{ TOwnLook }

constructor TOwnLook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FColor.Given := clNone;
  FInk.Given := clNone;
  FStyle := -1;
end;

function LookOf(Control: TControl): TOwnLook;
begin
  Result := TOwnLook(PartOf(Control, TOwnLook));
  if Result = nil then Result := TOwnLook.Create(Control);
end;

// the hooks are on Control
function IsHooked(Control: TControl): Boolean;
begin
  Result := LookOf(Control).FTaken;
end;

// Control's Color without the theme
function OwnColorOf(Control: TControl): TColor;
var
  Look: TOwnLook;
begin
  Result := TControlAccess(Control).Color;
  Look := TOwnLook(PartOf(Control, TOwnLook));
  if (Look <> nil) and (Look.FColor.Given = Result) then Result := Look.FColor.Own;
end;

// Color is about to be given in the place of Now, which is the control's own when no theme gave it. False: it is that
// already
function Gives(var Kept: TOwnColor; Now, Color: TColor; OfParent: Boolean): Boolean;
begin
  Result := Now <> Color;
  if not Result then Exit;
  if (Kept.Given = clNone) or (Kept.Given <> Now) then
  begin
    Kept.Own := Now;
    Kept.OfParent := OfParent;
  end;
  Kept.Given := Color;
end;

procedure GiveColor(Control: TControl; Ground: TColor);
begin
  with TControlAccess(Control) do
    if Gives(LookOf(Control).FColor, Color, Ground, ParentColor) then Color := Ground;
end;

// the colour of Control's font
procedure GiveInk(Control: TControl; Ink: TColor);
begin
  with TControlAccess(Control) do
    if Gives(LookOf(Control).FInk, Font.Color, Ink, ParentFont) then Font.Color := Ink;
end;

// the sizes a theme gives: of a tool bar's buttons, a status bar's height, the width of what is on a tool bar; 1 for
// what it leaves
function SizeOfLook(Control: TControl): TPoint;
begin
  Result := Point(1, 1);
  if Control is TToolBar then Result := Point(TToolBar(Control).ButtonWidth, TToolBar(Control).ButtonHeight)
  else if Control is TStatusBar then Result.Y := Control.Height
  else Result.X := Control.Width;
end;

procedure SetSizeOfLook(Control: TControl; const Size: TPoint);
begin
  if Control is TToolBar then
  begin
    TToolBar(Control).ButtonHeight := Size.Y;
    TToolBar(Control).ButtonWidth := Size.X;
  end
  else if Control is TStatusBar then Control.Height := Size.Y
  else Control.Width := Size.X;
end;

// once: from then on the form scales it with its DPI
procedure GiveSize(Control: TControl; const Size: TPoint);
var
  Look: TOwnLook;
begin
  Look := LookOf(Control);
  if Look.FDpi > 0 then Exit;
  Look.FSize := SizeOfLook(Control);
  Look.FDpi := LaidOutFor(Control);
  SetSizeOfLook(Control, Size);
end;

// what else a theme gives: a tree its lines, RAD Studio's grid the drawing of its cells
function StyleOfLook(Control: TControl): Integer;
begin
  {$IFDEF UNICODE}
  if Control is TCustomGrid then Result := Ord(TGridAccess(Control).DrawingStyle) else
  {$ENDIF}
  Result := Ord(TTreeViewAccess(Control).ShowLines);
end;

procedure SetStyleOfLook(Control: TControl; Style: Integer);
begin
  {$IFDEF UNICODE}
  if Control is TCustomGrid then TGridAccess(Control).DrawingStyle := TGridDrawingStyle(Style) else
  {$ENDIF}
  TTreeViewAccess(Control).ShowLines := Style <> 0;
end;

procedure GiveStyle(Control: TControl; Style: Integer);
var
  Look: TOwnLook;
begin
  Look := LookOf(Control);
  if Look.FStyle < 0 then Look.FStyle := StyleOfLook(Control);
  SetStyleOfLook(Control, Style);
end;

// Resized: the sizes and the styles too, which all themes with colours have alike
procedure TOwnLook.TakeBack(Resized: Boolean);
var
  Control: TControlAccess;
  Font: TFont;
  Dpi: Integer;
begin
  Control := TControlAccess(Owner);
  if (FColor.Given <> clNone) and (Control.Color = FColor.Given) then
    if FColor.OfParent then Control.ParentColor := True else Control.Color := FColor.Own;
  FColor.Given := clNone;
  if (FInk.Given <> clNone) and (Control.Font.Color = FInk.Given) then
  begin
    Control.Font.Color := FInk.Own;
    if FInk.OfParent and (Control.Parent <> nil) then
    begin
      Font := TControlAccess(Control.Parent).Font;
      // the program can have given it another font since
      if (Font.Name = Control.Font.Name) and (Font.Height = Control.Font.Height) and
        (Font.Style = Control.Font.Style) then Control.ParentFont := True;
    end;
  end;
  FInk.Given := clNone;
  if not Resized then Exit;
  Dpi := LaidOutFor(Control);
  if FDpi > 0 then SetSizeOfLook(Control, Point(MulDiv(FSize.X, Dpi, FDpi), MulDiv(FSize.Y, Dpi, FDpi)));
  FDpi := 0;
  if FStyle >= 0 then SetStyleOfLook(Control, FStyle);
  FStyle := -1;
end;

// Control hooked, unless it is already: its window can be made anew, and another theme have hooked it. ColorsOnly: the
// hook is for the themes with colours
procedure HookOnce(Control: TControl; Hook: TThemeHookClass; ColorsOnly: Boolean = False);
begin
  if not HasHook(Control, Hook) then Hook.Create(Control).FColorsOnly := ColorsOnly;
end;

// of a task dialog and all windows in it: what Windows draws in them asks for the theme's parts (InTask). Their texts
// are Unicode, in Delphi 7 too
function TaskWndProc(Wnd: HWND; Msg: UINT; WParam: WPARAM; LParam: LPARAM): LRESULT; stdcall;
var
  Old: Pointer;
  Before: HWND;
  Light: Boolean;
begin
  Old := Pointer(GetProp(Wnd, TaskProp));
  if Msg = WM_NCDESTROY then RemoveProp(Wnd, TaskProp);
  Before := TaskWnd;
  Light := LightNow;
  TaskWnd := Wnd;
  LightNow := False;           // a control left out of the theme can have opened the dialog
  try
    Result := CallWindowProcW(Old, Wnd, Msg, WParam, LParam);
    if not TasksThemed then Exit;
    // a text with links asks the window it is in
    if Msg = WM_CTLCOLORSTATIC then SetTextColor(HDC(WParam), ColorToRGB(clWindowText));
    if GetWindowLong(Wnd, GWL_STYLE) and WS_CHILD = 0 then Painter.TaskMessage(Wnd, Msg, WParam);
  finally
    TaskWnd := Before;
    LightNow := Light;
  end;
end;

function IsHookedTask(Wnd: HWND): Boolean;
begin
  Result := GetProp(Wnd, TaskProp) <> 0;
end;

procedure HookTask(Wnd: HWND);
begin
  if not IsHookedTask(Wnd) then
    SetProp(Wnd, TaskProp, THandle(SetWindowLongPtrW(Wnd, GWL_WNDPROC, LONG_PTR(@TaskWndProc))));
end;

function IsClass(Wnd: HWND; const Name: string): Boolean;
var
  Cls: array[0..15] of Char;
begin
  Result := (GetClassName(Wnd, Cls, Length(Cls)) > 0) and (Cls = Name);
end;

// Wnd is made in Parent: a task dialog, told by the window right in it, which no other dialog has there, and the
// windows in it get TaskWndProc. Those that hold others get a window procedure of their own once they are made, so they
// are hooked with the first window in them
procedure TakeTask(Wnd, Parent: HWND);
const
  Holder = 'DirectUIHWND';
begin
  if Parent = 0 then Exit;
  if IsClass(Wnd, Holder) and IsClass(Parent, '#32770') then
  begin
    HookTask(Parent);
    Painter.TaskMessage(Parent, WM_CREATE, 0);
  end
  else if IsHookedTask(GetAncestor(Parent, GA_ROOT)) then
  begin
    HookTask(Parent);
    if not IsClass(Wnd, Holder) and not IsClass(Wnd, 'CtrlNotifySink') then HookTask(Wnd);
  end;
end;

// each menu window (class #32768) made by the thread gets MenuWndProc, each form a TFormHook, each tool bar a
// TToolSizeHook, each task dialog TaskWndProc
function CreationProc(Code: Integer; WParam: WPARAM; LParam: LPARAM): LRESULT; stdcall;
var
  Wnd: HWND;
  Old: Pointer;
begin
  Wnd := HWND(WParam);
  if Code = HCBT_CREATEWND then
    if CreationControl is TCustomForm then HookOnce(CreationControl, TFormHook)
    else if CreationControl is TToolBar then HookOnce(CreationControl, TToolSizeHook)
    else if IsClass(Wnd, '#32768') then
    begin
      Old := Pointer(SetWindowLongPtr(Wnd, GWL_WNDPROC, LONG_PTR(@MenuWndProc)));
      if Old <> @MenuWndProc then MenuOldProc := Old;
    end
    else if TasksThemed then
      TakeTask(Wnd, PCBTCreateWnd(LParam)^.lpcs^.hwndParent);
  Result := CallNextHookEx(CreationHook, Code, WParam, LParam);
end;

const
  Hooks: array[0..25] of record
    Control: TControlClass;
    Hook: TThemeHookClass;
  end = (
    (Control: TCustomListBox; Hook: TPaneHook),
    (Control: TCustomListView; Hook: TPaneHook),
    (Control: TCustomTreeView; Hook: TPaneHook),
    (Control: TCustomGrid; Hook: TPaneHook),
    (Control: TCustomRichEdit; Hook: TRichHook),
    (Control: TCustomComboBox; Hook: TToolComboHook),
    (Control: TToolBar; Hook: TToolBarHook),
    (Control: TListBox; Hook: TListBoxHook),
    (Control: TCheckListBox; Hook: TListBoxHook),
    (Control: TListView; Hook: TListViewHook),
    (Control: TCustomTreeView; Hook: TTreeViewHook),
    (Control: TCustomMemo; Hook: TFrameHook),
    (Control: TCustomGrid; Hook: TFrameHook),
    (Control: TCustomGrid; Hook: TGridHook),
    (Control: TStatusBar; Hook: TStatusBarHook),
    (Control: TCustomTabControl; Hook: TTabsHook),
    (Control: TTabSheet; Hook: TPageHook),
    (Control: TCustomGroupBox; Hook: TGroupBoxHook),
    (Control: TButton; Hook: TButtonHook),
    (Control: TBitBtn; Hook: TOwnButtonHook),
    (Control: TSpeedButton; Hook: TOwnButtonHook),
    (Control: TCustomLabel; Hook: TLabelHook),
    (Control: TCustomStaticText; Hook: TStaticHook),
    (Control: TCustomPanel; Hook: TPanelHook),
    (Control: TCustomPanel; Hook: TPanelEdgeHook),
    (Control: TBevel; Hook: TBevelHook));

function IsExcluded(Control: TControl): Boolean;
var
  I: Integer;
begin
  I := 0;
  while (I < Length(Excluded)) and not (Control is Excluded[I]) do Inc(I);
  Result := I < Length(Excluded);
end;

// The theme's frame round Control, when it is a combo box, a date field or has Windows' sunken edge, and the hooks of
// what Windows paints. A control on a page that was not shown yet has no window: whether it has an edge is told once it
// has one. Light: it is left out of the theme, but for a frame
procedure DressField(Control: TWinControl; Light: Boolean);
begin
  if Control.Parent = nil then Exit;
  if not Light then
    if (Control is TCustomCheckBox) or (Control is TRadioButton) then HookOnce(Control, TCheckHook, True)
    else if Control is TTrackBar then HookOnce(Control, TTrackHook, True)
    else if (Control is TProgressBar) or (Control is TCustomUpDown) then HookOnce(Control, TTintedHook, True)
    else if Control is TCustomComboBox then HookOnce(Control, TComboHook, True)
    else if (Control is TDateTimePicker) or (Control is TCustomHotKey) then HookOnce(Control, TTurnedHook, True);
  if (Control is TCustomComboBox) or (Control is TDateTimePicker) or HasHook(Control, TFrameHook) then Exit;
  HookOnce(Control, TFrameHook, True);
  NewBorder(Control);
end;

// Control's text, in the system's colour or its parent's, where it would not be seen: on a dark window round white
// panes, and on such a pane with a parent that is not. A panel that shows what is under it has the colour of that
procedure FitText(Control: TControl);
var
  Ground, Ink: TColor;
begin
  if not Painter.OnBar(Painter.BarColor) or (Control is TCustomForm) or (Control.Parent = nil) then Exit;
  if (Control is TCustomPanel) and TPanelAccess(Control).ParentBackground and
    (TPanelAccess(Control).BorderStyle = bsNone) and (TPanelAccess(Control).Color = Painter.BarColor) then
    GiveColor(Control, TControlAccess(Control.Parent).Color);
  // drawn on its parent, whatever its Color is
  if (Control is TButtonControl) or (Control is TSpeedButton) then Ground := TControlAccess(Control.Parent).Color
  else Ground := TControlAccess(Control).Color;
  Ink := TControlAccess(Control).Font.Color;
  if not TControlAccess(Control).ParentFont and (Ink <> clWindowText) and (Ink <> clBtnText) or
    (IsDark(Ink) <> IsDark(Ground)) then Exit;
  if IsDark(Ground) then GiveInk(Control, clWhite) else GiveInk(Control, clWindowText);
end;

// Control, with those in it, in a theme with colours, or left out of it (Light). A control left out has its
// colours fixed as Windows has them now: the VCL shares one brush between all that name the same system colour
procedure Dress(Control: TControl; Light: Boolean);
var
  I: Integer;
  Ground: TColor;
  Hook: TDressHook;
begin
  if not Light and IsExcluded(Control) then
    Light := (Control.Perform(WM_SYSCOLORCHANGE, 0, 0) = 0) and Painter.Tinted;
  for I := 0 to Control.ComponentCount - 1 do
    if Control.Components[I] is TThemeHook then TThemeHook(Control.Components[I]).FLeftOut := Light;
  if Light then
  begin
    LightNow := True;
    if TControlAccess(Control).ParentColor then Ground := clBtnFace else Ground := TControlAccess(Control).Color;
    GiveColor(Control, ColorToRGB(Ground));
    GiveInk(Control, ColorToRGB(TControlAccess(Control).Font.Color));
    if not Control.Enabled then Control.Perform(CM_COLORCHANGED, 0, 0);   // its own ground again: see TPaneHook
    LightNow := False;
  end
  {$IFDEF UNICODE}
  // its cells would be as Windows' own lists
  else if Control is TCustomGrid then
    GiveStyle(Control, Ord(gdsClassic))
  {$ENDIF}
  // the ground of the field of Windows' dark combo box
  else if Painter.Dark and (Control is TCustomComboBox) and (TControlAccess(Control).Color = clWindow) then
    GiveColor(Control, Tint(FieldGrounds[TComboBox(Control).Style = csDropDownList]));
  FitText(Control);
  if Control is TWinControl then DressField(TWinControl(Control), Light);
  // a label or an image has no window, and the colours of what it is painted on
  if (Light or (Control is TWinControl)) and not HasHook(Control, TDressHook) then
  begin
    Hook := TDressHook.Create(Control);
    Hook.FLeftOut := Light;
    Hook.Renew(False);
  end;
  // a form in another one is hooked as it is shown itself
  if Control is TWinControl then
    for I := 0 to TWinControl(Control).ControlCount - 1 do
      if not (TWinControl(Control).Controls[I] is TCustomForm) then Dress(TWinControl(Control).Controls[I], Light);
end;

type
  TPixelRow = array of Cardinal;
  TImagePixels = array of TPixelRow;               // of each image of a list, row by row

procedure CopyPixels(List: TCustomImageList; var Images: TImagePixels; Back: Boolean = False); forward;
procedure TurnImages(List: TCustomImageList; out Before, After: TImagePixels); forward;

type
  // A copy of its owner's images, which follows their changes: turned round, for a tool bar on a dark window round
  // white panes, where the menus and the lists have the owner's own, or as large as another DPI has them, or both
  TImagesCopy = class(TImageList)
  private
    FLink: TChangeLink;
    FTaking: Boolean;          // Take is not done yet
    FTurned: Boolean;
    FDpi: Integer;
    procedure Take(Sender: TObject);
    procedure Stretch;
  protected
    procedure Change; override;
  public
    constructor CreateFor(List: TCustomImageList; Turned: Boolean; Dpi: Integer);
    destructor Destroy; override;
  end;

constructor TImagesCopy.CreateFor(List: TCustomImageList; Turned: Boolean; Dpi: Integer);
begin
  inherited Create(List);
  FTurned := Turned;
  FDpi := Dpi;
  {$IFDEF UNICODE}
  // else the VCL has Windows stretch them once more in a tree
  Scaled := (Dpi <> 96) or List.IsScaled;
  {$ENDIF}
  FLink := TChangeLink.Create;
  FLink.OnChange := Take;
  List.RegisterChanges(FLink);
  Take(List);
end;

destructor TImagesCopy.Destroy;
begin
  FLink.Free;
  inherited Destroy;
end;

procedure TImagesCopy.Take(Sender: TObject);
var
  List: TCustomImageList;
  Before, After: TImagePixels;
begin
  List := TCustomImageList(Owner);
  FTaking := True;
  Width := List.Width;
  Height := List.Height;
  Handle := ImageList_Duplicate(List.Handle);
  if FTurned then TurnImages(Self, Before, After);
  if FDpi <> 96 then Stretch;
  FTaking := False;
  Change;
end;

// From, W x H pixels with their opacity in them, as ToW x ToH, each mixed from the four round its place
function StretchPixels(const From: TPixelRow; W, H, ToW, ToH: Integer): TPixelRow;
type
  TPlace = record
    First, Next: Integer;      // the two pixels beside it ...
    Part: Cardinal;            // ... and how much the second one has of it, in 256ths
  end;
var
  Across: array of TPlace;
  Down: TPlace;
  X, Y: Integer;
  Upper, Lower: PPixels;

  // the place in From for the pixel At of ToSize
  function PlaceOf(At, Size, ToSize: Integer): TPlace;
  var
    Place: Integer;
  begin
    Place := EnsureRange(((2 * At + 1) * Size * 128) div ToSize - 128, 0, (Size - 1) * 256);
    Result.First := Place shr 8;
    Result.Next := Min(Result.First + 1, Size - 1);
    Result.Part := Place and $FF;
  end;

  // two channels at once, which have a byte free between them
  function Mixed(A, B, Part: Cardinal): Cardinal;
  const
    Two = $00FF00FF;
    Half = $00800080;
  begin
    Result := (((A and Two) * (256 - Part) + (B and Two) * Part + Half) shr 8) and Two or
      (((A shr 8) and Two) * (256 - Part) + ((B shr 8) and Two) * Part + Half) and not Two;
  end;

begin
  SetLength(Result, ToW * ToH);
  SetLength(Across, ToW);
  for X := 0 to ToW - 1 do Across[X] := PlaceOf(X, W, ToW);
  for Y := 0 to ToH - 1 do
  begin
    Down := PlaceOf(Y, H, ToH);
    Upper := @From[Down.First * W];
    Lower := @From[Down.Next * W];
    for X := 0 to ToW - 1 do
      with Across[X] do
        Result[Y * ToW + X] := Mixed(Mixed(Upper[First], Upper[Next], Part), Mixed(Lower[First], Lower[Next], Part),
          Down.Part);
  end;
end;
// The images as large as FDpi has them. What of each is seen is told by drawing it on black and on white, which does
// for a list with a mask too
procedure TImagesCopy.Stretch;
var
  W, H, ToW, ToH, I, K, N, X, Y, Opacity, Value: Integer;
  List: HIMAGELIST;
  DC: HDC;
  Bits, Row: PPixels;
  Bmp: HBITMAP;
  Image: TPixelRow;
  Pixel: Cardinal;
begin
  W := Width;
  H := Height;
  ToW := ThemeUi_AtDpi(W, FDpi);
  ToH := ThemeUi_AtDpi(H, FDpi);
  List := ImageList_Create(ToW, ToH, ILC_COLOR32, Count, 1);
  SetLength(Image, W * H);
  for I := 0 to Count - 1 do
  begin
    DC := PixelDC(2 * W, H, Bits);
    Fill(DC, Rect(0, 0, W, H), clBlack);
    Fill(DC, Rect(W, 0, 2 * W, H), clWhite);
    ImageList_Draw(Handle, I, DC, 0, 0, ILD_TRANSPARENT);
    ImageList_Draw(Handle, I, DC, W, 0, ILD_TRANSPARENT);
    GdiFlush;                  // the pixels are there
    for Y := 0 to H - 1 do
    begin
      Row := @Bits[2 * W * Y];
      for X := 0 to W - 1 do
      begin
        Pixel := Row[X];
        Opacity := EnsureRange(255 - Integer((Row[W + X] shr 8) and $FF) + Integer((Pixel shr 8) and $FF), 0, 255);
        Image[Y * W + X] := Pixel and $FFFFFF or Cardinal(Opacity) shl 24;
      end;
    end;
    FreeWithBitmap(DC);
    Image := StretchPixels(Image, W, H, ToW, ToH);
    DC := PixelDC(ToW, ToH, Bits);
    for N := 0 to ToW * ToH - 1 do
    begin
      // a list is given the full colours beside the opacity
      Opacity := Image[N] shr 24;
      Pixel := Cardinal(Opacity) shl 24;
      if Opacity > 0 then
        for K := 0 to 2 do
        begin
          Value := (Image[N] shr (8 * K)) and $FF;
          Pixel := Pixel or Cardinal(Min(Value * 255 div Opacity, 255)) shl (8 * K);
        end;
      Bits[N] := Pixel;
    end;
    Bmp := GetCurrentObject(DC, OBJ_BITMAP);
    DeleteDC(DC);              // the list takes no bitmap that is in one
    ImageList_Add(List, Bmp, 0);
    DeleteObject(Bmp);
    SetLength(Image, W * H);
  end;
  Width := ToW;
  Height := ToH;
  Handle := List;
end;

// told once: a bar that is made anew with a part of the new size keeps buttons for the old one
procedure TImagesCopy.Change;
begin
  if not FTaking then inherited Change;
end;

// The images of List, which can be a copy itself, for Dpi, turned round or not: the program's own, or a copy, each made
// once. D7 Studio's VCL makes a list itself as large as the DPI has it, RAD Studio's a TVirtualImageList alone, which
// IsScaled tells
function ImagesFor(List: TCustomImageList; Turned: Boolean; Dpi: Integer): TCustomImageList;
var
  I: Integer;
begin
  Result := List;
  if List = nil then Exit;
  if List is TImagesCopy then Result := TCustomImageList(List.Owner);
  {$IFDEF UNICODE}
  if Result.IsScaled or (Result.Count = 0) then
  {$ENDIF}
    Dpi := 96;
  if not Turned and (Dpi = 96) then Exit;
  for I := 0 to Result.ComponentCount - 1 do
    if (Result.Components[I] is TImagesCopy) and (TImagesCopy(Result.Components[I]).FTurned = Turned) and
      (TImagesCopy(Result.Components[I]).FDpi = Dpi) then
    begin
      Result := TCustomImageList(Result.Components[I]);
      Exit;
    end;
  Result := TImagesCopy.CreateFor(Result, Turned, Dpi);
end;

// List's copies follow a change of its pixels, which the list does not tell
procedure RenewCopies(List: TCustomImageList);
var
  I: Integer;
begin
  for I := 0 to List.ComponentCount - 1 do
    if List.Components[I] is TImagesCopy then TImagesCopy(List.Components[I]).Take(List);
end;

// The images of Part, a tool bar, a list or a tree, as the theme and the DPI of its form have them, whichever it has
// now. Only another list is given: the VCL has a bar make all its buttons again, also for the same one
procedure FitImages(Part: TComponent);
var
  Dpi: Integer;
  Turned: Boolean;
  Wanted: TCustomImageList;

  function Differ(List: TCustomImageList; Turned: Boolean = False): Boolean;
  begin
    Wanted := ImagesFor(List, Turned, Dpi);
    Result := Wanted <> List;
  end;

begin
  if not (Part is TWinControl) then Exit;
  Dpi := LaidOutFor(TControl(Part));
  if Part is TToolBar then
    with TToolBar(Part) do
    begin
      Turned := Painter.OnBar(Painter.BarColor);
      if Differ(Images, Turned) then Images := Wanted;
      if Differ(DisabledImages, Turned) then DisabledImages := Wanted;
      if Differ(HotImages) then HotImages := Wanted;
    end
  else if Part is TListView then
    with TListView(Part) do
    begin
      if Differ(SmallImages) then SmallImages := Wanted;
      if Differ(LargeImages) then LargeImages := Wanted;
    end
  else if Part is TCustomTreeView then
    with TTreeViewAccess(Part) do
      if Differ(Images) then Images := Wanted;
end;
type
  // The images of its owner, turned round in the list itself. D7 Studio's VCL makes a list again for each DPI, from the
  // images it had as it was scaled first. A form shown first at another DPI was scaled before its images were turned:
  // those are the program's own then, and are turned each time
  TTurnedImages = class(TComponent)
  private
    FLink: TChangeLink;
    FHandle: HIMAGELIST;       // the list as it was turned last
    FBefore, FAfter: TImagePixels;       // what that did
    FOwn: HIMAGELIST;          // the program's images, when the VCL can make the list from turned ones; 0: it cannot
    {$IF Declared(IsImageListDpiScaled)}
    FEmpty: HIMAGELIST;        // SetOwnHandle's
    procedure SetOwnHandle(List: TCustomImageList);
    procedure NoteEmpty(Sender: TObject);
    {$IFEND}
    procedure Changed(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure TakeBack;
  end;

constructor TTurnedImages.Create(AOwner: TComponent);
var
  List: TCustomImageList;
  Scaled: Boolean;
begin
  inherited Create(AOwner);
  List := TCustomImageList(AOwner);
  {$IF Declared(IsImageListDpiScaled)}
  Scaled := IsImageListDpiScaled(List);
  if not Scaled then FOwn := ImageList_Duplicate(List.Handle);
  {$ELSE}
  Scaled := False;
  {$IFEND}
  TurnImages(List, FBefore, FAfter);
  RenewCopies(List);
  if not Scaled then Exit;
  FHandle := List.Handle;
  FLink := TChangeLink.Create;
  FLink.OnChange := Changed;
  List.RegisterChanges(FLink);
end;

destructor TTurnedImages.Destroy;
begin
  FLink.Free;
  if FOwn <> 0 then ImageList_Destroy(FOwn);
  inherited Destroy;
end;

{$IF Declared(IsImageListDpiScaled)}
// List has a copy of FOwn for its handle. While it has the former one no more and the new one not yet, the VCL tells
// the tool bars of a change: they ask for its handle, and it makes an empty list, which nothing would free
procedure TTurnedImages.SetOwnHandle(List: TCustomImageList);
var
  Link: TChangeLink;
begin
  FEmpty := 0;
  Link := TChangeLink.Create;              // the last one to be told
  try
    Link.OnChange := NoteEmpty;
    List.RegisterChanges(Link);
    List.Handle := ImageList_Duplicate(FOwn);
  finally
    Link.Free;
  end;
  if (FEmpty <> 0) and (FEmpty <> List.Handle) then ImageList_Destroy(FEmpty);
end;

procedure TTurnedImages.NoteEmpty(Sender: TObject);
var
  List: TCustomImageList;
begin
  List := TCustomImageList(Owner);
  if (FEmpty = 0) and List.HandleAllocated and (List.Count = 0) then FEmpty := List.Handle;
end;
{$IFEND}

// The list has the program's images again, but for those the program has changed since
procedure TTurnedImages.TakeBack;
var
  List: TCustomImageList;
  Now: TImagePixels;
  I: Integer;
begin
  List := TCustomImageList(Owner);
  if not List.HandleAllocated then Exit;
  {$IF Declared(IsImageListDpiScaled)}
  if (FOwn <> 0) and IsImageListDpiScaled(List) and (List.Count = ImageList_GetImageCount(FOwn)) then
  begin
    // scaled since, from the turned ones: once more, from its own
    ImageList_GetIconSize(FOwn, I, I);
    I := MulDiv(96, List.Height, I);
    SetOwnHandle(List);
    ScaleImageListForDpi(List, I, 96);
    Exit;
  end;
  {$IFEND}
  CopyPixels(List, Now);
  for I := 0 to Min(Length(Now), Length(FAfter)) - 1 do
    if (Length(Now[I]) > 0) and (Length(Now[I]) = Length(FAfter[I])) and
      CompareMem(@Now[I][0], @FAfter[I][0], Length(Now[I]) * SizeOf(Cardinal)) then Now[I] := FBefore[I];
  CopyPixels(List, Now, True);
  RenewCopies(List);
end;

procedure TTurnedImages.Changed(Sender: TObject);
var
  List: TCustomImageList;
begin
  List := TCustomImageList(Owner);
  if not List.HandleAllocated or (List.Handle = FHandle) then Exit;
  FHandle := List.Handle;
  TurnImages(List, FBefore, FAfter);
  RenewCopies(List);
end;

// Windows asks for the sizes of Menu's items again
procedure Remeasure(Menu: TMenu);
begin
  // the bar's own items are made again by a change of the first one
  if Menu.Items.Count > 0 then TMenuItemAccess(Menu.Items[0]).MenuChanged(True);
end;

// the window Wnd with all in it, at once
procedure PaintAll(Wnd: HWND);
begin
  RedrawWindow(Wnd, nil, 0, RDW_INVALIDATE or RDW_ERASE or RDW_FRAME or RDW_ALLCHILDREN or RDW_UPDATENOW);
end;

// Form's menu drawn here: one it was given later, or with the sizes of another theme
procedure TakeMenu(Form: TCustomForm);
begin
  if Form.Menu = nil then Exit;
  Form.Menu.OwnerDraw := True;
  Remeasure(Form.Menu);        // OwnerDraw makes the submenus again, not the bar's own items
end;

// The width of a separator on a tool bar, or of a control between its buttons, made of the one the program gave, also
// after a change of the DPI: the VCL would round a rounded one each time. A separator's 1 px line has a middle only in
// an odd width; the default one is 8
procedure FitWidth(Control: TControl);
var
  Look: TOwnLook;
  Dpi, Width: Integer;
begin
  if (Control.Width <= 0) or
    (Control is TToolButton) and not (TToolButton(Control).Style in [tbsSeparator, tbsDivider]) then Exit;
  Look := LookOf(Control);
  Dpi := LaidOutFor(Control);
  // for the first time, or the program has given it another one since
  if (Look.FDpi = 0) or (Abs(Control.Width - MulDiv(Look.FFitted, Dpi, Look.FFittedDpi)) > 2) then
  begin
    Look.FSize := SizeOfLook(Control);
    Look.FDpi := Dpi;
  end;
  Width := MulDiv(Look.FSize.X, Dpi, Look.FDpi);
  if Control is TToolButton then
  begin
    Width := (Width - 1) or 1;
    if (Painter.Separator > 0) and (TToolButton(Control).Style = tbsSeparator) and
      (Width = (ScaledFor(Control, 8) - 1) or 1) then Width := ScaledFor(Control, Painter.Separator) or 1;
  end;
  Look.FFitted := Width;
  Look.FFittedDpi := Dpi;
  if Width <> Control.Width then Control.Width := Width;
end;

// The room Control leaves round what is in it: a panel has a property of its own for it, which hides that of all
// controls with a window
function BorderOf(Control: TWinControl): Integer;
begin
  if Control is TCustomPanel then Result := TPanelAccess(Control).BorderWidth
  else Result := TWinControlAccess(Control).BorderWidth;
end;

// That at the DPI of the form: the VCL has it as wide at every DPI, unlike a splitter beside it. One the program sets
// later is for the DPI there is then. Not for a tool bar, whose room is the painter's. Sized: the control has its size
// for this border already, as a form whose DPI changes; else a form that cannot be sized grows with it
procedure FitBorder(Control: TWinControl; Sized: Boolean);
var
  Look: TOwnLook;
  Dpi, More: Integer;
begin
  if Control is TToolBar then Exit;
  Look := LookOf(Control);
  Dpi := LaidOutFor(Control);
  if (Look.FBorderDpi = 0) or (BorderOf(Control) <> Look.FBorderGiven) then
  begin
    Look.FBorder := BorderOf(Control);
    if Look.FBorderDpi = 0 then Look.FBorderDpi := 96 else Look.FBorderDpi := Dpi;
  end;
  Look.FBorderGiven := MulDiv(Look.FBorder, Dpi, Look.FBorderDpi);
  More := 2 * (Look.FBorderGiven - BorderOf(Control));
  if More = 0 then Exit;
  if Control is TCustomPanel then TPanelAccess(Control).BorderWidth := Look.FBorderGiven
  else TWinControlAccess(Control).BorderWidth := Look.FBorderGiven;
  if Sized or not (Control is TCustomForm) or (Control.Parent <> nil) or not Control.HandleAllocated or
    (TFormAccess(Control).BorderStyle in [bsSizeable, bsSizeToolWin]) then Exit;
  ResizeWindow(TCustomForm(Control), GetWindowLong(Control.Handle, GWL_STYLE), Control.Width + More,
    Control.Height + More);
end;

procedure FitWidths(Bar: TToolBar);
var
  I: Integer;
begin
  for I := 0 to Bar.ButtonCount - 1 do FitWidth(Bar.Buttons[I]);
end;

type
  TPartMethod = procedure(Part: TComponent) of object;

// Part and all it has go through Each, each once: what a component owns, as a frame its controls, and what is in a
// control. A form in another one, which has a hook of its own, is none of them, nor is what this unit has added
procedure ForParts(Part: TComponent; Each: TPartMethod);
var
  Parts: TList;
  I: Integer;

  procedure Add(Part: TComponent);
  var
    I: Integer;

    procedure AddIn(Part: TComponent);
    begin
      if not ((Part is TCustomForm) or (Part is TThemeHook) or (Part is TOwnLook) or (Part is TImagesCopy) or
        (Part is TTurnedImages)) and (Parts.IndexOf(Part) < 0) then Add(Part);
    end;

  begin
    Parts.Add(Part);
    for I := 0 to Part.ComponentCount - 1 do AddIn(Part.Components[I]);
    if Part is TWinControl then
      for I := 0 to TWinControl(Part).ControlCount - 1 do AddIn(TWinControl(Part).Controls[I]);
  end;

begin
  Parts := TList.Create;
  try
    Add(Part);
    for I := 0 to Parts.Count - 1 do Each(Parts[I]);
  finally
    Parts.Free;
  end;
end;

// Part, for the first time or once more, in the painter's theme
procedure TFormHook.TakePart(Part: TComponent);
var
  Bar: TToolBar;
  I: Integer;
begin
  if Part is TControl then
  begin
    if not IsHooked(TControl(Part)) then
    begin
      LookOf(TControl(Part)).FTaken := True;
      for I := Low(Hooks) to High(Hooks) do
        if Part is Hooks[I].Control then Hooks[I].Hook.Create(Part);
    end;
    Painter.Adapt(TCustomForm(FControl), TControl(Part));
    FitImages(Part);
  end;
  if Part is TWinControl then FitBorder(TWinControl(Part), False);
  if Part is TToolBar then
  begin
    Bar := TToolBar(Part);
    FitWidths(Bar);
    PlaceControls(Bar);
  end
  else if (Part is TControl) and (TControl(Part).Parent is TToolBar) then FitWidth(TControl(Part))
  else if Painter.Dark and (Part is TCustomImageList) and (TCustomImageList(Part).Count > 0) and
    (PartOf(Part, TTurnedImages) = nil) then TTurnedImages.Create(Part);
end;

// the same with all Control has; a control in one that is left out of the theme is left out too
procedure TFormHook.TakeAll(Control: TControl);
var
  Parent: TComponent;
begin
  if not FAgain then ForParts(Control, KeepSelection);
  ForParts(Control, TakePart);
  if Painter.OwnControls then
  begin
    Parent := nil;
    if Control.Parent <> nil then Parent := PartOf(Control.Parent, TDressHook);
    Dress(Control, (Parent <> nil) and TDressHook(Parent).FLeftOut);
  end;
  if FRenew then ForParts(Control, RenewPart);
  ForParts(Control, SelectAgain);
end;

procedure TFormHook.TakeForm;
var
  Form: TCustomForm;
begin
  Form := TCustomForm(FControl);
  FTaken := True;
  TakeAll(Form);
  if FResized or not FAgain then TakeMenu(Form);
  FAgain := False;
  FRenew := False;
  FResized := False;
  ShowBar(Form);
end;

// The rows of List as high as its font, its images and its check boxes are now, and its scroll bar by those: Windows
// keeps the one the former rows needed until the list has another size. RAD Studio's check list got its rows while the
// form had its former DPI
procedure FitRows(List: TWinControl);
var
  Hook: TComponent;
  R: TRect;
begin
  if not List.HandleAllocated then Exit;
  Hook := PartOf(List, TListViewHook);
  if Hook <> nil then
  begin
    TListViewHook(Hook).KeepImages;
    TListViewHook(Hook).DrawMarks;
  end;
  if not (List is TCustomListBox) or (List is TCheckListBox) then List.Perform(CM_FONTCHANGED, 0, 0);
  Windows.GetClientRect(List.Handle, R);
  List.Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(R.Right, R.Bottom));
end;

// The arrows beside their edit as high as that, which has the height its font needs: the VCL has scaled the arrows by
// themselves
procedure FitArrows(Arrows: TUpDown);
begin
  if (Arrows.Associate <> nil) and (Arrows.Associate.Parent = Arrows.Parent) then
    Arrows.SetBounds(Arrows.Left, Arrows.Associate.Top, Arrows.Width, Arrows.Associate.Height);
end;

// the form is laid out for another DPI
procedure TFormHook.FitPart(Part: TComponent);
var
  Hook: TComponent;
begin
  FitImages(Part);
  if Part is TUpDown then FitArrows(TUpDown(Part));
  Hook := PartOf(Part, TToolComboHook);
  if Hook <> nil then TToolComboHook(Hook).Fit;
  if (Part is TListView) or (Part is TCustomListBox) then FitRows(TWinControl(Part));
  {$IFNDEF UNICODE}
  Hook := PartOf(Part, TRichHook);
  if Hook <> nil then TRichHook(Hook).FitZoom;
  {$ENDIF}
  if Part is TWinControl then FitBorder(TWinControl(Part), True);
  if not (Part is TToolBar) then Exit;
  Hook := PartOf(Part, TToolBarHook);
  if Hook <> nil then TToolBarHook(Hook).FitRoom;
  FitWidths(TToolBar(Part));
  PlaceControls(TToolBar(Part));
end;

// ... with all that is on it
procedure TFormHook.FitForm;
var
  Form: TCustomForm;
begin
  Form := TCustomForm(FControl);
  if FTaken then ForParts(Form, FitPart);
  if Form.Menu <> nil then Remeasure(Form.Menu);
end;

// Before and after the theme or another DPI comes: with another style, font or size, which can be its parent's, Windows
// selects all of a combo box's text
procedure TFormHook.KeepSelection(Part: TComponent);
begin
  if (Part is TCustomComboBox) and TWinControl(Part).HandleAllocated then
    LookOf(TControl(Part)).FSelected := TControl(Part).Perform(CB_GETEDITSEL, 0, 0);
end;

procedure TFormHook.SelectAgain(Part: TComponent);
var
  Selected: LRESULT;
begin
  if not (Part is TCustomComboBox) or not TWinControl(Part).HandleAllocated then Exit;
  Selected := LookOf(TControl(Part)).FSelected;
  if Selected <> CB_ERR then TControl(Part).Perform(CB_SETEDITSEL, 0, Selected);
end;

// what the hooks on Part have made by the former painter, and what its window was told
procedure TFormHook.RenewPart(Part: TComponent);
var
  I: Integer;
begin
  if not (Part is TWinControl) then Exit;
  for I := Part.ComponentCount - 1 downto 0 do
    if Part.Components[I] is TThemeHook then TThemeHook(Part.Components[I]).Renew(FResized);
  if not TWinControl(Part).HandleAllocated or (Part is TCustomForm) or (Part is TToolBar) or (Part is TStatusBar) then
    Exit;
  // one that has taken the former theme's colours itself: see Dress
  if not Painter.OwnControls and IsExcluded(TControl(Part)) then TWinControl(Part).Perform(WM_SYSCOLORCHANGE, 0, 0);
  TWinControl(Part).Perform(CM_COLORCHANGED, 0, 0);
  // the texts' colour of a tree or a list view, the height of a check list's rows
  if (Part is TCustomTreeView) or (Part is TCustomListView) or (Part is TCheckListBox) then
    TWinControl(Part).Perform(CM_FONTCHANGED, 0, 0);
end;

// what the theme has given Part, before another one comes
procedure TFormHook.GiveBack(Part: TComponent);
var
  Own: TComponent;
  I: Integer;
begin
  for I := 0 to Part.ComponentCount - 1 do
    if Part.Components[I] is TThemeHook then TThemeHook(Part.Components[I]).FLeftOut := False;
  Own := PartOf(Part, TOwnLook);
  if Own <> nil then TOwnLook(Own).TakeBack(FResized);
  Own := PartOf(Part, TTurnedImages);
  if Own = nil then Exit;
  TTurnedImages(Own).TakeBack;
  Own.Free;
end;

// The form without the theme, until it takes the next one: at once (ChangeTheme), or as it is shown again. Resized: the
// next one has other sizes
procedure TFormHook.TakeBack(Resized: Boolean);
begin
  FResized := FResized or Resized;
  FRenew := True;
  if not FTaken then Exit;
  FTaken := False;
  FAgain := True;
  ForParts(FControl, KeepSelection);
  ForParts(FControl, GiveBack);
end;

destructor TFormHook.Destroy;
begin
  FLate.Free;
  inherited Destroy;
end;

procedure TFormHook.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (FLate <> nil) then FLate.Remove(AComponent);
end;

// Control comes into the form, which has the theme already. It has no look of its own yet, as it gets its parent before
// its other properties: it is taken by a message of its own, which comes before its first painting
procedure TFormHook.AddLate(Control: TControl);
begin
  if Control is TCustomForm then Exit;
  if FLate = nil then FLate := TList.Create;
  if FLate.IndexOf(Control) >= 0 then Exit;
  FLate.Add(Control);
  Control.FreeNotification(Self);
  if (FLate.Count = 1) and TWinControl(FControl).HandleAllocated then
    PostMessage(TWinControl(FControl).Handle, LateMessage, 0, 0);
end;

// those that have the theme have only got another place; one can have left the form, or be in a form in this one
procedure TFormHook.TakeLate;
var
  Control, Form: TControl;
begin
  while (FLate <> nil) and (FLate.Count > 0) do
  begin
    Control := TControl(FLate[0]);
    FLate.Delete(0);
    Control.RemoveFreeNotification(Self);
    Form := Control;
    while (Form <> nil) and not (Form is TCustomForm) do Form := Form.Parent;
    if (Form <> FControl) or IsHooked(Control) then Continue;
    TakeAll(Control);
    ForParts(Control, RenewPart);      // its window can have been painted already
    if Control.Parent is TToolBar then PlaceControls(TToolBar(Control.Parent));
    if not (Control is TWinControl) then Control.Invalidate
    else if TWinControl(Control).HandleAllocated then PaintAll(TWinControl(Control).Handle);
  end;
end;

// The form shown by Message, but not to be seen before all of it is painted: a new window is white until then
procedure TFormHook.ShowPainted(var Message: TMessage);
begin
  FHidden := SetDwmValue(TCustomForm(FControl).Handle, DWMWA_CLOAK, 1);
  try
    inherited WndProc(Message);
  finally
    if FHidden then ShowNow;
  end;
end;

procedure ShowCaptionBar(Form: TCustomForm); forward;

procedure TFormHook.ShowNow;
var
  Wnd: HWND;
begin
  FHidden := False;
  Wnd := TCustomForm(FControl).Handle;
  if IsWindowVisible(Wnd) then PaintAll(Wnd);
  SetDwmValue(Wnd, DWMWA_CLOAK, 0);
  ShowCaptionBar(TCustomForm(FControl));
end;

procedure TFormHook.WndProc(var Message: TMessage);
const
  SelectDelay = 200;           // ms
var
  Form: TCustomForm;
  Bar: HMENU;
  I: Integer;
begin
  Form := TCustomForm(FControl);
  if Painter.TakeMessage(Form, Message) then Exit;
  // a dialog comes up before the form's showing is over
  if (Message.Msg = WM_ENABLE) and FHidden then ShowNow;
  // before the form's own part, which calls OnShow and shows the window
  if (Message.Msg = CM_SHOWINGCHANGED) and Form.Showing then
    if FTaken then TakeLate else TakeForm;
  if Message.Msg = LateMessage then
  begin
    if FTaken then
    begin
      TakeLate;
      if (Form.Menu <> nil) and not Form.Menu.OwnerDraw then TakeMenu(Form);
      if Painter.IsTitleLate(Form) then Painter.FitTitle(Form);
      ShowBar(Form);
    end;
    Exit;
  end;
  if (Message.Msg = CM_CONTROLLISTCHANGE) and (Message.LParam <> 0) and FTaken then AddLate(TControl(Message.WParam));
  // Windows paints the frame as a menu comes or goes: the theme follows once that is over, as a menu made again in the
  // midst of it is lost
  if (Message.Msg = WM_NCPAINT) and FTaken and (Painter.IsTitleLate(Form) or NeedsBar(Form)) then
    PostMessage(Form.Handle, LateMessage, 0, 0);
  // the first message of a change of the DPI: the controls are told before the form and after it, which selects the
  // texts. That is made up for with the form's own message and by a timer after it. When another program moves the
  // window there are pauses between all these, in which a message posted before would come too early
  if (Message.Msg = WM_GETDPISCALEDSIZE) and FTaken then
  begin
    if not FKept then ForParts(Form, KeepSelection);
    FNoted := True;
  end;
  if (Message.Msg = WM_TIMER) and (Message.WParam = WPARAM(Self)) then
  begin
    KillTimer(Form.Handle, WPARAM(Self));
    if FKept then ForParts(Form, SelectAgain);
    FKept := False;
    Exit;
  end;
  // a menu of the bar opens or closes: where its item is, for MenuFrame
  if ((Message.Msg = WM_INITMENUPOPUP) and (HiWord(Message.LParam) = 0)) or (Message.Msg = WM_UNINITMENUPOPUP) then
  begin
    Bar := GetMenu(Form.Handle);
    for I := 0 to GetMenuItemCount(Bar) - 1 do
      if GetSubMenu(Bar, I) = HMENU(Message.WParam) then
      begin
        BarOpen := (Message.Msg = WM_INITMENUPOPUP) and GetMenuItemRect(Form.Handle, Bar, I, BarItem);
        BarShift := Point(ThemeUi_AtDpi(Painter.BarLead, ThemeUi_DpiOf(Form.Handle)) * Ord(I = 0),
          ThemeUi_AtDpi(Painter.BarDrop, ThemeUi_DpiOf(Form.Handle)));
      end;
  end;
  if Message.Msg = WM_DPICHANGED then FScaling := True;
  if (Message.Msg = CM_SHOWINGCHANGED) and Form.Showing and Painter.Dark and (Form.Parent = nil) then
    ShowPainted(Message)
  else if not HandleMenuMessage(Message, Form) then inherited WndProc(Message);
  // the VCL makes the bar's menu again when its items change
  if Message.Msg = CM_MENUCHANGED then ShowBar(Form);
  // the message and the timer for it went with the former window
  if (Message.Msg = WM_CREATE) and (FLate <> nil) and (FLate.Count > 0) then
    PostMessage(Form.Handle, LateMessage, 0, 0);
  if FKept and (Message.Msg = WM_CREATE) then SetTimer(Form.Handle, WPARAM(Self), SelectDelay, nil);
  // RAD Studio's form tells its new DPI only once all on it is scaled
  if Message.Msg = WM_DPICHANGED then
  begin
    FScaling := False;
    FitForm;
    Painter.FitCaption(Form, True);
    if FNoted or FKept then
    begin
      ForParts(Form, SelectAgain);
      FNoted := False;
      FKept := SetTimer(Form.Handle, WPARAM(Self), SelectDelay, nil) <> 0;
    end;
  end
  // Without that message: a form in another one, and with D7 Studio's VCL one that is shown first on a monitor with
  // another DPI, which is scaled after it has got the theme
  {$IF Declared(CM_DPICHANGED)}
  else if (Message.Msg = CM_DPICHANGED) and not FScaling then
  begin
    if FTaken then FitBorder(Form, False);
    FitForm;
    Painter.FitCaption(Form, False);
    if FTaken then ForParts(Form, SelectAgain);
  end;
  {$ELSE}
  else if Message.Msg = WM_DPICHANGED_AFTERPARENT then FitForm;
  {$IFEND}
  Painter.FormMessage(Form, Message);
end;

{$IF CompilerVersion >= 33}
type
  // RAD Studio scales a form as it is loaded, but not the window of one whose form file tells its Width and Height, as
  // Delphi 7 writes them, in the place of ClientWidth and ClientHeight: with its contents three times as large it would
  // be as small as before. It is sized as the VCL tells that it begins; a ClientWidth has the last word after that
  TLoadScaler = class
    class procedure Take(const Sender: TObject; const M: System.Messaging.TMessage);
  end;

class procedure TLoadScaler.Take(const Sender: TObject; const M: System.Messaging.TMessage);
var
  Scale: TChangeScaleMessage;
  Form: TFormAccess;
begin
  Scale := TChangeScaleMessage(M);
  if (Painter = nil) or not (Scale.Sender is TCustomForm) then Exit;
  Form := TFormAccess(Scale.Sender);
  // the VCL scales the size of a maximized one for its time after that itself
  if ([csLoading, csDesigning] * Form.ComponentState = [csLoading]) and (Form.Parent = nil) and
    (Form.FormStyle <> fsMDIChild) and (Form.WindowState <> wsMaximized) and
    ([sfWidth, sfHeight] * Form.ScalingFlags = [sfWidth, sfHeight]) then
    Form.SetBounds(Form.Left, Form.Top, MulDiv(Form.Width, Scale.M, Scale.D), MulDiv(Form.Height, Scale.M, Scale.D));
end;
{$IFEND}

{ TThemePopupList }

procedure TThemePopupList.Notify(Ptr: Pointer; Action: TListNotification);
begin
  inherited Notify(Ptr, Action);
  if Action = lnAdded then TPopupMenu(Ptr).OwnerDraw := True;
end;

// the popup menus made so far move to the new list (each removal from the old one frees its window at the last)
procedure TakePopups;
var
  Old: TPopupList;
begin
  if PopupList is TThemePopupList then Exit;
  Old := PopupList;
  PopupList := TThemePopupList.Create;
  while Old.Count > 0 do
  begin
    PopupList.Add(Old[0]);
    Old.Remove(Old[0]);
  end;
  Old.Free;
end;

procedure TThemePopupList.WndProc(var Message: TMessage);
begin
  if (Painter = nil) or not HandleMenuMessage(Message, nil) then inherited WndProc(Message);
end;

const
  SystemName = 'System';
  HotShade = $0F / 255;       // SubtleFillSecondary: the opacity of black, on a dark ground of white
  PaneTint = 0.5;             // how much of the ground the panes and the menus of a dark theme have as a tint
  FrameTint = 0.3;            // how much of the accent colour the line round its panes, lists and fields has
  LightPaneTint = 0.22;       // the same of a light one's panes ...
  LightMenuTint = 0.12;       // ... and of its menus
  CheckTint = 0.12;           // how much of the accent colour the ground of a checked button has

  GroupLead = 8;              // before a group box's caption, as the VCL has it
  GroupGap = 3;               // between its caption and the line beside it
  BarInset = 4;               // beside the form's own tool bar
  StatusHeight = 24;          // of a status bar
  BarRoom = 2;                // over and under a tool bar's buttons
  ButtonSize = 24;            // of the box of a tool button without a caption, and a combo box's height beside it
  SeparatorSize = 5;          // of a tool bar's separator, without the buttons' gaps beside it

  // The title row
  TitleButtons: array[0..2] of Integer = (HTCLOSE, HTMAXBUTTON, HTMINBUTTON);   // from the right
  TitleSigns: array[0..2] of Word = ($E8BB, $E922, $E921);                      // theirs in Windows' icon font
  RestoreSign = $E923;
  TitleSignSize = 10;
  TitleButtonWidth = 44;
  TitleLead = 30;             // before the menu bar's first item, with the icon in it
  TitleRise = 3;              // of the items' boxes over the items, whose height is Windows' ...
  TitleSink = 2;              // ... and under them
  TitleRoom = 3;              // under the boxes
  TitleIcon = 20;             // a size the program's icon has, so that it is not scaled at 96 dpi
  NameGap = 10;               // beside the document's box
  NamePad = 9;                // in it beside the name, with its edge
  CloseHot = $1C2BC4;         // Windows' red of the close button under the mouse
  // The TThemeUiCaptionButtons of a form
  CaptionHit = $100;          // the first one as WM_NCHITTEST tells it, clear of Windows' codes; the others follow
  // the opacities (of 255) of the boxes of Windows' own buttons, black on a light title bar and white on a dark one
  HotOver: array[Boolean] of Integer = (8, 15);
  PressedOver: array[Boolean] of Integer = (6, 11);
  FadeIn = 130;               // ms, of the box under the mouse on Windows' title bar
  FadeOut = 200;
  // The caption of a dialog, at 96 dpi
  CaptionHeight = 46;         // of the room for it, over the client area
  CaptionButtons = 30;        // of the buttons in it
  CaptionLeft = 16;           // before its text and what is in the dialog, at the least
  CaptionTop = 14;            // its text is in the middle of what is under this
  CaptionFont = 'Tahoma';     // bold ...
  CaptionSize = 16;           // ... of 12 pt
  SizeEdge = 6;               // of a dialog that can be sized: as near to its edge the mouse does that
  WM_UAHDRAWMENU = $0091;     // Windows draws a menu bar's ground

  // Round a menu, as measured at 96 dpi: its corners, a line outside it in HotShade, and a shadow (ShadowFlyout) moved
  // down, a Gaussian blur of ShadowBlur px that is gone ShadowRoom px from it
  MenuRadius = 6;
  ShadowBlur = 4;
  ShadowDown = 4;
  ShadowRoom = 16;
  ShadowProp = 'ThemeUi.Shadow';   // the menu window's: its shadow's window

  DWMWA_USE_IMMERSIVE_DARK_MODE = 20;
  DWMWA_WINDOW_CORNER_PREFERENCE = 33;
  DWMWCP_DEFAULT = 0;
  DWMWCP_DONOTROUND = 1;
  DWMWCP_ROUND = 2;
  DWMWA_CAPTION_BUTTON_BOUNDS = 5;
  DWMWA_EXTENDED_FRAME_BOUNDS = 9;
  DWMWA_VISIBLE_FRAME_BORDER_THICKNESS = 37;
  DWMWA_COLOR_NONE = $FFFFFFFE;
  DWMWA_COLOR_DEFAULT = $FFFFFFFF;
  DWMWA_BORDER_COLOR = 34;
  DWMWA_CAPTION_COLOR = 35;
  DWMWA_TEXT_COLOR = 36;

type
  TButtonState = (stRest, stHot, stPressed, stDisabled);
  TButtonShades = array[TButtonState] of Byte;

  PShades = ^TShades;
  // What all light themes have alike, and all dark ones: opacities (of 255, but for Singles) of Ink
  TShades = record
    Ink: TColor;                  // of the texts and the lines
    Text, Gray: Single;           // TextFillPrimary, TextFillDisabled
    Title: array[Boolean] of Single;   // of a title's text; True: the window is active
    Line: Single;                 // DividerStrokeDefault
    Group: Single;                // of the line round a group box, as dark as Windows' own
    Status: Single;               // StatusBarBackgroundFillRest, of black
    Shadow: Single;               // ShadowFlyout, of black
    Fill: Byte;                   // ControlFillDefault: the white of the document's box over the ground
    Edge: Single;                 // ControlStrokeDefault: of the line round a button
    Frame: TColor;                // EnvironmentBorderInactive
    TabEdge, TabUpper, TabLower: TColor;   // the lines of a tab control, a tab that is not chosen, from top to bottom
    // a button's: AccentFill (the last of Ink), TextOnAccentFill (of the ink on it), ControlFill (of PlainWhite)
    AccentFill, AccentText, PlainFill: TButtonShades;
    PlainWhite: array[TButtonState] of TColor;
    FocusInner: TColor;           // FocusStrokeInner, inside the line of the keyboard's focus
  end;

const
  Shades: array[Boolean] of TShades = (                // by TThemePainter.Dark
    (Ink: clBlack; Text: $E4 / 255; Gray: $5C / 255; Title: ($5C / 255, $E4 / 255); Line: $14 / 255; Group: $23 / 255;
     Status: $8B / 255; Shadow: $24 / 255; Fill: $B2; Edge: $0F / 255; Frame: $ADADAD;
     TabEdge: $ACACAC; TabUpper: $F0F0F0; TabLower: $E5E5E5;
     AccentFill: ($FF, $E5, $CC, $37); AccentText: ($FF, $FF, $B2, $B2); PlainFill: ($B2, $80, $4D, $4D);
     PlainWhite: ($FFFFFF, $F9F9F9, $F9F9F9, $F9F9F9); FocusInner: clWhite),
    (Ink: clWhite; Text: 1; Gray: $5D / 255; Title: ($5D / 255, 1); Line: $15 / 255; Group: $23 / 255;
     Status: $4D / 255; Shadow: $42 / 255; Fill: $0F; Edge: $12 / 255; Frame: $454545;
     TabEdge: $454545; TabUpper: $202020; TabLower: $1C1C1C;
     AccentFill: ($FF, $E5, $CC, $28); AccentText: ($FF, $FF, $80, $80); PlainFill: ($0F, $15, $08, $0B);
     PlainWhite: ($FFFFFF, $FFFFFF, $FFFFFF, $FFFFFF); FocusInner: $1C1C1C));

  // By whether the ground is dark, and has a colour: the colour and the opacity (of 255) of what lies over it
  // (EnvironmentLayeredBackground), the opacity of TextFillSecondary
  Layers: array[Boolean, Boolean] of record
    Color: TColor;
    Bar, KeyText: Byte;
  end = (
    ((Color: clWhite; Bar: $80; KeyText: $9E), (Color: clWhite; Bar: $60; KeyText: $B2)),
    ((Color: $3A3A3A; Bar: $4D; KeyText: $9A), (Color: clBlack; Bar: $4D; KeyText: $CC)));

type
  TPalette = record
    Name: string;
    Ground, Accent, Pane, Menu: TColor;
    Selection: TColor;            // of a selected text and the like in a dark theme; clNone: made of Accent
    OwnPane, OwnMenu: Boolean;    // given with a theme that was added: they stay as they are
  end;

const
  // Of Visual Studio's theme files, as written there (RRGGBB): EnvironmentBackground, AccentFillDefault,
  // SolidBackgroundFillTertiary, SurfaceBackgroundFillDefault, AccentFillSelectedTextBackground (a blue: the themes
  // with a colour have their own)
  StudioThemes: array[0..12] of TPalette = (
    (Name: 'Light'; Ground: $EEEEEE; Accent: $5649B0; Pane: $F9F9F9; Menu: $F9F9F9; Selection: clNone),
    (Name: 'Cool Breeze'; Ground: $A7C6DB; Accent: $1E394A; Pane: $F7FAFC; Menu: $FCFDFF; Selection: clNone),
    (Name: 'Icy Mint'; Ground: $CAE0E4; Accent: $325B63; Pane: $F8FBFB; Menu: $FCFEFF; Selection: clNone),
    (Name: 'Sunny Day'; Ground: $EDE1BA; Accent: $715C1D; Pane: $FCFBF6; Menu: $FFFEFC; Selection: clNone),
    (Name: 'Mango Paradise'; Ground: $F1CBA0; Accent: $693D0F; Pane: $FDFAF6; Menu: $FFFDFC; Selection: clNone),
    (Name: 'Silky Pink'; Ground: $F0E3E1; Accent: $7A453D; Pane: $FBF8F8; Menu: $FFFCFC; Selection: clNone),
    (Name: 'Bubblegum'; Ground: $F9BCD3; Accent: $8F0C3E; Pane: $FEF5F8; Menu: $FFFCFD; Selection: clNone),
    (Name: 'Dark'; Ground: $1C1C1C; Accent: $9184EE; Pane: $282828; Menu: $2C2C2C; Selection: $005FB7),
    (Name: 'Cool Slate'; Ground: $2B3441; Accent: $B5C0CE; Pane: $24272B; Menu: $313234; Selection: clNone),
    (Name: 'Juicy Plum'; Ground: $452372; Accent: $D3C1EC; Pane: $27242B; Menu: $323134; Selection: clNone),
    (Name: 'Moonlight Glow'; Ground: $0F2B48; Accent: $89B6E6; Pane: $24272B; Menu: $313234; Selection: clNone),
    (Name: 'Mystical Forest'; Ground: $143E1D; Accent: $8FDB9F; Pane: $242B26; Menu: $313432; Selection: clNone),
    (Name: 'Spicy Red'; Ground: $6A0D12; Accent: $F29CA2; Pane: $2B2425; Menu: $343131; Selection: clNone));

var
  Palettes: array of TPalette;    // of all themes but System, those added too
  Shade: TShades;                 // of the theme in use
  TitleMouse: record
    Wnd: HWND;                    // the form whose title the mouse is in ...
    Hot, Down: Integer;           // ... the button under it, the one pressed (HTCLOSE and the like, 0: none)
  end;

type
  // The place of the title row at the top of a form's client area
  TTitleRow = class(TGraphicControl)
  private
    FHadBars: Boolean;        // the form has scroll bars of its own, or had some
  protected
    procedure Paint; override;
  end;

  // in a dialog whose caption is drawn here in the place of Windows' title bar
  TDialogCaption = class(TComponent)
  private
    FLeft: Integer;           // before its text, which is over the left edge of what is in the dialog
    FRoom: Integer;           // at both sides of the client area, where the form has less than CaptionLeft
    FDpi: Integer;            // these are for
    function AtNow(Size: Integer): Integer;
    procedure Draw(DC: HDC; const R: TRect);
  end;

  TTabsAccess = class(TCustomTabControl);

  // on a form with TThemeUiCaptionButtons, which it owns in the order of their places, from the right. On Windows'
  // title bar they are in FLayer, a window over it that is only seen: the mouse goes through it to the form
  TCaptionBar = class(TThemeHook)
  private
    FLayer: HWND;                   // 0 until it is needed
    FArea: TRect;                   // its place, from the form's window's corner
    FDpi: Integer;                  // the buttons are laid out for
    FMiddle: Integer;               // of Windows' own buttons beside them, twice: Top + Bottom
    FActive: Boolean;               // the title bar looks it
    FFadedAt: Cardinal;
    function Form: TCustomForm;
    function Corner: TPoint;
    function IsSeen: Boolean;
    function GetButton(Index: Integer): TThemeUiCaptionButton;
    function Arrange(const Room: TRect; Dpi: Integer): Integer;
    function HitAt(X, Y: Integer): Integer;
    function TitleGround: TColor;
    function TextEnd(Left, Dpi: Integer): Integer;
    function FindRoom(out Room: TRect): Boolean;
    procedure Place;
    procedure Paint;
    function IsOver: Boolean;
    procedure KeepOver;
    procedure PutOver;
    procedure StartTimer;
    procedure Hide;
    procedure StartFade;
    procedure Fade;
  protected
    procedure Take(var Message: TMessage); override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property Buttons[Index: Integer]: TThemeUiCaptionButton read GetButton; default;
  end;

  TColorPainter = class(TThemePainter)
  private
    FTitleColored: Boolean;         // Windows takes the theme's colour for a title bar
    FTop: Integer;                  // of the window whose client area is worked out
    FIcon: HICON;                   // the program's, for the title row ...
    FIconSize: Integer;             // ... at the DPI it was drawn for last
    FMarks: array of record         // MarkOf's
      Radio, OnBar: Boolean;
      State, Width, Height: Integer;
      DC: HDC;
    end;
    function MarkOf(Radio, OnBar: Boolean; State, W, H: Integer): HDC;
    procedure SetSysColors(Selection: TColor);
    procedure SetTints;
    function IsDialog(Form: TCustomForm): Boolean;
    procedure ButtonColors(State: TButtonState; Default: Boolean; Outside: TColor; out Inside, Edge, Ink: TColor);
    procedure ColorTitle(Wnd: HWND; Color: TColor; Active: Boolean);
    procedure PaintTitle(Form: TCustomForm; Active: Boolean);
    function HasTitleRow(Form: TCustomForm): Boolean;
    function HasCaption(Form: TCustomForm): Boolean;
    procedure TakeTitleSizes;
    procedure TakeTitle(Form: TCustomForm);
    procedure TakeCaption(Form: TCustomForm);
    procedure SizeCaption(Form: TCustomForm; Width, Height: Integer);
    procedure CutTitle(Form: TCustomForm; var Place: TWindowPos);
    function TitleSize(Form: TCustomForm; Size: Integer): Integer;
    function ButtonsBottom(Form: TCustomForm; const Row: TRect): Integer;
    procedure TitlePlaces(Form: TCustomForm; out Row, Items: TRect);
    function TitleHit(Form: TCustomForm; X, Y: Integer): Integer;
    function PlaceCaptionButtons(Form: TCustomForm; const Row, Items: TRect; Left: Integer): Integer;
    procedure DrawTitleButtons(Form: TCustomForm; DC: HDC; const Row, Items: TRect; Ground: TColor);
    procedure DrawTitleRow(Form: TCustomForm; DC: HDC);
    procedure DrawCaption(Form: TCustomForm; DC: HDC; const R: TRect);
    procedure ShowTitle(Form: TCustomForm);
    procedure PaintTitleMouse(Form: TCustomForm);
    procedure TitleMessage(Form: TCustomForm; var Message: TMessage);
  public
    Ground, Pane: TColor;           // of the window, of its framed panels
    BarGround, StatusGround: TColor;
    KeyShade: Single;               // the opacity of the ink of secondary texts: shortcuts, a pressed button's
    constructor Create(const Palette: TPalette); reintroduce;
    destructor Destroy; override;
    procedure Adapt(Form: TCustomForm; Control: TControl); override;
    function TakeMessage(Form: TCustomForm; var Message: TMessage): Boolean; override;
    procedure FormMessage(Form: TCustomForm; var Message: TMessage); override;
    procedure Box(DC: HDC; const R: TRect; Strong: Boolean; Ground: TColor = clWindow;
      Disabled: Boolean = False); override;
    procedure ArrowBox(DC: HDC; const R: TRect; Ground: TColor); override;
    procedure Row(DC: HDC; const R: TRect; Ground: TColor; Ink: TColor = clWhite); override;
    procedure MenuBarItem(DC: HDC; const R: TRect; Open: Boolean); override;
    procedure MenuMessage(Wnd: HWND; Msg: UINT; LParam: LPARAM); override;
    procedure TakeWindow(Form: TCustomForm); override;
    function IsTitleLate(Form: TCustomForm): Boolean; override;
    procedure FitTitle(Form: TCustomForm); override;
    procedure MenuFrame(DC: HDC; Wnd: HWND); override;
    procedure TaskMessage(Wnd: HWND; Msg: UINT; WParam: WPARAM); override;
    procedure Arrow(DC: HDC; X, Y: Integer; Down: Boolean; Color: TColor; Dpi: Integer = 96); override;
    function LineColor(Ground: TColor): TColor; override;
    procedure ToolBar(DC: HDC; Bar: TToolBar; const R: TRect); override;
    function ToolBarRoom(Bar: TToolBar; out Room: TRect): Boolean; override;
    function BarDown(Form: TCustomForm): Integer; override;
    procedure FitCaption(Form: TCustomForm; Sized: Boolean); override;
    procedure Tabs(DC: HDC; Control: TCustomTabControl); override;
    procedure Button(DC: HDC; Control: TButton; const R: TRect; Hot, Pressed: Boolean); override;
    procedure Mark(DC: HDC; const R: TRect; Radio: Boolean; State: Integer; OnBar: Boolean = False); override;
    procedure GroupBox(DC: HDC; Control: TCustomGroupBox); override;
    procedure Grip(DC: HDC; const R: TRect; Ground: TColor); override;
    procedure Frame(DC: HDC; Control: TWinControl; const R: TRect; Active: Boolean); override;
  end;

function DwmSetWindowAttribute(Wnd: HWND; Attribute: DWORD; Value: Pointer; Size: DWORD): HRESULT; stdcall;
  external 'dwmapi.dll';
function DwmGetWindowAttribute(Wnd: HWND; Attribute: DWORD; Value: Pointer; Size: DWORD): HRESULT; stdcall;
  external 'dwmapi.dll';

// False: this Windows does not know the attribute
function SetDwmValue(Wnd: HWND; Attribute, Value: DWORD): Boolean;
begin
  Result := DwmSetWindowAttribute(Wnd, Attribute, @Value, SizeOf(Value)) = S_OK;
end;

// the opacities of what lies on Ground, and the ink they are of
function ShadeOn(Ground: TColor): PShades;
begin
  Result := @Shades[IsDark(Ground)];
end;

// of what is disabled on Ground
function GrayInk(Ground: TColor): TColor;
begin
  Result := Inked(Ground, ShadeOn(Ground).Gray);
end;

// of a title's text on Ground, and of the buttons beside it
function TitleInk(Ground: TColor; Active: Boolean): TColor;
begin
  Result := Inked(Ground, ShadeOn(Ground).Title[Active]);
end;

// a caption on Ground, in the themes with colours; grey while its control is disabled
function CaptionColor(Control: TControl; Ground: TColor): TColor;
begin
  if Control.Enabled then Result := TControlAccess(Control).Font.Color
  else Result := GrayInk(Ground);
end;

// Ground under the mouse: darker, a dark one lighter
function Hot(Ground: TColor; Opacity: Single = 1): TColor;
begin
  Result := Inked(Ground, HotShade * Opacity);
end;

// how much of the pixel X, Y is in the rectangle from 0, 0 to W, H with corners of the radius Size
function RoundPart(X, Y, W, H, Size: Integer): Single;
var
  DX, DY: Single;
begin
  Result := 0;
  if (X < 0) or (Y < 0) or (X >= W) or (Y >= H) then Exit;
  DX := Size - Min(X, W - 1 - X) - 0.5;
  DY := Size - Min(Y, H - 1 - Y) - 0.5;
  if (DX <= 0) or (DY <= 0) then Result := 1
  else Result := EnsureRange(Size + 0.5 - Sqrt(DX * DX + DY * DY), 0, 1);
end;

// the pixel X, Y from each corner of R
procedure CornerPixels(DC: HDC; const R: TRect; X, Y: Integer; Color: TColor);
begin
  SetPixelV(DC, R.Left + X, R.Top + Y, Color);
  SetPixelV(DC, R.Right - 1 - X, R.Top + Y, Color);
  SetPixelV(DC, R.Left + X, R.Bottom - 1 - Y, Color);
  SetPixelV(DC, R.Right - 1 - X, R.Bottom - 1 - Y, Color);
end;

// a DC with a new bitmap of W x H pixels, all 0
function PixelDC(W, H: Integer; out Bits: PPixels): HDC;
var
  Info: TBitmapInfo;
begin
  FillChar(Info, SizeOf(Info), 0);
  Info.bmiHeader.biSize := SizeOf(Info.bmiHeader);
  Info.bmiHeader.biWidth := W;
  Info.bmiHeader.biHeight := -H;
  Info.bmiHeader.biPlanes := 1;
  Info.bmiHeader.biBitCount := 32;
  Result := CreateCompatibleDC(0);
  SelectObject(Result, CreateDIBSection(Result, Info, DIB_RGB_COLORS, Pointer(Bits), 0, 0));
end;

// DC and the bitmap in it
procedure FreeWithBitmap(DC: HDC);
var
  Bmp: HBITMAP;
begin
  Bmp := GetCurrentObject(DC, OBJ_BITMAP);
  DeleteDC(DC);
  DeleteObject(Bmp);
end;

// DC's pixels, of a bitmap as large as R, seen by their opacity at R of the screen, in the window Wnd, which the mouse
// goes through; 0: it is made, of Owner's and hidden
procedure SetLayer(var Wnd: HWND; Owner: HWND; const R: TRect; DC: HDC; ExStyle: DWORD = 0);
const
  LayerStyle = $00080000 or WS_EX_TRANSPARENT or WS_EX_TOOLWINDOW or $08000000;   // layered, never active
var
  At, Zero: TPoint;
  Size: TSize;
begin
  if Wnd = 0 then
    Wnd := CreateWindowEx(LayerStyle or ExStyle, 'STATIC', nil, WS_POPUP or WS_DISABLED, 0, 0, 0, 0, Owner, 0,
      HInstance, nil);
  At := R.TopLeft;
  Zero := Point(0, 0);
  Size.cx := R.Right - R.Left;
  Size.cy := R.Bottom - R.Top;
  UpdateLayeredWindow(Wnd, 0, @At, @Size, DC, @Zero, 0, @ByOpacity, 2 {ULW_ALPHA});
end;

function IsTopmost(Wnd: HWND): Boolean;
begin
  Result := GetWindowLong(Wnd, GWL_EXSTYLE) and WS_EX_TOPMOST <> 0;
end;

procedure Put(Wnd, After: HWND; Flags: UINT = 0);
begin
  SetWindowPos(Wnd, After, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOOWNERZORDER or SWP_NOACTIVATE or Flags);
end;

// Wnd shown right over Form, with Owned over the windows Form owns too. Not by ShowWindow: with a window a form owns
// that brings the form too over all others, those of the program the user works in
procedure ShowOver(Wnd, Form: HWND; Owned: Boolean);
var
  Over: HWND;
begin
  Over := GetWindow(Form, GW_HWNDPREV);
  while (Over <> 0) and ((Over = Wnd) or Owned and (GetWindow(Over, GW_OWNER) = Form)) do
    Over := GetWindow(Over, GW_HWNDPREV);
  // after a topmost window it would be one itself
  if (Over = 0) or IsTopmost(Over) and not IsTopmost(Form) then Over := HWND_TOP;
  Put(Wnd, Over, SWP_SHOWWINDOW);
end;

const
  CornersSize = 2 * Radius;    // of a box of corners alone

var
  Corners: array of record     // CornersOf's
    Inside, Edge, Outside: TColor;
    DC: HDC;
  end;
  ArrowDC: HDC;                // TColorPainter.Arrow's
  ArrowSize: Integer;          // its bitmap's width and height
  ArrowBits: PPixels;

// a rounded box of corners alone in these colours, kept until the program ends
function CornersOf(Inside, Edge, Outside: TColor): HDC;
var
  I, X, Y: Integer;
  Bits: PPixels;
begin
  Inside := ColorToRGB(Inside);
  Edge := ColorToRGB(Edge);
  Outside := ColorToRGB(Outside);
  I := 0;
  while (I < Length(Corners)) and
    ((Corners[I].Inside <> Inside) or (Corners[I].Edge <> Edge) or (Corners[I].Outside <> Outside)) do Inc(I);
  if I = Length(Corners) then
  begin
    SetLength(Corners, I + 1);
    Corners[I].Inside := Inside;
    Corners[I].Edge := Edge;
    Corners[I].Outside := Outside;
    Corners[I].DC := PixelDC(CornersSize, CornersSize, Bits);
    for Y := 0 to CornersSize - 1 do
      for X := 0 to CornersSize - 1 do
        Bits[Y * CornersSize + X] := Swapped(Blend(
          Blend(Outside, Edge, RoundPart(X, Y, CornersSize, CornersSize, Radius)), Inside,
          RoundPart(X - 1, Y - 1, CornersSize - 2, CornersSize - 2, Radius - 1)));
  end;
  Result := Corners[I].DC;
end;

// R with rounded corners: Inside with an edge of Line px, on Outside
procedure RoundBox(DC: HDC; const R: TRect; Inside, Edge, Outside: TColor; Line: Integer);
var
  Box: HDC;
  Inner: TRect;

  procedure Corner(X, Y, FromX, FromY: Integer);
  begin
    BitBlt(DC, X, Y, Radius, Radius, Box, FromX, FromY, SRCCOPY);
  end;

begin
  if Line > 1 then
  begin
    // a full box, and in it one with the line's last pixel
    RoundBox(DC, R, Edge, Edge, Outside);
    Inner := R;
    InflateRect(Inner, 1 - Line, 1 - Line);
    RoundBox(DC, Inner, Inside, Edge, Edge);
    Exit;
  end;
  FillBox(DC, R, Inside, Edge);
  Box := CornersOf(Inside, Edge, Outside);
  Corner(R.Left, R.Top, 0, 0);
  Corner(R.Right - Radius, R.Top, Radius, 0);
  Corner(R.Left, R.Bottom - Radius, 0, Radius);
  Corner(R.Right - Radius, R.Bottom - Radius, Radius, Radius);
end;

// whether Ground is more than a grey
function HasColor(Ground: TColor): Boolean;
var
  R, G, B: Integer;
begin
  R := GetRValue(Ground);
  G := GetGValue(Ground);
  B := GetBValue(Ground);
  Result := Max(R, Max(G, B)) - Min(R, Min(G, B)) > 8;
end;

// a theme whose panes are other ones with a tint than without: a light one needs a colour for it, a dark one without
// it has white panes
function TakesTint(Ground: TColor): Boolean;
begin
  Result := IsDark(Ground) or HasColor(Ground);
end;

// the place of the theme Name in Palettes, -1 for none
function PaletteOf(const Name: string): Integer;
begin
  Result := High(Palettes);
  while (Result >= 0) and not SameText(Palettes[Result].Name, Name) do Dec(Result);
end;

procedure ThemeUi_GetThemes(Names: TStrings);
var
  I: Integer;
begin
  Names.BeginUpdate;
  Names.Clear;
  Names.Add(SystemName);
  for I := 0 to High(Palettes) do Names.Add(Palettes[I].Name);
  Names.EndUpdate;
end;

procedure ThemeUi_FillMenu(Item: TMenuItem; OnApplyTheme: TApplyThemeEvent; Settings: TThemeOptions);
const
  First: array[0..1] of string = ('Light', 'Dark');
var
  Place: Integer;

  procedure Insert(New: TMenuItem);
  begin
    Item.Insert(Place, New);
    Inc(Place);
  end;

  function Add(const Caption: string): TThemeItem;
  begin
    Result := TThemeItem.Create(Item);
    Result.Caption := Caption;
    Result.FOnApply := OnApplyTheme;
    Result.FGround := clNone;
    Insert(Result);
  end;

const
  Captions: array[TThemeOption] of string = ('Tinted panes', 'Themed message boxes', 'Window border');
var
  Names: TStringList;
  New: TThemeItem;
  Option: TThemeOption;
  I, P: Integer;
begin
  Place := 0;
  New := nil;
  Names := TStringList.Create;
  try
    ThemeUi_GetThemes(Names);
    Names.Delete(Names.IndexOf(SystemName));
    Names.Sort;
    for I := 0 to High(First) do Names.Move(Names.IndexOf(First[I]), I);
    Names.Add(SystemName);
    for I := 0 to Names.Count - 1 do
    begin
      New := Add(StringReplace(Names[I], cHotkeyPrefix, cHotkeyPrefix + cHotkeyPrefix, [rfReplaceAll]));
      with New do
      begin
        FTheme := Names[I];
        RadioItem := True;
        P := PaletteOf(FTheme);
        if P < 0 then Continue;
        FGround := Palettes[P].Ground;
        FAccent := Palettes[P].Accent;
      end;
    end;
    if ThemeMenus = nil then ThemeMenus := TList.Create;
    ThemeMenus.Add(New);
  finally
    Names.Free;
  end;
  if Settings <> [] then Insert(NewLine);
  for Option := Low(Option) to High(Option) do
    if Option in Settings then
      with Add(Captions[Option]) do
        FOption := Option;
end;

// Theme among the Palettes; without a Pane or a Menu with those made of its Ground
procedure AddPalette(Theme: TPalette);
const
  Panes: array[Boolean] of TColor = (clWhite, $282828);        // by IsDark
  Menus: array[Boolean] of TColor = (clWhite, $323232);
  PaneTints: array[Boolean] of Single = (0.1, PaneTint);
  MenuTints: array[Boolean] of Single = (0.04, PaneTint);
var
  Dark: Boolean;
  I, Part: Integer;
begin
  Theme.Name := Trim(Theme.Name);
  if (Theme.Name = '') or SameText(Theme.Name, SystemName) then
    raise Exception.CreateFmt('a theme needs a name, and one other than %s', [SystemName]);
  Dark := IsDark(Theme.Ground);
  // a dark one with a colour has all of it from its tint: TColorPainter.Create
  Part := Ord(not Dark or not HasColor(Theme.Ground));
  if Theme.Pane = clNone then Theme.Pane := Blend(Panes[Dark], Theme.Ground, PaneTints[Dark] * Part);
  if Theme.Menu = clNone then Theme.Menu := Blend(Menus[Dark], Theme.Ground, MenuTints[Dark] * Part);
  // one ink, black or white, is for all of them
  if (IsDark(Theme.Pane) <> Dark) or (IsDark(Theme.Menu) <> Dark) then
    raise Exception.Create('Pane and Menu have to be dark with a dark Ground, light with a light one');
  I := PaletteOf(Theme.Name);
  if I < 0 then
  begin
    I := Length(Palettes);
    SetLength(Palettes, I + 1);
  end;
  Palettes[I] := Theme;
  if SameText(Theme.Name, AskedTheme) then AskedTheme := '';
end;

procedure ThemeUi_AddTheme(const Name: string; Ground, Accent, Pane, Menu: TColor);
var
  Theme: TPalette;

  function Fixed(Color: TColor): TColor;
  begin
    if Color = clNone then Result := clNone else Result := ColorToRGB(Color);
  end;

begin
  Theme.Name := Name;
  Theme.Ground := ColorToRGB(Ground);
  Theme.Accent := ColorToRGB(Accent);
  Theme.Pane := Fixed(Pane);
  Theme.Menu := Fixed(Menu);
  Theme.Selection := clNone;
  Theme.OwnPane := Pane <> clNone;
  Theme.OwnMenu := Menu <> clNone;
  AddPalette(Theme);
end;

procedure AddStudioThemes;
var
  I: Integer;
  Theme: TPalette;
begin
  for I := Low(StudioThemes) to High(StudioThemes) do
  begin
    Theme := StudioThemes[I];
    Theme.Ground := Swapped(Theme.Ground);
    Theme.Accent := Swapped(Theme.Accent);
    Theme.Pane := Swapped(Theme.Pane);
    Theme.Menu := Swapped(Theme.Menu);
    if Theme.Selection <> clNone then Theme.Selection := Swapped(Theme.Selection);
    AddPalette(Theme);
  end;
end;

// the theme of a file, by the name of the file
procedure AddThemeFile(const FileName: string);
const
  Keys: array[0..3] of string = ('Ground', 'Accent', 'Pane', 'Menu');
var
  Lines: TStringList;
  Colors: array[0..3] of TColor;
  Line, Value: string;
  I, K, Color: Integer;
begin
  for K := 0 to High(Colors) do Colors[K] := clNone;
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(FileName);
    for I := 0 to Lines.Count - 1 do
    begin
      Line := Lines[I];
      {$IFNDEF UNICODE}
      if (I = 0) and (Copy(Line, 1, 3) = #$EF#$BB#$BF) then Delete(Line, 1, 3);      // the mark of UTF-8
      {$ENDIF}
      Line := Trim(Line);
      if (Line = '') or (Line[1] = ';') then Continue;
      K := High(Keys);
      while (K >= 0) and not SameText(Trim(Copy(Line, 1, Pos('=', Line) - 1)), Keys[K]) do Dec(K);
      if K < 0 then raise Exception.CreateFmt('line %d is none of Ground=, Accent=, Pane= and Menu=', [I + 1]);
      Value := Trim(Copy(Line, Pos('=', Line) + 1, MaxInt));
      if (Length(Value) <> 7) or (Value[1] <> '#') or not TryStrToInt('$' + Copy(Value, 2, 6), Color) then
        raise Exception.CreateFmt('line %d has no colour as #1E90FF', [I + 1]);
      Colors[K] := Swapped(Color);
    end;
  finally
    Lines.Free;
  end;
  if (Colors[0] = clNone) or (Colors[1] = clNone) then raise Exception.Create('Ground and Accent are needed');
  ThemeUi_AddTheme(ChangeFileExt(ExtractFileName(FileName), ''), Colors[0], Colors[1], Colors[2], Colors[3]);
end;

function ThemeUi_AddThemes(const Folder: string): string;
var
  Path: string;
  Found: TSearchRec;
  Code: Integer;
begin
  Result := '';
  Path := IncludeTrailingPathDelimiter(Folder);
  Code := FindFirst(Path + '*.ini', faAnyFile and not faDirectory, Found);
  if Code <> 0 then Exit;
  while Code = 0 do
  begin
    try
      AddThemeFile(Path + Found.Name);
    except
      on E: Exception do
      begin
        if Result <> '' then Result := Result + sLineBreak;
        Result := Result + Found.Name + ': ' + E.Message;
      end;
    end;
    Code := FindNext(Found);
  end;
  FindClose(Found);
end;

{ TColorPainter }

constructor TColorPainter.Create(const Palette: TPalette);
const
  PaneTints: array[Boolean] of Single = (LightPaneTint, PaneTint);     // by FDark
  MenuTints: array[Boolean] of Single = (LightMenuTint, PaneTint);
begin
  inherited Create(Palette.Name);
  Ground := Palette.Ground;
  FTinted := PanesTinted and TakesTint(Ground);
  // without it a dark one has white panes
  FDark := IsDark(Ground) and FTinted;
  FWhite := not FTinted;
  Shade := Shades[FDark];
  Gutter := 30;
  TextX := 29;
  LineX := 2;
  LineRoom := 2;
  ArrowRoom := 28;
  KeyRoom := 7;
  BoxInset := 1;
  MenuPad := 1;
  BoxStrong := False;
  CheckBoxed := False;
  CheckHeight := 12;
  CheckInset := 5;            // a square round the image, clear of the text
  RowIndent := 4;
  ItemPad := 9;
  LineHeight := 5;
  BarPadX := 8;
  BarPadY := 7;
  BarGap := 4;
  GrayInactive := False;
  ThemeArrows := False;
  PressedStrong := False;
  ButtonGap := 1;
  ComboHeight := ButtonSize;
  Separator := SeparatorSize;
  StatusLines := False;
  FrameWidth := 2;            // the line and the corners' inner pixels
  OwnControls := True;
  Pane := Palette.Pane;
  Accent := Palette.Accent;
  BarAccent := Palette.Accent;
  MenuColor := Palette.Menu;
  if FTinted and HasColor(Ground) then
  begin
    if not Palette.OwnPane then Pane := Blend(Pane, Ground, PaneTints[FDark]);
    if not Palette.OwnMenu then MenuColor := Blend(MenuColor, Ground, MenuTints[FDark]);
  end
  else if IsDark(Ground) <> FDark then
  begin
    // the theme's own are for the dark, its accent colour is a light one
    Pane := clWhite;
    MenuColor := clWhite;
    if HasColor(Ground) then Accent := Ground else Accent := Blend(Accent, clBlack, 0.4);
  end;
  with Layers[IsDark(Ground), HasColor(Ground)] do
  begin
    BarGround := Blend(Ground, Color, Bar / 255);
    ArrowColor := Inked(BarGround, KeyText / 255);
  end;
  KeyShade := Layers[FDark, HasColor(Ground)].KeyText / 255;
  SetTints;
  SetSysColors(Palette.Selection);
  if FDark then
  begin
    Shade.Frame := Tint(Shade.Frame);
    Shade.TabEdge := Tint(Shade.TabEdge);
    Shade.TabUpper := Tint(Shade.TabUpper);
    Shade.TabLower := Tint(Shade.TabLower);
  end;
  // a grey line would stand out from the theme's colour
  if HasColor(Ground) then
  begin
    Shade.Frame := Blend(Pane, Accent, FrameTint);
    Shade.TabEdge := Shade.Frame;
  end;
  HeaderColor := Blend(clWindow, Ground, 0.4);
  if FTinted and not FDark then
  begin
    Shade.TabUpper := Blend(clWindow, Ground, 0.3);
    Shade.TabLower := Blend(clWindow, Ground, 0.45);
  end
  else if FWhite then
  begin
    // white panes have white headers and tabs: lines alone part them from the rows and the page
    HeaderColor := clWindow;
    Shade.TabUpper := clWindow;
    Shade.TabLower := clWindow;
  end;
  FrameColor := Shade.Frame;
  KeyColor := Blend(MenuColor, Shade.Ink, KeyShade);
  BarColor := Ground;
  StatusGround := Blend(Ground, clBlack, ShadeOn(Ground).Status);
  TextColor := Blend(MenuColor, Shade.Ink, Shade.Text);
  GrayColor := Blend(MenuColor, Shade.Ink, Shade.Gray);
  BarTextColor := Inked(Ground, ShadeOn(Ground).Text);
  BarGrayColor := GrayInk(Ground);
  if FDark then DisabledColor := Blend(Pane, clBlack, 0.15)
  else if FTinted then DisabledColor := Blend(Pane, Ground, 0.4);
end;

// Tints by the pane's colour: Windows' dark ground becomes it, white stays white, black black. In a light theme white
// becomes it when it has a tint, else all stay as they are
procedure TColorPainter.SetTints;
var
  I, K, Own: Integer;
begin
  for K := 0 to 2 do
  begin
    Own := (ColorToRGB(Pane) shr (8 * K)) and $FF;
    for I := 0 to 255 do
      if not FDark then
        if FTinted then Tints[K, I] := I * Own div 255 else Tints[K, I] := I
      else if I < WindowsGround then Tints[K, I] := I * Own div WindowsGround
      else Tints[K, I] := Own + (I - WindowsGround) * (255 - Own) div (255 - WindowsGround);
  end;
end;

// Windows' colours: that of what is selected; in a dark theme, and in a light one with a tint, also the surfaces of the
// theme, the texts, and what is drawn raised or sunken between
procedure TColorPainter.SetSysColors(Selection: TColor);
const
  Selected: array[Boolean] of Single = (0.3, 0.4);   // how much of the accent colour, by FDark
begin
  if (Selection = clNone) or not FDark then Selection := Blend(Pane, Accent, Selected[FDark]);
  TakeColor([COLOR_HIGHLIGHT, 29 {COLOR_MENUHILIGHT}], Selection);
  TakeColor([COLOR_HIGHLIGHTTEXT], Shade.Ink);
  if FWhite then Exit;
  TakeColor([COLOR_WINDOW], Pane);
  TakeColor([COLOR_BTNFACE, COLOR_SCROLLBAR, COLOR_BACKGROUND, COLOR_APPWORKSPACE, COLOR_ACTIVECAPTION,
    COLOR_INACTIVECAPTION, COLOR_ACTIVEBORDER, COLOR_INACTIVEBORDER, 27, 28 {COLOR_GRADIENT...}], Ground);
  TakeColor([COLOR_MENU, COLOR_INFOBK, 30 {COLOR_MENUBAR}], MenuColor);
  TakeColor([COLOR_WINDOWTEXT, COLOR_BTNTEXT, COLOR_MENUTEXT, COLOR_INFOTEXT, COLOR_CAPTIONTEXT], Shade.Ink);
  TakeColor([COLOR_GRAYTEXT, COLOR_INACTIVECAPTIONTEXT], Blend(Pane, Shade.Ink, $8B / 255));      // TextFillTertiary
  TakeColor([COLOR_BTNSHADOW], Blend(Pane, Shade.Ink, 0.3));
  TakeColor([COLOR_3DDKSHADOW, COLOR_WINDOWFRAME], Blend(Pane, Shade.Ink, 0.45));
  if FDark then TakeColor([COLOR_BTNHIGHLIGHT, COLOR_3DLIGHT], Blend(Pane, clWhite, 0.08))
  else TakeColor([COLOR_BTNHIGHLIGHT, COLOR_3DLIGHT], clWhite);
  if FDark then TakeColor([26 {COLOR_HOTLIGHT}], $FFEB99);           // HyperlinkFillPrimary
end;

destructor TColorPainter.Destroy;
var
  I: Integer;
begin
  if FIcon <> 0 then DestroyIcon(FIcon);
  for I := 0 to High(FMarks) do FreeWithBitmap(FMarks[I].DC);
  inherited Destroy;
end;

function TColorPainter.IsDialog(Form: TCustomForm): Boolean;
begin
  Result := (TFormAccess(Form).BorderStyle = bsDialog) or (fsModal in Form.FormState);
end;

procedure TColorPainter.Adapt(Form: TCustomForm; Control: TControl);
begin
  if Control is TToolBar then
  begin
    GiveColor(Control, BarGround);
    if not TToolBar(Control).ShowCaptions then
      GiveSize(Control, Point(ScaledFor(Control, ButtonSize + 2 * ButtonGap), ScaledFor(Control, ButtonSize)));
  end
  else if Control is TStatusBar then
  begin
    GiveColor(Control, StatusGround);
    GiveInk(Control, clWhite);
    GiveSize(Control, Point(1, ScaledFor(Control, StatusHeight)));
  end
  else if Control is TCustomTreeView then
    GiveStyle(Control, 0)      // without lines
  // its page is drawn so by Tabs
  else if Control is TTabSheet then
    GiveColor(Control, clWindow)
  else if (TControlAccess(Control).Color = clBtnFace) and
    ((Control = Form) or not TControlAccess(Control).ParentColor) then
    // a panel with a frame is a pane
    if (Control is TCustomPanel) and (TPanelAccess(Control).BorderStyle = bsSingle) then
      GiveColor(Control, Pane)
    // on white panes a field that is grey to say that it is read only stays so, as in System
    else if not (FWhite and (Control is TCustomEdit)) then
      if IsDialog(Form) then GiveColor(Control, clWindow) else GiveColor(Control, Ground);
  if (Control = Form) and Form.HandleAllocated then
  begin
    TakeTitle(Form);
    PaintTitle(Form, GetActiveWindow = Form.Handle);
  end;
end;

function TitleRowOf(Form: TCustomForm): TTitleRow;
begin
  Result := TTitleRow(PartOf(Form, TTitleRow));
end;

function CaptionOf(Form: TCustomForm): TDialogCaption;
begin
  Result := TDialogCaption(PartOf(Form, TDialogCaption));
end;

// the accent colour Name of Windows' settings when its user has chosen it for title bars and borders, else Default
function ChosenAccent(Name: PChar; Default: DWORD): DWORD;
var
  Key: HKEY;

  function Value(Name: PChar): DWORD;
  var
    Size: DWORD;
  begin
    Size := SizeOf(Result);
    if RegQueryValueEx(Key, Name, nil, nil, @Result, @Size) <> ERROR_SUCCESS then Result := 0;
  end;

begin
  Result := Default;
  if RegOpenKeyEx(HKEY_CURRENT_USER, 'Software\Microsoft\Windows\DWM', 0, KEY_QUERY_VALUE, Key) <> ERROR_SUCCESS then
    Exit;
  if (Value('ColorPrevalence') = 1) and (Value(Name) <> 0) then Result := Value(Name) and $FFFFFF;
  RegCloseKey(Key);
end;

// the title bar of Wnd (Windows 11; others refuse it), its text grey while the window is not active, and Windows' line
// round the window, or none. Round a window without a frame of Windows', as a dialog with its caption drawn here,
// Windows' default is grey, active or not
procedure TColorPainter.ColorTitle(Wnd: HWND; Color: TColor; Active: Boolean);
var
  Line: DWORD;
begin
  Color := ColorToRGB(Color);
  FTitleColored := SetDwmValue(Wnd, DWMWA_CAPTION_COLOR, Color);
  SetDwmValue(Wnd, DWMWA_TEXT_COLOR, TitleInk(Color, Active));
  if not WindowBorder then Line := DWMWA_COLOR_NONE
  else if Active and (GetWindowLong(Wnd, GWL_STYLE) and (WS_CAPTION or WS_THICKFRAME) = 0) then
    Line := ChosenAccent('AccentColor', DWMWA_COLOR_DEFAULT)
  else Line := DWMWA_COLOR_DEFAULT;
  SetDwmValue(Wnd, DWMWA_BORDER_COLOR, Line);
end;

procedure TColorPainter.PaintTitle(Form: TCustomForm; Active: Boolean);
begin
  if Form.Parent = nil then ColorTitle(Form.Handle, Ground, Active);
end;

// a task dialog's title bar is as the other title bars where the panes have a tint, else of one colour with its upper
// panel, as a dialog's caption is
procedure TColorPainter.TaskMessage(Wnd: HWND; Msg: UINT; WParam: WPARAM);
var
  Color: TColor;
begin
  if (Msg <> WM_CREATE) and (Msg <> WM_NCACTIVATE) then Exit;
  if LargeCaptions and (FWhite or not HasColor(Ground)) then Color := clWindow else Color := Ground;
  if (Msg = WM_CREATE) and IsDark(Color) then SetDwmValue(Wnd, DWMWA_USE_IMMERSIVE_DARK_MODE, 1);
  ColorTitle(Wnd, Color, WParam <> 0);
end;

// Form's window has all of the styles Has and none of the styles HasNot
function StylesAre(Form: TCustomForm; Has, HasNot: Longint): Boolean;
begin
  Result := Form.HandleAllocated and (GetWindowLong(Form.Handle, GWL_STYLE) and (Has or HasNot) = Has);
end;

// Form is without Windows' title bar, its menu bar in the title's place (TakeTitle)
function TColorPainter.HasTitleRow(Form: TCustomForm): Boolean;
begin
  Result := (BarLead > 0) and (Form.Parent = nil) and (Form.Menu <> nil) and
    StylesAre(Form, WS_THICKFRAME, WS_CAPTION) and (TitleRowOf(Form) <> nil);
end;

// Form is a dialog without Windows' title bar and frame (TakeCaption)
function TColorPainter.HasCaption(Form: TCustomForm): Boolean;
begin
  Result := StylesAre(Form, 0, WS_CAPTION or WS_THICKFRAME) and (CaptionOf(Form) <> nil);
end;

// Form's title is drawn here, not by Windows
function OwnTitle(Form: TCustomForm): Boolean;
begin
  Result := (Painter is TColorPainter) and
    (TColorPainter(Painter).HasTitleRow(Form) or TColorPainter(Painter).HasCaption(Form));
end;

// nil: Form has no TThemeUiCaptionButtons
function CaptionBarOf(Form: TCustomForm): TCaptionBar;
begin
  Result := TCaptionBar(PartOf(Form, TCaptionBar));
end;

procedure ShowCaptionBar(Form: TCustomForm);
var
  Bar: TCaptionBar;
begin
  Bar := CaptionBarOf(Form);
  if Bar <> nil then Bar.Place;
end;

// the mouse is on the button Hit of Form's title
function IsTitleHot(Form: TCustomForm; Hit: Integer): Boolean;
begin
  Result := (TitleMouse.Wnd = Form.Handle) and (TitleMouse.Hot = Hit);
end;

procedure SetTitleMouse(Form: TCustomForm; Hot, Down: Integer);
begin
  if Hot <> 0 then TrackLeave(Form.Handle);
  if IsTitleHot(Form, Hot) and (TitleMouse.Down = Down) then Exit;
  TitleMouse.Wnd := Form.Handle;
  TitleMouse.Hot := Hot;
  TitleMouse.Down := Down;
  if OwnTitle(Form) then TColorPainter(Painter).PaintTitleMouse(Form) else CaptionBarOf(Form).StartFade;
end;

// The mouse on the buttons of Form's title that are drawn here: the TThemeUiCaptionButtons, and in a title of our own
// those for Windows' commands. True: Windows gets nothing of it
function TakeTitleMouse(Form: TCustomForm; var Message: TMessage): Boolean;
var
  Hit: Integer;
  Command: WPARAM;
  Button: TThemeUiCaptionButton;
  Clicked: Boolean;
begin
  Hit := 0;
  Button := nil;
  if Message.Msg <> WM_NCMOUSELEAVE then
    case Message.WParam of
      HTCLOSE, HTMAXBUTTON, HTMINBUTTON:
        if OwnTitle(Form) then Hit := Message.WParam;
      CaptionHit..CaptionHit + $FF:
        begin
          Hit := Message.WParam;
          Button := CaptionBarOf(Form)[Hit - CaptionHit];
        end;
    end;
  Result := Hit <> 0;
  if Result then Message.Result := 0;
  if (Button <> nil) and not Button.Enabled then Hit := 0;
  case Message.Msg of
    WM_NCMOUSEMOVE:
      if GetKeyState(VK_LBUTTON) < 0 then SetTitleMouse(Form, Hit, TitleMouse.Down) else SetTitleMouse(Form, Hit, 0);
    WM_NCMOUSELEAVE:
      SetTitleMouse(Form, 0, TitleMouse.Down);
    WM_NCLBUTTONDOWN, WM_NCLBUTTONDBLCLK:
      if (Hit <> 0) and ((Button = nil) or Button.TakesPress) then SetTitleMouse(Form, Hit, Hit);
    WM_NCLBUTTONUP:
      if Hit <> 0 then
      begin
        Clicked := TitleMouse.Down = Hit;
        SetTitleMouse(Form, Hit, 0);
        if not Clicked then Exit;
        if Button <> nil then
        begin
          Button.Click;              // can free the form
          Exit;
        end;
        if Hit = HTCLOSE then Command := SC_CLOSE
        else if Hit = HTMINBUTTON then Command := SC_MINIMIZE
        else if IsZoomed(Form.Handle) then Command := SC_RESTORE
        else Command := SC_MAXIMIZE;
        PostMessage(Form.Handle, WM_SYSCOMMAND, Command, 0);
      end;
  end;
end;

// of the frame by which a window is sized, with what Windows has round it since Vista, on the monitor that has Area
function SizeFrame(const Area: TRect): Integer;
var
  Dpi: Integer;
begin
  Dpi := DpiAt(CenterPoint(Area));
  Result := MetricAt(SM_CXSIZEFRAME, Dpi) + MetricAt(SM_CXPADDEDBORDER, Dpi);
end;

// Form's window with this Style, Width x Height px: its limits are as much larger or smaller
procedure ResizeWindow(Form: TCustomForm; Style: Longint; Width, Height: Integer);
begin
  with TFormAccess(Form).Constraints do
  begin
    if MinWidth > 0 then MinWidth := MinWidth + Width - Form.Width;
    if MinHeight > 0 then MinHeight := MinHeight + Height - Form.Height;
  end;
  SetWindowLong(Form.Handle, GWL_STYLE, Style);
  SetWindowPos(Form.Handle, 0, 0, 0, Width, Height,
    SWP_FRAMECHANGED or SWP_NOMOVE or SWP_NOZORDER or SWP_NOACTIVATE);
end;

// Form's window as Windows has it, without what a theme with colours had it look like, and as large inside as it is
procedure TThemePainter.TakeWindow(Form: TCustomForm);
const
  Colors: array[0..2] of DWORD = (DWMWA_CAPTION_COLOR, DWMWA_TEXT_COLOR, DWMWA_BORDER_COLOR);
var
  Row: TTitleRow;
  Caption: TDialogCaption;
  Frame: Integer;
  C: TRect;
  I: Integer;
  Style: Longint;
begin
  if Form.Parent <> nil then Exit;
  SetDwmValue(Form.Handle, DWMWA_USE_IMMERSIVE_DARK_MODE, 0);
  for I := 0 to High(Colors) do SetDwmValue(Form.Handle, Colors[I], DWMWA_COLOR_DEFAULT);
  Row := TitleRowOf(Form);
  Caption := CaptionOf(Form);
  if (Row = nil) and (Caption = nil) then Exit;
  Windows.GetClientRect(Form.Handle, C);
  Style := GetWindowLong(Form.Handle, GWL_STYLE) or WS_CAPTION;
  if TFormAccess(Form).BorderStyle = bsSizeable then Style := Style or WS_THICKFRAME;
  if Caption <> nil then
  begin
    Caption.Free;
    SetDwmValue(Form.Handle, DWMWA_WINDOW_CORNER_PREFERENCE, DWMWCP_DEFAULT);
    if Assigned(FrameForDpi) then
      FrameForDpi(C, Style, False, GetWindowLong(Form.Handle, GWL_EXSTYLE), ThemeUi_DpiOf(Form.Handle))
    else
      AdjustWindowRectEx(C, Style, False, GetWindowLong(Form.Handle, GWL_EXSTYLE));
    ResizeWindow(Form, Style, C.Right - C.Left, C.Bottom - C.Top);
    Exit;
  end;
  Row.Free;
  SetWindowLong(Form.Handle, GWL_STYLE, Style);
  if IsZoomed(Form.Handle) then
  begin
    // as Windows places a maximized window: its frame is off the screen
    C := Screen.MonitorFromWindow(Form.Handle).WorkareaRect;
    Frame := SizeFrame(C);
    InflateRect(C, Frame, Frame);
    SetWindowPos(Form.Handle, 0, C.Left, C.Top, C.Right - C.Left, C.Bottom - C.Top,
      SWP_FRAMECHANGED or SWP_NOZORDER or SWP_NOACTIVATE);
  end
  else
    NewBorder(Form);
end;

function TThemePainter.IsTitleLate(Form: TCustomForm): Boolean;
begin
  Result := False;
end;

procedure TThemePainter.FitTitle(Form: TCustomForm);
begin
end;

// a title row goes with a menu: see TakeTitle
function TColorPainter.IsTitleLate(Form: TCustomForm): Boolean;
begin
  Result := FTitleColored and (Form.Parent = nil) and (TFormAccess(Form).BorderStyle = bsSizeable) and
    not (csDestroying in Form.ComponentState) and not IsDialog(Form) and (CaptionOf(Form) = nil) and
    ((Form.Menu <> nil) <> (TitleRowOf(Form) <> nil));
end;

procedure TColorPainter.FitTitle(Form: TCustomForm);
begin
  if Form.Menu <> nil then TakeTitle(Form)
  else
  begin
    inherited TakeWindow(Form);
    TakeWindow(Form);
  end;
  PaintAll(Form.Handle);
  ShowCaptionBar(Form);
end;

// its title bar in the theme's colours, and the line round it
procedure TColorPainter.TakeWindow(Form: TCustomForm);
begin
  SetDwmValue(Form.Handle, DWMWA_USE_IMMERSIVE_DARK_MODE, Ord(IsDark(Ground)));
  PaintTitle(Form, GetActiveWindow = Form.Handle);
end;

// Form's window without the frame that Windows draws for these styles
procedure CutStyles(Form: TCustomForm; Styles: Longint);
begin
  SetWindowLong(Form.Handle, GWL_STYLE, GetWindowLong(Form.Handle, GWL_STYLE) and not Styles);
end;

// the title row's places, once a form has one
procedure TColorPainter.TakeTitleSizes;
begin
  if BarLead > 0 then Exit;
  BarLead := TitleLead;
  BarRise := TitleRise;
  BarSink := TitleSink;
  BarDrop := TitleSink + BarGap;
  BarGap := 0;
end;

// A dialog's caption in the place of Windows' title bar and frame, in Windows 11 only: it alone gives a window without
// them round corners, and a shadow and a line with those. The caption is no part of the client area, which stays as
// large as it is: the form does not know of it
procedure TColorPainter.TakeCaption(Form: TCustomForm);
var
  C: TRect;
  I, Left, Least: Integer;
  Caption: TDialogCaption;
begin
  if not (TFormAccess(Form).BorderStyle in [bsDialog, bsSizeable]) or
    not SetDwmValue(Form.Handle, DWMWA_WINDOW_CORNER_PREFERENCE, DWMWCP_ROUND) then Exit;
  Windows.GetClientRect(Form.Handle, C);
  Left := MaxInt;
  for I := 0 to Form.ControlCount - 1 do
    if Form.Controls[I].Visible and (Form.Controls[I].Left > 0) then Left := Min(Left, Form.Controls[I].Left);
  Least := ScaledFor(Form, CaptionLeft);
  if Left = MaxInt then Left := Least;
  Caption := TDialogCaption.Create(Form);
  Caption.FDpi := LaidOutFor(Form);
  Caption.FLeft := Max(Left, Least) + ScaledFor(Form, 1);
  Caption.FRoom := Max(Least - Left, 0);
  SizeCaption(Form, C.Right, C.Bottom);
end;

// Form, a dialog with the caption drawn here, as large as its client area of Width x Height px needs it
procedure TColorPainter.SizeCaption(Form: TCustomForm; Width, Height: Integer);
var
  Caption: TDialogCaption;
begin
  Caption := CaptionOf(Form);
  ResizeWindow(Form, GetWindowLong(Form.Handle, GWL_STYLE) and not (WS_CAPTION or WS_THICKFRAME),
    Width + 2 * (Caption.AtNow(Caption.FRoom) + TitleSize(Form, 1)),
    Height + TitleSize(Form, CaptionHeight) + TitleSize(Form, 1));
end;

// The caption is as much larger or smaller as the dialog. A window scaled before it was seen has the size the VCL gave
// it for its client area and the frame Windows would draw for its style: it does not know of the caption
procedure TColorPainter.FitCaption(Form: TCustomForm; Sized: Boolean);
var
  R: TRect;
begin
  if not HasCaption(Form) then Exit;
  if Sized then
  begin
    NewBorder(Form);
    Exit;
  end;
  R := Rect(0, 0, 0, 0);
  if Assigned(FrameForDpi) then
    FrameForDpi(R, GetWindowLong(Form.Handle, GWL_STYLE), False, GetWindowLong(Form.Handle, GWL_EXSTYLE),
      ThemeUi_DpiOf(Form.Handle));
  SizeCaption(Form, Form.Width - (R.Right - R.Left), Form.Height - (R.Bottom - R.Top));
end;

// The form's title bar gives its place to a TTitleRow, in Windows 11 only (an older one refuses the title's colour).
// The menu bar stays Windows' own, with its keys and menus: without WS_CAPTION it is at the top, under the frame. The
// client area lies over both (WM_NCCALCSIZE), or Windows would paint the frame over the row
procedure TColorPainter.TakeTitle(Form: TCustomForm);
begin
  if (Form.Parent <> nil) or (TitleRowOf(Form) <> nil) or (CaptionOf(Form) <> nil) then Exit;
  if IsDialog(Form) then
  begin
    if LargeCaptions then TakeCaption(Form);
    Exit;
  end;
  if (Form.Menu = nil) or (TFormAccess(Form).BorderStyle <> bsSizeable) then Exit;
  if not SetDwmValue(Form.Handle, DWMWA_CAPTION_COLOR, ColorToRGB(TFormAccess(Form).Color)) then Exit;
  TakeTitleSizes;
  with TTitleRow.Create(Form) do
  begin
    Top := -1;                // over the tool bar
    Height := TitleSize(Form, TitleRise + TitleRoom);
    Align := alTop;
    Parent := Form;
  end;
  // with this CutTitle makes the room for it, else as the form is shown
  if not IsWindowVisible(Form.Handle) then Exit;
  TakeMenu(Form);
  SetWindowPos(Form.Handle, 0, 0, 0, 0, 0,
    SWP_SHOWWINDOW or SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE);
end;

// Form, which has a title row, or a caption and a window made anew, is about to be shown at Place. The title row's not
// before that: the VCL would take over the state of the hidden window, which can still be the maximized one of the form
// file
procedure TColorPainter.CutTitle(Form: TCustomForm; var Place: TWindowPos);
var
  R: TRect;
begin
  Place.flags := Place.flags or SWP_FRAMECHANGED;
  if CaptionOf(Form) <> nil then
  begin
    CutStyles(Form, WS_CAPTION or WS_THICKFRAME);
    SetDwmValue(Form.Handle, DWMWA_WINDOW_CORNER_PREFERENCE, DWMWCP_ROUND);
    Exit;
  end;
  CutStyles(Form, WS_CAPTION);
  if not IsZoomed(Form.Handle) or (Place.flags and (SWP_NOMOVE or SWP_NOSIZE) = 0) then Exit;
  // maximized with its title bar already: TitleMessage places it anew
  GetWindowRect(Form.Handle, R);
  Place.x := R.Left;
  Place.y := R.Top;
  Place.cx := R.Right - R.Left;
  Place.cy := R.Bottom - R.Top;
  Place.flags := Place.flags and not (SWP_NOMOVE or SWP_NOSIZE);
end;

procedure TTitleRow.Paint;
var
  Form: TCustomForm;
  W, C: TRect;
  Saved: Integer;
begin
  Form := TCustomForm(Owner);
  C := ClientPlace(Form.Handle, W);
  Saved := SaveDC(Canvas.Handle);
  MoveWindowOrg(Canvas.Handle, -C.Left, -C.Top);
  TColorPainter(Painter).DrawTitleRow(Form, Canvas.Handle);
  RestoreDC(Canvas.Handle, Saved);
end;

// where Form's menu bar has its item Index, from the window's corner
function BarItemPlace(Form: TCustomForm; Index: Integer; out R: TRect): Boolean;
var
  W: TRect;
begin
  Result := GetMenuItemRect(Form.Handle, GetMenu(Form.Handle), Index, R);
  GetWindowRect(Form.Handle, W);
  OffsetRect(R, -W.Left, -W.Top);
end;

// Size at the DPI of Form, for its title row, which is beside Windows' menu bar; a dialog's caption goes by what the
// dialog is laid out for, as the VCL can leave that as it is
function TColorPainter.TitleSize(Form: TCustomForm; Size: Integer): Integer;
begin
  if CaptionOf(Form) <> nil then Result := ScaledFor(Form, Size)
  else Result := ThemeUi_AtDpi(Size, ThemeUi_DpiOf(Form.Handle));
end;

// how thick the line is that Windows draws round Wnd, over what is at its edge
function FrameLine(Wnd: HWND): Integer;
begin
  if DwmGetWindowAttribute(Wnd, DWMWA_VISIBLE_FRAME_BORDER_THICKNESS, @Result, SizeOf(Result)) <> S_OK then Result := 1;
end;

// where the buttons of Form's title end, which begin at the top of Row
function TColorPainter.ButtonsBottom(Form: TCustomForm; const Row: TRect): Integer;
begin
  if HasCaption(Form) then Result := TitleSize(Form, CaptionButtons) else Result := Row.Bottom;
end;

function TColorPainter.BarDown(Form: TCustomForm): Integer;
var
  Row, Items, Item: TRect;
begin
  Result := 0;
  if (Form = nil) or not HasTitleRow(Form) or not BarItemPlace(Form, 0, Item) then Exit;
  TitlePlaces(Form, Row, Items);
  Result := Items.Top + TitleSize(Form, BarRise) - Item.Top;
end;

// the title row and, in it, the boxes of the menu bar's items with the room before them, from the window's corner; a
// dialog's caption, without items: Items tells where the buttons are. Items is in the middle of what is seen of the
// buttons, whose top is under the line round the window
procedure TColorPainter.TitlePlaces(Form: TCustomForm; out Row, Items: TRect);
var
  W, C, Last: TRect;
  Down: Integer;
begin
  C := ClientPlace(Form.Handle, W);
  if HasCaption(Form) then
  begin
    Row := Rect(0, 0, W.Right, C.Top);
    Items := Rect(-TitleSize(Form, BarLead), TitleSize(Form, TitleRoom), 0,
      TitleSize(Form, CaptionButtons) - TitleSize(Form, TitleRoom));
  end
  else if BarItemPlace(Form, 0, Items) and BarItemPlace(Form, GetMenuItemCount(GetMenu(Form.Handle)) - 1, Last) then
  begin
    Items.Right := Last.Right;
    Dec(Items.Top, TitleSize(Form, BarRise));
    Inc(Items.Bottom, TitleSize(Form, BarSink));
  end
  else
    Items := Rect(C.Left, 0, C.Left + TitleSize(Form, BarLead), 0);
  if not HasCaption(Form) then Row := Rect(C.Left, 0, C.Right, Items.Bottom + TitleSize(Form, TitleRoom));
  if Items.Bottom <= 0 then Exit;
  Down := ButtonsBottom(Form, Row) - Items.Top - Items.Bottom;
  if WindowBorder and not IsZoomed(Form.Handle) then Inc(Down, FrameLine(Form.Handle));
  // half a pixel goes up: a text has its odd one at the top
  OffsetRect(Items, 0, (Down - Down and 1) div 2);
end;

// how many of TitleButtons Form has
function TitleButtonCount(Form: TCustomForm): Integer;
begin
  if CaptionOf(Form) = nil then Result := Length(TitleButtons)
  else Result := 1 + Ord((TFormAccess(Form).BorderStyle = bsSizeable) and
    (biMaximize in TFormAccess(Form).BorderIcons));
end;

// the edge or corner of Form, W x H px, at which the mouse at X, Y sizes it, as WM_NCHITTEST tells it; 0: at none
function EdgeHit(Form: TCustomForm; X, Y, W, H: Integer): Integer;
const
  Hits: array[-1..1, -1..1] of Integer = ((HTTOPLEFT, HTTOP, HTTOPRIGHT), (HTLEFT, 0, HTRIGHT),
    (HTBOTTOMLEFT, HTBOTTOM, HTBOTTOMRIGHT));
var
  Edge: Integer;
begin
  Result := 0;
  Edge := ScaledFor(Form, SizeEdge);
  if (TFormAccess(Form).BorderStyle = bsSizeable) and not IsZoomed(Form.Handle) then
    Result := Hits[Ord(Y >= H - Edge) - Ord(Y < Edge), Ord(X >= W - Edge) - Ord(X < Edge)];
end;

// The arrows at a dialog's edge, Hit as WM_NCHITTEST tells it: Windows shows them on a window with WS_THICKFRAME alone.
// False: it is at none
function ShowEdgeCursor(Hit: Integer): Boolean;
const
  Cursors: array[HTLEFT..HTBOTTOMRIGHT] of PChar = (IDC_SIZEWE, IDC_SIZEWE, IDC_SIZENS, IDC_SIZENWSE, IDC_SIZENESW,
    IDC_SIZENS, IDC_SIZENESW, IDC_SIZENWSE);
begin
  Result := (Hit >= HTLEFT) and (Hit <= HTBOTTOMRIGHT);
  if Result then Windows.SetCursor(LoadCursor(0, Cursors[Hit]));
end;

// what is at X, Y of the screen in the title row or a dialog's caption, or at its edges, as WM_NCHITTEST tells it; 0:
// none of it
function TColorPainter.TitleHit(Form: TCustomForm; X, Y: Integer): Integer;
var
  W, Row, Items: TRect;
  I: Integer;
  Bar: TCaptionBar;
begin
  Result := 0;
  GetWindowRect(Form.Handle, W);
  Dec(X, W.Left);
  Dec(Y, W.Top);
  if HasCaption(Form) then Result := EdgeHit(Form, X, Y, W.Right - W.Left, W.Bottom - W.Top)
  else if not IsZoomed(Form.Handle) and (Y < MetricAt(SM_CYSIZEFRAME, ThemeUi_DpiOf(Form.Handle))) then
    Result := HTTOP;
  TitlePlaces(Form, Row, Items);
  if not PtInRect(Row, Point(X, Y)) then
  begin
    if not HasCaption(Form) then Result := 0;
    Exit;
  end;
  if Result <> 0 then Exit;
  Bar := CaptionBarOf(Form);
  if Bar <> nil then Result := Bar.HitAt(X, Y);
  if Result <> 0 then Exit;
  I := (Row.Right - 1 - X) div TitleSize(Form, TitleButtonWidth);
  if (I < TitleButtonCount(Form)) and (Y < ButtonsBottom(Form, Row)) then Result := TitleButtons[I]
  else if X < Items.Left + TitleSize(Form, BarLead) then Result := HTSYSMENU
  else if X < Items.Right then Result := HTMENU
  else Result := HTCAPTION;
end;

// Form's TThemeUiCaptionButtons laid out beside the buttons for Windows' commands, no further than Left; the result is
// where all of them begin
function TColorPainter.PlaceCaptionButtons(Form: TCustomForm; const Row, Items: TRect; Left: Integer): Integer;
var
  Bar: TCaptionBar;
begin
  Result := Row.Right - TitleButtonCount(Form) * TitleSize(Form, TitleButtonWidth);
  Bar := CaptionBarOf(Form);
  if Bar <> nil then
    Result := Bar.Arrange(Rect(Left, Row.Top, Result, ButtonsBottom(Form, Row)), TitleSize(Form, 96));
end;

// Form's buttons at the right of its title row or its caption, which is on Ground (TitlePlaces)
procedure TColorPainter.DrawTitleButtons(Form: TCustomForm; DC: HDC; const Row, Items: TRect; Ground: TColor);

  // the box under the mouse, for the button Hit in R; the result is the ink on it
  function Box(const R: TRect; Hit: Integer; Open: Boolean = False): TColor;
  var
    Pressed: Boolean;
  begin
    Result := TitleInk(Ground, GetActiveWindow = Form.Handle);
    if not Open and not IsTitleHot(Form, Hit) then Exit;
    Pressed := Open or (TitleMouse.Down = Hit);
    if Hit = HTCLOSE then
    begin
      Fill(DC, R, Blend(CloseHot, Ground, 0.15 * Ord(Pressed)));
      Result := clWhite;
    end
    else
    begin
      Fill(DC, R, Hot(Ground, 1 + Ord(Pressed)));
      Result := Inked(Ground, ShadeOn(Ground).Text);
    end;
  end;

var
  R: TRect;
  Ink: TColor;
  Sign: Word;
  I, Width: Integer;
  Bar: TCaptionBar;
begin
  Width := TitleSize(Form, TitleButtonWidth);
  for I := 0 to TitleButtonCount(Form) - 1 do
  begin
    R := Rect(Row.Right - (I + 1) * Width, Row.Top, Row.Right - I * Width, ButtonsBottom(Form, Row));
    Ink := Box(R, TitleButtons[I]);
    if (TitleButtons[I] = HTMAXBUTTON) and IsZoomed(Form.Handle) then Sign := RestoreSign else Sign := TitleSigns[I];
    Glyph(DC, Sign, TitleSize(Form, TitleSignSize), Rect(R.Left, Items.Top, R.Right, Items.Bottom), Ink, False);
  end;
  Bar := CaptionBarOf(Form);
  if Bar = nil then Exit;
  SelectObject(DC, CaptionFontAt(Bar.FDpi));
  for I := 0 to Bar.ComponentCount - 1 do
  begin
    R := Bar[I].FPlace;
    if IsRectEmpty(R) then Continue;
    Ink := Bar[I].InkOn(Ground, Box(R, CaptionHit + I, Bar[I].IsOpen));
    Bar[I].DrawContent(DC, Rect(R.Left, Items.Top, R.Right, Items.Bottom), Ink, Bar.FDpi);
  end;
end;

// a dialog's caption, and the rest of its border, on DC; R: its window from 0, 0
procedure TColorPainter.DrawCaption(Form: TCustomForm; DC: HDC; const R: TRect);
var
  Row, Items: TRect;
  Ground, Ink: TColor;
  Name: string;
  Left: Integer;
begin
  Ground := TFormAccess(Form).Color;
  TitlePlaces(Form, Row, Items);
  if GetActiveWindow = Form.Handle then Ink := clWindowText else Ink := Blend(Ground, Shade.Ink, Shade.Gray);
  Fill(DC, R, Ground);
  SelectObject(DC, KeptFont(CaptionFont, TitleSize(Form, CaptionSize), FW_BOLD));
  Name := TFormAccess(Form).Caption;
  Left := CaptionOf(Form).AtNow(CaptionOf(Form).FLeft);
  Text(DC, Name, Rect(Left, TitleSize(Form, CaptionTop), PlaceCaptionButtons(Form, Row, Items,
    Left + TextWidth(DC, Name, DT_NOPREFIX)), Row.Bottom), DT_NOPREFIX or DT_END_ELLIPSIS, Ink);
  DrawTitleButtons(Form, DC, Row, Items, Ground);
end;

// Size, taken at FDpi, for what the form is laid out for now
function TDialogCaption.AtNow(Size: Integer): Integer;
begin
  Result := MulDiv(Size, LaidOutFor(TCustomForm(Owner)), FDpi);
end;

procedure TDialogCaption.Draw(DC: HDC; const R: TRect);
begin
  TColorPainter(Painter).DrawCaption(TCustomForm(Owner), DC, R);
end;

// Form's title row or caption painted anew
procedure TColorPainter.ShowTitle(Form: TCustomForm);
begin
  if HasCaption(Form) then PaintBorder(Form.Handle, 0, CaptionOf(Form).Draw) else TitleRowOf(Form).Invalidate;
end;

// the title row on DC, whose 0, 0 is the window's corner
procedure TColorPainter.DrawTitleRow(Form: TCustomForm; DC: HDC);

  // as Windows has the form draw them
  procedure DrawItems(DC: HDC);
  var
    Item: TDrawItemStruct;
    I, At: Integer;
    Letters: BOOL;
  begin
    // underlined always, or only once Alt was pressed: Windows then draws the items itself
    if not SystemParametersInfo($100A {SPI_GETKEYBOARDCUES}, 0, @Letters, 0) then Letters := False;
    FillChar(Item, SizeOf(Item), 0);
    Item.CtlType := ODT_MENU;
    Item.hDC := DC;
    At := 0;
    for I := 0 to Form.Menu.Items.Count - 1 do
      if Form.Menu.Items[I].Visible then
      begin
        Item.itemID := Form.Menu.Items[I].Command;
        Item.itemState := 0;
        if GetMenuState(GetMenu(Form.Handle), At, MF_BYPOSITION) and MF_HILITE <> 0 then Item.itemState := ODS_SELECTED;
        if not Form.Menu.Items[I].Enabled then Item.itemState := Item.itemState or ODS_DISABLED;
        if not Letters then Item.itemState := Item.itemState or NoAccel;
        if BarItemPlace(Form, At, Item.rcItem) then Form.Perform(WM_DRAWITEM, 0, LPARAM(@Item));
        Inc(At);
      end;
  end;

var
  Row, Items, R: TRect;
  B: TBuffer;
  Inside: TColor;
  Name: string;
  I, Room, Gap, Pad: Integer;
begin
  TitlePlaces(Form, Row, Items);
  B := BeginBuffer(DC, Row);
  Fill(B.DC, Row, BarColor);
  // all is in the middle of the items' boxes
  I := TitleSize(Form, TitleIcon);
  if FIconSize <> I then
  begin
    if FIcon <> 0 then DestroyIcon(FIcon);
    FIcon := LoadImage(MainInstance, 'MAINICON', IMAGE_ICON, I, I, 0);
    FIconSize := I;
  end;
  if FIcon <> 0 then
    DrawIconEx(B.DC, Items.Left + (TitleSize(Form, BarLead) - I) div 2, (Items.Top + Items.Bottom - I) div 2, FIcon,
      I, I, 0, 0, DI_NORMAL);
  // the document of a caption 'Document - Program'
  Name := TFormAccess(Form).Caption;
  I := Length(Name);
  while (I > 0) and (Copy(Name, I, 3) <> ' - ') do Dec(I);
  Name := Copy(Name, 1, I - 1);
  Gap := TitleSize(Form, NameGap);
  Pad := TitleSize(Form, NamePad);
  R := Rect(Items.Right + Gap, Items.Top, PlaceCaptionButtons(Form, Row, Items, Items.Right) - Gap, Items.Bottom);
  Room := R.Right - R.Left - 2 * Pad;
  if (Name <> '') and (Room > 2 * Pad) then
  begin
    SelectObject(B.DC, MenuFont(ThemeUi_DpiOf(Form.Handle)));
    R.Right := R.Left + Min(TextWidth(B.DC, Name, DT_NOPREFIX), Room) + 2 * Pad;
    Inside := Blend(BarColor, clWhite, ShadeOn(BarColor).Fill / 255);
    RoundBox(B.DC, R, Inside, Hot(BarColor), BarColor);
    InflateRect(R, -Pad, 0);
    CapitalText(B.DC, Name, R, DT_NOPREFIX or DT_END_ELLIPSIS, Blend(Inside, InkOn(BarColor),
      ShadeOn(BarColor).Title[GetActiveWindow = Form.Handle]));
  end;
  DrawTitleButtons(Form, B.DC, Row, Items, BarColor);
  DrawItems(B.DC);
  EndBuffer(B);
end;

// the title row at once, but for the items: the one under the mouse keeps its box
procedure TColorPainter.PaintTitleMouse(Form: TCustomForm);
var
  Row, Items: TRect;
  DC: HDC;
begin
  if HasCaption(Form) then
  begin
    ShowTitle(Form);
    Exit;
  end;
  DC := GetWindowDC(Form.Handle);
  TitlePlaces(Form, Row, Items);
  ExcludeClipRect(DC, Items.Left + TitleSize(Form, BarLead), Items.Top, Items.Right, Items.Bottom);
  DrawTitleRow(Form, DC);
  ReleaseDC(Form.Handle, DC);
end;

// The mouse on the title row's buttons and icon: Windows would draw buttons of its own there. The rest of the row is
// Windows' business, by what WM_NCHITTEST tells it
function TColorPainter.TakeMessage(Form: TCustomForm; var Message: TMessage): Boolean;
var
  W, Items: TRect;

  // Form, with a title row, has scroll bars of its own, or had one since it has the row
  function HadBars: Boolean;
  var
    Title: TTitleRow;
  begin
    Title := TitleRowOf(Form);
    Result := Title <> nil;
    if not Result then Exit;
    if not StylesAre(Form, 0, WS_HSCROLL or WS_VSCROLL) then Title.FHadBars := True;
    Result := Title.FHadBars;
  end;

begin
  Result := False;
  case Message.Msg of
    WM_WINDOWPOSCHANGING:
      if (PWindowPos(Message.LParam)^.flags and SWP_SHOWWINDOW <> 0) and
        ((TitleRowOf(Form) <> nil) and not HasTitleRow(Form) or (CaptionOf(Form) <> nil) and not HasCaption(Form)) then
        CutTitle(Form, PWindowPos(Message.LParam)^);
    WM_SETCURSOR:
      begin
        Result := (HWND(Message.WParam) = Form.Handle) and HasCaption(Form) and
          ShowEdgeCursor(SmallInt(LoWord(Message.LParam)));
        if Result then Message.Result := 1;
        Exit;
      end;
    WM_NCCALCSIZE, WM_NCPAINT, WM_NCACTIVATE, WM_PRINT, WM_ERASEBKGND, WM_NCMOUSEMOVE, WM_NCMOUSELEAVE,
      WM_NCLBUTTONDOWN, WM_NCLBUTTONDBLCLK, WM_NCLBUTTONUP: ;
  else
    Exit;
  end;
  if HasCaption(Form) then
    case Message.Msg of
      WM_NCCALCSIZE:
        begin
          // the caption, the room beside it and the pixel under the line round the window
          with CaptionOf(Form) do InflateRect(PRect(Message.LParam)^, -AtNow(FRoom) - TitleSize(Form, 1), 0);
          Inc(PRect(Message.LParam)^.Top, TitleSize(Form, CaptionHeight));
          Dec(PRect(Message.LParam)^.Bottom, TitleSize(Form, 1));
          Message.Result := 0;
          Result := True;
          Exit;
        end;
      WM_ERASEBKGND: Exit;
    end
  else if not HasTitleRow(Form) then
    Exit;
  case Message.Msg of
    WM_NCCALCSIZE:
      begin
        FTop := PRect(Message.LParam)^.Top;
        HadBars;
        Exit;
      end;
    // Windows would draw the menu bar and a frame of its own over the client area: the frame that is seen is not drawn
    // by the window, and the row is part of the client area
    WM_NCPAINT:
      begin
        if HadBars then
        begin
          // The form's own scroll bars are Windows'. Without this message, or with a region of ours, Windows would take
          // the frame round the window for ours from then on, and draw the one of old; once a bar has gone too
          DefWindowProc(Form.Handle, WM_NCPAINT, Message.WParam, Message.LParam);
          PaintTitleMouse(Form);       // at once, over the menu bar it has drawn
        end;
        ShowTitle(Form);
        Message.Result := 0;
        Result := True;
        Exit;
      end;
    WM_NCACTIVATE:
      begin
        Message.LParam := -1;      // nothing drawn
        Exit;
      end;
    WM_PRINT:
      begin
        Message.LParam := Message.LParam and not PRF_NONCLIENT;
        Exit;
      end;
    WM_ERASEBKGND:
      begin
        // all but the row, which is drawn in one piece
        W := Form.ClientRect;
        W.Top := TitleRowOf(Form).Height;
        Fill(HDC(Message.WParam), W, TFormAccess(Form).Color);
        Message.Result := 1;
        Result := True;
        Exit;
      end;
  end;
  if (Message.Msg <> WM_NCMOUSELEAVE) and (Message.WParam = HTMENU) then
  begin
    // Windows knows the items alone, not all of their boxes
    BarItemPlace(Form, 0, Items);
    GetWindowRect(Form.Handle, W);
    with TWMNCHitMessage(Message) do YCursor := EnsureRange(YCursor, W.Top + Items.Top, W.Top + Items.Bottom - 1);
  end;
  Result := TakeTitleMouse(Form, Message);
  if Result or (Message.Msg <> WM_NCLBUTTONDOWN) and (Message.Msg <> WM_NCLBUTTONDBLCLK) then Exit;
  if (Message.WParam = HTSYSMENU) and (Message.Msg = WM_NCLBUTTONDOWN) then
  begin
    PostMessage(Form.Handle, WM_SYSCOMMAND, SC_KEYMENU, Ord(' '));   // the window menu, as by Alt+Space
    Message.Result := 0;
    Result := True;
  end
  // Windows sizes only a window with this style, which is taken away again as that has begun (FormMessage)
  else if HasCaption(Form) and (Message.WParam >= HTLEFT) and (Message.WParam <= HTBOTTOMRIGHT) then
    SetWindowLong(Form.Handle, GWL_STYLE, GetWindowLong(Form.Handle, GWL_STYLE) or WS_THICKFRAME);
end;

// what the title row or a dialog's caption adds to a message the form has handled
procedure TColorPainter.TitleMessage(Form: TCustomForm; var Message: TMessage);
var
  Row, Items, R: TRect;
  Hit, Frame: Integer;
  Taskbar: TAppBarData;
begin
  case Message.Msg of
    WM_NCACTIVATE, WM_SETTEXT, WM_UAHDRAWMENU:
      ShowTitle(Form);
    // for a new DPI the bar was measured again
    WM_SIZE, WM_DPICHANGED:
      if HasTitleRow(Form) then
      begin
        // not in the others, which can come before the form knows its new size: the VCL would give it the old one again
        TitlePlaces(Form, Row, Items);
        TitleRowOf(Form).Height := Row.Bottom;
        TitleRowOf(Form).Invalidate;
      end;
    WM_NCCALCSIZE:
      if HasTitleRow(Form) then PRect(Message.LParam)^.Top := FTop;
    WM_NCHITTEST:
      if (Message.Result < HTLEFT) or (Message.Result > HTBOTTOMRIGHT) or IsZoomed(Form.Handle) then
      begin
        Hit := TitleHit(Form, TWMNCHitTest(Message).XPos, TWMNCHitTest(Message).YPos);
        if Hit <> 0 then Message.Result := Hit;
      end;
    WM_GETMINMAXINFO:
      if HasTitleRow(Form) then
      begin
        // the menu bar stays in one row, beside the buttons
        TitlePlaces(Form, Row, Items);
        with PMinMaxInfo(Message.LParam)^.ptMinTrackSize do
          X := Max(X, Items.Right + Length(TitleButtons) * TitleSize(Form, TitleButtonWidth) + Row.Left);
      end;
    WM_WINDOWPOSCHANGING:
      // Windows has a maximized window without WS_CAPTION cover the taskbar. Its frame is off the screen but at the
      // top, where the client area begins. The VCL can set the size alone: on another monitor the form gets its least
      // one, which is still for the DPI of the former one
      with PWindowPos(Message.LParam)^ do
        if IsZoomed(Form.Handle) and not IsIconic(Form.Handle) and (flags and SWP_NOSIZE = 0) then
        begin
          if flags and SWP_NOMOVE = 0 then R := Rect(x, y, x + cx, y + cy) else GetWindowRect(Form.Handle, R);
          flags := flags and not SWP_NOMOVE;
          R := Screen.MonitorFromRect(R).WorkareaRect;
          // a taskbar that hides itself comes up only when the client area leaves it a pixel
          Taskbar.cbSize := SizeOf(Taskbar);
          if SHAppBarMessage(ABM_GETSTATE, Taskbar) and ABS_AUTOHIDE <> 0 then Dec(R.Bottom);
          if HasCaption(Form) then Frame := 0
          else Frame := SizeFrame(R) - GetSystemMetrics(SM_CXBORDER);
          x := R.Left - Frame;
          y := R.Top;
          cx := R.Right - R.Left + 2 * Frame;
          cy := R.Bottom - R.Top + Frame;
        end;
  end;
end;

// the title, or the row in its place, and the line Windows draws between the menu bar and the client area
procedure TColorPainter.FormMessage(Form: TCustomForm; var Message: TMessage);
var
  W, C: TRect;
  DC: HDC;
begin
  case Message.Msg of
    WM_CREATE: TakeWindow(Form);         // not at each activation: Windows answers it with WM_NCACTIVATE
    WM_NCACTIVATE: PaintTitle(Form, Message.WParam <> 0);
    WM_ENTERSIZEMOVE, WM_NCLBUTTONDOWN:
      if CaptionOf(Form) <> nil then CutStyles(Form, WS_THICKFRAME);
  end;
  if ((Message.Msg = WM_NCPAINT) or (Message.Msg = WM_NCACTIVATE)) and (GetMenu(Form.Handle) <> 0) and
    not HasTitleRow(Form) then
  begin
    C := ClientPlace(Form.Handle, W);
    DC := GetWindowDC(Form.Handle);
    Fill(DC, Rect(C.Left, C.Top - 1, C.Right, C.Top), BarColor);
    ReleaseDC(Form.Handle, DC);
  end;
  if HasTitleRow(Form) or HasCaption(Form) then TitleMessage(Form, Message);
end;

procedure TColorPainter.Box(DC: HDC; const R: TRect; Strong: Boolean; Ground: TColor; Disabled: Boolean);
var
  Inside: TColor;
begin
  Inside := Hot(Ground, Opacity[Disabled]);
  if Strong then
    RoundBox(DC, R, Blend(Ground, AccentOn(Ground), CheckTint * Opacity[Disabled]),
      Blend(Ground, AccentOn(Ground), Opacity[Disabled]), Ground)
  else RoundBox(DC, R, Inside, Inside, Ground);
end;

// the shade twice
procedure TColorPainter.ArrowBox(DC: HDC; const R: TRect; Ground: TColor);
var
  Inside: TColor;
begin
  Inside := Hot(Hot(Ground));
  RoundBox(DC, R, Inside, Inside, Ground);
end;

// the shade of the row under the mouse, and a bar with rounded ends at its left: in the accent colour, in the texts' on
// a ground the theme's accent colours are hard to see on (white when that is dark too)
procedure TColorPainter.Row(DC: HDC; const R: TRect; Ground, Ink: TColor);
var
  B: TRect;
  Bar: TColor;
begin
  if IsDark(Ground) = Dark then Bar := Accent
  else if IsDark(Ground) and IsDark(Ink) then Bar := clWhite
  else Bar := Ink;
  Box(DC, R, False, Ground);
  B := Rect(R.Left, R.Top + 3, R.Left + 3, R.Bottom - 3);   // a list view's check box begins 1 px beside it
  Fill(DC, B, Bar);
  CornerPixels(DC, B, 0, 0, Blend(Hot(Ground), Bar, 0.5));
end;

procedure TColorPainter.MenuBarItem(DC: HDC; const R: TRect; Open: Boolean);
begin
  Box(DC, R, False, BarColor);
end;

// The window of a menu's shadow, behind the menu Wnd: the shadow, the line round the menu and the pixels of its corners
// that are only partly the menu's, all see-through. The menu's own window is cut down to its whole pixels
procedure ShowShadow(Wnd: HWND; Ground: TColor);

  // the part of a Gaussian blur's weight before Z
  function Weight(Z: Single): Single;
  begin
    Z := EnsureRange(Z, -6, 6);
    Result := 1 / (1 + Exp(-0.07056 * Z * Z * Z - 1.5976 * Z));
  end;

  // the shadow of 0 to Size at the pixel X, in one direction
  function Part(X, Size, Blur: Integer): Single;
  begin
    Result := Weight((X + 0.5) / Blur) - Weight((X + 0.5 - Size) / Blur);
  end;

var
  Shadow, Made: HWND;
  R: TRect;
  W, H, X, Y, I, Inner, Dpi, Radius, Room, Lower, Blur: Integer;
  Across: array of Single;
  Down, Fill, Line, Alpha: Single;
  DC: HDC;
  Bits: PPixels;
  Region, Pixel: HRGN;
  Size: TSize;

  function Channel(Value: Byte): Cardinal;
  begin
    Result := Round(Value * Fill);
  end;

begin
  Dpi := ThemeUi_DpiOf(Wnd);
  Radius := ThemeUi_AtDpi(MenuRadius, Dpi);
  Room := ThemeUi_AtDpi(ShadowRoom, Dpi);
  Lower := ThemeUi_AtDpi(ShadowDown, Dpi);
  Blur := ThemeUi_AtDpi(ShadowBlur, Dpi);
  GetWindowRect(Wnd, R);
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  Size.cx := W + 2 * Room;
  Size.cy := H + 2 * Room + Lower;
  Region := CreateRectRgn(0, 0, W, H);
  DC := PixelDC(Size.cx, Size.cy, Bits);
  SetLength(Across, Size.cx);
  for X := 0 to Size.cx - 1 do Across[X] := Part(X - Room, W, Blur);
  I := 0;
  for Y := -Room to Size.cy - Room - 1 do
  begin
    Down := Part(Y - Lower, H, Blur);
    // where the row's pixels begin that are the menu's alone: they stay 0
    if (Y < 0) or (Y >= H) then Inner := W
    else if (Y < Radius) or (Y >= H - Radius) then Inner := Radius
    else Inner := 0;
    X := -Room;
    while X < W + Room do
    begin
      if (X = Inner) and (W > 2 * Inner) then
      begin
        Inc(I, W - 2 * Inner);
        X := W - Inner;
      end;
      Fill := RoundPart(X, Y, W, H, Radius);
      if Fill < 1 then
      begin
        if (X >= 0) and (Y >= 0) and (X < W) and (Y < H) then
        begin
          Pixel := CreateRectRgn(X, Y, X + 1, Y + 1);
          CombineRgn(Region, Region, Pixel, RGN_DIFF);
          DeleteObject(Pixel);
        end;
        Line := RoundPart(X + 1, Y + 1, W + 2, H + 2, Radius + 1) - Fill;
        Alpha := 1 - (1 - Shade.Shadow * Across[X + Room] * Down) * (1 - HotShade * Line) * (1 - Fill);
        Bits[I] := Cardinal(Round(255 * Alpha)) shl 24;
        if Fill > 0 then
          Bits[I] := Bits[I] or Channel(GetRValue(Ground)) shl 16 or Channel(GetGValue(Ground)) shl 8 or
            Channel(GetBValue(Ground));
      end;
      Inc(X);
      Inc(I);
    end;
  end;
  SetWindowRgn(Wnd, Region, True);
  Made := GetProp(Wnd, ShadowProp);
  Shadow := Made;
  SetLayer(Shadow, 0, Bounds(R.Left - Room, R.Top - Room, Size.cx, Size.cy), DC, WS_EX_TOPMOST);
  if Made = 0 then SetProp(Wnd, ShadowProp, Shadow);
  FreeWithBitmap(DC);
  SetWindowPos(Shadow, Wnd, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE or SWP_SHOWWINDOW);
end;

// Windows' own shadow and round corners off, ours shown, moved and hidden with the menu
procedure TColorPainter.MenuMessage(Wnd: HWND; Msg: UINT; LParam: LPARAM);
var
  Shadow: HWND;
begin
  case Msg of
    WM_CREATE:
      begin
        SetClassLong(Wnd, GCL_STYLE, GetClassLong(Wnd, GCL_STYLE) and not CS_DROPSHADOW);
        SetDwmValue(Wnd, DWMWA_WINDOW_CORNER_PREFERENCE, DWMWCP_DONOTROUND);
      end;
    WM_WINDOWPOSCHANGED, WM_DESTROY:
      if (Msg = WM_WINDOWPOSCHANGED) and IsWindowVisible(Wnd) then
      begin
        // not for the order alone, nor for the region set here
        with PWindowPos(LParam)^ do
          if (flags and SWP_SHOWWINDOW <> 0) or (flags and (SWP_NOMOVE or SWP_NOSIZE) <> SWP_NOMOVE or SWP_NOSIZE) then
            ShowShadow(Wnd, MenuColor);
      end
      else
      begin
        Shadow := GetProp(Wnd, ShadowProp);
        if Shadow <> 0 then DestroyWindow(Shadow);
        RemoveProp(Wnd, ShadowProp);
      end;
  end;
end;

// Windows' frame round a menu in the menu's ground: ShowShadow's window has the line and the corners
procedure TColorPainter.MenuFrame(DC: HDC; Wnd: HWND);
var
  W, C: TRect;
  Saved: Integer;
begin
  C := ClientPlace(Wnd, W);
  Saved := ClipTo(DC, C, True);
  Fill(DC, W, MenuColor);
  RestoreDC(DC, Saved);
end;

const
  ChevronHalf = 4;             // of its width, pointing down, at 96 dpi

// An arrow of two lines, blended with what is there in a bitmap of its own: the single pixels of a DC take long
procedure Chevron(DC: HDC; X, Y: Integer; Down: Boolean; Color: TColor; Dpi: Integer);
const
  Wide = ChevronHalf;          // one half, from its end to its middle
  Deep = 5;
  // how much of each of its pixels it covers, in %
  Cover: array[0..Deep - 1, 0..Wide - 1] of Byte =
    ((40, 0, 0, 0), (92, 84, 0, 0), (6, 97, 80, 0), (0, 6, 97, 80), (0, 0, 6, 92));
var
  Half, Size: Integer;

  // the same of the pixel I, J at another DPI: of a line 1.4 px wide at 96 dpi, cut off across its end
  function Part(I, J: Integer): Integer;
  var
    Zoom, Across, Along: Single;
  begin
    if Half = Wide then
    begin
      Result := Cover[J, I];
      Exit;
    end;
    Zoom := Half / Wide;
    Across := Abs(J - I - 0.53 * Zoom) / Sqrt(2);
    Along := (I + J + 1 - Zoom) / Sqrt(2);
    Result := Round(100 * EnsureRange(0.7 * Zoom + 0.5 - Across, 0, 1) * EnsureRange(Along + 0.5, 0, 1));
  end;

  procedure Dot(Along, Across, Part: Integer);
  var
    I: Integer;
  begin
    if Down then I := Across * Size + Along else I := Along * Size + Across;
    ArrowBits[I] := Blend(ArrowBits[I] and $FFFFFF, Color, Part / 100);
  end;

var
  I, J, Covered: Integer;
begin
  Half := ThemeUi_AtDpi(Wide, Dpi);
  Size := 2 * Half;
  if Size <> ArrowSize then
  begin
    if ArrowDC <> 0 then FreeWithBitmap(ArrowDC);
    ArrowDC := PixelDC(Size, Size, ArrowBits);
    ArrowSize := Size;
  end;
  Color := Swapped(ColorToRGB(Color));
  if Down then
  begin
    Dec(X, Half - 1);
    Dec(Y, ThemeUi_AtDpi(Deep, Dpi) div 2);
  end
  else
  begin
    Dec(X, Half div 4);
    Dec(Y, Half);
  end;
  BitBlt(ArrowDC, 0, 0, Size, Size, DC, X, Y, SRCCOPY);
  GdiFlush;                    // the pixels are there
  for J := 0 to ThemeUi_AtDpi(Deep, Dpi) - 1 do
    for I := 0 to Half - 1 do
    begin
      Covered := Part(I, J);
      if Covered = 0 then Continue;
      Dot(I, J, Covered);
      Dot(Size - 1 - I, J, Covered);
    end;
  BitBlt(DC, X, Y, Size, Size, ArrowDC, 0, 0, SRCCOPY);
end;

procedure TColorPainter.Arrow(DC: HDC; X, Y: Integer; Down: Boolean; Color: TColor; Dpi: Integer);
begin
  Chevron(DC, X, Y, Down, Color, Dpi);
end;

{ TThemeUiCaptionButton }

constructor TThemeUiCaptionButton.Create(AOwner: TComponent);
var
  Bar: TCaptionBar;
begin
  Bar := CaptionBarOf(AOwner as TCustomForm);
  if Bar = nil then Bar := TCaptionBar.Create(AOwner);
  inherited Create(Bar);
  SetOrder(0);
end;

// the bar is laid out again without the button, but for one that goes itself: that has no components by then
destructor TThemeUiCaptionButton.Destroy;
var
  Bar: TComponent;
begin
  if FFreed <> nil then FFreed^ := True;
  Bar := Owner;
  inherited Destroy;
  if Bar <> nil then TCaptionBar(Bar).Place;
end;

procedure TThemeUiCaptionButton.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FMenu) then FMenu := nil;
end;

procedure TThemeUiCaptionButton.WndProc(var Message: TMessage);
begin
  inherited WndProc(Message);
  case Message.Msg of
    CM_TEXTCHANGED, CM_ENABLEDCHANGED, CM_VISIBLECHANGED: Changed;
  end;
end;

// the title bar as the button is now; the last messages come without an owner
procedure TThemeUiCaptionButton.Changed;
begin
  if (Owner <> nil) and not (csDestroying in ComponentState) then TCaptionBar(Owner).Place;
end;

// the bar has its buttons in the order of their places
procedure TThemeUiCaptionButton.SetOrder(Value: Integer);
var
  Bar: TCaptionBar;
  I, Before: Integer;
begin
  Bar := TCaptionBar(Owner);
  Before := 0;
  for I := 0 to Bar.ComponentCount - 1 do
    if (Bar[I] <> Self) and ((Bar[I].Order < Value) or (Bar[I].Order = Value) and (I < ComponentIndex)) then
      Inc(Before);
  FOrder := Value;
  ComponentIndex := Before;
  Changed;
end;

procedure TThemeUiCaptionButton.SetMinWidth(Value: Integer);
begin
  FMinWidth := Value;
  Changed;
end;

procedure TThemeUiCaptionButton.SetMaxWidth(Value: Integer);
begin
  FMaxWidth := Value;
  Changed;
end;

procedure TThemeUiCaptionButton.SetMenu(Value: TPopupMenu);
begin
  FMenu := Value;
  if Value <> nil then Value.FreeNotification(Self);
end;

procedure TThemeUiCaptionButton.SetDropArrow(Value: Boolean);
begin
  FDropArrow := Value;
  Changed;
end;

procedure TThemeUiCaptionButton.SetGlyph(Value: WideChar);
begin
  FGlyph := Value;
  Changed;
end;

procedure TThemeUiCaptionButton.SetEmptyText(const Value: string);
begin
  FEmptyText := Value;
  Changed;
end;

function TThemeUiCaptionButton.ShowsGlyph: Boolean;
begin
  Result := (FGlyph <> #0) and (WindowsBuild >= 10240);
end;

function TThemeUiCaptionButton.ShownText: string;
begin
  Result := Caption;
  if Result = '' then Result := FEmptyText;
end;

// Ink, or the grey of a button that is disabled or shows its EmptyText
function TThemeUiCaptionButton.InkOn(Ground, Ink: TColor): TColor;
begin
  if Enabled and ((Caption <> '') or ShowsGlyph) then Result := Ink else Result := GrayInk(Ground);
end;

// its menu is open
function TThemeUiCaptionButton.IsOpen: Boolean;
begin
  Result := FFreed <> nil;
end;

// The mouse is pressed on the button. False: that closed its menu and came here after it, which is not to open it again
function TThemeUiCaptionButton.TakesPress: Boolean;
begin
  Result := (FClosedAt = 0) or (Cardinal(GetMessageTime) > FClosedAt);
  FClosedAt := 0;
end;

procedure TThemeUiCaptionButton.Click;
begin
  if FMenu <> nil then DropDown else inherited Click;
end;

procedure TThemeUiCaptionButton.DropDown;
var
  Bar: TCaptionBar;
  P: TPoint;
  Freed: Boolean;
begin
  Bar := TCaptionBar(Owner);
  // a modal form has the input
  if (FMenu = nil) or IsOpen or IsRectEmpty(FPlace) or not IsWindowEnabled(Bar.Form.Handle) then Exit;
  Freed := False;
  FFreed := @Freed;
  try
    Changed;
    P := Bar.Corner;
    FMenu.PopupComponent := Self;
    FMenu.Popup(P.X + FPlace.Left, P.Y + FPlace.Bottom);
  finally
    // the form can be closed while its menu is open
    if not Freed then
    begin
      FFreed := nil;
      FLevel := 0;
      FClosedAt := GetTickCount;
      TitleMouse.Hot := 0;     // the menu had the mouse: its next move over the button shows it again
      Changed;
    end;
  end;
end;

// half the text's height at each side, as beside the next button
function TThemeUiCaptionButton.ContentWidth(DC: HDC; Dpi: Integer): Integer;
var
  High: Integer;
begin
  High := TextHeight(DC);
  if ShowsGlyph then
  begin
    Result := Max(ThemeUi_AtDpi(TitleSignSize, Dpi) + High, 2 * High);
    Exit;
  end;
  Result := TextWidth(DC, ShownText, DT_HIDEPREFIX) + High;
  if not FDropArrow then Exit;
  Inc(Result, 2 * ThemeUi_AtDpi(ChevronHalf, Dpi));
  if ShownText <> '' then Inc(Result, High div 4);
end;

procedure TThemeUiCaptionButton.DrawContent(DC: HDC; R: TRect; Ink: TColor; Dpi: Integer);
var
  High, Half: Integer;
begin
  if ShowsGlyph then
  begin
    ThemeUi.Glyph(DC, Ord(FGlyph), ThemeUi_AtDpi(TitleSignSize, Dpi), R, Ink, False);
    Exit;
  end;
  High := TextHeight(DC);
  InflateRect(R, -(High div 2), 0);
  if FDropArrow then
  begin
    Half := ThemeUi_AtDpi(ChevronHalf, Dpi);
    Chevron(DC, R.Right - Half - 1, (R.Top + R.Bottom) div 2, True, Ink, Dpi);
    Dec(R.Right, 2 * Half + High div 4);
  end;
  CapitalText(DC, ShownText, R, DT_HIDEPREFIX or DT_END_ELLIPSIS, Ink);
end;

{ TCaptionBar }

constructor TCaptionBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FActive := Form.HandleAllocated and (GetActiveWindow = Form.Handle);
end;

destructor TCaptionBar.Destroy;
begin
  if IsWindow(FLayer) then DestroyWindow(FLayer);
  inherited Destroy;
end;

function TCaptionBar.Form: TCustomForm;
begin
  Result := TCustomForm(FControl);
end;

// of the form's window, on the screen
function TCaptionBar.Corner: TPoint;
var
  W: TRect;
begin
  GetWindowRect(Form.Handle, W);
  Result := W.TopLeft;
end;

// the buttons are on Windows' title bar
function TCaptionBar.IsSeen: Boolean;
begin
  Result := (FLayer <> 0) and IsWindowVisible(FLayer);
end;

function TCaptionBar.GetButton(Index: Integer): TThemeUiCaptionButton;
begin
  Result := TThemeUiCaptionButton(Components[Index]);
end;

// The buttons from the right of Room on, at Dpi, each half the text's height from the one before it; one that would
// begin left of Room has no place, nor have those after it. The result is where the last one begins
function TCaptionBar.Arrange(const Room: TRect; Dpi: Integer): Integer;
var
  DC: HDC;
  High, I, X, W: Integer;
  Fits: Boolean;
begin
  Result := Room.Right;
  FDpi := Dpi;
  DC := GetDC(0);
  SelectObject(DC, CaptionFontAt(Dpi));
  High := TextHeight(DC);
  Fits := Room.Bottom - Room.Top >= High;
  X := Room.Right;
  for I := 0 to ComponentCount - 1 do
  begin
    Buttons[I].FPlace := Rect(0, 0, 0, 0);
    if not Fits or not Buttons[I].Visible then Continue;
    W := Max(Buttons[I].ContentWidth(DC, Dpi), High * Buttons[I].MinWidth);
    if Buttons[I].MaxWidth > 0 then W := Min(W, High * Buttons[I].MaxWidth);
    Dec(X, High div 2 + W);
    Fits := X >= Room.Left + High;
    if not Fits then Continue;
    Buttons[I].FPlace := Rect(X, Room.Top, X + W, Room.Bottom);
    Result := X;
  end;
  ReleaseDC(0, DC);
end;

// the button at X, Y from the window's corner, as WM_NCHITTEST tells it; 0: none
function TCaptionBar.HitAt(X, Y: Integer): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to ComponentCount - 1 do
    if PtInRect(Buttons[I].FPlace, Point(X, Y)) then Result := CaptionHit + I;
end;

// the colour of Windows' title bar
function TCaptionBar.TitleGround: TColor;
const
  Names: array[Boolean] of PChar = ('AccentColorInactive', 'AccentColor');
begin
  if (Painter is TColorPainter) and (TColorPainter(Painter).FTitleColored or IsDark(TColorPainter(Painter).Ground)) then
    Result := TColorPainter(Painter).Ground
  else
    Result := ChosenAccent(Names[FActive], clWhite);
end;

// where the caption in Windows' title bar ends, which begins at Left
function TCaptionBar.TextEnd(Left, Dpi: Integer): Integer;
var
  Metrics: TNonClientMetrics;
  DC: HDC;
begin
  Result := Left;
  FillChar(Metrics, SizeOf(Metrics), 0);
  Metrics.cbSize := SizeOf(Metrics);
  if not SystemParametersInfo(SPI_GETNONCLIENTMETRICS, SizeOf(Metrics), @Metrics, 0) then Exit;
  DC := GetDC(0);
  SelectObject(DC, KeptFont(Metrics.lfCaptionFont.lfFaceName, MulDiv(Abs(Metrics.lfCaptionFont.lfHeight), Dpi,
    Screen.PixelsPerInch), Metrics.lfCaptionFont.lfWeight));
  Inc(Result, TextWidth(DC, TFormAccess(Form).Caption, DT_NOPREFIX));
  ReleaseDC(0, DC);
end;

// What Windows' title bar leaves between the caption and the buttons for its commands, from the window's corner. False:
// no title bar of Windows' is seen
function TCaptionBar.FindRoom(out Room: TRect): Boolean;
var
  Wnd: HWND;
  Hook: TComponent;
  W, Commands, Frame: TRect;
  Corner, Last: TPoint;
  Wide, Shown: Integer;

  // a length on the screen, as DWM tells it, in the window's own pixels: Windows scales a program that does not know
  // the monitor's DPI
  function Own(Size: Integer): Integer;
  begin
    Result := MulDiv(Size, Wide, Shown);
  end;

begin
  Result := False;
  if not Form.HandleAllocated or (Form.Parent <> nil) or OwnTitle(Form) then Exit;
  Wnd := Form.Handle;
  if not IsWindowVisible(Wnd) or IsIconic(Wnd) or IsIconic(Application.Handle) then Exit;
  Hook := PartOf(Form, TFormHook);
  if (Hook <> nil) and TFormHook(Hook).FHidden then Exit;
  GetWindowRect(Wnd, W);
  Wide := W.Right - W.Left;
  if (Wide <= 0) or (DwmGetWindowAttribute(Wnd, DWMWA_CAPTION_BUTTON_BOUNDS, @Commands, SizeOf(Commands)) <> S_OK) or
    IsRectEmpty(Commands) then Exit;
  Shown := Wide;
  Corner := W.TopLeft;
  Last := Point(W.Right - 1, W.Bottom - 1);
  if Assigned(ScreenPoint) and ScreenPoint(Wnd, Corner) and ScreenPoint(Wnd, Last) and (Last.X >= Corner.X) then
    Shown := Last.X - Corner.X + 1
  else
    Corner := W.TopLeft;
  // in a scaled window the buttons' sizes are the screen's, but their place is from the right of one as wide as Wide
  Room := Rect(0, Own(Commands.Top), Own(Commands.Left + Shown - Wide), Own(Commands.Bottom));
  FMiddle := Room.Top + Room.Bottom;
  // the frame that is seen begins inside the window, and a maximized one's is off the screen
  if DwmGetWindowAttribute(Wnd, DWMWA_EXTENDED_FRAME_BOUNDS, @Frame, SizeOf(Frame)) = S_OK then
  begin
    Room.Left := Own(Frame.Left - Corner.X);
    Room.Top := Max(Room.Top, Own(Frame.Top - Corner.Y));
  end;
  if IsZoomed(Wnd) then
  begin
    Room.Top := Max(Room.Top, Screen.MonitorFromWindow(Wnd).WorkareaRect.Top - W.Top);
    // DWM tells the same place as for one that is not: the signs are 1 px over the middle of what is seen of it
    FMiddle := Room.Top + Room.Bottom - 2;
  end
  else
  begin
    // the line round the window stays over the buttons
    Inc(Room.Top, Own(FrameLine(Wnd)));
  end;
  // a dialog's title bar is lower than its buttons
  Room.Bottom := Min(Room.Bottom, ClientPlace(Wnd, Frame).Top);
  // the icon has a square
  Room.Left := TextEnd(Room.Left + Room.Bottom - Room.Top, ThemeUi_DpiOf(Wnd));
  Result := True;
end;

// the buttons as they and the form are now
procedure TCaptionBar.Place;
var
  Room: TRect;
  I: Integer;
begin
  if FindRoom(Room) then
  begin
    FArea := Rect(Arrange(Room, ThemeUi_DpiOf(Form.Handle)), Room.Top, 0, Room.Bottom);
    for I := 0 to ComponentCount - 1 do FArea.Right := Max(FArea.Right, Buttons[I].FPlace.Right);
    if IsRectEmpty(FArea) then Hide
    else
    begin
      Paint;
      KeepOver;
    end;
    Exit;
  end;
  Hide;
  if OwnTitle(Form) then TColorPainter(Painter).PaintTitleMouse(Form);
end;

procedure TCaptionBar.Hide;
begin
  if FLayer <> 0 then ShowWindow(FLayer, SW_HIDE);
end;

// of FLayer, which Windows can change without a message to the form
function LayerWndProc(Wnd: HWND; Msg: UINT; WParam: WPARAM; LParam: LPARAM): LRESULT; stdcall;
begin
  Result := DefWindowProc(Wnd, Msg, WParam, LParam);
  if Msg = WM_WINDOWPOSCHANGED then TCaptionBar(GetWindowLongPtr(Wnd, GWL_USERDATA)).KeepOver;
end;

// The window over Windows' title bar. The buttons draw white on black, so that the pixels tell how much of each is ink;
// with that come the ink's colour and, where no ink is, the see-through box under the mouse
procedure TCaptionBar.Paint;
var
  DC: HDC;
  Bits: PPixels;
  R: TRect;
  Ground, Ink: TColor;
  Pixel: Cardinal;
  Dark, Made: Boolean;
  Mixed: array[Byte] of Cardinal;      // the pixel for each part of ink
  I, K, X, Y, Over, Rest, Wide: Integer;

  function Channel(Value: Byte): Cardinal;
  begin
    Result := (Value * K + 255 * Ord(Dark) * Rest) div 255;
  end;

begin
  Ground := TitleGround;
  Dark := IsDark(Ground);
  Wide := FArea.Right - FArea.Left;
  DC := PixelDC(Wide, FArea.Bottom - FArea.Top, Bits);
  SetWindowOrgEx(DC, FArea.Left, FArea.Top, nil);
  SelectObject(DC, CaptionFontAt(FDpi));
  for I := 0 to ComponentCount - 1 do
  begin
    R := Buttons[I].FPlace;
    if IsRectEmpty(R) then Continue;
    // in line with Windows' signs: the buttons are lower at their top, by the line round the window
    R.Top := FMiddle - R.Bottom;
    Buttons[I].DrawContent(DC, R, clWhite, FDpi);
  end;
  SetWindowOrgEx(DC, 0, 0, nil);
  GdiFlush;                    // the pixels are there
  for I := 0 to ComponentCount - 1 do
  begin
    R := Buttons[I].FPlace;
    if IsRectEmpty(R) then Continue;
    Ink := Buttons[I].InkOn(Ground, TitleInk(Ground, FActive));
    if Buttons[I].IsOpen or IsTitleHot(Form, CaptionHit + I) and (TitleMouse.Down = CaptionHit + I) then
      Over := PressedOver[Dark]
    else Over := HotOver[Dark] * Buttons[I].FLevel div 255;
    for K := 0 to 255 do
    begin
      Rest := Over * (255 - K) div 255;
      Mixed[K] := Cardinal(K + Rest) shl 24 or Channel(GetRValue(Ink)) shl 16 or Channel(GetGValue(Ink)) shl 8 or
        Channel(GetBValue(Ink));
    end;
    OffsetRect(R, -FArea.Left, -FArea.Top);
    for Y := R.Top to R.Bottom - 1 do
      for X := R.Left to R.Right - 1 do
      begin
        // ClearType has another part of ink in each colour: their mean has no colour
        Pixel := Bits[Y * Wide + X];
        Bits[Y * Wide + X] := Mixed[((Pixel and $FF) + (Pixel shr 8) and $FF + (Pixel shr 16) and $FF) div 3];
      end;
  end;
  R := FArea;
  OffsetRect(R, Corner.X, Corner.Y);
  Made := FLayer = 0;
  SetLayer(FLayer, Form.Handle, R, DC);
  if Made then
  begin
    SetWindowLongPtr(FLayer, GWL_USERDATA, LONG_PTR(Self));
    SetWindowLongPtr(FLayer, GWL_WNDPROC, LONG_PTR(@LayerWndProc));
  end;
  FreeWithBitmap(DC);
  if not IsSeen then ShowOver(FLayer, Form.Handle, False);
end;

// the window lies over the form and is a topmost one just when the form is
function TCaptionBar.IsOver: Boolean;
var
  Over: HWND;
begin
  Over := GetWindow(Form.Handle, GW_HWNDPREV);
  while (Over <> 0) and (Over <> FLayer) do Over := GetWindow(Over, GW_HWNDPREV);
  Result := (Over <> 0) and (IsTopmost(FLayer) = IsTopmost(Form.Handle));
end;

// The order is put right once a change of it is over (Fade): in the midst of it one of the windows has not changed yet
procedure TCaptionBar.KeepOver;
begin
  if IsSeen and not IsOver then StartTimer;
end;

// A form that is made a topmost one comes to lie over the window at times. At others Windows changes the window alone,
// as with any window a form owns, and leaves the form as it was without telling it: that is made up for here
procedure TCaptionBar.PutOver;
begin
  if IsTopmost(FLayer) and not IsTopmost(Form.Handle) then Put(Form.Handle, HWND_TOPMOST)
  else if IsTopmost(Form.Handle) and not IsTopmost(FLayer) then Put(FLayer, HWND_TOPMOST);
  if not IsOver then Put(FLayer, GetWindow(Form.Handle, GW_HWNDPREV));
end;

procedure TCaptionBar.StartTimer;
begin
  FFadedAt := GetTickCount;
  SetTimer(Form.Handle, WPARAM(Self), 15, nil);
end;

// The mouse has come to a button or left one: a press is seen at once, the box under the mouse comes and goes slowly.
// It goes while the form is minimized too, which would have it still when it comes back
procedure TCaptionBar.StartFade;
begin
  StartTimer;
  if IsSeen then Paint;
end;

procedure TCaptionBar.Fade;
var
  I, Passed: Integer;
  Hot, Going: Boolean;
begin
  Passed := GetTickCount - FFadedAt;
  Inc(FFadedAt, Passed);
  Going := False;
  for I := 0 to ComponentCount - 1 do
  begin
    Hot := IsTitleHot(Form, CaptionHit + I);
    if Hot then Buttons[I].FLevel := Min(Buttons[I].FLevel + 255 * Passed div FadeIn, 255)
    else Buttons[I].FLevel := Max(Buttons[I].FLevel - 255 * Passed div FadeOut, 0);
    Going := Going or (Buttons[I].FLevel <> 255 * Ord(Hot));
  end;
  if not Going then KillTimer(Form.Handle, WPARAM(Self));
  if not IsSeen then Exit;
  Paint;
  if not IsOver then PutOver;
end;

// without a theme too; not once the form is destroyed, which takes the buttons with it
procedure TCaptionBar.Take(var Message: TMessage);
begin
  if (csDestroying in ComponentState) or (Message.Msg = CM_RELEASE) then FOldProc(Message) else WndProc(Message);
end;

procedure TCaptionBar.WndProc(var Message: TMessage);
var
  P: TPoint;
  I, Hit: Integer;
begin
  // Windows does not always ask its own title bar by WM_NCHITTEST what the mouse is on
  if (Message.Msg >= WM_NCMOUSEMOVE) and (Message.Msg <= WM_NCMBUTTONDBLCLK) and (Message.WParam = HTCAPTION) and
    IsSeen then
  begin
    P := Corner;
    Hit := HitAt(TWMNCHitMessage(Message).XCursor - P.X, TWMNCHitMessage(Message).YCursor - P.Y);
    if Hit <> 0 then Message.WParam := Hit;
  end;
  case Message.Msg of
    WM_NCMOUSEMOVE, WM_NCMOUSELEAVE, WM_NCLBUTTONDOWN, WM_NCLBUTTONDBLCLK, WM_NCLBUTTONUP:
      if not OwnTitle(Form) and TakeTitleMouse(Form, Message) then Exit;
    WM_TIMER:
      if Message.WParam = WPARAM(Self) then
      begin
        Fade;
        Exit;
      end;
    WM_DESTROY:
      begin
        // Windows destroys it with the form's window, whose it is, and the timer. The form can get a new one
        FLayer := 0;
        for I := 0 to ComponentCount - 1 do Buttons[I].FLevel := 0;
      end;
  end;
  inherited WndProc(Message);
  case Message.Msg of
    WM_WINDOWPOSCHANGED:
      if IsSeen and (PWindowPos(Message.LParam)^.flags and
        (SWP_NOSIZE or SWP_FRAMECHANGED or SWP_SHOWWINDOW or SWP_HIDEWINDOW) = SWP_NOSIZE) then
      begin
        P := Corner;
        SetWindowPos(FLayer, 0, P.X + FArea.Left, P.Y + FArea.Top, 0, 0,
          SWP_NOSIZE or SWP_NOZORDER or SWP_NOOWNERZORDER or SWP_NOACTIVATE);
        KeepOver;
      end
      else if not OwnTitle(Form) then Place;
    WM_SETTEXT, WM_DPICHANGED, WM_SETTINGCHANGE, WM_THEMECHANGED, WM_SYSCOLORCHANGE,
      $0320 {WM_DWMCOLORIZATIONCOLORCHANGED}:
      if not OwnTitle(Form) then Place;
    WM_SHOWWINDOW:
      if Message.WParam = 0 then Hide;
    WM_NCACTIVATE:
      begin
        FActive := Message.WParam <> 0;
        if IsSeen then Paint;
      end;
  end;
end;

{ TColorPainter }

function TColorPainter.LineColor(Ground: TColor): TColor;
begin
  Result := Inked(Ground, ShadeOn(Ground).Line);
end;

// a line under a bar in a pane
function HasLine(Bar: TToolBar): Boolean;
begin
  Result := (Bar.EdgeInner <> esNone) and (ebBottom in Bar.EdgeBorders);
end;

procedure TColorPainter.ToolBar(DC: HDC; Bar: TToolBar; const R: TRect);
var
  Outside: TColor;
  Inset: Integer;
begin
  if Bar.Parent is TCustomForm then
  begin
    Outside := TControlAccess(Bar.Parent).Color;
    Fill(DC, R, Outside);
    Inset := ScaledFor(Bar, BarInset);
    RoundBox(DC, Rect(R.Left + Inset, R.Top, R.Right - Inset, R.Bottom), Bar.Color, Hot(Outside), Outside);
  end
  else
  begin
    Fill(DC, R, Bar.Color);
    if HasLine(Bar) then
      Fill(DC, Rect(R.Left, R.Bottom - 1, R.Right, R.Bottom), LineColor(Bar.Color));
  end;
end;

// BarRoom round the boxes of the buttons, on every side of every bar. Beside it are the ground at the sides of a bar on
// the form and the line round it, or the line under a bar in a pane; what is there already is taken off: the ButtonGap
// at a button's sides, and the 1 px of the bar's colour that a pane's frame has
function TColorPainter.ToolBarRoom(Bar: TToolBar; out Room: TRect): Boolean;
var
  Side, Over: Integer;
begin
  Result := True;
  Side := ScaledFor(Bar, BarRoom - ButtonGap);
  Over := ScaledFor(Bar, BarRoom);
  if Bar.Parent is TCustomForm then
  begin
    Inc(Side, ScaledFor(Bar, BarInset));
    Room := Rect(Side + 1, Over + 1, Side + 1, Over + 1);
  end
  else
    Room := Rect(Side - 1, Over - 1, Side - 1, Over + Ord(HasLine(Bar)));
end;

// how Control's texts are drawn: centred, their letters underlined only when Windows shows them
function CaptionFlags(Control: TWinControl): Cardinal;
begin
  Result := DT_CENTER;
  if Control.Perform(WM_QUERYUISTATE, 0, 0) and UISF_HIDEACCEL <> 0 then Result := Result or DT_HIDEPREFIX;
end;

// Control has the focus, and Windows shows that: the keyboard is used
function FocusShown(Control: TWinControl): Boolean;
begin
  Result := Control.Focused and (Control.Perform(WM_QUERYUISTATE, 0, 0) and UISF_HIDEFOCUS = 0);
end;

// as in Visual Studio's dialogs: the chosen tab and the page one surface, the others 2 px lower and shaded, but where
// the panes are white
procedure TColorPainter.Tabs(DC: HDC; Control: TCustomTabControl);
var
  Page: TRect;

  procedure Tab(Index: Integer; Chosen: Boolean);
  var
    R, F: TRect;
    Y: Integer;
  begin
    if Control.Perform(TCM_GETITEMRECT, Index, LPARAM(@R)) = 0 then Exit;
    R := Rect(R.Left, R.Top, R.Right + 1, Page.Top + 1);   // one line between two tabs, and the page's under them
    // 2 px round the tab's place, as much as Windows has painted again when another one is chosen
    if Chosen then R := Rect(R.Left - 2, R.Top - 2, R.Right + 1, R.Bottom);
    FillBox(DC, R, clWindow, Shade.TabEdge);
    if Chosen then
      Fill(DC, Rect(R.Left + 1, Page.Top, R.Right - 1, R.Bottom), clWindow)
    else
      for Y := R.Top + 1 to R.Bottom - 2 do
        Fill(DC, Rect(R.Left + 1, Y, R.Right - 1, Y + 1),
          Blend(Shade.TabUpper, Shade.TabLower, (Y - R.Top - 1) / Max(R.Bottom - R.Top - 3, 1)));
    SelectObject(DC, TControlAccess(Control).Font.Handle);
    F := Rect(R.Left, R.Top, R.Right, Page.Top);
    Text(DC, TTabsAccess(Control).Tabs[Index], F, CaptionFlags(Control), clWindowText);
    if Chosen and FocusShown(Control) then
    begin
      InflateRect(F, -3, -3);
      FocusLine(DC, F);
    end;
  end;

var
  I, Chosen: Integer;
  R: TRect;
begin
  Page := Control.ClientRect;
  Fill(DC, Page, TControlAccess(Control.Parent).Color);
  if Control.Perform(TCM_GETITEMRECT, 0, LPARAM(@R)) <> 0 then Page.Top := R.Bottom;
  FillBox(DC, Page, clWindow, Shade.TabEdge);
  Chosen := Control.Perform(TCM_GETCURSEL, 0, 0);
  for I := 0 to TTabsAccess(Control).Tabs.Count - 1 do
    if I <> Chosen then Tab(I, False);
  if Chosen >= 0 then Tab(Chosen, True);
end;

// By Visual Studio's opacities over the ground and over the button: AccentFill and TextOnAccentFill for the
// default button, ControlFill, ControlStrokeDefault and TextFill for the others
procedure TColorPainter.ButtonColors(State: TButtonState; Default: Boolean; Outside: TColor;
  out Inside, Edge, Ink: TColor);
var
  Shade: PShades;
begin
  Shade := ShadeOn(Outside);
  if Default then
  begin
    if State = stDisabled then Inside := Shade.Ink else Inside := AccentOn(Outside);
    Inside := Blend(Outside, Inside, Shade.AccentFill[State] / 255);
    Edge := Inside;
    Ink := Blend(Inside, InkOn(AccentOn(Outside)), Shade.AccentText[State] / 255);
  end
  else
  begin
    Inside := Blend(Outside, Shade.PlainWhite[State], Shade.PlainFill[State] / 255);
    Edge := Blend(Outside, Shade.Ink, Shade.Edge);
    case State of
      stPressed: Ink := Blend(Inside, Shade.Ink, KeyShade);
      stDisabled: Ink := Blend(Inside, Shade.Ink, Shade.Gray);
    else
      Ink := Blend(Inside, Shade.Ink, Shade.Text);
    end;
  end;
end;

// With the keyboard's focus a line in the ink round it and one in the ground's kind inside that (FocusStrokeOuter,
// FocusStrokeInner)
procedure TColorPainter.Button(DC: HDC; Control: TButton; const R: TRect; Hot, Pressed: Boolean);
var
  State: TButtonState;
  Outside, Inside, Edge, Ink: TColor;
  Inner: TRect;
  Line: Integer;
begin
  State := stRest;
  if not Control.Enabled then State := stDisabled
  else if Pressed then State := stPressed
  else if Hot then State := stHot;
  Outside := TControlAccess(Control.Parent).Color;
  ButtonColors(State, Control.Default, Outside, Inside, Edge, Ink);
  if FocusShown(Control) then
  begin
    Line := FocusSize(Control);
    RoundBox(DC, R, ShadeOn(Outside).FocusInner, Inked(Outside, ShadeOn(Outside).Text), Outside, Line);
    Inner := R;
    InflateRect(Inner, -2 * Line, -2 * Line);
    RoundBox(DC, Inner, Inside, Edge, ShadeOn(Outside).FocusInner);
  end
  else
    RoundBox(DC, R, Inside, Edge, Outside);
  SelectObject(DC, Control.Font.Handle);
  Text(DC, Control.Caption, R, CaptionFlags(Control), Ink);
end;

// As Windows 11's, whose own have the accent colour its user chose: a rounded box or a circle, with a line round it, or
// full of the accent colour with a tick, a bar or a dot in it. Each pixel by how much of it a shape covers, see-through
// round it. Each mark is kept as long as the painter
function TColorPainter.MarkOf(Radio, OnBar: Boolean; State, W, H: Integer): HDC;
const
  Size = 13;                   // the places below are of a mark of so many px
  BoxRadius = 3;
  Stroke = 0.75;               // half of a line's width
  Dots: array[TButtonState] of Single = (2.6, 3.1, 2.2, 2.6);       // a radio button's, by its state
var
  Look: TButtonState;
  Value, I, X, Y, A, K: Integer;
  Bits: PPixels;
  Unit1, PX, PY, Whole, Inner, Sign: Single;
  Edge, Inside, Ink, Color, Pane, Accent: TColor;
  Shade: PShades;

  // how much of the pixel is nearer to the line from X1, Y1 to X2, Y2 than half its width
  function Line(X1, Y1, X2, Y2: Single): Single;
  var
    T: Single;
  begin
    T := EnsureRange(((PX - X1) * (X2 - X1) + (PY - Y1) * (Y2 - Y1)) / (Sqr(X2 - X1) + Sqr(Y2 - Y1)), 0, 1);
    Result := EnsureRange((Stroke - Hypot(PX - X1 - T * (X2 - X1), PY - Y1 - T * (Y2 - Y1))) * Unit1 + 0.5, 0, 1);
  end;

  // how much of it is in the shape, By px smaller all round
  function Shape(By: Single): Single;
  var
    DX, DY, Corner: Single;
  begin
    if Radio then Corner := Size / 2 else Corner := BoxRadius;
    DX := Max(Abs(PX - Size / 2) - (Size / 2 - Corner), 0);
    DY := Max(Abs(PY - Size / 2) - (Size / 2 - Corner), 0);
    Result := EnsureRange((Corner - By - Hypot(DX, DY)) * Unit1 + 0.5, 0, 1);
  end;

begin
  I := High(FMarks);
  while (I >= 0) and ((FMarks[I].Radio <> Radio) or (FMarks[I].OnBar <> OnBar) or (FMarks[I].State <> State) or
    (FMarks[I].Width <> W) or (FMarks[I].Height <> H)) do Dec(I);
  if I >= 0 then
  begin
    Result := FMarks[I].DC;
    Exit;
  end;
  if OnBar then Pane := BarGround else Pane := Self.Pane;
  Accent := AccentOn(Pane);
  Shade := ShadeOn(Pane);
  Look := TButtonState((State - 1) and 3);
  Value := (State - 1) div 4;  // 0: none, 1: checked, 2: partly
  Unit1 := W / Size;
  if Value = 0 then
  begin
    if HasColor(Ground) then Edge := Blend(Pane, Accent, 0.6) else Edge := Blend(Pane, Shade.Ink, 0.5);
    Inside := Pane;
    if Look in [stHot, stPressed] then Inside := Hot(Pane, 1 + Ord(Look = stPressed));
    if Look = stDisabled then Edge := Blend(Pane, Edge, 0.45);
  end
  else
  begin
    Inside := Blend(Pane, Accent, Shade.AccentFill[Look] / 255);
    if Look = stDisabled then Inside := Blend(Pane, Shade.Ink, 0.3);
    Edge := Inside;
  end;
  if Look = stDisabled then Ink := Pane else Ink := InkOn(Accent);
  Result := PixelDC(W, H, Bits);
  for Y := 0 to H - 1 do
    for X := 0 to W - 1 do
    begin
      PX := (X + 0.5) / Unit1;
      PY := (Y + 0.5) * Size / H;
      Whole := Shape(0);
      Inner := Shape(1);
      Color := Edge;
      if Whole > 0 then Color := Blend(Edge, Inside, Min(Inner / Whole, 1));
      Sign := 0;
      if Value = 1 then
        if Radio then
          Sign := EnsureRange((Dots[Look] - Hypot(PX - Size / 2, PY - Size / 2)) * Unit1 + 0.5, 0, 1)
        else
          Sign := Max(Line(3.4, 6.7, 5.6, 8.9), Line(5.6, 8.9, 9.7, 4.6))
      else if Value = 2 then
        Sign := Line(4, 6.5, 9, 6.5);
      Color := Blend(Color, Ink, Sign);
      A := Round(Whole * 255);
      // the colour multiplied by the opacity, as Windows mixes it
      K := Swapped(Color);
      Bits[Y * W + X] := Cardinal(A) shl 24 or Cardinal(((K shr 16) and $FF) * A div 255) shl 16 or
        Cardinal(((K shr 8) and $FF) * A div 255) shl 8 or Cardinal((K and $FF) * A div 255);
    end;
  I := Length(FMarks);
  SetLength(FMarks, I + 1);
  FMarks[I].Radio := Radio;
  FMarks[I].OnBar := OnBar;
  FMarks[I].State := State;
  FMarks[I].Width := W;
  FMarks[I].Height := H;
  FMarks[I].DC := Result;
end;

procedure TColorPainter.Mark(DC: HDC; const R: TRect; Radio: Boolean; State: Integer; OnBar: Boolean);
var
  W, H: Integer;
begin
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W > 0) and (H > 0) then
    AlphaBlend(DC, R.Left, R.Top, W, H, MarkOf(Radio, OnBar, State, W, H), 0, 0, W, H, ByOpacity);
end;

// in the place of the VCL's: the line goes through the middle of the caption
procedure TColorPainter.GroupBox(DC: HDC; Control: TCustomGroupBox);
var
  R, C: TRect;
  Ground: TColor;
  Caption: string;
  Saved: Integer;
begin
  Ground := TControlAccess(Control).Color;
  Caption := TControlAccess(Control).Caption;
  R := Control.ClientRect;
  SelectObject(DC, TControlAccess(Control).Font.Handle);
  C := Rect(GroupLead - GroupGap, 0, GroupLead + TextWidth(DC, Caption, CaptionFlags(Control)) + GroupGap,
    TextHeight(DC));
  if Caption <> '' then R.Top := C.Bottom div 2;
  Saved := ClipTo(DC, Rect(R.Left + Radius, R.Top + Radius, R.Right - Radius, R.Bottom - Radius), True);
  RoundBox(DC, R, Ground, Inked(Ground, ShadeOn(Ground).Group), Ground);
  RestoreDC(DC, Saved);
  if Caption = '' then Exit;
  Fill(DC, C, Ground);
  Text(DC, Caption, C, CaptionFlags(Control), CaptionColor(Control, Ground));
end;

// single pixels in a triangle, each with a dark one above it at the left
procedure TColorPainter.Grip(DC: HDC; const R: TRect; Ground: TColor);
var
  I, J, X, Y: Integer;
begin
  for J := 0 to 3 do
    for I := 0 to J do
    begin
      X := R.Right - 6 - 2 * I;
      Y := R.Bottom - 12 + 2 * J;
      SetPixelV(DC, X, Y, Blend(Ground, clWhite, 0.5));
      SetPixelV(DC, X - 1, Y - 1, Blend(Ground, clBlack, 0.25));
    end;
end;

procedure TColorPainter.Frame(DC: HDC; Control: TWinControl; const R: TRect; Active: Boolean);
var
  Edge, Outside: TColor;
  I, Saved, Line, Width: Integer;
  C: TRect;
begin
  if Control.Parent <> nil then Outside := TControlAccess(Control.Parent).Color else Outside := Ground;
  Edge := FrameColor;
  Line := 1;
  if Active then
  begin
    Edge := AccentOn(Outside);
    Line := FocusSize(Control);
  end;
  Width := FrameOf(Control);
  RoundBox(DC, R, GroundOf(Control), Edge, Outside, Line);
  // the pixels inside the line go on with what the control beside them shows
  for I := 0 to Control.ControlCount - 1 do
    if Control.Controls[I].Visible then
    begin
      C := Control.Controls[I].BoundsRect;
      if C.Left <= 0 then Dec(C.Left, Width);
      if C.Top <= 0 then Dec(C.Top, Width);
      if C.Right >= Control.ClientWidth then Inc(C.Right, Width);
      if C.Bottom >= Control.ClientHeight then Inc(C.Bottom, Width);
      OffsetRect(C, R.Left + Width, R.Top + Width);
      Saved := ClipTo(DC, C);
      RoundBox(DC, R, GroundOf(Control.Controls[I]), Edge, Outside, Line);
      RestoreDC(DC, Saved);
    end;
end;

// the darkest and the brightest channel of a pixel
procedure Span(Pixel: Cardinal; out Low, High: Integer);
var
  R, G, B: Integer;
begin
  R := (Pixel shr 16) and $FF;
  G := (Pixel shr 8) and $FF;
  B := Pixel and $FF;
  Low := Min(Min(R, G), B);
  High := Max(Max(R, G), B);
end;

// Count pixels with their lightness turned round for a dark ground, the hue kept: black becomes white, white the
// ground. Opaque: they have no opacity of their own; else their colours can be multiplied by it, as an image list has
// them
procedure TurnPixels(Bits: PPixels; Count: Integer; Opaque: Boolean);
const
  Floor = WindowsGround / 255;
var
  I, Low, High: Integer;
  Before, After: Cardinal;
  Multiplied: Boolean;

  function Turn(Pixel: Cardinal): Cardinal;
  var
    A, C, K: Integer;
    L, Wanted, Scale, Whole: Single;
  begin
    Result := Pixel;
    if Opaque then A := 255 else A := Pixel shr 24;
    if A = 0 then Exit;
    if Multiplied then Whole := A else Whole := 255;       // what a channel is of
    Span(Pixel, Low, High);
    L := Min((Low + High) / (2 * Whole), 1);
    Wanted := 1 - L * (1 - Floor);
    // the saturation kept: how far the channels may lie from the lightness
    if (L <= 0) or (L >= 1) then Scale := 0 else Scale := Min(Wanted, 1 - Wanted) / Min(L, 1 - L);
    Result := Pixel and $FF000000;
    for K := 0 to 2 do
    begin
      C := (Pixel shr (8 * K)) and $FF;
      C := EnsureRange(Round((Wanted + (C / Whole - L) * Scale) * Whole), 0, Round(Whole));
      Result := Result or Cardinal(C) shl (8 * K);
    end;
  end;

begin
  Multiplied := not Opaque;
  I := 0;
  while Multiplied and (I < Count) do
  begin
    Span(Bits[I], Low, High);
    Multiplied := High <= Integer(Bits[I] shr 24);
    Inc(I);
  end;
  Before := 0;
  After := Turn(0);
  for I := 0 to Count - 1 do
  begin
    if Bits[I] <> Before then
    begin
      Before := Bits[I];
      After := Turn(Before);
    end;
    Bits[I] := After;
  end;
end;

// a colour of Windows' dark styles in the theme's
function Tint(Color: TColor): TColor;
begin
  Result := RGB(Tints[0, GetRValue(Color)], Tints[1, GetGValue(Color)], Tints[2, GetBValue(Color)]);
end;

// Count pixels in the theme's colours; strong ones, Windows' blue and green, become Accent, with clNone as the others.
// Opaque: they have no opacity of their own, else their colours are multiplied by it
procedure TintPixels(Bits: PPixels; Count: Integer; Opaque: Boolean; Accent: TColor);
const
  Strong = 60;                 // how far a colour's channels lie apart
  Full: array[Boolean] of Integer = ($CB, $F7);   // the brightest channel of Windows' green, of its blue (True)
var
  I: Integer;
  Before, After: Cardinal;

  function Tinted(Pixel: Cardinal): Cardinal;
  var
    A, K, C, Low, High, Whole: Integer;
    Strongly: Boolean;
  begin
    Result := Pixel;
    if Opaque then A := 255 else A := Pixel shr 24;
    if A = 0 then Exit;
    Span(Pixel, Low, High);
    Strongly := (Accent <> clNone) and ((High - Low) * 255 >= Strong * A);
    // a darker blue, of what is pressed, is a darker accent colour
    Whole := Full[Integer(Pixel and $FF) = High];
    if not Painter.Dark then
    begin
      Whole := Max(High * 255 div A, 1);           // of one colour in the light ones
      // Windows' light blues are as bright greys there
      if not Strongly then
      begin
        K := (Low + High) div 2;
        Pixel := Pixel and $FF000000 or Cardinal(K) * $010101;
      end;
    end;
    High := Min(High * 255 div A, Whole);
    Result := Pixel and $FF000000;
    // red, green and blue, which a pixel has from the top on and a TColor from the bottom
    for K := 0 to 2 do
    begin
      if Strongly then C := ((Accent shr (8 * K)) and $FF) * High div Whole
      else C := Tints[K, Min(255, Integer((Pixel shr (16 - 8 * K)) and $FF) * 255 div A)];
      Result := Result or Cardinal(C * A div 255) shl (16 - 8 * K);
    end;
  end;

begin
  Before := 0;
  After := Tinted(0);
  for I := 0 to Count - 1 do
  begin
    if Bits[I] <> Before then
    begin
      Before := Bits[I];
      After := Tinted(Before);
    end;
    Bits[I] := After;
  end;
end;

// Data is of the class Kind: OpenData notes those it opens
function IsData(Data: HTHEME; Kind: TPartClass): Boolean;
var
  I: Integer;
begin
  I := High(PartData);
  while (I >= 0) and (PartData[I].Data <> Data) do Dec(I);
  Result := (I >= 0) and (PartData[I].Kind = Kind);
end;

// Windows' task dialogs have the theme's colours too, those of the forms' thread: no window of another one is hooked
function TasksThemed: Boolean;
begin
  Result := ThemedTasks and Assigned(WindowsThemeColor) and (Painter <> nil) and Painter.OwnControls and
    (GetCurrentThreadId = MainThreadID);
end;

// a window of such a task dialog handles a message
function InTask: Boolean;
begin
  Result := (TaskWnd <> 0) and TasksThemed;
end;

// The colours of the push button that is painted, by its State of Windows' styles (PBS_...): OwnButton, or that of a
// task dialog that handles a message. Its state alone does not tell a default button: one under the mouse has another,
// and the VCL gives that state to one with the focus
procedure PartButtonColors(State: Integer; out Outside, Inside, Edge, Ink: TColor);
const
  States: array[1..6] of TButtonState = (stRest, stHot, stPressed, stDisabled, stRest, stRest);
var
  Default: Boolean;
begin
  State := EnsureRange(State, Low(States), High(States));
  if OwnButton <> nil then
  begin
    Outside := TControlAccess(OwnButton.Parent).Color;
    Default := (OwnButton is TBitBtn) and TBitBtn(OwnButton).Default;
  end
  else
  begin
    Outside := Painter.HeaderColor;
    Default := (State >= 5 {PBS_DEFAULTED}) or
      (GetWindowLong(TaskWnd, GWL_STYLE) and $F {BS_TYPEMASK} = BS_DEFPUSHBUTTON);
  end;
  TColorPainter(Painter).ButtonColors(States[State], Default, Outside, Inside, Edge, Ink);
end;

// DrawThemeBackground, in the theme's colours, and with the painter's marks of check boxes and radio buttons. The VCL's
// own calls come here too, and those of a task dialog, whose panels and push buttons are the painter's
function DrawPart(Data: HTHEME; DC: HDC; Part, State: Integer; const R: TRect; Clip: PRect): HRESULT; stdcall;

  // the part is a push button, or (Kind) a flat one of a tool bar. That OwnButton has one is known without Data: the
  // VCL can have opened that before there was a theme
  function IsButton(Kind: TPartClass): Boolean;
  begin
    Result := Part = BP_PUSHBUTTON;      // TP_BUTTON too
    if not Result then Exit;
    if OwnButton = nil then Result := IsData(Data, Kind) and InTask
    else Result := (Kind = pcToolBar) = ((OwnButton is TSpeedButton) and TSpeedButton(OwnButton).Flat);
  end;

  // False: the part is Windows' own
  function DrawOwn: Boolean;
  const
    UpperPanel = 1;            // TDLG_PRIMARYPANEL ...
    LowerPanel = 8;            // ... SECONDARYPANEL, with the buttons
    FooterLine = 17;           // ... FOOTNOTESEPARATOR
    LowerPanels = [LowerPanel, 15, 16, FooterLine, 18];   // ... FOOTNOTEPANE, FOOTNOTEAREA, EXPANDEDFOOTERAREA
  var
    Outside, Inside, Edge, Ink, Ground: TColor;
    Down: Boolean;
  begin
    Result := True;
    Down := (OwnButton is TSpeedButton) and TSpeedButton(OwnButton).Down;
    if IsData(Data, pcButton) and (Part in [BP_CHECKBOX, BP_RADIOBUTTON]) then
      Painter.Mark(DC, R, Part = BP_RADIOBUTTON, State)
    else if IsButton(pcButton) then
    begin
      PartButtonColors(State, Outside, Inside, Edge, Ink);
      // one that stays down is as a checked button of a tool bar
      if Down then Painter.Box(DC, R, True, Outside, not OwnButton.Enabled)
      else RoundBox(DC, R, Inside, Edge, Outside);
    end
    else if (OwnButton <> nil) and IsButton(pcToolBar) then
    begin
      // one with Flat has a box only down, pressed or under the mouse (TS_NORMAL, TS_DISABLED)
      if Down or not (State in [1, 4]) then
        Painter.Box(DC, R, Down, TControlAccess(OwnButton.Parent).Color, not OwnButton.Enabled);
    end
    else if IsData(Data, pcTask) and (Part in [UpperPanel] + LowerPanels) then
    begin
      if Part = UpperPanel then Ground := clWindow else Ground := Painter.HeaderColor;
      Fill(DC, R, Ground);
      // over the lower panel, over the footer, and under the title bar, which can have the upper panel's colour; what
      // is in that panel is drawn on a part of it lower down
      if (Part in [LowerPanel, FooterLine]) or (Part = UpperPanel) and (R.Top = 0) then
        Fill(DC, Rect(R.Left, R.Top, R.Right, R.Top + 1), Painter.LineColor(Ground));
    end
    else
      Result := False;
  end;

  function Draw(DC: HDC; Clip: PRect): HRESULT;
  begin
    if Assigned(WindowsDrawPart) then Result := WindowsDrawPart(Data, DC, Part, State, R, Clip)
    else Result := UxTheme.DrawThemeBackground(Data, DC, Part, State, R, Clip);
  end;

var
  W, H, X, Y, Saved: Integer;
  B: TBuffer;
  Seen: Boolean;
begin
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (Painter = nil) or not Painter.OwnControls or LightNow or (W <= 0) or (H <= 0) then
  begin
    Result := Draw(DC, Clip);
    Exit;
  end;
  if Clip <> nil then Saved := ClipTo(DC, Clip^) else Saved := SaveDC(DC);
  if DrawOwn then
  begin
    RestoreDC(DC, Saved);
    Result := S_OK;
    Exit;
  end;
  B := BeginBuffer(DC, R);
  for Y := 0 to H - 1 do FillChar(RowOf(B, Y)^, W * SizeOf(Cardinal), 0);
  Result := Draw(B.DC, nil);
  GdiFlush;
  // a part drawn without an opacity cannot be told from what is empty
  Seen := False;
  Y := 0;
  while (Y < H) and not Seen do
  begin
    X := 0;
    while (X < W) and (RowOf(B, Y)[X] shr 24 = 0) do Inc(X);
    Seen := X < W;
    Inc(Y);
  end;
  if Seen then
  begin
    for Y := 0 to H - 1 do
    begin
      if Painter.Dark and IsData(Data, pcTask) then TurnPixels(RowOf(B, Y), W, False);   // opened in the light style
      TintPixels(RowOf(B, Y), W, False, Painter.Accent);
    end;
    EndBuffer(B, beMix);
  end
  else
  begin
    EndBuffer(B, beDrop);
    Result := Draw(DC, nil);
  end;
  RestoreDC(DC, Saved);
end;

const
  TextProp = 3803;             // TMT_TEXTCOLOR

// GetThemeColor: RAD Studio's VCL draws the caption of a disabled button in Windows' colour, the painter's here
function PartColor(Data: HTHEME; Part, State, Prop: Integer; out Color: COLORREF): HRESULT; stdcall;
begin
  Result := S_OK;
  if (OwnButton <> nil) and not OwnButton.Enabled and (Prop = TextProp) then Color := ColorToRGB(clBtnShadow)
  else Result := WindowsPartColor(Data, Part, State, Prop, Color);
end;

// The pixels of List's images taken into Images, or (Back) put from there into the list's own bitmap, but for images of
// another size
procedure CopyPixels(List: TCustomImageList; var Images: TImagePixels; Back: Boolean);
var
  Info: TImageInfo;
  Bmp: Windows.TBitmap;
  Head: TBitmapInfo;
  Bits: array of Cardinal;
  Place: TRect;
  DC: HDC;
  I, Y, W, Size: Integer;
begin
  if not Back then Images := nil;
  if not ImageList_GetImageInfo(List.Handle, 0, Info) or
    (GetObject(Info.hbmImage, SizeOf(Bmp), @Bmp) = 0) then Exit;
  FillChar(Head, SizeOf(Head), 0);
  Head.bmiHeader.biSize := SizeOf(Head.bmiHeader);
  Head.bmiHeader.biWidth := Bmp.bmWidth;
  Head.bmiHeader.biHeight := -Abs(Bmp.bmHeight);   // from the top, as the images' places are
  Head.bmiHeader.biPlanes := 1;
  Head.bmiHeader.biBitCount := 32;
  SetLength(Bits, Bmp.bmWidth * Abs(Bmp.bmHeight));
  DC := GetDC(0);
  if GetDIBits(DC, Info.hbmImage, 0, Abs(Bmp.bmHeight), @Bits[0], Head, DIB_RGB_COLORS) <> 0 then
  begin
    if not Back then SetLength(Images, List.Count);
    for I := 0 to Min(List.Count, Length(Images)) - 1 do
    begin
      if not ImageList_GetImageInfo(List.Handle, I, Info) then Continue;
      Place := Info.rcImage;
      W := Place.Right - Place.Left;
      Size := W * (Place.Bottom - Place.Top);
      if not Back then SetLength(Images[I], Size)
      else if Length(Images[I]) <> Size then Continue;
      for Y := 0 to Place.Bottom - Place.Top - 1 do
        if Back then
          Move(Images[I][Y * W], Bits[(Place.Top + Y) * Bmp.bmWidth + Place.Left], W * SizeOf(Cardinal))
        else
          Move(Bits[(Place.Top + Y) * Bmp.bmWidth + Place.Left], Images[I][Y * W], W * SizeOf(Cardinal));
    end;
    if Back then SetDIBits(DC, Info.hbmImage, 0, Abs(Bmp.bmHeight), @Bits[0], Head, DIB_RGB_COLORS);
  end;
  ReleaseDC(0, DC);
end;

// The images of List turned round, in the list's own bitmap; one with a light outline is for a dark ground and stays.
// Before, After: their pixels
procedure TurnImages(List: TCustomImageList; out Before, After: TImagePixels);
const
  Light = 0.65;                // the lightness of an outline from which on an image stays
var
  Image: TPixelRow;
  I, K, W: Integer;
  Opaque: Boolean;

  // Image, W px wide, has a light outline, by the outermost pixels of its rows and columns: a dark ground's image can
  // have a dark surface, and a light ground's a light one
  function IsLight: Boolean;
  var
    H, X, Y, Count: Integer;
    Most: Cardinal;
    Sum: Single;

    // the first pixel seen from At on, Step by Step, at most Number of them
    procedure Look(At, Step, Number: Integer);
    var
      Low, High: Integer;
    begin
      while (Number > 0) and (Image[At] shr 24 < Most) do
      begin
        Inc(At, Step);
        Dec(Number);
      end;
      if Number = 0 then Exit;
      Span(Image[At], Low, High);
      Sum := Sum + Min((Low + High) / (2 * (Image[At] shr 24)), 1);
      Inc(Count);
    end;

  begin
    H := Length(Image) div W;
    Most := 0;
    for X := 0 to High(Image) do Most := Max(Most, Image[X] shr 24);
    Most := Max(Most div 2, 1);   // a disabled image is see-through as a whole, an edge in part
    Count := 0;
    Sum := 0;
    for Y := 0 to H - 1 do
    begin
      Look(Y * W, 1, W);
      Look(Y * W + W - 1, -1, W);
    end;
    for X := 0 to W - 1 do
    begin
      Look(X, W, H);
      Look((H - 1) * W + X, -W, H);
    end;
    Result := (Count > 0) and (Sum / Count >= Light);
  end;

begin
  CopyPixels(List, Before);
  SetLength(After, Length(Before));
  W := List.Width;
  Opaque := True;              // no opacity in them: the mask tells what is seen
  for I := 0 to High(Before) do
    for K := 0 to High(Before[I]) do Opaque := Opaque and (Before[I][K] shr 24 = 0);
  for I := 0 to High(Before) do
  begin
    Image := Copy(Before[I]);
    if (Length(Image) > 0) and (Opaque or not IsLight) then TurnPixels(@Image[0], Length(Image), Opaque);
    After[I] := Image;
  end;
  CopyPixels(List, After, True);
end;

{ The system colours }

// the theme has a colour of its own in the place of the system's Index
function IsTaken(Index: Integer): Boolean;
begin
  Result := not LightNow and (Index >= 0) and (Index <= LastSysColor) and (SysColors[Index] <> clNone);
end;

function ThemeSysColor(Index: Integer): DWORD; stdcall;
begin
  if IsTaken(Index) then Result := SysColors[Index] else Result := WindowsSysColor(Index);
end;

function ThemeSysBrush(Index: Integer): HBRUSH; stdcall;
begin
  if IsTaken(Index) then Result := BrushOf(SysColors[Index]) else Result := WindowsSysBrush(Index);
end;

// Dots with squares of Size px: the one in the corner is white, so a line of them begins with a dot
procedure NeedDots(Size: Integer);
var
  DC: HDC;
  Bits: PPixels;
begin
  if Size = DotSize then Exit;
  if Dots <> 0 then DeleteObject(Dots);
  DC := PixelDC(2 * Size, 2 * Size, Bits);
  Fill(DC, Rect(0, 0, 2 * Size, 2 * Size), clWhite);
  Fill(DC, Rect(Size, 0, 2 * Size, Size), clBlack);
  Fill(DC, Rect(0, Size, Size, 2 * Size), clBlack);
  Dots := CreatePatternBrush(GetCurrentObject(DC, OBJ_BITMAP));
  FreeWithBitmap(DC);
  DotSize := Size;
end;

// DrawFocusRect, whose dots are single pixels at every DPI, with dots as large as the DPI has them. As with Windows'
// the pixels are inverted, so that the same line drawn again takes it away. A bitmap's DC does not tell its control:
// that is the one with the focus
function ThemeFocusRect(DC: HDC; const R: TRect): BOOL; stdcall;

  // one side, whose squares begin at its own corner: they are whole at each
  procedure Side(X, Y, W, H: Integer);
  var
    Corner: TPoint;
  begin
    Corner := Point(X, Y);
    LPtoDP(DC, Corner, 1);
    SetBrushOrgEx(DC, Corner.X, Corner.Y, nil);
    SelectObject(DC, Dots);    // takes the new origin
    PatBlt(DC, X, Y, W, H, PATINVERT);
  end;

var
  Wnd: HWND;
  Control: TWinControl;
  Size, W, H: Integer;
  Origin: TPoint;
  Old: HBRUSH;
begin
  Wnd := WindowFromDC(DC);
  if Wnd = 0 then Wnd := GetFocus;
  Control := FindControl(Wnd);
  Size := 1;
  if (Painter <> nil) and Painter.OwnControls then
    if Control <> nil then Size := ScaledFor(Control, 1) else Size := ThemeUi_AtDpi(1, ThemeUi_DpiOf(Wnd));
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (Size <= 1) or (W <= 3 * Size) or (H <= 3 * Size) then
  begin
    Result := WindowsFocusRect(DC, R);
    Exit;
  end;
  NeedDots(Size);
  GetBrushOrgEx(DC, Origin);
  Old := SelectObject(DC, Dots);
  Side(R.Left, R.Top, W, Size);
  Side(R.Left, R.Bottom - Size, W, Size);
  // the left and the right one between those, after a gap
  Side(R.Left, R.Top + 2 * Size, Size, H - 3 * Size);
  Side(R.Right - Size, R.Top + 2 * Size, Size, H - 3 * Size);
  SelectObject(DC, Old);
  SetBrushOrgEx(DC, Origin.X, Origin.Y, nil);
  Result := True;
end;

type
  PPlace = ^Pointer;           // of an imported function's address

// how far the module's table Index (IMAGE_DIRECTORY_ENTRY_...) is from its start, Base; 0: it has none
function TableOf(Base: PAnsiChar; Index: Integer): DWORD;
const
  Tables = 24 + {$IFDEF WIN64} 112 {$ELSE} 96 {$ENDIF};          // from the PE header
begin
  Result := PDWORD(Base + PInteger(Base + $3C)^ + Tables + 8 * Index)^;
end;

// calls by way of Place lead to Proc from now on
function SetPlace(Place: PPlace; Proc: Pointer): Boolean;
var
  Old: DWORD;
begin
  Result := VirtualProtect(Place, SizeOf(Pointer), PAGE_READWRITE, @Old);
  if not Result then Exit;
  Place^ := Proc;
  VirtualProtect(Place, SizeOf(Pointer), Old, @Old);
end;

// the calls Module makes of a function of Lib lead to Proc from now on; the function itself, nil for none
function Redirect(Module: HMODULE; const Name: string; Proc: Pointer; const Lib: string = user32): Pointer;
type
  TImport = packed record      // IMAGE_IMPORT_DESCRIPTOR
    Names, Stamp, Chain, Module, Places: DWORD;
  end;
  PImport = ^TImport;
var
  Base: PAnsiChar;
  Import: PImport;
  Place: PPlace;
begin
  Result := GetProcAddress(GetModuleHandle(PChar(Lib)), PAnsiChar(AnsiString(Name)));
  Base := PAnsiChar(Module);
  Import := PImport(Base + TableOf(Base, 1 {IMPORT}));
  while Import^.Module <> 0 do
  begin
    Place := PPlace(Base + Import^.Places);
    while Place^ <> nil do
    begin
      if Place^ = Result then SetPlace(Place, Proc);
      Inc(Place);
    end;
    Inc(Import);
  end;
end;

// The calls of comctl32.dll, which draws Windows' controls and task dialogs, of a function of uxtheme.dll. It looks for
// the function's address as it needs it first: here it is told by the name, or the number, it would look for. Nil: it
// does not call the function so
function RedirectControls(const Name: string; Proc: Pointer): Pointer;

  // Windows' own one, not that of ThemeProcAddress
  function Find(Lib: HMODULE; Name: PAnsiChar): Pointer;
  begin
    {$IFNDEF UNICODE}
    if Assigned(WindowsProcAddress) then Result := WindowsProcAddress(Lib, Name) else
    {$ENDIF}
    Result := GetProcAddress(Lib, Name);
  end;

type
  TDelayed = packed record     // IMAGE_DELAYLOAD_DESCRIPTOR
    Attributes, Module, Handle, Places, Names, Bound, Unload, Stamp: DWORD;
  end;
  PDelayed = ^TDelayed;
  PName = ^LONG_PTR;
var
  Base, Wanted: PAnsiChar;
  Table: DWORD;
  Lib: HMODULE;
  Func: Pointer;
  Import: PDelayed;
  Place: PPlace;
  Id: PName;
begin
  Result := nil;
  Base := PAnsiChar(GetModuleHandle(comctl32));
  Lib := GetModuleHandle(StyleLib);
  Func := Find(Lib, PAnsiChar(AnsiString(Name)));
  if (Base = nil) or (Func = nil) then Exit;
  Table := TableOf(Base, 13 {DELAY_IMPORT});
  if Table = 0 then Exit;
  Import := PDelayed(Base + Table);
  while Import^.Module <> 0 do
  begin
    if SameText(string(AnsiString(Base + Import^.Module)), StyleLib) then
    begin
      Place := PPlace(Base + Import^.Places);
      Id := PName(Base + Import^.Names);
      while Id^ <> 0 do
      begin
        if Id^ < 0 then Wanted := PAnsiChar(Id^ and $FFFF) else Wanted := Base + Id^ + 2;
        if (Find(Lib, Wanted) = Func) and SetPlace(Place, Proc) then Result := Func;
        Inc(Place);
        Inc(Id);
      end;
    end;
    Inc(Import);
  end;
end;

// OpenThemeData, or with a Dpi OpenThemeDataForDpi; Own: for a part in the theme's colours, in a dark theme of Windows'
// dark styles
function OpenData(Wnd: HWND; Classes: LPCWSTR; Dpi: UINT; Own: Boolean): HTHEME;
const
  Names: array[TPartClass] of string = ('Button', 'ToolBar', 'TaskDialog', 'TaskDialogStyle');
  Styles: array[Boolean] of string = (DarkStyle, DarkBarStyle);
var
  Cls: string;
  Kind: TPartClass;
  Known: Boolean;
  I: Integer;

  function Open(const Classes: WideString): HTHEME;
  begin
    if Dpi = 0 then Result := WindowsThemeData(Wnd, PWideChar(Classes))
    else Result := WindowsThemeDataForDpi(Wnd, PWideChar(Classes), Dpi);
  end;

begin
  Result := 0;
  Cls := string(WideString(Classes));
  Kind := High(Kind);
  while (Kind > Low(Kind)) and not SameText(Cls, Names[Kind]) do Dec(Kind);
  Known := SameText(Cls, Names[Kind]);
  // a task dialog's own classes have other margins in the dark style
  if Own and (Painter <> nil) and Painter.Dark and not (Known and (Kind in [pcTask, pcTaskText])) then
    Result := Open(Styles[SameText(Cls, 'Progress')] + '::' + Cls);
  if Result = 0 then Result := Open(Classes);
  if Result = 0 then Exit;
  for I := 0 to High(PartData) do
    if PartData[I].Data = Result then
    begin
      if Known and (PartData[I].Kind = Kind) then
      begin
        Inc(PartData[I].Count);
        Exit;
      end;
      PartData[I].Data := 0;   // one closed by Windows' own code can come again for another class
    end;
  if not Known then Exit;
  I := 0;
  while (I < Length(PartData)) and (PartData[I].Data <> 0) do Inc(I);
  if I = Length(PartData) then SetLength(PartData, I + 1);
  PartData[I].Data := Result;
  PartData[I].Kind := Kind;
  PartData[I].Count := 1;
end;

// CloseThemeData, of the program's own code, which opens its data by OpenData
function CloseData(Data: HTHEME): HRESULT; stdcall;
var
  I: Integer;
begin
  for I := 0 to High(PartData) do
    if (PartData[I].Data <> 0) and (PartData[I].Data = Data) then
    begin
      Dec(PartData[I].Count);
      if PartData[I].Count = 0 then PartData[I].Data := 0;
    end;
  Result := WindowsCloseData(Data);
end;

// the parts the VCL draws by Windows' styles
function ThemeData(Wnd: HWND; Classes: LPCWSTR): HTHEME; stdcall;
begin
  Result := OpenData(Wnd, Classes, 0, Wnd = 0);
end;

{$IFNDEF UNICODE}
// The same at the DPI of a window. A VCL for Delphi 7 that knows of it looks for the function by its name
function ThemeDataForDpi(Wnd: HWND; Classes: LPCWSTR; Dpi: UINT): HTHEME; stdcall;
begin
  Result := OpenData(Wnd, Classes, Dpi, Wnd = 0);
end;

function ThemeProcAddress(Module: HMODULE; Name: PAnsiChar): Pointer; stdcall;
begin
  Result := WindowsProcAddress(Module, Name);
  // a function can be asked for by its number too
  if (Result = nil) or (DWORD(Name) <= $FFFF) or (StrComp(Name, 'OpenThemeDataForDpi') <> 0) then Exit;
  @WindowsThemeDataForDpi := Result;
  Result := @ThemeDataForDpi;
end;
{$ENDIF}

{ The task dialogs: what Windows draws in them, by its calls of uxtheme.dll. All its other controls make these too }

// A tool bar's too, at the DPI of its form as in ControlMetric: the arrow of its drop-down buttons has other sizes. Not
// that of a control on it, which can open its own while the bar is at work
function TaskThemeData(Wnd: HWND; Classes: LPCWSTR): HTHEME; stdcall;
begin
  if InTask then Result := OpenData(Wnd, Classes, 0, True)
  else if (BarAtWork <> nil) and (FindControl(Wnd) = BarAtWork) and Assigned(WindowsThemeDataForDpi) and
    (LaidOutFor(BarAtWork) <> ThemeUi_DpiOf(Wnd)) then
    Result := WindowsThemeDataForDpi(Wnd, Classes, LaidOutFor(BarAtWork))
  else Result := ControlsThemeData(Wnd, Classes);
end;

// that of the dialog itself, which has no window yet as it calls this first
function TaskThemeDataForDpi(Wnd: HWND; Classes: LPCWSTR; Dpi: UINT): HTHEME; stdcall;
begin
  if TasksThemed then Result := OpenData(Wnd, Classes, Dpi, True)
  else Result := WindowsThemeDataForDpi(Wnd, Classes, Dpi);
end;

function TaskDrawPart(Data: HTHEME; DC: HDC; Part, State: Integer; const R: TRect; Clip: PRect): HRESULT; stdcall;
begin
  if InTask then Result := DrawPart(Data, DC, Part, State, R, Clip)
  else Result := WindowsDrawPart(Data, DC, Part, State, R, Clip);
end;

// what the dialog draws without a control. Windows has its check box look disabled, which it never is
function TaskDrawPartEx(Data: HTHEME; DC: HDC; Part, State: Integer; const R: TRect; Options: Pointer): HRESULT;
  stdcall;
type
  POptions = ^TOptions;
  TOptions = packed record     // DTBGOPTS
    Size, Flags: DWORD;
    Clip: TRect;
  end;
var
  Clip: PRect;
begin
  if not InTask then
  begin
    Result := WindowsDrawPartEx(Data, DC, Part, State, R, Options);
    Exit;
  end;
  Clip := nil;
  if (Options <> nil) and (POptions(Options)^.Flags and 1 {DTBG_CLIPRECT} <> 0) then Clip := @POptions(Options)^.Clip;
  if (Part = BP_CHECKBOX) and (State mod 4 = 0) and IsData(Data, pcButton) then Dec(State, 3);
  Result := DrawPart(Data, DC, Part, State, R, Clip);
end;

// the texts of push buttons, radio buttons and command links
function TaskDrawTextEx(Data: HTHEME; DC: HDC; Part, State: Integer; Text: LPCWSTR; Count: Integer; Flags: DWORD;
  const R: TRect; Given: Pointer): HRESULT; stdcall;
type
  POptions = ^TOptions;
  TOptions = record            // DTTOPTS
    Size, Flags, Color, Border, Shadow: DWORD;
    ShadowType: Integer;
    ShadowOffset: TPoint;
    BorderSize, FontProp, ColorProp, State: Integer;
    Overlay: BOOL;
    GlowSize: Integer;
    Callback: Pointer;
    Data: LPARAM;
  end;
const
  CommandLink = 6;             // BP_COMMANDLINK
var
  Options: TOptions;
  Outside, Inside, Edge, Ink: TColor;
begin
  if not InTask or not IsData(Data, pcButton) then
  begin
    Result := WindowsDrawTextEx(Data, DC, Part, State, Text, Count, Flags, R, Given);
    Exit;
  end;
  if Part = BP_PUSHBUTTON then PartButtonColors(State, Outside, Inside, Edge, Ink)
  else if State mod 4 = 0 then Ink := Painter.GrayColor           // ..._DISABLED, of each kind of mark
  else if Part = CommandLink then Ink := Painter.Accent
  else Ink := clWindowText;
  FillChar(Options, SizeOf(Options), 0);
  if Given <> nil then Options := POptions(Given)^;
  Options.Size := SizeOf(Options);
  Options.Flags := Options.Flags and not 128 {DTT_COLORPROP} or 1 {DTT_TEXTCOLOR};
  Options.Color := ColorToRGB(Ink);
  Result := WindowsDrawTextEx(Data, DC, Part, State, Text, Count, Flags, R, @Options);
end;

function TaskDrawText(Data: HTHEME; DC: HDC; Part, State: Integer; Text: LPCWSTR; Count: Integer; Flags, Flags2: DWORD;
  const R: TRect): HRESULT; stdcall;
begin
  if InTask and IsData(Data, pcButton) then Result := TaskDrawTextEx(Data, DC, Part, State, Text, Count, Flags, R, nil)
  else Result := WindowsDrawText(Data, DC, Part, State, Text, Count, Flags, Flags2, R);
end;

// the texts with links, which have no style of Windows'
function TaskSysColor(Index: Integer): DWORD; stdcall;
begin
  if InTask then Result := ThemeSysColor(Index) else Result := WindowsSysColor(Index);
end;

// the colours of the dialog's own texts, asked for before any of its windows is there
function TaskThemeColor(Data: HTHEME; Part, State, Prop: Integer; out Color: COLORREF): HRESULT; stdcall;
const
  Instruction = 2;             // TDLG_MAININSTRUCTIONPANE
var
  Light: Boolean;
begin
  Result := WindowsThemeColor(Data, Part, State, Prop, Color);
  if (Prop <> TextProp) or not TasksThemed or not IsData(Data, pcTaskText) then Exit;
  Light := LightNow;
  LightNow := False;           // as in TaskWndProc
  if Part = Instruction then Color := Painter.Accent else Color := ColorToRGB(clWindowText);
  LightNow := Light;
end;

// what a theme with colours needs of the whole program, once: its calls for Windows' colours come here from then on,
// and those for the line of the focus, which Windows' controls make too
procedure BeginColors;
begin
  if Assigned(WindowsSysColor) then Exit;
  @WindowsSysColor := Redirect(HInstance, 'GetSysColor', @ThemeSysColor);
  @WindowsSysBrush := Redirect(HInstance, 'GetSysColorBrush', @ThemeSysBrush);
  @WindowsFocusRect := Redirect(HInstance, 'DrawFocusRect', @ThemeFocusRect);
  Redirect(GetModuleHandle(comctl32), 'DrawFocusRect', @ThemeFocusRect);
end;

// what a theme with colours needs, once: the VCL's calls that draw by Windows' styles come here from then on
procedure BeginParts;
begin
  if Assigned(WindowsThemeData) then Exit;
  // the functions of uxtheme.dll are there with it
  {$IFDEF UNICODE} StyleServices.Enabled; {$ELSE} ThemeServices.UpdateThemes; {$ENDIF}
  @WindowsThemeData := @UxTheme.OpenThemeData;
  if Assigned(WindowsThemeData) then UxTheme.OpenThemeData := ThemeData;
  @WindowsCloseData := @UxTheme.CloseThemeData;
  if Assigned(WindowsCloseData) then UxTheme.CloseThemeData := CloseData;
  @WindowsDrawPart := @UxTheme.DrawThemeBackground;
  if Assigned(WindowsDrawPart) then UxTheme.DrawThemeBackground := DrawPart;
  @WindowsPartColor := @UxTheme.GetThemeColor;
  if Assigned(WindowsPartColor) then @UxTheme.GetThemeColor := @PartColor;
  {$IFNDEF UNICODE} ThemeServices.UpdateThemes; {$ENDIF}
end;

// what the box of MessageBox has and a task dialog has not of its own; Flags: MessageBox's
function TaskBoxCallback(Wnd: HWND; Msg: UINT; WParam: WPARAM; LParam: LPARAM; Flags: LONG_PTR): HRESULT; stdcall;
begin
  Result := S_OK;
  if Msg <> 0 {TDN_CREATED} then Exit;
  if Flags and (MB_TOPMOST or MB_SYSTEMMODAL) <> 0 then
    SetWindowPos(Wnd, HWND_TOPMOST, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
  if Flags and MB_SETFOREGROUND <> 0 then SetForegroundWindow(Wnd);
end;

// S with spaces in the place of its tabs, up to every eighth character of a line: a task dialog leaves tabs out
function WithoutTabs(S: PWideChar): WideString;
var
  Column: Integer;
begin
  Result := '';
  Column := 0;
  while (S <> nil) and (S^ <> #0) do
  begin
    if S^ = #9 then
      repeat
        Result := Result + ' ';
        Inc(Column);
      until Column mod 8 = 0
    else
    begin
      Result := Result + S^;
      if S^ = #10 then Column := 0 else Inc(Column);
    end;
    Inc(S);
  end;
end;

// The box of MessageBox as a task dialog, with the buttons, their captions, the icon and the result it has; False: it
// was not shown, as it has something a task dialog has not, or no theme has its colours in one
function ShowTaskBox(Wnd: HWND; Text, Caption: PWideChar; Flags: UINT; out Button: Integer): Boolean;
type
  TButtonInfo = packed record  // TASKDIALOG_BUTTON
    Id: Integer;
    Text: PWideChar;
  end;
  TConfig = packed record      // TASKDIALOGCONFIG
    Size: UINT;
    Parent: HWND;
    Instance: HINST;
    Flags, CommonButtons: DWORD;
    Title, Icon, Instruction, Content: PWideChar;
    ButtonCount: UINT;
    Buttons: Pointer;
    DefaultButton: Integer;
    RadioCount: UINT;
    Radios: Pointer;
    DefaultRadio: Integer;
    Verification, Expanded, ExpandedControl, CollapsedControl, FooterIcon, Footer: PWideChar;
    Callback: Pointer;
    Data: LONG_PTR;
    Width: UINT;
  end;
const
  // the results of the buttons, by the kind of box (MB_OK to MB_CANCELTRYCONTINUE)
  Kinds: array[0..6] of string[3] = (#1, #1#2, #3#4#5, #6#7#2, #6#7, #4#2, #2#10#11);
  // by MB_ICONHAND, MB_ICONQUESTION, MB_ICONEXCLAMATION, MB_ICONASTERISK: TD_ERROR_ICON, IDI_QUESTION, TD_WARNING_ICON,
  // TD_INFORMATION_ICON
  Icons: array[0..4] of Word = (0, $FFFE, 32514, $FFFF, $FFFD);
  // MB_HELP, MB_USERICON, MB_RIGHT, MB_RTLREADING, MB_DEFAULT_DESKTOP_ONLY, MB_SERVICE_NOTIFICATION
  Others = $4000 or $80 or $80000 or $100000 or $20000 or $200000;
  AllowCancel = $8;            // TDF_ALLOW_DIALOG_CANCELLATION
  ByContent = $1000000;        // TDF_SIZE_TO_CONTENT: its lines are not broken before they have to be
var
  Show: function(const Config: TConfig; Button, Radio: PInteger; Checked: PBOOL): HRESULT; stdcall;
  CaptionOf: function(Index: UINT): PWideChar; stdcall;
  Config: TConfig;
  Buttons: array[0..2] of TButtonInfo;
  Mask: {$IFDEF UNICODE} TArithmeticExceptionMask {$ELSE} TFPUExceptionMask {$ENDIF};
  Error, Content: WideString;
  I, Kind: Integer;
begin
  Result := False;
  Kind := Flags and $F;
  I := (Flags shr 4) and $F;
  // without a window all of the thread's are to be disabled
  if not TasksThemed or (Kind > High(Kinds)) or (I > High(Icons)) or (Flags and Others <> 0) or
    (Wnd = 0) and (Flags and MB_TASKMODAL <> 0) then Exit;
  @Show := GetProcAddress(GetModuleHandle(comctl32), 'TaskDialogIndirect');
  @CaptionOf := GetProcAddress(GetModuleHandle(user32), 'MB_GetString');
  if not Assigned(Show) or not Assigned(CaptionOf) then Exit;
  FillChar(Config, SizeOf(Config), 0);
  Config.Size := SizeOf(Config);
  Config.Parent := Wnd;
  Config.Flags := ByContent;
  // as MessageBox, which can be closed without an answer when that means Cancel, or OK alone
  if (Kind = MB_OK) or (Pos(#2, string(Kinds[Kind])) > 0) then Config.Flags := Config.Flags or AllowCancel;
  Error := LoadResString(@SMsgDlgError);
  if Caption = nil then Caption := PWideChar(Error)
  else if Caption^ = #0 then Caption := ' ';     // or it would have the program's file name
  Config.Title := Caption;
  Config.Icon := PWideChar(LONG_PTR(Icons[I]));
  Content := WithoutTabs(Text);
  Config.Content := PWideChar(Content);
  Config.ButtonCount := Length(Kinds[Kind]);
  Config.Buttons := @Buttons;
  for I := 0 to Config.ButtonCount - 1 do
  begin
    Buttons[I].Id := Ord(Kinds[Kind][I + 1]);
    Buttons[I].Text := CaptionOf(Buttons[I].Id - 1);
  end;
  I := (Flags shr 8) and $F;   // MB_DEFBUTTON1 to MB_DEFBUTTON4
  if I >= Integer(Config.ButtonCount) then I := 0;
  Config.DefaultButton := Buttons[I].Id;
  Config.Callback := @TaskBoxCallback;
  Config.Data := Flags;
  // Windows' code divides by zero and the like, which the program's settings would make an error
  Mask := SetExceptionMask([exInvalidOp, exDenormalized, exZeroDivide, exOverflow, exUnderflow, exPrecision]);
  try
    Result := Succeeded(Show(Config, @Button, nil, nil));
  finally
    SetExceptionMask(Mask);
  end;
  if Kind = MB_OK then Button := IDOK;
end;

function ThemeMessageBoxW(Wnd: HWND; Text, Caption: PWideChar; Flags: UINT): Integer; stdcall;
begin
  if not ShowTaskBox(Wnd, Text, Caption, Flags, Result) then Result := WindowsMessageBoxW(Wnd, Text, Caption, Flags);
end;

function ThemeMessageBoxA(Wnd: HWND; Text, Caption: PAnsiChar; Flags: UINT): Integer; stdcall;

  // S in Windows' code page, as MessageBox takes it: the program's strings can have another one
  function Wide(S: PAnsiChar): WideString;
  var
    L: Integer;
  begin
    L := MultiByteToWideChar(CP_ACP, 0, S, -1, nil, 0);
    SetLength(Result, Max(L - 1, 0));
    if L > 1 then MultiByteToWideChar(CP_ACP, 0, S, -1, PWideChar(Result), L);
  end;

var
  Content, Title: WideString;
  P: PWideChar;
begin
  Content := Wide(Text);
  Title := Wide(Caption);
  if Caption = nil then P := nil else P := PWideChar(Title);
  if not ShowTaskBox(Wnd, PWideChar(Content), P, Flags, Result) then
    Result := WindowsMessageBoxA(Wnd, Text, Caption, Flags);
end;

// What Windows' controls need in every theme, once: see ControlMetric and TaskThemeData
procedure BeginControls;
begin
  if Assigned(ControlsThemeData) then Exit;
  if Assigned(MetricsForDpi) then Redirect(GetModuleHandle(comctl32), 'GetSystemMetricsForDpi', @ControlMetric);
  LoadLibrary(StyleLib);       // comctl32.dll loads it as it needs it first
  @WindowsThemeDataForDpi := RedirectControls('OpenThemeDataForDpi', @TaskThemeDataForDpi);
  @ControlsThemeData := RedirectControls('OpenThemeData', @TaskThemeData);
end;

// What a task dialog with the theme's colours needs, once. The texts' colours come last: without the panels' they could
// not be read
procedure BeginTasks;
begin
  if TasksBegun or not Assigned(WindowsThemeData) or not Assigned(WindowsDrawPart) then Exit;
  TasksBegun := True;
  @WindowsDrawTextEx := RedirectControls('DrawThemeTextEx', @TaskDrawTextEx);
  @WindowsDrawPartEx := RedirectControls('DrawThemeBackgroundEx', @TaskDrawPartEx);
  @WindowsDrawText := RedirectControls('DrawThemeText', @TaskDrawText);
  if Assigned(WindowsDrawTextEx) and Assigned(WindowsThemeDataForDpi) and Assigned(WindowsDrawPartEx) and
    Assigned(WindowsDrawText) and Assigned(ControlsThemeData) and
    (RedirectControls('DrawThemeBackground', @TaskDrawPart) <> nil) then
    @WindowsThemeColor := RedirectControls('GetThemeColor', @TaskThemeColor);
  if not Assigned(WindowsThemeColor) then Exit;
  Redirect(GetModuleHandle(comctl32), 'GetSysColor', @TaskSysColor);
  @WindowsMessageBoxA := Redirect(HInstance, 'MessageBoxA', @ThemeMessageBoxA);
  @WindowsMessageBoxW := Redirect(HInstance, 'MessageBoxW', @ThemeMessageBoxW);
end;

// Windows' own menus and file dialogs dark, or as the user has them
procedure SetAppMode(Dark: Boolean);
const
  Modes: array[Boolean] of Integer = (0 {Default}, 2 {ForceDark});
var
  SetMode: function(Mode: Integer): Integer; stdcall;
  Flush: procedure; stdcall;
begin
  // SetPreferredAppMode, without a name, from Windows 10 1903 on (another function before that)
  if WindowsBuild < 18362 then Exit;
  @SetMode := GetProcAddress(GetModuleHandle(StyleLib), PAnsiChar(135));
  if Assigned(SetMode) then SetMode(Modes[Dark]);
  // FlushMenuThemes: the menus already drawn in the other mode are not kept
  @Flush := GetProcAddress(GetModuleHandle(StyleLib), PAnsiChar(136));
  if Assigned(Flush) then Flush;
end;

procedure ThemeUi_Exclude(const Classes: array of TControlClass);
var
  I: Integer;
begin
  for I := Low(Classes) to High(Classes) do
  begin
    SetLength(Excluded, Length(Excluded) + 1);
    Excluded[High(Excluded)] := Classes[I];
  end;
end;

// as without a theme: Windows' colours, no painter, no window hooked as it is made
procedure DropTheme;
var
  I: Integer;
begin
  for I := 0 to LastSysColor do SysColors[I] := clNone;
  FreeAndNil(Painter);
  if CreationHook <> 0 then UnhookWindowsHookEx(CreationHook);
  CreationHook := 0;
end;

// the painter and the colours of the theme Name, for what is drawn from now on
procedure TakeTheme(const Name: string);
var
  I: Integer;
  Titles: Boolean;
begin
  I := PaletteOf(Name);
  Titles := (Painter <> nil) and (Painter.BarLead > 0);
  // A method of it can be at work: a button on a title bar that opened the dialog the theme was chosen in. It does
  // nothing more once that is done (TColorPainter.TakeMessage)
  DropTheme;
  TakePopups;
  if KnownImages = nil then KnownImages := TKnownImages.Create(nil);
  {$IFNDEF UNICODE}
  // in System too: the VCL looks for OpenThemeDataForDpi once, and calls what it has found in every later theme
  if not Assigned(WindowsProcAddress) then
    @WindowsProcAddress := Redirect(HInstance, 'GetProcAddress', @ThemeProcAddress, kernel32);
  {$ENDIF}
  BeginControls;
  if I < 0 then Painter := TThemePainter.Create(SystemName)
  else
  begin
    BeginColors;
    BeginParts;
    BeginTasks;
    Painter := TColorPainter.Create(Palettes[I]);
    if Titles then TColorPainter(Painter).TakeTitleSizes;      // of the forms that have a title row already
  end;
  if Assigned(WindowsSysColor) then SetAppMode(Painter.Dark);
  CreationHook := SetWindowsHookEx(WH_CBT, @CreationProc, 0, GetCurrentThreadId);
end;

var
  FromOthers: Boolean;         // the theme ChangeTheme brings is another program's
  InShared: Boolean;           // KeepShared is at work: what it leads to is not told the others
  NextTheme: string;           // the one TakeForms brings, '' when Painter is that already
  ChangeTimer: WPARAM;         // ChangeTheme is called by this timer, 0: it is not

// the control with the focus, which can be in a window of its own in it
function FocusedControl: TWinControl;
var
  Wnd: HWND;
begin
  Wnd := GetFocus;
  Result := FindControl(Wnd);
  while (Result = nil) and (Wnd <> 0) do
  begin
    Wnd := GetAncestor(Wnd, GA_PARENT);
    Result := FindControl(Wnd);
  end;
end;

// Form as it is seen now, in a window over it: what goes on under that is not seen. 0: nothing of the form is. What
// lies over the form, as the program the user works in, stays over that window: the picture has a part of it
function CoverOf(Form: TCustomForm): HWND;
var
  R: TRect;
  Seen, DC: HDC;
  Bits: PPixels;
  W, H, I: Integer;
begin
  Result := 0;
  if (Form.Parent <> nil) or not Form.HandleAllocated or not IsWindowVisible(Form.Handle) or IsIconic(Form.Handle) then
    Exit;
  GetWindowRect(Form.Handle, R);
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W <= 0) or (H <= 0) then Exit;
  DC := PixelDC(W, H, Bits);
  Seen := GetDC(0);
  BitBlt(DC, 0, 0, W, H, Seen, R.Left, R.Top, SRCCOPY);
  ReleaseDC(0, Seen);
  GdiFlush;                    // the pixels are there
  for I := 0 to W * H - 1 do Bits[I] := Bits[I] or $FF000000;
  SetLayer(Result, 0, R, DC);
  FreeWithBitmap(DC);
  ShowOver(Result, Form.Handle, True);         // over the window of a title bar's buttons too
end;

// The forms that are there in the theme NextTheme. With other sizes the VCL makes a tool bar's window anew, with those
// of the controls on it, and other windows when it is told of the colours: the one with the focus gets it again
procedure TakeForms;
var
  Focused: TWinControl;
  I: Integer;
  Form: TCustomForm;
  Hook: TFormHook;
  Resized: Boolean;
  Name: string;
begin
  Focused := FocusedControl;
  Name := NextTheme;
  NextTheme := '';             // one that is asked for from now on comes after this one
  if Name <> '' then
  begin
    Resized := Painter.OwnControls <> (PaletteOf(Name) >= 0);
    for I := 0 to Screen.CustomFormCount - 1 do
    begin
      Hook := TFormHook(PartOf(Screen.CustomForms[I], TFormHook));
      if Hook <> nil then Hook.TakeBack(Resized);
    end;
    TakeTheme(Name);
  end;
  // the VCL keeps what it has opened of Windows' styles
  {$IFDEF UNICODE} StyleServices.ApplyThemeChange; {$ELSE} ThemeServices.ApplyThemeChange; {$ENDIF}
  for I := 0 to Screen.CustomFormCount - 1 do
  begin
    Form := Screen.CustomForms[I];
    if not Form.HandleAllocated then Continue;
    HookOnce(Form, TFormHook);
    Painter.TakeWindow(Form);
    // the forms in a form are told by that
    if Form.Parent = nil then Form.Perform(WM_SYSCOLORCHANGE, 0, 0);
    Hook := TFormHook(PartOf(Form, TFormHook));
    if Form.Showing and not Hook.FTaken then Hook.TakeForm;
  end;
  if (Focused <> nil) and (FocusedControl <> Focused) and Focused.CanFocus then Focused.SetFocus;
  for I := 0 to Screen.CustomFormCount - 1 do
  begin
    Form := Screen.CustomForms[I];
    if (Form.Parent = nil) and Form.HandleAllocated and IsWindowVisible(Form.Handle) then PaintAll(Form.Handle);
    ShowCaptionBar(Form);
  end;
end;

// The theme that came from another program, for this one to keep and to show: as if it was chosen in its menus
procedure KeepShared;
var
  I: Integer;
begin
  if ThemeMenus = nil then Exit;
  InShared := True;
  try
    // a menu can go in its own event
    for I := ThemeMenus.Count - 1 downto 0 do
      if I < ThemeMenus.Count then
        with TThemeItem(ThemeMenus[I]) do
          if Assigned(FOnApply) then FOnApply(Painter.Theme, OptionsInUse);
  finally
    InShared := False;
  end;
end;

// the same, seen once it is done
procedure ChangeTheme;
var
  Covers: array of HWND;
  I: Integer;
begin
  SetLength(Covers, Screen.CustomFormCount);
  for I := 0 to High(Covers) do Covers[I] := CoverOf(Screen.CustomForms[I]);
  try
    TakeForms;
  finally
    for I := 0 to High(Covers) do
      if IsWindow(Covers[I]) then DestroyWindow(Covers[I]);
  end;
  if not FromOthers then Exit;
  FromOthers := False;
  KeepShared;
end;

procedure ChangeProc(Wnd: HWND; Msg: UINT; Id: WPARAM; Time: DWORD); stdcall;
begin
  KillTimer(0, ChangeTimer);
  ChangeTimer := 0;
  try
    ChangeTheme;
  except
    Application.HandleException(Application);
  end;
end;

// the theme Name, which is there, for all forms; the result: whether one is shown, which is that of a program that runs
function BringTheme(const Name: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to Screen.CustomFormCount - 1 do Result := Result or Screen.CustomForms[I].Showing;
  AskedTheme := Name;
  AskedTint := PanesTinted;
  if Painter <> nil then NextTheme := Name else TakeTheme(Name);
  if not Result then ChangeTheme
  else if ChangeTimer = 0 then ChangeTimer := SetTimer(0, 0, 0, @ChangeProc);
end;

{ One theme for all programs }

const
  MessageOnly = HWND(-3);      // HWND_MESSAGE: the parent of windows that are never seen
  SharedClass = 'ThemeUi.Shared';
  SharedName = 'ThemeUi.Theme.1.';       // of the memory, before the identifier; another one with another TSharedTheme
  DefaultId = 'themeui';
  WM_SHAREDTHEME = WM_APP;

type
  // the theme chosen last in any of the programs; the same in those of 32 and 64 bits, with Ansi and wide texts
  PSharedTheme = ^TSharedTheme;
  TSharedTheme = packed record
    Count: Integer;            // one more as the writing begins and as it ends: odd in between
    Tinted, OwnPane, OwnMenu: Integer;
    Ground, Accent, Pane, Menu, Selection: Integer;
    Name: array[0..255] of WideChar;
  end;

var
  SharedId: string = DefaultId;          // ThemeUi_SetIdentifier's
  SharedWnd: HWND;             // gets WM_SHAREDTHEME from the others; 0: this program has no theme yet
  SharedMap: THandle;
  Shared: PSharedTheme;

// The theme another program has written. One that is being written is left: its message is still to come
procedure TakeShared;
var
  Now: TSharedTheme;
  Theme: TPalette;
begin
  Now := Shared^;
  if Odd(Now.Count) or (Shared^.Count <> Now.Count) then Exit;
  Now.Name[High(Now.Name)] := #0;
  Theme.Name := WideCharToString(Now.Name);
  if not SameText(Theme.Name, SystemName) then
  begin
    Theme.Ground := Now.Ground;
    Theme.Accent := Now.Accent;
    Theme.Pane := Now.Pane;
    Theme.Menu := Now.Menu;
    Theme.Selection := Now.Selection;
    Theme.OwnPane := Now.OwnPane <> 0;
    Theme.OwnMenu := Now.OwnMenu <> 0;
    AddPalette(Theme);
  end;
  PanesTinted := Now.Tinted <> 0;
  FromOthers := True;
  BringTheme(Theme.Name);
end;

function SharedProc(Wnd: HWND; Msg: UINT; WParam: WPARAM; LParam: LPARAM): LRESULT; stdcall;
begin
  Result := 0;
  if Msg <> WM_SHAREDTHEME then Result := DefWindowProc(Wnd, Msg, WParam, LParam)
  else if Shared <> nil then
    try
      TakeShared;
    except
      Application.HandleException(Application);
    end;
end;

// With the first theme: a program without one takes none of the others'. One that runs as an administrator shares with
// those that do not: all of the session may write the memory, and the message passes to its window
procedure BeginShared;
var
  Anyone: TSecurityDescriptor;
  Security: TSecurityAttributes;
  Allow: function(Wnd: HWND; Msg: UINT; Action: DWORD; Status: Pointer): BOOL; stdcall;
begin
  if SharedWnd <> 0 then Exit;
  NeedClass(SharedClass, @SharedProc);
  SharedWnd := CreateWindowEx(0, SharedClass, PChar(SharedName + SharedId), 0, 0, 0, 0, 0, MessageOnly, 0, HInstance,
    nil);
  @Allow := GetProcAddress(GetModuleHandle(user32), 'ChangeWindowMessageFilterEx');
  if Assigned(Allow) then Allow(SharedWnd, WM_SHAREDTHEME, 1 {MSGFLT_ALLOW}, nil);
  InitializeSecurityDescriptor(@Anyone, SECURITY_DESCRIPTOR_REVISION);
  SetSecurityDescriptorDacl(@Anyone, True, nil, False);
  Security.nLength := SizeOf(Security);
  Security.lpSecurityDescriptor := @Anyone;
  Security.bInheritHandle := False;
  SharedMap := CreateFileMapping(INVALID_HANDLE_VALUE, @Security, PAGE_READWRITE, 0, SizeOf(TSharedTheme),
    PChar(SharedName + SharedId));
  if SharedMap <> 0 then Shared := MapViewOfFile(SharedMap, FILE_MAP_WRITE or FILE_MAP_READ, 0, 0, 0);
end;

procedure EndShared;
begin
  if SharedWnd <> 0 then DestroyWindow(SharedWnd);
  if Shared <> nil then UnmapViewOfFile(Shared);
  if SharedMap <> 0 then CloseHandle(SharedMap);
  SharedWnd := 0;
  SharedMap := 0;
  Shared := nil;
end;

procedure ThemeUi_SetIdentifier(const Identifier: string);
var
  Begun: Boolean;
begin
  Begun := SharedWnd <> 0;
  EndShared;
  // the name of memory has no backslash, and an end
  SharedId := Copy(StringReplace(AnsiLowerCase(Identifier), '\', '/', [rfReplaceAll]), 1, 200);
  if SharedId = '' then SharedId := DefaultId;
  if Begun then BeginShared;
end;

// The theme Name, with the tint chosen, for the other programs. Posted: one that is busy takes it when it is done, and
// none is waited for
procedure TellOthers(const Name: string);
var
  I: Integer;
  Wnd: HWND;
begin
  if InShared or (Shared = nil) then Exit;
  Shared^.Count := Shared^.Count or 1;
  I := PaletteOf(Name);
  if I >= 0 then
    with Palettes[I] do
    begin
      Shared^.Ground := Ground;
      Shared^.Accent := Accent;
      Shared^.Pane := Pane;
      Shared^.Menu := Menu;
      Shared^.Selection := Selection;
      Shared^.OwnPane := Ord(OwnPane);
      Shared^.OwnMenu := Ord(OwnMenu);
    end;
  Shared^.Tinted := Ord(PanesTinted);
  StringToWideChar(Name, Shared^.Name, Length(Shared^.Name));
  Inc(Shared^.Count);
  Wnd := 0;
  repeat
    Wnd := FindWindowEx(MessageOnly, Wnd, SharedClass, PChar(SharedName + SharedId));
    if (Wnd <> 0) and (Wnd <> SharedWnd) then PostMessage(Wnd, WM_SHAREDTHEME, 0, 0);
  until Wnd = 0;
end;

function ThemeUi_UseTheme(const Name: string): Boolean;
begin
  Result := (PaletteOf(Name) >= 0) or SameText(Name, SystemName);
  if not Result or SameText(Name, AskedTheme) and (PanesTinted = AskedTint) then Exit;
  BeginShared;
  if BringTheme(Name) then TellOthers(Name);
end;

procedure ThemeUi_SetCaptions(Value: Boolean);
begin
  LargeCaptions := Value;
end;

procedure ThemeUi_SetBorder(Value: Boolean);
var
  I: Integer;
  Form: TCustomForm;
begin
  WindowBorder := Value;
  if Painter is TColorPainter then
    for I := 0 to Screen.CustomFormCount - 1 do
    begin
      Form := Screen.CustomForms[I];
      if Form.HandleAllocated then TColorPainter(Painter).PaintTitle(Form, GetActiveWindow = Form.Handle);
    end;
end;

procedure ThemeUi_SetTint(Value: Boolean);
begin
  PanesTinted := Value;
end;

procedure ThemeUi_SetMessageDialogs(Value: Boolean);
begin
  ThemedTasks := Value;
end;

// the ground of the theme Name; that of System, or of none, is taken for white
function ThemeGround(const Name: string): TColor;
var
  I: Integer;
begin
  I := PaletteOf(Name);
  if I < 0 then Result := clWhite else Result := Palettes[I].Ground;
end;

function ThemeUi_CanTint(const Name: string): Boolean;
begin
  Result := TakesTint(ThemeGround(Name));
end;

function ThemeUi_IsDark(const Name: string): Boolean;
begin
  Result := IsDark(ThemeGround(Name));
end;

function RtlGetVersion(var Info: TOSVersionInfoW): Longint; stdcall; external 'ntdll.dll';

// not Win32BuildNumber: Windows 10 and 11 say that they are Windows 8 to a program whose manifest does not name them
function BuildOfWindows: DWORD;
var
  Info: TOSVersionInfoW;
begin
  FillChar(Info, SizeOf(Info), 0);
  Info.dwOSVersionInfoSize := SizeOf(Info);
  RtlGetVersion(Info);
  Result := Info.dwBuildNumber;
end;

procedure FreeAll;
var
  I: Integer;
begin
  EndShared;
  FreeAndNil(ThemeMenus);
  DropTheme;                   // the VCL's units end after this one: see Take and DrawPart
  KnownImages.Free;
  for I := 0 to High(Brushes) do DeleteObject(Brushes[I].Handle);
  for I := 0 to High(Fonts) do DeleteObject(Fonts[I].Handle);
  for I := 0 to High(Buffers) do
    if Buffers[I].DC <> 0 then FreeWithBitmap(Buffers[I].DC);
  for I := 0 to High(Corners) do FreeWithBitmap(Corners[I].DC);
  if ArrowDC <> 0 then FreeWithBitmap(ArrowDC);
  if Dots <> 0 then DeleteObject(Dots);
  MenuFonts[False].Free;
  MenuFonts[True].Free;
end;

initialization
  AddStudioThemes;
  @WindowDpi := GetProcAddress(GetModuleHandle(user32), 'GetDpiForWindow');
  @MetricsForDpi := GetProcAddress(GetModuleHandle(user32), 'GetSystemMetricsForDpi');
  @MonitorDpi := GetProcAddress(LoadLibrary('shcore.dll'), 'GetDpiForMonitor');
  @FrameForDpi := GetProcAddress(GetModuleHandle(user32), 'AdjustWindowRectExForDpi');
  LateMessage := RegisterWindowMessage('ThemeUi.Late');
  @ScreenPoint := GetProcAddress(GetModuleHandle(user32), 'LogicalToPhysicalPointForPerMonitorDPI');
  WindowsBuild := BuildOfWindows;
  {$IF CompilerVersion >= 33}
  TMessageManager.DefaultManager.SubscribeToMessage(TChangeScaleMessage, TLoadScaler.Take);
  {$IFEND}

finalization
  {$IF CompilerVersion >= 33}
  TMessageManager.DefaultManager.Unsubscribe(TChangeScaleMessage, TLoadScaler.Take);
  {$IFEND}
  FreeAll;

end.
