"""Draw woodland species at world resolution, with a fixed trunk-foot socket."""
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

OUT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/cartoon/forest"
INK = "#161633"
SNOW = "#fff0d6"
ICE = "#949ed6"


def branch(draw, points, width, bark):
    draw.line(points, fill=INK, width=width + 2, joint="curve")
    draw.line(points, fill=bark, width=width, joint="curve")


def snow_cap(image, perimeter):
    draw = ImageDraw.Draw(image)
    draw.polygon(perimeter, fill=ICE)
    mask = Image.new("1", image.size)
    upper = Image.new("1", image.size)
    ImageDraw.Draw(mask).polygon(perimeter, fill=1)
    ImageDraw.Draw(upper).polygon([(x, y - 2) for x, y in perimeter], fill=1)
    image.paste(SNOW, (0, 0, *image.size), ImageChops.logical_and(mask, upper))


def pine(variant):
    frame = Image.new("RGBA", (44, 54))
    draw = ImageDraw.Draw(frame)
    crown_x = 20 if variant == 0 else 24
    branch(draw, [(22, 52), (20, 42), (22, 29), (crown_x, 13)], 5, "#a7664e")
    branch(draw, [(21, 37), (15, 29), (10, 26)], 2, "#91604c")
    branch(draw, [(22, 31), (27, 24), (35, 18)], 2, "#98604b")
    draw.line([(21, 50), (20, 42), (22, 34)], fill="#cc8a61")
    draw.line([(23, 45), (22, 40), (23, 36)], fill="#68455b")
    draw.point([(20, 45), (22, 33), (22, 49)], fill="#6d4855")
    if variant == 0:
        clusters = [
            [(3,24),(5,19),(10,16),(15,17),(17,21),(18,26),(14,30),(6,30),(2,28)],
            [(23,18),(27,14),(34,13),(39,15),(42,20),(41,25),(36,28),(29,27),(24,24)],
            [(8,16),(11,11),(16,10),(19,5),(26,4),(30,8),(33,8),(36,12),
             (35,17),(31,20),(26,19),(22,23),(15,23),(10,20)],
        ]
        caps = [
            [(3,23),(6,19),(11,17),(15,18),(17,22),(14,25),(9,24),(6,26),(4,25)],
            [(25,19),(27,15),(34,14),(38,16),(41,19),(39,23),(35,22),(32,24),(27,23)],
            [(10,15),(13,11),(17,10),(20,6),(26,5),(29,8),(32,9),(35,12),
             (32,15),(28,15),(25,17),(21,15),(18,18),(13,17)],
        ]
    else:
        clusters = [
            [(2,21),(5,16),(11,14),(16,16),(18,19),(22,21),(23,26),(19,30),(9,29),(4,27)],
            [(26,23),(28,19),(33,17),(39,18),(42,21),(42,26),(37,31),(30,30),(26,27)],
            [(11,14),(14,9),(20,9),(24,4),(29,3),(33,6),(36,6),(40,11),
             (40,16),(35,18),(30,18),(27,22),(20,20),(14,20),(10,17)],
        ]
        caps = [
            [(4,20),(7,16),(12,15),(16,17),(18,20),(21,22),(19,25),(14,24),(11,26),(6,24)],
            [(28,23),(31,19),(35,18),(40,20),(41,23),(38,26),(34,25),(31,27),(28,26)],
            [(12,14),(16,10),(21,10),(25,5),(29,4),(32,7),(36,7),(39,11),
             (37,14),(33,14),(29,16),(25,15),(22,17),(17,16),(13,17)],
        ]
    for outline, cap in zip(clusters, caps):
        draw.polygon(outline, fill=INK)
        body = [(x + (-1 if x >= 22 else 1), y + (-1 if y >= 18 else 1))
                for x, y in outline]
        draw.polygon(body, fill="#41858c")
        for x, y in outline[-4:-1]:
            draw.point((x, y - 2), fill="#326970")
        snow_cap(frame, cap)
    # Six angles move the high canopy in one-pixel steps, leaving the feet fixed.
    sheet = Image.new("RGBA", (frame.width * 6, frame.height))
    for index, bend in enumerate((-2, -1, -1, 0, 1, 2)):
        cel = Image.new("RGBA", frame.size)
        for y in range(frame.height):
            shift = round(bend * max(0, 39 - y) / 39)
            cel.paste(frame.crop((0, y, frame.width, y + 1)), (shift, y))
        sheet.paste(cel, (frame.width * index, 0))
    return sheet


