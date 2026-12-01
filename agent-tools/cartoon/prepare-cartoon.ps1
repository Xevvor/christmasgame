param([ValidateSet('Characters','Environment','All')][string] $Part='All')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$source = Join-Path $PSScriptRoot 'source'
$output = Join-Path $PSScriptRoot '../../GodotFiles/shattered-star/art/cartoon'
[void](New-Item -ItemType Directory -Force $output)

function Ink([string] $hex) {
    [Drawing.ColorTranslator]::FromHtml('#'+$hex)
}

$palette = '161633','25264d','383e71','4e528b','6d78aa','949ed6','b8c2ec','dbe3fa','fff0d6',
    'f8bf99','ed927e','e46563','a23d55','713153','573451','82506b','a2687d','fff09d',
    'ffd365','d89b53','a77545','26495b','326970','41858c','62adb1','86d2d3' |
    ForEach-Object { Ink $_ }

function Nearest-Ink($color) {
    $best = $palette[0]
    $distance = [int]::MaxValue
    foreach ($candidate in $palette) {
        $r = $color.R - $candidate.R
        $g = $color.G - $candidate.G
        $b = $color.B - $candidate.B
        $d = 2*$r*$r + 3*$g*$g + $b*$b
        if ($d -lt $distance) { $distance = $d; $best = $candidate }
    }
    $best
}

function Open-Source($name) {
    [Drawing.Bitmap]::new((Join-Path $source ($name+'.png')))
}

function Cell-Sprite($image, $cell, $size, $trimBottom=0.0) {
    $left=$image.Width; $top=$image.Height; $right=-1; $bottom=-1
    for ($y=$cell[1]; $y -lt $cell[3]; $y+=3) {
        for ($x=$cell[0]; $x -lt $cell[2]; $x+=3) {
            if ($image.GetPixel($x,$y).A -ge 210) {
                $left=[Math]::Min($left,$x); $right=[Math]::Max($right,$x)
                $top=[Math]::Min($top,$y); $bottom=[Math]::Max($bottom,$y)
            }
        }
    }
    if ($right -le $left -or $bottom -le $top) { throw "No opaque sprite inside $cell" }
    $height=($bottom-$top+2)*(1-$trimBottom)
    $width=$right-$left+2
    $sprite=[Drawing.Bitmap]::new($size[0],$size[1])
    for ($y=0; $y -lt $size[1]; $y++) {
        for ($x=0; $x -lt $size[0]; $x++) {
            $c=$image.GetPixel([int]($left+($x+0.5)*$width/$size[0]),[int]($top+($y+0.5)*$height/$size[1]))
            if ($c.A -ge 153) { $sprite.SetPixel($x,$y,(Nearest-Ink $c)) }
        }
    }
    $sprite
}

function Put-Sprite($destination,$sprite,$destX,$destY,$mirror=$false,$limit=-1) {
    if ($limit -lt 0) { $limit=$sprite.Height }
    for ($y=0; $y -lt $limit; $y++) {
        for ($x=0; $x -lt $sprite.Width; $x++) {
            $sample=$x
            if ($mirror) { $sample=$sprite.Width-1-$x }
            $c=$sprite.GetPixel($sample,$y)
            if ($c.A -gt 0) { $destination.SetPixel($destX+$x,$destY+$y,$c) }
        }
    }
}

function Block($image,$x,$y,$width,$height,$color) {
    for ($py=$y; $py -lt $y+$height; $py++) {
        for ($px=$x; $px -lt $x+$width; $px++) { $image.SetPixel($px,$py,$color) }
    }
}

function Keep-Connected($image) {
    $visited = [Collections.Generic.HashSet[int]]::new()
    $largest = [Collections.Generic.List[int]]::new()
    for ($y=0;$y -lt $image.Height;$y++) {
        for ($x=0;$x -lt $image.Width;$x++) {
            $index=$y*$image.Width+$x
            if ($image.GetPixel($x,$y).A -eq 0 -or -not $visited.Add($index)) { continue }
            $component=[Collections.Generic.List[int]]::new()
            $todo=[Collections.Generic.Queue[int]]::new()
            $todo.Enqueue($index)
            while ($todo.Count) {
                $p=$todo.Dequeue()
                $component.Add($p)
                $px=$p % $image.Width; $py=[int][Math]::Floor($p/$image.Width)
                $neighbors=@(@(($px-1),$py),@(($px+1),$py),@($px,($py-1)),@($px,($py+1)))
                foreach ($n in $neighbors) {
                    if ($n[0] -lt 0 -or $n[1] -lt 0 -or $n[0] -ge $image.Width -or $n[1] -ge $image.Height) { continue }
                    $next=$n[1]*$image.Width+$n[0]
                    if ($image.GetPixel($n[0],$n[1]).A -gt 0 -and $visited.Add($next)) { $todo.Enqueue($next) }
                }
            }
            if ($component.Count -gt $largest.Count) { $largest=$component }
        }
    }
    if ($largest.Count -eq 0) { throw 'Empty final frame' }
    $keep=[Collections.Generic.HashSet[int]]::new($largest)
    foreach ($i in $visited) {
        if (-not $keep.Contains($i)) {
            $image.SetPixel($i % $image.Width,[int][Math]::Floor($i/$image.Width),[Drawing.Color]::Transparent)
        }
    }
}

