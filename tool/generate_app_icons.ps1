# Generates saffron TDB Shuttle launcher icons for iOS, Android, and web.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$brandDir = Join-Path $root 'assets\branding'
New-Item -ItemType Directory -Force -Path $brandDir | Out-Null

function New-Canvas([int]$size, [bool]$transparent) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  if ($transparent) {
    $g.Clear([System.Drawing.Color]::Transparent)
  } else {
    $g.Clear([System.Drawing.Color]::FromArgb(255, 180, 83, 9))
  }
  return @{ Bitmap = $bmp; Graphics = $g }
}

function Save-Png($bitmap, [string]$path, [bool]$opaque) {
  $dir = Split-Path -Parent $path
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  if ($opaque) {
    $flat = New-Object System.Drawing.Bitmap $bitmap.Width, $bitmap.Height, ([System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $g = [System.Drawing.Graphics]::FromImage($flat)
    $g.Clear([System.Drawing.Color]::FromArgb(255, 180, 83, 9))
    $g.DrawImage($bitmap, 0, 0, $bitmap.Width, $bitmap.Height)
    $flat.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $flat.Dispose()
  } else {
    $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  }
}

function Draw-Mark($g, [int]$size, [System.Drawing.Color]$fill, [double]$scale) {
  $cx = $size / 2.0
  $cy = $size / 2.0
  $unit = $size * $scale

  $brush = New-Object System.Drawing.SolidBrush $fill
  $wheel = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb($fill.A, [Math]::Max(0, $fill.R - 40), [Math]::Max(0, $fill.G - 20), [Math]::Max(0, $fill.B - 4)))

  # Temple gopuram
  $temple = New-Object System.Drawing.Drawing2D.GraphicsPath
  $temple.AddPolygon(@(
    (New-Object System.Drawing.PointF ($cx), ($cy - $unit * 0.46)),
    (New-Object System.Drawing.PointF ($cx + $unit * 0.10), ($cy - $unit * 0.30)),
    (New-Object System.Drawing.PointF ($cx + $unit * 0.16), ($cy - $unit * 0.30)),
    (New-Object System.Drawing.PointF ($cx + $unit * 0.16), ($cy - $unit * 0.18)),
    (New-Object System.Drawing.PointF ($cx - $unit * 0.16), ($cy - $unit * 0.18)),
    (New-Object System.Drawing.PointF ($cx - $unit * 0.16), ($cy - $unit * 0.30)),
    (New-Object System.Drawing.PointF ($cx - $unit * 0.10), ($cy - $unit * 0.30))
  ))
  $g.FillPath($brush, $temple)

  # Shuttle body
  $body = New-Object System.Drawing.RectangleF ($cx - $unit * 0.34), ($cy - $unit * 0.12), ($unit * 0.68), ($unit * 0.30)
  $radius = [Math]::Max(4, $unit * 0.06)
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddArc($body.X, $body.Y, $radius * 2, $radius * 2, 180, 90)
  $path.AddArc($body.Right - $radius * 2, $body.Y, $radius * 2, $radius * 2, 270, 90)
  $path.AddArc($body.Right - $radius * 2, $body.Bottom - $radius * 2, $radius * 2, $radius * 2, 0, 90)
  $path.AddArc($body.X, $body.Bottom - $radius * 2, $radius * 2, $radius * 2, 90, 90)
  $path.CloseFigure()
  $g.FillPath($brush, $path)

  # Windshield cut using destination - draw saffron/transparent windows as darker? Keep simple cream windows by overlaying background later.
  $windowBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 180, 83, 9))
  if ($fill.A -lt 255 -or $fill.R -gt 240) {
    # Foreground/monochrome: punch windows by drawing nothing; use destination overlay after.
  }

  $wheelSize = $unit * 0.12
  $g.FillEllipse($brush, ($cx - $unit * 0.22), ($cy + $unit * 0.14), $wheelSize, $wheelSize)
  $g.FillEllipse($brush, ($cx + $unit * 0.10), ($cy + $unit * 0.14), $wheelSize, $wheelSize)

  $brush.Dispose()
  $wheel.Dispose()
  $windowBrush.Dispose()
  $temple.Dispose()
  $path.Dispose()
}

function Draw-Windows($g, [int]$size, [System.Drawing.Color]$cut, [double]$scale) {
  $cx = $size / 2.0
  $cy = $size / 2.0
  $unit = $size * $scale
  $brush = New-Object System.Drawing.SolidBrush $cut
  $g.FillRectangle($brush, ($cx - $unit * 0.26), ($cy - $unit * 0.06), ($unit * 0.16), ($unit * 0.12))
  $g.FillRectangle($brush, ($cx - $unit * 0.06), ($cy - $unit * 0.06), ($unit * 0.16), ($unit * 0.12))
  $g.FillRectangle($brush, ($cx + $unit * 0.14), ($cy - $unit * 0.06), ($unit * 0.12), ($unit * 0.12))
  $hub = New-Object System.Drawing.SolidBrush $cut
  $wheelSize = $unit * 0.12
  $hubSize = $unit * 0.05
  $g.FillEllipse($hub, ($cx - $unit * 0.22 + ($wheelSize - $hubSize) / 2), ($cy + $unit * 0.14 + ($wheelSize - $hubSize) / 2), $hubSize, $hubSize)
  $g.FillEllipse($hub, ($cx + $unit * 0.10 + ($wheelSize - $hubSize) / 2), ($cy + $unit * 0.14 + ($wheelSize - $hubSize) / 2), $hubSize, $hubSize)
  $brush.Dispose()
  $hub.Dispose()
}

