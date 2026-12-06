"""Restore source blade pixels in front of headgear; never redraw the weapon."""
from PIL import Image, ImageDraw


def blade_mask(group: str, index: int, body: Image.Image) -> Image.Image:
    mask = Image.new("L", body.size)
    if group != "greatsword" or index != 3:
        return mask
    # Область исходного клинка; кожа исключается по палитре, движение не меняется.
    polygon = [(132, 15), (143, 24), (141, 48), (135, 66), (130, 90),
               (122, 129), (97, 126), (101, 108), (107, 81), (113, 57), (120, 28)]
    ImageDraw.Draw(mask).polygon(polygon, fill=255)
    selected = mask.load()
    pixels = body.convert("RGBA").load()
    for y in range(body.height):
        for x in range(body.width):
            r, g, b, a = pixels[x, y]
            if not a or b < r or b < g:
                selected[x, y] = 0
    return mask


def restore_foreground(group: str, index: int, body: Image.Image,
                       dressed: Image.Image) -> tuple[Image.Image, Image.Image]:
    mask = blade_mask(group, index, body)
    result = dressed.copy()
    result.paste(body, (0, 0), mask)
    return result, mask
