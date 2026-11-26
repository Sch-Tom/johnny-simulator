param([string]$outDir)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$S = 8   # Aufloesung: 8x Originalgroesse
$MU = [string][char]0x00B5

function C([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }
function Br([string]$hex) { New-Object System.Drawing.SolidBrush (C $hex) }
function Pn([string]$hex, [single]$w) { $p = New-Object System.Drawing.Pen (C $hex), $w; $p.LineJoin = 'Round'; $p }
function PtArr($pts) { [System.Drawing.PointF[]]@(for ($i = 0; $i -lt $pts.Count; $i += 2) { New-Object System.Drawing.PointF ([single]$pts[$i]), ([single]$pts[$i + 1]) }) }
function Poly($g, $pts, $fill, $pen) { $a = PtArr $pts; if ($fill) { $g.FillPolygon($fill, $a) }; if ($pen) { $g.DrawPolygon($pen, $a) } }
function RRPath([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $d = 2 * $r
  $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $p.CloseFigure(); $p
}
function VGrad([single]$y0, [single]$y1, [string]$c0, [string]$c1) {
  New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF 0, $y0), (New-Object System.Drawing.PointF 0, $y1), (C $c0), (C $c1)
}
function HGrad([single]$x0, [single]$x1, [string]$c0, [string]$c1) {
  New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF $x0, 0), (New-Object System.Drawing.PointF $x1, 0), (C $c0), (C $c1)
}
function Fnt([single]$px) { New-Object System.Drawing.Font 'Arial', $px, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel) }
function TextC($g, [string]$t, [single]$px, [single]$x, [single]$y, [single]$w, [single]$h, [string]$col) {
  # Text frei setzen und anhand der echten Umrisse mittig ausrichten
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddString($t, (New-Object System.Drawing.FontFamily 'Arial'), [int][System.Drawing.FontStyle]::Bold, $px, (New-Object System.Drawing.PointF 0, 0), [System.Drawing.StringFormat]::GenericTypographic)
  $bb = $path.GetBounds()
  $m = New-Object System.Drawing.Drawing2D.Matrix
  $m.Translate([single]($x + ($w - $bb.Width) / 2 - $bb.X), [single]($y + ($h - $bb.Height) / 2 - $bb.Y))
  $path.Transform($m)
  $g.FillPath((Br $col), $path)
}

function New-Icon([string]$name, [int]$w, [int]$h, [scriptblock]$draw) {
  $b = New-Object System.Drawing.Bitmap ($w * $S), ($h * $S), ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($b)
  $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.CompositingQuality = 'HighQuality'
  $g.Clear([System.Drawing.Color]::Transparent)
  $g.ScaleTransform($S, $S)
  & $draw $g
  $g.Dispose()
  $b.Save((Join-Path $outDir "hd_$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
  $b.Dispose()
}

# ---------- Bausteine ----------
function GreenBase($g, [single]$w, [single]$h) {
  $p = RRPath 0.6 0.6 ($w - 1.2) ($h - 1.2) 2.6
  $g.FillPath((VGrad 0 $h '#3EDB3E' '#00A000'), $p)
  $g.DrawPath((Pn '#005A00' 1.1), $p)
  $hl = RRPath 2 1.8 ($w - 4) 4 1.6
  $g.FillPath((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, 255, 255, 255))), $hl)
}
$symFill = Br '#FFFFFF'
$symPen = Pn '#0B4A0B' 0.9

function Floppy($g, [string]$label, [single]$px) {
  Poly $g @(1, 1, 27, 1, 27, 27, 3.2, 27, 1, 24.8) (VGrad 0 28 '#6F9AD8' '#3F6AAE') (Pn '#1B335E' 1.1)
  $g.FillRectangle((Br '#FFFFFF'), 4.2, 1.6, 19.6, 11.2)
  $g.FillRectangle((Br '#EE3B3B'), 4.2, 1.6, 19.6, 2.4)
  $g.DrawRectangle((Pn '#1B335E' 0.6), 4.2, 1.6, 19.6, 11.2)
  TextC $g $label $px 4.2 3.6 19.6 9.4 '#111111'
  $g.FillRectangle((HGrad 7 22 '#A9A9A9' '#F4F4F4'), 7, 16.2, 15, 10)
  $g.DrawRectangle((Pn '#2E2E2E' 0.8), 7, 16.2, 15, 10)
  $g.FillRectangle((Br '#2F5FA8'), 9, 18.2, 3.4, 6)
}

