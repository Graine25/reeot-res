# Draws the pictures for the screens of mods, packages\screen_icons.png. They are white, and the mod
# gives them their colours. ReeotIcon in the interface for mods has their order.
#
#   tools\screen_icons.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$out = Join-Path (Split-Path $PSScriptRoot) 'packages\screen_icons.png'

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
function Add-Shape($g, [single[]] $numbers) {
  # With round corners, from a line around it.
  $points = New-Points $numbers
  $g.FillPolygon($brush, $points)
  $g.DrawPolygon((New-Line 8), $points)
}

$pen = New-Line 10

$icons = @(
  { $g.FillRectangle($brush, -8, -8, 144, 144) },
  { $g.FillEllipse($brush, 0, 0, 256, 256) },
  { $g.FillEllipse($brush, 8, 8, 112, 112) },
  { Add-Shape $g 42, 28, 42, 100, 100, 64 },  # play
  { # pause
    $g.FillPath($brush, (New-Round 34 26 20 76 6))
    $g.FillPath($brush, (New-Round 74 26 20 76 6))
  },
  { $g.FillPath($brush, (New-Round 32 32 64 64 8)) },  # stop
  { # previous
    Add-Shape $g 94, 32, 94, 96, 50, 64
    $g.FillPath($brush, (New-Round 28 28 13 72 5))
  },
  { # next
    Add-Shape $g 34, 32, 34, 96, 78, 64
    $g.FillPath($brush, (New-Round 87 28 13 72 5))
  },
  { # lock
    $g.DrawArc($pen, 42, 20, 44, 52, 180, 180)
    $g.DrawLine($pen, 42, 46, 42, 60)
    $g.DrawLine($pen, 86, 46, 86, 60)
    $g.FillPath($brush, (New-Round 28 56 72 54 10))
    $g.FillEllipse($hole, 56, 70, 16, 16)
    $g.FillPath($hole, (New-Round 60 78 8 18 3))
  },
  { # unlock
    $g.DrawArc($pen, 42, 8, 44, 52, 180, 180)
    $g.DrawLine($pen, 42, 34, 42, 60)
    $g.FillPath($brush, (New-Round 28 56 72 54 10))
    $g.FillEllipse($hole, 56, 70, 16, 16)
    $g.FillPath($hole, (New-Round 60 78 8 18 3))
  },
  { # orbit: a way around a ball
    $g.FillEllipse($brush, 46, 46, 36, 36)
    $state = $g.Save()
    $g.TranslateTransform(64, 64)
    $g.RotateTransform(-24)
    $g.DrawArc((New-Line 8), -52, -23, 104, 46, 200, 320)
    Add-Shape $g -58, -22, -34, -26, -45, -6
    $g.Restore($state)
  },
  { # free: arrows to all sides
    foreach ($turn in 0, 90, 180, 270) {
      $state = $g.Save()
      $g.TranslateTransform(64, 64)
      $g.RotateTransform($turn)
      $g.DrawLine((New-Line 9), 0, 0, 0, -36)
      Add-Shape $g -11, -36, 11, -36, 0, -50
      $g.Restore($state)
    }
  },
  { $g.DrawLines((New-Line 14), (New-Points 34, 78, 64, 48, 94, 78)) },  # up
  { $g.DrawLines((New-Line 14), (New-Points 34, 50, 64, 80, 94, 50)) },  # down
  { # camera
    $g.FillPath($brush, (New-Round 14 38 100 66 12))
    Add-Shape $g 46, 40, 52, 26, 76, 26, 82, 40
    $g.FillEllipse($hole, 42, 48, 44, 44)
    $g.FillEllipse($brush, 51, 57, 26, 26)
  },
  { # figure: somebody runs
    $g.FillEllipse($brush, 66, 10, 24, 24)
    $body = New-Line 13
    $g.DrawLines($body, (New-Points 72, 46, 60, 74, 82, 88, 74, 114))
    $g.DrawLines($body, (New-Points 60, 74, 48, 94, 24, 94))
    $g.DrawLines($body, (New-Points 70, 46, 48, 44, 38, 62))
    $g.DrawLines($body, (New-Points 72, 48, 84, 64, 102, 62))
  }
)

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

# What can't be seen is white as well, or the edges get dark when the picture shrinks.
$all = New-Object Drawing.Rectangle 0, 0, $sheet.Width, $sheet.Height
$data = $sheet.LockBits($all, 'ReadWrite', 'Format32bppArgb')
$bytes = New-Object byte[] ($data.Stride * $sheet.Height)
[Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $bytes.Length)
for ($i = 0; $i -lt $bytes.Length; $i += 4) { $bytes[$i] = $bytes[$i + 1] = $bytes[$i + 2] = 255 }
[Runtime.InteropServices.Marshal]::Copy($bytes, 0, $data.Scan0, $bytes.Length)
$sheet.UnlockBits($data)
$sheet.Save($out, [Drawing.Imaging.ImageFormat]::Png)