unit guido_msg;

{$mode objfpc}{$H+}

// Meldungsfenster im Design der App (klassisch / hell / dunkel).
// Ersatz fuer ShowMessage: gleicher Text, OK-Knopf (Enter/Escape schliessen),
// modal und ueber dem Hauptfenster zentriert.

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, StdCtrls, ExtCtrls, LCLType, LCLIntf;

// Caption leer = Titel der Anwendung (wie bei ShowMessage)
procedure ThemedMessage(const Msg: string; const ACaption: string = '');

implementation

uses
  guido_main;

type
  TMsgHelper = class
    Form: TForm;
    Border, Card: TPanel;
    Lbl: TLabel;
    Btn: TButton;
    procedure FormShow(Sender: TObject);
  end;

// Farben wie im Optionsfenster (guido_options, SetPalette)
procedure TMsgHelper.FormShow(Sender: TObject);
begin
  // Beim Anzeigen setzen: ShowModal kann das Fenster neu erzeugen
  // (dunkle Titelleiste, Windows-Elemente)
  ThemeDialog(Form);
  if ClassicOn then
  begin
    Form.Color := clBtnFace;
    Lbl.Font.Color := clWindowText;
  end
  else if DarkModeOn then
  begin
    Form.Color := RGBToColor($17, $21, $33);
    Border.Color := RGBToColor($33, $41, $55);
    Card.Color := RGBToColor($1E, $29, $3B);
    Lbl.Font.Color := RGBToColor($E2, $E8, $F0);
  end
  else
  begin
    Form.Color := RGBToColor($F1, $F5, $F9);
    Border.Color := RGBToColor($CB, $D5, $E1);
    Card.Color := RGBToColor($FF, $FF, $FF);
    Lbl.Font.Color := RGBToColor($0F, $17, $2A);
  end;
end;

procedure ThemedMessage(const Msg: string; const ACaption: string);
var
  h: TMsgHelper;
  k: Double;
  pad, inner, tw, th, bw, bh, cw, x: integer;
  r: TRect;
  bmp: TBitmap;
  owner: TComponent;

  function S(v: Double): integer;
  begin
    Result := Round(v * k);
  end;

begin
  k := Screen.PixelsPerInch / 96;
  h := TMsgHelper.Create;
  if Assigned(frm_gmain) then owner := frm_gmain else owner := Application;
  h.Form := TForm.CreateNew(owner);
  try
    with h.Form do
    begin
      BorderStyle := bsDialog;
      BorderIcons := [biSystemMenu];
      if ACaption <> '' then Caption := ACaption else Caption := Application.Title;
      if Assigned(frm_gmain) then Position := poOwnerFormCenter
      else Position := poScreenCenter;
      if not ClassicOn then Font.Name := 'Segoe UI';
      Font.Size := 9;
      OnShow := @h.FormShow;
    end;

    // Modern: Text auf einer Karte mit feinem Rand; klassisch: direkt auf dem Fenster
    h.Border := TPanel.Create(h.Form);
    h.Border.Parent := h.Form;
    h.Border.BevelOuter := bvNone;
    h.Border.ParentBackground := False;
    h.Border.Caption := '';
    h.Card := TPanel.Create(h.Form);
    h.Card.Parent := h.Border;
    h.Card.BevelOuter := bvNone;
    h.Card.ParentBackground := False;
    h.Card.Caption := '';
    h.Card.Align := alClient;
    h.Card.BorderSpacing.Around := 1;
    h.Border.Visible := not ClassicOn;

    h.Lbl := TLabel.Create(h.Form);
    if ClassicOn then h.Lbl.Parent := h.Form else h.Lbl.Parent := h.Card;
    h.Lbl.AutoSize := False;
    h.Lbl.WordWrap := False;
    h.Lbl.ShowAccelChar := False;
    h.Lbl.Transparent := True;
    h.Lbl.Font.Name := h.Form.Font.Name;
    h.Lbl.Font.Size := 10;
    h.Lbl.Caption := Msg;

    // Textgroesse messen
    bmp := TBitmap.Create;
    try
      bmp.Canvas.Font.Assign(h.Lbl.Font);
      r := Rect(0, 0, S(1200), 0);
      DrawText(bmp.Canvas.Handle, PChar(Msg), Length(Msg), r,
        DT_CALCRECT or DT_NOPREFIX or DT_LEFT);
      tw := r.Right - r.Left + S(4);
      th := r.Bottom - r.Top;
    finally
      bmp.Free;
    end;

    pad := S(16);
    inner := S(18);
    bw := S(88);
    bh := S(28);
    if ClassicOn then
    begin
      cw := tw + 2 * pad;
      if cw < S(240) then cw := S(240);
      h.Lbl.SetBounds(pad, pad + S(4), tw, th);
      h.Form.ClientWidth := cw;
      h.Form.ClientHeight := pad + S(4) + th + S(20) + bh + pad;
    end
    else
    begin
      cw := tw + 2 * inner + 2 * pad;
      if cw < S(280) then cw := S(280);
      h.Border.SetBounds(pad, pad, cw - 2 * pad, th + 2 * inner + 2);
      h.Lbl.SetBounds(inner, inner, tw, th);
      h.Form.ClientWidth := cw;
      h.Form.ClientHeight := pad + h.Border.Height + S(14) + bh + pad;
    end;

    h.Btn := TButton.Create(h.Form);
    h.Btn.Parent := h.Form;
    h.Btn.Caption := 'OK';
    h.Btn.Default := True;
    h.Btn.Cancel := True;
    h.Btn.ModalResult := mrOK;
    if ClassicOn then x := (h.Form.ClientWidth - bw) div 2   // wie die Windows-Meldung
    else x := h.Form.ClientWidth - pad - bw;
    h.Btn.SetBounds(x, h.Form.ClientHeight - pad - bh, bw, bh);
    h.Form.ActiveControl := h.Btn;

    h.Form.ShowModal;
  finally
    h.Form.Free;
    h.Free;
  end;
end;

end.