function Folder($g, [bool]$withMu) {
  Poly $g @(1, 2.2, 9.2, 2.2, 11.4, 4.4, 23.6, 4.4, 23.6, 21.6, 1, 21.6) (VGrad 2 22 '#F2DE2A' '#C9B400') (Pn '#5E4E00' 1)
  Poly $g @(5.2, 9.2, 26.4, 9.2, 23.2, 21.6, 1, 21.6) (VGrad 9 22 '#FFF45A' '#F2D600') (Pn '#5E4E00' 1)
  if ($withMu) { TextC $g $MU 10 11 10.5 12 11 '#1A1A1A' }
}

function Gear($g, [single]$cx, [single]$cy, [single]$ro, [single]$ri, [int]$n, [string]$fill, [string]$edge) {
  $pts = New-Object System.Collections.ArrayList
  for ($k = 0; $k -lt $n; $k++) {
    $a = 2 * [math]::PI * $k / $n; $s = [math]::PI / $n
    foreach ($pair in @(@($ri, -0.55), @($ro, -0.32), @($ro, 0.32), @($ri, 0.55))) {
      $ang = $a + $pair[1] * $s * 2
      [void]$pts.Add($cx + $pair[0] * [math]::Cos($ang)); [void]$pts.Add($cy + $pair[0] * [math]::Sin($ang))
    }
  }
  Poly $g $pts (Br $fill) (Pn $edge 0.8)
  $g.FillEllipse((Br '#FFFFFF'), $cx - 2.4, $cy - 2.4, 4.8, 4.8)
  $g.DrawEllipse((Pn $edge 0.7), $cx - 2.4, $cy - 2.4, 4.8, 4.8)
  $g.FillEllipse((Br '#111111'), $cx - 1.1, $cy - 1.1, 2.2, 2.2)
}

# ---------- Icons ----------
New-Icon 'pb_macro_step' 28 26 { param($g) GreenBase $g 28 26; Poly $g @(8, 4.5, 21.5, 13, 8, 21.5) $symFill $symPen }
New-Icon 'pb_macro_run' 28 26 { param($g) GreenBase $g 28 26; Poly $g @(4.5, 4.5, 14, 13, 4.5, 21.5) $symFill $symPen; Poly $g @(14, 4.5, 23.5, 13, 14, 21.5) $symFill $symPen }
New-Icon 'pb_macro_pause' 28 26 { param($g) GreenBase $g 28 26; $g.FillRectangle($symFill, 6.5, 4.5, 5.5, 17); $g.DrawRectangle($symPen, 6.5, 4.5, 5.5, 17); $g.FillRectangle($symFill, 16, 4.5, 5.5, 17); $g.DrawRectangle($symPen, 16, 4.5, 5.5, 17) }
New-Icon 'pb_macro_reset' 28 26 { param($g) GreenBase $g 28 26; $g.FillRectangle($symFill, 6, 3.2, 3.6, 13.5); $g.DrawRectangle($symPen, 6, 3.2, 3.6, 13.5); Poly $g @(22.5, 3.2, 11, 10, 22.5, 16.8) $symFill $symPen; TextC $g 'Reset' 7.2 1 16.6 26 9 '#0A2A0A' }
New-Icon 'pb_microstep' 28 26 { param($g) GreenBase $g 28 26; Poly $g @(6, 3.5, 19.5, 12, 6, 20.5) $symFill $symPen; TextC $g $MU 12 16 11 11 14 '#0A2A0A' }

New-Icon 'bb_LoadRAM' 27 23 { param($g) Folder $g $false }
New-Icon 'bb_LOAD_MPM' 27 23 { param($g) Folder $g $true }

New-Icon 'pb_saveram' 28 28 { param($g) Floppy $g 'RAM' 7.4 }
New-Icon 'pb_saveram_bon' 28 28 { param($g) Floppy $g 'BON' 7.4 }
New-Icon 'bb_SAVE_MPM' 28 28 { param($g) Floppy $g $MU 11 }