function Save-Art($image,$name) {
    $image.Save((Join-Path $output ($name+'.png')),[Drawing.Imaging.ImageFormat]::Png)
    $image.Dispose()
}

. (Join-Path $PSScriptRoot 'character-motion.ps1')

function New-Tree($sprite,$name) {
    $sheet=[Drawing.Bitmap]::new(216,44)
    for ($frame=0;$frame -lt 6;$frame++) {
        $bend=@(-3,-2,-1,0,1,2)[$frame]
        for ($y=0;$y -lt $sprite.Height;$y++) {
            # Ease the movement into the fixed trunk over the height of the canopy.
            $height=[Math]::Max(0.0,1.0-$y/($sprite.Height-7))
            $lean=[int][Math]::Round($bend*$height*$height)
            for ($x=0;$x -lt $sprite.Width;$x++) {
                $color=$sprite.GetPixel($x,$y)
                if ($color.A -gt 0) {
                    $sheet.SetPixel($frame*36+[int][Math]::Floor((36-$sprite.Width)/2)+$x+$lean,44-$sprite.Height+$y,$color)
                }
            }
        }
    }
    Save-Art $sheet $name
}

function New-Ground {
    $atlas=[Drawing.Bitmap]::new(256,64)
    $snow=Ink 'e3eaf9'; $drift=Ink 'd5e0f6'; $rim=Ink 'a9b5dc'
    $dirt=Ink '966880'; $dirtLip=Ink '74506d'; $dirtFleck=Ink 'ae8092'
    for ($variant=0;$variant -lt 4;$variant++) {
        for ($mask=0;$mask -lt 16;$mask++) {
            for ($y=0;$y -lt 16;$y++) {
                for ($x=0;$x -lt 16;$x++) {
                    $u=($x+0.5)/16; $v=($y+0.5)/16
                    $weights=@(((1-$u)*(1-$v)),($u*(1-$v)),((1-$u)*$v),($u*$v))
                    $value=0.0
                    for ($i=0;$i -lt 4;$i++) {
                        if ($mask -band (1 -shl $i)) { $value+=$weights[$i] }
                    }
                    $value+=0.12*[Math]::Sin($x*0.52+$y*0.38+$variant)*[Math]::Sin([Math]::PI*$u)*[Math]::Sin([Math]::PI*$v)
                    $spot=(($x-(4+$variant)*1.25)*($x-(4+$variant)*1.25)/6+($y-(4+$variant*2))*($y-(4+$variant*2))/2) -le 1
                    $color=$snow
                    if ($value -ge 0.56) {
                        $color=$dirt
                        if ($spot -and $variant -eq 2) { $color=$dirtFleck }
                    } elseif ($value -ge 0.49) {
                        $color=$dirtLip
                    } elseif ($value -ge 0.39) {
                        $color=$rim
                    } elseif ($spot -and $variant -in 1,3) {
                        $color=$drift
                    }
                    $atlas.SetPixel($mask*16+$x,$variant*16+$y,$color)
                }
            }
        }
    }
    Save-Art $atlas 'terrain'
}

if ($Part -in 'Characters','All') {
    New-Character 'traveler' @(21,20)
    New-Character 'elin' @(19,24)
    New-Character 'mika' @(20,21)
}
if ($Part -in 'Environment','All') {
    $study=Open-Source 'style-study'
    New-Tree (Cell-Sprite $study @(835,0,1672,495) @(29,36)) 'pine'
    Save-Art (Cell-Sprite $study @(835,500,1672,941) @(20,25)) 'lantern'
    $props=Open-Source 'woods'
    $names=@('spruce','shrub','rock','stump','sign','snowdrift')
    $sizes=@(@(24,42),@(16,12),@(13,10),@(13,11),@(16,20),@(18,8))
    for ($i=0;$i -lt $names.Count;$i++) {
        $column=$i%3; $row=[Math]::Floor($i/3)
        $cell=@([int]($column*$props.Width/3),[int]($row*$props.Height/2),[int](($column+1)*$props.Width/3),[int](($row+1)*$props.Height/2))
        $sprite=Cell-Sprite $props $cell $sizes[$i]
        if ($i -eq 0) { New-Tree $sprite 'spruce' } else { Save-Art $sprite $names[$i] }
    }
    New-Ground
}
