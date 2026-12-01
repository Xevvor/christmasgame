# Dot-sourced by prepare-cartoon.ps1 after its bitmap helpers are loaded.
function Paint-Coat($frame, $pattern, $colors, $y) {
    for ($row=0; $row -lt $pattern.Count; $row++) {
        $pixels=$pattern[$row]
        $left=12-[int][Math]::Floor($pixels.Length / 2)
        for ($x=0; $x -lt $pixels.Length; $x++) {
            $symbol=[string]$pixels[$x]
            if ($symbol -ne '.') { $frame.SetPixel($left+$x,$y+$row,$colors[$symbol]) }
        }
    }
}

function Paint-Boot($frame, $hip, $toe, $hem, $floor, $shade, $side) {
    $sole=Ink '161633'
    $knee=[int][Math]::Round(($hip+$toe)*0.5)
    Block $frame ($hip-1) ($hem-1) 3 2 $sole
    Block $frame ($knee-1) $hem 3 ($floor-$hem) $sole
    $left=$toe-1
    $length=3
    if ($side) { $length=4 }
    Block $frame $left ($floor-1) $length 2 $sole
    $frame.SetPixel($toe,$floor-1,$shade)
    if ($side) { $frame.SetPixel($toe+1,$floor-1,$shade) }
}

function Paint-Scarf($frame, $direction, $y, $flutter, $colors) {
    $outline=$colors['#']
    $scarf=$colors['r']
    $edge=$colors['e']
    if ($direction -eq 1) {
        Block $frame 8 ($y-1) 9 2 $outline
        Block $frame 9 $y 7 1 $scarf
        Block $frame 7 $y 2 3 $outline
        Block $frame 6 ($y+1+$flutter) 2 2 $outline
        $frame.SetPixel(7,$y+1+$flutter,$edge)
        $frame.SetPixel(8,$y+1,$scarf)
    } else {
        Block $frame 7 ($y-1) 11 2 $outline
        Block $frame 8 $y 9 1 $scarf
        $end=8
        if ($direction -eq 2) { $end=15 }
        Block $frame $end ($y+1) 3 (3+$flutter) $outline
        Block $frame ($end+1) ($y+1) 1 (2+$flutter) $scarf
        $frame.SetPixel($end+1,$y+2+$flutter,$edge)
    }
}

