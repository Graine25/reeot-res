# Draws the color wheel of the mods page, packages\color_wheel.png: red at the top, then around with
# the clock, and white in the middle. The game finds the colors by the same rule.
#
#   tools\color_wheel.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$out = Join-Path (Split-Path $PSScriptRoot) 'packages\color_wheel.png'

$size = 512
$radius = 254.0

$bytes = New-Object byte[] (4 * $size * $size)
for ($y = 0; $y -lt $size; ++$y) {
  for ($x = 0; $x -lt $size; ++$x) {
    $right = $x + 0.5 - $size / 2
    $down = $y + 0.5 - $size / 2
    $length = [Math]::Sqrt($right * $right + $down * $down)
    $purity = [Math]::Min($length / $radius, 1.0)
    $sixth = [Math]::Atan2($right, -$down) / [Math]::PI * 3.0
    if ($sixth -lt 0) { $sixth += 6.0 }
    $at = 4 * ($y * $size + $x)
    # Blue, green, red: how far each one is from its own place on the wheel.
    foreach ($place in 4.0, 2.0, 0.0) {
      $way = [Math]::Abs($sixth - $place)
      $way = [Math]::Min($way, 6.0 - $way)
      $part = [Math]::Max(0.0, [Math]::Min(2.0 - $way, 1.0))
      $bytes[$at++] = [byte] [Math]::Round(255.0 * (1.0 - $purity + $purity * $part))
    }
    $bytes[$at] = [byte] [Math]::Round(255.0 * [Math]::Max(0.0, [Math]::Min($radius + 0.5 - $length, 1.0)))
  }
}

$picture = New-Object Drawing.Bitmap $size, $size, 'Format32bppArgb'
$all = New-Object Drawing.Rectangle 0, 0, $size, $size
$data = $picture.LockBits($all, 'WriteOnly', 'Format32bppArgb')
[Runtime.InteropServices.Marshal]::Copy($bytes, 0, $data.Scan0, $bytes.Length)
$picture.UnlockBits($data)
$picture.Save($out, [Drawing.Imaging.ImageFormat]::Png)
