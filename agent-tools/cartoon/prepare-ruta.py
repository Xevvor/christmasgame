"""Paint Rūta's plum cap, copper braids and slate-blue winter coat."""
from pathlib import Path
from PIL import Image, ImageDraw

ART = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art"
INK, HAIR, CAP, COAT, SCARF = "#30243b", "#9e5040", "#755279", "#426278", "#c47b70"
SKIN, LIGHT = "#dc9a80", "#f7bfa0"

def world(direction, column):
    im = Image.new("RGBA", (24, 32))
    d = ImageDraw.Draw(im)
    phase = (0, 0, 1, 0, 1, 0, 0, 1, 0)[column]
    d.polygon([(7,19),(15,19),(18,26),(16,28),(7,28),(5,26)], fill=INK)
    d.polygon([(8,20),(14,20),(16,26),(7,26)], fill=COAT)
    d.line([(6,23),(8,21),(11,22),(15,21),(17,23)], fill="#68929a", width=2)
    d.rectangle((8,27,10,30-phase),fill=INK)
    d.rectangle((13,27,15,29+phase),fill=INK)
    d.point((11,24),fill="#dfb499")
    side = {"right":2,"down_right":1,"up_right":1,"left":-2,"up_left":-1,"down_left":-1}.get(direction,0)
    back = direction.startswith("up")
    d.polygon([(7,9-phase),(15,7-phase),(19,12-phase),(18,18-phase),(16,19-phase),
               (16,22-phase),(13,22-phase),(12,18-phase),(8,20-phase),(5,18-phase),(5,13-phase)],fill=INK)
    d.polygon([(7,12-phase),(16,10-phase),(18,15-phase),(16,18-phase),(15,21-phase),
               (14,21-phase),(13,17-phase),(8,18-phase),(6,16-phase)],fill=HAIR)
    if not back:
        d.polygon([(8+maxi(side,0),12-phase),(15+mini(side,0),11-phase),
                   (17+mini(side,0),14-phase),(15+mini(side,0),18-phase),(9+maxi(side,0),17-phase)],fill=SKIN)
        d.line((10+side,14-phase,13+side,14-phase),fill=LIGHT)
        for eye in ([13+side] if abs(side)==2 else [9+side,14+side]):
            d.point((eye,14-phase),fill=INK)
    d.polygon([(5,13-phase),(6,8-phase),(9,5-phase),(13,4-phase),(16,6-phase),
               (18,9-phase),(19,12-phase),(16,12-phase),(13,11-phase),(8,13-phase)],fill=INK)
    d.polygon([(6,11-phase),(8,7-phase),(13,5-phase),(16,7-phase),(17,10-phase),
               (12,10-phase),(8,12-phase)],fill=CAP)
    d.line([(7,11-phase),(10,9-phase),(16,9-phase)],fill="#bc8ca5")
    d.line([(7,19),(12,20),(16,19)],fill=SCARF,width=2)
    d.line((14,21,15+phase,24),fill=SCARF)
    return im

def maxi(a,b): return max(a,b)
def mini(a,b): return min(a,b)

for name, rows in (("ruta", ("down","right","up","left")),
                   ("ruta-diagonals", ("down_right","up_right","up_left","down_left"))):
    sheet = Image.new("RGBA", (216,128))
    for row, facing in enumerate(rows):
        for frame in range(9):
            sheet.paste(world(facing,frame),(24*frame,32*row))
    sheet.save(ART / "cartoon/town" / f"{name}.png")

sheet = Image.new("RGBA",(448,192))
base = Image.new("RGBA",(64,64))
d = ImageDraw.Draw(base)
d.polygon([(2,64),(6,53),(15,47),(23,43),(42,43),(54,48),(61,56),(64,64)],fill=INK)
d.polygon([(5,64),(9,54),(19,49),(39,45),(53,50),(59,58),(60,64)],fill=COAT)
d.line([(9,60),(19,55),(28,57),(41,52),(54,52)],fill="#68929a",width=3)
d.polygon([(13,21),(21,13),(38,12),(48,19),(54,29),(53,46),(48,52),(48,61),
           (39,63),(35,52),(22,49),(13,44),(10,35)],fill=INK)
d.polygon([(14,25),(24,17),(39,17),(49,24),(51,39),(48,50),(46,60),(40,60),
           (37,51),(25,48),(16,42),(13,36)],fill=HAIR)
d.polygon([(21,27),(34,22),(44,26),(49,33),(47,43),(41,48),(32,49),(24,45),(19,38)],fill=SKIN)
d.polygon([(22,29),(30,24),(42,26),(46,32),(43,38),(46,41),(39,46),(31,46),(23,41)],fill=LIGHT)
d.line((27,40,30,40),fill="#d6877b",width=2)
d.line((42,39,45,38),fill="#d6877b",width=2)
d.point((37,38),fill="#ba745e")
d.line([(44,45),(42,51),(45,54),(41,59)],fill="#d17d58",width=2)
d.polygon([(10,30),(10,22),(15,14),(22,9),(31,6),(40,8),(47,13),(51,21),(53,25),
           (47,27),(39,24),(30,24),(20,28),(15,31)],fill=INK)
d.polygon([(12,26),(14,19),(20,13),(29,9),(36,9),(44,13),(49,22),(43,22),(34,21),
           (24,23),(18,26)],fill=CAP)
d.line([(13,26),(20,23),(30,20),(39,20),(48,23)],fill="#bc8ca5",width=2)
d.line([(16,20),(23,15),(30,13),(35,13)],fill="#956988",width=2)
d.polygon([(22,45),(29,49),(38,48),(44,45),(47,49),(42,54),(30,56),(21,52)],fill=SCARF)
d.line([(23,48),(30,52),(37,51),(43,48)],fill="#e99b83",width=2)
sheet.paste(base,(0,0))
for mood in range(3):
    for state in range(3):
        layer = Image.new("RGBA",(64,64))
        d = ImageDraw.Draw(layer)
        for x,y in ((28,34),(42,33)):
            d.line([(x-3,y-4),(x,y-6+(mood==2)),(x+2,y-5-(mood==2))],fill="#8d513e")
            if state == 1:
                d.line([(x-2,y),(x,y+1),(x+2,y)],fill=INK)
            else:
                d.rectangle((x-2,y-1,x+2,y+2),fill="#fff2dc")
                d.line((x-2,y-1,x+2,y-1),fill=INK)
                d.rectangle((x-1+(state==2),y,x+(state==2),y+2),fill="#47384c")
        sheet.paste(layer,((state+1)*64,mood*64))
    d = ImageDraw.Draw(sheet)
    d.line([(4*64+32,mood*64+42),(4*64+35,mood*64+42+(mood==1)),
            (4*64+39,mood*64+42)],fill="#854b50")
for index, (width,depth) in enumerate(((3,1),(3,3),(4,2),(2,3),(4,1))):
    x, y = (5+index%2)*64+35, (index//2)*64+42
    d.polygon([(x-width,y),(x-1,y-1),(x+width,y),(x+width-1,y+depth),
               (x-width+1,y+depth)],fill="#854b50")
    if depth>1:
        d.point((x,y+depth),fill="#e78b81")
sheet.save(ART / "dialogue/ruta-portrait.png")
