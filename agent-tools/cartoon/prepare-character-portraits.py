"""Paint original winter portraits and their expression layers."""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/dialogue"
INK = "#30243d"
FUR = "#ebceaf"

def ruta(d):
    d.polygon([(2,63),(7,53),(20,46),(37,44),(53,49),(61,56),(63,63)],fill=INK)
    d.polygon([(5,63),(10,54),(22,49),(39,47),(53,51),(58,58),(60,63)],fill="#4a6d83")
    d.line([(7,61),(17,55),(24,56),(31,60),(44,54),(55,54)],fill="#759497",width=3)
    d.polygon([(11,24),(16,16),(40,13),(52,21),(56,36),(51,45),(53,51),
               (49,58),(43,58),(41,47),(28,50),(20,47),(16,54),(10,53),(8,46)],fill=INK)
    d.polygon([(13,27),(20,20),(39,17),(49,24),(53,35),(47,45),(50,51),
               (46,56),(43,53),(42,45),(25,47),(18,45),(14,51),(11,50),(10,45)],fill="#bd7156")
    d.line([(12,41),(16,44),(13,48),(16,50)],fill="#e99c76",width=2)
    d.line([(48,42),(45,47),(48,50),(46,53)],fill="#e99c76",width=2)
    d.line((11,50,16,50),fill=FUR,width=2)
    d.line((43,54,49,54),fill=FUR,width=2)
    d.polygon([(18,28),(28,24),(39,24),(48,29),(47,41),(42,47),
               (31,49),(22,44),(17,36)],fill="#ba7066")
    d.polygon([(19,30),(26,26),(39,25),(46,30),(45,37),(43,41),
               (37,46),(29,46),(22,42),(19,38)],fill="#edac91")
    d.line((22,40,25,40),fill="#d18579",width=2)
    d.line((41,39,44,38),fill="#d18579",width=2)
    d.point((35,38),fill="#b7776f")
    d.polygon([(9,28),(9,20),(14,12),(23,6),(34,4),(44,7),(51,13),
               (55,21),(53,25),(47,27),(39,23),(26,24),(17,28)],fill=INK)
    d.polygon([(11,24),(13,17),(19,11),(27,7),(37,6),(45,10),(50,15),(52,21),
               (47,23),(39,20),(25,21),(17,25)],fill="#7f5477")
    d.line([(14,19),(21,13),(30,10),(40,10),(45,13)], fill="#ba86a2",width=2)
    d.line([(11,24),(21,20),(32,18),(43,19),(52,22)],fill="#a57599",width=2)
    d.polygon([(21,45),(30,48),(40,47),(46,44),(48,50),(42,55),(31,57),(21,53),
               (21,61),(16,63),(16,53)],fill="#d88e82",outline=INK)
    d.line([(23,48),(30,51),(39,50),(45,47)],fill="#f3b49d",width=2)
    return (27,33),(40,32),(34,42),"#814e50"

def ele(d):
    d.polygon([(2,63),(8,51),(16,48),(25,44),(37,44),(52,49),(60,57),(62,63)],fill=INK)
    d.polygon([(5,63),(10,55),(20,52),(31,47),(42,48),(53,54),(59,63)],fill="#93465c")
    d.line([(5,62),(15,56),(27,54),(30,60),(31,63)],fill="#c07178",width=3)
    d.polygon([(9,40),(10,28),(16,18),(25,14),(30,2),(34,5),(38,14),(47,19),
               (53,26),(55,41),(52,47),(44,52),(19,52),(11,47)],fill="#5c304c",outline=INK,width=2)
    d.polygon([(12,34),(15,24),(22,18),(29,15),(32,7),(36,16),(46,21),
               (50,29),(50,39),(46,47),(41,49),(20,49),(13,44)],fill="#864560")
    d.line([(14,32),(21,23),(28,21),(34,17),(43,21),(48,26)],fill="#c4727b",width=3)
    d.ellipse((26,1,35,10),fill=FUR,outline=INK)
    d.line((29,4,34,4),fill="#fff0d6")
    d.polygon([(19,29),(25,23),(38,22),(46,28),(48,34),(44,44),(39,49),(31,50),
               (22,45),(17,38)],fill="#cc887e",outline="#59384d")
    d.polygon([(21,30),(27,25),(38,24),(43,29),(45,33),(42,41),(38,46),
               (33,47),(25,43),(20,37)],fill="#f6c3a5")
    d.polygon([(18,30),(23,25),(31,24),(29,28),(24,29),(20,34)],fill="#e2aaa0")
    d.line([(19,38),(20,42),(24,44)],fill="#d8a19a",width=2)
    d.line((34,36,33,40,36,39),fill="#c78e79")
    d.line((25,39,28,40),fill="#d89588")
    d.line((41,38,43,38),fill="#d89588")
    d.polygon([(17,45),(22,47),(29,49),(38,48),(44,45),(49,48),(47,52),
               (41,57),(31,58),(21,55),(16,50)],fill=FUR,outline=INK)
    d.line([(19,50),(29,54),(38,53),(45,49)],fill="#fff0d6",width=2)
    return (27,34),(40,33),(34,43),"#87515f"

