"""Paint the frozen passage at world scale and bake its matching wall collider."""
from math import cos, exp, sin, tau
from pathlib import Path
from random import Random
from struct import pack
import wave
from PIL import Image, ImageChops, ImageDraw, ImageFilter

PROJECT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star"
OUT = PROJECT / "art/cartoon/icicle-cave"
OUT.mkdir(exist_ok=True)
SIZE = (640, 384)
ROUTE = [
    (651,230),(609,227),(580,219),(550,221),(523,231),(485,236),(458,244),(421,242),
    (389,250),(350,243),(320,226),(294,222),(263,226),(236,240),(212,241),(181,228),
    (160,208),(160,184),(173,160),(199,152),(236,153),(269,159),(299,150),(331,146),
    (358,135),(392,137),(420,150),(447,151),(467,137),(488,137),(510,125),(522,102),
    (523,79),(505,60),(478,52),(453,60),(429,74),(411,71),(382,60),(349,66),(317,77),
    (285,81),(258,94),(228,94),(201,84),(174,87),(148,97),(121,115),(97,144),(84,179),
    (82,210),(93,240),(113,267),(144,286),(178,301),(210,313),(244,310),(270,297),
    (297,292),(325,301),(352,316),(382,324),(418,320),(452,311),(486,313),(523,304),
    (553,292),(585,285),(612,289),(652,291),
]

rng = Random(23)
mask = Image.new("L",SIZE)
ImageDraw.Draw(mask).polygon(ROUTE,fill=255)
floor = Image.new("RGB",SIZE,"#23243d")
d=ImageDraw.Draw(floor)

