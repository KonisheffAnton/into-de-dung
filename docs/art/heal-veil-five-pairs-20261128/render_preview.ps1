param(
    [string]$Package = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$names = @('Мягкая дымка', 'Крупные пиксельные пятна', 'Живописная завеса', 'Облачная пелена', 'Световая вуаль')
$fieldPath = Join-Path $Package 'references/battlefield.png'
$validationPath = Join-Path $Package 'validation.json'
$outputPath = Join-Path $Package 'comparison.png'
$cellWidth = 320
$sheet = [System.Drawing.Bitmap]::new($cellWidth * 5, 740, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$sheetGraphics = [System.Drawing.Graphics]::FromImage($sheet)
$sheetGraphics.Clear([System.Drawing.Color]::FromArgb(31, 34, 39))
$sheetGraphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
# NearestNeighbor сохраняет чёткие границы кластеров при увеличении снимка в 2 раза.
$sheetGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
$sheetGraphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
$titleFont = [System.Drawing.Font]::new('Arial', 12, [System.Drawing.FontStyle]::Bold)
$labelFont = [System.Drawing.Font]::new('Arial', 9, [System.Drawing.FontStyle]::Regular)
$whiteBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(242, 244, 247))
$mutedBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(178, 185, 194))
$greenBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(168, 219, 175))
$field = [System.Drawing.Bitmap]::new($fieldPath)
$alphaBoundsById = @{}
if (Test-Path -LiteralPath $validationPath) {
    $validation = Get-Content -LiteralPath $validationPath -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($entry in $validation.images) {
        $box = $entry.alpha_bbox_gt8
        if ($null -ne $box -and $box.Count -eq 4) {
            $alphaBoundsById[$entry.id] = [System.Drawing.Rectangle]::new([int]$box[0], [int]$box[1], [int]($box[2] - $box[0]), [int]($box[3] - $box[1]))
        }
    }
}

function Get-AlphaBounds([string]$Id, [System.Drawing.Bitmap]$Bitmap) {
    # Берём уже проверенные alpha bounds, чтобы не сканировать большие PNG по второму разу.
    if ($alphaBoundsById.ContainsKey($Id)) { return $alphaBoundsById[$Id] }
    $left = $Bitmap.Width
    $top = $Bitmap.Height
    $right = -1
    $bottom = -1
    for ($y = 0; $y -lt $Bitmap.Height; $y++) {
        for ($x = 0; $x -lt $Bitmap.Width; $x++) {
            if ($Bitmap.GetPixel($x, $y).A -gt 8) {
                if ($x -lt $left) { $left = $x }
                if ($x -gt $right) { $right = $x }
                if ($y -lt $top) { $top = $y }
                if ($y -gt $bottom) { $bottom = $y }
            }
        }
    }
    if ($right -lt 0) { return $null }
    return [System.Drawing.Rectangle]::new($left, $top, $right - $left + 1, $bottom - $top + 1)
}

function New-FieldPreview([int]$Variant) {
    $preview = [System.Drawing.Bitmap]::new(160, 144, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($preview)
    # Снимок сохраняется буквально; полупрозрачный эффект накладывается отдельным SourceOver.
    $graphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
    $graphics.DrawImage($field, [System.Drawing.Rectangle]::new(0, 0, 160, 144), [System.Drawing.Rectangle]::new(806, 372, 160, 144), [System.Drawing.GraphicsUnit]::Pixel)
    $graphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceOver
    $path = Join-Path $Package "imagegen/G$Variant.png"
    if (Test-Path -LiteralPath $path) {
        $image = [System.Drawing.Bitmap]::new($path)
        $bounds = Get-AlphaBounds "G$Variant" $image
        if ($null -ne $bounds) {
            $fit = [Math]::Min(70.0 / $bounds.Width, 80.0 / $bounds.Height)
            $width = [int][Math]::Round($bounds.Width * $fit)
            $height = [int][Math]::Round($bounds.Height * $fit)
            $destination = [System.Drawing.Rectangle]::new([int](80 - $width / 2), [int](108 - $height), $width, $height)
            $matrix = [System.Drawing.Imaging.ColorMatrix]::new()
            $matrix.Matrix33 = 0.45
            $matrix.Matrix44 = 1
            $attributes = [System.Drawing.Imaging.ImageAttributes]::new()
            $attributes.SetColorMatrix($matrix, [System.Drawing.Imaging.ColorMatrixFlag]::Default, [System.Drawing.Imaging.ColorAdjustType]::Bitmap)
            $graphics.DrawImage($image, $destination, [single]$bounds.X, [single]$bounds.Y, [single]$bounds.Width, [single]$bounds.Height, [System.Drawing.GraphicsUnit]::Pixel, $attributes)
            $attributes.Dispose()
        }
        $image.Dispose()
    }
    $graphics.Dispose()
    return $preview
}

try {
    for ($index = 1; $index -le 5; $index++) {
        $x = ($index - 1) * $cellWidth
        $sheetGraphics.DrawString("G$index · $($names[$index - 1])", $titleFont, $whiteBrush, [single]($x + 10), 10)
        $pngPath = Join-Path $Package "imagegen/G$index.png"
        if (Test-Path -LiteralPath $pngPath) {
            $image = [System.Drawing.Bitmap]::new($pngPath)
            $bounds = Get-AlphaBounds "G$index" $image
            if ($null -ne $bounds) {
                $fit = [Math]::Min(204.0 / $bounds.Width, 204.0 / $bounds.Height)
                $width = [int][Math]::Round($bounds.Width * $fit)
                $height = [int][Math]::Round($bounds.Height * $fit)
                $destination = [System.Drawing.Rectangle]::new([int]($x + ($cellWidth - $width) / 2), [int](42 + (204 - $height) / 2), $width, $height)
                $sheetGraphics.DrawImage($image, $destination, [single]$bounds.X, [single]$bounds.Y, [single]$bounds.Width, [single]$bounds.Height, [System.Drawing.GraphicsUnit]::Pixel)
            }
            $image.Dispose()
        } else {
            $sheetGraphics.DrawString('PNG ожидается', $labelFont, $greenBrush, [single]($x + 12), 135)
        }
        $sheetGraphics.DrawString('Оригинал · альфа PNG не меняется', $labelFont, $mutedBrush, [single]($x + 10), 26)
        $sheetGraphics.DrawString('Поле · слой45% · 1× · 160×144', $labelFont, $mutedBrush, [single]($x + 10), 258)
        $preview = New-FieldPreview $index
        $sheetGraphics.DrawImage($preview, $x + 80, 276, 160, 144)
        $sheetGraphics.DrawString('Поле · слой45% · 2× · 320×288', $labelFont, $mutedBrush, [single]($x + 10), 430)
        $sheetGraphics.DrawImage($preview, $x, 448, 320, 288)
        $preview.Dispose()
    }
    $sheet.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Output "Rendered $outputPath ($($sheet.Width)x$($sheet.Height)); source PNGs are unchanged."
}
finally {
    $field.Dispose()
    $sheetGraphics.Dispose()
    $sheet.Dispose()
    $titleFont.Dispose()
    $labelFont.Dispose()
    $whiteBrush.Dispose()
    $mutedBrush.Dispose()
    $greenBrush.Dispose()
}
