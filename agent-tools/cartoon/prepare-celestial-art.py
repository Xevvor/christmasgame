"""Paint the celestial folio, hand-cut star cels and reward ribbon."""
from pathlib import Path
from math import hypot, sin
from random import Random
from PIL import Image, ImageDraw, ImageChops

OUT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/cartoon"
rng = Random(111)

folio = Image.new("RGBA",(252,186))
d = ImageDraw.Draw(folio)
outline = [(12,19),(24,17),(31,9),(62,8),(72,5),(100,7),(119,2),(135,2),
           (153,7),(178,5),(191,8),(220,9),(228,18),(241,21),(247,34),
           (244,65),(246,108),(249,125),(245,157),(235,165),(229,175),
           (197,176),(185,181),(155,178),(137,183),(113,183),(98,179),
           (65,181),(49,177),(23,175),(17,165),(6,158),(3,138),(7,111),
           (4,87),(6,46),(3,34)]
d.polygon([(x+2,y+2) for x,y in outline],fill="#100e20b8")
d.polygon(outline,fill="#64516e",outline="#201b31",width=3)
face = [(17,25),(29,21),(35,15),(63,13),(81,11),(103,13),(125,8),(149,13),
        (174,11),(189,14),(215,15),(224,23),(237,26),(241,39),(238,72),
        (240,113),(244,128),(239,152),(229,160),(225,170),(195,170),(184,175),
        (156,172),(133,177),(117,177),(98,173),(66,175),(48,171),(28,169),
        (23,158),(12,154),(8,138),(13,110),(10,85),(12,48),(9,36)]
d.polygon(face,fill="#22283f",outline="#987257",width=2)
for y in range(18,166):
    for x in range(18,234):
        if folio.getpixel((x,y))[:3] != (34,40,63):
            continue
        glow=max(0,1-hypot((x-127)/109,(y-88)/82))
        value=int(glow*10+rng.random()*2)
        folio.putpixel((x,y),(32+value,37+value,59+2*value,255))
d=ImageDraw.Draw(folio)
for x,y,flip in [(18,24,1),(234,25,-1),(23,157,1),(229,158,-1)]:
    dy = 1 if y < 50 else -1
    d.line([(x,y),(x+flip*12,y+dy*3),(x+flip*20,y+dy*8),
            (x+flip*18,y+dy*12),(x+flip*13,y+dy*11),(x+flip*12,y+dy*8)],fill="#d1a26d",width=2)
    d.line([(x,y),(x+flip*4,y+dy*12),(x+flip*2,y+dy*20)],fill="#9a765c",width=2)
    d.polygon([(x+flip*6,y+dy*6),(x+flip*9,y+dy*9),(x+flip*6,y+dy*13),
               (x+flip*3,y+dy*9)],fill="#e1ba83")
for x,y in [(43,72),(47,112),(63,95),(81,121),(196,72),(207,114),(173,113),(183,59),
            (75,63),(92,56),(157,137),(65,131),(202,92),(43,81),(143,52),(35,125),(216,81)]:
    d.point((x,y),fill=rng.choice(("#6b6684","#b69c80","#7e7897")))
    if x%3==0:
        d.line((x,y-1,x,y+1),fill="#bc9c78")
        d.point((x,y),fill="#f0c992")
d.line([(50,112),(63,95),(43,81),(43,72)],fill="#555876")
d.line([(183,59),(196,72),(202,92),(207,114)],fill="#555876")
folio.save(OUT/"celestial-folio.png")

