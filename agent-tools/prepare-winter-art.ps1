param(
    [Parameter(Mandatory)] [string] $Objects,
    [Parameter(Mandatory)] [string] $Traveler,
    [Parameter(Mandatory)] [string] $Ground
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$art = Join-Path $PSScriptRoot '../GodotFiles/shattered-star/art'
[void](New-Item -ItemType Directory -Force $art)

function Get-Color($r, $g, $b) {
    [System.Drawing.Color]::FromArgb(255, $r, $g, $b)
}

function Read-Sprite($image, $bounds, $referenceWidth, $referenceHeight, $width, $height) {
    $sprite = [System.Drawing.Bitmap]::new($width, $height)
    $stepX = $image.Width / $referenceWidth
    $stepY = $image.Height / $referenceHeight
    for ($y = 0; $y -lt $height; $y++) {
        for ($x = 0; $x -lt $width; $x++) {
            $sampleX = [int](($bounds[0] + ($x + 0.5) * ($bounds[2] - $bounds[0]) / $width) * $stepX)
            $sampleY = [int](($bounds[1] + ($y + 0.5) * ($bounds[3] - $bounds[1]) / $height) * $stepY)
            $c = $image.GetPixel($sampleX, $sampleY)
            if ($c.A -ge 180) {
                $c = Get-Color ([int][math]::Round($c.R / 12) * 12) ([int][math]::Round($c.G / 12) * 12) ([int][math]::Round($c.B / 12) * 12)
                $sprite.SetPixel($x, $y, $c)
            }
        }
    }
    $sprite
}

$objectsImage = [System.Drawing.Bitmap]::new($Objects)
$propCrops = @(
    @{Name='pine'; Bounds=@(635,32,903,499); W=24; H=42},
    @{Name='spruce'; Bounds=@(1052,67,1468,495); W=38; H=39},
    @{Name='rock'; Bounds=@(161,775,381,923); W=13; H=9},
    @{Name='lantern'; Bounds=@(644,577,891,961); W=17; H=28},
    @{Name='shrub'; Bounds=@(1137,765,1402,933); W=16; H=10}
)
foreach ($prop in $propCrops) {
    $sprite = Read-Sprite $objectsImage $prop.Bounds 1536 1024 $prop.W $prop.H
    $sprite.Save((Join-Path $art ($prop.Name + '.png')))
    $sprite.Dispose()
}

function Get-CoatColor($c, $name) {
    if ($name -eq 'traveler') { return $c }
    if ($c.R -gt 85 -and $c.R -gt $c.G * 1.65 -and $c.G -lt 100) {
        if ($name -eq 'elin') { return Get-Color ([int]($c.R * 0.42)) ([int]($c.R * 0.76)) ([int]($c.R * 0.88)) }
        return Get-Color ([int]($c.R * 0.48)) ([int]($c.R * 0.78)) ([int]($c.R * 0.57))
    }
    if ($c.G -gt 56 -and $c.G -gt $c.B * 1.45 -and [math]::Abs($c.G - $c.R) -lt 28) {
        if ($name -eq 'elin') { return Get-Color ([int]($c.G * 1.82)) ([int]($c.G * 1.24)) ([int]($c.G * 0.64)) }
        return Get-Color ([int]($c.G * 1.51)) ([int]($c.G * 0.76)) ([int]($c.G * 1.24))
    }
    $c
}

$poseImage = [System.Drawing.Bitmap]::new($Traveler)
$poses = @(
    (Read-Sprite $poseImage @(113,102,550,844) 1774 887 14 24),
    (Read-Sprite $poseImage @(680,102,1075,844) 1774 887 13 24),
    (Read-Sprite $poseImage @(1227,102,1659,844) 1774 887 14 24)
)
foreach ($name in 'traveler','elin','mika') {
    $sheet = [System.Drawing.Bitmap]::new(96, 128)
    for ($row = 0; $row -lt 4; $row++) {
        $pose = $poses[($row % 3)]
        if ($row -eq 3) { $pose = $poses[1] }
        for ($column = 0; $column -lt 6; $column++) {
            $swing = @(0,0,-1,0,1,0)[$column]
            for ($y = 0; $y -lt $pose.Height; $y++) {
                for ($x = 0; $x -lt $pose.Width; $x++) {
                    $c = $pose.GetPixel($x, $y)
                    if ($c.A -eq 0) { continue }
                    $sx = $x + 1
                    $sy = $y + 6
                    if ($row -eq 3) { $sx = 14 - $sx }
                    if ($y -lt 20 -and $column -in 1,3,5) { $sy-- }
                    if ($y -ge 20 -and $swing -ne 0) {
                        if ($x -lt $pose.Width / 2) { $sy += $swing } else { $sy -= $swing }
                        if ($row -in 1,3) { $sx += $swing }
                    }
                    $sheet.SetPixel($column * 16 + $sx, $row * 32 + $sy, (Get-CoatColor $c $name))
                }
            }
        }
    }
    $sheet.Save((Join-Path $art ($name + '.png')))
    $sheet.Dispose()
}

$groundImage = [System.Drawing.Bitmap]::new($Ground)
function Read-Ground($x, $y) {
    $groundImage.GetPixel([int]($x * $groundImage.Width / 1774), [int]($y * $groundImage.Height / 887))
}
$snow = Read-Ground 400 400
$snowFleck = Read-Ground 500 386
$dirt = Read-Ground 1180 400
$dirtFleck = Read-Ground 1384 386
$snowRim = Get-Color 192 208 225
$dirtRim = Get-Color 154 119 105
$atlas = [System.Drawing.Bitmap]::new(256, 64)
for ($variant = 0; $variant -lt 4; $variant++) {
    for ($mask = 0; $mask -lt 16; $mask++) {
        for ($y = 0; $y -lt 16; $y++) {
            for ($x = 0; $x -lt 16; $x++) {
                $u = $x / 15
                $v = $y / 15
                $weights = @(((1-$u)*(1-$v)), ($u*(1-$v)), ((1-$u)*$v), ($u*$v))
                $coverage = 0.0
                for ($i = 0; $i -lt 4; $i++) {
                    if ($mask -band (1 -shl $i)) { $coverage += $weights[$i] }
                }
                $roughness = 0.09 * [math]::Sin($x * 0.8 + $y * 0.68 + $variant) * [math]::Sin($u * [math]::PI) * [math]::Sin($v * [math]::PI)
                $coverage += $roughness
                $fleck = (($x * 29 + $y * 17 + $x * $y * 13 + $variant * 47) % 101) -lt 2
                $color = $snow
                if ($coverage -ge 0.55) {
                    $color = $dirt
                    if ($fleck) { $color = $dirtFleck }
                } elseif ($coverage -ge 0.5) {
                    $color = $dirtRim
                } elseif ($coverage -ge 0.435) {
                    $color = $snowRim
                } elseif ($fleck) {
                    $color = $snowFleck
                }
                $atlas.SetPixel($mask * 16 + $x, $variant * 16 + $y, $color)
            }
        }
    }
}
$atlas.Save((Join-Path $art 'winter_terrain.png'))
$atlas.Dispose()
