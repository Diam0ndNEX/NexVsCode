# Generates the NexVsCode app icon set into NexVsCode/Assets.xcassets/AppIcon.appiconset
# Run from anywhere:  powershell -File tools\make-icon.ps1
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$assetsDir = Join-Path $root 'NexVsCode\Assets.xcassets'
$setDir = Join-Path $assetsDir 'AppIcon.appiconset'
New-Item -ItemType Directory -Force -Path $setDir | Out-Null

# --- Draw the 1024x1024 master -------------------------------------------------
$size = 1024
$bmp = New-Object System.Drawing.Bitmap($size, $size)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

$rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)

# Diagonal gradient: deep navy -> VS Code blue
$brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $rect,
    [System.Drawing.Color]::FromArgb(255, 12, 30, 52),
    [System.Drawing.Color]::FromArgb(255, 20, 110, 200),
    [System.Drawing.Drawing2D.LinearGradientMode]::ForwardDiagonal)
$g.FillRectangle($brush, $rect)

# Soft diagonal shine (drawn before the glyph)
$shine = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $rect,
    [System.Drawing.Color]::FromArgb(40, 255, 255, 255),
    [System.Drawing.Color]::FromArgb(0, 255, 255, 255),
    [System.Drawing.Drawing2D.LinearGradientMode]::BackwardDiagonal)
$g.FillRectangle($shine, $rect)

# "</>" code glyph, white, centered
$fontFamily = 'Consolas'
try {
    $installed = (New-Object System.Drawing.Text.InstalledFontCollection).Families |
        ForEach-Object { $_.Name }
    if ($installed -notcontains 'Consolas') { $fontFamily = 'Arial' }
} catch { }
$font = New-Object System.Drawing.Font($fontFamily, 330,
    [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$fmt = New-Object System.Drawing.StringFormat
$fmt.Alignment = [System.Drawing.StringAlignment]::Center
$fmt.LineAlignment = [System.Drawing.StringAlignment]::Center
$textRect = New-Object System.Drawing.RectangleF(0, 0, $size, $size)
$g.DrawString('</>', $font, [System.Drawing.Brushes]::White, $textRect, $fmt)

$g.Dispose()

# --- Export every required size -------------------------------------------------
$sizes = @(
    @{ Name = 'Icon-20.png';       Px = 20 },
    @{ Name = 'Icon-20@2x.png';    Px = 40 },
    @{ Name = 'Icon-20@3x.png';    Px = 60 },
    @{ Name = 'Icon-29.png';       Px = 29 },
    @{ Name = 'Icon-29@2x.png';    Px = 58 },
    @{ Name = 'Icon-29@3x.png';    Px = 87 },
    @{ Name = 'Icon-40.png';       Px = 40 },
    @{ Name = 'Icon-40@2x.png';    Px = 80 },
    @{ Name = 'Icon-40@3x.png';    Px = 120 },
    @{ Name = 'Icon-60@2x.png';    Px = 120 },
    @{ Name = 'Icon-60@3x.png';    Px = 180 },
    @{ Name = 'Icon-76.png';       Px = 76 },
    @{ Name = 'Icon-76@2x.png';    Px = 152 },
    @{ Name = 'Icon-83.5@2x.png';  Px = 167 },
    @{ Name = 'Icon-1024.png';     Px = 1024 }
)

foreach ($entry in $sizes) {
    $px = $entry.Px
    $out = New-Object System.Drawing.Bitmap($px, $px)
    $og = [System.Drawing.Graphics]::FromImage($out)
    $og.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $og.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $og.DrawImage($bmp, 0, 0, $px, $px)
    $og.Dispose()
    $out.Save((Join-Path $setDir $entry.Name), [System.Drawing.Imaging.ImageFormat]::Png)
    $out.Dispose()
    Write-Host ("wrote {0} ({1}px)" -f $entry.Name, $px)
}
$bmp.Dispose()

# --- Contents.json files ----------------------------------------------------------
$appIconJson = @'
{
  "images" : [
    { "filename" : "Icon-20.png", "idiom" : "universal", "platform" : "ios", "scale" : "1x" },
    { "filename" : "Icon-20@2x.png", "idiom" : "universal", "platform" : "ios", "scale" : "2x" },
    { "filename" : "Icon-20@3x.png", "idiom" : "universal", "platform" : "ios", "scale" : "3x" },
    { "filename" : "Icon-29.png", "idiom" : "universal", "platform" : "ios", "scale" : "1x" },
    { "filename" : "Icon-29@2x.png", "idiom" : "universal", "platform" : "ios", "scale" : "2x" },
    { "filename" : "Icon-29@3x.png", "idiom" : "universal", "platform" : "ios", "scale" : "3x" },
    { "filename" : "Icon-40.png", "idiom" : "universal", "platform" : "ios", "scale" : "1x" },
    { "filename" : "Icon-40@2x.png", "idiom" : "universal", "platform" : "ios", "scale" : "2x" },
    { "filename" : "Icon-40@3x.png", "idiom" : "universal", "platform" : "ios", "scale" : "3x" },
    { "filename" : "Icon-60@2x.png", "idiom" : "universal", "platform" : "ios", "scale" : "2x" },
    { "filename" : "Icon-60@3x.png", "idiom" : "universal", "platform" : "ios", "scale" : "3x" },
    { "filename" : "Icon-76.png", "idiom" : "universal", "platform" : "ios", "scale" : "1x" },
    { "filename" : "Icon-76@2x.png", "idiom" : "universal", "platform" : "ios", "scale" : "2x" },
    { "filename" : "Icon-83.5@2x.png", "idiom" : "universal", "platform" : "ios", "scale" : "2x" },
    { "filename" : "Icon-1024.png", "idiom" : "universal", "platform" : "ios", "scale" : "1x" }
  ],
  "info" : { "author" : "xcode", "version" : 1 }
}
'@
Set-Content -Path (Join-Path $setDir 'Contents.json') -Value $appIconJson -Encoding UTF8

$assetsJson = @'
{
  "info" : { "author" : "xcode", "version" : 1 }
}
'@
Set-Content -Path (Join-Path $assetsDir 'Contents.json') -Value $assetsJson -Encoding UTF8

Write-Host 'Icon set generated.'