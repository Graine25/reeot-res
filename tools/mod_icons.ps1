# Draws the icons of the mods page, packages\mod_icons.png and mod_plate.png. They are white, and the
# page gives them their colours. The game knows each one by its place.
#
#   tools\mod_icons.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$out = Join-Path (Split-Path $PSScriptRoot) 'packages'

$cell = 128
$fine = 4  # it is drawn this much larger
$white = [Drawing.Color]::White
$brush = New-Object Drawing.SolidBrush $white
$hole = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(0, 255, 255, 255))

function New-Line([single] $width, $color = $white) {
  $pen = New-Object Drawing.Pen $color, $width
  $pen.StartCap = $pen.EndCap = 'Round'
  $pen.LineJoin = 'Round'
  $pen
}
function New-Points([single[]] $numbers) {
  $points = for ($i = 0; $i -lt $numbers.Count; $i += 2) {
    New-Object Drawing.PointF $numbers[$i], $numbers[$i + 1]
  }
  , [Drawing.PointF[]] $points
}
function New-Round([single] $x, [single] $y, [single] $w, [single] $h, [single] $r) {
  $path = New-Object Drawing.Drawing2D.GraphicsPath
  $path.AddArc($x, $y, 2 * $r, 2 * $r, 180, 90)
  $path.AddArc($x + $w - 2 * $r, $y, 2 * $r, 2 * $r, 270, 90)
  $path.AddArc($x + $w - 2 * $r, $y + $h - 2 * $r, 2 * $r, 2 * $r, 0, 90)
  $path.AddArc($x, $y + $h - 2 * $r, 2 * $r, 2 * $r, 90, 90)
  $path.CloseFigure()
  $path
}
function Add-Disc($g, $fill, [single] $x, [single] $y, [single] $r) {
  $g.FillEllipse($fill, $x - $r, $y - $r, 2 * $r, 2 * $r)
}

$pen = New-Line 9
$thin = New-Line 6
$gap = New-Line 7 ([Drawing.Color]::FromArgb(0, 255, 255, 255))

