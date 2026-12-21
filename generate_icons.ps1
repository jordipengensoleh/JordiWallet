Add-Type -AssemblyName System.Drawing

function Generate-Icon($size, $path) {
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

    $rect = New-Object System.Drawing.Rectangle 0, 0, $size, $size
    $c1 = [System.Drawing.Color]::FromArgb(249, 115, 22)
    $c2 = [System.Drawing.Color]::FromArgb(15, 23, 42)
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, $c1, $c2, 45.0
    $g.FillRectangle($brush, $rect)

    $penColor = [System.Drawing.Color]::White
    $penWidth = [Math]::Max(2, [int]($size * 0.05))
    $pen = New-Object System.Drawing.Pen $penColor, $penWidth

    $wX = [int]($size * 0.18)
    $wY = [int]($size * 0.28)
    $wW = [int]($size * 0.64)
    $wH = [int]($size * 0.46)
    $g.DrawRectangle($pen, $wX, $wY, $wW, $wH)

    $gold = [System.Drawing.Color]::FromArgb(250, 204, 21)
    $flapPen = New-Object System.Drawing.Pen $gold, $penWidth
    $g.DrawLine($flapPen, $wX, [int]($wY + $wH * 0.4), [int]($wX + $wW * 0.5), [int]($wY + $wH * 0.4))

    $claspBrush = New-Object System.Drawing.SolidBrush $gold
    $claspR = [int]($size * 0.1)
    $g.FillEllipse($claspBrush, [int]($wX + $wW * 0.5 - $claspR / 2), [int]($wY + $wH * 0.4 - $claspR / 2), $claspR, $claspR)

    $dir = Split-Path -Parent $path
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $brush.Dispose()
    $pen.Dispose()
    $flapPen.Dispose()
    $claspBrush.Dispose()
    $g.Dispose()
    $bmp.Dispose()
}

Generate-Icon 48 'android-src\res\mipmap-mdpi\ic_launcher.png'
Generate-Icon 72 'android-src\res\mipmap-hdpi\ic_launcher.png'
Generate-Icon 96 'android-src\res\mipmap-xhdpi\ic_launcher.png'
Generate-Icon 144 'android-src\res\mipmap-xxhdpi\ic_launcher.png'
Generate-Icon 192 'android-src\res\mipmap-xxxhdpi\ic_launcher.png'
Write-Output "Icons generated successfully."
