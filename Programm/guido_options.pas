unit guido_options;

{$mode objfpc}{$H+}

// Optionsdialog, komplett selbst gezeichnet (GDI+ fuer geglaettete Formen),
// damit er zum Stil der App passt statt nach Windows-Standard auszusehen:
// Auswahlkarten (Befehlssatz), Schieberegler (Mausrad), Umschalter (Design),
// abgerundete Buttons. Das gewaehlte Design (klassisch / hell / dunkel) wird
// im Dialog sofort als Vorschau gezeigt.

interface

uses
  Classes, SysUtils, FileUtil, LResources, Forms, Controls, Graphics, Dialogs,
  LCLType, Math;

type
  TOptHit = (ohNone, ohJohnny, ohBonsai, ohSlider, ohClassic, ohLight, ohDark, ohOK, ohCancel);

  TOptPal = record
    Bg, Card, CardHover, Border, Text, Muted, Accent, AccentHover, AccentText,
    Tint, Warn, Track: TColor;
  end;

  { Tfrm_options }

  Tfrm_options = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FPos: integer;              // Schieberegler: 2..30 = 0.2x..3.0x
    FInst, FInstOrig: integer;  // 0 = Johnny, 1 = Bonsai
    FDarkSel: boolean;
    FClassicSel: boolean;       // klassisches Design (Metall-Look)
    FHover, FPress: TOptHit;
    FDrag: boolean;
    FBuf: TBitmap;
    FK: Double;
    FR: array[TOptHit] of TRect;
    FSeg, FPill, FSep: TRect;
    FTrackX1, FTrackX2, FTrackY: integer;
    FPal: TOptPal;
    function S(v: Double): integer;
    function UIFont: string;
    procedure Layout;
    procedure SetPalette;
    procedure UpdateTitleBar;
    function HitAt(X, Y: integer): TOptHit;
    function ThumbX: integer;
    procedure SetPos(v: integer);
    procedure SetPosFromX(X: integer);
    procedure Act(h: TOptHit);
    procedure OptPaintAll(Sender: TObject);
    procedure OptMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure OptMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure OptMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure OptMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint; var Handled: Boolean);
    procedure OptMouseLeave(Sender: TObject);
    procedure OptKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    function GetScrollPercent: integer;
    procedure SetScrollPercent(v: integer);
    function GetInstSet: integer;
    procedure SetInstSet(v: integer);
    function GetDarkMode: boolean;
    procedure SetDarkMode(v: boolean);
    function GetClassic: boolean;
    procedure SetClassic(v: boolean);
  protected
    procedure EraseBackground(DC: HDC); override;
  public
    destructor Destroy; override;
    // App-Faktor fuer das Mausrad, wirkt zusaetzlich zur Windows-Einstellung
    property ScrollPercent: integer read GetScrollPercent write SetScrollPercent;
    // 0 = Johnny Mode, 1 = Bonsai Mode
    property InstSet: integer read GetInstSet write SetInstSet;
    // Design: False = hell, True = dunkel
    property DarkMode: boolean read GetDarkMode write SetDarkMode;
    // Design: True = klassisch (DarkMode bleibt fuer die Rueckkehr gemerkt)
    property Classic: boolean read GetClassic write SetClassic;
  end;

var
  frm_options: Tfrm_options;

implementation

const
  GP = 'gdiplus.dll';
  POS_MIN = 2;
  POS_MAX = 30;

