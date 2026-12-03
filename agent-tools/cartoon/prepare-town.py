"""Paint native-resolution town buildings, snow, paths and fixtures."""
from pathlib import Path
from math import hypot, pi, sin
from random import Random
from PIL import Image, ImageDraw, ImageFilter

ART = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/cartoon"
OUT = ART / "town"
INK, SNOW, ICE = "#30263f", "#f7eaea", "#b8b6d2"
BEAM, GLOW = "#56384b", "#ffda8c"
rng = Random(213)

# Curved, variable-width lanes carved from the same snow surface as the square.
def route(points):
    for i, (x, y, radius) in enumerate(points[:-1]):
        a, b, r = points[i+1]
        for j in range(max(1, round(hypot(a-x, b-y)))):
            t = j / max(1, round(hypot(a-x,b-y)))
            yield x+(a-x)*t, y+(b-y)*t, radius+(r-radius)*t

lanes = [
    [(-8,256,11),(54,246,13),(96,232,15),(148,217,14),(196,207,16),(256,207,20),
     (314,205,18),(352,201,14),(405,198,13),(462,203,14),(509,215,16),(550,216,13),
     (591,209,14),(642,207,16)],
    [(119,172,10),(118,186,8),(127,201,10),(152,213,12)],
    [(242,172,10),(240,190,10),(226,214,11),(214,239,10),(219,262,9),(244,270,9),(253,279,10)],
    [(359,169,11),(359,184,9),(349,198,11),(337,211,12),(355,245,8),(373,268,10),(383,274,11)],
    [(181,203,22),(197,196,26),(225,198,27),(255,202,26),(281,203,24),(300,219,19)],
    [(191,223,21),(213,236,23),(247,237,24),(271,232,24),(290,219,21)],
]
floor = Image.new("RGB",(640,384),"#e5dbe7")
d = ImageDraw.Draw(floor)
for _ in range(1450):
    x,y=rng.randrange(640),rng.randrange(384)
    d.rectangle((x,y,x+rng.randrange(1,6),y+rng.randrange(1,3)),fill=rng.choice(("#ede5ef","#dcd0e0","#e9dfea","#e1d5e3")))
mask = Image.new("L",floor.size)
for color, margin in (("#b9afc5",2),("#ccbac6",0),("#d8bbc1",-3)):
    layer = Image.new("L", floor.size)
    m = ImageDraw.Draw(layer)
    for lane in lanes:
        for x,y,r in route(lane):
            r += margin + 1.35*sin(x*.145+y*.28)+0.8*sin(x*.46-y*.73)
            m.ellipse((round(x-r),round(y-r*.87),round(x+r),round(y+r*.87)),fill=255)
    floor.paste(color,(0,0,640,384),layer)
    mask = layer
texture = floor.copy()
d = ImageDraw.Draw(texture)
for _ in range(1300):
    x,y=rng.randrange(640),rng.randrange(384)
    d.line((x,y,x+rng.randrange(1,7),y),fill=rng.choice(("#d2b2bc","#e5c7c9","#cbaab6","#dfbfc5")))
floor.paste(texture,(0,0),mask)
# Foundation contours and a short cast shadow, matched to actual wall footprints.
shade = Image.new("RGBA", floor.size)
d = ImageDraw.Draw(shade)
for x,y,width,depth in [(115,174,55,25),(244,171,91,34),(359,174,76,31),
                        (254,311,55,25),(383,305,87,29)]:
    left, right = x-width//2, x+width//2
    d.polygon([(left-3,y-depth+6),(right+4,y-depth+1),(right+9,y-7),
               (right+4,y+2),(left+6,y+4),(left-4,y)],fill=(64,47,72,48))
    d.polygon([(left,y-4),(right-8,y-5),(right-2,y-2),(right-8,y+1),(left+3,y+1)],
              fill=(63,44,68,82))
floor = Image.alpha_composite(floor.convert("RGBA"), shade.filter(ImageFilter.GaussianBlur(1.0)))
d = ImageDraw.Draw(floor)
for x,y,dx,dy in [(118,181,1,3),(235,184,-1,3),(356,182,-1,3),(254,270,-1,3),(382,265,1,3)]:
    for step in range(4):
        px,py=x+dx*step+(step%2)*2,y+dy*step
        d.line((px,py,px+1,py+1),fill="#bba2b0")
        d.point((px+1,py+2),fill="#e1c4cb")
floor.convert("RGB").save(OUT/"village-floor.png")

# Each fence silhouette includes an end or a return and staggered cap snow.
for name, posts in (("fence",[(3,9),(21,8),(40,8)]),("fence-return",[(3,7),(22,9),(39,14)])):
    im=Image.new("RGBA",(45,23))
    d=ImageDraw.Draw(im)
    for a,b in zip(posts,posts[1:]):
        for offset in (3,8):
            d.line((a[0],a[1]+offset,b[0],b[1]+offset),fill=INK,width=5)
            d.line((a[0],a[1]+offset-1,b[0],b[1]+offset-1),fill="#966777",width=2)
            d.line((a[0]+5,a[1]+offset-1,b[0]-3,b[1]+offset-1),fill="#ac7d82")
    for x,y in posts:
        d.polygon([(x-2,y-3),(x+2,y-4),(x+3,y+8),(x+2,y+10),(x-2,y+9)],fill=INK)
        d.line((x,y-2,x,y+8),fill="#a2767e",width=2)
        d.polygon([(x-3,y-3),(x-1,y-5),(x+2,y-5),(x+4,y-2),(x+2,y-1),(x-2,y-1)],fill=ICE)
        d.line((x-2,y-4,x+2,y-4),fill=SNOW,width=2)
    im.save(OUT/f"{name}.png")