New-Icon 'pb_New' 25 27 { param($g)
  Poly $g @(1.5, 1, 21, 1, 21, 22, 16.5, 26, 1.5, 26) (VGrad 0 27 '#FFFFFF' '#E9E9E9') (Pn '#6A6A6A' 0.9)
  Poly $g @(16.5, 26, 16.5, 22, 21, 22) (Br '#C8C8C8') (Pn '#6A6A6A' 0.8)
  $pts = New-Object System.Collections.ArrayList
  for ($k = 0; $k -lt 16; $k++) { $r = if ($k % 2 -eq 0) { 5.2 } else { 2.1 }; $a = [math]::PI * 2 * $k / 16 - [math]::PI / 2; [void]$pts.Add(19.2 + $r * [math]::Cos($a)); [void]$pts.Add(5.6 + $r * [math]::Sin($a)) }
  Poly $g $pts (Br '#FFE21A') (Pn '#B07A00' 0.7)
}

New-Icon 'bb_Makro' 32 25 { param($g)
  $g.DrawLine((Pn '#111111' 1.1), 5, 24, 27, 24)
  foreach ($cx in 5.2, 26.8) { $g.FillEllipse((Br '#FFFFFF'), $cx - 4.2, 15.6, 8.4, 8.4); $g.DrawEllipse((Pn '#111111' 1.1), $cx - 4.2, 15.6, 8.4, 8.4); $g.FillEllipse((Br '#111111'), $cx - 1.1, 18.7, 2.2, 2.2) }
  Poly $g @(13.4, 0.6, 18.6, 0.6, 18.6, 10.5, 22.6, 10.5, 16, 20.5, 9.4, 10.5, 13.4, 10.5) (VGrad 0 20 '#FF4A4A' '#C80000') (Pn '#6A0000' 0.9)
}

New-Icon 'bb_Options' 32 29 { param($g)
  # Schraubenschluessel (diagonal unten links -> oben rechts)
  $g.DrawLine((New-Object System.Drawing.Pen (C '#3A3A3A'), 4.6), 7, 23, 24.5, 6.5)
  $g.DrawLine((New-Object System.Drawing.Pen (C '#B9B9B9'), 3.0), 7, 23, 24.5, 6.5)
  foreach ($head in @(@(25.6, 5.4, -43), @(5.8, 23.8, 137))) {
    $st = $g.Save(); $g.TranslateTransform($head[0], $head[1]); $g.RotateTransform($head[2])
    $ring = New-Object System.Drawing.Drawing2D.GraphicsPath; $ring.AddEllipse(-4.8, -4.8, 9.6, 9.6)
    $reg = New-Object System.Drawing.Region $ring; $reg.Exclude((New-Object System.Drawing.RectangleF -0.5, -1.7, 6, 3.4))
    $g.FillRegion((Br '#3A3A3A'), $reg)
    $ring2 = New-Object System.Drawing.Drawing2D.GraphicsPath; $ring2.AddEllipse(-4.0, -4.0, 8.0, 8.0)
    $reg2 = New-Object System.Drawing.Region $ring2; $reg2.Exclude((New-Object System.Drawing.RectangleF -1.3, -2.5, 7, 5.0))
    $g.FillRegion((Br '#B9B9B9'), $reg2)
    $g.Restore($st)
  }
  # Schraubendreher (oben links -> unten rechts)
  $g.DrawLine((New-Object System.Drawing.Pen (C '#3A3A3A'), 2.6), 3.5, 3, 16.5, 15.5)
  $g.DrawLine((New-Object System.Drawing.Pen (C '#C8C8C8'), 1.4), 3.5, 3, 16.5, 15.5)
  $hp = New-Object System.Drawing.Pen (C '#0A1A66'), 7.0; $hp.StartCap = 'Round'; $hp.EndCap = 'Round'
  $g.DrawLine($hp, 17.5, 16.5, 27.5, 26)
  $hp2 = New-Object System.Drawing.Pen (C '#2450E8'), 5.4; $hp2.StartCap = 'Round'; $hp2.EndCap = 'Round'
  $g.DrawLine($hp2, 17.5, 16.5, 27.5, 26)
  $hp3 = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(150, 180, 200, 255)), 1.2; $hp3.StartCap = 'Round'; $hp3.EndCap = 'Round'
  $g.DrawLine($hp3, 17.6, 15.2, 26.4, 23.6)
}

New-Icon 'BitBtn2' 61 32 { param($g)
  TextC $g 'Ctrl' 10 25.5 0 17 10 '#111111'
  Gear $g 52.2 11.2 9.2 6.6 10 '#1838F0' '#00106E'
  Gear $g 37.2 22.4 9.4 6.8 10 '#EE1A1A' '#6E0000'
}