// GDI+ ist bereits vom Hauptfenster gestartet
function GdipCreateFromHDC(hdc: PtrUInt; out g: Pointer): Integer; stdcall; external GP;
function GdipDeleteGraphics(g: Pointer): Integer; stdcall; external GP;
function GdipSetSmoothingMode(g: Pointer; mode: Integer): Integer; stdcall; external GP;
function GdipSetPixelOffsetMode(g: Pointer; mode: Integer): Integer; stdcall; external GP;
function GdipCreateSolidFill(color: Cardinal; out brush: Pointer): Integer; stdcall; external GP;
function GdipDeleteBrush(brush: Pointer): Integer; stdcall; external GP;
function GdipCreatePen1(color: Cardinal; width: Single; unit_: Integer; out pen: Pointer): Integer; stdcall; external GP;
function GdipDeletePen(pen: Pointer): Integer; stdcall; external GP;
function GdipCreatePath(fillMode: Integer; out path: Pointer): Integer; stdcall; external GP;
function GdipDeletePath(path: Pointer): Integer; stdcall; external GP;
function GdipAddPathArc(path: Pointer; x, y, w, h, startAngle, sweepAngle: Single): Integer; stdcall; external GP;
function GdipClosePathFigure(path: Pointer): Integer; stdcall; external GP;
function GdipFillPath(g, brush, path: Pointer): Integer; stdcall; external GP;
function GdipDrawPath(g, pen, path: Pointer): Integer; stdcall; external GP;
function GdipFillEllipse(g, brush: Pointer; x, y, w, h: Single): Integer; stdcall; external GP;
function GdipDrawEllipse(g, pen: Pointer; x, y, w, h: Single): Integer; stdcall; external GP;
function OptDwmSetWindowAttribute(hwnd: PtrUInt; attr: LongWord; pv: Pointer; cb: LongWord): LongInt;
  stdcall; external 'dwmapi.dll' name 'DwmSetWindowAttribute';

function ARGB(c: TColor; a: Byte = 255): Cardinal;
begin
  c := ColorToRGB(c);
  Result := (Cardinal(a) shl 24) or (Cardinal(Red(c)) shl 16) or
            (Cardinal(Green(c)) shl 8) or Cardinal(Blue(c));
end;

var
  OptSquare: boolean = False;   // klassisches Design: eckige Formen

// Abgerundetes Rechteck fuellen und/oder umranden (fill/border 0 = weglassen)
procedure DrawRR(g: Pointer; const rc: TRect; r: Single; fill, border: Cardinal; bw: Single);
var
  path, br, pen: Pointer;
  x, y, w, h, d: Single;
begin
  x := rc.Left; y := rc.Top; w := rc.Right - rc.Left; h := rc.Bottom - rc.Top;
  if bw > 0 then
  begin
    x := x + bw / 2; y := y + bw / 2; w := w - bw; h := h - bw;
  end;
  if OptSquare then r := 0;
  if r * 2 > h then r := h / 2;
  if r * 2 > w then r := w / 2;
  if r < 0.5 then r := 0.5;
  d := 2 * r;
  if GdipCreatePath(0, path) <> 0 then exit;
  GdipAddPathArc(path, x, y, d, d, 180, 90);
  GdipAddPathArc(path, x + w - d, y, d, d, 270, 90);
  GdipAddPathArc(path, x + w - d, y + h - d, d, d, 0, 90);
  GdipAddPathArc(path, x, y + h - d, d, d, 90, 90);
  GdipClosePathFigure(path);
  if fill <> 0 then
    if GdipCreateSolidFill(fill, br) = 0 then
    begin
      GdipFillPath(g, br, path);
      GdipDeleteBrush(br);
    end;
  if (bw > 0) and (border <> 0) then
    if GdipCreatePen1(border, bw, 0, pen) = 0 then
    begin
      GdipDrawPath(g, pen, path);
      GdipDeletePen(pen);
    end;
  GdipDeletePath(path);
end;

procedure DrawCircle(g: Pointer; cx, cy, d: Single; fill, border: Cardinal; bw: Single);
var
  br, pen: Pointer;
begin
  if fill <> 0 then
    if GdipCreateSolidFill(fill, br) = 0 then
    begin
      GdipFillEllipse(g, br, cx - d / 2, cy - d / 2, d, d);
      GdipDeleteBrush(br);
    end;
  if (bw > 0) and (border <> 0) then
    if GdipCreatePen1(border, bw, 0, pen) = 0 then
    begin
      GdipDrawEllipse(g, pen, cx - d / 2 + bw / 2, cy - d / 2 + bw / 2, d - bw, d - bw);
      GdipDeletePen(pen);
    end;
end;

{ Tfrm_options }

function Tfrm_options.S(v: Double): integer;
begin
  Result := Round(v * FK);
end;

function Tfrm_options.UIFont: string;
begin
  if FClassicSel then Result := 'Tahoma' else Result := 'Segoe UI';
