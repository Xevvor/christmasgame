"""Paint the village floor and native-resolution architecture."""
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/cartoon/town"
OUT.mkdir(exist_ok=True)
INK = "#30263f"
SNOW = "#f4e9e9"
ICE = "#b8b6d2"
WOOD = "#825063"
BEAM = "#513548"
GLOW = "#ffd789"

floor = Image.new("RGB", (640,384), "#e8dce6")
d = ImageDraw.Draw(floor)
rng = Random(213)
for _ in range(680):
    x, y = rng.randrange(640), rng.randrange(384)
    d.rectangle((x,y,x+rng.randrange(1,5),y+1), fill=rng.choice(("#ede3ed","#dacdde","#e1d4e4")))
roads = [[(-6,260),(91,237),(167,208),(244,208),(339,206),(428,207),(520,207),(646,207)],
         [(115,147),(117,186),(164,205)],[(244,136),(245,203),(254,287)],
         [(359,147),(360,179),(339,204)],[(383,291),(367,248),(343,214)]]
for shade, width in [("#bdb1c7",39),("#cdb4bd",34),("#dbbac0",26)]:
    for road in roads:
        d.line(road, fill=shade, width=width, joint="curve")
    d.polygon([(167,172),(201,158),(284,163),(314,182),(314,245),(288,266),
               (195,265),(165,248)], fill=shade)
d.polygon([(174,177),(207,166),(283,170),(307,185),(307,243),(286,259),
           (199,260),(172,245)],fill="#d7b6ba")
for y in range(174,259,7):
    for x in range(181+(y%3)*3,300,13):
        if (x+y)%11 < 8:
            d.line((x,y,x+6,y),fill=rng.choice(("#c7a6b0","#e7c8c7","#ceacb1")))
for x,y in [(85,227),(148,213),(322,211),(342,200),(463,208),(493,200),(583,207),(611,213)]:
    d.line((x,y,x+6,y),fill="#ba99ab")
    d.line((x+4,y+3,x+12,y+3),fill="#eccbd0")
floor.save(OUT/"village-floor.png")


def cabin(name, width, body, roof):
    im = Image.new("RGBA",(width,70))
    d = ImageDraw.Draw(im)
    mid = width//2
    d.rectangle((8,31,width-9,66),fill=INK)
    d.rectangle((10,32,width-11,64),fill=body)
    for y in range(39,64,5):
        d.line((11,y,width-12,y),fill=BEAM)
        d.line((11,y+1,width-12,y+1),fill="#a47379")
    for x in (11,width-15):
        d.rectangle((x,33,x+3,64),fill=BEAM)
    d.rectangle((mid-7,44,mid+7,66),fill=INK)
    d.rectangle((mid-5,46,mid+5,64),fill="#986759")
    d.line((mid-2,46,mid-2,63),fill="#71454e")
    d.point((mid+3,55),fill=GLOW)
    for x in (19,width-26):
        d.rectangle((x-2,43,x+9,55),fill=BEAM)
        d.rectangle((x,45,x+7,52),fill=GLOW)
        d.line((x+4,45,x+4,52),fill="#995e4b")
        d.line((x,53,x+7,53),fill="#c48462")
    d.rectangle((width-25,8,width-17,25),fill=INK)
    d.rectangle((width-23,9,width-19,25),fill="#a16b72")
    d.rectangle((width-26,6,width-16,9),fill=SNOW)
    d.polygon([(2,33),(mid-11,7),(mid-1,4),(mid+12,9),(width-3,33),
               (width-1,39),(width-9,41),(8,40),(0,37)],fill=INK)
    d.polygon([(4,33),(mid-10,9),(mid,7),(mid+11,11),(width-5,33),
               (width-4,37),(width-11,38),(7,37)],fill=roof)
    for y in (22,28,34):
        left = mid-(y-5)
        d.line((max(5,left),y,width-max(6,left),y),fill="#74516b")
    d.polygon([(2,32),(mid-13,11),(mid-8,8),(mid-3,3),(mid+3,3),(mid+8,7),
               (mid+15,9),(width-3,30),(width-4,34),(width-13,34),(width-17,31),
               (mid+9,30),(mid+5,34),(mid-4,33),(mid-11,30),(17,33),(8,34)],fill=ICE)
    d.polygon([(4,31),(mid-12,11),(mid-6,9),(mid-3,4),(mid+3,4),(mid+7,8),
               (mid+14,10),(width-5,29),(width-12,30),(width-16,27),
               (mid+10,28),(mid+4,31),(mid-4,30),(mid-10,27),(17,30),(9,31)],fill=SNOW)
    d.line((mid,13,mid+9,20,mid+21,22),fill="#ded1e2")
    d.polygon([(mid-9,66),(mid+10,66),(mid+13,68),(mid+11,69),(mid-13,69)], fill=INK)
    d.line((mid-9,67,mid+9,67),fill="#b78878")
    im.save(OUT/f"{name}.png")


cabin("workshop", 91, "#95656c", "#935969")
cabin("cabin", 65, WOOD, "#785a79")
cabin("lodge", 73, "#996e75", "#795068")

im = Image.new("RGBA",(67,83))
d = ImageDraw.Draw(im)
d.rectangle((26,67,40,81),fill=INK)
d.rectangle((29,67,37,79),fill="#97695d")
for y, half in [(54,31),(41,27),(27,21),(16,14),(7,8)]:
    d.polygon([(33,y-11),(33+half,y+11),(33+half-2,y+17),(35,y+19),
               (22,y+17),(35-half,y+17),(33-half,y+12)],fill=INK)
    d.polygon([(33,y-7),(31+half,y+12),(30+half,y+15),(34,y+17),
               (22,y+15),(35-half,y+15),(35-half,y+12)],fill="#397477")
    d.polygon([(33,y-6),(31+half,y+11),(28+half,y+13),(38,y+12),(33,y+15),
               (25,y+12),(20,y+13),(36-half,y+12)],fill=ICE)
    d.polygon([(33,y-5),(29+half,y+10),(39,y+10),(33,y+13),(25,y+10),
               (38-half,y+11)],fill=SNOW)
for x,y in [(28,24),(41,33),(23,43),(48,49),(15,59),(34,60),(53,65),(28,72),(44,69)]:
    d.rectangle((x-1,y-1,x+1,y+1),fill="#913e59")
    d.point((x,y-1),fill="#f7ad8a")
for x,y in [(32,15),(31,39),(26,54),(38,51),(18,66),(48,59),(34,73)]:
    d.point((x,y),fill=GLOW)
d.polygon([(33,0),(35,5),(40,6),(36,9),(36,13),(33,11),(29,13),(30,9),(26,6),(31,5)],fill="#ac7050")
d.polygon([(33,2),(34,6),(37,6),(34,8),(35,11),(32,9),(30,10),(31,7),(29,6),(32,6)],fill=GLOW)
im.save(OUT/"festive-spruce.png")

fence = Image.new("RGBA",(45,16))
d=ImageDraw.Draw(fence)
d.rectangle((2,6,42,12),fill=INK)
d.rectangle((3,7,41,9),fill="#936678")
for x in (3,21,39):
    d.rectangle((x-1,3,x+3,15),fill=INK)
    d.rectangle((x,4,x+2,13),fill="#9e7179")
    d.rectangle((x-1,2,x+3,4),fill=ICE)
    d.line((x,2,x+2,2),fill=SNOW)
fence.save(OUT/"fence.png")
