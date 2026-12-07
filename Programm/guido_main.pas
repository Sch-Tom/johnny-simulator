unit guido_main;

{$mode objfpc}{$H+}

{
// =========================================================================
Johnny: by Peter Dauscher, Gymnasium am Kaiserdom, Speyer
Version 1.01  (27.04.2014)
Codename: GUIDO


The Program can be compiled by Lazarus/Freepascal for Windows
Version 1.0.4 (2012-11-30)
FPC: 2.6.0

The Program is licensed under the GNU GPLv3.

MODIFIED VERSION ("responsive version"), November 2026:
- responsive layout: window, toolbar, grids, fonts and icons scale
- background drawn as vector graphics instead of a stretched bitmap
- DPI awareness, new high-resolution icons, standard micro code
  embedded in the exe, splash screen disabled
- modern design ("Modern hell"): light background, GDI+, Segoe UI/Consolas
- design selectable in the options: Classic (original metal look),
  Light or Dark; F2 toggles light/dark, the setting is saved
- smooth mouse wheel scrolling, path animation (all designs)
- RAM table: no stray selection or highlight remnants
- license notice in the title bar, license info window on F1
The simulation logic itself is unchanged. The modifications are
licensed under the GNU GPLv3 as well.

// =========================================================================

WARNING:
========
Originally this code has not been designed to be published in an Open Source
Project. It probably contains a lot of passages that are hard to understand and
the code does certainly not fulfill the requirements of thorough
software engineering.
Some identifiers and comments are expressed German. Sorry for this ;-).

Due to the GNU GPL, you are allowed to modify the code, e.g. in order to
enhance functionality or to eliminate bugs. However, I would be thankful
if you would let me know, if you have found bugs or have suggestions
to make the program better.

peter.dauscher@gmail.com

// =========================================================================

}



interface

uses
  Classes, SysUtils, LResources, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ComCtrls, Menus, ExtCtrls, Grids, Buttons,

  guido_ramline, guido_splash, guido_options,Spin, Math;

