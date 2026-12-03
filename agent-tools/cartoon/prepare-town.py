"""Paint native-resolution town buildings, snow, paths and fixtures."""
from pathlib import Path
from math import hypot, sin
from random import Random
from PIL import Image, ImageDraw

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
    [(115,167,10),(118,186,8),(127,201,10),(152,213,12)],
    [(240,167,10),(240,190,10),(226,214,11),(214,239,10),(219,262,9),(244,282,9),(254,311,10)],
    [(359,169,11),(359,184,9),(349,198,11),(337,211,12),(355,245,8),(379,278,10),(383,305,11)],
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
floor.save(OUT/"village-floor.png")

def building(name, size, wall, side, roof, cap, patches, windows, door, chimney, annex=None):
    im = Image.new("RGBA",size)
    d = ImageDraw.Draw(im)
    w,h=size
    x0,y0,x1,y1=wall
    d.polygon(side,fill=INK)
    d.polygon([(x+1 if i>1 else x,y-1 if i>1 else y) for i,(x,y) in enumerate(side)],fill="#614455")
    d.line([side[1],side[2],side[3]],fill="#493346",width=2)
    for y in range(y0+3,y1-4,5):
        d.line([(x1-1,y),(side[1][0]-2,y-6)],fill="#825d69")
    d.rectangle(wall,fill=INK)
    d.rectangle((x0+2,y0+1,x1-2,y1-3),fill="#986b72")
    for y in range(y0+4,y1-4,5):
        d.line((x0+2,y,x1-2,y),fill=BEAM)
        d.line((x0+3,y+1,x1-3,y+1),fill="#ad7e7e")
        for _ in range(2):
            x=rng.randrange(x0+5,x1-5)
            d.line((x,y+3,x+2,y+3),fill="#805961")
    for x in (x0+3,x1-4):
        d.line((x,y0,x,y1-3),fill=BEAM,width=3)
        d.line((x-1,y0,x-1,y1-3),fill="#ad817b")
    d.line((x0+2,y1-3,x1-2,y1-3),fill="#6f6174",width=2)
    for x in range(x0+3,x1-1,8):
        d.line((x,y1-2,x+4,y1-2),fill="#a88d99")
    for x,y,a,b in windows:
        d.rectangle((x-2,y-2,x+a+2,y+b+2),fill=BEAM)
        d.rectangle((x-1,y-1,x+a+1,y+b+1),fill=INK)
        d.rectangle((x,y,x+a,y+b),fill=GLOW)
        d.line((x,y,x+a,y),fill="#eca976")
        d.line((x+a//2,y,x+a//2,y+b),fill="#a76b53")
        d.line((x-2,y+b+2,x+a+2,y+b+2),fill="#b88679")
    dx,dy,dw=door
    d.rectangle((dx-2,dy-2,dx+dw+2,y1),fill=BEAM)
    d.rectangle((dx,dy,dx+dw,y1-1),fill="#ae7966")
    d.line((dx,dy,dx,y1-1),fill="#69464e",width=2)
    d.line((dx+4,dy+1,dx+4,y1-1),fill="#936254")
    d.point((dx+dw-2,y1-8),fill=GLOW)
    d.polygon([(dx-2,y1),(dx+dw+2,y1),(dx+dw+5,h-2),(dx-5,h-2)],fill=INK)
    d.line((dx-3,h-3,dx+dw+3,h-3),fill="#ab827d")
    cx,cy=chimney
    d.polygon([(cx,cy+3),(cx+9,cy+1),(cx+12,cy+4),(cx+12,cy+19),(cx,cy+22)],fill=INK)
    d.rectangle((cx+2,cy+5,cx+8,cy+18),fill="#9a6879")
    d.line((cx+3,cy+11,cx+8,cy+11),fill="#744958")
    d.polygon([(cx-1,cy+4),(cx+1,cy+1),(cx+9,cy),(cx+13,cy+3),(cx+11,cy+6),(cx+2,cy+6)],fill=SNOW)
    d.polygon(roof,fill="#815367",outline=INK,width=2)
    d.line([roof[0],roof[1],roof[2]],fill="#ba817b",width=2)
    d.line([roof[-3],roof[-2],roof[-1]],fill="#583747",width=3)
    d.polygon(cap,fill=ICE)
    for patch in patches:
        d.polygon(patch,fill=SNOW)
    # Broken bands follow the slope and pick out hard layers in the drifts.
    snow_mask = im.copy()
    for patch in patches:
        left, top = min(x for x,y in patch), min(y for x,y in patch)
        right, bottom = max(x for x,y in patch), max(y for x,y in patch)
        for y in range(top+5,bottom-1,4):
            for x in range(left+2,right-1):
                if snow_mask.getpixel((x,y))[:3] != (247,234,234):
                    continue
                broad = sin(x*.22+y*.15)
                ridge = sin(x*.33-y*.57)
                if broad > .61 and ridge > .66 and snow_mask.getpixel((x,y+1))[:3] == (247,234,234):
                    d.point((x,y),fill="#eadde7" if broad > .80 else "#f0e2e8")
    if annex:
        d.polygon(annex[0],fill=BEAM,outline=INK,width=2)
        d.polygon(annex[1],fill=ICE)
        d.polygon(annex[2],fill=SNOW)
    im.save(OUT/f"{name}.png")

building("cabin",(68,68),(9,35,48,63),[(48,37),(62,29),(62,57),(48,63)],
    [(1,38),(19,15),(35,9),(54,11),(67,32),(64,37),(49,45),(8,44)],
    [(3,37),(20,13),(35,8),(54,12),(65,31),(61,34),(53,34),(48,39),(40,37),(32,40),(24,38),(17,42),(8,40)],
    [[(5,35),(21,15),(34,9),(43,12),(39,17),(47,25),(48,34),(40,35),(33,38),(24,36),(17,39),(10,38)],
     [(45,12),(54,13),(63,29),(57,30),(52,33),(49,26),(43,19)]],
    [(14,47,10,9)],(31,46,10),(44,7))
building("lodge",(86,73),(9,37,67,68),[(67,39),(80,33),(80,60),(67,68)],
    [(1,39),(18,15),(47,13),(63,17),(84,36),(83,42),(70,47),(8,46)],
    [(4,38),(20,14),(42,12),(58,15),(68,20),(82,36),(79,39),(69,39),(63,43),(48,40),(31,44),(23,40),(13,42)],
    [[(5,36),(22,15),(43,13),(53,16),(60,22),(59,34),(53,39),(46,37),(32,41),(23,38),(15,40)],
     [(58,16),(67,20),(80,35),(75,36),(68,36),(63,39),(62,29)]],
    [(15,49,11,10),(51,49,10,10)],(32,48,12),(62,8),
    ([(18,37),(31,21),(44,22),(55,38),(48,43),(23,42)],
     [(20,35),(31,20),(45,23),(53,35),(47,37),(35,35),(23,38)],
     [(22,33),(31,21),(40,22),(48,32),(43,33),(35,32),(27,35)]))
building("workshop",(90,66),(10,32,71,61),[(71,33),(86,26),(86,54),(71,61)],
    [(0,36),(10,15),(64,11),(76,15),(89,31),(87,37),(72,43),(7,43)],
    [(2,34),(11,14),(32,14),(44,13),(62,10),(76,16),(87,31),(80,33),(74,37),(59,37),(50,40),(33,38),(21,41),(8,39)],
    [[(5,32),(12,15),(29,15),(39,14),(47,16),(48,23),(59,26),(60,34),(52,37),(38,36),(27,37),(20,39),(9,36)],
     [(49,14),(63,11),(76,17),(84,29),(78,30),(72,34),(63,32),(61,24),(52,20)]],
    [(17,45,17,8)],(44,45,18),(62,4))
building("hall",(104,83),(12,45,84,78),[(84,43),(99,32),(99,66),(84,78)],
    [(0,44),(14,27),(28,24),(48,13),(66,12),(84,25),(103,37),(103,44),(86,50),(11,51)],
    [(3,43),(15,26),(29,24),(47,13),(66,11),(85,25),(99,36),(97,41),(86,44),(74,43),(61,47),(48,45),(36,48),(21,45),(12,48)],
    [[(5,42),(16,28),(30,26),(39,20),(50,16),(45,31),(52,40),(49,43),(36,45),(22,43),(12,46)],
     [(55,15),(65,12),(83,24),(96,36),(94,39),(85,42),(75,40),(62,44),(56,39),(59,32)]],
    [(18,57,12,10),(63,56,12,11)],(39,53,14),(76,12),
    ([(33,49),(39,30),(49,23),(62,31),(69,48),(62,53),(37,53)],
     [(34,47),(40,30),(49,22),(62,31),(67,46),(60,48),(52,45),(42,49)],
     [(36,44),(41,30),(49,23),(57,29),(61,37),(63,44),(55,44),(49,42),(43,46)]))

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
crown = Image.new("RGBA",im.size)
for index,(outer,snow) in enumerate(boughs):
    d=ImageDraw.Draw(im if index<2 else crown)
    d.polygon(outer,fill="#397477",outline=INK,width=2)
    d.line(outer[5:13],fill="#27535f",width=2)
    d.polygon(snow,fill=ICE)
    d.polygon([(x,y-(2 if i>4 else 0)) for i,(x,y) in enumerate(snow)],fill=SNOW)
for target, points in ((im,[(15,65),(34,68),(49,67),(26,56),(49,53),(17,56)]),
                       (crown,[(25,37),(44,40),(33,27),(35,16)])):
    d=ImageDraw.Draw(target)
    for x,y in points:
        d.ellipse((x-1,y-1,x+2,y+2),fill="#af5061")
        d.point((x,y-1),fill="#f7ad8a")
d=ImageDraw.Draw(crown)
d.polygon([(31,2),(35,0),(39,3),(36,8),(32,8),(29,5)],fill="#cf9856",outline="#68454d")
d.polygon([(33,2),(36,2),(36,4),(33,6),(31,4)],fill=GLOW)
frames=Image.new("RGBA",(67*3,83))
for i,shift in enumerate((-1,0,1)):
    frame=im.copy()
    frame.alpha_composite(crown,(shift,0))
    d=ImageDraw.Draw(frame)
    for x,y in [(14,64),(35,68),(50,66),(26,55),(45,39),(33,26)]:
        d.point((x,y),fill=GLOW if (x+y+i)%3 == 0 else "#d2a779")
        if (x+y+i)%3 == 0:
            d.point((x,y-1),fill="#ffe9ad")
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
light("building-shadow.png",(59,26),(26,10),(29,14),(65,47,70),88)