# ---------- Programm-Icon (Prozessor-Chip mit "J") ----------
function Draw-AppIcon([int]$size) {
  $b = New-Object System.Drawing.Bitmap $size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($b)
  $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.CompositingQuality = 'HighQuality'
  $g.Clear([System.Drawing.Color]::Transparent)
  $k = $size / 256.0; $g.ScaleTransform($k, $k)
  $tile = RRPath 8 8 240 240 48
  $g.FillPath((VGrad 8 248 '#3F7CCB' '#1A3A6E'), $tile)
  $g.DrawPath((Pn '#102748' 4), $tile)
  $pins = if ($size -le 24) { 3 } else { 4 }
  $pinW = if ($size -le 24) { 22 } else { 16 }
  for ($i = 0; $i -lt $pins; $i++) {
    $p = 76 + (104 - $pinW) * ($i + 0.5) / $pins + 0 * $i
    $p = 76 + (104 / $pins) * ($i + 0.5) - $pinW / 2
    foreach ($r in @(@($p, 34, $pinW, 34), @($p, 188, $pinW, 34), @(34, $p, 34, $pinW), @(188, $p, 34, $pinW))) {
      $g.FillRectangle((Br '#00FF81'), [single]$r[0], [single]$r[1], [single]$r[2], [single]$r[3])
      $g.DrawRectangle((Pn '#0B5E36' 3), [single]$r[0], [single]$r[1], [single]$r[2], [single]$r[3])
    }
  }
  $chip = RRPath 62 62 132 132 14
  $g.FillPath((VGrad 62 194 '#F2F2F2' '#A9A9A9'), $chip)
  $g.DrawPath((Pn '#202020' 6), $chip)
  TextC $g 'J' 118 62 66 132 132 '#1A3A6E'
  $g.Dispose()
  return $b
}

function Get-DibBytes([System.Drawing.Bitmap]$bmp) {
  $w = $bmp.Width; $h = $bmp.Height
  $ms = New-Object System.IO.MemoryStream; $bw = New-Object System.IO.BinaryWriter $ms
  $maskRow = [int]([math]::Ceiling($w / 32.0) * 4)
  $bw.Write([int]40); $bw.Write([int]$w); $bw.Write([int]($h * 2)); $bw.Write([int16]1); $bw.Write([int16]32)
  $bw.Write([int]0); $bw.Write([int]($w * $h * 4 + $maskRow * $h)); $bw.Write([int]0); $bw.Write([int]0); $bw.Write([int]0); $bw.Write([int]0)
  for ($y = $h - 1; $y -ge 0; $y--) { for ($x = 0; $x -lt $w; $x++) { $c = $bmp.GetPixel($x, $y); $bw.Write([byte]$c.B); $bw.Write([byte]$c.G); $bw.Write([byte]$c.R); $bw.Write([byte]$c.A) } }
  $bw.Write((New-Object byte[] ($maskRow * $h)))
  $bw.Flush(); $ms.ToArray()
}

$sizes = 16, 24, 32, 48, 64, 256
$images = @()
foreach ($sz in $sizes) {
  $bmp = Draw-AppIcon $sz
  if ($sz -eq 256) { $ms = New-Object System.IO.MemoryStream; $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $data = $ms.ToArray(); $bmp.Save((Join-Path $outDir 'johnny_icon_256.png')) }
  else { $data = Get-DibBytes $bmp }
  $images += , @($sz, $data); $bmp.Dispose()
}
$fs = [System.IO.File]::Create((Join-Path $outDir 'johnny.ico')); $bw = New-Object System.IO.BinaryWriter $fs
$bw.Write([int16]0); $bw.Write([int16]1); $bw.Write([int16]$images.Count)
$offset = 6 + 16 * $images.Count
foreach ($im in $images) {
  $sz = $im[0]; $len = $im[1].Length; $d = if ($sz -ge 256) { 0 } else { $sz }
  $bw.Write([byte]$d); $bw.Write([byte]$d); $bw.Write([byte]0); $bw.Write([byte]0); $bw.Write([int16]1); $bw.Write([int16]32); $bw.Write([int]$len); $bw.Write([int]$offset)
  $offset += $len
}
foreach ($im in $images) { $bw.Write([byte[]]$im[1]) }
$bw.Close()
'Icons erzeugt.'