def mika(d):
    d.polygon([(2,63),(7,52),(17,48),(26,44),(39,45),(53,49),(60,55),(62,63)],fill=INK)
    d.polygon([(6,63),(10,54),(22,50),(33,49),(53,52),(58,59),(59,63)],fill="#b87855")
    d.line([(10,57),(20,53),(29,55),(34,60)],fill="#d49f6f",width=3)
    d.line([(47,50),(42,55),(34,59),(29,63)],fill="#614357",width=4)
    d.line([(47,51),(43,55),(35,59),(30,63)],fill="#a76b75")
    d.polygon([(13,25),(19,18),(34,15),(46,17),(50,24),(50,33),(54,38),(52,44),
               (44,49),(34,50),(24,48),(17,43),(12,37)],fill="#ad645c",outline=INK,width=2)
    d.polygon([(15,30),(22,23),(34,21),(44,24),(47,31),(47,35),(51,40),
               (47,44),(41,47),(30,47),(22,44),(18,39)],fill="#e5a487")
    d.polygon([(15,27),(20,22),(27,22),(25,28),(21,29),(20,35),(17,37),
               (15,33)],fill="#573b51")
    d.line((26,39,30,39),fill="#cf8276",width=2)
    d.line((44,38,47,37),fill="#cf8276",width=2)
    d.polygon([(34,34),(37,33),(40,36),(39,38),(35,38)],fill="#c4836e")
    d.polygon([(9,26),(10,19),(16,12),(24,8),(33,8),(38,2),(45,5),(46,10),
               (51,14),(55,24),(53,28),(41,25),(30,26),(18,29),(12,29)],fill="#427a7e",outline=INK,width=2)
    d.polygon([(15,20),(22,14),(33,12),(40,6),(45,8),(44,12),(50,17),
               (51,20),(42,18),(33,19),(24,19),(17,22)],fill="#76aaa4")
    d.line([(12,25),(23,22),(35,21),(45,20),(53,23)],fill="#294c56",width=3)
    d.line([(24,48),(31,51),(42,50),(49,46)],fill="#e18970",width=4)
    return (28,33),(43,32),(37,43),"#7e4955"

def cel(draw):
    im=Image.new("RGBA",(64,64))
    draw(ImageDraw.Draw(im))
    return im

def expression(d,name,eyes,mood,state):
    for index,(x,y) in enumerate(eyes):
        brow="#6c4359" if name!="ruta" else "#965747"
        tilt=(1 if index==0 else -1) if mood==2 else 0
        d.line([(x-3,y-4+tilt),(x-1,y-6),(x+2,y-5-tilt)],fill=brow)
        if state==1:
            d.line([(x-2,y),(x,y+1),(x+2,y)],fill=INK)
        else:
            d.polygon([(x-3,y),(x-1,y-1),(x+2,y-1),(x+3,y),
                       (x+2,y+2),(x-2,y+2)],fill="#ffecd2")
            d.line((x-2,y-1,x+2,y-1),fill=INK)
            eye=x+(1 if state==2 else 0)
            d.rectangle((eye-1,y,eye,y+2),fill="#50394c" if name=="mika" else "#53606b")
            d.point((eye-1,y),fill=INK)
        if name=="elin":
            d.rounded_rectangle((x-5,y-3,x+5,y+4), radius=3,outline="#60404e")
            d.line((x-3,y-3,x-1,y-3),fill="#b98866")
    if name=="elin":
        d.line((eyes[0][0]+5,33,eyes[1][0]-5,33),fill="#60404e")

def paint(name,face):
    sheet=Image.new("RGBA",(448,192))
    base=Image.new("RGBA",(64,64))
    eye_a,eye_b,origin,lip=face(ImageDraw.Draw(base))
    sheet.paste(base,(0,0))
    x,y=origin
    for mood in range(3):
        for state in range(3):
            sheet.paste(cel(lambda d: expression(d,name,(eye_a,eye_b),mood,state)),
                        ((state+1)*64,mood*64))
        sheet.paste(cel(lambda d: d.line([(x-3,y),(x,y+(1 if mood==1 else 0)),
                    (x+3,y-(1 if mood==2 else 0))],fill=lip)),(4*64,mood*64))
    for index,(width,depth) in enumerate(((3,1),(3,3),(4,2),(2,3),(3,1))):
        def mouth(d):
            d.polygon([(x-width,y),(x-1,y-1),(x+width,y),(x+width-1,y+depth),
                       (x-width+1,y+depth)],fill=lip)
            if index in (2,4):
                d.line((x-2,y,x+1,y),fill="#ffecd2")
            if depth>1:
                d.point((x,y+depth),fill="#df8b83")
        sheet.paste(cel(mouth),((5+index%2)*64,(index//2)*64))
    sheet.save(OUT/(name+"-portrait.png"))

if __name__=="__main__":
    for name,face in (("ruta",ruta),("elin",ele),("mika",mika)):
        paint(name,face)
