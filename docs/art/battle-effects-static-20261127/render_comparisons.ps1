param()
Add-Type -AssemblyName System.Drawing
$root = $PSScriptRoot
$items = Get-Content (Join-Path $root 'layout.json') -Raw | ConvertFrom-Json
$field = [Drawing.Image]::FromFile((Join-Path $root '../projection-2x1-runtime-20261122/projection-2x1.png'))
$font = [Drawing.Font]::new('Segoe UI',12)
$small = [Drawing.Font]::new('Segoe UI',9)
$titleFont = [Drawing.Font]::new('Segoe UI',18)
$white = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(235,237,241))
$muted = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(172,183,196))
$warn = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(240,190,105))
$overview = [Drawing.Bitmap]::new(1080,2220)
$og = [Drawing.Graphics]::FromImage($overview)
$og.Clear([Drawing.Color]::FromArgb(21,25,32))
$og.DrawString('Боевые эффекты: G — ImageGen / PL — PixelLab', $titleFont,$white,12,6)
$row=0
foreach ($group in ($items | Group-Object family)) {
    $sheet = [Drawing.Bitmap]::new(1440,410)
    $g = [Drawing.Graphics]::FromImage($sheet)
    $g.Clear([Drawing.Color]::FromArgb(21,25,32))
    $g.DrawString($group.Group[0].title+' · статичные варианты', $titleFont,$white,12,8)
    $og.DrawString($group.Group[0].title,$font,$white,12,(44+$row*180))
    $col=0
    foreach ($item in $group.Group) {
        $x=12+$col*238
        $g.DrawString($item.id,$font,$white,$x,43)
        $g.DrawString($item.name,$small,$muted,$x,65)
        $img=[Drawing.Image]::FromFile((Join-Path $root $item.source))
        $src=[Drawing.RectangleF]::new([float]$item.src[0],[float]$item.src[1],[float]$item.src[2],[float]$item.src[3])
        $ratio=[Math]::Min(154.0/$item.src[2],130.0/$item.src[3])
        $rawW=$item.src[2]*$ratio; $rawH=$item.src[3]*$ratio
        $g.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.DrawImage($img,[Drawing.RectangleF]::new([float]($x+32+(160-$rawW)/2),[float](88+(130-$rawH)/2),[float]$rawW,[float]$rawH),$src,[Drawing.GraphicsUnit]::Pixel)
        $crop=[Drawing.RectangleF]::new(806,372,160,144)
        $g.DrawImage($field,[Drawing.RectangleF]::new(($x+32),232,160,144),$crop,[Drawing.GraphicsUnit]::Pixel)
        $dest=[Drawing.RectangleF]::new([float]($x+32+$item.dst[0]),[float](232+$item.dst[1]),[float]$item.dst[2],[float]$item.dst[3])
        $g.DrawImage($img,$dest,$src,[Drawing.GraphicsUnit]::Pixel)
        if ($item.caveat) { $g.DrawString('! '+$item.caveat,$small,$warn,[Drawing.RectangleF]::new($x,378,230,30)) }
        $ox=10+$col*178; $oy=67+$row*180
        $og.DrawImage($field,[Drawing.RectangleF]::new($ox,$oy,160,144),$crop,[Drawing.GraphicsUnit]::Pixel)
        $og.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $og.DrawImage($img,[Drawing.RectangleF]::new([float]($ox+$item.dst[0]),[float]($oy+$item.dst[1]),[float]$item.dst[2],[float]$item.dst[3]),$src,[Drawing.GraphicsUnit]::Pixel)
        $og.DrawString(($item.provider+$item.variant),$small,$white,$ox,($oy+144))
        $img.Dispose()
        $col++
    }
    $sheet.Save((Join-Path $root ($group.Name+'-comparison.png')),[Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose();$sheet.Dispose()
    $row++
}
$overview.Save((Join-Path $root 'overview.png'),[Drawing.Imaging.ImageFormat]::Png)
$og.Dispose();$overview.Dispose();$field.Dispose();$font.Dispose();$small.Dispose();$titleFont.Dispose();$white.Dispose();$muted.Dispose();$warn.Dispose()
Write-Output 'Rendered 12 comparison sheets and overview; source PNGs unchanged'

