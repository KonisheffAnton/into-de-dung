"""Restore the existing held arrow over armor; never draw or move its pixels."""
from PIL import Image, ImageDraw

# Проверенные участки перезарядки, где шлем закрывает исходную стрелу.
# Хвост и наконечник заданы в неизменном холсте 256², не в координатах карты.
ARROW_LINES = {
    13: ((90, 188), (123, 113)),
    14: ((100, 163), (180, 118)),
    15: ((111, 150), (195, 123)),
    16: ((111, 150), (195, 123)),
    17: ((109, 151), (184, 113)),
    18: ((108, 151), (163, 89)),
    19: ((106, 148), (139, 67)),
    20: ((103, 148), (118, 62)),
    21: ((104, 148), (108, 59)),
    22: ((102, 149), (102, 57)),
    23: ((99, 149), (97, 54)),
    24: ((100, 149), (100, 54)),
    25: ((102, 149), (111, 57)),
    26: ((107, 131), (158, 76)),
    27: ((117, 117), (192, 100)),
}


def arrow_mask(index, body, gear_alpha, dressed):
    mask = Image.new('L', body.size)
    if index not in ARROW_LINES:
        return mask
    tail, tip = ARROW_LINES[index]
    shaft = Image.new('L', body.size)
    ImageDraw.Draw(shaft).line([tail, tip], fill=255, width=5)
    point = Image.new('L', body.size)
    ImageDraw.Draw(point).ellipse((tip[0]-7, tip[1]-7, tip[0]+7, tip[1]+7), fill=255)
    left = max(0, min(tail[0]-3, tip[0]-7))
    right = min(body.width, max(tail[0]+4, tip[0]+8))
    top = max(0, min(tail[1]-3, tip[1]-7))
    bottom = min(body.height, max(tail[1]+4, tip[1]+8))
    for y in range(top, bottom):
        for x in range(left, right):
            red, green, blue, alpha = body.getpixel((x, y))
            if not alpha or not gear_alpha.getpixel((x, y)) or body.getpixel((x, y)) == dressed.getpixel((x, y)):
                continue
            # Кожа/серая майка не относятся к переднему плану стрелы.
            wood = 40 <= red < 190 and red > green + 10 and green > blue + 3 and green < 135
            outline = blue > red + 12 and blue > green + 10 and red < 110
            metal = red >= 125 and green >= 125 and blue >= 125
            if shaft.getpixel((x, y)) and (wood or outline) or point.getpixel((x, y)) and (outline or metal):
                mask.putpixel((x, y), 255)
    return mask