function New-Character($name, $dimensions) {
    $inputImage=Open-Source $name
    $heads=@()
    for ($i=0;$i -lt 3;$i++) {
        $left=[int][Math]::Floor($inputImage.Width*$i/3)
        $right=[int][Math]::Floor($inputImage.Width*($i+1)/3)
        $poseSize=@($dimensions[0],$dimensions[1])
        if ($i -eq 1) { $poseSize[0]-=2 }
        $heads+=Cell-Sprite $inputImage @($left,0,$right,$inputImage.Height) $poseSize 0.145
    }
    $inputImage.Dispose()

    $designs=@{
        traveler=@{
            neck=@(18,18,18); profileShift=-2
            coat='82506b'; shade='573451'; hem='fff0d6'; trim='d89b53'; mitten='f8bf99'
            boot='4e528b'; scarf='e46563'; tip='ed927e'
            front=@('..#######..','.#ccsccch#.','#mcssctcsm#','#mcccctccm#','.##hhhhhh#.','..#######..')
            side=@('..######.','.#sccch#.','.#scmcc#.','.#scmct#.','.#hhhhh#.','..######.')
            back=@('..#######..','.#scccccs#.','#mcccccccm#','#mcccccccm#','.##hhhhhh#.','..#######..')
        }
        elin=@{
            neck=@(18,18,17); profileShift=0
            coat='a23d55'; shade='713153'; hem='fff0d6'; trim='ffd365'; mitten='d89b53'
            boot='713153'; scarf='41858c'; tip='62adb1'
            front=@('...#######...','..#sccctcs#..','.#mcccctccm#.','#smcccctccms#','#hhhhhhhhhhh#','.###########.')
            side=@('..#######..','.#sccccch#.','.#scmccct#.','#scmmcccth#','#hhhhhhhhh#','.#########.')
            back=@('...#######...','..#scccccs#..','.#mcccccccm#.','#smcccccccms#','#hhhhhhhhhhh#','.###########.')
        }
        mika=@{
            neck=@(16,16,16); profileShift=-1
            coat='d89b53'; shade='a77545'; hem='fff0d6'; trim='713153'; mitten='fff0d6'
            boot='82506b'; scarf='e46563'; tip='f8bf99'
            front=@('...#######...','..#ccccccs#..','.#hctccccch#.','#mctcccccccm#','#mtcccccctcm#','.#ttcccccct#.','.#ttchhhhhh#.','..#########..')
            side=@('..######.','.#scccch#','#tsccccs#','#tscmccs#','#tccmccs#','#tccctcs#','.#thhhh#.','..######.')
            back=@('...#######...','..#scccccs#..','.#hccccctch#.','#mccccctcccm#','#mcccctcttcm#','.#ccctcttcc#.','.#hhhhhthhh#.','..#########..')
        }
    }
    $design=$designs[$name]
    $colors=@{
        '#'=(Ink '161633'); c=(Ink $design.coat); s=(Ink $design.shade)
        h=(Ink $design.hem); t=(Ink $design.trim); m=(Ink $design.mitten)
        r=(Ink $design.scarf); e=(Ink $design.tip)
    }
    $boot=Ink $design.boot
    $darkBoot=Ink '38304e'
    $sheet=[Drawing.Bitmap]::new(216,128)

    # Contact, midstance and passing, followed by the opposite foot.
    $stride=@(3,1,-1,-2,-1,1)
    $rise=@(0,0,0,0,2,1)
    $dips=@(0,0,-1,0,0,-1)
    for ($direction=0;$direction -lt 4;$direction++) {
        $view=$direction
        if ($direction -eq 3) { $view=1 }
        $head=$heads[$view]
        $side=$view -eq 1
        $coat=@($design.front,$design.side,$design.back)[$view]
        $neck=$design.neck[$view]
        for ($column=0;$column -lt 9;$column++) {
            $frame=[Drawing.Bitmap]::new(24,32)
            $step=$column-3
            $breath=0
            $flutter=0
            $nearX=10
            $farX=14
            $nearFloor=30
            $farFloor=30
            if ($side) { $nearX=11; $farX=13 }
            if ($step -ge 0) {
                $opposite=($step+3)%6
                $breath=$dips[$step]
                $flutter=[int]($step -in 1,4)
                $nearFloor-=$rise[$step]
                $farFloor-=$rise[$opposite]
                if ($side) {
                    $nearX=11+$stride[$step]
                    $farX=11+$stride[$opposite]
                }
            } elseif ($column -gt 0) {
                $breath=-[int]($column -eq 1)
                $flutter=1
            }
            $coatTop=26-$coat.Count+$breath
            $hem=25+$breath
            $headX=[int][Math]::Floor((24-$head.Width)/2)
            if ($side) { $headX+=$design.profileShift }
            Put-Sprite $frame $head $headX (26-$head.Height+$breath) $false ($neck-(26-$head.Height)+1)
            Paint-Boot $frame 13 $farX $hem $farFloor $darkBoot $side
            Paint-Boot $frame 10 $nearX $hem $nearFloor $boot $side
            Paint-Coat $frame $coat $colors $coatTop
            if ($step -ge 0 -and $side) {
                # Move the near mitten against its boot while keeping the sleeve attached.
                $hand=12
                if ($step -le 2) { $hand=11 }
                $frame.SetPixel($hand,$hem-2,$colors['m'])
                $frame.SetPixel($hand,$hem-1,$colors['s'])
            }
            Paint-Scarf $frame $view ($neck+1+$breath) $flutter $colors
            Keep-Connected $frame
            Put-Sprite $sheet $frame ($column*24) ($direction*32) ($direction -eq 3)
            $frame.Dispose()
        }
    }
    foreach ($head in $heads) { $head.Dispose() }
    Save-Art $sheet $name
}