end;

procedure Tfrm_options.FormCreate(Sender: TObject);
begin
  FK := Screen.PixelsPerInch / 96;
  BorderStyle := bsDialog;
  Position := poMainFormCenter;
  KeyPreview := True;
  DoubleBuffered := True;
  FBuf := TBitmap.Create;
  FPos := 10;
  OnPaint := @OptPaintAll;
  OnMouseDown := @OptMouseDown;
  OnMouseMove := @OptMouseMove;
  OnMouseUp := @OptMouseUp;
  OnMouseWheel := @OptMouseWheel;
  OnMouseLeave := @OptMouseLeave;
  OnKeyDown := @OptKeyDown;
  Layout;
  SetPalette;
end;

destructor Tfrm_options.Destroy;
begin
  FBuf.Free;
  inherited Destroy;
end;

procedure Tfrm_options.EraseBackground(DC: HDC);
begin
  // nichts: alles wird im Paint aus dem Puffer gezeichnet (kein Flackern)
end;

procedure Tfrm_options.Layout;
begin
  ClientWidth := S(560);
  ClientHeight := S(432);
  FR[ohJohnny] := Rect(S(24), S(46), S(274), S(110));
  FR[ohBonsai] := Rect(S(286), S(46), S(536), S(110));
  FPill := Rect(S(472), S(160), S(536), S(186));
  FTrackX1 := S(34);
  FTrackX2 := S(526);
  FTrackY := S(216);
  FR[ohSlider] := Rect(S(20), S(200), S(540), S(232));
  // Design: drei gleich breite Segmente
  FSeg := Rect(S(24), S(304), S(388), S(346));
  FR[ohClassic] := Rect(FSeg.Left + S(4), FSeg.Top + S(4), FSeg.Left + S(124), FSeg.Bottom - S(4));
  FR[ohLight] := Rect(FSeg.Left + S(124), FSeg.Top + S(4), FSeg.Left + S(244), FSeg.Bottom - S(4));
  FR[ohDark] := Rect(FSeg.Left + S(244), FSeg.Top + S(4), FSeg.Right - S(4), FSeg.Bottom - S(4));
  FSep := Rect(0, S(370), S(560), S(370) + Max(1, S(1)));
  FR[ohCancel] := Rect(S(316), S(384), S(420), S(418));
  FR[ohOK] := Rect(S(432), S(384), S(536), S(418));
end;

procedure Tfrm_options.SetPalette;
begin
  with FPal do
    if FClassicSel then
    begin
      // klassisch: Windows-2000-Grau, Navy als Akzent
      Bg := RGBToColor($D4, $D0, $C8);
      Card := RGBToColor($EC, $E9, $E2);
      CardHover := RGBToColor($F6, $F4, $F0);
      Border := RGBToColor($80, $80, $80);
      Text := RGBToColor($00, $00, $00);
      Muted := RGBToColor($40, $40, $40);
      Accent := RGBToColor($0A, $24, $6A);
      AccentHover := RGBToColor($3A, $6E, $A5);
      AccentText := RGBToColor($FF, $FF, $FF);
      Tint := RGBToColor($C8, $D2, $E6);
      Warn := RGBToColor($A0, $00, $00);
      Track := RGBToColor($A0, $A0, $A0);
    end
    else if FDarkSel then
    begin
      Bg := RGBToColor($17, $21, $33);
      Card := RGBToColor($1E, $29, $3B);
      CardHover := RGBToColor($27, $34, $4A);
      Border := RGBToColor($33, $41, $55);
      Text := RGBToColor($E2, $E8, $F0);
      Muted := RGBToColor($94, $A3, $B8);
      Accent := RGBToColor($60, $A5, $FA);
      AccentHover := RGBToColor($93, $C5, $FD);
      AccentText := RGBToColor($0F, $17, $2A);
      Tint := RGBToColor($1E, $3A, $5F);
      Warn := RGBToColor($FB, $BF, $24);
      Track := RGBToColor($33, $41, $55);
    end
    else
    begin
      Bg := RGBToColor($F1, $F5, $F9);
      Card := RGBToColor($FF, $FF, $FF);
      CardHover := RGBToColor($F8, $FA, $FC);
      Border := RGBToColor($CB, $D5, $E1);
      Text := RGBToColor($0F, $17, $2A);
      Muted := RGBToColor($64, $74, $8B);
      Accent := RGBToColor($25, $63, $EB);
      AccentHover := RGBToColor($1D, $4E, $D8);
      AccentText := RGBToColor($FF, $FF, $FF);
      Tint := RGBToColor($DB, $EA, $FE);
      Warn := RGBToColor($B4, $53, $09);
      Track := RGBToColor($CB, $D5, $E1);
    end;
  Color := FPal.Bg;
