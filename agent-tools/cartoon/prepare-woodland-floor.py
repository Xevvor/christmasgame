"""Build native-pixel woodland ground and snow masks from the forest layout."""
from pathlib import Path
import math
import random
import re
from PIL import Image, ImageDraw, ImageFilter

root = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star"
out = root / "art/cartoon/forest"
source = (root / "scripts/forest_outskirts.gd").read_text(encoding="utf-8-sig")

def points(group):
    return [tuple(map(int, pair)) for pair in re.findall(r"Vector2\((\d+)\s*,\s*(\d+)\)",group)]

main = points(source.split("const MAIN :=")[1].split("const BYPASS")[0])
upper = points(source.split("const BYPASS :=")[1].split("const DeepSnow")[0])
woods = points(source.split("var woods :=")[1].split("for i in")[0])
size = (640,384)
floor = Image.new("RGB",size,"#6b819a")
d = ImageDraw.Draw(floor)
rng = random.Random(155)
for x,y in woods:
    width = rng.randrange(17,30)
    depth = rng.randrange(10,18)
    d.ellipse((x-width-4,y-depth-2,x+width+4,y+depth+2),fill="#60758f")
    d.polygon([(x-width,y),(x-width+6,y-depth),(x+9,y-depth-2),(x+width,y-4),
               (x+width-7,y+depth),(x-7,y+depth+2)],fill="#536983")
    d.ellipse((x-width+3,y-depth+4,x+width-4,y+depth-4),fill="#51647c")

def trail(path,width,body):
    d.line(path,fill="#8299af",width=width+7,joint="curve")
    d.line(path,fill=body,width=width,joint="curve")
    for x,y in path:
        r=width//2
        d.ellipse((x-r,y-r,x+r,y+r),fill=body)

underlay = floor.copy()
trail(main,22,"#91a7bb")
trail(upper,13,"#8a9eb2")

# Locally join the two packed trails and the treads around the spruce into
# one continuous snow surface. Retain the existing routes outside this patch.
union = Image.new("L", size)
edge = ImageDraw.Draw(union)
for path, width in ((main, 22), (upper, 13)):
    edge.line(path, fill=255, width=width, joint="curve")
    for x, y in path:
        radius = width // 2
        edge.ellipse((x-radius, y-radius, x+radius, y+radius), fill=255)
edge.polygon([(341,218),(346,208),(356,202),(361,195),(370,193),(380,184),
              (390,184),(398,180),(410,184),(421,181),(431,187),(439,187),
              (449,197),(452,210),(436,214),(430,220),(417,218),(399,226),
              (384,224),(375,229),(360,225),(351,226)], fill=255)
soft = union.filter(ImageFilter.GaussianBlur(2.1))
inner = soft.point(lambda p: 255 if p >= 145 else 0)
lip = soft.point(lambda p: 255 if p >= 55 else 0)
compacted = underlay.copy()
compacted.paste("#8197ac", mask=lip)
compacted.paste("#91a7bb", mask=inner)
patch = Image.new("L", size)
ImageDraw.Draw(patch).rectangle((316, 153, 483, 252), fill=255)
floor.paste(compacted, mask=patch.filter(ImageFilter.GaussianBlur(7)))
d = ImageDraw.Draw(floor)
for _ in range(4300):
    x=rng.randrange(2,637); y=rng.randrange(2,382)
    color=floor.getpixel((x,y))
    shade=rng.choice((-7,-4,4,8))
    new=tuple(c+shade for c in color)
    d.line((x,y,x+rng.choice((0,0,1,2)),y),fill=new)
for _ in range(230):
    x=rng.randrange(4,635); y=rng.randrange(7,378)
    if floor.getpixel((x,y))[0] < 118:
        d.line([(x-2,y+1),(x,y),(x+1,y),(x+2,y-1)],fill="#607487")
for _ in range(74):
    x=rng.randrange(4,633); y=rng.randrange(7,375)
    if floor.getpixel((x,y))[0] > 137:
        d.line([(x,y),(x+3,y),(x+4,y+1)],fill="#8196a9")
floor.save(out / "woodland-floor.png")

# Irregular sheets open outward into the adjacent snow. Alpha stays binary.
banks = {
    "inlet": (92,55),
    "bank": (109,64),
    "sweep": (94,55),
}
for index,(name,(w,h)) in enumerate(banks.items()):
    art=Image.new("RGBA",(w,h))
    draw=ImageDraw.Draw(art)
    def shape(colors, points):
        draw.polygon([(round(x*(w-1)),round(y*(h-1))) for x,y in points],fill=colors)
    crowns = [
        [(0.01,.70),(.03,.46),(.16,.29),(.24,.25),(.32,.08),(.44,.06),(.56,.19),(.70,.17),(.84,.34),(.92,.44),(.99,.52),(.97,.72),(.84,.82),(.72,.79),(.62,.95),(.45,.88),(.30,.97),(.17,.81),(.06,.85)],
        [(0.01,.65),(.08,.47),(.20,.43),(.28,.29),(.41,.34),(.53,.12),(.63,.04),(.73,.15),(.85,.18),(.94,.33),(.99,.56),(.92,.77),(.82,.73),(.73,.88),(.64,.83),(.49,.96),(.36,.88),(.23,.94),(.13,.74)],
        [(0.01,.50),(.08,.34),(.16,.31),(.28,.12),(.41,.05),(.58,.12),(.70,.07),(.90,.23),(.99,.47),(.94,.58),(.96,.75),(.83,.88),(.65,.86),(.59,.96),(.42,.85),(.26,.94),(.14,.81),(.04,.75)],
    ]
    contour=crowns[index]
    shape("#819ab7",contour)
    shape("#98afc7",[(.03+.94*x,.04+.85*y) for x,y in contour])
    shape("#aec3d9",[(.06+.88*x,.05+.70*y) for x,y in contour])
    for y in range(5,h-3):
        for x in range(3,w-3):
            r,g,b,a=art.getpixel((x,y))
            if a and (x*7+y*13+index)%23==0:
                draw.point((x,y),fill=(r-7,g-7,b-4,255))
    for ox,oy in ((.30,.38),(.62,.53),(.47,.68)):
        x=round(w*ox); y=round(h*oy)
        draw.line([(x-7,y+2),(x-3,y),(x+5,y),(x+9,y-2)],fill="#d2dfeb",width=1)
    art.save(out / ("terrain-drift-"+name+".png"))

# Small wind lip pulled off the north trail's downhill shoulder.
north = Image.new("RGBA", (40, 26))
d = ImageDraw.Draw(north)
d.polygon([(1,16),(4,12),(9,11),(13,6),(19,5),(23,3),(29,5),(32,8),
           (37,10),(39,15),(35,18),(33,22),(25,23),(19,25),(12,23),
           (8,25),(4,21)], fill="#819ab7")
d.polygon([(3,15),(7,12),(12,11),(15,7),(20,6),(24,4),(29,6),(32,9),
           (36,11),(37,14),(33,16),(28,15),(24,18),(18,18),(11,20),
           (7,18)], fill="#aec3d9")
d.line([(10,13),(15,11),(21,10),(26,8),(31,9)], fill="#d2dfeb")
d.line([(18,17),(23,15),(28,15),(32,13)], fill="#98afc7")
north.save(out / "terrain-drift-north.png")