# The lower boughs, trunk and root are anchored. The frame sheet moves only the crown.
im=Image.new("RGBA",(67,83))
d=ImageDraw.Draw(im)
d.polygon([(27,65),(39,65),(39,74),(44,80),(36,82),(24,81),(29,75)],fill=INK)
d.polygon([(30,67),(36,67),(36,76),(40,79),(32,80),(27,79),(31,75)],fill="#8d5c61")
boughs=[
    ([(31,41),(46,49),(53,57),(64,63),(64,68),(58,73),(46,73),(42,77),(33,76),(25,72),(17,75),(7,73),(2,70),(3,65),(12,60),(21,50)],
     [(5,65),(13,60),(21,53),(29,54),(32,60),(40,61),(44,59),(46,63),(56,63),(62,66),(59,69),(52,70),(44,69),(40,73),(34,72),(26,67),(21,70),(15,70),(12,68),(7,69)]),
    ([(34,31),(44,34),(49,44),(54,49),(59,52),(57,58),(51,62),(42,60),(37,60),(34,65),(23,64),(17,59),(11,62),(5,59),(6,54),(13,51),(19,43)],
     [(8,53),(16,49),(23,41),(29,43),(32,48),(38,49),(42,45),(47,48),(51,53),(56,54),(52,58),(43,56),(37,57),(33,61),(25,59),(20,55),(15,57),(9,57)]),
    ([(30,18),(38,16),(42,21),(44,30),(52,37),(52,43),(48,46),(39,44),(34,48),(27,47),(23,43),(15,44),(10,41),(11,37),(18,32),(22,24)],
     [(14,37),(20,33),(25,24),(31,22),(36,21),(41,26),(42,34),(50,39),(47,42),(41,40),(38,42),(32,44),(27,41),(23,38),(18,40)]),
    ([(32,5),(37,6),(39,15),(44,22),(49,27),(46,31),(39,31),(34,34),(28,32),(26,29),(21,30),(17,27),(20,23),(26,17),(28,10)],
     [(20,25),(26,19),(30,9),(33,7),(36,9),(36,16),(40,23),(46,27),(43,28),(37,27),(33,31),(28,29),(26,26),(22,28)]),
]
layers = []
for outer,snow in boughs:
    layer = Image.new("RGBA",im.size)
    layers.append(layer)
    d=ImageDraw.Draw(layer)
    d.polygon(outer,fill="#397477",outline=INK,width=2)
    d.line(outer[5:13],fill="#27535f",width=2)
    d.polygon(snow,fill=ICE)
    d.polygon([(x,y-(2 if i>4 else 0)) for i,(x,y) in enumerate(snow)],fill=SNOW)

ornaments = [[(15,65),(34,68),(49,67)],[(26,56),(49,53),(17,56)],
             [(25,37),(44,40)],[(33,27),(35,16)]]
for layer, points in zip(layers, ornaments):
    d=ImageDraw.Draw(layer)
    for x,y in points:
        d.ellipse((x-1,y-1,x+2,y+2),fill="#af5061")
        d.point((x,y-1),fill="#f7ad8a")
        d.point((x+3,y-2),fill=GLOW)
d=ImageDraw.Draw(layers[-1])
d.polygon([(31,2),(35,0),(39,3),(36,8),(32,8),(29,5)],fill="#cf9856",outline="#68454d")
d.polygon([(33,2),(36,2),(36,4),(33,6),(31,4)],fill=GLOW)

# Delayed wind response from crown to skirt. Snow, needles and ornaments
# are warped as one cel per bough. The trunk never enters this transform.
poses = 12
frames=Image.new("RGBA",(67*poses,83))
for i in range(poses):
    time=2*pi*i/poses
    frame=im.copy()
    for tier,layer in enumerate(layers):
        shifted=Image.new("RGBA",im.size)
        top=layer.getbbox()[1]
        height=layer.getbbox()[3]-top
        for y in range(top,top+height):
            bend=1-(y-top)/max(1,height)
            angle=time-(3-tier)*.52
            shift=round((.95+tier*.43) * (.78*sin(angle)+.22*sin(2*angle+.6)) * (.56+.44*bend))
            shifted.paste(layer.crop((0,y,67,y+1)), (shift,y))
        frame.alpha_composite(shifted)
    frames.paste(frame,(i*67,0))
frames.save(OUT/"festive-spruce.png")

def light(name,size,core,radii,color,maximum):
    im=Image.new("RGBA",size)
    for y in range(size[1]):
        for x in range(size[0]):
            distance=hypot((x-core[0])/radii[0],(y-core[1])/radii[1])
            alpha=maximum * max(0,1-distance+.075*sin(x*.45+y*.6))**1.8
            im.putpixel((x,y),(*color,round(alpha)))
    im.save(OUT/name)
light("lantern-pool.png",(43,23),(21,10),(20,11),(255,211,132),120)
