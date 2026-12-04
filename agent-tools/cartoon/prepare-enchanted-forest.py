"""Paint the first enchanted-forest clearing, its snow firs and rune masonry."""
from math import cos, exp, sin, tau
from pathlib import Path
from random import Random
from PIL import Image, ImageChops, ImageDraw, ImageFilter

PROJECT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star"
OUT = PROJECT / "art/cartoon/enchanted-forest"
OUT.mkdir(exist_ok=True)
SIZE = (640, 384)
WALKABLE = [(0,219),(39,218),(88,196),(147,176),(186,137),(242,111),
            (298,113),(335,91),(410,87),(478,99),(524,134),(544,176),
            (533,223),(505,254),(463,272),(419,284),(366,279),(328,266),
            (287,269),(242,288),(183,317),(132,322),(89,300),(44,273),(0,278)]
PACKED = [(0,239),(55,237),(101,216),(149,205),(187,176),(233,158),
          (276,150),(318,162),(352,147),(405,146),(457,156),(485,184),
          (483,220),(446,244),(400,252),(347,246),(307,226),(259,199),
          (220,202),(174,232),(128,250),(80,262),(41,257),(0,258)]
rng = Random(26015)

def mask(points):
    out = Image.new("L", SIZE)
    ImageDraw.Draw(out).polygon(points, fill=255)
    return out


# Cool mint clusters guide the packed path. Lilac shelves recede into
# darkness. The shrine has a broad turquoise pool with a violet perimeter.
CLUSTERS = [
    (22,230,0,8),(58,262,0,7),(82,212,1,7),(114,240,0,8),(143,186,0,8),
    (164,247,1,9),(187,172,0,7),(213,203,0,8),(237,135,1,9),(266,177,0,7),
    (275,233,1,9),(305,171,0,8),(326,137,1,10),(449,142,1,10),
    (477,184,0,9),(470,233,0,9),(427,267,1,10),(365,260,0,8),(316,252,1,8),
    (500,260,1,8),(514,143,1,9),(205,290,1,10),(505,77,1,9),
]
lawn = mask(WALKABLE)
trail = mask(PACKED)
floor = Image.new("RGB", SIZE)
for y in range(SIZE[1]):
    for x in range(SIZE[0]):
        clearing = exp(-((x-379)/120)**2-((y-189)/69)**2)
        moonlight = exp(-((x-378)/78)**2-((y-185)/42)**2)
        violet = exp(-((x-419)/143)**2-((y-110)/75)**2)
        wave = sin(x*.027+y*.063)+sin(x*.066-y*.045)+sin(x*.007+y*.038)
        if trail.getpixel((x,y)):
            base = (48,76,108)
        elif lawn.getpixel((x,y)):
            base = (35,52,87)
        else:
            base = (22,25,55)
        aqua = 0.0
        lilac = 0.0
        for cx,cy,hue,height in CLUSTERS:
            dx=(x-cx)/(height*2.7)
            dy=(y-cy)/(height*1.35)
            if abs(dx)<2 and abs(dy)<2:
                bright = exp(-dx*dx-dy*dy)
                if hue:
                    lilac=max(lilac,bright)
                else:
                    aqua=max(aqua,bright)
        # Light is quantized in the floor palette, with no runtime texture blur.
        r=base[0]+34*clearing+9*moonlight+20*violet+9*aqua+38*lilac+wave
        g=base[1]+35*clearing+27*moonlight+2*violet+35*aqua+9*lilac+wave
        b=base[2]+31*clearing+24*moonlight+13*violet+25*aqua+35*lilac+wave
        floor.putpixel((x,y),tuple(round(channel/3)*3 for channel in (r,g,b)))

def snowbank(d,x,y,rx,ry,palette):
    points=[]
    for i in range(20):
        angle=i*tau/20
        r=1+rng.uniform(-.13,.13)
        points.append((int(x+cos(angle)*rx*r),int(y+sin(angle)*ry*r)))
    d.polygon([(px,py+2) for px,py in points],fill=palette[0])
    d.polygon(points,fill=palette[1])
    d.line(points[10:17],fill=palette[2])

