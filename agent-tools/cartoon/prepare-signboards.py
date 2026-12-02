"""Native-pixel wooden boards, used at matching proportions in both views."""
from pathlib import Path
import math, random, struct, sys, wave
from PIL import Image, ImageDraw

root=Path(__file__).resolve().parents[2]
project=root/"GodotFiles/shattered-star"
art=project/"art/cartoon/signs"
art.mkdir(exist_ok=True)
sound=project/"art/audio"
sound.mkdir(exist_ok=True)
previews=root/"agent-tools/audio-previews"
previews.mkdir(exist_ok=True)
for directed in (False,True):
    picture=Image.new("RGBA",(212,93))
    d=ImageDraw.Draw(picture)
    d.polygon([(96,46),(112,45),(115,88),(111,92),(96,91),(94,77)],fill="#382b39")
    d.polygon([(98,51),(109,49),(112,88),(103,89),(98,87)],fill="#81543e")
    d.line([(104,55),(106,69),(105,81)],fill="#a3704b",width=2)
    outer=[(12,21),(24,17),(151,18),(174,12),(204,35),(208,40),(178,62),(157,55),(29,59),(12,54),(7,48),(10,32)]
    inner=[(15,24),(26,21),(151,23),(174,17),(201,38),(199,42),(177,57),(157,51),(29,55),(15,51),(12,47)]
    if not directed:
        outer=[(13,20),(26,17),(173,17),(197,21),(202,30),(198,53),(184,59),(26,59),(9,52),(7,40)]
        inner=[(15,24),(27,21),(172,21),(194,25),(198,32),(194,51),(183,55),(27,55),(13,50),(11,40)]
    d.polygon(outer,fill="#382731")
    d.polygon(inner,fill="#885638")
    d.line([(18,36),(38,36),(41,38),(121,36),(140,37),(170,34),(193,37)],fill="#704332",width=2)
    d.line([(19,48),(33,49),(50,47),(66,48),(70,46),(93,47)],fill="#b07949")
    d.line([(58,29),(74,27),(87,29),(106,27),(120,28),(132,26)],fill="#a26c45")
    d.line([(116,49),(138,46),(154,47),(165,44),(178,45)],fill="#a26c45")
    for x,y in [(23,33),(28,48),(166,29),(170,48)]:
        d.rectangle((x,y,x+2,y+2),fill="#54372f")
        d.point((x,y),fill="#d0a272")
    d.polygon([(10,21),(15,15),(24,12),(43,12),(52,8),(75,9),(83,12),(112,11),(130,14),(147,12),(170,7),(180,11),(185,17),(177,21),(165,19),(151,24),(127,20),(111,21),(109,26),(103,24),(101,21),(79,21),(72,20),(60,24),(50,21),(37,23),(32,26),(27,22),(16,25)],fill="#94a7c7")
    d.polygon([(13,20),(18,15),(24,13),(43,13),(52,9),(75,10),(84,13),(111,12),(130,15),(147,13),(170,8),(179,12),(182,16),(173,18),(165,16),(147,20),(129,18),(111,18),(104,21),(88,18),(71,18),(60,21),(50,17),(40,20),(29,18),(20,21)],fill="#edf2fc")
    for x,y in [(104,23),(33,23),(152,22)]:
        d.polygon([(x,y),(x+2,y),(x+1,y+5)],fill="#c9d6eb")
    name="east" if directed else "plain"
    picture.save(art/(name+".png"))
    if directed:
        picture.transpose(Image.Transpose.FLIP_LEFT_RIGHT).save(art/"west.png")

def synth(name, duration, seed, gain):
    rate=44100
    rng=random.Random(seed)
    samples=[]
    movement=0
    for i in range(round(rate*duration)):
        t=i/rate
        movement += .16*(rng.uniform(-1,1)-movement)
        envelope=math.sin(math.pi*max(0,min(1,(t-.012)/(.73*duration))))**1.7
        slide=(.15*movement+.026*math.sin(math.tau*(109*t+23*t*t)))*envelope
        knocks=0
        for start,strength in ((.035,.10),(.79*duration,.16)):
            age=t-start
            if age>=0:
                knocks += strength*min(age/.003,1)*math.exp(-age*48)*(
                    math.sin(math.tau*156*age)+.27*math.sin(math.tau*363*age))
        end_fade=min(1,(duration-t)/.034)
        samples.append(round(32767*gain*end_fade*(slide+knocks)))
    with wave.open(str(name),"wb") as file:
        file.setparams((1,2,rate,0,"NONE","not compressed"))
        file.writeframes(struct.pack(f"<{len(samples)}h",*samples))
    print(name.name, duration, max(map(abs,samples)))

synth(sound/"wooden-sign-lift.wav", .43, 107, .93)
if "--preview" in sys.argv:
    synth(previews/"wooden-sign-lift-b.wav", .51, 91, .78)