end;

procedure Tfrm_options.UpdateTitleBar;
var
  v: LongBool;
begin
  if not HandleAllocated then exit;
  v := FDarkSel and not FClassicSel;
  try
    OptDwmSetWindowAttribute(Handle, 20, @v, SizeOf(v));
  except
  end;
end;

procedure Tfrm_options.FormShow(Sender: TObject);
begin
  Layout;
  SetPalette;
  FHover := ohNone;
  FPress := ohNone;
  FDrag := False;
  UpdateTitleBar;    // ShowModal erzeugt das Fenster neu, daher hier setzen
  Invalidate;
end;

function Tfrm_options.HitAt(X, Y: integer): TOptHit;
var
  h: TOptHit;
begin
  Result := ohNone;
  for h := Succ(ohNone) to High(TOptHit) do
    if (X >= FR[h].Left) and (X < FR[h].Right) and (Y >= FR[h].Top) and (Y < FR[h].Bottom) then
    begin
      Result := h;
      exit;
    end;
end;

function Tfrm_options.ThumbX: integer;
begin
  Result := FTrackX1 + Round((FPos - POS_MIN) / (POS_MAX - POS_MIN) * (FTrackX2 - FTrackX1));
end;

procedure Tfrm_options.SetPos(v: integer);
begin
  v := EnsureRange(v, POS_MIN, POS_MAX);
  if v <> FPos then
  begin
    FPos := v;
    Invalidate;
  end;
end;

procedure Tfrm_options.SetPosFromX(X: integer);
begin
  SetPos(POS_MIN + Round((X - FTrackX1) / (FTrackX2 - FTrackX1) * (POS_MAX - POS_MIN)));
end;

procedure Tfrm_options.Act(h: TOptHit);
begin
  case h of
    ohJohnny: FInst := 0;
    ohBonsai: FInst := 1;
    ohClassic:
      begin
        FClassicSel := True;      // hell/dunkel bleibt fuer spaeter gemerkt
        SetPalette;
        UpdateTitleBar;
      end;
    ohLight, ohDark:
      begin
        FClassicSel := False;
        FDarkSel := h = ohDark;
        SetPalette;
        UpdateTitleBar;
      end;
    ohOK: ModalResult := mrOK;
    ohCancel: ModalResult := mrCancel;
  end;
  Invalidate;
end;

procedure Tfrm_options.OptMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then exit;
  FPress := HitAt(X, Y);
  if FPress = ohSlider then
  begin
    FDrag := True;
    SetPosFromX(X);
  end;
  Invalidate;
end;

procedure Tfrm_options.OptMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  h: TOptHit;
begin
  if FDrag then
  begin
    SetPosFromX(X);
    exit;
  end;
  h := HitAt(X, Y);
  if h <> FHover then
  begin
    FHover := h;
    if h = ohNone then Cursor := crDefault else Cursor := crHandPoint;
    Invalidate;
  end;
end;

procedure Tfrm_options.OptMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  h: TOptHit;
begin
  if Button <> mbLeft then exit;
  if FDrag then
    FDrag := False
  else
  begin
    h := HitAt(X, Y);
    if (h <> ohNone) and (h = FPress) then Act(h);
  end;
  FPress := ohNone;
  Invalidate;
end;

procedure Tfrm_options.OptMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint; var Handled: Boolean);
begin
  if WheelDelta > 0 then SetPos(FPos + 1) else SetPos(FPos - 1);
  Handled := True;
end;

procedure Tfrm_options.OptMouseLeave(Sender: TObject);
begin
  if FHover <> ohNone then
  begin
    FHover := ohNone;
    Invalidate;
  end;
