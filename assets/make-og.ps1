# Generates assets/og.png (1200x630) for the GitHub / OpenGraph card.
# Run: powershell -ExecutionPolicy Bypass -File assets/make-og.ps1
Add-Type -AssemblyName System.Drawing

$w = 1200; $h = 630
$bmp = New-Object System.Drawing.Bitmap($w, $h)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAliasGridFit'

# background
$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(7, 9, 13))), 0, 0, $w, $h)
$glow = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Rectangle(0, 0, $w, $h)),
    [System.Drawing.Color]::FromArgb(46, 88, 166, 255),
    [System.Drawing.Color]::FromArgb(0, 7, 9, 13), 35)
$g.FillRectangle($glow, 0, 0, $w, $h)
$g.DrawRectangle((New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(31, 41, 55), 2)), 1, 1, $w - 2, $h - 2)

# wordmark
$fXeno = New-Object System.Drawing.Font('Segoe UI', 96, [System.Drawing.FontStyle]::Bold)
$g.DrawString('XENO', $fXeno, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(230, 237, 243))), 70, 90)

# tagline
$fTag = New-Object System.Drawing.Font('Consolas', 22)
$g.DrawString('bit-exact lossless codec - exact search - compressed FS', $fTag, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(139, 148, 158))), 76, 230)
$g.DrawString('memcmp == 0 or it is not claimed.', $fTag, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(63, 185, 80))), 76, 268)

# stats
$stats = @(
    @('117.83x', 'raw video, bit-exact', '#3fb950'),
    @('2.47x', 'text, bit-exact', '#58a6ff'),
    @('66.53%', 'BF16 weights, memcmp=OK', '#d2a8ff'),
    @('-33.7%', '35B checkpoint*', '#3fb950')
)
$fNum = New-Object System.Drawing.Font('Consolas', 34, [System.Drawing.FontStyle]::Bold)
$fLbl = New-Object System.Drawing.Font('Consolas', 14)
$x = 76
foreach ($s in $stats) {
    $c = [System.Drawing.ColorTranslator]::FromHtml($s[2])
    $g.DrawString($s[0], $fNum, (New-Object System.Drawing.SolidBrush($c)), $x, 400)
    $g.DrawString($s[1], $fLbl, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(139, 148, 158))), $x, 456)
    $x += 285
}

$g.DrawString('* documented in the repos, not reproduced here', $fLbl, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(110, 118, 129))), 76, 540)

$bmp.Save((Join-Path $PSScriptRoot 'og.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Host "og.png written"