function New-FullIcon([int]$size) {
  $c = New-Canvas $size $false
  $g = $c.Graphics
  $wash = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 194, 98, 16))
  $g.FillEllipse($wash, ($size * 0.12), ($size * 0.12), ($size * 0.76), ($size * 0.76))
  $wash.Dispose()
  Draw-Mark $g $size ([System.Drawing.Color]::FromArgb(255, 255, 247, 237)) 0.78
  Draw-Windows $g $size ([System.Drawing.Color]::FromArgb(255, 180, 83, 9)) 0.78
  $g.Dispose()
  return $c.Bitmap
}

function New-Foreground([int]$size, [System.Drawing.Color]$fill, [bool]$cutWindows) {
  $c = New-Canvas $size $true
  Draw-Mark $c.Graphics $size $fill 0.52
  if ($cutWindows) {
    # Punch windows/hubs to transparent for adaptive foreground.
    $c.Graphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
    Draw-Windows $c.Graphics $size ([System.Drawing.Color]::Transparent) 0.52
  }
  $c.Graphics.Dispose()
  return $c.Bitmap
}

function Resize-Bitmap($src, [int]$size, [bool]$transparent) {
  $c = New-Canvas $size $transparent
  if (-not $transparent) {
    $c.Graphics.Clear([System.Drawing.Color]::FromArgb(255, 180, 83, 9))
  }
  $c.Graphics.DrawImage($src, 0, 0, $size, $size)
  $c.Graphics.Dispose()
  return $c.Bitmap
}

$master = New-FullIcon 1024
Save-Png $master (Join-Path $brandDir 'app_icon_1024.png') $true

$fgMaster = New-Foreground 1024 ([System.Drawing.Color]::FromArgb(255, 255, 247, 237)) $true
Save-Png $fgMaster (Join-Path $brandDir 'app_icon_foreground.png') $false

$monoMaster = New-Foreground 1024 ([System.Drawing.Color]::FromArgb(255, 255, 255, 255)) $true
Save-Png $monoMaster (Join-Path $brandDir 'app_icon_monochrome.png') $false

$bg = New-Object System.Drawing.Bitmap 1024, 1024, ([System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$bgG = [System.Drawing.Graphics]::FromImage($bg)
$bgG.Clear([System.Drawing.Color]::FromArgb(255, 180, 83, 9))
$bgG.Dispose()
Save-Png $bg (Join-Path $brandDir 'app_icon_background.png') $true

# iOS AppIcon.appiconset
$ios = Join-Path $root 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
$iosSizes = @{
  'Icon-App-20x20@1x.png' = 20
  'Icon-App-20x20@2x.png' = 40
  'Icon-App-20x20@3x.png' = 60
  'Icon-App-29x29@1x.png' = 29
  'Icon-App-29x29@2x.png' = 58
  'Icon-App-29x29@3x.png' = 87
  'Icon-App-40x40@1x.png' = 40
  'Icon-App-40x40@2x.png' = 80
  'Icon-App-40x40@3x.png' = 120
  'Icon-App-60x60@2x.png' = 120
  'Icon-App-60x60@3x.png' = 180
  'Icon-App-76x76@1x.png' = 76
  'Icon-App-76x76@2x.png' = 152
  'Icon-App-83.5x83.5@2x.png' = 167
  'Icon-App-1024x1024@1x.png' = 1024
}
foreach ($name in $iosSizes.Keys) {
  $resized = Resize-Bitmap $master $iosSizes[$name] $false
  Save-Png $resized (Join-Path $ios $name) $true
  $resized.Dispose()
}

# Android legacy + adaptive layers
$androidDensities = @{
  'mipmap-mdpi' = @{ launcher = 48; adaptive = 108 }
  'mipmap-hdpi' = @{ launcher = 72; adaptive = 162 }
  'mipmap-xhdpi' = @{ launcher = 96; adaptive = 216 }
  'mipmap-xxhdpi' = @{ launcher = 144; adaptive = 324 }
  'mipmap-xxxhdpi' = @{ launcher = 192; adaptive = 432 }
}
foreach ($folder in $androidDensities.Keys) {
  $dir = Join-Path $root "android\app\src\main\res\$folder"
  $legacy = Resize-Bitmap $master $androidDensities[$folder].launcher $false
  Save-Png $legacy (Join-Path $dir 'ic_launcher.png') $true
  Save-Png $legacy (Join-Path $dir 'ic_launcher_round.png') $true
  $legacy.Dispose()

  $fg = Resize-Bitmap $fgMaster $androidDensities[$folder].adaptive $true
  Save-Png $fg (Join-Path $dir 'ic_launcher_foreground.png') $false
  $fg.Dispose()

  $mono = Resize-Bitmap $monoMaster $androidDensities[$folder].adaptive $true
  Save-Png $mono (Join-Path $dir 'ic_launcher_monochrome.png') $false
  $mono.Dispose()
}

# Web
$web = Join-Path $root 'web'
$webIcons = Join-Path $web 'icons'
foreach ($pair in @(@{ n = 'Icon-192.png'; s = 192 }, @{ n = 'Icon-512.png'; s = 512 }, @{ n = 'Icon-maskable-192.png'; s = 192 }, @{ n = 'Icon-maskable-512.png'; s = 512 })) {
  $resized = Resize-Bitmap $master $pair.s $false
  Save-Png $resized (Join-Path $webIcons $pair.n) $true
  $resized.Dispose()
}
$fav = Resize-Bitmap $master 32 $false
Save-Png $fav (Join-Path $web 'favicon.png') $true
$fav.Dispose()

$master.Dispose()
$fgMaster.Dispose()
$monoMaster.Dispose()
$bg.Dispose()

Write-Host 'Generated saffron app icons.'