# Stable cells 0–11. The gold and latent silhouettes share the same fractures.
pieces = [
 [(43,1),(48,15),(47,23),(53,30),(48,34),(40,32),(37,21)],
 [(49,14),(56,30),(60,35),(54,41),(49,36),(54,30),(48,23)],
 [(85,22),(77,33),(69,43),(65,42),(60,47),(55,42),(61,35),(71,31)],
 [(67,43),(72,44),(68,53),(70,59),(63,60),(57,55),(55,49),(61,48)],
 [(71,57),(79,69),(87,82),(72,78),(64,74),(66,67),(63,61)],
 [(57,56),(63,62),(65,67),(62,74),(55,69),(49,69),(51,63)],
 [(48,70),(55,71),(51,83),(45,95),(39,82),(40,75),(45,77)],
 [(41,64),(48,64),(47,69),(44,75),(39,73),(34,77),(24,78),(28,69),(36,68)],
 [(27,68),(23,78),(4,84),(12,72),(19,62),(25,59),(32,64)],
 [(19,61),(23,51),(18,43),(27,44),(31,40),(37,46),(36,54),(30,62),(25,57)],
 [(1,24),(15,29),(25,32),(36,24),(39,33),(35,40),(31,39),(26,43),(18,42),(10,34)],
 [(40,34),(48,36),(54,43),(54,51),(56,56),(49,62),(42,63),(36,67),
  (32,63),(38,55),(39,46),(36,41)],
]
size=(88,96)
atlas=Image.new("RGBA",(88*4,96*6))
for index,points in enumerate(pieces):
    matte=Image.new("L",size)
    ImageDraw.Draw(matte).polygon(points,fill=255)
    for held in (False,True):
        im=Image.new("RGBA",size)
        for y in range(96):
            for x in range(88):
                if not matte.getpixel((x,y)): continue
                value=sin(x*.31-y*.23+index*.47)*.5+.5
                if held:
                    r,g,b=(162+int(74*value),88+int(83*value),52+int(50*value))
                else:
                    r,g,b=(48+int(12*value),51+int(10*value),76+int(12*value))
                im.putpixel((x,y),(r,g,b,255))
        d=ImageDraw.Draw(im)
        d.line(points+[points[0]],fill="#f3bd75" if held else "#66617c",width=1)
        if held:
            x,y=points[0]
            a,b=points[1]
            d.line([(x,y),((x+a)//2,(y+b)//2)],fill="#fff0b7")
            points_mean=(sum(p[0] for p in points)//len(points),sum(p[1] for p in points)//len(points))
            shade=Image.new("RGBA",size)
            facet=ImageDraw.Draw(shade)
            facet.polygon([points[0],points[1],points_mean,points[-1]],fill="#ffe3a2aa")
            facet.point(points_mean,fill="#fff3cd")
            shade.putalpha(ImageChops.multiply(shade.getchannel("A"),matte))
            im.alpha_composite(shade)
        atlas.paste(im,((index%4)*88,((index//4)+(3 if held else 0))*96))
atlas.save(OUT/"celestial-shards.png")

ribbon=Image.new("RGBA",(169,34))
d=ImageDraw.Draw(ribbon)
d.polygon([(1,15),(8,11),(13,5),(21,4),(28,1),(139,1),(149,5),(163,6),(161,13),
           (168,19),(162,23),(162,28),(151,28),(143,32),(35,32),(22,29),(13,30),
           (8,25),(1,23),(5,19)],fill="#1e1b30")
d.polygon([(8,15),(17,8),(27,5),(140,4),(151,8),(159,9),(157,15),(164,19),
           (158,23),(159,25),(149,25),(141,29),(35,29),(25,26),(16,27),(10,23),(5,22)],
          fill="#35344f",outline="#a68166")
d.line([(17,8),(27,6),(136,5)],fill="#e3b57f")
d.line([(44,27),(117,27),(140,28)],fill="#55526f")
d.point((151,23),fill="#f0c992")
ribbon.save(OUT/"celestial-ribbon.png")

glow=Image.new("RGBA",(39,35))
for y in range(35):
    for x in range(39):
        r=hypot((x-19)/16,(y-16)/15)
        lobes=.13*sin(x*.32+y*.48)+.09*sin(x*.43-y*.19)
        alpha=round(110*max(0,1-r+lobes)**2.1)
        glow.putpixel((x,y),(255,209+min(20,alpha//5),105,alpha))
glow.save(OUT/"shard-halo.png")