$icons = @(
  { # suit: a mask with a web and two eyes
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $path.AddBezier(64, 12, 100, 12, 108, 42, 102, 68)
    $path.AddBezier(102, 68, 96, 94, 80, 116, 64, 116)
    $path.AddBezier(64, 116, 48, 116, 32, 94, 26, 68)
    $path.AddBezier(26, 68, 20, 42, 28, 12, 64, 12)
    $g.FillPath($brush, $path)
    $thread = New-Line 2.6 ([Drawing.Color]::FromArgb(0, 255, 255, 255))
    foreach ($end in @(64, 8), @(64, 120), @(34, 8), @(94, 8), @(14, 50), @(114, 50), @(34, 112),
                     @(94, 112)) {
      $g.DrawLine($thread, 64, 66, $end[0], $end[1])
    }
    foreach ($size in 14, 28, 42) {
      $g.DrawEllipse($thread, 64 - $size * .85, 66 - $size, $size * 1.7, $size * 2)
    }
    foreach ($side in -1, 1) {
      $rim = New-Object Drawing.Drawing2D.GraphicsPath
      $rim.AddBezier(64 + $side * 3, 80, 64 + $side * 6, 48, 64 + $side * 24, 38, 64 + $side * 38, 39)
      $rim.AddBezier(64 + $side * 38, 39, 64 + $side * 39, 66, 64 + $side * 28, 85, 64 + $side * 3, 80)
      $g.FillPath($brush, $rim)
      $eye = New-Object Drawing.Drawing2D.GraphicsPath
      $eye.AddBezier(64 + $side * 7, 74, 64 + $side * 10, 52, 64 + $side * 24, 44, 64 + $side * 33, 44)
      $eye.AddBezier(64 + $side * 33, 44, 64 + $side * 34, 62, 64 + $side * 26, 78, 64 + $side * 7, 74)
      $g.FillPath($hole, $eye)
    }
  },
  { # textures: a picture
    $g.DrawPath($pen, (New-Round 16 24 96 80 10))
    Add-Disc $g $brush 43 50 9
    $g.FillPolygon($brush, (New-Points 26, 96, 52, 68, 66, 82, 84, 56, 104, 84, 104, 96))
  },
  { # animation: somebody runs
    Add-Disc $g $brush 78 22 12
    $body = New-Line 13
    $g.DrawLines($body, (New-Points 72, 46, 60, 74, 82, 88, 74, 114))
    $g.DrawLines($body, (New-Points 60, 74, 48, 94, 24, 94))
    $g.DrawLines($body, (New-Points 70, 46, 48, 44, 38, 62))
    $g.DrawLines($body, (New-Points 72, 48, 84, 64, 102, 62))
    $g.DrawLine($thin, 10, 42, 28, 42)
    $g.DrawLine($thin, 6, 62, 22, 62)
  },
  { # gameplay: a controller
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $path.AddBezier(36, 32, 50, 30, 50, 38, 64, 38)
    $path.AddBezier(64, 38, 78, 38, 78, 30, 92, 32)
    $path.AddBezier(92, 32, 114, 36, 122, 78, 118, 94)
    $path.AddBezier(118, 94, 114, 108, 100, 104, 88, 84)
    $path.AddLine(88, 84, 40, 84)
    $path.AddBezier(40, 84, 28, 104, 14, 108, 10, 94)
    $path.AddBezier(10, 94, 6, 78, 14, 36, 36, 32)
    $g.FillPath($brush, $path)
    $g.DrawLine($gap, 40, 48, 40, 68)
    $g.DrawLine($gap, 30, 58, 50, 58)
    foreach ($spot in @(88, 48), @(88, 68), @(78, 58), @(98, 58)) { Add-Disc $g $hole $spot[0] $spot[1] 5 }
  },
  { # balance: three sliders
    $row = 30
    foreach ($knob in 84, 42, 70) {
      $g.DrawLine($pen, 18, $row, 110, $row)
      Add-Disc $g $hole $knob $row 17
      Add-Disc $g $brush $knob $row 13
      $row += 34
    }
  },
  { # level: a cube
    $g.DrawPolygon($pen, (New-Points 64, 12, 108, 38, 108, 90, 64, 116, 20, 90, 20, 38))
    $g.DrawLines($pen, (New-Points 20, 38, 64, 64, 108, 38))
    $g.DrawLine($pen, 64, 64, 64, 116)
  },
  { # effects: sparks
    foreach ($star in @(52, 70, 44), @(98, 30, 24), @(100, 98, 16)) {
      $x, $y, $r = $star
      $path = New-Object Drawing.Drawing2D.GraphicsPath
      $path.AddBezier($x, $y - $r, $x + $r * .12, $y - $r * .2, $x + $r * .2, $y - $r * .12, $x + $r, $y)
      $path.AddBezier($x + $r, $y, $x + $r * .2, $y + $r * .12, $x + $r * .12, $y + $r * .2, $x, $y + $r)
      $path.AddBezier($x, $y + $r, $x - $r * .12, $y + $r * .2, $x - $r * .2, $y + $r * .12, $x - $r, $y)
      $path.AddBezier($x - $r, $y, $x - $r * .2, $y - $r * .12, $x - $r * .12, $y - $r * .2, $x, $y - $r)
      $g.FillPath($brush, $path)
    }
  },
  { # language: a globe
    $g.DrawEllipse($pen, 16, 16, 96, 96)
    $g.DrawEllipse($thin, 42, 16, 44, 96)
    $g.DrawLine($thin, 18, 64, 110, 64)
    $g.DrawArc($thin, 8, -32, 112, 74, 40, 100)
    $g.DrawArc($thin, 8, 86, 112, 74, 220, 100)
  },
  { # sound: a speaker
    $g.FillPolygon($brush, (New-Points 14, 48, 36, 48, 64, 22, 64, 106, 36, 80, 14, 80))
    $g.DrawArc($pen, 58, 44, 36, 40, -55, 110)
    $g.DrawArc($pen, 54, 24, 62, 80, -55, 110)
  },
  { # other: a piece of a puzzle
    $g.FillPath($brush, (New-Round 16 40 72 72 8))
    Add-Disc $g $brush 52 32 15
    Add-Disc $g $brush 96 76 15
    Add-Disc $g $hole 16 76 14
    Add-Disc $g $hole 52 114 14
  },
  { # on
    $g.FillPath($brush, (New-Round 14 36 100 56 28))
    Add-Disc $g $hole 86 64 20
  },
  { # off
    $g.DrawPath((New-Line 7), (New-Round 17 39 94 50 25))
    Add-Disc $g $brush 42 64 15
  },
  { # after a restart
    $g.DrawArc((New-Line 11), 30, 30, 68, 68, -20, 290)
    $g.FillPolygon($brush, (New-Points 78, 50, 108, 24, 110, 62))
  },
  { # it can't run
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $path.AddPolygon((New-Points 64, 28, 102, 96, 26, 96))
    $g.FillPath($brush, $path)
    $g.DrawPath((New-Line 14), $path)
    $g.DrawLine((New-Line 9 ([Drawing.Color]::FromArgb(0, 255, 255, 255))), 64, 50, 64, 72)
    Add-Disc $g $hole 64 88 5.5
  },
  { # removed
    $g.DrawLine($pen, 32, 40, 96, 40)
    $g.DrawLines($pen, (New-Points 52, 38, 54, 28, 74, 28, 76, 38))
    $g.DrawLines($pen, (New-Points 39, 42, 44, 100, 84, 100, 89, 42))
    $g.DrawLine($thin, 56, 56, 58, 86)
    $g.DrawLine($thin, 72, 56, 70, 86)
  },
  { # it has settings
    for ($i = 0; $i -lt 8; ++$i) {
      $state = $g.Save()
      $g.TranslateTransform(64, 64)
      $g.RotateTransform(45 * $i)
      $g.FillPolygon($brush, (New-Points -13, -34, -9, -54, 9, -54, 13, -34))
      $g.Restore($state)
    }
    Add-Disc $g $brush 64 64 38
    Add-Disc $g $hole 64 64 16
  }
)

