param([string]$Destination = (Join-Path $PSScriptRoot 'frames'))
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Force $Destination | Out-Null
$path = [Drawing.Drawing2D.GraphicsPath]::new()
$path.AddBezier(0, -72, 48, -71, 78, -36, 68, 12)
$path.AddBezier(68, 12, 55, -9, 26, -23, 5, -17)
$path.AddBezier(5, -17, 27, -32, 12, -58, 0, -72)
$path.CloseFigure()
$wordmark = [Drawing.Font]::new('Segoe UI', 35, [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Pixel)
$textLayout = [Drawing.StringFormat]::new()
$textLayout.Alignment = [Drawing.StringAlignment]::Center
$colorPairs = @(
    @('#f38d86', '#b84272'),
    @('#bdb0ff', '#7453e9'),
    @('#8f8bff', '#3d4bc3')
)
try {
    for ($frame = 1; $frame -le 24; $frame++) {
        # The loader framebuffer expects a truecolor PNG with an alpha channel.
        $image = [Drawing.Bitmap]::new(480, 264, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $graphics = [Drawing.Graphics]::FromImage($image)
        try {
            $graphics.Clear([Drawing.Color]::Black)
            $graphics.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $graphics.TextRenderingHint = [Drawing.Text.TextRenderingHint]::AntiAliasGridFit
            for ($blade = 0; $blade -lt 3; $blade++) {
                $progress = [Math]::Clamp(($frame - 1 - $blade * 1.7) / 17, 0, 1)
                $remaining = [Math]::Pow(1 - $progress, 2.5)
                $angle = -22 + 120 * $blade - 145 * $remaining
                $opacity = [int](255 * [Math]::Min(1, $progress * 2.2))
                if ($opacity -eq 0) { continue }
                $light = [Drawing.Color]::FromArgb($opacity, [Drawing.ColorTranslator]::FromHtml($colorPairs[$blade][0]))
                $dark = [Drawing.Color]::FromArgb($opacity, [Drawing.ColorTranslator]::FromHtml($colorPairs[$blade][1]))
                $brush = [Drawing.Drawing2D.LinearGradientBrush]::new(
                    [Drawing.PointF]::new(5,-65), [Drawing.PointF]::new(71,12), $light, $dark)
                $edge = [Drawing.Pen]::new([Drawing.Color]::FromArgb([int]($opacity * .27), $light), 1.2)
                $previous = $graphics.Save()
                try {
                    $graphics.TranslateTransform(240, 113)
                    $graphics.RotateTransform([float]$angle)
                    $graphics.TranslateTransform(0, [float](-42 * $remaining))
                    $scale = [float](1 - .34 * $remaining)
                    $graphics.ScaleTransform($scale, $scale)
                    $graphics.FillPath($brush, $path)
                    $graphics.DrawPath($edge, $path)
                } finally {
                    $graphics.Restore($previous)
                    $brush.Dispose()
                    $edge.Dispose()
                }
            }
            if ($frame -gt 11) {
                $opacity = [int](245 * [Math]::Min(1, ($frame - 11) / 9))
                $ink = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb($opacity, 248, 246, 255))
                try { $graphics.DrawString('PPS5', $wordmark, $ink, 240, 195, $textLayout) } finally { $ink.Dispose() }
            }
            $image.Save((Join-Path (Resolve-Path $Destination) ('logo-{0:D2}.png' -f $frame)), [Drawing.Imaging.ImageFormat]::Png)
        } finally {
            $graphics.Dispose()
            $image.Dispose()
        }
    }
} finally {
    $path.Dispose()
    $textLayout.Dispose()
    $wordmark.Dispose()
}