type

  { Tfrm_gmain }

  // Originalaussehen eines Elements (fuer das klassische Design)
  TOrigLook = record
    Ctrl: TControl;
    ParentColor, ParentFont: boolean;
    Color, FontColor: TColor;
    FontName: string;
    FontQuality: TFontQuality;
    BrushColor, PenColor: TColor;   // nur TShape
  end;

  // Originalaussehen einer Tabelle
  TOrigGridLook = record
    Grid: TStringGrid;
    Flat, FocusRect: boolean;
    TitleStyle: TTitleStyle;
    TitleFontName: string;
    TitleFontColor, FixedColor, LineColor: TColor;
  end;

  // Originalposition/-groesse eines Elements (fuer responsive Skalierung)
  TOrigLayout = record
    Ctrl: TControl;
    L, T, W, H: integer;
    FontH, TitleFontH: integer;
    DefRowH, DefColW: integer;
    TitleFontHM, DefRowHM: integer;  // Tabellen im modernen Design (andere Schrift)
    ColW: array of integer;
    InBar: boolean;     // liegt in der Werkzeugleiste (Panel1)
    Glyph: TBitmap;     // Originalicon (nur TBitBtn)
    HiRes: TRasterImage; // hochaufgeloeste Vektor-Version (Ressource HD_<Name>)
    GW, GH: integer;    // zuletzt gesetzte Icongroesse
  end;
  Tfrm_gmain = class(TForm)
    bb_LoadRAM: TBitBtn;
    bb_LOAD_MPM: TBitBtn;
    bb_Makro: TBitBtn;
    bb_SAVE_MPM: TBitBtn;
    bb_Options: TBitBtn;
    Image2: TImage;
    lb_Bonsai_Mode: TLabel;
    mi_insert: TMenuItem;
    mi_delete: TMenuItem;
    pb_ACC_FDB: TButton;
    pb_stopp: TButton;
    pb_saveram_bon: TBitBtn;
    pb_New: TBitBtn;
    pb_macro_pause: TBitBtn;
    pb_macro_run: TBitBtn;
    pb_macro_reset: TBitBtn;
    BitBtn2: TBitBtn;
    CheckBox1: TCheckBox;
    ed_Name: TEdit;
    gb_macrocode: TGroupBox;
    gb_microcode: TGroupBox;
    lb_Address: TLabel;
    lb_Address1: TLabel;
    od_openram: TOpenDialog;
    od_openmpm: TOpenDialog;
    im_stop: TImage;
    lb_MPC_Name: TLabel;
    Panel1: TPanel;
    pb_ACC_INC: TButton;
    pb_ACC_DEC: TButton;
    pb_macro_step: TBitBtn;
    pb_microstep: TBitBtn;
    pb_saveram: TBitBtn;
    pn_hide_ctrl: TPanel;
    pb_PC_FIN: TButton;
    ed_DB: TEdit;
    ed_AB: TEdit;
    lb_ACC_AC: TLabel;
    lb_MPC_MC: TLabel;
    lb_MPC_OP: TLabel;
    lb_PC_CT: TLabel;
    lb_INS_AD: TLabel;
    lb_INS_OP: TLabel;
    lb_DB: TLabel;
    lb_AB: TLabel;
    lb_RAM_D: TLabel;
    lb_RAM_AD: TLabel;
    pb_ACC_TDB: TButton;
    pb_ACC_MIN: TButton;
    pb_ACC_PLS: TButton;
    pb_ACC_RST: TButton;
    pb_PC_INZ: TButton;
    pb_PC_INC: TButton;
    pb_MPC_RST: TButton;
    pb_MPC_FIN: TButton;
    pb_INS_TAB: TButton;
    pb_PC_TAB: TButton;
    pb_INS_FDB: TButton;
    pb_RAM_TDB: TButton;
    pb_RAM_FDB: TButton;
    pb_US_TDB: TButton;
    pb_US_TAB: TButton;
    pmInsertDelete: TPopupMenu;
    pn_splash: TPanel;
    sb_speed: TScrollBar;
    sd_savempm: TSaveDialog;
    sd_saveram: TSaveDialog;
    sd_saverambonsai: TSaveDialog;
    sd_saverambonsaibon: TSaveDialog;
    se_address: TSpinEdit;
    sg_MPM: TStringGrid;
    Shape1: TShape;
    sh_ACC_INC: TShape;
    sh_ACC_DEC: TShape;
    sh_stopp: TShape;
    sh_stopp_panel: TShape;
    sh_iszero: TShape;
    sh_ACC_TDB: TShape;
    sh_INS_FDB: TShape;
    sh_ACC_PM: TShape;
    sh_INS_TAB: TShape;
    sh_makro: TShape;
    sh_MPC_RST: TShape;
    sh_ACC_RST: TShape;
    sh_PC_INZ: TShape;
    sh_PC_TAB: TShape;
    sh_MPC_FCO: TShape;
    sh_PC_FCO: TShape;
    sh_RAM_FDB: TShape;
    sh_PC_INC: TShape;
    sh_RAM_TDB: TShape;
    sg_RAM: TStringGrid;
    sg_DRAM: TStringGrid;
    tm_splash: TTimer;
    tm_run: TTimer;
    tm_makro: TTimer;
    tm_blink: TTimer;
    procedure bb_LOAD_MPMClick(Sender: TObject);
    procedure bb_LoadRAMClick(Sender: TObject);
    procedure bb_MakroClick(Sender: TObject);
    procedure bb_OptionsClick(Sender: TObject);
    procedure bb_SAVE_MPMClick(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure ed_ABKeyPress(Sender: TObject; var Key: char);
    procedure ed_DBKeyPress(Sender: TObject; var Key: char);
    procedure Image2Click(Sender: TObject);
    procedure lb_Bonsai_ModeClick(Sender: TObject);
    procedure mi_insertClick(Sender: TObject);
    procedure mi_deleteClick(Sender: TObject);
    procedure pb_macro_pauseClick(Sender: TObject);
    procedure pb_macro_resetClick(Sender: TObject);
    procedure pb_macro_runClick(Sender: TObject);
    procedure pb_macro_stepClick(Sender: TObject);
    procedure pb_microstepClick(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure CheckBox1Change(Sender: TObject);
    procedure pb_NewClick(Sender: TObject);
    procedure pb_saveramClick(Sender: TObject);
    procedure pbResetClick(Sender: TObject);
    procedure pb_LOAD_RAMClick(Sender: TObject);
    procedure pb_LOAD_MPCClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure mi_FileClick(Sender: TObject);
    procedure pb_saveram_bonClick(Sender: TObject);
    procedure pb_stoppClick(Sender: TObject);
    procedure pn_splashClick(Sender: TObject);
    procedure sb_speedChange(Sender: TObject);
    procedure sg_DRAMDrawCell(Sender: TObject; aCol, aRow: Integer;
      aRect: TRect; aState: TGridDrawState);
    procedure sg_MPMDrawCell(Sender: TObject; aCol, aRow: Integer;
      aRect: TRect; aState: TGridDrawState);
    procedure sg_RAMDrawCell(Sender: TObject; aCol, aRow: Integer;
      aRect: TRect; aState: TGridDrawState);
    procedure sg_RAMMouseWheelDown(Sender: TObject; Shift: TShiftState;
      MousePos: TPoint; var Handled: Boolean);
    procedure sg_RAMMouseWheelUp(Sender: TObject; Shift: TShiftState;
      MousePos: TPoint; var Handled: Boolean);
    procedure GridMouseWheelSlow(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure tm_makroTimer(Sender: TObject);
    procedure tm_runTimer(Sender: TObject);
    procedure tm_splashTimer(Sender: TObject);
    procedure UserClick(Sender: TObject);

    procedure pb_US_TABClick(Sender: TObject);
    procedure pb_US_TDBClick(Sender: TObject);
    procedure sg_MPMDrawCell1(Sender: TObject; aCol, aRow: Integer;
      aRect: TRect; aState: TGridDrawState);
    procedure sg_RAMClick(Sender: TObject);
    procedure sg_RAMDblClick(Sender: TObject);
    procedure sg_RAMDrawCell1(Sender: TObject; aCol, aRow: Integer;
      aRect: TRect; aState: TGridDrawState);



    procedure sg_RAMMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure sg_RAMSelectCell(Sender: TObject; aCol, aRow: Integer;
      var CanSelect: Boolean);
    procedure SpeedButton1Click(Sender: TObject);
    procedure StatusBar1DblClick(Sender: TObject);
    procedure tm_blinkTimer(Sender: TObject);
    procedure visualize;

    procedure ShowRAM;
    procedure ShowMPM;
    procedure BlinkShape(the_shape:TShape);
    procedure AnimatePath(the_shape:TShape; dir:integer);
    procedure PathShapePaint(Sender: TObject);
    procedure ChangeMode(Sender: TObject);
    


    
  private
    { private declarations }
    FLayout: array of TOrigLayout;
    FDesignW, FDesignH, FTopH: integer;
    FLayoutReady: boolean;
    procedure RecordLayout(AParent: TWinControl);
    procedure ApplyScale;
    procedure FormResizeScale(Sender: TObject);
    procedure DeferredScale(Data: PtrInt);
    // Lizenzhinweise (GPL v3, Abschnitt 5d)
    procedure ShowLegalInfo;
    // RAM-Tabelle: nach Auswahl/Scrollen komplett neu zeichnen
    procedure GridSelectionRepaint(Sender: TObject; aCol, aRow: Integer);
    procedure GridTopLeftRepaint(Sender: TObject);
    procedure FormKeyDownInfo(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    // Hintergrund als Vektorgrafik (statt gestrecktem Bild)
    FMetal: TJPEGImage;
    FBgW, FBgH: integer;
    procedure RenderBackground;
    procedure RenderBackgroundModern;
    procedure RenderBackgroundClassic;
  private
    // Klassisches Design (Metall-Look des Originals), in den Optionen waehlbar
    FClassic: boolean;
    FLook: array of TOrigLook;
    FGridLook: array[0..2] of TOrigGridLook;
    FOrigBar, FOrigHide: TPanelBevel;
    FOrigMacroCap, FOrigMicroCap, FOrigBtn2Hint: string;
    FOrigBtn2ShowHint: boolean;
    procedure SaveLook;
    procedure RestoreLook;
    procedure ApplyModernLook;
    procedure SetDesign(AClassic, ADark: boolean);
  private
    // Modernes Design
    FGdipToken: PtrUInt;
    FGdipOK: boolean;
    FSpeedBar: TTrackBar;
    procedure ApplyTheme;
    procedure SpeedBarChange(Sender: TObject);
  private
    // Dark Mode (Umschalter in der Werkzeugleiste oder F2)
    FDark: boolean;
    FTextCtrls: TList;
    FGbMacroLbl, FGbMicroLbl: TPanel;   // Ueberschriften der Gruppenrahmen
    FGbMacroLblC, FGbMicroLblC: TPanel; // dieselben im klassischen Design
    procedure ApplyColors;
    procedure ThemeBtnClick(Sender: TObject);
  public
    { public declarations }
  end; 

var
  frm_gmain: Tfrm_gmain;
  DarkModeOn: boolean = false;   // aktuelles Design (auch fuer Dialogfenster)
  ClassicOn: boolean = false;    // klassisches Design (Metall-Look, Windows-Standard)

  // =============================================================
  // Variablen

  AB : integer;       // Zustand d. Adressbusses

  DB_H : integer;     // Zustand d. Datenbusses
  DB_L : integer;

  RAM_AD : integer;
  RAM_D : integer;


  INS_OP : integer;
  INS_AD : integer;

  PC_CT : integer;

  MPC_OP : integer;
  MPC_MC : integer;

  ALU_AC_H : integer;
  ALU_AC_L : integer;

  tm_stop : boolean;
  blink : boolean;
  ramzeiger : integer;
  dramzeiger : integer;

  manuell : boolean;

  bonsai_mode : boolean;

  
  clicked_ramline : integer;

  // Modellierung des RAM
  RAM_H : array [0..999] of integer;
  RAM_L : array [0..999] of integer;
  
  // Modellierung des Microbefehlsspeichers
  MPM : array[0..199] of integer;
  
  // Namen von Makrobefehlen
  
  MC_Names : array[0..19] of string;

  macro_enabled : boolean;
  macro_index   : integer;

  splashover : boolean;

  largest_used_opcode : integer;
  

  // =============================================================
  // Befehle

  procedure RAM_FDB;
  procedure RAM_TDB;

  procedure COM_FDB;
  procedure COM_TAB;

  procedure MPC_FCO;
  procedure MPC_RST;
  procedure MPC_INC;

  procedure PC_FCO;
  procedure PC_TAB;
  procedure PC_INC;
  procedure PC_INZ;


  procedure ALU_RST;
  procedure ALU_PLS;
  procedure ALU_MIN;
  procedure ALU_TDB;

  // =============================================================
  // Dateioperationen
  
  procedure LOAD_MPC(filename : string);




  
  
procedure ThemeDialog(F: TCustomForm);

implementation

uses
  IntfGraphics, FPImage, GraphType, IniFiles, guido_msg, LCLType;

type
  TControlHack = class(TControl);

  // ---- Minimale GDI+-Anbindung (Windows), fuer geglaettete Grafik ----
  TGPPointF = record
    X, Y: Single;
  end;
  TPtArr = array of TGPPointF;
  TGdiplusStartupInput = record
    GdiplusVersion: Cardinal;
    DebugEventCallback: Pointer;
    SuppressBackgroundThread: LongBool;
    SuppressExternalCodecs: LongBool;
  end;

const
  GDIP = 'gdiplus.dll';

function GdiplusStartup(out token: PtrUInt; input: Pointer; output: Pointer): Integer; stdcall; external GDIP;
function GdipCreateFromHDC(hdc: PtrUInt; out graphics: Pointer): Integer; stdcall; external GDIP;
function GdipDeleteGraphics(graphics: Pointer): Integer; stdcall; external GDIP;
function GdipSetSmoothingMode(graphics: Pointer; mode: Integer): Integer; stdcall; external GDIP;
function GdipSetPixelOffsetMode(graphics: Pointer; mode: Integer): Integer; stdcall; external GDIP;
function GdipCreateSolidFill(color: Cardinal; out brush: Pointer): Integer; stdcall; external GDIP;
function GdipCreateLineBrush(p1, p2: Pointer; c1, c2: Cardinal; wrap: Integer; out brush: Pointer): Integer; stdcall; external GDIP;
function GdipDeleteBrush(brush: Pointer): Integer; stdcall; external GDIP;
function GdipCreatePen1(color: Cardinal; width: Single; unit_: Integer; out pen: Pointer): Integer; stdcall; external GDIP;
function GdipDeletePen(pen: Pointer): Integer; stdcall; external GDIP;
function GdipCreatePath(fillMode: Integer; out path: Pointer): Integer; stdcall; external GDIP;
function GdipDeletePath(path: Pointer): Integer; stdcall; external GDIP;
function GdipAddPathArc(path: Pointer; x, y, w, h, startAngle, sweepAngle: Single): Integer; stdcall; external GDIP;
function GdipAddPathRectangle(path: Pointer; x, y, w, h: Single): Integer; stdcall; external GDIP;
function GdipAddPathPolygon(path: Pointer; points: Pointer; count: Integer): Integer; stdcall; external GDIP;
function GdipClosePathFigure(path: Pointer): Integer; stdcall; external GDIP;
function GdipFillPath(graphics, brush, path: Pointer): Integer; stdcall; external GDIP;
function GdipDrawPath(graphics, pen, path: Pointer): Integer; stdcall; external GDIP;
function GdipDrawLine(graphics, pen: Pointer; x1, y1, x2, y2: Single): Integer; stdcall; external GDIP;
function GdipFillRectangle(graphics, brush: Pointer; x, y, w, h: Single): Integer; stdcall; external GDIP;
function GdipTranslateWorldTransform(graphics: Pointer; dx, dy: Single; order: Integer): Integer; stdcall; external GDIP;
function GdipResetWorldTransform(graphics: Pointer): Integer; stdcall; external GDIP;

// ---- Dark Mode: Windows-Funktionen fuer dunkle Titelleiste und Bedienelemente ----
function DM_SetWindowTheme(hwnd: PtrUInt; subApp, subId: PWideChar): LongInt; stdcall; external 'uxtheme.dll' name 'SetWindowTheme';
function DM_AllowDarkModeForWindow(hwnd: PtrUInt; allow: LongBool): LongBool; stdcall; external 'uxtheme.dll' index 133;
function DM_SetPreferredAppMode(mode: LongInt): LongInt; stdcall; external 'uxtheme.dll' index 135;
procedure DM_FlushMenuThemes; stdcall; external 'uxtheme.dll' index 136;
procedure DM_RefreshImmersiveColorPolicyState; stdcall; external 'uxtheme.dll' index 104;
function DM_GetWindowLongPtr(hwnd: PtrUInt; idx: LongInt): PtrInt; stdcall; external 'user32.dll' name 'GetWindowLongPtrW';
function DM_SetWindowLongPtr(hwnd: PtrUInt; idx: LongInt; v: PtrInt): PtrInt; stdcall; external 'user32.dll' name 'SetWindowLongPtrW';
function DM_DwmSetWindowAttribute(hwnd: PtrUInt; attr: LongWord; pv: Pointer; cb: LongWord): LongInt; stdcall; external 'dwmapi.dll' name 'DwmSetWindowAttribute';
function DM_SetWindowPos(hwnd, after: PtrUInt; x, y, cx, cy: LongInt; flags: LongWord): LongBool; stdcall; external 'user32.dll' name 'SetWindowPos';
function DM_InvalidateRect(hwnd: PtrUInt; r: Pointer; erase: LongBool): LongBool; stdcall; external 'user32.dll' name 'InvalidateRect';

// Leerer Theme-Name: schaltet die Windows-Visual-Styles fuer ein Element ab
const
  NoTheme: array[0..1] of WideChar = (' ', #0);

// Farbe je nach Design: hell oder dunkel
function TC(light, dark: TColor): TColor;
begin
  if DarkModeOn then Result := dark else Result := light;
end;

// Farbe je nach Design: klassisch, hell oder dunkel
function TK(classic, light, dark: TColor): TColor;
begin
  if ClassicOn then Result := classic else Result := TC(light, dark);
end;

// Windows-eigene Bedienelemente (Buttons, Bildlaufleisten, Eingabefelder,
// Titelleiste, Kontextmenue) hell oder dunkel darstellen
procedure ThemeNative(W: TWinControl);
var
  i: integer;
  c: TControl;
  v: LongBool;
  theme: PWideChar;
begin
  // App-Modus zuerst setzen, damit die Elemente das dunkle Theme auch bekommen
  if W is TCustomForm then
  try
    if DarkModeOn then DM_SetPreferredAppMode(2) else DM_SetPreferredAppMode(3);
    DM_RefreshImmersiveColorPolicyState;
  except
  end;
  for i := 0 to W.ControlCount - 1 do
  begin
    c := W.Controls[i];
    if not (c is TWinControl) then continue;
    // Klassisch: Windows-Visual-Styles aus -> 3D-Optik wie im Original.
    // Modern: Kontrollkaestchen, Rahmen und Bildlaufleisten wieder im Standard-Theme.
    if (c is TCustomCheckBox) or (c is TCustomGroupBox) or (c is TScrollBar) then
    try
      DM_AllowDarkModeForWindow(TWinControl(c).Handle, False);
      if ClassicOn then
        DM_SetWindowTheme(TWinControl(c).Handle, @NoTheme[0], @NoTheme[0])
      else
        DM_SetWindowTheme(TWinControl(c).Handle, nil, nil);
      DM_InvalidateRect(TWinControl(c).Handle, nil, True);
    except
    end;
    if ClassicOn and ((c is TButton) or (c is TBitBtn) or (c is TCustomGrid) or (c is TCustomEdit) or
       (c is TCustomComboBox) or (c is TTrackBar) or (c is TCustomSpinEdit)) then
    try
      DM_AllowDarkModeForWindow(TWinControl(c).Handle, False);
      // Tabellen behalten wie im Original die schmalen Windows-Bildlaufleisten
      if c is TCustomGrid then
        DM_SetWindowTheme(TWinControl(c).Handle, nil, nil)
      else
        DM_SetWindowTheme(TWinControl(c).Handle, @NoTheme[0], @NoTheme[0]);
      DM_InvalidateRect(TWinControl(c).Handle, nil, True);
    except
    end
    else
    if (c is TButton) or (c is TBitBtn) or (c is TCustomGrid) or (c is TCustomEdit) or
       (c is TCustomComboBox) or (c is TTrackBar) or (c is TCustomSpinEdit) then
    begin
      if (c is TCustomEdit) or (c is TCustomComboBox) or (c is TCustomSpinEdit) then
        theme := 'DarkMode_CFD'
      else
        theme := 'DarkMode_Explorer';
      // Schieberegler: ohne Auswahlbereich (TBS_ENABLESELRANGE) nur schmale, themenfarbige Spur
      if c is TTrackBar then
        DM_SetWindowLongPtr(TWinControl(c).Handle, -16,
          DM_GetWindowLongPtr(TWinControl(c).Handle, -16) and not PtrInt($20));
      try
        DM_AllowDarkModeForWindow(TWinControl(c).Handle, DarkModeOn);
        if DarkModeOn then
          DM_SetWindowTheme(TWinControl(c).Handle, theme, nil)
        else
          DM_SetWindowTheme(TWinControl(c).Handle, 'Explorer', nil);
        DM_InvalidateRect(TWinControl(c).Handle, nil, True);
      except
      end;
    end;
    ThemeNative(TWinControl(c));
  end;
  if W is TCustomForm then
  try
    v := DarkModeOn;
    if DarkModeOn then DM_SetPreferredAppMode(2) else DM_SetPreferredAppMode(3);
    DM_FlushMenuThemes;
    DM_AllowDarkModeForWindow(W.Handle, DarkModeOn);
    DM_DwmSetWindowAttribute(W.Handle, 20, @v, SizeOf(v));   // dunkle Titelleiste
    // Rahmen neu zeichnen: SWP_NOSIZE or SWP_NOMOVE or SWP_NOZORDER or SWP_NOACTIVATE or SWP_FRAMECHANGED
    DM_SetWindowPos(W.Handle, 0, 0, 0, 0, 0, $37);
  except
  end;
end;

// Dialogfenster (RAM-Zeile bearbeiten, Optionen) an das Design anpassen
procedure ThemeDialog(F: TCustomForm);
var
  cText: TColor;

  procedure Walk(W: TWinControl);
  var
    i: integer;
    c: TControl;
  begin
    for i := 0 to W.ControlCount - 1 do
    begin
      c := W.Controls[i];
      // Beschriftungen hell; die Adresse steht auf gelbem Grund und bleibt schwarz
      if (c is TLabel) and (c.Name <> 'lb_Address') then
        TLabel(c).Font.Color := cText;
      if c is TCustomComboBox then
      begin
        TCustomComboBox(c).Color := TC(clWindow, RGBToColor($0F, $17, $2A));
        TControlHack(c).Font.Color := cText;
      end;
      // Auswahlknoepfe: dunkler Kreis/Haken; Texte stehen in eigenen TLabels
      if c is TCustomCheckBox then
      begin
        TControlHack(c).Font.Color := cText;
        try
          DM_AllowDarkModeForWindow(TWinControl(c).Handle, DarkModeOn);
          if ClassicOn then
            DM_SetWindowTheme(TWinControl(c).Handle, @NoTheme[0], @NoTheme[0])
          else if DarkModeOn then
            DM_SetWindowTheme(TWinControl(c).Handle, 'DarkMode_Explorer', nil)
          else
            DM_SetWindowTheme(TWinControl(c).Handle, 'Explorer', nil);
          DM_InvalidateRect(TWinControl(c).Handle, nil, True);
        except
        end;
      end;
      // Rahmen mit Titel (auch Auswahlgruppen)
      if c is TCustomGroupBox then
      begin
        TControlHack(c).Font.Color := cText;
        try
          if ClassicOn then
            DM_SetWindowTheme(TWinControl(c).Handle, @NoTheme[0], @NoTheme[0])
          else
          if DarkModeOn then
            DM_SetWindowTheme(TWinControl(c).Handle, 'DarkMode_DarkTheme', nil)
          else
            DM_SetWindowTheme(TWinControl(c).Handle, 'Explorer', nil);
          DM_InvalidateRect(TWinControl(c).Handle, nil, True);
        except
        end;
      end;
      if c is TWinControl then Walk(TWinControl(c));
    end;
  end;

begin
  F.Color := TC(clDefault, RGBToColor($17, $21, $33));
  cText := TC(clBlack, RGBToColor($E2, $E8, $F0));
  // erst die Windows-Elemente, dann Feinheiten (Kontrollkaestchen, Rahmen)
  ThemeNative(F);
  Walk(F);
end;

// Datei, in der das gewaehlte Design gespeichert wird
function ThemeIniName: string;
begin
  Result := IncludeTrailingPathDelimiter(GetEnvironmentVariable('LOCALAPPDATA')) + 'Johnny\johnny.ini';
end;

// ARGB-Farbe je nach Design
function TCA(light, dark: Cardinal): Cardinal;
begin
  if DarkModeOn then Result := dark else Result := light;
end;

// Liefert den Pfad einer Standarddatei (Mikrocode / Befehlsnamen).
// Reihenfolge: aktueller Ordner, Ordner der exe, sonst wird die in der exe
// eingebettete Kopie in den Temp-Ordner entpackt. So laeuft Johnny auch,
// wenn nur die exe allein weitergegeben wird (z. B. ueber Discord).
function StdFile(const name: string): string;
var
  tdir, resname: string;
  rs: TResourceStream;
  fst: TFileStream;
begin
  Result := name;
  if FileExists(name) then exit;
  Result := ExtractFilePath(ParamStr(0)) + name;
  if FileExists(Result) then exit;
  resname := 'STD_' + UpperCase(StringReplace(ExtractFileName(name), '.', '_', [rfReplaceAll]));
  if FindResource(HInstance, PChar(resname), PChar(10)) = 0 then
  begin
    Result := name;
    exit;
  end;
  tdir := IncludeTrailingPathDelimiter(GetTempDir(false)) + 'johnny' + PathDelim;
  ForceDirectories(tdir);
  Result := tdir + name;
  rs := TResourceStream.Create(HInstance, resname, PChar(10));
  try
    fst := TFileStream.Create(Result, fmCreate);
    try
      fst.CopyFrom(rs, 0);
    finally
      fst.Free;
    end;
  finally
    rs.Free;
  end;
end;
function ClampF(v, lo, hi: single): single;
begin
  if v < lo then Result := lo
  else if v > hi then Result := hi
  else Result := v;
end;

function ClampI(v, lo, hi: integer): integer;
begin
  if v < lo then Result := lo
  else if v > hi then Result := hi
  else Result := v;
end;

// Skaliert ein Button-Icon auf nw x nh Pixel ("sharp bilinear": Pixelkanten
// bleiben scharf, nur die Uebergaenge werden geglaettet). Transparenz kommt
// aus dem Alphakanal oder - wie bei LCL ueblich - aus der Farbe unten links.
function ScaleGlyph(src: TRasterImage; nw, nh: integer): TBitmap;
var
  si, di: TLazIntfImage;
  sw, sh, x, y, i, j, x0, x1, y0, y1, k: integer;
  pr, pg, pb, pa: array of single;
  c, key, dc: TFPColor;
  hasAlpha, allZero: boolean;
  kx, ky, u, v, fx, fy, w00, w10, w01, w11, a, r, g, b: single;
  rx, ry, sx0, sx1, sy0, sy1, wx, wy, wsum: single;
begin
  Result := nil;
  if (src = nil) or src.Empty then exit;
  sw := src.Width;
  sh := src.Height;
  if (sw < 1) or (sh < 1) or (nw < 1) or (nh < 1) then exit;

  si := src.CreateIntfImage;
  di := TLazIntfImage.Create(nw, nh, [riqfRGB, riqfAlpha]);
  try
    di.SetSize(nw, nh);

    // Gibt es einen echten Alphakanal?
    hasAlpha := false;
    allZero := true;
    for j := 0 to sh - 1 do
      for i := 0 to sw - 1 do
      begin
        c := si.Colors[i, j];
        if c.alpha <> 0 then allZero := false;
        if (c.alpha <> 0) and (c.alpha <> $FFFF) then hasAlpha := true;
      end;
    if allZero then hasAlpha := false;
    // Bilder mit echtem Alphakanal (z. B. PNG) nie ueber Farbschluessel
    if (not allZero) and (src is TPortableNetworkGraphic) then hasAlpha := true;
    key := si.Colors[0, sh - 1];

    // Quelle als vormultiplizierte Farben (fuer saubere transparente Raender)
    SetLength(pr, sw * sh);
    SetLength(pg, sw * sh);
    SetLength(pb, sw * sh);
    SetLength(pa, sw * sh);
    for j := 0 to sh - 1 do
      for i := 0 to sw - 1 do
      begin
        c := si.Colors[i, j];
        if hasAlpha then
          a := c.alpha / 65535
        else if (c.red = key.red) and (c.green = key.green) and (c.blue = key.blue) then
          a := 0
        else
          a := 1;
        k := j * sw + i;
        pa[k] := a;
        pr[k] := c.red / 65535 * a;
        pg[k] := c.green / 65535 * a;
        pb[k] := c.blue / 65535 * a;
      end;

    rx := sw / nw;
    ry := sh / nh;
    if (rx >= 1) and (ry >= 1) then
    begin
      // Verkleinern: Flaechenmittel ueber alle beteiligten Quellpixel
      for y := 0 to nh - 1 do
      begin
        sy0 := y * ry;
        sy1 := (y + 1) * ry;
        for x := 0 to nw - 1 do
        begin
          sx0 := x * rx;
          sx1 := (x + 1) * rx;
          a := 0; r := 0; g := 0; b := 0; wsum := 0;
          for j := Trunc(sy0) to ClampI(Ceil(sy1) - 1, 0, sh - 1) do
          begin
            wy := ClampF(sy1, j, j + 1) - ClampF(sy0, j, j + 1);
            if wy <= 0 then continue;
            for i := Trunc(sx0) to ClampI(Ceil(sx1) - 1, 0, sw - 1) do
            begin
              wx := ClampF(sx1, i, i + 1) - ClampF(sx0, i, i + 1);
              if wx <= 0 then continue;
              k := j * sw + i;
              a := a + wx * wy * pa[k];
              r := r + wx * wy * pr[k];
              g := g + wx * wy * pg[k];
              b := b + wx * wy * pb[k];
              wsum := wsum + wx * wy;
            end;
          end;
          if wsum > 0 then
          begin
            a := a / wsum; r := r / wsum; g := g / wsum; b := b / wsum;
          end;
          if a > 0.001 then
          begin
            r := r / a; g := g / a; b := b / a;
          end
          else
          begin
            r := 0; g := 0; b := 0;
          end;
          dc.red := Round(ClampF(r, 0, 1) * 65535);
          dc.green := Round(ClampF(g, 0, 1) * 65535);
          dc.blue := Round(ClampF(b, 0, 1) * 65535);
          dc.alpha := Round(ClampF(a, 0, 1) * 65535);
          di.Colors[x, y] := dc;
        end;
      end;
      Result := TBitmap.Create;
      Result.LoadFromIntfImage(di);
      exit;
    end;

    kx := nw / sw; if kx < 1 then kx := 1;
    ky := nh / sh; if ky < 1 then ky := 1;
    for y := 0 to nh - 1 do
    begin
      v := (y + 0.5) * sh / nh - 0.5;
      y0 := Floor(v);
      fy := ClampF((v - y0 - 0.5) * ky + 0.5, 0, 1);
      y1 := ClampI(y0 + 1, 0, sh - 1);
      y0 := ClampI(y0, 0, sh - 1);
      for x := 0 to nw - 1 do
      begin
        u := (x + 0.5) * sw / nw - 0.5;
        x0 := Floor(u);
        fx := ClampF((u - x0 - 0.5) * kx + 0.5, 0, 1);
        x1 := ClampI(x0 + 1, 0, sw - 1);
        x0 := ClampI(x0, 0, sw - 1);
        w00 := (1 - fx) * (1 - fy);
        w10 := fx * (1 - fy);
        w01 := (1 - fx) * fy;
        w11 := fx * fy;
        a := w00 * pa[y0 * sw + x0] + w10 * pa[y0 * sw + x1] + w01 * pa[y1 * sw + x0] + w11 * pa[y1 * sw + x1];
        r := w00 * pr[y0 * sw + x0] + w10 * pr[y0 * sw + x1] + w01 * pr[y1 * sw + x0] + w11 * pr[y1 * sw + x1];
        g := w00 * pg[y0 * sw + x0] + w10 * pg[y0 * sw + x1] + w01 * pg[y1 * sw + x0] + w11 * pg[y1 * sw + x1];
        b := w00 * pb[y0 * sw + x0] + w10 * pb[y0 * sw + x1] + w01 * pb[y1 * sw + x0] + w11 * pb[y1 * sw + x1];
        if a > 0.001 then
        begin
          r := r / a; g := g / a; b := b / a;
        end
        else
        begin
          r := 0; g := 0; b := 0;
        end;
        dc.red := Round(ClampF(r, 0, 1) * 65535);
        dc.green := Round(ClampF(g, 0, 1) * 65535);
        dc.blue := Round(ClampF(b, 0, 1) * 65535);
        dc.alpha := Round(ClampF(a, 0, 1) * 65535);
        di.Colors[x, y] := dc;
      end;
    end;

    Result := TBitmap.Create;
    Result.LoadFromIntfImage(di);
  finally
    si.Free;
    di.Free;
  end;
end;

{ Tfrm_gmain }


  procedure RAM_RESET;
  var i: integer;
  begin
  for i:=0 to 999 do
    begin
      RAM_H[i]:=0;
      RAM_L[i]:=0;
    end;
  end;

  procedure MPM_RESET;
  var i : integer;
  begin
     for i:=0 to 199 do
       begin
       MPM[i]:=0;
       end;
  end;


  procedure RAM_FDB;
  begin
  RAM_H[AB]:=DB_H;
  RAM_L[AB]:=DB_L;
  if (mpc_op>0) or manuell then
     begin
     dramzeiger:=AB;
     end;
  end;

  procedure RAM_TDB;
  begin
  DB_H:=RAM_H[AB];
  DB_L:=RAM_L[AB];
  if (mpc_op>0) or manuell then
     begin
     dramzeiger:=AB;
     end;
  end;

  procedure COM_FDB;
  begin
  INS_OP:=DB_H;
  INS_AD:=DB_L;
  end;
  

  procedure COM_TAB;
  begin
  AB:=INS_AD;
  end;

  procedure MPC_FCO;
  begin
  MPC_OP:=INS_OP;
  MPC_MC:=0;
  end;

  procedure MPC_RST;
  begin
  MPC_OP:=0;
  MPC_MC:=0;
  end;

  procedure MPC_INC;
  begin
  inc(MPC_MC);
  end;


  procedure PC_FCO;
  begin
  PC_CT:=INS_AD;
  end;


  procedure PC_INC;
  begin
  inc(PC_CT);
  end;

  procedure PC_INZ;
  begin
  if ((ALU_AC_H=0) and (ALU_AC_L=0)) then inc(PC_CT);
  end;


  procedure PC_TAB;
  begin
  AB:=PC_CT;
  ramzeiger:=PC_CT+1;
  end;

  procedure ALU_RST;
  begin
  ALU_AC_H:=0;
  ALU_AC_L:=0;
  end;

  procedure ALU_PLS;
  var haccu : integer;
      hdb : integer;
      herg : integer;
  begin
  haccu:=ALU_AC_L+ALU_AC_H*1000;
  hdb:=DB_L+DB_H*1000;
  herg:=haccu + hdb;
  if herg>19999 then herg:=19999;
  if herg<0 then herg:=0;
  ALU_AC_H:=herg div 1000;
  ALU_AC_L:=herg mod 1000;
  end;

  procedure ALU_MIN;
  var haccu : integer;
      hdb : integer;
      herg : integer;
  begin
  haccu:=ALU_AC_L+ALU_AC_H*1000;
  hdb:=DB_L+DB_H*1000;
  herg:=haccu - hdb;
  if herg>19999 then herg:=19999;
  if herg<0 then herg:=0;
  ALU_AC_H:=herg div 1000;
  ALU_AC_L:=herg mod 1000;
  end;

  procedure ALU_TDB;
  begin
  DB_H:=ALU_AC_H;
  DB_L:=ALU_AC_L;
  end;

  procedure ALU_FDB;
  begin
  ALU_AC_H:=DB_H;
  ALU_AC_L:=DB_L;
  end;

  procedure ALU_INC;
  var haccu : integer;
      herg : integer;
  begin
  haccu:=ALU_AC_L+ALU_AC_H*1000;
  herg:=haccu + 1;
  if herg>19999 then herg:=19999;
  if herg<0 then herg:=0;
  ALU_AC_H:=herg div 1000;
  ALU_AC_L:=herg mod 1000;
  end;

  procedure ALU_DEC;
  var haccu : integer;
      herg : integer;
  begin
  haccu:=ALU_AC_L+ALU_AC_H*1000;
  herg:=haccu - 1;
  if herg>19999 then
     herg:=19999;
  if herg<0 then herg:=0;
  ALU_AC_H:=herg div 1000;
  ALU_AC_L:=herg mod 1000;
  end;

  procedure stopp;
  begin
  frm_gmain.tm_run.Enabled:=false;
  ThemedMessage('Johnny has reached the end of the program.');
  end;


// =============================================================================
// Zuordnungen der Microbefehlsnummern


  procedure execute_MC_Number(number : integer);
  begin
   case number of
   0 :;
   1 : begin RAM_FDB; end;
   2 : begin RAM_TDB; end;
   3 : begin COM_FDB; end;
   4 : begin COM_TAB; end;
   5 : begin MPC_FCO; end;
   6 : begin MPC_INC; end;
   7 : begin MPC_RST; end;
   8 : begin PC_TAB; end;
   9 : begin PC_INC; end;
   10: begin PC_INZ; end;
   11: begin PC_FCO; end;
   12: begin ALU_RST; end;
   13: begin ALU_PLS; end;
   14: begin ALU_MIN; end;
   15: begin ALU_TDB; end;
   16: begin ALU_INC; end;
   17: begin ALU_DEC; end;
   18: begin ALU_FDB; end;
   19: begin stopp; end;
  end;
end;



  procedure execute_MC_Number_delayed(number : integer);
  begin
   case number of
   0 :;
   1 : begin frm_gmain.AnimatePath(frm_gmain.sh_RAM_FDB, 0); RAM_FDB; end;
   2 : begin frm_gmain.AnimatePath(frm_gmain.sh_RAM_TDB, 1); RAM_TDB; end;
   3 : begin frm_gmain.AnimatePath(frm_gmain.sh_INS_FDB, 0); COM_FDB; end;
   4 : begin frm_gmain.AnimatePath(frm_gmain.sh_INS_TAB, 0); COM_TAB; end;
   5 : begin frm_gmain.AnimatePath(frm_gmain.sh_MPC_FCO, 1); MPC_FCO; end;
   6 : begin MPC_INC; end;
   7 : begin frm_gmain.BlinkShape(frm_gmain.sh_MPC_RST); MPC_RST; end;
   8 : begin frm_gmain.AnimatePath(frm_gmain.sh_PC_TAB, 0); PC_TAB; end;
   9 : begin frm_gmain.BlinkShape(frm_gmain.sh_PC_INC); PC_INC; end;
   10: begin frm_gmain.BlinkShape(frm_gmain.sh_PC_INZ); PC_INZ; end;
   11: begin frm_gmain.AnimatePath(frm_gmain.sh_PC_FCO, 2); PC_FCO; end;
   12: begin frm_gmain.BlinkShape(frm_gmain.sh_ACC_RST); ALU_RST; end;
   13: begin
       frm_gmain.AnimatePath(frm_gmain.sh_ACC_PM, 0);
       ALU_PLS;
       end;
   14: begin frm_gmain.AnimatePath(frm_gmain.sh_ACC_PM, 0); ALU_MIN; end;
   15: begin frm_gmain.AnimatePath(frm_gmain.sh_ACC_TDB, 1); ALU_TDB; end;
   16: begin frm_gmain.BlinkShape(frm_gmain.sh_ACC_INC); ALU_INC; end;
   17: begin frm_gmain.BlinkShape(frm_gmain.sh_ACC_DEC); ALU_DEC; end;
   18: begin frm_gmain.AnimatePath(frm_gmain.sh_ACC_PM, 0); ALU_FDB; end;
   19: begin  if frm_gmain.pn_hide_ctrl.Visible
              then frm_gmain.BlinkShape(frm_gmain.sh_stopp_panel)
              else frm_gmain.BlinkShape(frm_gmain.sh_stopp);
              stopp;
       end;

  end;

end;

  function MC_Number_To_Name(number : integer): string;
  begin
     case number of
        0 : result:='  ---  ';
        1 : result:='db->ram';
        2 : result:='ram->db';
        3 : result:='db->ins';
        4 : result:='ins->ab';
        5 : result:='ins->mc';
        6 : result:='inc_mc';
        7 : result:='mc:=0';
        8 : result:='pc->ab';
        9 : result:='pc++';
        10: result:='=0:pc++';
        11: result:='ins->pc';
        12: result:='acc:=0';
        13: result:='plus';
        14: result:='minus';
        15: result:='acc->db';
        16: result:='acc++';
        17: result:='acc--';
        18: result:='db->acc';
        19: result:='stopp';
      end;
  end;

// =============================================================================
// Dateioperationen

procedure LOAD_MPC(filename : string);
  var thefile : TextFile;
      i       : integer;
  begin
   assignFile(thefile,filename);
   reset(thefile);
   for i:=0 to 199 do
      begin
      readln(thefile,mpm[i]);
      if (i mod 10=0) and (mpm[i]<>0) then
        begin
        largest_used_opcode:=i;
        end;
      end;
   frm_gmain.se_address.value:=largest_used_opcode+10;
   close(thefile);
  end;

procedure LOAD_MC_Names(filename : string);
  var thefile : TextFile;
      i       : integer;
  begin
//  frm_ramline.cb_makro.Items.Clear;
   for i:=0 to 15 do
        begin
        mc_names[i]:='';
//        frm_ramline.cb_makro.Items.Add(format('%d:',[i])+mc_names[i]);
        end;
   assignFile(thefile,filename);
   reset(thefile);
   i:=0;
   while not eof(thefile) do
      begin
      readln(thefile,mc_names[i]);
//      frm_ramline.cb_makro.Items[i]:=format('%d:',[i])+mc_names[i];
      inc(i);
      end;
     close(thefile);
  end;


procedure SAVE_MPC(filename : string);
  var thefile : TextFile;
      i       : integer;
  begin
   assignFile(thefile,filename);
   rewrite(thefile);
   for i:=0 to 199 do
      begin
      writeln(thefile,mpm[i]);
      end;
   close(thefile);
  end;

procedure SAVE_MC_Names(filename : string);
  var thefile : TextFile;
      i       : integer;
  begin
   assignFile(thefile,filename);
   rewrite(thefile);
   for i:=0 to 19 do
      begin
      writeln(thefile,mc_names[i]);
      end;
     close(thefile);
  end;





procedure LOAD_RAM(filename : string);
  var thefile : TextFile;
      i       : integer;
      s       : string;
      number  : integer;
      mne     : string;
begin
assignFile(thefile,filename);
   reset(thefile);
   for i:=0 to 999 do
      begin
      readln(thefile,s);
      number:=StrToInt(s);
      ram_h[i]:=number div 1000;
      ram_l[i]:=number mod 1000;
      end;
   close(thefile);
end;






procedure SAVE_RAM(filename : string);
  var thefile : TextFile;
      i       : integer;
  begin
   assignFile(thefile,filename);
   rewrite(thefile);
   for i:=0 to 999 do
      begin
      writeln(thefile,format('%3.3d',[ram_h[i]*1000+ram_l[i]]));
      end;
   close(thefile);
  end;



{
// Obsolete Version
// Hat .BON-Files eingebunden, allerdings gehören .BON-Files zur
// Harvard-Architektur des einfachen Bonsai-Simulators

procedure LOAD_RAM_BONSAI(filename : string);
  var thefile : TextFile;
      i       : integer;
      s       : string;
      number  : integer;
      mne     : string;
      adrteil : string;
      fehler  : integer;
begin
assignFile(thefile,filename);
reset(thefile);
i:=0;
while not eof(thefile) do
      begin
      readln(thefile,s);
      if s[1]<>';'
      then begin
           if s[1]='#'
           then begin
                s:=copy(s,2,length(s)-1);
                val(s,ram_l[i],fehler);
                if (fehler<>0) then ram_l[i]:=0;
                end
           else begin
                mne:=copy(s,1,3);
                adrteil:=copy(s,4,length(s)-3);
                if mne='INC' then ram_h[i]:=1;
                if mne='DEC' then ram_h[i]:=2;
                if mne='JMP' then ram_h[i]:=3;
                if mne='TST' then ram_h[i]:=4;
                if mne='HLT' then ram_h[i]:=5;
                val(adrteil,ram_l[i],fehler);
                if (fehler<>0) then ram_l[i]:=0;
                end;
           end;
      inc(i);
      end;
   close(thefile);
end;

}

procedure LOAD_RAM_BONSAI(filename : string);
  var thefile : TextFile;
      i       : integer;
      s       : string;
      number  : integer;
      mne     : string;
      opcode  : string;
      adrteil : string;
      hilfe   : integer;
      fehler  : integer;
begin
assignFile(thefile,filename);
reset(thefile);
i:=0;
while not eof(thefile) do
      begin
      readln(thefile,s);
      if s[1]<>';'
      then begin
           opcode:=copy(s,1,1);
           adrteil:=copy(s,2,4);

           if opcode<>' '
           then begin
                try
                ram_h[i]:=StrToInt(opcode);
                except
                ram_h[i]:=0;
                end;
                end;

           try
           hilfe:=StrToInt(adrteil);
           except
           hilfe:=0;
           end;

           if hilfe>999
              then hilfe:=hilfe mod 1000;
           ram_l[i]:=hilfe;
           end;
      inc(i);
      end;
   close(thefile);
end;



function Highest_NZ_RAMCell:integer;
var i : integer;
begin
i:=999;
while ((ram_h[i]=0) and (ram_l[i]=0) and (i<>0))
   do dec(i);
result:=i+1;
end;

function valid_bonsai_program:string;
var maxcell : integer;
    i       : integer;
    ergebnis: string;
begin
ergebnis:='valid';
maxcell:=Highest_NZ_RAMCell;
if maxcell>64
then ergebnis:='Program ist too long to fit Bonsai architecture (i.e. >64 Bytes)'
else begin
     for i:=0 to maxcell
     do begin
        if (ram_h[i]>5) or (ram_l[i]>255) or ((ram_h[i]>0) and (ram_l[i]>63))
        then ergebnis:='Too large numbers (i.e.>255) or addresses out of range (i.e.>63)';
        end;
     end;
result:=ergebnis;
end;

{
// Obsolete Version
// Hat .BON-Files eingebunden, allerdings gehören .BON-Files zur
// Harvard-Architektur des einfachen Bonsai-Simulators
procedure SAVE_RAM_BONSAI(filename : string);
  var thefile : TextFile;
      i       : integer;
      maxcell : integer;
      s       : string;
      iscommand : boolean;

  begin
   assignFile(thefile,filename);
   rewrite(thefile);

   maxcell:=Highest_NZ_RAMCell;

   for i:=0 to maxcell do
      begin
      s:='';
      iscommand :=true;

      case ram_h[i] of
      1 : s:=s+'INC';
      2 : s:=s+'DEC';
      3 : s:=s+'JMP';
      4 : s:=s+'TST';
      5 : s:=s+'HLT';
      else begin
           s:=s+'#';
           iscommand:=false;
           end;
      end;
      if iscommand
      then begin
           if ram_h[i]<>5
           then s:=s+format('%2d',[ram_l[i]]);
           // Der HLT-Befehl kennt kein Argument
           end
      else begin
           s:=s+format('%5d',[ram_l[i]]);
           end;
      writeln(thefile,s);
      end;
   close(thefile);
  end;
 }

 procedure SAVE_RAM_BONSAI(filename : string);
  var thefile : TextFile;
      i       : integer;
      maxcell : integer;
      s       : string;
      iscommand : boolean;

  begin
   assignFile(thefile,filename);
   rewrite(thefile);

   maxcell:=Highest_NZ_RAMCell;

   for i:=0 to maxcell do
      begin
      s:='';
      iscommand :=true;
      if ram_h[i]>0
         then begin
              s:=Format('%1d%4.4d',[ram_h[i],ram_l[i]]);
              end
         else begin
              s:=Format('%5d',[ram_l[i]]);
              end;

      writeln(thefile,s);
      end;
   close(thefile);
  end;







// =============================================================================
//  Hier kommen die Methoden für die Ereignisbehandlungen

{ Tfrm_gmain }


procedure Tfrm_gmain.pb_US_TABClick(Sender: TObject);
begin
try
AB:=StrToInt(ed_AB.Text);
except
AB:=0;
end;
if AB>999 then AB:=999;
if AB<0 then AB:=0;
dramzeiger:=AB;
ed_AB.Text:=format('%3.3d',[AB]);
AnimatePath(nil, 1);
visualize;
end;

procedure Tfrm_gmain.pb_US_TDBClick(Sender: TObject);
var help : integer;
begin
try
help:=StrToInt(ed_DB.Text);
except
help:=0;
end;
if help>19999 then help:=19999;
if help<0 then help:=0;
DB_H:=help div 1000;
DB_L:=help mod 1000;
if DB_H>19 then
   begin
   DB_H:=19;
   DB_L:=999;
   end;
if DB_H<0 then
   DB_H:=0;
ed_DB.Text:=format('%2.2d%3.3d',[DB_H,DB_L]);
AnimatePath(nil, 2);
visualize;
end;

procedure Tfrm_gmain.sg_MPMDrawCell1(Sender: TObject; aCol, aRow: Integer;
  aRect: TRect; aState: TGridDrawState);
begin

end;

procedure Tfrm_gmain.sg_MPMDrawCell(Sender: TObject; aCol, aRow: Integer;
  aRect: TRect; aState: TGridDrawState);
var s : string;
begin
  if (ARow=sg_MPM.Row) then begin
    sg_MPM.Canvas.Brush.Color := TK(clYellow, RGBToColor($FF, $F1, $B8), RGBToColor($4A, $3B, $12));   // aktuelle Zeile
    sg_MPM.Canvas.FillRect(aRect);
    // Hier kommt der Versuch
    sg_MPM.Canvas.Font.Color := TK(clBlack, RGBToColor($1F, $29, $37), RGBToColor($E2, $E8, $F0));
    s:= sg_MPM.Cells[ACol,ARow];
    sg_MPM.Canvas.TextRect(ARect,ARect.Left+4,(ARect.Top+ARect.Bottom-sg_MPM.Canvas.TextHeight('Ag')) div 2,s);
    // Ende Versuch
    end;
end;

procedure Tfrm_gmain.sg_RAMClick(Sender: TObject);
begin

end;

procedure Tfrm_gmain.sg_RAMDblClick(Sender: TObject);
begin

end;

procedure Tfrm_gmain.sg_RAMDrawCell1(Sender: TObject; aCol, aRow: Integer;
  aRect: TRect; aState: TGridDrawState);
begin

end;

procedure Tfrm_gmain.sg_RAMDrawCell(Sender: TObject; aCol, aRow: Integer;
  aRect: TRect; aState: TGridDrawState);
// Jede Zelle komplett selbst zeichnen: keine blaue Windows-Auswahl,
// keine weisse Schrift, nur die aktuelle Zeile wird gelb markiert.
var s : string;
    cv : TCanvas;
begin
  if ARow = 0 then exit;                      // Kopfzeile: Standard
  cv := sg_RAM.Canvas;
  if ARow = sg_RAM.Row then
    begin
    if ACol <= 2 then cv.Brush.Color := TK(clYellow, RGBToColor($FF, $F1, $B8), RGBToColor($4A, $3B, $12))   // aktuelle Zeile
    else cv.Brush.Color := TK($00D0D0, RGBToColor($FB, $E7, $A0), RGBToColor($5A, $47, $14));
    end
  else if ACol = 0 then
    begin
    if ClassicOn then exit;                   // klassisch: Adressspalte im Windows-Stil
    cv.Brush.Color := sg_RAM.FixedColor;
    end
  else if ACol > 2 then cv.Brush.Color := TK(clSilver, RGBToColor($F4, $F6, $F9), RGBToColor($1A, $25, $38))
  else cv.Brush.Color := sg_RAM.Color;
  cv.Brush.Style := bsSolid;
  cv.Font.Color := TK(clBlack, RGBToColor($1F, $29, $37), RGBToColor($E2, $E8, $F0));
  cv.FillRect(aRect);
  s := sg_RAM.Cells[ACol,ARow];
  cv.TextRect(ARect, ARect.Left+4, (ARect.Top+ARect.Bottom-cv.TextHeight('Ag')) div 2, s);
end;

// Mausrad: nur die Ansicht scrollen, die markierte Zeile (Programmzaehler) bleibt
procedure ScrollGridView(g: TStringGrid; delta: integer);
var neu, maxTop: integer;
begin
  maxTop := g.RowCount - g.VisibleRowCount;
  if maxTop < g.FixedRows then maxTop := g.FixedRows;
  neu := g.TopRow + delta;
  if neu > maxTop then neu := maxTop;
  if neu < g.FixedRows then neu := g.FixedRows;
  g.TopRow := neu;
end;

procedure Tfrm_gmain.sg_RAMMouseWheelDown(Sender: TObject; Shift: TShiftState;
  MousePos: TPoint; var Handled: Boolean);
begin
  if Sender is TStringGrid then ScrollGridView(TStringGrid(Sender), 1);
  Handled := True;
end;

procedure Tfrm_gmain.sg_RAMMouseWheelUp(Sender: TObject; Shift: TShiftState;
  MousePos: TPoint; var Handled: Boolean);
begin
  if Sender is TStringGrid then ScrollGridView(TStringGrid(Sender), -1);
  Handled := True;
end;

// Mausrad gebremst, richtet sich aber nach der Windows-Einstellung
// (Settings -> Bluetooth & devices -> Mouse -> "Lines to scroll at a time", Standard 3).
// Pro Raststufe (WheelDelta 120) werden 120 * Windows-Zeilen Einheiten gesammelt;
// je WHEEL_UNITS_PER_ROW Einheiten wird eine Zeile gescrollt.
// 540 = bei Standard 3 Zeilen eine Zeile pro 1,5 Raststufen
// (Mittelweg zwischen 1 Stufe und 2 Stufen pro Zeile).
const WHEEL_UNITS_PER_ROW = 540;
      SPI_GETWHEELSCROLLLINES = $0068;
      WHEEL_PAGESCROLL = $FFFFFFFF;
var WheelAcc: integer = 0;
    ScrollPercent: integer = 100;   // App-Faktor aus Johnny Options (20..300 %)
    WheelGrid: TObject = nil;

function SysParamInfo(uiAction, uiParam: LongWord; pvParam: Pointer; fWinIni: LongWord): LongBool;
  stdcall; external 'user32.dll' name 'SystemParametersInfoW';

procedure Tfrm_gmain.GridMouseWheelSlow(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var rows, lines: integer;
    spi: LongWord;
begin
  Handled := True;
  if not (Sender is TStringGrid) then exit;
  // aktuelle Windows-Einstellung lesen (wirkt sofort, ohne Neustart)
  spi := 3;
  if not SysParamInfo(SPI_GETWHEELSCROLLLINES, 0, @spi, 0) then spi := 3;
  if spi = WHEEL_PAGESCROLL then lines := TStringGrid(Sender).VisibleRowCount   // "eine Seite pro Stufe"
  else lines := Min(spi, 100);
  if lines <= 0 then exit;
  // anderes Grid oder Richtungswechsel: Rest verwerfen
  if (Sender <> WheelGrid) or ((WheelAcc > 0) and (WheelDelta < 0)) or ((WheelAcc < 0) and (WheelDelta > 0)) then
    WheelAcc := 0;
  WheelGrid := Sender;
  WheelAcc := WheelAcc + WheelDelta * lines * ScrollPercent div 100;   // App-Faktor dazu
  rows := WheelAcc div WHEEL_UNITS_PER_ROW;   // positiv = nach oben
  if rows <> 0 then
  begin
    WheelAcc := WheelAcc - rows * WHEEL_UNITS_PER_ROW;
    ScrollGridView(TStringGrid(Sender), -rows);
  end;
end;





{procedure Tfrm_gmain.sg_RAMDrawCell(Sender: TObject; aCol, aRow: Integer;
  aRect: TRect; aState: TGridDrawState);
begin
  if (ARow=sg_RAM.Row) then begin //bei ungeraden Zeilen
    sg_RAM.Canvas.Brush.Color := RGBToColor($FF, $F1, $B8);   // aktuelle Zeile
    sg_RAM.Canvas.FillRect(aRect);
    end;
end;
}

procedure Tfrm_gmain.sg_RAMMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var acol, arow : integer;
    help_h, help_l : integer;

begin
if Button=mbLeft
then begin
      sg_RAM.MouseToCell(X,Y,acol,arow);
      clicked_ramline:=aRow-1;
      if clicked_ramline>=0
      then begin
           ramzeiger:=clicked_ramline+1;
           visualize;
           frm_ramline.lb_Address.caption:=format('%3.3d:',[clicked_ramline]);
           frm_ramline.ed_hi.text:=format('%2.2d',[RAM_H[clicked_ramline]]);
           frm_ramline.ed_lo.text:=format('%3.3d',[RAM_L[clicked_ramline]]);
           frm_ramline.cb_makro.ItemIndex:=RAM_H[clicked_ramline];
           frm_ramline.cb_makro.ItemIndex:=3;
           frm_ramline.befehlsnummer:=RAM_H[clicked_ramline];

           ThemeDialog(frm_ramline);
           frm_ramline.ShowModal;
           if frm_ramline.resultat <> mrcancel then
             begin
             try
             help_h:=StrToInt(frm_ramline.ed_hi.Text);
             except
             help_h:=0;
             end;
             try
             help_l:=StrToInt(frm_ramline.ed_lo.Text);
             except
             help_l:=0;
             end;
             if help_h>19 then
                begin
                help_h:=19;
                help_l:=999;
                end;
             if (help_h<0) or (help_l<0) then
                begin
                help_h:=0;
                help_l:=0;
                end;
             if (help_l>999) then
                begin
                help_l:=999;
                end;
             ram_h[clicked_ramline]:=help_h;
             ram_l[clicked_ramline]:=help_l;
             end;
           end;
       ramzeiger:=clicked_ramline+1;
       visualize;
       end
else begin
     sg_RAM.MouseToCell(X,Y,acol,arow);
      clicked_ramline:=aRow-1;
      if clicked_ramline>=0
      then begin
           ramzeiger:=clicked_ramline+1;
           visualize;
           pmInsertDelete.PopUp();
           end
     end;
end;



procedure Tfrm_gmain.sg_RAMSelectCell(Sender: TObject; aCol, aRow: Integer;
  var CanSelect: Boolean);
begin

end;

procedure Tfrm_gmain.SpeedButton1Click(Sender: TObject);
begin

end;

procedure Tfrm_gmain.StatusBar1DblClick(Sender: TObject);
begin

end;

procedure Tfrm_gmain.tm_blinkTimer(Sender: TObject);
begin
  tm_stop:=true;
  tm_blink.Enabled:=false;
end;


procedure Tfrm_gmain.ChangeMode(Sender: TObject);
begin
if bonsai_mode
then begin
     LOAD_MPC(StdFile('standard_bonsai.mpc'));
     LOAD_MC_Names(StdFile('standard_bonsai.nam'));
     end
else begin
     LOAD_MPC(StdFile('standard.mpc'));
     LOAD_MC_Names(StdFile('standard.nam'));
     end;
ShowMPM;
end;


procedure Tfrm_gmain.FormCreate(Sender: TObject);
var
  rs_metal: TResourceStream;
  gsi: TGdiplusStartupInput;
  i: integer;
  startClassic: boolean;
begin
ed_AB.text:='0';
ed_DB.text:='0';
//sg_RAM.ScrollBars:=ssNone;
sg_DRAM.ScrollBars:=ssNone;
visualize;
RAM_Reset;
tm_stop:=true;
clicked_ramline:=0;
macro_enabled:=false;
LOAD_MPC(StdFile('standard.mpc'));
LOAD_MC_Names(StdFile('standard.nam'));
ramzeiger:=0;
dramzeiger:=0;
manuell:=false;
visualize;
pn_splash.Visible:=false;   // Startbild deaktiviert
tm_splash.Enabled:=false;
lb_Address1.Visible:=false;  // ungenutztes Label aus dem Original
// Lizenzhinweise (GPL v3, Abschnitt 5d): Titelleiste + Info-Fenster mit F1
Caption := 'Johnny 1.01 (modified 2026) -- (C) 2009-2014 Peter Dauscher -- GNU GPL v3, no warranty -- F1: info';
KeyPreview := True;
OnKeyDown := @FormKeyDownInfo;
bonsai_mode:=false;

// Metalltextur fuer den Hintergrund laden (eingebettet als Ressource METALL)
FMetal := TJPEGImage.Create;
try
  rs_metal := TResourceStream.Create(HInstance, 'METALL', PChar(10));
  try
    FMetal.LoadFromStream(rs_metal);
  finally
    rs_metal.Free;
  end;
except
  FreeAndNil(FMetal);   // ohne Textur: grauer Verlauf als Ersatz
end;
FBgW := 0;
FBgH := 0;

// GDI+ fuer geglaettete Hintergrundgrafik starten
FillChar(gsi, SizeOf(gsi), 0);
gsi.GdiplusVersion := 1;
FGdipOK := GdiplusStartup(FGdipToken, @gsi, nil) = 0;

// Gespeichertes Design (hell/dunkel) laden
FDark := false;
try
  with TIniFile.Create(ThemeIniName) do
  try
    FDark := ReadBool('Design', 'Dark', false);
    FClassic := ReadBool('Design', 'Classic', false);
    ScrollPercent := EnsureRange(ReadInteger('Scroll', 'Percent', 100), 20, 300);
  finally
    Free;
  end;
except
end;
// Layout immer im Originalzustand (klassisch) merken, unabhaengig vom
// gespeicherten Design - sonst stimmen nach einem Wechsel die Tabellenmasse nicht
startClassic := FClassic;
FClassic := True;
ClassicOn := True;
DarkModeOn := False;
ApplyTheme;

// Responsive: Originallayout merken, ab jetzt bei Groessenaenderung skalieren
FDesignW := ClientWidth;
FDesignH := ClientHeight;
FTopH := Panel1.Height;
SetLength(FLayout, 0);
RecordLayout(Self);
// Tabellenmasse des modernen Designs zusaetzlich merken (Consolas / Segoe UI)
FClassic := False;
ApplyColors;
for i := 0 to High(FLayout) do
  if FLayout[i].Ctrl is TStringGrid then
  begin
    FLayout[i].TitleFontHM := TStringGrid(FLayout[i].Ctrl).TitleFont.Height;
    FLayout[i].DefRowHM := TStringGrid(FLayout[i].Ctrl).DefaultRowHeight;
  end;
// gespeichertes Design anwenden
FClassic := startClassic;
FLayoutReady := true;
ApplyColors;
OnResize := @FormResizeScale;
// Nach dem Anzeigen noch einmal skalieren: Windows passt die DPI-Skalierung
// erst beim Oeffnen des Fensters an, sonst passt der Inhalt anfangs nicht.
Application.QueueAsyncCall(@DeferredScale, 0);
end;

// =============================================================
// Responsive Layout: alle Elemente proportional zur Fenstergroesse

procedure Tfrm_gmain.RecordLayout(AParent: TWinControl);
var
  i, j, n: integer;
  c: TControl;
  g: TStringGrid;
  resname: string;
  png: TPortableNetworkGraphic;
  rs: TResourceStream;
begin
  for i := 0 to AParent.ControlCount - 1 do
  begin
    c := AParent.Controls[i];
    if c = Panel1 then
    begin
      RecordLayout(Panel1);               // Inhalt der Werkzeugleiste merken
      continue;
    end;
    n := Length(FLayout);
    SetLength(FLayout, n + 1);
    FLayout[n].Ctrl := c;
    FLayout[n].L := c.Left;
    FLayout[n].T := c.Top;
    FLayout[n].W := c.Width;
    FLayout[n].H := c.Height;
    FLayout[n].FontH := TControlHack(c).Font.Height;
    FLayout[n].InBar := Panel1.IsParentOf(c);
    FLayout[n].Glyph := nil;
    FLayout[n].GW := 0;
    FLayout[n].GH := 0;
    FLayout[n].HiRes := nil;
    if (c is TBitBtn) and (TBitBtn(c).Glyph <> nil) and (not TBitBtn(c).Glyph.Empty) then
    begin
      FLayout[n].Glyph := TBitmap.Create;
      FLayout[n].Glyph.Assign(TBitBtn(c).Glyph);
      resname := 'HD_' + UpperCase(c.Name);
      // klassisch / dunkel: eigene Icon-Variante (falls vorhanden)
      if ClassicOn and (FindResource(HInstance, PChar(resname + '_CLASSIC'), PChar(10)) <> 0) then
        resname := resname + '_CLASSIC'
      else if DarkModeOn and (FindResource(HInstance, PChar(resname + '_DARK'), PChar(10)) <> 0) then
        resname := resname + '_DARK';
      if FindResource(HInstance, PChar(resname), PChar(10)) <> 0 then
      begin
        png := TPortableNetworkGraphic.Create;
        rs := TResourceStream.Create(HInstance, resname, PChar(10));
        try
          try
            png.LoadFromStream(rs);
            FLayout[n].HiRes := png;
          except
            png.Free;
          end;
        finally
          rs.Free;
        end;
      end;
    end;
    FLayout[n].TitleFontH := 0;
    FLayout[n].DefRowH := 0;
    FLayout[n].DefColW := 0;
    FLayout[n].TitleFontHM := 0;
    FLayout[n].DefRowHM := 0;
    if c is TStringGrid then
    begin
      g := TStringGrid(c);
      FLayout[n].TitleFontH := g.TitleFont.Height;
      FLayout[n].DefRowH := g.DefaultRowHeight;
      FLayout[n].DefColW := g.DefaultColWidth;
      SetLength(FLayout[n].ColW, g.ColCount);
      for j := 0 to g.ColCount - 1 do
        FLayout[n].ColW[j] := g.ColWidths[j];
    end;
    if c is TWinControl then
      RecordLayout(TWinControl(c));
  end;
end;

procedure Tfrm_gmain.ApplyScale;
var
  i, j: integer;
  f, fx, fy, ft: double;
  gw, gh: integer;
  nb: TBitmap;
  c: TControl;
  g: TStringGrid;
begin
  if not FLayoutReady then exit;
  if (FDesignW <= 0) or (FDesignH - FTopH <= 0) then exit;
  // Werkzeugleiste: gleichmaessig skalieren (Buttons bleiben quadratisch),
  // so dass sie immer komplett in Breite und Hoehe hineinpasst
  ft := Min(ClientWidth / FDesignW, ClientHeight / FDesignH);
  if ft < 0.4 then ft := 0.4;
  // Breite und Hoehe getrennt skalieren -> Fenster wird komplett ausgefuellt
  fx := ClientWidth / FDesignW;
  fy := (ClientHeight - Round(FTopH * ft)) / (FDesignH - FTopH);
  if fx < 0.4 then fx := 0.4;
  if fy < 0.4 then fy := 0.4;
  // Schrift nach dem kleineren Faktor, damit Text immer hineinpasst
  if fx < fy then f := fx else f := fy;

  DisableAlign;
  try
    Panel1.Height := Round(FTopH * ft);
    for i := 0 to High(FLayout) do
    begin
      c := FLayout[i].Ctrl;
      if FLayout[i].InBar then
      begin
        if c = bb_Options then
          // Einstellungen-Button bleibt rechts am Rand (wie im Original)
          c.SetBounds(ClientWidth - Round((FDesignW - FLayout[i].L) * ft),
                      Round(FLayout[i].T * ft),
                      Round(FLayout[i].W * ft), Round(FLayout[i].H * ft))
        else
          c.SetBounds(Round(FLayout[i].L * ft), Round(FLayout[i].T * ft),
                      Round(FLayout[i].W * ft), Round(FLayout[i].H * ft));
        if FLayout[i].FontH <> 0 then
          TControlHack(c).Font.Height := Round(FLayout[i].FontH * ft);
        // Icon mitskalieren (LCL zeichnet Icons sonst immer in Originalgroesse)
        if FLayout[i].Glyph <> nil then
        begin
          gw := Max(4, Round(FLayout[i].Glyph.Width * ft * Screen.PixelsPerInch / 96));
          gh := Max(4, Round(FLayout[i].Glyph.Height * ft * Screen.PixelsPerInch / 96));
          if (gw <> FLayout[i].GW) or (gh <> FLayout[i].GH) then
          begin
            if FLayout[i].HiRes <> nil then
              nb := ScaleGlyph(FLayout[i].HiRes, gw, gh)
            else
              nb := ScaleGlyph(FLayout[i].Glyph, gw, gh);
            if nb <> nil then
            begin
              TBitBtn(c).Glyph.Assign(nb);
              nb.Free;
            end;
            FLayout[i].GW := gw;
            FLayout[i].GH := gh;
          end;
        end;
        continue;
      end;
      if c.Parent = Self then
        c.SetBounds(Round(FLayout[i].L * fx),
                    Panel1.Height + Round((FLayout[i].T - FTopH) * fy),
                    Round(FLayout[i].W * fx), Round(FLayout[i].H * fy))
      else
        c.SetBounds(Round(FLayout[i].L * fx), Round(FLayout[i].T * fy),
                    Round(FLayout[i].W * fx), Round(FLayout[i].H * fy));

      if FLayout[i].FontH <> 0 then
        TControlHack(c).Font.Height := Round(FLayout[i].FontH * f);

      if c is TStringGrid then
      begin
        g := TStringGrid(c);
        // Classic: Masse des Originals, modern: Masse mit der modernen Schrift
        if FClassic or (FLayout[i].DefRowHM = 0) then
        begin
          if FLayout[i].TitleFontH <> 0 then
            g.TitleFont.Height := Round(FLayout[i].TitleFontH * f);
          g.DefaultRowHeight := Round(FLayout[i].DefRowH * fy);
        end
        else
        begin
          if FLayout[i].TitleFontHM <> 0 then
            g.TitleFont.Height := Round(FLayout[i].TitleFontHM * f);
          g.DefaultRowHeight := Round(FLayout[i].DefRowHM * fy);
        end;
        g.DefaultColWidth := Round(FLayout[i].DefColW * fx);
        for j := 0 to High(FLayout[i].ColW) do
          if j < g.ColCount then
            g.ColWidths[j] := Round(FLayout[i].ColW[j] * fx);
      end;
    end;
  finally
    EnableAlign;
  end;
  RenderBackground;
end;

// ---- Pfeile im modernen Design: einheitliche, abgerundete Formen ----
// Gemeinsame Geometrie fuer den Hintergrund (RenderBackgroundModern) und die
// Pfad-Animation (AnimatePath). Lage in cm aus Graphiken/Hintergrund.odg,
// Breiten gleichmaessig skaliert (alle Pfeile gleich breit), Spitzen enden
// mit gleichem Abstand vor dem Ziel.
const
  AG_K  = 1123.0 / 29.7;   // Pixel pro cm im Originalbild
  AG_S  = 0.75;            // Schaftbreite (cm)
  AG_HW = 1.45;            // Breite der Spitze (cm)
  AG_HL = 0.62;            // Laenge der Spitze (cm)
  AG_G  = 0.12;            // Abstand der Spitze zum Ziel (cm)
  AG_OV = 0.06;            // Ansatz reicht so weit unter die Quelle (nur Hintergrund)
  AG_RC = 0.10;            // Eckenradius (cm)
  AG_RT = 0.05;            // Radius an der Spitze (cm)

  AR_DB_RAM  = 0;   // Data Bus -> RAM
  AR_RAM_DB  = 1;   // RAM -> Data Bus
  AR_AB_RAM  = 2;   // Address Bus -> RAM
  AR_INS_AB  = 3;   // Instruction Register -> Address Bus
  AR_PC_AB   = 4;   // Program Counter -> Address Bus
  AR_INS_PC  = 5;   // Instruction Register -> Program Counter
  AR_INS_MC  = 6;   // Instruction Register -> Micro Code
  AR_ACC_DB  = 7;   // Akku -> Data Bus
  AR_DB_INS  = 8;   // Data Bus -> Instruction Register (hoch, dann rechts)
  AR_DB_ACC  = 9;   // Data Bus -> Akku (hoch, dann rechts)
  AR_IN_AB   = 10;  // Eingabefeld -> Address Bus
  AR_IN_DB   = 11;  // Eingabefeld -> Data Bus
  AR_ZERO    = 12;  // "= 0 ?" -> Steuerwerk
  AR_ZERO_S  = 13;  // dasselbe, endet vor der abgedeckten Steuerwerk-Karte

type
  TArrowGeo = record
    Pts: TPtArr;              // Umriss mit abgerundeten Ecken (Pixel)
    GA, GB: TGPPointF;        // Farbverlauf von GA (Quelle) nach GB (Spitze)
    Kind: integer;            // 0 = gerade, 1 = erst hoch, dann nach rechts
    Dir: integer;             // gerade: 0 hoch, 1 runter, 2 rechts, 3 links
    Y0, X0, XR, YB, Arc: double;   // Werte fuer die Pfad-Animation
  end;

function AGPt(x, y: double): TGPPointF;
begin
  Result.X := x;
  Result.Y := y;
end;

// Vieleck mit abgerundeten Ecken (Radius je Ecke in Pixeln, 0 = spitz)
function RoundPoly(const P: array of TGPPointF; const R: array of double): TPtArr;
const
  NSEG = 8;
var
  i, k, n, m, ip, inx: integer;
  vx, vy, ax, ay, bx, by, lp, ln, t, tt, u: double;
begin
  n := Length(P);
  SetLength(Result, n * (NSEG + 1));
  m := 0;
  for i := 0 to n - 1 do
  begin
    ip := (i + n - 1) mod n;
    inx := (i + 1) mod n;
    vx := P[i].X;
    vy := P[i].Y;
    lp := Hypot(P[ip].X - vx, P[ip].Y - vy);
    ln := Hypot(P[inx].X - vx, P[inx].Y - vy);
    t := R[i];
    if t > lp * 0.5 then t := lp * 0.5;
    if t > ln * 0.5 then t := ln * 0.5;
    if (t < 0.3) or (lp < 1e-6) or (ln < 1e-6) then
    begin
      Result[m] := P[i];
      inc(m);
      continue;
    end;
    ax := vx + (P[ip].X - vx) * t / lp;
    ay := vy + (P[ip].Y - vy) * t / lp;
    bx := vx + (P[inx].X - vx) * t / ln;
    by := vy + (P[inx].Y - vy) * t / ln;
    for k := 0 to NSEG do
    begin
      tt := k / NSEG;
      u := 1 - tt;
      Result[m].X := u * u * ax + 2 * u * tt * vx + tt * tt * bx;
      Result[m].Y := u * u * ay + 2 * u * tt * vy + tt * tt * by;
      inc(m);
    end;
  end;
  SetLength(Result, m);
end;

// Form eines Pfeils (sx, sy: Skalierung wie in RenderBackgroundModern;
// ov = Ansatz unter die Quelle verlaengern, nur fuer den Hintergrund)
function ArrowGeo(id: integer; sx, sy: double; ov: boolean): TArrowGeo;
var
  u, o, gp, sh, hw, hl, rc, rt: double;
  geo: TArrowGeo;

  function X(cm: double): double;
  begin
    Result := cm * AG_K * sx;
  end;

  function Y(cm: double): double;
  begin
    Result := cm * AG_K * sy;
  end;

  // gerader Pfeil von (xs, ys) zur Spitze (xt, yt), alles in Pixeln
  procedure Straight(xs, ys, xt, yt, ash, ahw, ahl, rs: double);
  var
    dx, dy, l, nx, ny, bx, by, h, w: double;
  begin
    dx := xt - xs;
    dy := yt - ys;
    l := Hypot(dx, dy);
    if l < 1 then l := 1;
    dx := dx / l;
    dy := dy / l;
    nx := -dy;
    ny := dx;
    if ahl > l * 0.85 then ahl := l * 0.85;
    h := ash / 2;
    w := ahw / 2;
    bx := xt - dx * ahl;
    by := yt - dy * ahl;
    geo.Pts := RoundPoly(
      [AGPt(xs + nx * h, ys + ny * h), AGPt(bx + nx * h, by + ny * h),
       AGPt(bx + nx * w, by + ny * w), AGPt(xt, yt),
       AGPt(bx - nx * w, by - ny * w), AGPt(bx - nx * h, by - ny * h),
       AGPt(xs - nx * h, ys - ny * h)],
      [rs, rc * 0.6, rc, rt, rc, rc * 0.6, rs]);
    geo.GA := AGPt(xs, ys);
    geo.GB := AGPt(xt, yt);
  end;

  // senkrechter Pfeil von der Kante ysrc zur Kante ytgt (cm)
  procedure Vert(xc, ysrc, ytgt: double);
  var
    sg, ys: double;
  begin
    if ytgt < ysrc then sg := -1 else sg := 1;
    ys := Y(ysrc);
    Straight(X(xc), ys - sg * o, X(xc), Y(ytgt) - sg * gp, sh, hw, hl, 0);
    geo.Kind := 0;
    if sg < 0 then geo.Dir := 0 else geo.Dir := 1;
    geo.Y0 := ys;
  end;

  // waagrechter Pfeil von der Kante xsrc zur Kante xtgt (cm)
  procedure Horz(yc, xsrc, xtgt: double);
  var
    sg, xs: double;
  begin
    if xtgt < xsrc then sg := -1 else sg := 1;
    xs := X(xsrc);
    Straight(xs - sg * o, Y(yc), X(xtgt) - sg * gp, Y(yc), sh, hw, hl, 0);
    geo.Kind := 0;
    if sg < 0 then geo.Dir := 3 else geo.Dir := 2;
    geo.X0 := xs;
  end;

  // vom Datenbus (Kante ysrc) senkrecht hoch, dann nach rechts zur Kante xtgt
  procedure UpRight(xc, ysrc, yc, xtgt: double);
  var
    h, w, xcp, ys, ycp, xt, hl2: double;
  begin
    h := sh / 2;
    w := hw / 2;
    xcp := X(xc);
    ys := Y(ysrc) + o;
    ycp := Y(yc);
    xt := X(xtgt) - gp;
    hl2 := hl;
    if hl2 > (xt - (xcp + h)) * 0.85 then hl2 := (xt - (xcp + h)) * 0.85;
    geo.Pts := RoundPoly(
      [AGPt(xcp - h, ys), AGPt(xcp - h, ycp - h), AGPt(xt - hl2, ycp - h),
       AGPt(xt - hl2, ycp - w), AGPt(xt, ycp), AGPt(xt - hl2, ycp + w),
       AGPt(xt - hl2, ycp + h), AGPt(xcp + h, ycp + h), AGPt(xcp + h, ys)],
      [0, sh * 0.9, rc * 0.6, rc, rt, rc, rc * 0.6, rc, 0]);
    geo.GA := AGPt(xcp, ys);
    geo.GB := AGPt(xt, ycp);
    geo.Kind := 1;
    geo.Y0 := Y(ysrc);
    geo.XR := xcp + h;
    geo.YB := ycp + h;
    geo.Arc := (Pi / 2) * h;
  end;

  // Eingabefeld -> Bus: Schaft so hoch wie der Bus, Spitze mit gleichem Winkel
  procedure BusIn(xsrc, ytop, ybot, xtgt: double);
  var
    bh, w: double;
  begin
    bh := Y(ybot) - Y(ytop);
    w := bh / 2 + (AG_HW - AG_S) / 2 * AG_K * u;
    Straight(X(xsrc), (Y(ytop) + Y(ybot)) / 2, X(xtgt) - gp, (Y(ytop) + Y(ybot)) / 2,
             bh, 2 * w, w * AG_HL / (AG_HW / 2), Max(1.5, 5 * u));
    geo.Kind := 0;
    geo.Dir := 2;
    geo.X0 := X(xsrc);
  end;

begin
  geo.Pts := nil;
  geo.Kind := 0;
  geo.Dir := 0;
  geo.Y0 := 0; geo.X0 := 0; geo.XR := 0; geo.YB := 0; geo.Arc := 0;
  geo.GA := AGPt(0, 0);
  geo.GB := AGPt(0, 1);
  u := Min(sx, Sqrt(sx * sy));
  if ov then o := AG_OV * AG_K * u else o := 0;
  gp := AG_G * AG_K * u;
  sh := AG_S * AG_K * u;
  hw := AG_HW * AG_K * u;
  hl := AG_HL * AG_K * u;
  rc := AG_RC * AG_K * u;
  rt := AG_RT * AG_K * u;
  case id of
    AR_DB_RAM: Vert(4.974, 19.201, 16.405);
    AR_RAM_DB: Vert(6.902, 16.405, 19.201);
    AR_AB_RAM: Vert(5.752, 2.599, 3.469);
    AR_INS_AB: Vert(14.913, 6.571, 2.599);
    AR_PC_AB:  Vert(19.510, 6.571, 2.599);
    AR_INS_PC: Horz(7.250, 15.643, 18.603);
    AR_INS_MC: Vert(13.532, 7.937, 10.959);
    AR_ACC_DB: Vert(26.212, 12.038, 19.201);
    AR_DB_INS: UpRight(11.292, 19.201, 7.254, 12.935);
    AR_DB_ACC: UpRight(23.115, 19.201, 11.100, 24.591);
    AR_IN_AB:  BusIn(1.0, 1.0, 2.599, 4.349);
    AR_IN_DB:  BusIn(1.001, 19.2, 20.799, 4.197);
    AR_ZERO:
      begin
        // kleiner Pfeil vom Akku zum Steuerwerk (zeigt wie bisher ins Steuerwerk hinein)
        Straight(X(24.591) + o, Y(9.306), X(20.924), Y(9.306),
                 0.22 * AG_K * u, 0.62 * AG_K * u, 0.45 * AG_K * u, 0);
        geo.Dir := 3;
      end;
    AR_ZERO_S:
      begin
        Straight(X(24.591) + o, Y(9.306), X(21.98), Y(9.306),
                 0.22 * AG_K * u, 0.62 * AG_K * u, 0.45 * AG_K * u, 0);
        geo.Dir := 3;
      end;
  end;
  Result := geo;
end;

function OverlapR(const a, b: TRect): boolean;
begin
  Result := (a.Left < b.Right) and (b.Left < a.Right) and (a.Top < b.Bottom) and (b.Top < a.Bottom);
end;

// ---- Befehls-Buttons im Schaltbild: Pillen in Busfarbe (modernes Design) ----
// Liegen als eigene Felder genau ueber den Original-Buttons. Ein Klick loest
// den Original-Button aus (gleiche Tag-Nummer, gleiche Abfragen).
type
  TPillButton = class(TCustomControl)
  private
    FForm: Tfrm_gmain;
    FOrig: TButton;
    FHot, FDown: boolean;
    FC0, FC1, FC2: Cardinal;       // normal, Maus darueber, gedrueckt (ARGB)
  protected
    procedure Paint; override;
    procedure EraseBackground(DC: HDC); override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  end;

var
  Pills: array of TPillButton;

procedure TPillButton.EraseBackground(DC: HDC);
begin
  // alles zeichnet Paint (kein Flackern)
end;

procedure TPillButton.MouseEnter;
begin
  inherited MouseEnter;
  FHot := true;
  Invalidate;
end;

procedure TPillButton.MouseLeave;
begin
  inherited MouseLeave;
  FHot := false;
  Invalidate;
end;

procedure TPillButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
    FDown := true;
    Invalidate;
  end;
end;

procedure TPillButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  hit: boolean;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if (Button = mbLeft) and FDown then
  begin
    FDown := false;
    hit := (X >= 0) and (Y >= 0) and (X < Width) and (Y < Height);
    Invalidate;
    Update;
    if hit and FOrig.Enabled and FOrig.Visible then
      FOrig.Click;
  end;
end;

procedure TPillButton.Paint;
var
  bmp: TBitmap;
  f: Tfrm_gmain;
  gr, p, br: Pointer;
  col: Cardinal;
  r, d, w, h: single;
  s: string;
  fh, tw, th: integer;
  onPanel: boolean;
begin
  f := FForm;
  if (Width < 2) or (Height < 2) then exit;
  bmp := TBitmap.Create;
  try
    bmp.PixelFormat := pf24bit;
    bmp.SetSize(Width, Height);
    // Hintergrund: Ausschnitt des Schaltbilds bzw. Abdeckung des Steuerwerks
    onPanel := f.pn_hide_ctrl.Visible and OverlapR(BoundsRect, f.pn_hide_ctrl.BoundsRect);
    bmp.Canvas.Brush.Style := bsSolid;
    if onPanel then bmp.Canvas.Brush.Color := f.pn_hide_ctrl.Color
    else bmp.Canvas.Brush.Color := f.Color;
    bmp.Canvas.FillRect(0, 0, Width, Height);
    if (not onPanel) and (f.im_stop.Picture.Graphic is TBitmap) then
      bmp.Canvas.CopyRect(Rect(0, 0, Width, Height), f.im_stop.Picture.Bitmap.Canvas,
        Rect(Left - f.im_stop.Left, Top - f.im_stop.Top,
             Left - f.im_stop.Left + Width, Top - f.im_stop.Top + Height));

    if not FOrig.Enabled then col := $FF94A3B8
    else if FDown and FHot then col := FC2
    else if FHot then col := FC1
    else col := FC0;

    // Rundung wie bei den Windows-Buttons (nicht staerker)
    r := 4 * Screen.PixelsPerInch / 96;
    w := Width;
    h := Height;
    if f.FGdipOK and (GdipCreateFromHDC(PtrUInt(bmp.Canvas.Handle), gr) = 0) then
    begin
      GdipSetSmoothingMode(gr, 4);
      GdipSetPixelOffsetMode(gr, 2);
      d := 2 * r;
      if d > w then d := w;
      if d > h then d := h;
      GdipCreatePath(0, p);
      GdipAddPathArc(p, 0, 0, d, d, 180, 90);
      GdipAddPathArc(p, w - d, 0, d, d, 270, 90);
      GdipAddPathArc(p, w - d, h - d, d, d, 0, 90);
      GdipAddPathArc(p, 0, h - d, d, d, 90, 90);
      GdipClosePathFigure(p);
      GdipCreateSolidFill(col, br);
      GdipFillPath(gr, br, p);
      GdipDeleteBrush(br);
      GdipDeletePath(p);
      GdipDeleteGraphics(gr);
    end
    else
    begin
      bmp.Canvas.Brush.Color := RGBToColor((col shr 16) and $FF, (col shr 8) and $FF, col and $FF);
      bmp.Canvas.Pen.Style := psClear;
      bmp.Canvas.RoundRect(0, 0, Width + 1, Height + 1, Round(2 * r), Round(2 * r));
    end;

    // Beschriftung: Segoe UI, "->" als echter Pfeil
    s := FOrig.Caption;
    if Trim(s) = '' then s := #$E2#$86#$92
    else s := StringReplace(s, '->', ' ' + #$E2#$86#$92 + ' ', [rfReplaceAll]);
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Font.Name := 'Segoe UI Semibold';
    bmp.Canvas.Font.Style := [];
    bmp.Canvas.Font.Quality := fqCleartype;
    bmp.Canvas.Font.Color := clWhite;
    fh := Abs(FOrig.Font.Height);
    if fh < 8 then fh := Max(8, Round(h * 0.5));
    fh := Min(fh, Max(6, Round(h * 0.62)));
    repeat
      bmp.Canvas.Font.Height := -fh;
      tw := bmp.Canvas.TextWidth(s);
      if (tw <= Width - 6) or (fh <= 6) then break;
      // zu eng: erst die Leerzeichen um den Pfeil weglassen, dann kleiner
      if Pos(' ', s) > 0 then
        s := StringReplace(s, ' ', '', [rfReplaceAll])
      else
        dec(fh);
    until false;
    th := bmp.Canvas.TextHeight(s);
    bmp.Canvas.TextOut((Width - tw) div 2, (Height - th) div 2, s);

    Canvas.Draw(0, 0, bmp);
  finally
    bmp.Free;
  end;
end;

// Pillen anlegen (einmal, beim Start)
procedure CreatePills(f: Tfrm_gmain);

  procedure Add(b: TButton; kind: integer);
  var
    pl: TPillButton;
  begin
    pl := TPillButton.Create(f);
    pl.FForm := f;
    pl.FOrig := b;
    pl.ControlStyle := pl.ControlStyle + [csOpaque] - [csSetCaption];
    pl.Cursor := crHandPoint;
    pl.TabStop := false;
    case kind of
      0: begin pl.FC0 := $FF059669; pl.FC1 := $FF047857; pl.FC2 := $FF065F46; end;   // gruen (Data Bus)
      1: begin pl.FC0 := $FF2563EB; pl.FC1 := $FF1D4ED8; pl.FC2 := $FF1E40AF; end;   // blau (Address Bus)
      2: begin pl.FC0 := $FFEA580C; pl.FC1 := $FFC2410C; pl.FC2 := $FF9A3412; end;   // orange (Micro Code)
    else
         begin pl.FC0 := $FFDC2626; pl.FC1 := $FFB91C1C; pl.FC2 := $FF991B1B; end;   // rot (stopp)
    end;
    pl.Visible := false;
    pl.Parent := f;
    SetLength(Pills, Length(Pills) + 1);
    Pills[High(Pills)] := pl;
  end;

begin
  if Length(Pills) > 0 then exit;
  Add(f.pb_US_TAB, 1);  Add(f.pb_INS_TAB, 1);  Add(f.pb_PC_TAB, 1);
  Add(f.pb_PC_FIN, 1);  Add(f.pb_PC_INC, 1);   Add(f.pb_PC_INZ, 1);
  Add(f.pb_US_TDB, 0);  Add(f.pb_RAM_FDB, 0);  Add(f.pb_RAM_TDB, 0);
  Add(f.pb_INS_FDB, 0); Add(f.pb_ACC_TDB, 0);  Add(f.pb_ACC_FDB, 0);
  Add(f.pb_ACC_PLS, 0); Add(f.pb_ACC_MIN, 0);  Add(f.pb_ACC_RST, 0);
  Add(f.pb_ACC_INC, 0); Add(f.pb_ACC_DEC, 0);
  Add(f.pb_MPC_FIN, 2); Add(f.pb_MPC_RST, 2);
  Add(f.pb_stopp, 3);
end;

// Button mittig auf die Achse seines Pfeils setzen (nur modernes Design).
// ax = senkrechte Achse (x in cm), ay = waagrechte Achse (y in cm), -1 = keine
procedure CenterOnArrow(f: Tfrm_gmain; b: TButton);
var
  ax, ay, sx, sy: double;
  nl, nt, nw, mw: integer;
begin
  ax := -1; ay := -1;
  if b = f.pb_RAM_FDB then ax := 4.974
  else if b = f.pb_RAM_TDB then ax := 6.902
  else if b = f.pb_INS_TAB then ax := 14.913
  else if b = f.pb_PC_TAB then ax := 19.510
  else if b = f.pb_MPC_FIN then ax := 13.532
  else if b = f.pb_INS_FDB then ax := 11.292
  else if (b = f.pb_ACC_FDB) or (b = f.pb_ACC_PLS) or (b = f.pb_ACC_MIN) then ax := 23.115
  else if b = f.pb_ACC_TDB then ax := 26.212
  else if b = f.pb_PC_FIN then ay := 7.250
  // ohne Pfeil: mittig unter dem jeweiligen Baustein
  else if (b = f.pb_ACC_RST) or (b = f.pb_ACC_INC) or (b = f.pb_ACC_DEC) then ax := 24.591 + 3.091 / 2
  else if (b = f.pb_PC_INC) or (b = f.pb_PC_INZ) or (b = f.pb_MPC_RST) or (b = f.pb_stopp) then ax := 18.603 + 1.849 / 2;
  if (ax < 0) and (ay < 0) then exit;
  if (f.im_stop.Width < 10) or (f.im_stop.Height < 10) then exit;
  sx := f.im_stop.Width / 1123.0;
  sy := f.im_stop.Height / 794.0;
  nl := b.Left;
  nt := b.Top;
  nw := b.Width;
  // db->ram und ram->db liegen eng: nicht breiter als der Pfeilabstand
  if (b = f.pb_RAM_FDB) or (b = f.pb_RAM_TDB) then
  begin
    mw := Round((6.902 - 4.974) * AG_K * sx) - Round(6 * Screen.PixelsPerInch / 96);
    if nw > mw then nw := mw;
  end;
  if ax >= 0 then nl := f.im_stop.Left + Round(ax * AG_K * sx - nw / 2);
  if ay >= 0 then nt := f.im_stop.Top + Round(ay * AG_K * sy - b.Height / 2);
  // vom ausgeblendeten Steuerwerk verdeckte Buttons nicht unter dem Rand hervorschauen lassen
  if f.pn_hide_ctrl.Visible and OverlapR(Rect(nl, nt, nl + nw, nt + b.Height), f.pn_hide_ctrl.BoundsRect) then
  begin
    if nl < f.pn_hide_ctrl.Left then nl := f.pn_hide_ctrl.Left;
    if nl + nw > f.pn_hide_ctrl.Left + f.pn_hide_ctrl.Width then nl := f.pn_hide_ctrl.Left + f.pn_hide_ctrl.Width - nw;
  end;
  if (nl <> b.Left) or (nt <> b.Top) or (nw <> b.Width) then
    b.SetBounds(nl, nt, nw, b.Height);
end;

// Zahlenanzeige mittig in ihr Element setzen (cx, cy = Mittelpunkt in cm)
procedure CenterLabel(f: Tfrm_gmain; l: TLabel; cx, cy: double);
var
  sx, sy: double;
  nl, nt: integer;
begin
  sx := f.im_stop.Width / 1123.0;
  sy := f.im_stop.Height / 794.0;
  l.AdjustSize;
  nl := f.im_stop.Left + Round(cx * AG_K * sx - l.Width / 2);
  nt := f.im_stop.Top + Round(cy * AG_K * sy - l.Height / 2);
  if (nl <> l.Left) or (nt <> l.Top) then
    l.SetBounds(nl, nt, l.Width, l.Height);
end;

// alle Zahlenanzeigen der Busse, des RAM und des Akkus zentrieren
procedure CenterLabels(f: Tfrm_gmain);
begin
  if (f.im_stop.Width < 10) or (f.im_stop.Height < 10) then exit;
  CenterLabel(f, f.lb_RAM_AD, 2.386 + 7.178 / 2, (3.469 + 4.565) / 2);           // RAM-Kopf
  CenterLabel(f, f.lb_RAM_D, 2.386 + 7.178 / 2, (4.565 + 10.817 + 3.469 + 12.936) / 2); // RAM-Fuss
  CenterLabel(f, f.lb_ACC_AC, 24.591 + 3.091 / 2, 8.113 + 3.925 / 2);            // Akkumulator
  CenterLabel(f, f.lb_DB, 4.197 + 24.503 / 2, 19.201 + 1.599 / 2);                // Data Bus
  CenterLabel(f, f.lb_AB, 4.349 + 16.818 / 2, 1.0 + 1.599 / 2);                   // Address Bus
end;

// Lage, Sichtbarkeit und Hinweise der Pillen an die Original-Buttons anpassen
procedure SyncPills(f: Tfrm_gmain; repaint: boolean);
var
  i: integer;
  pl: TPillButton;
  b: TButton;
  vis: boolean;
begin
  // erst nach dem Merken des Originallayouts (sonst verschiebt sich auch Classic)
  if not f.FLayoutReady then exit;
  if not f.FClassic then CenterLabels(f);
  for i := 0 to High(Pills) do
  begin
    pl := Pills[i];
    b := pl.FOrig;
    if not f.FClassic then CenterOnArrow(f, b);
    // vom ausgeblendeten Steuerwerk verdeckte Buttons bleiben verdeckt
    vis := (not f.FClassic) and b.Visible and
           ((b = f.pb_stopp) or not (f.pn_hide_ctrl.Visible and OverlapR(b.BoundsRect, f.pn_hide_ctrl.BoundsRect)));
    if vis then
    begin
      if (pl.Left <> b.Left) or (pl.Top <> b.Top) or (pl.Width <> b.Width) or (pl.Height <> b.Height) then
        pl.SetBounds(b.Left, b.Top, b.Width, b.Height);
      pl.Hint := b.Hint;
      pl.ShowHint := b.ShowHint;
    end;
    if pl.Visible <> vis then
    begin
      pl.Visible := vis;
      if vis then pl.BringToFront;
    end
    else if vis and repaint then
    begin
      pl.BringToFront;
      pl.Invalidate;
    end;
  end;
end;

// Zeichnet den Hintergrund (Busse, Pfeile, Kaesten, Beschriftungen) passend
// zur aktuellen Groesse von im_stop. Koordinaten in cm aus der Original-
// Vorlage Graphiken/Hintergrund.odg (Seite 2), 1 cm = 1123/29.7 Pixel.
// Formen werden in X und Y getrennt skaliert (passen so zu den Bedien-
// elementen), Texte immer gleichmaessig -> keine verzerrte Schrift.
procedure Tfrm_gmain.RenderBackground;
begin
  if FClassic then RenderBackgroundClassic else RenderBackgroundModern;
  SyncPills(Self, true);
end;

// Hintergrund im klassischen Design (Metall-Look des Originals),
// unveraendert aus der klassischen Version uebernommen.
procedure Tfrm_gmain.RenderBackgroundClassic;
const
  K = 1123.0 / 29.7;        // Pixel pro cm im Originalbild (1123 x 794)
  SHADOW_X = 0.105;         // Schattenversatz in cm
  SHADOW_Y = 0.175;
var
  bmp: TBitmap;
  W, H, pass, i: integer;
  sx, sy, fs, ox, oy, y: double;
  cGreen, cBlue, cGray, cOrange, cDark, cTitle: TColor;
  showCU: boolean;    // Innenteile des Steuerwerks zeichnen?

  function MX(cm: double): integer;
  begin
    Result := Round((cm + ox) * K * sx);
  end;

  function MY(cm: double): integer;
  begin
    Result := Round((cm + oy) * K * sy);
  end;

  procedure SetFill(c: TColor; border: boolean);
  begin
    bmp.Canvas.Brush.Style := bsSolid;
    bmp.Canvas.Pen.Style := psSolid;
    bmp.Canvas.Pen.Width := 1;
    if pass = 0 then
    begin
      bmp.Canvas.Brush.Color := clBlack;
      bmp.Canvas.Pen.Color := clBlack;
    end
    else
    begin
      bmp.Canvas.Brush.Color := c;
      if border then bmp.Canvas.Pen.Color := clBlack
                else bmp.Canvas.Pen.Color := c;
    end;
  end;

  procedure Box(x, y, w, h: double; c: TColor; border: boolean);
  begin
    SetFill(c, border);
    bmp.Canvas.Rectangle(MX(x), MY(y), MX(x + w) + 1, MY(y + h) + 1);
  end;

  // Polygon in Einheiten 0..21600 (wie die Formen in LibreOffice)
  procedure Poly(x, y, w, h: double; const u: array of double; mv: boolean; c: TColor);
  var
    pts: array of TPoint;
    j, n: integer;
    py: double;
  begin
    n := Length(u) div 2;
    SetLength(pts, n);
    for j := 0 to n - 1 do
    begin
      py := u[2 * j + 1];
      if mv then py := 21600 - py;
      pts[j] := Point(MX(x + w * u[2 * j] / 21600), MY(y + h * py / 21600));
    end;
    SetFill(c, false);
    bmp.Canvas.Polygon(pts);
  end;

  // Pfeil nach unten (mv = true: nach oben); a0 = Hoehe Spitzenansatz, a1 = Schaftrand
  procedure DownArrow(x, y, w, h, a0, a1: double; mv: boolean; c: TColor);
  begin
    Poly(x, y, w, h, [a1, 0, 21600 - a1, 0, 21600 - a1, a0, 21600, a0,
                      10800, 21600, 0, a0, a1, a0], mv, c);
  end;

  // Pfeil nach rechts; a0 = Breite bis Spitzenansatz, a1 = Schaftrand
  procedure RightArrow(x, y, w, h, a0, a1: double; c: TColor);
  begin
    Poly(x, y, w, h, [0, a1, a0, a1, a0, 0, 21600, 10800,
                      a0, 21600, a0, 21600 - a1, 0, 21600 - a1], false, c);
  end;

  // Dreieck nach rechts (Pfeilspitze links an den Bussen)
  procedure TriRight(xb, xa, y1, y2: double; c: TColor);
  begin
    SetFill(c, false);
    bmp.Canvas.Polygon([Point(MX(xb), MY(y1)), Point(MX(xa), MY((y1 + y2) / 2)),
                        Point(MX(xb), MY(y2))]);
  end;

  procedure RoundBox(x, y, w, h: double; c: TColor);
  var
    r: double;
  begin
    SetFill(c, true);
    r := 3600 / 21600 * Min(w, h);
    bmp.Canvas.RoundRect(MX(x), MY(y), MX(x + w) + 1, MY(y + h) + 1,
                         Round(2 * r * K * sx), Round(2 * r * K * sy));
  end;

  // Alle gefuellten Formen (pass 0 = Schatten, pass 1 = Formen)
  procedure Shapes;
  begin
    Box(4.197, 19.201, 24.503, 1.599, cGreen, false);              // Data Bus
    Box(2.386, 3.469, 7.178, 12.936, cGray, true);                 // RAM aussen
    DownArrow(4.036, 16.449, 1.876, 2.978, 14855.38, 5155.46, true, cGreen);   // db->ram
    DownArrow(5.964, 16.434, 1.876, 2.868, 14554.18, 5638.79, false, cGreen);  // ram->db
    if showCU then Box(12.935, 6.571, 2.708, 1.366, cGray, true);                 // Instruction Register
    if showCU then Box(10.803, 7.385, 0.978, 12.077, cGreen, false);              // Bus zum IR
    if showCU then RightArrow(10.803, 6.397, 2.104, 1.774, 16200, 5400, cGreen);
    if showCU then RightArrow(15.788, 6.455, 2.733, 1.658, 14481.64, 6054.25, cBlue);       // IR -> PC
    if showCU then Box(18.603, 6.571, 1.849, 1.337, cGray, true);                 // Program Counter
    if showCU then DownArrow(13.02, 7.996, 1.024, 2.878, 18246.34, 5710.83, false, cOrange); // IR -> Microcode
    if showCU then Box(12.735, 10.959, 4.797, 7.728, cGray, true);                // Microcode aussen
    if showCU then Box(12.744, 12.288, 4.787, 5.296, cGray, true);                // Microcode innen
    Box(24.591, 8.113, 3.091, 3.925, cGray, true);                 // Akkumulator
    Box(22.627, 11.07, 0.977, 8.93, cGreen, false);                // Bus zum Akku
    RightArrow(22.627, 10.335, 1.95, 1.89, 16200, 5400, cGreen);
    DownArrow(25.267, 12.096, 1.89, 7.337, 18656.42, 5208.67, false, cGreen); // acc->db
    Box(2.394, 4.565, 7.152, 10.817, cGray, true);                 // RAM innen
    RoundBox(22.504, 8.79, 1.308, 1.034, cDark);                   // "= 0 ?"-Lampe
    Box(4.349, 1.0, 16.818, 1.599, cBlue, false);                  // Address Bus
    DownArrow(4.814, 2.559, 1.876, 0.881, 9160.21, 6283.22, false, cBlue);    // Bus -> RAM
    if showCU then DownArrow(14.166, 2.56, 1.494, 3.925, 16200, 5400, true, cBlue);          // IR -> Bus
    if showCU then DownArrow(18.764, 2.56, 1.493, 3.925, 16200, 5400, true, cBlue);          // PC -> Bus
    TriRight(3.495, 4.577, 0.76, 2.826, cBlue);                    // Spitze Address Bus
    Box(1.0, 1.0, 2.528, 1.599, cBlue, false);
    TriRight(3.496, 4.578, 18.96, 21.026, cGreen);                 // Spitze Data Bus
    Box(1.001, 19.2, 2.528, 1.599, cGreen, false);
  end;

  procedure Txt(const s: string; x, yc, pt: double; c: TColor);
  begin
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Font.Name := 'Arial';
    bmp.Canvas.Font.Style := [fsBold];
    bmp.Canvas.Font.Color := c;
    bmp.Canvas.Font.Height := -Max(6, Round(pt * 96 / 72 * fs));
    bmp.Canvas.TextOut(MX(x), MY(yc) - bmp.Canvas.TextHeight(s) div 2, s);
  end;

  procedure Txt2(const s1, s2: string; x, yc, pt: double; c: TColor);
  var
    lh, y0: integer;
  begin
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Font.Name := 'Arial';
    bmp.Canvas.Font.Style := [fsBold];
    bmp.Canvas.Font.Color := c;
    bmp.Canvas.Font.Height := -Max(6, Round(pt * 96 / 72 * fs));
    lh := bmp.Canvas.TextHeight('Ag');   // Zeilenhoehe passend zur Schrift
    y0 := MY(yc) - lh;
    bmp.Canvas.TextOut(MX(x), y0, s1);
    bmp.Canvas.TextOut(MX(x), y0 + lh, s2);
  end;

begin
  if (im_stop = nil) then exit;
  W := im_stop.Width;
  H := im_stop.Height;
  if (W < 10) or (H < 10) then exit;
  if (W = FBgW) and (H = FBgH) then exit;   // Groesse unveraendert
  FBgW := W;
  FBgH := H;

  sx := W / 1123.0;
  sy := H / 794.0;
  showCU := not pn_hide_ctrl.Visible;
  // Schrift gleichmaessig skalieren: Mittel aus Breite/Hoehe, aber nie breiter als Platz da ist
  fs := Min(sx, Sqrt(sx * sy));

  cGreen  := RGBToColor($00, $FF, $81);
  cBlue   := RGBToColor($99, $CC, $FF);
  cGray   := RGBToColor($C0, $C0, $C0);
  cOrange := RGBToColor($FF, $99, $66);
  cDark   := RGBToColor($66, $66, $66);
  cTitle  := RGBToColor($C0, $C0, $C0);

  bmp := TBitmap.Create;
  try
    bmp.SetSize(W, H);
    ox := 0;
    oy := 0;

    // Metalloberflaeche
    if FMetal <> nil then
      bmp.Canvas.StretchDraw(Rect(0, 0, MX(29.7), MY(21.907)), FMetal)
    else
      bmp.Canvas.GradientFill(Rect(0, 0, W, H), RGBToColor($A0, $A0, $A0),
                              RGBToColor($60, $60, $60), gdVertical);

    // Schatten
    pass := 0;
    ox := SHADOW_X;
    oy := SHADOW_Y;
    Shapes;
    ox := 0;
    oy := 0;

    // Gestrichelte Trennlinien
    bmp.Canvas.Brush.Style := bsSolid;
    bmp.Canvas.Brush.Color := cGray;
    bmp.Canvas.Pen.Style := psClear;
    for i := 0 to 1 do
    begin
      y := 0;
      while y < 21.9 do
      begin
        if i = 0 then
          bmp.Canvas.FillRect(MX(10.125), MY(y), Max(MX(10.225), MX(10.125) + 1), Max(MY(y + 0.197), MY(y) + 1))
        else
          bmp.Canvas.FillRect(MX(21.593), MY(y), Max(MX(21.693), MX(21.593) + 1), Max(MY(y + 0.197), MY(y) + 1));
        y := y + 0.394;
      end;
    end;

    // Formen
    pass := 1;
    Shapes;

    // Weisse Linie mit Pfeil vom Akku ("= 0 ?" -> Steuerwerk)
    bmp.Canvas.Pen.Style := psSolid;
    bmp.Canvas.Pen.Color := clWhite;
    bmp.Canvas.Pen.Width := Max(1, Round(fs));
    bmp.Canvas.Line(MX(24.573), MY(9.306), MX(20.924 + 0.45), MY(9.306));
    bmp.Canvas.Brush.Style := bsSolid;
    bmp.Canvas.Brush.Color := clWhite;
    bmp.Canvas.Pen.Width := 1;
    bmp.Canvas.Polygon([Point(MX(20.924), MY(9.306)),
                        Point(MX(20.924 + 0.45), MY(9.306 - 0.15)),
                        Point(MX(20.924 + 0.45), MY(9.306 + 0.15))]);

    // Beschriftungen
    Txt('MEMORY', 4.887, 0.441, 14, cTitle);
    Txt('CONTROL UNIT', 13.88, 0.441, 14, cTitle);
    Txt('ARITHMETIC LOGIC UNIT', 22.687, 0.441, 14, cTitle);
    Txt('Address Bus', 5.158, 1.8565, 26, clWhite);
    Txt('Data Bus', 5.158, 19.9995, 26, clWhite);
    Txt('RAM', 1.28, 3.824, 12, clWhite);
    if showCU then Txt('Prg. Counter', 18.427, 8.41, 12, clWhite);
    if showCU then Txt2('Instruction', 'Register', 14.012, 8.6475, 12, clWhite);
    if showCU then Txt2('Micro', 'Code', 17.783, 13.6915, 12, clWhite);
    Txt('Accumulator', 24.747, 7.817, 12, clWhite);
    Txt('= 0 ?', 22.717, 8.35, 12, clWhite);

    im_stop.Picture.Assign(bmp);
  finally
    bmp.Free;
  end;
end;

procedure Tfrm_gmain.RenderBackgroundModern;
// Zeichnet den Hintergrund im Design "Modern hell": heller Verlauf, drei
// Karten (Memory / Control Unit / ALU), Busse und Pfeile mit Farbverlauf,
// Bausteine als helle Karten - alles geglaettet ueber GDI+.
// Koordinaten in cm aus der Original-Vorlage (Graphiken/Hintergrund.odg).
const
  K = 1123.0 / 29.7;          // Pixel pro cm im Originalbild (1123 x 794)
var
  bmp: TBitmap;
  W, H: integer;
  sx, sy, fs, shd: double;
  gr: Pointer;
  cBlue0, cBlue1, cGreen0, cGreen1, cOr0, cOr1: Cardinal;

  function MaxF(a, b: double): double;
  begin
    if a > b then Result := a else Result := b;
  end;

  function PX(cm: double): single;
  begin
    Result := cm * K * sx;
  end;

  function PY(cm: double): single;
  begin
    Result := cm * K * sy;
  end;

  function ARGB(a, r, g, b: byte): Cardinal;
  begin
    Result := (Cardinal(a) shl 24) or (Cardinal(r) shl 16) or (Cardinal(g) shl 8) or Cardinal(b);
  end;

  function RRect(x, y, w, h, r: single): Pointer;
  var
    p: Pointer;
    d: single;
  begin
    GdipCreatePath(0, p);
    d := 2 * r;
    if d > w then d := w;
    if d > h then d := h;
    if d < 1 then
      GdipAddPathRectangle(p, x, y, w, h)
    else
    begin
      GdipAddPathArc(p, x, y, d, d, 180, 90);
      GdipAddPathArc(p, x + w - d, y, d, d, 270, 90);
      GdipAddPathArc(p, x + w - d, y + h - d, d, d, 0, 90);
      GdipAddPathArc(p, x, y + h - d, d, d, 90, 90);
      GdipClosePathFigure(p);
    end;
    Result := p;
  end;

  procedure FillP(p: Pointer; col: Cardinal);
  var
    br: Pointer;
  begin
    GdipCreateSolidFill(col, br);
    GdipFillPath(gr, br, p);
    GdipDeleteBrush(br);
  end;

  procedure FillGrad(p: Pointer; y0, y1: single; c0, c1: Cardinal);
  var
    br: Pointer;
    a, b: TGPPointF;
  begin
    a.X := 0; a.Y := y0 - 1;
    b.X := 0; b.Y := y1 + 1;
    GdipCreateLineBrush(@a, @b, c0, c1, 3, br);
    GdipFillPath(gr, br, p);
    GdipDeleteBrush(br);
  end;

  procedure StrokeP(p: Pointer; col: Cardinal; w: single);
  var
    pen: Pointer;
  begin
    GdipCreatePen1(col, w, 2, pen);
    GdipDrawPath(gr, pen, p);
    GdipDeletePen(pen);
  end;

  // weicher Schatten (mehrere halbtransparente, wachsende Lagen)
  procedure SoftShadow(x, y, w, h, r: single; strength: byte);
  var
    i: integer;
    p: Pointer;
    e: single;
  begin
    for i := 4 downto 1 do
    begin
      e := i * MaxF(1.0, fs * 1.6);
      p := RRect(x - e * 0.5, y - e * 0.2, w + e, h + e * 0.9, r + e * 0.5);
      FillP(p, TCA(ARGB(strength, 15, 23, 42), ARGB(strength * 2, 0, 0, 0)));
      GdipDeletePath(p);
    end;
  end;

  // kurzer, schwacher Schlagschatten fuer Busse und Pfeile (eine Lage)
  procedure DropShadow(p: Pointer);
  begin
    GdipTranslateWorldTransform(gr, 0, shd * 0.6, 0);
    FillP(p, TCA(ARGB(20, 15, 23, 42), ARGB(40, 0, 0, 0)));
    GdipResetWorldTransform(gr);
  end;

  procedure ColorShape(p: Pointer; y0, y1: double; c0, c1: Cardinal);
  begin
    DropShadow(p);
    FillGrad(p, PY(y0), PY(y1), c0, c1);
    GdipDeletePath(p);
  end;

  // Bus- bzw. Leitungsbalken (abgerundet)
  procedure Bar(x, y, w, h: double; c0, c1: Cardinal);
  var
    r: single;
  begin
    r := MaxF(1.5, 5 * fs);
    ColorShape(RRect(PX(x), PY(y), PX(x + w) - PX(x), PY(y + h) - PY(y), r), y, y + h, c0, c1);
  end;

  // Pfeil aus der gemeinsamen Geometrie (ArrowGeo), Verlauf in Pfeilrichtung
  procedure Arrow(id: integer; c0, c1: Cardinal);
  var
    g: TArrowGeo;
    p, br: Pointer;
  begin
    g := ArrowGeo(id, sx, sy, true);
    if Length(g.Pts) < 3 then exit;
    GdipCreatePath(0, p);
    GdipAddPathPolygon(p, @g.Pts[0], Length(g.Pts));
    DropShadow(p);
    GdipCreateLineBrush(@g.GA, @g.GB, c0, c1, 3, br);
    GdipFillPath(gr, br, p);
    GdipDeleteBrush(br);
    GdipDeletePath(p);
  end;

  // Baustein (RAM, Register, Akku ...) als helle Karte
  procedure Block(x, y, w, h: double);
  var
    p: Pointer;
    r: single;
  begin
    r := MaxF(2, 7 * fs);
    SoftShadow(PX(x), PY(y), PX(x + w) - PX(x), PY(y + h) - PY(y), r, 9);
    p := RRect(PX(x), PY(y), PX(x + w) - PX(x), PY(y + h) - PY(y), r);
    FillGrad(p, PY(y), PY(y + h), TCA(ARGB(255, $FF, $FF, $FF), ARGB(255, $26, $34, $49)), TCA(ARGB(255, $F1, $F5, $F9), ARGB(255, $1E, $29, $3B)));
    StrokeP(p, TCA(ARGB(255, $CB, $D5, $E1), ARGB(255, $3B, $4A, $61)), MaxF(1, fs));
    GdipDeletePath(p);
  end;

  // Innenfeld eines Bausteins
  procedure Inner(x, y, w, h: double);
  var
    p: Pointer;
  begin
    p := RRect(PX(x), PY(y), PX(x + w) - PX(x), PY(y + h) - PY(y), MaxF(1, 3 * fs));
    FillP(p, TCA(ARGB(255, $FF, $FF, $FF), ARGB(255, $12, $1B, $2B)));
    StrokeP(p, TCA(ARGB(255, $E2, $E8, $F0), ARGB(255, $33, $41, $55)), MaxF(1, fs));
    GdipDeletePath(p);
  end;

  // Bereichskarte (Memory / Control Unit / ALU)
  procedure Card(x0, x1: double);
  var
    p: Pointer;
    r, x, y, w, h: single;
  begin
    r := MaxF(4, 14 * fs);
    x := PX(x0); y := PY(0.14);
    w := PX(x1) - x; h := PY(20.93) - y;
    SoftShadow(x, y, w, h, r, 6);
    p := RRect(x, y, w, h, r);
    FillP(p, TCA(ARGB(255, $FF, $FF, $FF), ARGB(255, $17, $21, $33)));
    StrokeP(p, TCA(ARGB(255, $E3, $E8, $EF), ARGB(255, $26, $32, $44)), MaxF(1, fs));
    GdipDeletePath(p);
  end;

  procedure SetFont(const fname: string; pt: double; col: TColor);
  begin
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Font.Name := fname;
    bmp.Canvas.Font.Style := [];
    bmp.Canvas.Font.Quality := fqCleartype;
    bmp.Canvas.Font.Color := col;
    bmp.Canvas.Font.Height := -Max(6, Round(pt * 96 / 72 * fs));
  end;

  procedure Txt(const s: string; x, yc, pt: double; col: TColor; const fname: string);
  begin
    SetFont(fname, pt, col);
    bmp.Canvas.TextOut(Round(PX(x)), Round(PY(yc)) - bmp.Canvas.TextHeight(s) div 2, s);
  end;

  // waagrecht mittig um xc (cm)
  procedure TxtC(const s: string; xc, yc, pt: double; col: TColor; const fname: string);
  begin
    SetFont(fname, pt, col);
    bmp.Canvas.TextOut(Round(PX(xc)) - bmp.Canvas.TextWidth(s) div 2, Round(PY(yc)) - bmp.Canvas.TextHeight(s) div 2, s);
  end;

  procedure Txt2(const s1, s2: string; x, yc, pt: double; col: TColor; const fname: string);
  var
    lh, y0: integer;
  begin
    SetFont(fname, pt, col);
    lh := bmp.Canvas.TextHeight('Ag');
    y0 := Round(PY(yc)) - lh;
    bmp.Canvas.TextOut(Round(PX(x)), y0, s1);
    bmp.Canvas.TextOut(Round(PX(x)), y0 + lh, s2);
  end;

var
  p, br, pen: Pointer;
  a, b: TGPPointF;
  cLabel, cTitle: TColor;
  showCU: boolean;
  aid: integer;
begin
  if (im_stop = nil) or (not FGdipOK) then exit;
  // Innenteile des Steuerwerks nur zeichnen, wenn es eingeblendet ist
  showCU := not pn_hide_ctrl.Visible;
  W := im_stop.Width;
  H := im_stop.Height;
  if (W < 10) or (H < 10) then exit;
  if (W = FBgW) and (H = FBgH) then exit;
  FBgW := W;
  FBgH := H;

  sx := W / 1123.0;
  sy := H / 794.0;
  fs := Min(sx, Sqrt(sx * sy));
  shd := MaxF(1.5, 3.5 * fs);

  cBlue0  := ARGB(255, $93, $C9, $FF);  cBlue1  := ARGB(255, $5B, $A3, $F5);
  cGreen0 := ARGB(255, $5E, $E6, $A8);  cGreen1 := ARGB(255, $1F, $C2, $7A);
  cOr0    := ARGB(255, $FD, $B0, $7A);  cOr1    := ARGB(255, $F9, $7C, $2F);
  cLabel  := TC(RGBToColor($33, $41, $55), RGBToColor($CB, $D5, $E1));
  cTitle  := TC(RGBToColor($64, $74, $8B), RGBToColor($7C, $8B, $A1));

  bmp := TBitmap.Create;
  try
    bmp.PixelFormat := pf24bit;
    bmp.SetSize(W, H);
    if GdipCreateFromHDC(PtrUInt(bmp.Canvas.Handle), gr) <> 0 then exit;
    try
      GdipSetSmoothingMode(gr, 4);       // AntiAlias
      GdipSetPixelOffsetMode(gr, 2);     // HighQuality

      // Seitenhintergrund: heller Verlauf
      a.X := 0; a.Y := -1; b.X := 0; b.Y := H + 1;
      GdipCreateLineBrush(@a, @b, TCA(ARGB(255, $F3, $F6, $FA), ARGB(255, $0B, $12, $20)), TCA(ARGB(255, $E5, $EA, $F1), ARGB(255, $0F, $17, $2A)), 3, br);
      GdipFillRectangle(gr, br, 0, 0, W, H);
      GdipDeleteBrush(br);
      GdipCreatePen1(TCA(ARGB(255, $DD, $E3, $EA), ARGB(255, $1E, $29, $3B)), 1, 2, pen);   // Trennlinie zur Werkzeugleiste
      GdipDrawLine(gr, pen, 0, 0.5, W, 0.5);
      GdipDeletePen(pen);

      // Bereichskarten
      Card(0.62, 9.98);
      Card(10.37, 21.45);
      Card(21.84, 29.42);

      // Pfeile zuerst: ihre Ansaetze liegen dann unter Bussen und Bausteinen
      Arrow(AR_DB_RAM, cGreen0, cGreen1);
      Arrow(AR_RAM_DB, cGreen0, cGreen1);
      Arrow(AR_AB_RAM, cBlue0, cBlue1);
      if showCU then
      begin
        Arrow(AR_DB_INS, cGreen0, cGreen1);
        Arrow(AR_INS_PC, cBlue0, cBlue1);
        Arrow(AR_INS_MC, cOr0, cOr1);
        Arrow(AR_INS_AB, cBlue0, cBlue1);
        Arrow(AR_PC_AB, cBlue0, cBlue1);
      end;
      Arrow(AR_DB_ACC, cGreen0, cGreen1);
      Arrow(AR_ACC_DB, cGreen0, cGreen1);
      Arrow(AR_IN_AB, cBlue0, cBlue1);
      Arrow(AR_IN_DB, cGreen0, cGreen1);
      // "= 0 ?" -> Steuerwerk: kleiner Pfeil im gleichen Stil
      if showCU then aid := AR_ZERO else aid := AR_ZERO_S;
      Arrow(aid, TCA(ARGB(255, $B4, $C0, $CF), ARGB(255, $47, $55, $69)),
                     TCA(ARGB(255, $7C, $8B, $A1), ARGB(255, $94, $A3, $B8)));

      // Busse
      Bar(4.197, 19.201, 24.503, 1.599, cGreen0, cGreen1);                      // Data Bus
      Bar(4.349, 1.0, 16.818, 1.599, cBlue0, cBlue1);                           // Address Bus

      // Bausteine
      Block(2.386, 3.469, 7.178, 12.936);                                       // RAM
      Inner(2.394, 4.565, 7.152, 10.817);                                       // RAM innen
      if showCU then
      begin
        Block(12.935, 6.571, 2.708, 1.366);                                     // Instruction Register
        Block(18.603, 6.571, 1.849, 1.337);                                     // Program Counter
        Block(12.735, 10.959, 4.797, 7.728);                                    // Micro Code
        Inner(12.744, 12.288, 4.787, 5.296);
      end;
      Block(24.591, 8.113, 3.091, 3.925);                                       // Akkumulator

      // "= 0 ?"-Lampe
      p := RRect(PX(22.504), PY(8.79), PX(23.812) - PX(22.504), PY(9.824) - PY(8.79), MaxF(2, 6 * fs));
      DropShadow(p);
      FillP(p, TCA(ARGB(255, $64, $74, $8B), ARGB(255, $47, $55, $69)));
      GdipDeletePath(p);
    finally
      GdipDeleteGraphics(gr);
    end;

    // Beschriftungen (ClearType-Schrift)
    Txt('MEMORY', 1.0, 0.52, 10.5, cTitle, 'Segoe UI Semibold');
    Txt('CONTROL UNIT', 10.75, 0.52, 10.5, cTitle, 'Segoe UI Semibold');
    Txt('ARITHMETIC LOGIC UNIT', 22.22, 0.52, 10.5, cTitle, 'Segoe UI Semibold');
    Txt('Address Bus', 5.158, 1.8, 24, clWhite, 'Segoe UI Semibold');
    Txt('Data Bus', 5.158, 19.98, 24, clWhite, 'Segoe UI Semibold');
    Txt('RAM', 1.0, 3.824, 11, cLabel, 'Segoe UI Semibold');
    if showCU then Txt('Prg. Counter', 18.427, 8.41, 11, cLabel, 'Segoe UI Semibold');
    if showCU then Txt2('Instruction', 'Register', 14.012, 8.6475, 11, cLabel, 'Segoe UI Semibold');
    if showCU then Txt2('Micro', 'Code', 17.783, 13.6915, 11, cLabel, 'Segoe UI Semibold');
    TxtC('Accumulator', 24.591 + 3.091 / 2, 7.817, 11, cLabel, 'Segoe UI Semibold');
    Txt('= 0 ?', 22.717, 8.35, 11, cLabel, 'Segoe UI Semibold');

    im_stop.Picture.Assign(bmp);
  finally
    bmp.Free;
  end;
end;

// Einmalig beim Start: Originalaussehen merken, Gruppentitel und Regler
// anlegen und die Verbesserungen an den Tabellen setzen. Diese gelten in
// allen Designs (klassisch, hell, dunkel). Das Aussehen setzt ApplyColors.
procedure Tfrm_gmain.ApplyTheme;

  function MakeGroupTitle(gb: TGroupBox): TPanel;
  begin
    Result := TPanel.Create(Self);
    Result.Parent := gb.Parent;
    Result.BevelOuter := bvNone;
    Result.Caption := ' ' + gb.Caption + ' ';
    Result.Alignment := taLeftJustify;
    Result.Font.Name := 'Segoe UI Semibold';
    Result.Font.Height := -14;
    Result.Font.Quality := fqCleartype;
    Result.SetBounds(gb.Left + 6, gb.Top - 1, 8 * Length(gb.Caption) + 8, 18);
    Result.Visible := False;
    Result.BringToFront;
  end;

  // Klassische Ueberschrift: Originalschrift, deckend auf der Rahmenlinie
  function MakeClassicTitle(gb: TGroupBox): TPanel;
  var
    tw, th: integer;
  begin
    Result := TPanel.Create(Self);
    Result.Parent := gb.Parent;
    Result.BevelOuter := bvNone;
    Result.ParentBackground := False;
    Result.Caption := gb.Caption;
    Result.Alignment := taCenter;
    Result.Font.Assign(gb.Font);
    // auf dem Feld selbst messen (gleiche Skalierung wie beim Zeichnen)
    Result.HandleNeeded;
    Result.Canvas.Font := Result.Font;
    tw := Result.Canvas.TextWidth(gb.Caption);
    th := Result.Canvas.TextHeight(gb.Caption);
    Result.SetBounds(gb.Left + 8, gb.Top + 1, tw + 4, th);
    Result.Visible := False;
    Result.BringToFront;
  end;

begin
  SaveLook;                      // Originalwerte fuer das klassische Design
  FTextCtrls := TList.Create;

  // Ueberschriften der Gruppenrahmen im modernen Design
  FGbMacroLbl := MakeGroupTitle(gb_macrocode);
  FGbMicroLbl := MakeGroupTitle(gb_microcode);
  FGbMacroLblC := MakeClassicTitle(gb_macrocode);
  FGbMicroLblC := MakeClassicTitle(gb_microcode);

  // keine Mehrfachauswahl per Maus ziehen, kein Editieren direkt in der Tabelle
  sg_RAM.Options := sg_RAM.Options - [goRangeSelect, goEditing, goDrawFocusSelected];
  // Eingabefenster erst beim Loslassen der Maus oeffnen, sonst bleibt die Tabelle
  // im 'Maus gedrueckt'-Zustand und waehlt beim Bewegen weiter Zellen aus
  sg_RAM.OnMouseDown := nil;
  sg_RAM.OnMouseUp := @sg_RAMMouseDown;
  sg_RAM.OnSelection := @GridSelectionRepaint;
  sg_RAM.OnTopLeftChanged := @GridTopLeftRepaint;
  // Mausrad im Mikroprogramm-Speicher wie im RAM: Ansicht scrollen statt Zeile wechseln
  sg_MPM.OnMouseWheelDown := @sg_RAMMouseWheelDown;
  sg_MPM.OnMouseWheelUp := @sg_RAMMouseWheelUp;
  sg_RAM.OnMouseWheel := @GridMouseWheelSlow;
  sg_MPM.OnMouseWheel := @GridMouseWheelSlow;

  // Geschwindigkeit: im modernen Design Schieberegler statt alter Bildlaufleiste
  FSpeedBar := TTrackBar.Create(Self);
  FSpeedBar.Parent := sb_speed.Parent;
  FSpeedBar.SetBounds(sb_speed.Left, sb_speed.Top, sb_speed.Width, sb_speed.Height);
  FSpeedBar.Min := sb_speed.Min;
  FSpeedBar.Max := sb_speed.Max;
  FSpeedBar.Position := sb_speed.Position;
  FSpeedBar.Frequency := 1;
  FSpeedBar.TickStyle := tsAuto;
  FSpeedBar.Hint := 'Geschwindigkeit';
  FSpeedBar.ShowHint := True;
  FSpeedBar.OnChange := @SpeedBarChange;
  FSpeedBar.Visible := False;

  CreatePills(Self);
  ApplyColors;
end;

// Originalaussehen aller Elemente merken (Stand aus dem Formular = klassisch)
procedure Tfrm_gmain.SaveLook;

  procedure Add(c: TControl);
  var
    n: integer;
  begin
    n := Length(FLook);
    SetLength(FLook, n + 1);
    FLook[n].Ctrl := c;
    FLook[n].ParentColor := TControlHack(c).ParentColor;
    FLook[n].ParentFont := TControlHack(c).ParentFont;
    FLook[n].Color := TControlHack(c).Color;
    FLook[n].FontColor := TControlHack(c).Font.Color;
    FLook[n].FontName := TControlHack(c).Font.Name;
    FLook[n].FontQuality := TControlHack(c).Font.Quality;
    FLook[n].BrushColor := clNone;
    FLook[n].PenColor := clNone;
    if c is TShape then
    begin
      FLook[n].BrushColor := TShape(c).Brush.Color;
      FLook[n].PenColor := TShape(c).Pen.Color;
    end;
  end;

  procedure Walk(p: TWinControl);
  var
    k: integer;
  begin
    for k := 0 to p.ControlCount - 1 do
    begin
      Add(p.Controls[k]);
      if p.Controls[k] is TWinControl then
        Walk(TWinControl(p.Controls[k]));
    end;
  end;

  procedure SaveGrid(i: integer; g: TStringGrid);
  begin
    FGridLook[i].Grid := g;
    FGridLook[i].Flat := g.Flat;
    FGridLook[i].FocusRect := g.FocusRectVisible;
    FGridLook[i].TitleStyle := g.TitleStyle;
    FGridLook[i].TitleFontName := g.TitleFont.Name;
    FGridLook[i].TitleFontColor := g.TitleFont.Color;
    FGridLook[i].FixedColor := g.FixedColor;
    FGridLook[i].LineColor := g.GridLineColor;
  end;

begin
  SetLength(FLook, 0);
  Add(Self);
  Walk(Self);
  SaveGrid(0, sg_RAM);
  SaveGrid(1, sg_DRAM);
  SaveGrid(2, sg_MPM);
  FOrigBar := Panel1.BevelOuter;
  FOrigHide := pn_hide_ctrl.BevelOuter;
  FOrigMacroCap := gb_macrocode.Caption;
  FOrigMicroCap := gb_microcode.Caption;
  FOrigBtn2Hint := BitBtn2.Hint;
  FOrigBtn2ShowHint := BitBtn2.ShowHint;
end;

// Gemerktes Originalaussehen wiederherstellen (Eltern vor Kindern)
procedure Tfrm_gmain.RestoreLook;
var
  i: integer;
  c: TControlHack;
  g: TStringGrid;
begin
  for i := 0 to High(FLook) do
  begin
    c := TControlHack(FLook[i].Ctrl);
    if FLook[i].ParentFont then
      c.ParentFont := True
    else
    begin
      c.Font.Name := FLook[i].FontName;
      c.Font.Color := FLook[i].FontColor;
      c.Font.Quality := FLook[i].FontQuality;
    end;
    if FLook[i].ParentColor then
      c.ParentColor := True
    else
      c.Color := FLook[i].Color;
    // "= 0 ?"-Lampe und Makro-Anzeige wechseln ihre Farbe im Betrieb: nicht anfassen
    if (FLook[i].Ctrl is TShape) and (FLook[i].Ctrl <> sh_iszero) and (FLook[i].Ctrl <> sh_makro) then
    begin
      TShape(FLook[i].Ctrl).Brush.Color := FLook[i].BrushColor;
      TShape(FLook[i].Ctrl).Pen.Color := FLook[i].PenColor;
    end;
  end;
  for i := 0 to 2 do
  begin
    g := FGridLook[i].Grid;
    g.Flat := FGridLook[i].Flat;
    g.FocusRectVisible := FGridLook[i].FocusRect;
    g.TitleStyle := FGridLook[i].TitleStyle;
    g.TitleFont.Name := FGridLook[i].TitleFontName;
    g.TitleFont.Color := FGridLook[i].TitleFontColor;
    g.FixedColor := FGridLook[i].FixedColor;
    g.GridLineColor := FGridLook[i].LineColor;
  end;
end;

// Schriften, Formen und Werkzeugleiste im modernen Design
// (ausgehend vom Originalaussehen, die Farben setzt danach ApplyColors)
procedure Tfrm_gmain.ApplyModernLook;

  procedure Walk(p: TWinControl);
  var
    k: integer;
    c: TControl;
    f: TFont;
  begin
    for k := 0 to p.ControlCount - 1 do
    begin
      c := p.Controls[k];
      f := TControlHack(c).Font;
      if (f.Name = 'Lucida Console') or (f.Name = 'Sans') then
        f.Name := 'Consolas';
      if (f.Color = clBlack) and not ((c is TButton) or (c is TBitBtn) or (c is TCustomGrid)) then
        FTextCtrls.Add(c);            // bekommt die Textfarbe des Designs
      f.Quality := fqCleartype;
      if c is TShape then
        with TShape(c) do
        begin
          if Brush.Color = 39168 then Brush.Color := RGBToColor($16, $A3, $4A)
          else if Brush.Color = clBlue then Brush.Color := RGBToColor($25, $63, $EB)
          else if Brush.Color = clRed then Brush.Color := RGBToColor($DC, $26, $26);
          if (c <> sh_iszero) and (c <> sh_makro) then Pen.Color := Brush.Color;
        end;
      if c is TWinControl then
        Walk(TWinControl(c));
    end;
  end;

  procedure StyleGrid(g: TStringGrid);
  begin
    g.Flat := True;
    g.TitleStyle := tsStandard;
    g.FocusRectVisible := False;
    g.TitleFont.Name := 'Segoe UI Semibold';
  end;

begin
  FTextCtrls.Clear;
  Font.Name := 'Consolas';
  Font.Color := clBlack;
  Walk(Self);
  FTextCtrls.Remove(lb_AB);       // Werte auf den Bussen behalten ihre Farbe
  FTextCtrls.Remove(lb_DB);

  // Werkzeugleiste
  Panel1.BevelOuter := bvNone;
  gb_macrocode.Font.Name := 'Segoe UI Semibold';
  gb_microcode.Font.Name := 'Segoe UI Semibold';
  gb_macrocode.Caption := '';     // Titel stehen in eigenen Panels
  gb_microcode.Caption := '';
  FGbMacroLbl.Visible := gb_macrocode.Visible;
  FGbMicroLbl.Visible := gb_microcode.Visible;
  FGbMacroLblC.Visible := False;
  FGbMicroLblC.Visible := False;
  // Ctrl-Button: Icon mittig, Kontrollkaestchen ausgeblendet (Zustand sieht man am Steuerwerk)
  CheckBox1.Visible := False;
  BitBtn2.Caption := '';
  BitBtn2.Hint := 'Steuerwerk (Ctrl) ein-/ausblenden';
  BitBtn2.ShowHint := True;

  // Platzhalter fuer das ausgeblendete Steuerwerk
  pn_hide_ctrl.BevelOuter := bvNone;
  pn_hide_ctrl.Font.Name := 'Segoe UI Light';

  // Werte auf den Bussen
  lb_AB.Font.Color := RGBToColor($0F, $2A, $4A);
  lb_DB.Font.Color := RGBToColor($06, $4E, $3B);

  StyleGrid(sg_RAM);
  StyleGrid(sg_DRAM);
  StyleGrid(sg_MPM);

  // Geschwindigkeit: Schieberegler statt Bildlaufleiste
  FSpeedBar.Position := sb_speed.Position;
  FSpeedBar.Visible := True;
  sb_speed.Visible := False;
end;

// Gewaehltes Design anwenden: klassisch oder modern (hell / dunkel)
procedure Tfrm_gmain.ApplyColors;
var
  i: integer;
  cText: TColor;
  resname: string;
  png: TPortableNetworkGraphic;
  rs: TResourceStream;

  procedure Grid(g: TStringGrid);
  begin
    g.Color := TC(clWhite, RGBToColor($17, $21, $33));
    g.FixedColor := TC(RGBToColor($F1, $F5, $F9), RGBToColor($1E, $29, $3B));
    g.GridLineColor := TC(RGBToColor($E2, $E8, $F0), RGBToColor($2A, $36, $48));
    g.TitleFont.Color := TC(RGBToColor($47, $55, $69), RGBToColor($94, $A3, $B8));
    g.Font.Color := cText;
    g.Invalidate;
  end;

  procedure EditBox(e: TWinControl);
  begin
    e.Color := TC(clWindow, RGBToColor($0F, $17, $2A));
    TControlHack(e).Font.Color := cText;
  end;

begin
  ClassicOn := FClassic;
  DarkModeOn := FDark and not FClassic;
  RestoreLook;

  if FClassic then
  begin
    // Klassisch: alles wie im Original (Metall, Windows-Standard-Elemente)
    Panel1.BevelOuter := FOrigBar;
    pn_hide_ctrl.BevelOuter := FOrigHide;
    gb_macrocode.Caption := FOrigMacroCap;
    gb_microcode.Caption := FOrigMicroCap;
    // Ueberschrift als eigenes Feld mit deckendem Hintergrund: bei aktiven
    // Windows-Themes zeichnet LCL den Rahmentext durchsichtig, die Linie liefe durch
    gb_macrocode.Caption := '';
    gb_microcode.Caption := '';
    FGbMacroLbl.Visible := False;
    FGbMicroLbl.Visible := False;
    FGbMacroLblC.Visible := gb_macrocode.Visible;
    FGbMicroLblC.Visible := gb_microcode.Visible;
    // Schrift wie der Gruppenrahmen im Original (das moderne Design aendert sie)
    FGbMacroLblC.Font.Assign(gb_macrocode.Font);
    FGbMicroLblC.Font.Assign(gb_microcode.Font);
    FGbMacroLblC.Color := gb_macrocode.Color;
    FGbMicroLblC.Color := gb_microcode.Color;
    FGbMacroLblC.BringToFront;
    FGbMicroLblC.BringToFront;
    CheckBox1.Visible := True;
    BitBtn2.Caption := '';       // Leertext wuerde das Bild verschieben
    BitBtn2.Hint := FOrigBtn2Hint;
    BitBtn2.ShowHint := FOrigBtn2ShowHint;
    sb_speed.Visible := True;
    FSpeedBar.Visible := False;
    sg_RAM.Invalidate;
    sg_DRAM.Invalidate;
    sg_MPM.Invalidate;
  end
  else
  begin
    ApplyModernLook;
    cText := TC(RGBToColor($1F, $29, $37), RGBToColor($E2, $E8, $F0));

    Color := TC(RGBToColor($EC, $F0, $F5), RGBToColor($0F, $17, $2A));
    Font.Color := cText;
    for i := 0 to FTextCtrls.Count - 1 do
      TControlHack(TControl(FTextCtrls[i])).Font.Color := cText;

    // Werkzeugleiste
    Panel1.Color := TC(clWhite, RGBToColor($17, $21, $33));
    gb_macrocode.Font.Color := TC(RGBToColor($47, $55, $69), RGBToColor($94, $A3, $B8));
    gb_microcode.Font.Color := TC(RGBToColor($47, $55, $69), RGBToColor($94, $A3, $B8));
    FGbMacroLbl.Color := Panel1.Color;
    FGbMicroLbl.Color := Panel1.Color;
    FGbMacroLbl.Font.Color := gb_macrocode.Font.Color;
    FGbMicroLbl.Font.Color := gb_microcode.Font.Color;
    Shape1.Brush.Color := TC(RGBToColor($F1, $F5, $F9), RGBToColor($1E, $29, $3B));
    Shape1.Pen.Color := TC(RGBToColor($E2, $E8, $F0), RGBToColor($33, $41, $55));

    // Platzhalter fuer das ausgeblendete Steuerwerk
    pn_hide_ctrl.Color := TC(clWhite, RGBToColor($17, $21, $33));
    pn_hide_ctrl.Font.Color := TC(RGBToColor($CB, $D5, $E1), RGBToColor($33, $41, $55));

    // Befehlsregister
    lb_INS_OP.Font.Color := TC(RGBToColor($DC, $26, $26), RGBToColor($F8, $71, $71));
    lb_INS_AD.Font.Color := TC(RGBToColor($25, $63, $EB), RGBToColor($60, $A5, $FA));

    Grid(sg_RAM);
    Grid(sg_DRAM);
    Grid(sg_MPM);
    EditBox(ed_AB);
    EditBox(ed_DB);
    EditBox(ed_Name);
    EditBox(se_address);
  end;

  // Ctrl-Icon: klassisch weiter rechts (Platz fuer das Kontrollkaestchen),
  // dunkel mit heller Schrift
  if FLayoutReady then
    for i := 0 to High(FLayout) do
      if (FLayout[i].Ctrl = BitBtn2) and (FLayout[i].Glyph <> nil) then
      begin
        resname := 'HD_BITBTN2';
        if FClassic then resname := resname + '_CLASSIC'
        else if FDark then resname := resname + '_DARK';
        png := TPortableNetworkGraphic.Create;
        try
          rs := TResourceStream.Create(HInstance, resname, PChar(10));
          try
            png.LoadFromStream(rs);
          finally
            rs.Free;
          end;
          FLayout[i].HiRes.Free;
          FLayout[i].HiRes := png;
          FLayout[i].GW := 0;      // Icon beim naechsten Skalieren neu erzeugen
          FLayout[i].GH := 0;
        except
          png.Free;
        end;
      end;

  ThemeNative(Self);
  // Theme-Wechsel kann Fenster neu erzeugen und dabei die Stapelfolge aendern:
  // Abdeckung des Steuerwerks wieder ueber die Mikrocode-Tabelle legen
  pn_hide_ctrl.BringToFront;
  pb_stopp.BringToFront;
  pn_splash.BringToFront;
  FBgW := 0;
  if FLayoutReady then ApplyScale else RenderBackground;
  Invalidate;
end;

// Design umschalten und speichern (Optionen oder F2)
procedure Tfrm_gmain.SetDesign(AClassic, ADark: boolean);
var
  ini: TIniFile;
begin
  if (AClassic = FClassic) and (ADark = FDark) then exit;
  FClassic := AClassic;
  FDark := ADark;
  ApplyColors;
  try
    ForceDirectories(ExtractFilePath(ThemeIniName));
    ini := TIniFile.Create(ThemeIniName);
    try
      ini.WriteBool('Design', 'Dark', FDark);
      ini.WriteBool('Design', 'Classic', FClassic);
    finally
      ini.Free;
    end;
  except
  end;
end;

// F2: hell/dunkel umschalten (nur im modernen Design)
procedure Tfrm_gmain.ThemeBtnClick(Sender: TObject);
begin
  if FClassic then exit;
  SetDesign(False, not FDark);
end;

procedure Tfrm_gmain.SpeedBarChange(Sender: TObject);
begin
  sb_speed.Position := FSpeedBar.Position;
  sb_speedChange(sb_speed);
end;
// =============================================================
// Lizenzhinweise (GPL v3, Abschnitt 5d)

procedure Tfrm_gmain.GridSelectionRepaint(Sender: TObject; aCol, aRow: Integer);
begin
  if Sender is TStringGrid then TStringGrid(Sender).Invalidate;
end;

procedure Tfrm_gmain.GridTopLeftRepaint(Sender: TObject);
begin
  if Sender is TStringGrid then TStringGrid(Sender).Invalidate;
end;

procedure Tfrm_gmain.ShowLegalInfo;
begin
  ThemedMessage('Johnny 1.01 - responsive version'#13#10#13#10 +
    'Original program: Copyright (C) 2009-2014 Peter Dauscher'#13#10 +
    'Modified in November 2026:'#13#10'responsive layout, vector background, high-DPI support,'#13#10'new icons, modern design.'#13#10#13#10 +
    'This program is free software: you can redistribute it and/or modify '#13#10 +
    'it under the terms of the GNU General Public License version 3 as '#13#10 +
    'published by the Free Software Foundation.'#13#10#13#10 +
    'This program is distributed in the hope that it will be useful, '#13#10 +
    'but WITHOUT ANY WARRANTY; without even the implied warranty of '#13#10 +
    'MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.'#13#10#13#10 +
    'License text: LICENSE.txt in the source code or'#13#10 +
    'https://www.gnu.org/licenses/gpl-3.0.html');
end;

procedure Tfrm_gmain.FormKeyDownInfo(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = $71 then   // F2: hell/dunkel umschalten
  begin
    Key := 0;
    ThemeBtnClick(nil);
    exit;
  end;
  if Key = $70 then   // F1
  begin
    Key := 0;
    ShowLegalInfo;
  end;
end;

procedure Tfrm_gmain.DeferredScale(Data: PtrInt);
begin
  FBgW := 0;
  ApplyScale;
end;

procedure Tfrm_gmain.FormResizeScale(Sender: TObject);
begin
  ApplyScale;
end;

procedure Tfrm_gmain.pb_LOAD_MPCClick(Sender: TObject);
begin

end;

procedure Tfrm_gmain.pb_LOAD_RAMClick(Sender: TObject);
begin

end;



procedure Tfrm_gmain.pbResetClick(Sender: TObject);
begin

end;

procedure Tfrm_gmain.BlinkShape(the_shape:TShape);
begin
  tm_stop:=false;
  tm_blink.Enabled:=true;
  the_shape.visible:=true;
  repeat
    Application.ProcessMessages;
    until tm_stop;
  the_shape.visible:=false;
end;


// ---- Pfad-Animation: die dunkle Einfaerbung wandert von der Quelle zum Ziel ----
// Gefaerbt wird die echte Pfeilform aus RenderBackground (inkl. Biegung und
// Spitze). Vorne laeuft eine weiche Uebergangszone, die in den Pfeil auslaeuft.
const
  PATH_SWEEP_MS = 480;   // so lange wandert die Einfaerbung von der Quelle zum Ziel
  PATH_HOLD_MS  = 180;   // danach bleibt der ganz eingefaerbte Pfeil kurz stehen
  PATH_FADE     = 0.40;  // Laenge der Uebergangszone (Anteil der Pfadlaenge)
  PIXFMT_32ARGB = $0026200A;

var
  PathProgress : double = 0;
  PB_Box  : TPaintBox = nil;
  PB_W, PB_H : integer;
  PB_Cov  : array of Byte;      // Deckung der Pfeilform je Pixel (0..255)
  PB_S    : array of Single;    // Weg ab der Quelle je Pixel (in Pixeln)
  PB_Buf  : array of Cardinal;  // ARGB-Puffer fuer ein Bild der Animation
  PB_Len  : double;             // Gesamtlaenge des Weges
  PB_RGB  : Cardinal;           // Farbe der Einfaerbung ($00RRGGBB)

function GdipCreateBitmapFromScan0(w, h, stride, format: Integer; scan0: Pointer; out bitmap: Pointer): Integer; stdcall; external GDIP;
function GdipGetImageGraphicsContext(image: Pointer; out graphics: Pointer): Integer; stdcall; external GDIP;
function GdipDrawImageRectI(graphics, image: Pointer; x, y, w, h: Integer): Integer; stdcall; external GDIP;
function GdipDisposeImage(image: Pointer): Integer; stdcall; external GDIP;

procedure Tfrm_gmain.PathShapePaint(Sender: TObject);
var i: integer;
    fade, front, f, s: double;
    a: integer;
    gr, img: Pointer;
begin
  if (PB_W <= 0) or (PB_H <= 0) then exit;
  fade := PB_Len * PATH_FADE;
  if fade < 20 then fade := 20;
  // Spitze laeuft bis ueber das Ziel hinaus, damit am Ende alles dunkel ist
  front := PathProgress * (PB_Len + fade);
  for i := 0 to PB_W * PB_H - 1 do
  begin
    a := PB_Cov[i];
    if a = 0 then begin PB_Buf[i] := 0; continue; end;
    s := PB_S[i];
    if s <= front - fade then f := 1
    else if s >= front then f := 0
    else f := (front - s) / fade;
    PB_Buf[i] := (Cardinal(Round(a * f)) shl 24) or PB_RGB;
  end;
  if GdipCreateFromHDC(PtrUInt(PB_Box.Canvas.Handle), gr) <> 0 then exit;
  if GdipCreateBitmapFromScan0(PB_W, PB_H, PB_W * 4, PIXFMT_32ARGB, @PB_Buf[0], img) = 0 then
  begin
    GdipDrawImageRectI(gr, img, 0, 0, PB_W, PB_H);
    GdipDisposeImage(img);
  end;
  GdipDeleteGraphics(gr);
end;

procedure Tfrm_gmain.AnimatePath(the_shape:TShape; dir:integer);
const
  K = 1123.0 / 29.7;          // Pixel pro cm (wie in RenderBackground)
var
  sx, sy: double;
  polys: array of TPtArr;
  ag: TArrowGeo;
  aid: integer;
  kind: integer;              // 0 = gerade, 1 = erst hoch, dann nach rechts
  sdir: integer;              // bei kind 0: 0 hoch, 1 runter, 2 rechts
  y0, x0, xr, yb, arc: double;
  bx, by, ex, ey, i, j, n: integer;
  px, py, s, th: double;
  img, g, p, br: Pointer;
  t0, el: QWord;
  x: double;
  oldDB: boolean;
  c: longint;

  function PX_(cm: double): double; begin Result := cm * K * sx; end;
  function PY_(cm: double): double; begin Result := cm * K * sy; end;

  procedure AddPoly(xx, yy, w, h: double; const u: array of double; mv: boolean);
  var k, m: integer; vv: double;
  begin
    m := Length(u) div 2;
    SetLength(polys, Length(polys) + 1);
    SetLength(polys[High(polys)], m);
    for k := 0 to m - 1 do
    begin
      vv := u[2 * k + 1];
      if mv then vv := 21600 - vv;
      polys[High(polys)][k].X := PX_(xx + w * u[2 * k] / 21600);
      polys[High(polys)][k].Y := PY_(yy + h * vv / 21600);
    end;
  end;

  procedure AddDown(xx, yy, w, h, a0, a1: double; mv: boolean);
  begin
    AddPoly(xx, yy, w, h, [a1, 0, 21600 - a1, 0, 21600 - a1, a0, 21600, a0,
                           10800, 21600, 0, a0, a1, a0], mv);
  end;

  procedure AddRight(xx, yy, w, h, a0, a1: double);
  begin
    AddPoly(xx, yy, w, h, [0, a1, a0, a1, a0, 0, 21600, 10800,
                           a0, 21600, a0, 21600 - a1, 0, 21600 - a1], false);
  end;

  procedure AddBar(xx, yy, w, h: double);
  begin
    AddPoly(xx, yy, w, h, [0, 0, 21600, 0, 21600, 21600, 0, 21600], false);
  end;

  // senkrechter Balken vom Datenbus hoch, oben Pfeil nach rechts
  procedure UpRight(bxx, byy, bw, bh, axx, ayy, aw, ah, a0, a1: double);
  begin
    AddBar(bxx, byy, bw, bh);
    AddRight(axx, ayy, aw, ah, a0, a1);
    kind := 1;
    y0 := PY_(byy + bh);                          // Start am unteren Ende (liegt ueber dem Bus)
    xr := PX_(bxx + bw);                          // innere Ecke: rechte Balkenkante ...
    yb := PY_(ayy + ah * (21600 - a1) / 21600);   // ... und Unterkante des Pfeilschafts
    arc := (Pi / 2) * (PX_(bxx + bw) - PX_(bxx)) / 2;
  end;

begin
  sx := im_stop.Width / 1123.0;
  sy := im_stop.Height / 794.0;
  SetLength(polys, 0);
  kind := 0; sdir := 0;
  y0 := 0; x0 := 0; xr := 0; yb := 0; arc := 0;

  if not FClassic then
  begin
    // modernes Design: dieselben Formen wie im Hintergrund
    aid := -1;
    if the_shape = nil then
    begin
      if dir = 1 then aid := AR_IN_AB else aid := AR_IN_DB;
    end
    else if the_shape = sh_RAM_FDB then aid := AR_DB_RAM
    else if the_shape = sh_RAM_TDB then aid := AR_RAM_DB
    else if the_shape = sh_INS_FDB then aid := AR_DB_INS
    else if the_shape = sh_INS_TAB then aid := AR_INS_AB
    else if the_shape = sh_PC_TAB then aid := AR_PC_AB
    else if the_shape = sh_PC_FCO then aid := AR_INS_PC
    else if the_shape = sh_MPC_FCO then aid := AR_INS_MC
    else if the_shape = sh_ACC_PM then aid := AR_DB_ACC
    else if the_shape = sh_ACC_TDB then aid := AR_ACC_DB;
    if aid >= 0 then
    begin
      ag := ArrowGeo(aid, sx, sy, false);
      SetLength(polys, 1);
      polys[0] := ag.Pts;
      kind := ag.Kind;
      y0 := ag.Y0; x0 := ag.X0; xr := ag.XR; yb := ag.YB; arc := ag.Arc;
      case ag.Dir of
        0: sdir := 0;
        1: sdir := 1;
      else sdir := 2;
      end;
    end;
  end
  else
  if the_shape = nil then
  begin
    // Benutzereingabe: Balken + Pfeilspitze vom Eingabefeld in den Bus
    if dir = 1 then
    begin
      AddBar(1.0, 1.0, 2.6, 1.599);
      AddPoly(3.495, 0.76, 4.577 - 3.495, 2.826 - 0.76, [0, 0, 21600, 10800, 0, 21600], false);
    end
    else
    begin
      AddBar(1.001, 19.2, 2.6, 1.599);
      AddPoly(3.496, 18.96, 4.578 - 3.496, 21.026 - 18.96, [0, 0, 21600, 10800, 0, 21600], false);
    end;
    sdir := 2; x0 := PX_(1.0);
  end
  else if the_shape = sh_RAM_FDB then
    begin AddDown(4.036, 16.449, 1.876, 2.978, 14855.38, 5155.46, true); sdir := 0; y0 := PY_(16.449 + 2.978); end
  else if the_shape = sh_RAM_TDB then
    begin AddDown(5.964, 16.434, 1.876, 2.868, 14554.18, 5638.79, false); sdir := 1; y0 := PY_(16.434); end
  else if the_shape = sh_INS_FDB then
    UpRight(10.803, 7.385, 0.978, 12.077, 10.803, 6.397, 2.104, 1.774, 16200, 5400)
  else if the_shape = sh_INS_TAB then
    begin AddDown(14.166, 2.56, 1.494, 3.925, 16200, 5400, true); sdir := 0; y0 := PY_(6.571); end
  else if the_shape = sh_PC_TAB then
    begin AddDown(18.764, 2.56, 1.493, 3.925, 16200, 5400, true); sdir := 0; y0 := PY_(6.571); end
  else if the_shape = sh_PC_FCO then
    begin AddRight(15.788, 6.455, 2.733, 1.658, 14481.64, 6054.25); sdir := 2; x0 := PX_(15.788); end
  else if the_shape = sh_MPC_FCO then
    begin AddDown(13.02, 7.996, 1.024, 2.878, 18246.34, 5710.83, false); sdir := 1; y0 := PY_(7.996); end
  else if the_shape = sh_ACC_PM then
    UpRight(22.627, 11.07, 0.977, 8.93, 22.627, 10.335, 1.95, 1.89, 16200, 5400)
  else if the_shape = sh_ACC_TDB then
    begin AddDown(25.267, 12.096, 1.89, 7.337, 18656.42, 5208.67, false); sdir := 1; y0 := PY_(12.096); end;

  if (Length(polys) = 0) or (not FGdipOK) then
  begin
    if the_shape <> nil then BlinkShape(the_shape);   // unbekannter Pfad: wie frueher blinken
    exit;
  end;

  tm_stop := false;

  // Begrenzungsrechteck aller Teilflaechen (Pixel relativ zu im_stop)
  bx := MaxInt; by := MaxInt; ex := -MaxInt; ey := -MaxInt;
  for i := 0 to High(polys) do
    for j := 0 to High(polys[i]) do
    begin
      bx := Min(bx, Floor(polys[i][j].X) - 1);
      by := Min(by, Floor(polys[i][j].Y) - 1);
      ex := Max(ex, Ceil(polys[i][j].X) + 1);
      ey := Max(ey, Ceil(polys[i][j].Y) + 1);
    end;
  bx := Max(bx, 0); by := Max(by, 0);
  ex := Min(ex, im_stop.Width); ey := Min(ey, im_stop.Height);
  PB_W := ex - bx; PB_H := ey - by;
  if (PB_W <= 0) or (PB_H <= 0) then begin tm_stop := true; exit; end;
  n := PB_W * PB_H;
  SetLength(PB_Cov, n); SetLength(PB_S, n); SetLength(PB_Buf, n);

  // Pfeilform einmal geglaettet in eine Maske zeichnen
  FillChar(PB_Buf[0], n * 4, 0);
  if GdipCreateBitmapFromScan0(PB_W, PB_H, PB_W * 4, PIXFMT_32ARGB, @PB_Buf[0], img) = 0 then
  begin
    GdipGetImageGraphicsContext(img, g);
    GdipSetSmoothingMode(g, 4);
    GdipTranslateWorldTransform(g, -bx, -by, 0);
    GdipCreateSolidFill($FFFFFFFF, br);
    for i := 0 to High(polys) do
    begin
      GdipCreatePath(0, p);
      GdipAddPathPolygon(p, @polys[i][0], Length(polys[i]));
      GdipFillPath(g, br, p);
      GdipDeletePath(p);
    end;
    GdipDeleteBrush(br);
    GdipDeleteGraphics(g);
    GdipDisposeImage(img);
  end;

  // je Pixel: Deckung und Weg ab der Quelle
  PB_Len := 1;
  for j := 0 to PB_H - 1 do
    for i := 0 to PB_W - 1 do
    begin
      n := j * PB_W + i;
      PB_Cov[n] := PB_Buf[n] shr 24;
      px := bx + i + 0.5;
      py := by + j + 0.5;
      if kind = 0 then
        case sdir of
          0: s := y0 - py;
          1: s := py - y0;
        else s := px - x0;
        end
      else
      begin
        if py >= yb then
          s := y0 - py                                  // senkrechter Teil
        else if px >= xr then
          s := (y0 - yb) + arc + (px - xr)              // waagrechter Teil
        else
        begin                                           // Ecke: um die innere Ecke herum
          th := ArcTan2(yb - py, xr - px);
          if th < 0 then th := 0;
          if th > Pi / 2 then th := Pi / 2;
          s := (y0 - yb) + th / (Pi / 2) * arc;
        end;
      end;
      if s < 0 then s := 0;
      PB_S[n] := s;
      if (PB_Cov[n] > 0) and (s > PB_Len) then PB_Len := s;
    end;

  if the_shape <> nil then c := ColorToRGB(the_shape.Brush.Color)
  else if dir = 1 then c := ColorToRGB(sh_PC_TAB.Brush.Color)
  else c := ColorToRGB(sh_RAM_FDB.Brush.Color);
  PB_RGB := (Cardinal(Red(c)) shl 16) or (Cardinal(Green(c)) shl 8) or Cardinal(Blue(c));

  // Zeichenflaeche direkt ueber dem Hintergrundbild (unter Beschriftungen/Knoepfen)
  if PB_Box = nil then
  begin
    PB_Box := TPaintBox.Create(Self);
    PB_Box.Parent := im_stop.Parent;
    PB_Box.OnPaint := @PathShapePaint;
  end;
  PB_Box.Visible := false;
  PB_Box.SetBounds(im_stop.Left + bx, im_stop.Top + by, PB_W, PB_H);
  im_stop.Parent.SetControlIndex(PB_Box, im_stop.Parent.GetControlIndex(im_stop) + 1);
  oldDB := im_stop.Parent.DoubleBuffered;
  im_stop.Parent.DoubleBuffered := true;   // kein Flackern beim Neuzeichnen
  PathProgress := 0;
  PB_Box.Visible := true;

  t0 := GetTickCount64;
  repeat
    el := GetTickCount64 - t0;
    if el >= PATH_SWEEP_MS then x := 1 else x := el / PATH_SWEEP_MS;
    PathProgress := x * x * (3 - 2 * x);   // weich anfahren und abbremsen
    PB_Box.Invalidate;
    Application.ProcessMessages;
    Sleep(10);
  until el >= PATH_SWEEP_MS + PATH_HOLD_MS;

  PB_Box.Visible := false;
  im_stop.Parent.DoubleBuffered := oldDB;
  tm_stop := true;
end;


procedure Tfrm_gmain.Button2Click(Sender: TObject);
begin
 BlinkShape(sh_INS_FDB);

end;

procedure Tfrm_gmain.CheckBox1Change(Sender: TObject);
begin
    pn_hide_ctrl.Visible:=not(checkbox1.checked); FBgW := 0; RenderBackground;
end;

procedure Tfrm_gmain.pb_NewClick(Sender: TObject);
begin
  RAM_Reset;
  visualize;
end;

procedure Tfrm_gmain.pb_saveramClick(Sender: TObject);
begin
    tm_run.Enabled:=false;
    if bonsai_mode
    then begin
         if sd_saverambonsai.Execute
         then begin
                   SAVE_RAM(sd_saverambonsai.filename);
              end;
         end
    else begin
         if sd_saveram.Execute
         then begin
              SAVE_RAM(sd_saveram.filename);
              end
         end;
end;





procedure Tfrm_gmain.bb_LoadRAMClick(Sender: TObject);
var old_bonsai_mode : boolean;
begin
  old_bonsai_mode:=bonsai_mode;
  tm_run.Enabled:=false;
  if bonsai_mode
  then od_openram.FilterIndex:=2
  else od_openram.FilterIndex:=1;


  if od_openram.Execute then
     begin
     if ExtractFileExt(od_openram.filename)='.ram'
        then begin
             bonsai_mode:=false;
             LOAD_RAM(od_openram.filename);
             end;
     if ExtractFileExt(od_openram.filename)='.bij'
        then begin
             bonsai_mode:=true;
             LOAD_RAM(od_openram.filename);
             end;
     if ExtractFileExt(od_openram.filename)='.bma'
        then begin
             bonsai_mode:=true;
             LOAD_RAM_BONSAI(od_openram.filename);
             end;


     if old_bonsai_mode<>bonsai_mode
        then ChangeMode(Sender);



     visualize;
     end;
  visualize;
end;

procedure Tfrm_gmain.bb_MakroClick(Sender: TObject);
var i : integer;
begin
    tm_run.Enabled:=false;
  if macro_enabled
  then begin
       macro_enabled:=false;
       sh_makro.visible:=false;
       end
  else begin
       macro_enabled:=true;
       sh_makro.visible:=true;
       // Lösche den aktuellen Makrobefehl
       macro_index:=se_address.value;
       for i:=se_address.value to se_address.value+9 do
          begin
          MPM[i]:=0;
          end;
       ed_name.Text:=Upcase(ed_name.Text);
       MC_Names[macro_index div 10]:=ed_name.Text;
       visualize;
       end;
end;

procedure Tfrm_gmain.bb_OptionsClick(Sender: TObject);
var resultat : integer;
    old_bonsai_mode : boolean;
begin
if frm_options.Visible then exit;   // schon offen (z. B. Doppelklick)
old_bonsai_mode:=bonsai_mode;
if bonsai_mode=true
   then frm_options.InstSet:=1
   else frm_options.InstSet:=0;
frm_options.ScrollPercent := ScrollPercent;
frm_options.DarkMode := FDark;
frm_options.Classic := FClassic;
ThemeDialog(frm_options);
resultat:=frm_options.ShowModal;
if resultat=mrOK then
   begin
     // Design (klassisch / hell / dunkel) umschalten und speichern
     SetDesign(frm_options.Classic, frm_options.DarkMode);
     if frm_options.ScrollPercent <> ScrollPercent then
       begin
       ScrollPercent := frm_options.ScrollPercent;
       try
         ForceDirectories(ExtractFilePath(ThemeIniName));
         with TIniFile.Create(ThemeIniName) do
         try
           WriteInteger('Scroll', 'Percent', ScrollPercent);
         finally
           Free;
         end;
       except
       end;
       end;
     if frm_options.InstSet=1
        then
            begin
            bonsai_mode:=true

            end
        else bonsai_mode:=false;
     if bonsai_mode<>old_bonsai_mode
        then begin
             pb_NewClick(Sender);
             ChangeMode(Sender);
             end;

   end;
end;


procedure Tfrm_gmain.pb_macro_resetclick(Sender: TObject);
begin
 tm_run.Enabled:=false;
 ramzeiger:=0;
  PC_CT:=0;
 MPC_MC:=0;
 MPC_OP:=0;
 AB:=0;
 DB_H :=0;
 DB_L :=0;

 RAM_AD :=0;
 RAM_D :=0;

 INS_OP :=0;
 INS_AD :=0;


 MPC_OP :=0;
 MPC_MC :=0;

 ALU_AC_H :=0;
 ALU_AC_L :=0;

  visualize;
end;

procedure Tfrm_gmain.BitBtn2Click(Sender: TObject);
begin
  checkbox1.Checked:=not(checkbox1.checked);
  pn_hide_ctrl.Visible:=not(checkbox1.checked); FBgW := 0; RenderBackground;
  //pb_microstep.enabled:=checkbox1.checked;
  gb_microcode.Visible:=checkbox1.checked;
  if FGbMicroLbl <> nil then FGbMicroLbl.Visible:=checkbox1.checked and not FClassic;
  if FGbMicroLblC <> nil then FGbMicroLblC.Visible:=checkbox1.checked and FClassic;
  // Rahmen wird beim ersten Einblenden erzeugt und liegt dann oben: Titel wieder darueber
  if FGbMicroLbl <> nil then FGbMicroLbl.BringToFront;
  if FGbMicroLblC <> nil then FGbMicroLblC.BringToFront;
  
end;

procedure Tfrm_gmain.Button1Click(Sender: TObject);
begin
  // beep;
end;

procedure Tfrm_gmain.ed_ABKeyPress(Sender: TObject; var Key: char);
begin
     if (ord(Key)=13) then pb_US_TABClick(Sender);
end;

procedure Tfrm_gmain.ed_DBKeyPress(Sender: TObject; var Key: char);
begin
   if (ord(Key)=13) then pb_US_TDBClick(Sender);
end;

procedure Tfrm_gmain.Image2Click(Sender: TObject);
begin
   pn_splash.Visible:=false;
end;



procedure Tfrm_gmain.lb_Bonsai_ModeClick(Sender: TObject);
begin

end;

procedure Tfrm_gmain.mi_insertClick(Sender: TObject);
var i : integer;
    endpunkt : integer;
begin
   i:=clicked_ramline;
   // Laufe an die nächste 0-Zelle
   while ram_h[i]+ram_l[i]<>0
   do begin
      inc(i)
      end;
   endpunkt:=i;
   // Verschiebe den durchlaufenen Bereich um 1 nach hinten
   for i:=endpunkt downto clicked_ramline+1
   do begin
      ram_h[i]:=ram_h[i-1];
      ram_l[i]:=ram_l[i-1];
      end;
   // Nulle die angeklickte Zeile
   ram_h[clicked_ramline]:=0;
   ram_l[clicked_ramline]:=0;
   visualize;
   showmessage('Please check manually whether all address references are still correct');
end;

procedure Tfrm_gmain.mi_deleteClick(Sender: TObject);
var i : integer;
begin
   i:=clicked_ramline;
   // Laufe an die nächste 0-Zelle
   while (ram_h[i+1]+ram_l[i+1]<>0) and (i<=998)
   do begin
      if i<=998
      then begin
            ram_h[i]:=ram_h[i+1];
            ram_l[i]:=ram_l[i+1];
           end;
      inc(i)
      end;
   ram_h[i]:=0;
   ram_l[i]:=0;
   visualize;
   showmessage('Please check manually whether all address references are still correct');
end;





procedure Tfrm_gmain.pb_macro_pauseClick(Sender: TObject);
begin
  tm_run.Enabled:=false;
end;


procedure Tfrm_gmain.pb_macro_runClick(Sender: TObject);
begin
  tm_run.Enabled:=true;
end;






procedure Tfrm_gmain.pb_macro_stepClick(Sender: TObject);
  var ins_number : integer;
begin
if tm_stop=true then
begin
repeat
ins_number:=MPM[10*MPC_OP+MPC_MC];
execute_MC_Number(ins_number);
if (ins_number<>5) and (ins_number<>7)
      then MPC_INC; // Beim Neusetzen des Programmzählers darf nicht
                    // gleich hochgezählt werden.
until 10*MPC_OP+MPC_MC=0;
visualize;
//sg_RAM.Row:=PC_CT+1;
ramzeiger:=PC_CT+1;
ShowRAM;
end;
end;

procedure Tfrm_gmain.pb_microstepClick(Sender: TObject);
  var ins_number : integer;
begin
  tm_run.Enabled:=false;
if tm_stop=true then
begin
ins_number:=MPM[10*MPC_OP+MPC_MC];
execute_MC_Number_delayed(ins_number);
if (ins_number<>5) and (ins_number<>7)
      then MPC_INC; // Beim Neusetzen des Programmzählers darf nicht
                    // gleich hochgezählt werden.

// Beim Legen des PC auf den Adressbus muss die markierte Stelle im RAM geändert werden.
if (ins_number=8) then
   ramzeiger:=PC_CT+1;
visualize;
end;
end;


{procedure Tfrm_gmain.Button1Click(Sender: TObject);
begin
sg_ram.row:=33;
end;}

procedure Tfrm_gmain.bb_LOAD_MPMClick(Sender: TObject);
var filename : string;
    path : string;
    torso:string;
begin
    tm_run.Enabled:=false;
  if od_openmpm.Execute then
     begin
     path:=extractFileDir(od_openmpm.FileName);
     filename:=extractFileName(od_openmpm.FileName);
     torso:=copy(filename,1,pos('.mpc',filename)-1);
     LOAD_MPC(path+'\'+torso+'.mpc');
     LOAD_MC_Names(path+'\'+torso+'.nam');
     visualize;
     end;
end;


procedure Tfrm_gmain.bb_SAVE_MPMClick(Sender: TObject);
var filename : string;
    path : string;
    torso:string;
begin
    tm_run.Enabled:=false;
    if sd_savempm.Execute then
     begin
     path:=extractFileDir(sd_savempm.FileName);
     filename:=extractFileName(sd_savempm.FileName);
     torso:=copy(filename,1,pos('.mpc',filename)-1);
     if (upcase(torso)<>'STANDARD') and  (upcase(torso)<>'STANDARD_BONSAI')
     then begin
          SAVE_MPC(path+'\'+torso+'.mpc');
          SAVE_MC_Names(path+'\'+torso+'.nam');
          end
     else begin
          ThemedMessage('Standard micro codes are protected.', 'Message');
          end;
     
     visualize;
     end;
end;


procedure Tfrm_gmain.mi_FileClick(Sender: TObject);
begin

end;

procedure Tfrm_gmain.pb_saveram_bonClick(Sender: TObject);
var validstring : string;
begin
   tm_run.Enabled:=false;
   if bonsai_mode
   then begin
        validstring:=valid_bonsai_program;
        if validstring='valid'
        then begin
             if sd_saverambonsaibon.Execute
             then SAVE_RAM_BONSAI(sd_saverambonsaibon.filename)
             end
        else ThemedMessage(validstring);
        end
   else begin
        ThemedMessage('Only Programs in Bonsai Mode can be exported to Bonsai files');
        end

end;

procedure Tfrm_gmain.pb_stoppClick(Sender: TObject);
begin

end;

procedure Tfrm_gmain.pn_splashClick(Sender: TObject);
begin
  pn_splash.Visible:=false;
end;

procedure Tfrm_gmain.sb_speedChange(Sender: TObject);
begin
  tm_run.Interval:=1000 div sb_speed.Position;
end;

procedure Tfrm_gmain.sg_DRAMDrawCell(Sender: TObject; aCol, aRow: Integer;
  aRect: TRect; aState: TGridDrawState);
// Jede Zelle selbst zeichnen, damit Schrift und Hintergrund in beiden
// Designs gut lesbar sind (auch die Adressspalte)
var s : string;
    cv : TCanvas;
begin
  cv := sg_DRAM.Canvas;
  if ClassicOn then
    begin
    // klassisch: aktuelle Zeile himmelblau, Kommentarspalten silbern
    if ACol > 2 then cv.Brush.Color := clSilver
    else if ARow = sg_DRAM.Row then cv.Brush.Color := clSkyBlue
    else exit;
    cv.Brush.Style := bsSolid;
    cv.Font.Color := sg_DRAM.Font.Color;
    cv.FillRect(aRect);
    s := sg_DRAM.Cells[ACol,ARow];
    cv.TextRect(ARect, ARect.Left+4, (ARect.Top+ARect.Bottom-cv.TextHeight('Ag')) div 2, s);
    exit;
    end;
  if ARow = sg_DRAM.Row then
    begin
    cv.Brush.Color := TC(RGBToColor($DB, $EA, $FE), RGBToColor($1E, $40, $6E));
    cv.Font.Color := TC(RGBToColor($1F, $29, $37), RGBToColor($FF, $FF, $FF));
    end
  else if ACol = 0 then
    begin
    cv.Brush.Color := sg_DRAM.FixedColor;
    cv.Font.Color := TC(RGBToColor($47, $55, $69), RGBToColor($CB, $D5, $E1));
    end
  else
    begin
    if ACol > 2 then cv.Brush.Color := TC(RGBToColor($F4, $F6, $F9), RGBToColor($1A, $25, $38))
    else cv.Brush.Color := sg_DRAM.Color;
    cv.Font.Color := TC(RGBToColor($47, $55, $69), RGBToColor($E2, $E8, $F0));
    end;
  cv.Brush.Style := bsSolid;
  cv.FillRect(aRect);
  s := sg_DRAM.Cells[ACol,ARow];
  cv.TextRect(ARect, ARect.Left+4, (ARect.Top+ARect.Bottom-cv.TextHeight('Ag')) div 2, s);
end;




procedure Tfrm_gmain.tm_makroTimer(Sender: TObject);
begin
  if blink then sh_makro.Brush.Color:=clred
           else sh_makro.Brush.Color:=clyellow;
  blink:=not blink;
  
end;

procedure Tfrm_gmain.tm_runTimer(Sender: TObject);
begin
  pb_macro_stepClick(Sender);
end;

procedure Tfrm_gmain.tm_splashTimer(Sender: TObject);
begin
  pn_splash.Visible:=false;
end;


procedure Tfrm_gmain.ShowRAM;
var i : integer;
begin
for i:=0 to 999 do
  begin
  sg_RAM.Cells[0,i+1]:=format('%3.3d:',[i]) ;
  sg_RAM.Cells[1,i+1]:=format('%2.2d',[RAM_H[i]]) ;
  sg_RAM.Cells[2,i+1]:=format('%3.3d',[RAM_L[i]]) ;
  if (MC_Names[RAM_H[i]]<>'')
  then begin
       sg_RAM.CELLS[3,i+1]:=MC_Names[RAM_H[i]];
       sg_RAM.Cells[4,i+1]:=format('%3.3d',[RAM_L[i]]) ;
       end
  else begin
       sg_RAM.CELLS[3,i+1]:='';
       sg_RAM.Cells[4,i+1]:='';
       end;
  end;
sg_RAM.row:=ramzeiger;
sg_RAM.Invalidate;   // alte Markierungen entfernen
for i:=0 to 999 do
  begin
  sg_DRAM.Cells[0,i]:=format('%3.3d:',[i]) ;
  sg_DRAM.Cells[1,i]:=format('%2.2d',[RAM_H[i]]) ;
  sg_DRAM.Cells[2,i]:=format('%3.3d',[RAM_L[i]]) ;
  if (MC_Names[RAM_H[i]]<>'')
  then begin
       sg_DRAM.CELLS[3,i]:=MC_Names[RAM_H[i]];
       sg_DRAM.Cells[4,i]:=format('%3.3d',[RAM_L[i]]) ;
       end
  else begin
       sg_DRAM.CELLS[3,i]:='';
       sg_DRAM.Cells[4,i]:='';
       end;

  sg_DRAM.row:=dramzeiger;
  end;
sg_DRAM.Repaint;
end;


procedure Tfrm_gmain.ShowMPM;
var i : integer;
begin
//sg_MPM.ScrollBars:=ssNone;
for i:=0 to 199 do
  begin
  sg_MPM.Cells[0,i+1]:=format('%3.3d',[i]) ;
  sg_MPM.Cells[1,i+1]:=MC_Number_To_Name(MPM[i]);

  if macro_enabled
     then begin
          sg_MPM.row:=macro_index+2;
          sg_MPM.row:=macro_index+1;
          end
     else begin
          sg_MPM.row:=MPC_OP*10+MPC_MC+1;
          end;

  
  if i mod 10=0 then
    begin
    sg_MPM.Cells[0,i+1]:=sg_MPM.Cells[0,i+1]+':'+MC_Names[i div 10];
    end;
  sg_MPM.Cells[0,0+1]:='000:fetch';
  end;
end;


procedure Tfrm_gmain.visualize;
begin
lb_AB.Caption:=format('%3.3d',[AB]);
lb_RAM_AD.Caption:=lb_AB.Caption;
lb_DB.Caption:=format('%2.2d %3.3d',[DB_H, DB_L]);
lb_ACC_AC.Caption:=format('%2.2d %3.3d',[ALU_AC_H, ALU_AC_L]);
lb_RAM_D.Caption:=format('%2.2d %3.3d',[RAM_H[AB], RAM_L[AB]]);
lb_INS_OP.Caption:=format('%2.2d',[INS_OP]);
lb_INS_AD.Caption:=format('%3.3d',[INS_AD]);
lb_PC_CT.Caption:=format('%3.3d',[PC_CT]);
lb_MPC_OP.Caption:=format('%2.2d',[MPC_OP]);
lb_MPC_MC.Caption:=format('%1.1d',[MPC_MC]);
lb_MPC_Name.Caption:=MC_Number_To_Name(MPM[10*MPC_OP+MPC_MC]);
if ((ALU_AC_H=0) and (ALU_AC_L=0))
   then sh_iszero.Brush.Color:=clyellow
   else sh_iszero.Brush.Color:=clgray;
ShowRam;
ShowMPM;
if bonsai_mode
   then begin
        lb_Bonsai_Mode.Visible:=true;
        pb_SaveRAM_bon.Visible:=true;
        pb_ACC_RST.Visible:=false;
        pb_ACC_PLS.Visible:=false;
        pb_ACC_MIN.Visible:=false;
        end
   else begin
        lb_Bonsai_Mode.Visible:=false;
        pb_SaveRAM_bon.Visible:=false;
        pb_ACC_RST.Visible:=true;
        pb_ACC_PLS.Visible:=true;
        pb_ACC_MIN.Visible:=true;
        end;
SyncPills(Self, false);
end;



procedure Tfrm_gmain.UserClick(Sender: TObject);
begin
if tm_stop=true then
    begin
    manuell:=true;
    execute_MC_Number_delayed((Sender as TButton).tag);
    manuell:=false;
    visualize;
    if macro_enabled then
       begin
       MPM[macro_index]:=(Sender as TButton).tag;
       inc(macro_index);
       sg_MPM.row:=macro_index+1;
       end;
    visualize;
    end;
end;


initialization
  {$I guido_main.lrs}

end.