# Broad slabs occupy the dark rock surrounding the route.
for y in range(-20,405,21):
    for x in range(-30,665,34):
        left=x+rng.randrange(-9,10)+(y//21%2)*13
        top=y+rng.randrange(-6,7)
        w=rng.randrange(29,48)
        h=rng.randrange(13,25)
        d.polygon([(left,top+6),(left+6,top),(left+w-7,top-1),
                   (left+w,top+7),(left+w-5,top+h),(left+4,top+h-3)],
                  fill=rng.choice(("#302f48","#373650","#33344c","#2b2c45")),outline="#222439")
        d.line([(left+5,top+4),(left+13,top+1),(left+w-9,top+1)],fill="#42435c")
        d.line([(left+w-1,top+8),(left+w-7,top+h-1),(left+9,top+h-3)],fill="#282a42")

outer=mask.filter(ImageFilter.MaxFilter(27))
floor.paste("#20263e",(0,0,*SIZE),outer)
# A broad cave-wall face is projected up from the base on the back of the passage.
d=ImageDraw.Draw(floor)
for i,(a,b) in enumerate(zip(ROUTE,ROUTE[1:]+ROUTE[:1])):
    ax,ay=a; bx,by=b
    if bx<ax:
        depth=[20,28,21,34,25,30][i%6]
        d.polygon([(ax,ay),(bx,by),(bx-3,by-depth),(ax-3,ay-depth+3)],
                  fill=("#414761","#494e6a","#373e59")[i%3],outline="#252b45")
        mid_x=(ax+bx)//2
        mid_y=(ay+by)//2
        d.polygon([(bx-2,by-depth+1),(mid_x,mid_y-depth+4),(ax-3,ay-depth+4),
                   (ax-6,ay-depth+9),(mid_x-2,mid_y-depth+12),(bx,by-depth+7)],fill="#56627d")
        d.line([(ax-6,ay-depth+5),(mid_x,mid_y-depth+5),(bx+3,by-depth+2)],
               fill=("#697993","#6d7f96","#596983")[i%3])
        d.line([(mid_x+4,mid_y-depth+6),(mid_x-2,mid_y-depth+13),(mid_x,mid_y-6),
                (bx+4,by-4)],fill="#333951")
        d.line([(ax-5,ay-10),(mid_x+3,mid_y-10),(mid_x,mid_y-7)],
               fill="#58657e")
    else:
        d.line([a,b],fill="#626f86",width=4)
inside=Image.new("RGB",SIZE,"#667e98")
d=ImageDraw.Draw(inside)

# Low-contrast overlapping veins let packed frost read separately from gloss.
for y in range(384):
    for x in range(640):
        if not mask.getpixel((x,y)):
            continue
        band=sin(x*.027+y*.060)+sin(x*.069-y*.026)
        level=int(4*band + 7*sin(x*.008+y*.029))
        cold=max(0,(560-x))/560
        center=sin(x*.019)*9
        inside.putpixel((x,y),(102+level+int(center*.18),126+level+int(cold*4),151+level+int(cold*6)))
inside_edge=ImageChops.subtract(mask,mask.filter(ImageFilter.MinFilter(13)))
inside.paste("#596882",(0,0,*SIZE),inside_edge)
inner_edge=ImageChops.subtract(mask,mask.filter(ImageFilter.MinFilter(5)))
inside.paste("#8ba2b2",(0,0,*SIZE),inner_edge)
d=ImageDraw.Draw(inside)
for _ in range(950):
    x=rng.randrange(640); y=rng.randrange(384)
    d.line((x,y,x+rng.choice((1,2,3,5)),y),fill=rng.choice(("#7990a4","#8aa0af","#657d95","#7188a0")))
for x,y in [(560,262),(472,269),(344,279),(280,253),(151,257),(114,194),
            (177,133),(280,119),(374,110),(473,103)]:
    d.line([(x-11,y+4),(x-1,y),(x+3,y+1),(x+10,y-2),(x+16,y-2)],fill="#a0b7c4")
    d.line([(x+3,y+1),(x+6,y+5),(x+10,y+6)],fill="#809bb1")
    d.line([(x-5,y+7),(x-2,y+7)],fill="#b1c6d1")

# Outdoor light and windblown snow taper where the entrance meets the ice.
for x0,y0,rx,ry in [(642,263,55,25),(613,257,31,20),(588,248,14,9),(577,275,17,8)]:
    pts=[]
    for i in range(24):
        angle=i*tau/24
        r=1+.09*sin(i*1.9)
        pts.append((x0+cos(angle)*rx*r,y0+sin(angle)*ry*r))
    d.polygon(pts,fill="#99acbd")
    d.polygon([(x+4,y-2) for x,y in pts],fill="#b8c5d2")
    d.polygon([(x+12,y-2) for x,y in pts],fill="#c9d4df")
floor.paste(inside,(0,0),mask)

d=ImageDraw.Draw(floor)
# Short icicles wrap over the highlighted lip of the back-wall rock.
# Reuse the same depth and interpolation as the exposed wall faces above.
for i,(a,b) in enumerate(zip(ROUTE,ROUTE[1:])):
    if b[0]>a[0] or i%3==0:
        continue
    depth=[20,28,21,34,25,30][i%6]
    # Keep the original random stream for the shatter sound. Vertical
    # edges have no projected back wall, so they cannot support hanging ice.
    heights = [rng.randrange(5,12) for _ in range(3)]
    run = a[0]-b[0]
    if run < 11:
        continue
    for frac,h in zip((.25,.44,.63),heights):
        if frac>.5 and run<22:
            continue
        x=round(a[0]+(b[0]-a[0])*frac)-3
        y=round(a[1]+(b[1]-a[1])*frac)-depth+round(3*(1-frac))+4
        d.polygon([(x-4,y),(x-2,y-2),(x+3,y-2),(x+4,y),
                   (x+2,y+2),(x-2,y+2)],fill="#7896aa")
        d.polygon([(x-2,y+1),(x+2,y),(x+2,y+3),
                   (x,y+h),(x-1,y+h-1)],fill="#60849d",outline="#364a67")
        d.line([(x-2,y),(x,y),(x,y+3),(x-1,y+h-2)],fill="#accbd4")

# Give each fan a fractured ice apron where its facets meet the ground.
# The seven back-wall fans grow at the toe of the wall, on the edge of the
# floor. The foreground fan sits on a dark slab just outside the corridor.
for x,y,width,height in [(592,225,10,14),(434,246,9,17),(309,226,11,16),
                         (174,219,8,13),(150,135,9,16),(307,84,10,12),
                         (494,131,8,11),(473,311,10,14)]:
    if y > 300:
        d.polygon([(x-17,y+2),(x-11,y-6),(x+7,y-5),(x+17,y+1),
                   (x+10,y+6),(x-10,y+6)],fill="#3e4c64",outline="#29334d")
        d.line([(x-15,y+1),(x-9,y-4),(x+7,y-3)],fill="#65798c")
    d.polygon([(x-width,y),(x-4,y-3),(x+6,y-2),(x+width,y+1),
               (x+4,y+4),(x-5,y+3)],fill="#49566f")
    d.polygon([(x-width+1,y),(x-4,y-2),(x+4,y-1),(x+width-2,y+1),
               (x+3,y+3),(x-5,y+2)],fill="#68849b")
    d.line([(x-width+1,y),(x-5,y+1),(x-3,y)],fill="#8aa7b8")
    for ox,dy,h in [(-4,-1,height*2//3),(0,0,height),(5,1,height//2)]:
        px=x+ox; py=y+dy
        d.polygon([(px-3,py),(px-3,py-h+4),(px,py-h),(px+3,py-h+4),
                   (px+2,py-2),(px+4,py),(px+1,py+1)],
                  fill="#608da9",outline="#27364f")
        d.line([(px-1,py-1),(px-1,py-h+5),(px,py-h+2)],fill="#bad6df")
        d.line([(px-2,py),(px,py+1),(px+2,py)],fill="#789aae")
    d.point((x+width-2,y+1),fill="#a0b7c4")
# The blind end terminates at a frozen cascade with a compact overlook.
d.polygon([(431,74),(450,56),(462,35),(470,28),(484,33),(498,26),(514,35),
           (521,56),(515,70),(503,79),(485,82),(467,90),(455,85)],fill="#27354e")
d.polygon([(443,71),(459,53),(467,37),(474,38),(482,46),(489,42),(499,34),
           (510,40),(515,57),(508,69),(498,74),(487,74),(476,80),(467,83),(453,78)],
          fill="#5a819d")
d.polygon([(465,38),(473,34),(480,48),(478,59),(484,67),(473,73),(467,80),
           (460,74),(466,64),(462,55)],fill="#a9cbd6")
d.polygon([(494,44),(500,35),(505,38),(506,49),(502,58),(504,65),(497,72),
           (489,72),(490,62)],fill="#8bb2c9")
d.line([(473,37),(472,49),(469,58),(473,66),(466,76)],fill="#d9e7e8",width=2)
d.line([(500,39),(501,47),(497,53),(496,67)],fill="#c9dfe4",width=2)
d.line([(456,82),(466,85),(482,77),(493,79),(504,75)],fill="#778fa9")
# Fractured ice at the first shelf suggests what the active icicles can do.
for x,y,n in [(553,268,4),(559,265,3),(557,270,2),(548,272,2)]:
    d.line((x,y,x+n,y-2),fill="#aac5d3")
    d.point((x+n,y-2),fill="#d4e5e9")
# Darken the distant rock and let the existing ice carry the light between
# entrances. The player's sprite and the active hazard graphics sit above it.
for y in range(SIZE[1]):
    for x in range(SIZE[0]):
        red, green, blue = floor.getpixel((x,y))
        town_light = exp(-((x-627)/94)**2-((y-258)/56)**2)
        forest_light = exp(-((x-520)/52)**2-((y-106)/26)**2)
        walking_surface = mask.getpixel((x,y)) > 0
        shade = 0.86 if walking_surface else 0.75
        light = min(1.0, shade + .25*town_light + .18*forest_light)
        floor.putpixel((x,y), (round(red*light), round(green*light+7*forest_light),
                              round(blue*light+10*forest_light)))

# Damp shelves catch broken streaks of reflected light, away from warning rings.
d=ImageDraw.Draw(floor)
for x,y,width in [(572,279,15),(465,293,23),(334,236,14),(175,250,20),
                 (113,180,13),(275,108,19),(419,130,16)]:
    d.polygon([(x-width,y),(x-width//2,y-2),(x+width,y-1),
               (x+width//2,y+2),(x-4,y+2)],fill="#58758e")
    d.line([(x-7,y),(x-2,y),(x+1,y-1),(x+7,y-1)],fill="#7897ad")
    d.line([(x+3,y+1),(x+width-4,y+1)],fill="#63839b")

# The traverse continues under a higher, pale-rimmed forest-facing arch.
# Its apron lies on the existing floor, inside the unchanged collision edge.
d.polygon([(507,92),(513,82),(522,74),(532,73),(541,81),
           (545,94),(542,107),(535,117),(522,119),(510,114)],fill="#202f45")
d.polygon([(516,96),(517,87),(525,79),(531,79),(537,87),
           (538,101),(533,111),(524,115),(514,111)],fill="#477684")
d.polygon([(520,100),(522,90),(528,85),(533,88),(534,103),
           (529,111),(519,113)],fill="#9bc5cb")
d.polygon([(525,101),(528,95),(530,101),(529,108),(521,111)],fill="#c1dcdc")
d.polygon([(507,105),(520,105),(531,109),(522,118),(506,119),
           (492,115),(475,114),(488,110)],fill="#7aabb7")
d.polygon([(500,109),(514,109),(522,113),(511,116),(494,115),(484,113)],fill="#acced0")
d.line([(490,115),(503,116),(517,115)],fill="#628b9f")
d.polygon([(507,92),(513,82),(522,74),(532,73),(541,81),(545,94),
           (540,93),(534,82),(529,78),(520,81),(513,90),(511,99)],fill="#53647b",outline="#324058")
d.line([(513,85),(522,77),(531,76),(539,83)],fill="#8da7b7")
d.line([(512,94),(512,101),(509,106)],fill="#7195a9")
# Broken footprints in the exit wash lead east, away from the closed cascade.
for x,y in [(474,108),(484,105),(492,111),(500,107),(508,111)]:
    d.line([(x-1,y),(x+1,y),(x+2,y-1)],fill="#577889")
    d.point((x+1,y+1),fill="#9fbac5")
floor.save(OUT/"passage.png")

# The collider follows the exact painted floor edge. The eastern edge is
# outside the map limit so it does not introduce an invisible step at the exit.
coords=", ".join(str(value) for point in ROUTE for value in point)
(PROJECT/"icicle_cave_walls.tscn").write_text(
    '[gd_scene format=3]\n\n[node name="CaveWalls" type="StaticBody2D"]\n\n'
    '[node name="FloorEdge" type="CollisionPolygon2D" parent="."]\n'
    f'build_mode = 1\npolygon = PackedVector2Array({coords})\n', encoding="utf-8"
)

ice = Image.new("RGBA",(17,30))
d = ImageDraw.Draw(ice)
d.polygon([(1,2),(4,0),(12,0),(15,3),(13,9),(12,16),(9,27),(7,29),(5,20),(3,12)],
          fill="#759eb8",outline="#283752")
d.polygon([(4,3),(7,1),(8,9),(7,15),(8,25),(6,20),(4,12)],fill="#bce1e4")
d.polygon([(9,3),(14,3),(12,11),(10,17),(8,24),(9,12)],fill="#5787ad")
d.line([(5,4),(5,9),(6,13)],fill="#edf7f0")
d.point((9,4),fill="#eff4ee")
ice.save(OUT/"hanging-icicle.png")


AUDIO = PROJECT / "art/audio"
RATE = 22050

def save_audio(name, length, sample):
    with wave.open(str(AUDIO/name), "wb") as stream:
        stream.setparams((1,2,RATE,0,"NONE","not compressed"))
        frames = bytearray()
        for i in range(round(length*RATE)):
            t=i/RATE
            edge=min(1,t/.004,(length-t)/.03)
            frames.extend(pack("<h",round(32767*edge*sample(t))))
        stream.writeframes(frames)

def warning(t):
    value=0.0
    for start, freq in ((0.0,1250),(.29,1480),(.54,1650),(.70,1590),(.83,1900)):
        age=t-start
        if age>=0:
            value+=.17*(1-exp(-age*600))*exp(-age*31)*(sin(tau*freq*age)+.27*sin(tau*freq*2.12*age))
    return value

def fracture(t):
    tone=sum(weight*exp(-decay*t)*sin(tau*freq*t)
             for freq,weight,decay in [(241,.19,45),(580,.14,22),(1473,.18,25),(2517,.1,33)])
    return tone+.24*exp(-t*51)*rng.uniform(-1,1)

save_audio("icicle-warning.wav",.99,warning)
save_audio("icicle-shatter.wav",.29,fracture)