d=ImageDraw.Draw(floor)
rim = ImageChops.subtract(lawn,lawn.filter(ImageFilter.MinFilter(13)))
floor.paste("#333958",(0,0,*SIZE),rim.point(lambda p:p//2))
d = ImageDraw.Draw(floor)
for i in range(330):
    x,y=rng.randrange(640),rng.randrange(384)
    if trail.getpixel((x,y)):
        continue
    ice = lawn.getpixel((x,y))
    snowbank(d,x,y,rng.randrange(3,14),rng.randrange(1,5),
             ("#334664","#4b6385","#687da0") if ice else
             ("#222744","#2b3157","#44446c"))
for i in range(680):
    x,y=rng.randrange(640),rng.randrange(384)
    if trail.getpixel((x,y)):
        d.line((x,y,x+rng.choice((1,2,4)),y),fill=rng.choice(("#6e9eb3","#627f9e","#556e91")))

# Weathered approach stones disappear into the snow between mouth and glade.
for x,y,w in [(28,246,13),(66,242,10),(102,225,12),(140,220,10),
              (175,207,14),(211,180,13),(254,178,11),(284,189,12),(311,209,10)]:
    d.polygon([(x-w,y+1),(x-3,y-4),(x+w-2,y-2),(x+w,y+1),
               (x+3,y+4),(x-6,y+3)],fill="#567287")
    d.line([(x-w+2,y),(x-3,y-3),(x+w-3,y-1)],fill="#8eaaba")

# A shallow, broken ring of frost around the shrine, with a way in from below.
for i in range(23):
    a=tau*i/23
    if .16*tau<a<.34*tau:
        continue
    x=round(378+cos(a)*86); y=round(186+sin(a)*53)
    w=rng.randrange(5,11)
    d.polygon([(x-w,y),(x-4,y-4),(x+3,y-5),(x+w,y-2),(x+w-2,y+2),
               (x-4,y+3)],fill="#526c83")
    d.line([(x-w+1,y),(x-4,y-4),(x+3,y-4),(x+w-1,y-2)],fill="#9cb1bf")
    d.line([(x-w+2,y+1),(x-4,y+2),(x+2,y+1)],fill="#7a98aa")

# Soft frosted margins at the cave mouth carry the journey into outdoor snow.
for y in (220,225,264,271):
    for x in (4,13,23):
        snowbank(d,x,y+rng.randrange(-2,3),rng.randrange(6,13),rng.randrange(2,5),
                 ("#58758c","#7e9cad","#adc1ce"))
# Worn inlaid channels and six pieces of carved snow-covered masonry make
# the central light read as a place, even when every mote is stationary.
d.arc((311,149,450,223), 4, 176, fill="#7cacbb", width=1)
d.arc((314,151,446,221), 10, 168, fill="#4a7995", width=1)
for x,y,n in [(313,187,1),(342,155,-1),(415,155,1),(447,187,-1),
              (422,233,-1),(339,232,1)]:
    d.polygon([(x-8,y+2),(x-5,y-7),(x+3,y-9),(x+7,y-5),
               (x+8,y+1),(x+4,y+5),(x-4,y+5)],fill="#374664",outline="#242e51")
    d.polygon([(x-5,y-6),(x+2,y-9),(x+6,y-5),(x+3,y-3),
               (x-2,y-4),(x-5,y-3)],fill="#9ac8cf")
    d.line([(x-2*n,y+2),(x+n,y-1),(x+3*n,y+1)],fill="#70c3c4")
    d.point((x+n,y-1),fill="#d3f0da")

# Lantern-cap mushrooms. Saturated undersides and snow reflections identify
# physical light sources, while each colony follows its own bent stems.
for patch,c in enumerate(CLUSTERS):
    cx,cy,hue,size=c
    colors=(("#425577","#386d88","#74c7bf","#b5f2d9","#294455") if not hue else
            ("#514269","#725589","#bd83cb","#f0bce5","#37374f"))
    shade,stem,cap,gills,outline=colors
    d.polygon([(cx-13,cy+1),(cx-8,cy-3),(cx+7,cy-3),(cx+13,cy+1),
               (cx+8,cy+4),(cx-8,cy+4)],fill=shade)
    forms=[(-7,1,size//2,4,-2),(0,-patch%2,size,6,2),(7,2,size*2//3,4,0)]
    if patch%4==0:
        forms=forms[:2]
    if patch%5==1:
        forms.append((10,4,4,3,-1))
    for ox,dy,h,w,bend in forms:
        if patch%2:
            ox,bend=-ox,-bend
        width=w+1 if hue else w
        x,y=cx+ox,cy+dy
        cap_x=x+bend
        w=width
        d.line([(x,y),(x,y-h//2),(cap_x,y-h)],fill=outline,width=3)
        d.line([(x,y-1),(x,y-h//2),(cap_x,y-h+1)],fill=stem,width=2)
        d.polygon([(cap_x-w,y-h),(cap_x-w+2,y-h-3),(cap_x-1,y-h-5),
                   (cap_x+3,y-h-4),(cap_x+w,y-h-1),(cap_x+w,y-h+1),
                   (cap_x+2,y-h+2),(cap_x-3,y-h+2)],fill=cap,outline=outline)
        d.line([(cap_x-w+1,y-h),(cap_x-2,y-h+1),(cap_x+2,y-h+1),
                (cap_x+w-1,y-h)],fill=gills)
        d.point((cap_x-1,y-h-3),fill=gills)
        d.line([(x-2,y+2),(x+1,y+1),(x+3,y+1)],fill=stem)

# Unlit winter grasses break up the blue snow at the violet forest edge.
for i in range(150):
    x,y=rng.randrange(640),rng.randrange(384)
    if trail.getpixel((x,y)) or not lawn.getpixel((x,y)):
        continue
    tint=rng.choice(("#526188","#645d82","#6f6790"))
    d.line([(x-1,y-4),(x+1,y),(x+3,y-6)],fill=tint)
    d.point((x+3,y-6),fill="#9b7fa8")
floor.save(OUT/"clearing.png")


def paint_fir(index, width, height, tiers, palette):
    shadow,green,lit,snow,white=palette
    im=Image.new("RGBA",(width,height))
    d=ImageDraw.Draw(im)
    x=width//2
    foot=height-3
    d.polygon([(x-4,foot),(x-2,foot-22),(x+3,foot-24),(x+4,foot-2),
               (x+8,foot),(x+2,foot+1),(x-6,foot+1)],fill="#273743")
    d.line([(x+1,foot-15),(x,foot-3),(x-4,foot)],fill="#705765",width=2)
    for tier in reversed(range(tiers)):
        top=4+tier*(height-22)//tiers
        bottom=min(foot-4,top+height//(tiers-1)+9)
        reach=round((width*.18)+(width*.28)*tier/(tiers-1))
        bend=(index-1)*(2-tier)
        apex=x+bend
        left=x-reach+rng.randrange(-2,2)
        right=x+reach+rng.randrange(-2,2)
        d.polygon([(apex,top),(apex+4,top+8),(right-9,bottom-10),
                   (right,bottom-4),(right-4,bottom-1),(right-12,bottom-2),
                   (x+5,bottom+1),(x-4,bottom-1),(left+4,bottom+1),(left,bottom-3),
                   (left+8,bottom-8),(apex-5,top+10)],fill=green,outline=shadow)
        d.line([(apex-3,top+10),(left+9,bottom-8),(left+1,bottom-3),
                (left+8,bottom-3),(x-5,bottom-6)],fill=lit,width=2)
        d.polygon([(apex,top+2),(apex+3,top+8),(x+7,bottom-10),(right-5,bottom-6),
                   (right-10,bottom-5),(x+3,bottom-8),(x-3,bottom-6),
                   (left+4,bottom-5),(left+10,bottom-10),(apex-4,top+11)],fill=snow)
        d.line([(apex,top+3),(apex-3,top+10),(left+10,bottom-10),
                (left+5,bottom-6),(left+13,bottom-8)],fill=white,width=2)
        if tier:
            d.line([(x+7,bottom-9),(right-6,bottom-6),(right-10,bottom-5)],fill=white)
    d.line((x-9,foot,x-3,foot-2),fill=snow,width=2)
    d.line((x+3,foot-1,x+8,foot),fill=white)
    # Six whole-pixel canopy bends. The bottom quarter and root cells stay
    # fixed. Each snow-covered tier responds along the same bend curve.
    cell_width = width+8
    atlas = Image.new("RGBA",(cell_width*6,height))
    for frame,bend in enumerate((-3,-2,-1,0,1,2)):
        for y in range(height):
            height_factor = max(0,1-y/(height*.76))
            x_shift = round(bend * height_factor**1.4)
            atlas.paste(im.crop((0,y,width,y+1)), (frame*cell_width+4+x_shift,y))
    atlas.save(OUT/f"fir-{index}.png")


paint_fir(0,49,71,4,("#172339","#314368","#566085","#688fac","#a3b6d2"))
paint_fir(1,55,83,5,("#122b44","#235564","#3b8f89","#67a5ad","#a9d8d1"))
paint_fir(2,71,105,5,("#19273e","#3c4871","#696998","#8ba0c0","#c5c6e1"))

def rune_stone(index, shape):
    im=Image.new("RGBA",(30,33))
    d=ImageDraw.Draw(im)
    d.polygon([(3,29),(6,26),(24,26),(28,29),(24,32),(7,32)],fill="#415b70")
    d.polygon(shape,fill="#526a82",outline="#273c50")
    d.line(shape[:4],fill="#8ba6b7",width=2)
    d.polygon([(7,10),(10,6),(20,7),(23,11),(22,18),(23,24),(18,27),(8,25)],
              fill="#657f95")
    d.line([(6,26),(11,28),(18,27),(24,29),(21,30),(10,30),(4,29)],fill="#a9bfcd",width=2)
    d.line([(9,7),(12,5),(21,6),(23,8)],fill="#a4bdca")
    im.save(OUT/f"rune-stone-{index}.png")
    atlas=Image.new("RGBA",(30*8,33))
    body=im.crop((0,0,30,29))
    foot=im.crop((0,29,30,33))
    for frame,(narrow,shift) in enumerate([(0,0),(2,-1),(5,-1),(8,0),
                                           (7,1),(4,1),(2,0),(0,0)]):
        cell=Image.new("RGBA",(30,33))
        cell.paste(foot,(0,29))
        cropped=body.resize((30-narrow,29),Image.Resampling.NEAREST)
        edge=ImageDraw.Draw(cropped)
        if narrow:
            side_x=18 if frame<4 else 6
            side_x=min(side_x,cropped.width-5)
            edge.polygon([(side_x,8),(side_x+3,11),(side_x+4,23),
                          (side_x,27),(side_x-1,18)],fill="#415872")
            edge.line([(side_x,8),(side_x,15),(side_x+1,23),(side_x,26)],fill="#74839b")
        cell.paste(cropped,(narrow//2+shift,0))
        atlas.paste(cell,(30*frame,0))
    atlas.save(OUT/f"rune-turn-{index}.png")


rune_stone(0,[(4,27),(6,10),(10,4),(20,3),(25,9),(26,26),(23,29),(8,29)])
rune_stone(1,[(5,26),(5,11),(11,4),(18,3),(25,8),(25,24),(22,29),(9,29)])
rune_stone(2,[(4,26),(7,11),(11,4),(21,5),(25,12),(24,26),(21,29),(8,29)])

# The snow-capped plinth with a recessed frieze is read from the trail.
im=Image.new("RGBA",(104,56))
d=ImageDraw.Draw(im)
d.polygon([(0,49),(12,43),(90,43),(103,49),(98,54),(13,55)],fill="#47647a")
d.polygon([(4,48),(15,39),(85,39),(100,48),(93,54),(12,54)],fill="#70899e",outline="#32495f")
d.polygon([(14,37),(24,32),(78,32),(90,39),(86,47),(21,48),(13,43)],fill="#849eaf",outline="#425c70")
d.polygon([(20,15),(35,10),(45,5),(52,0),(60,5),(70,10),(83,14),
           (88,30),(83,42),(22,42),(17,34)],fill="#516981",outline="#293e54")
d.polygon([(21,16),(35,10),(48,4),(53,1),(57,5),(67,9),(81,14),(84,18),
           (73,16),(60,13),(53,7),(46,13),(36,13),(24,19)],fill="#9fb7c7")
d.polygon([(24,20),(79,20),(83,24),(81,36),(24,36),(21,32)],fill="#263e56")
d.line([(24,36),(81,36),(83,31)],fill="#899fb0")
d.line([(16,43),(23,46),(82,46),(94,49)],fill="#b1c6d1",width=2)
d.line([(7,49),(14,51),(37,50)],fill="#9db7c7",width=2)
im.save(OUT/"shrine.png")

# Forest-side cave mouth shares the stone and cold light of the old tunnel.
im=Image.new("RGBA",(48,57))
d=ImageDraw.Draw(im)
d.polygon([(1,49),(2,29),(8,16),(15,9),(25,5),(37,12),(44,25),(47,50),
           (36,54),(9,54)],fill="#24374d",outline="#1c2d42")
d.polygon([(3,32),(9,16),(16,9),(26,5),(38,13),(43,25),(36,21),
           (31,16),(22,13),(14,20),(10,33)],fill="#586d87")
d.polygon([(8,21),(16,9),(25,5),(36,10),(41,17),(31,14),(25,10),
           (20,13),(14,14),(12,20)],fill="#a4b9ca")
d.polygon([(12,51),(14,34),(20,25),(29,22),(35,30),(37,51)],fill="#19283d")
d.polygon([(11,50),(20,47),(33,49),(40,53),(28,55),(12,55),(4,53)],fill="#7e9daf")
d.line([(9,53),(18,51),(29,52),(35,53)],fill="#b0c5d0",width=2)
im.save(OUT/"cave-mouth.png")

coords=", ".join(str(value) for point in WALKABLE for value in point)
(PROJECT/"enchanted_forest_edge.tscn").write_text(
    '[gd_scene format=3]\n\n[node name="ForestEdge" type="StaticBody2D"]\n\n'
    '[node name="ClearingEdge" type="CollisionPolygon2D" parent="."]\n'
    f'build_mode = 1\npolygon = PackedVector2Array({coords})\n', encoding="utf-8")

# Low, cutout mist sheet. Keep the dense sprite pixels off the main path.
mist = Image.new("RGBA",(152,26))
for y in range(mist.height):
    for x in range(mist.width):
        envelope = sin(x/(mist.width-1)*3.14159)**2
        center = 13+2.6*sin(x*.081)+1.4*sin(x*.21)
        density = envelope*exp(-((y-center)/4.2)**2)*(0.65+0.35*sin(x*.115+y*.22)**2)
        level = min(5,round(density*6))
        if level:
            mist.putpixel((x,y),(104,129,174,level*8))
mist.save(OUT/"ground-mist.png")