function Save-White([Drawing.Bitmap] $picture, [string] $name) {
  # What can't be seen is white as well, or the edges get dark when the picture shrinks.
  $all = New-Object Drawing.Rectangle 0, 0, $picture.Width, $picture.Height
  $data = $picture.LockBits($all, 'ReadWrite', 'Format32bppArgb')
  $bytes = New-Object byte[] ($data.Stride * $picture.Height)
  [Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $bytes.Length)
  for ($i = 0; $i -lt $bytes.Length; $i += 4) { $bytes[$i] = $bytes[$i + 1] = $bytes[$i + 2] = 255 }
  [Runtime.InteropServices.Marshal]::Copy($bytes, 0, $data.Scan0, $bytes.Length)
  $picture.UnlockBits($data)
  $picture.Save((Join-Path $out $name), [Drawing.Imaging.ImageFormat]::Png)
}

$sheet = New-Object Drawing.Bitmap (4 * $cell), (4 * $cell), 'Format32bppArgb'
$to = [Drawing.Graphics]::FromImage($sheet)
$to.InterpolationMode = 'HighQualityBicubic'
$to.PixelOffsetMode = 'HighQuality'
for ($n = 0; $n -lt $icons.Count; ++$n) {
  $large = New-Object Drawing.Bitmap ($cell * $fine), ($cell * $fine), 'Format32bppArgb'
  $g = [Drawing.Graphics]::FromImage($large)
  $g.CompositingMode = 'SourceCopy'  # so that a hole is one
  $g.ScaleTransform($fine, $fine)
  . $icons[$n]
  $g.Dispose()
  $to.DrawImage($large, ($n % 4) * $cell, [Math]::Floor($n / 4) * $cell, $cell, $cell)
  $large.Dispose()
}
$to.Dispose()
Save-White $sheet 'mod_icons.png'

# Behind the chosen row: a bar at the left, and light that fades to the right.
$plate = New-Object Drawing.Bitmap 256, 64, 'Format32bppArgb'
for ($x = 0; $x -lt 256; ++$x) {
  $alpha = if ($x -lt 4) { 255 } else { [int] (96 * [Math]::Pow(1 - $x / 256, 1.4)) + 14 }
  for ($y = 0; $y -lt 64; ++$y) {
    $plate.SetPixel($x, $y, [Drawing.Color]::FromArgb($alpha, 255, 255, 255))
  }
}
Save-White $plate 'mod_plate.png'