end;

procedure Tfrm_options.OptKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_RETURN: ModalResult := mrOK;
    VK_ESCAPE: ModalResult := mrCancel;
    VK_LEFT, VK_DOWN: SetPos(FPos - 1);
    VK_RIGHT, VK_UP: SetPos(FPos + 1);
  else
    exit;
  end;
  Key := 0;
end;

procedure Tfrm_options.OptPaintAll(Sender: TObject);
var
  g: Pointer;
  c: TCanvas;
  i, x, tx: integer;
  hot: boolean;
  rc: TRect;
  cap: string;
  hs, SelDesign: TOptHit;

  procedure Card(h: TOptHit; sel: boolean);
  var
    fill: TColor;
    cx, cy: Single;
  begin
    if sel then fill := FPal.Tint
    else if FHover = h then fill := FPal.CardHover
    else fill := FPal.Card;
    if sel then
      DrawRR(g, FR[h], S(3), ARGB(fill), ARGB(FPal.Accent), S(2))
    else
      DrawRR(g, FR[h], S(3), ARGB(fill), ARGB(FPal.Border), Max(1, S(1)));
    cx := FR[h].Right - S(26);
    cy := (FR[h].Top + FR[h].Bottom) / 2;
    if sel then
    begin
      DrawCircle(g, cx, cy, S(18), ARGB(FPal.Accent), 0, 0);
      DrawCircle(g, cx, cy, S(7), ARGB(FPal.Card), 0, 0);
    end
    else
      DrawCircle(g, cx, cy, S(18), 0, ARGB(FPal.Muted), S(1.5));
  end;

  procedure Txt(xx, yy: integer; const t: string; size: integer; col: TColor;
    st: TFontStyles; const fnt: string = '');
  begin
    if fnt = '' then c.Font.Name := UIFont else c.Font.Name := fnt;
    c.Font.Height := -size;
    c.Font.Style := st;
    c.Font.Color := col;
    c.Font.Quality := fqCleartype;
    c.TextOut(xx, yy, t);
  end;

  function TW(const t: string; size: integer; st: TFontStyles; const fnt: string = ''): integer;
  begin
    if fnt = '' then c.Font.Name := UIFont else c.Font.Name := fnt;
    c.Font.Height := -size;
    c.Font.Style := st;
    Result := c.TextWidth(t);
  end;

  function TH(size: integer; const fnt: string = ''): integer;
  begin
    if fnt = '' then c.Font.Name := UIFont else c.Font.Name := fnt;
    c.Font.Height := -size;
    Result := c.TextHeight('Xg');
  end;

  // Text mittig in ein Rechteck
  procedure TxtC(const r: TRect; const t: string; size: integer; col: TColor; st: TFontStyles);
  begin
    Txt((r.Left + r.Right - TW(t, size, st)) div 2, (r.Top + r.Bottom - TH(size)) div 2, t, size, col, st);
  end;

  // Segment mit Symbol + Wort, zusammen mittig
  procedure SegText(h: TOptHit; const ico, wrd: string; sel: boolean);
  var
    col: TColor;
    w1, w2, gap, xx: integer;
    st: TFontStyles;
  begin
    if sel then col := FPal.AccentText
    else if FHover = h then col := FPal.Text
    else col := FPal.Muted;
    if sel then st := [fsBold] else st := [];
    gap := S(8);
    w1 := TW(ico, S(16), [], 'Segoe UI Symbol');
    w2 := TW(wrd, S(14), st);
    xx := (FR[h].Left + FR[h].Right - w1 - gap - w2) div 2;
    Txt(xx, (FR[h].Top + FR[h].Bottom - TH(S(16), 'Segoe UI Symbol')) div 2, ico, S(16), col, [], 'Segoe UI Symbol');
    Txt(xx + w1 + gap, (FR[h].Top + FR[h].Bottom - TH(S(14))) div 2, wrd, S(14), col, st);
  end;

