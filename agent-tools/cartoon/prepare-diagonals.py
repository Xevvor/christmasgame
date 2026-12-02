"""Draw three-quarter pixel clusters over the existing actor stride cels."""

from pathlib import Path

from PIL import Image, ImageDraw

ART = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/cartoon"
INK = "#161633"
CREAM = "#fff0d6"
PEACH = "#f8bf99"


def paint_head(frame, name, side, rear):
    draw = ImageDraw.Draw(frame)

    def polygon(points, color):
        draw.polygon([(12 + side * x, y) for x, y in points], fill=color)

    def pixels(points, color):
        draw.point([(12 + side * x, y) for x, y in points], fill=color)

    if name == "traveler":
        if rear:
            polygon([(3, 13), (6, 12), (7, 14), (6, 17), (4, 17), (4, 15)], INK)
            polygon([(5, 14), (6, 13), (6, 16), (5, 17)], "#4e528b")
            return
        polygon([(-5, 13), (6, 13), (7, 17), (5, 18), (-6, 18)], INK)
        polygon([(-5, 14), (-2, 14), (-2, 17), (-5, 17)], "#383e71")
        polygon([(-1, 15), (3, 14), (5, 15), (6, 17), (0, 17)], PEACH)
        pixels([(1, 16), (4, 15)], INK)
        pixels([(5, 17)], "#ed927e")
    elif name == "elin":
        if rear:
            polygon([(2, 12), (5, 12), (7, 14), (7, 16), (5, 17), (3, 16)], "#573451")
            pixels([(6, 14), (7, 15), (6, 16)], CREAM)
            return
        polygon([(-7, 10), (4, 10), (7, 13), (7, 16), (4, 17), (-5, 17), (-8, 15)], "#713153")
        polygon([(-3, 14), (-1, 12), (3, 11), (5, 12), (6, 14), (7, 15), (5, 17), (-2, 17)], CREAM)
        pixels([(0, 13), (-1, 14), (1, 14), (0, 15), (2, 14), (3, 13), (4, 12), (5, 13)], "#573451")
        pixels([(0, 14), (4, 13), (5, 15)], PEACH)
        pixels([(2, 16)], "#a2687d")
        pixels([(-6, 16), (-5, 17)], "#a2687d")
    else:
        if rear:
            polygon([(2, 12), (5, 11), (6, 13), (7, 14), (5, 15), (2, 15)], "#41858c")
            pixels([(6, 14), (5, 15)], "#82506b")
            return
        polygon([(-6, 12), (5, 12), (7, 14), (7, 15), (5, 16), (-5, 16)], "#573451")
        polygon([(-3, 12), (1, 12), (0, 13), (-4, 14), (-5, 13)], "#62adb1")
        polygon([(-2, 14), (2, 13), (5, 13), (6, 15), (-1, 15)], PEACH)
        pixels([(1, 14), (4, 13)], INK)
        pixels([(5, 15)], "#ed927e")


def paint_coat(frame, name, side, rear):
    draw = ImageDraw.Draw(frame)
    if name == "traveler":
        start, stop, shadow = 21, 24, (87, 52, 81, 255)
        cloth = {(130, 80, 107, 255), (162, 104, 125, 255)}
    elif name == "elin":
        start, stop, shadow = 21, 24, (113, 49, 83, 255)
        cloth = {(162, 61, 85, 255)}
    else:
        start, stop, shadow = 19, 24, (167, 117, 69, 255)
        cloth = {(216, 155, 83, 255)}
    # The near sleeve shows more of its side panel. Preserve cuffs and the
    # asymmetric scarf, satchel and clasp pixels from each source cel.
    for y in range(start, stop):
        for offset in range(3 + (y - start) // 2, 7):
            x = 12 - side * offset
            if frame.getpixel((x, y)) in cloth:
                draw.point((x, y), fill=shadow)
    if rear:
        return
    # The coat front turns toward the face, shifting only the clasp detail.
    clasp = {"traveler": (216, 155, 83, 255), "elin": (255, 211, 101, 255)}.get(name)
    if clasp:
        for y in range(start, stop):
            for x in range(9, 15):
                if frame.getpixel((x, y)) == clasp and frame.getpixel((x + side, y)) in cloth:
                    replacement = frame.getpixel((x + side, y))
                    draw.point((x, y), fill=replacement)
                    draw.point((x + side, y), fill=clasp)
                    break


for name in ("traveler", "elin", "mika"):
    sheet = Image.open(ART / f"{name}.png").convert("RGBA")
    result = Image.new("RGBA", sheet.size)
    for row, (front_back, side) in enumerate(((0, 1), (2, 1), (2, -1), (0, -1))):
        for col in range(9):
            left = col * 24
            top = front_back * 32
            frame = sheet.crop((left, top, left + 24, top + 32))
            paint_head(frame, name, side, front_back == 2)
            paint_coat(frame, name, side, front_back == 2)
            # The two contact cels share a silhouette. Light the boot that
            # takes the weight on this half of the diagonal stride.
            if col == (6 if side > 0 else 3):
                left_boot, right_boot = (10, 29), (14, 29)
                highlight, shadow = frame.getpixel(left_boot), frame.getpixel(right_boot)
                frame.putpixel(left_boot, shadow)
                frame.putpixel(right_boot, highlight)
            result.paste(frame, (left, row * 32))
    result.save(ART / f"{name}-diagonal.png")