def birch(variant):
    image = Image.new("RGBA", (33, 54))
    draw = ImageDraw.Draw(image)
    apex = 20 if variant == 0 else 13
    limb = "#acabba"
    paths = [
        ([(15,37),(10,30),(6,26),(4,18)], 2),
        ([(10,30),(10,24),(12,20)], 1),
        ([(17,31),(23,25),(26,19),(27,11)], 2),
        ([(25,21),(29,18),(30,14)], 1),
        ([(17,24),(14,19),(10,16),(8,9)], 1),
        ([(18,20),(22,15),(24,7)], 1),
    ]
    if variant:
        paths[0] = ([(16,38),(11,34),(6,29),(5,22)], 2)
        paths[2] = ([(17,34),(24,31),(28,24),(27,16)], 2)
        paths[4] = ([(16,23),(10,19),(6,12),(6,7)], 1)
    for points, width in paths:
        branch(draw, points, width, limb)
    draw.polygon([(13,52),(14,40),(15,29),(16,18),(apex-1,5),(apex,1),
                  (apex+2,5),(18,20),(19,32),(18,42),(20,52),(17,53)], fill=INK)
    draw.polygon([(14,51),(15,41),(16,30),(17,20),(apex,6),(apex+1,5),
                  (17,24),(18,33),(17,43),(19,51),(17,52)], fill="#e1dfdc")
    draw.line([(17,50),(16,41),(17,30)], fill="#a2aacc")
    for x, y, width in [(15,47,3),(16,42,2),(15,36,3),(17,31,2),(16,25,2)]:
        draw.line([(x, y), (x + width - 1, y)], fill="#45405c")
    snow_cap(image, [(5,27),(7,27),(10,29),(11,31),(9,31),(6,29)])
    snow_cap(image, [(22,25),(24,22),(26,21),(26,23),(24,26),(22,27)])
    return image


def oak():
    image = Image.new("RGBA", (48, 47))
    draw = ImageDraw.Draw(image)
    bark = "#805565"
    twigs = [
        ([(14,21),(10,15),(8,7),(10,3)], 2),
        ([(11,17),(6,15),(3,10)], 1),
        ([(20,21),(19,14),(21,8),(19,3)], 2),
        ([(21,10),(26,7),(28,2)], 1),
        ([(31,21),(31,13),(35,7),(34,3)], 2),
        ([(34,10),(40,8),(42,4)], 1),
        ([(39,22),(43,18),(44,13)], 2),
        ([(41,19),(46,17),(46,15)], 1),
    ]
    for points, width in twigs:
        branch(draw, points, width, bark)
    draw.polygon([(13,45),(17,40),(18,34),(16,29),(10,27),(5,25),(2,21),
                  (2,18),(5,19),(8,22),(14,23),(17,24),(16,20),(18,15),
                  (21,16),(21,22),(24,25),(27,23),(29,17),(32,15),
                  (34,17),(33,21),(37,21),(41,17),(44,19),(42,23),
                  (39,26),(32,27),(28,31),(27,39),(31,44),(33,45),
                  (27,46),(23,45),(17,46)], fill=INK)
    draw.polygon([(16,44),(19,40),(20,34),(18,28),(12,26),(7,24),
                  (4,21),(4,20),(8,23),(15,24),(19,26),(18,20),(19,17),
                  (20,17),(20,22),(24,27),(28,24),(30,18),(32,17),
                  (32,20),(31,23),(37,23),(42,19),(42,21),(39,25),
                  (32,26),(27,30),(25,39),(29,44),(26,44),(22,43),(18,45)], fill=bark)
    draw.line([(19,44),(21,37),(21,31),(19,25)], fill="#a67477", width=2)
    draw.line([(24,43),(23,39),(24,34)], fill="#543c54")
    snow_cap(image, [(4,21),(8,21),(11,22),(15,23),(17,25),(13,25),(8,24),(5,23)])
    snow_cap(image, [(29,22),(33,20),(36,21),(40,19),(43,19),(42,21),
                     (38,23),(35,23),(32,24),(29,24)])
    snow_cap(image, [(16,15),(17,13),(20,13),(21,16),(19,17),(17,16)])
    return image


for index in range(2):
    pine(index).save(OUT / f"scots-pine-{index + 1}.png")
    birch(index).save(OUT / f"birch-{index + 1}.png")
oak().save(OUT / "oak.png")