begin
  if (FBuf.Width <> ClientWidth) or (FBuf.Height <> ClientHeight) then
    FBuf.SetSize(ClientWidth, ClientHeight);
  OptSquare := FClassicSel;
  if FClassicSel then SelDesign := ohClassic
  else if FDarkSel then SelDesign := ohDark
  else SelDesign := ohLight;
  c := FBuf.Canvas;
  c.Brush.Style := bsSolid;
  c.Brush.Color := FPal.Bg;
  c.FillRect(Rect(0, 0, FBuf.Width, FBuf.Height));

  // ---- Formen (GDI+, geglaettet) ----
  if GdipCreateFromHDC(PtrUInt(c.Handle), g) = 0 then
  try
    GdipSetSmoothingMode(g, 4);
    GdipSetPixelOffsetMode(g, 4);

    // Befehlssatz: zwei Auswahlkarten
    Card(ohJohnny, FInst = 0);
    Card(ohBonsai, FInst = 1);

    // Mausrad: Wert-Pille, Spur, Markierungen, Regler
    DrawRR(g, FPill, S(2), ARGB(FPal.Tint), 0, 0);
    DrawRR(g, Rect(FTrackX1, FTrackY - S(2), FTrackX2, FTrackY + S(2)), S(1), ARGB(FPal.Track), 0, 0);
    DrawRR(g, Rect(FTrackX1, FTrackY - S(2), ThumbX, FTrackY + S(2)), S(1), ARGB(FPal.Accent), 0, 0);
    i := 5;
    while i <= POS_MAX do
    begin
      x := FTrackX1 + Round((i - POS_MIN) / (POS_MAX - POS_MIN) * (FTrackX2 - FTrackX1));
      if i = 10 then
        DrawRR(g, Rect(x - Max(1, S(1)), FTrackY + S(10), x + Max(1, S(1)), FTrackY + S(19)), 0, ARGB(FPal.Muted), 0, 0)
      else
        DrawRR(g, Rect(x - Max(1, S(1)), FTrackY + S(10), x + Max(1, S(1)), FTrackY + S(16)), 0, ARGB(FPal.Track), 0, 0);
      Inc(i, 5);
    end;
    hot := FDrag or (FHover = ohSlider);
    // Griff: schmales Rechteck, beim Zeigen/Ziehen in hellerer Akzentfarbe
    if hot then
      DrawRR(g, Rect(ThumbX - S(6), FTrackY - S(12), ThumbX + S(6), FTrackY + S(12)), S(2), ARGB(FPal.AccentHover), 0, 0)
    else
      DrawRR(g, Rect(ThumbX - S(6), FTrackY - S(12), ThumbX + S(6), FTrackY + S(12)), S(2), ARGB(FPal.Accent), 0, 0);
    DrawRR(g, Rect(ThumbX - Max(1, S(1)), FTrackY - S(6), ThumbX + Max(1, S(1)), FTrackY + S(6)), 0, ARGB(FPal.Card), 0, 0);

    // Design: Umschalter mit drei Segmenten (gewaehltes in Akzentfarbe)
    DrawRR(g, FSeg, S(3), ARGB(FPal.Card), ARGB(FPal.Border), Max(1, S(1)));
    for hs := ohClassic to ohDark do
      if hs = SelDesign then
        DrawRR(g, FR[hs], S(2), ARGB(FPal.Accent), 0, 0)
      else if FHover = hs then
        DrawRR(g, FR[hs], S(2), ARGB(FPal.CardHover), 0, 0);

    // Trennlinie und Buttons
    DrawRR(g, FSep, 0, ARGB(FPal.Border), 0, 0);
    if FHover = ohCancel then
      DrawRR(g, FR[ohCancel], S(3), ARGB(FPal.CardHover), ARGB(FPal.Border), Max(1, S(1)))
    else
      DrawRR(g, FR[ohCancel], S(3), ARGB(FPal.Card), ARGB(FPal.Border), Max(1, S(1)));
    if FHover = ohOK then
      DrawRR(g, FR[ohOK], S(3), ARGB(FPal.AccentHover), 0, 0)
    else
      DrawRR(g, FR[ohOK], S(3), ARGB(FPal.Accent), 0, 0);
  finally
    GdipDeleteGraphics(g);
  end;

  // ---- Texte ----
  c.Brush.Style := bsClear;

  Txt(S(24), S(18), 'INSTRUCTION SET', S(12), FPal.Muted, [fsBold]);
  for i := 0 to 1 do
  begin
    if i = 0 then rc := FR[ohJohnny] else rc := FR[ohBonsai];
    if i = 0 then cap := 'Johnny Mode' else cap := 'Bonsai Mode';
    Txt(rc.Left + S(16), rc.Top + S(11), cap, S(15), FPal.Text, [fsBold]);
    if i = 0 then cap := 'Full instruction set' else cap := 'Minimal set + restrictions';
    Txt(rc.Left + S(16), rc.Top + S(35), cap, S(12), FPal.Muted, []);
  end;
  if FInst <> FInstOrig then
    Txt(S(26), S(120), #$E2#$9A#$A0 + '  Switching the instruction set clears the RAM.', S(12), FPal.Warn, [])
  else
    Txt(S(26), S(120), 'Switching the instruction set clears the RAM.', S(12), FPal.Muted, []);

  Txt(S(24), S(158), 'MOUSE WHEEL SCROLL SPEED', S(12), FPal.Muted, [fsBold]);
  Txt(S(24), S(176), 'Multiplies the Windows scroll setting', S(12), FPal.Muted, []);
  TxtC(FPill, IntToStr(FPos div 10) + '.' + IntToStr(FPos mod 10) + 'x', S(14), FPal.Accent, [fsBold]);
  Txt(FTrackX1 - S(2), S(238), 'slower', S(12), FPal.Muted, []);
  tx := TW('faster', S(12), []);
  Txt(FTrackX2 + S(2) - tx, S(238), 'faster', S(12), FPal.Muted, []);
  x := FTrackX1 + Round((10 - POS_MIN) / (POS_MAX - POS_MIN) * (FTrackX2 - FTrackX1));
  tx := TW('1.0x', S(12), []);
  Txt(x - tx div 2, S(238), '1.0x', S(12), FPal.Muted, []);

  Txt(S(24), S(276), 'APPEARANCE', S(12), FPal.Muted, [fsBold]);
  SegText(ohClassic, #$E2#$96#$A3, 'Classic', SelDesign = ohClassic);
  SegText(ohLight, #$E2#$98#$80, 'Light', SelDesign = ohLight);
  SegText(ohDark, #$E2#$98#$BE, 'Dark', SelDesign = ohDark);
  Txt(FSeg.Right + S(16), (FSeg.Top + FSeg.Bottom) div 2 - TH(S(12)), 'F2 in the main window',
    S(12), FPal.Muted, []);
  Txt(FSeg.Right + S(16), (FSeg.Top + FSeg.Bottom) div 2, 'toggles Light / Dark',
    S(12), FPal.Muted, []);

  TxtC(FR[ohCancel], 'Cancel', S(14), FPal.Text, []);
  TxtC(FR[ohOK], 'OK', S(14), FPal.AccentText, [fsBold]);

  Canvas.Draw(0, 0, FBuf);
end;

// ---- Eigenschaften fuer das Hauptfenster ----

function Tfrm_options.GetScrollPercent: integer;
begin
  Result := FPos * 10;
end;

procedure Tfrm_options.SetScrollPercent(v: integer);
begin
  FPos := EnsureRange((v + 5) div 10, POS_MIN, POS_MAX);
  Invalidate;
end;

function Tfrm_options.GetInstSet: integer;
begin
  Result := FInst;
end;

procedure Tfrm_options.SetInstSet(v: integer);
begin
  if v = 1 then FInst := 1 else FInst := 0;
  FInstOrig := FInst;
  Invalidate;
end;

function Tfrm_options.GetDarkMode: boolean;
begin
  Result := FDarkSel;
end;

procedure Tfrm_options.SetDarkMode(v: boolean);
begin
  FDarkSel := v;
  SetPalette;
  Invalidate;
end;

function Tfrm_options.GetClassic: boolean;
begin
  Result := FClassicSel;
end;

procedure Tfrm_options.SetClassic(v: boolean);
begin
  FClassicSel := v;
  SetPalette;
  Invalidate;
end;

initialization
  {$I guido_options.lrs}

end.
