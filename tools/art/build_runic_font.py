"""Build the selected PixelLab #12 outlines; see the asset README for dependencies."""
from pathlib import Path
import hashlib
import json
import string

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "docs/art/font-twenty-pixellab-20261125"
OUT = ROOT / "assets/ui/combat_fonts/runic_readable.ttf"
ART = ROOT / "docs/art/font-runic-integration-20261125"
FAMILY = "Combat Runic Readable"
CAP = 583
EM = 1000
CYRILLIC = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
SYMBOLS = " +-−%.,:;/=!?()[]·×—"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def spans(mask):
    xs = np.where(mask.any(axis=0))[0]
    gaps = [(a, b) for a, b in zip(xs[:-1], xs[1:]) if b > a + 1]
    return list(zip([int(xs[0])] + [int(b) for a, b in gaps],
                    [int(a + 1) for a, b in gaps] + [int(xs[-1] + 1)]))


def polygon_glyph(mask, baseline, scale, bearing=42):
    # Увеличение даёт границы пикселя, а упрощение убирает растровую лестницу
    # на диагоналях. Прямые и угловые формы выбранного листа сохраняются.
    pixels = cv2.resize(mask.astype(np.uint8), None, fx=8, fy=8,
                        interpolation=cv2.INTER_NEAREST)
    contours, hierarchy = cv2.findContours(pixels, cv2.RETR_TREE, cv2.CHAIN_APPROX_SIMPLE)
    pen = TTGlyphPen(None)
    for i, contour in enumerate(contours):
        points = cv2.approxPolyDP(contour, 0.55 * 8, True).reshape(-1, 2)
        if len(points) < 3:
            continue
        points = [(round(bearing + float(x) / 8 * scale),
                   round((baseline - float(y) / 8) * scale)) for x, y in points]
        area = sum(x * points[(j + 1) % len(points)][1] -
                   y * points[(j + 1) % len(points)][0] for j, (x, y) in enumerate(points))
        depth, parent = 0, int(hierarchy[0][i][3])
        while parent >= 0:
            depth += 1
            parent = int(hierarchy[0][parent][3])
        if (area > 0) == (depth % 2 == 0):
            points.reverse()
        pen.moveTo(points[0])
        for point in points[1:]:
            pen.lineTo(point)
        pen.closePath()
    return pen.glyph(), round(mask.shape[1] * scale + 2 * bearing)


def main():
    ART.mkdir(parents=True, exist_ok=True)
    source_path = SOURCE / "pixellab/12.png"
    receipt = json.loads((SOURCE / "receipts/12.json").read_text(encoding="utf-8"))
    assert sha(source_path) == receipt["sha256"], "Selected source changed"
    rgb = np.asarray(Image.open(source_path).convert("RGB"))
    white = np.min(rgb, axis=2) > 155
    records = {}

    def add_row(chars, y0, y1, baseline, cap_height, boxes=None):
        boxes = boxes or spans(white[y0:y1])
        assert len(chars) == len(boxes), (chars, boxes)
        for char, (x0, x1) in zip(chars, boxes):
            records[char] = {"mask": white[y0:y1, x0:x1].copy(),
                             "baseline": baseline - y0, "scale": CAP / cap_height,
                             "source_box": [x0, y0, x1, y1]}

    add_row(string.digits, 24, 48, 48, 24)
    add_row(string.ascii_uppercase, 62, 86, 82, 20)
    add_row(string.ascii_lowercase, 93, 122, 116, 23)
    add_row("АБВГДЕЁЖЗИЙКЛМНОПР", 123, 155, 150, 20)
    # Щ/Ъ соприкасаются, а Ы имеет отдельный правый штрих: границы заданы явно.
    upper_cyr = [(20,35),(37,54),(55,73),(75,98),(100,118),(121,140),
                 (141,157),(161,184),(188,215),(214,236),(239,262),
                 (266,281),(285,300),(303,327),(329,346)]
    add_row("СТУФХЦЧШЩЪЫЬЭЮЯ", 163, 189, 183, 20, upper_cyr)
    lower_first = spans(white[195:224])
    lower_first[3:4] = [(72,84), (84,103)]
    add_row("абвгдеёжзийклмнопр", 195, 224, 218, 23, lower_first)
    lower_cyr = [(20,33),(35,50),(51,67),(69,91),(93,108),(110,127),
                 (128,143),(146,167),(170,193),(192,209),(212,231),
                 (234,247),(249,262),(265,286),(289,303)]
    add_row("стуфхцчшщъыьэюя", 229, 257, 251, 23, lower_cyr)
    # Удаляется только кусочек соседнего символа у общей границы; формы не дорисованы.
    for char, box in [("Щ", (212,163,215,180)), ("Ъ", (214,180,215,189)),
                      ("щ", (191,229,193,247)), ("ъ", (192,247,193,257))]:
        x0,y0,_,_ = records[char]["source_box"]
        a,b,c,d = box
        records[char]["mask"][b-y0:d-y0,a-x0:c-x0] = False
        records[char]["remove_neighbor_box"] = list(box)
    add_row("+−×/=%!?.,:;()[]", 261, 289, 283, 20)
    # Знаки выравниваются по оси цифр, как в выбранной примерке на поле.
    for char in "+−×=":
        ys = np.where(records[char]["mask"])[0]
        records[char]["baseline"] = (int(ys.min()) + int(ys.max()) + 1) / 2 + 10
    records["-"] = dict(records["−"], derived_from="−")
    records["—"] = dict(records["−"], derived_from="−", width_factor=1.8)
    records["·"] = dict(records["."], derived_from=".")
    dot_y = np.where(records["·"]["mask"])[0]
    records["·"]["baseline"] = (int(dot_y.min()) + int(dot_y.max()) + 1) / 2 + 10

    glyphs, metrics, cmap = {}, {}, {}
    notdef = np.ones((20,14), dtype=bool)
    notdef[3:-3,3:-3] = False
    glyphs[".notdef"], advance = polygon_glyph(notdef, 20, CAP/20)
    metrics[".notdef"] = (advance, 42)
    glyphs["space"] = TTGlyphPen(None).glyph()
    metrics["space"] = (240, 0)
    cmap[32] = "space"
    provenance = []
    for char, record in sorted(records.items(), key=lambda item: ord(item[0])):
        name = "uni%04X" % ord(char)
        mask = record["mask"]
        if "width_factor" in record:
            mask = cv2.resize(mask.astype(np.uint8), (round(mask.shape[1] * record["width_factor"]), mask.shape[0]), interpolation=cv2.INTER_NEAREST).astype(bool)
        glyphs[name], advance = polygon_glyph(mask, record["baseline"], record["scale"])
        metrics[name] = (advance, 42)
        cmap[ord(char)] = name
        provenance.append({"character": char, **{k:v for k,v in record.items() if k != "mask"}})
    required = set(string.ascii_letters + string.digits + CYRILLIC + CYRILLIC.lower() + SYMBOLS)
    assert required <= set(map(chr, cmap)), required - set(map(chr, cmap))
    fb = FontBuilder(EM, isTTF=True)
    fb.setupGlyphOrder(list(glyphs))
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics(metrics)
    fb.setupHorizontalHeader(ascent=820, descent=-220, lineGap=0)
    fb.setupNameTable({"familyName": FAMILY, "styleName": "Regular", "fullName": FAMILY,
                       "uniqueFontIdentifier": "intoDeDung:RunicReadable:1.0",
                       "psName": "CombatRunicReadable-Regular", "version": "Version 1.0",
                       "description": "Outlines derived from user-selected PixelLab concept 12, 2026-11-25. See project provenance."})
    fb.setupOS2(sTypoAscender=820, sTypoDescender=-220, sTypoLineGap=0,
                usWinAscent=820, usWinDescent=220, sCapHeight=CAP, sxHeight=406,
                usWeightClass=700, fsSelection=0x40, fsType=0)
    fb.setupPost()
    fb.font["head"].created = fb.font["head"].modified = 3878409600
    fb.save(OUT)
    check = TTFont(OUT, recalcTimestamp=False)
    assert len(check.getBestCmap()) == len(cmap)
    for name in cmap.values():
        if name != "space":
            assert check["glyf"][name].numberOfContours > 0, name
    check.close()
    report = {"family": FAMILY, "source": str(source_path.relative_to(ROOT)).replace("\\", "/"),
              "source_sha256": sha(source_path), "font_sha256": sha(OUT), "codepoints": len(cmap),
              "em": EM, "cap_height": CAP, "nominal_cap_at_24": CAP/EM*24,
              "trace_threshold": 155, "trace_simplification_source_pixels": 0.55,
              "glyphs": provenance, "opencv_version": cv2.__version__}
    (ART / "provenance.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    proof = Image.new("RGB", (1140, 830), "#161420")
    draw = ImageDraw.Draw(proof)
    ui = str(ROOT / "assets/ui/combat_fonts/combat_letters.ttf")
    draw.text((20,15), "12 · Рунный читаемый — собранный TTF", font=ImageFont.truetype(ui, 27), fill="#f4d18a")
    lines = ["0123456789  −24  −137  +32", string.ascii_uppercase, string.ascii_lowercase,
             "АБВГДЕЁЖЗИЙКЛМНОПР", "СТУФХЦЧШЩЪЫЬЭЮЯ", "абвгдеёжзийклмнопР".lower(),
             "стуфхцчшщъыьэюя", "+ − × / = % ! ? . , : ; ( ) [ ] · —",
             "КРИТ · −28.0 HP   +8.0 HP   Щит −6.0", "БЛОК   ПРОМАХ   КРОВОТЕЧЕНИЕ"]
    for i,line in enumerate(lines):
        draw.text((20,65+i*52), line, font=ImageFont.truetype(str(OUT),52), fill="#f3ead7")
    for i,size in enumerate([24,20]):
        y=625+i*75
        draw.text((20,y), f"Кегль {size} / высота цифр ≈ {CAP/EM*size:.1f}px",font=ImageFont.truetype(ui,20),fill="#f4d18a")
        draw.text((20,y+30), "−24  КРИТ · −137  +32 HP  БЛОК  ПРОМАХ  −3.5 броня",font=ImageFont.truetype(str(OUT),size),fill="#f3ead7")
    proof.save(ART / "font-proof.png")
    # Пары «исходная форма / TTF» позволяют увидеть ошибочную привязку Unicode,
    # которую проверка cmap или имени семейства сама по себе не обнаружит.
    chars = string.digits + string.ascii_uppercase + string.ascii_lowercase + CYRILLIC + CYRILLIC.lower() + SYMBOLS.strip()
    sheet = Image.new("RGB", (1920, ((len(chars)+11)//12)*100), "#161420")
    sd = ImageDraw.Draw(sheet)
    for i,char in enumerate(chars):
        x,y = (i%12)*160, (i//12)*100
        record = records[char]
        sd.text((x+4,y+3), f"{char}  U+{ord(char):04X}", font=ImageFont.truetype(ui,16), fill="#f4d18a")
        mask = Image.fromarray(record["mask"].astype(np.uint8)*255)
        factor = record["scale"]*0.075
        mask = mask.resize((max(1,round(mask.width*factor*record.get("width_factor",1))),max(1,round(mask.height*factor))),Image.Resampling.NEAREST)
        sheet.paste("#a6b9cd",(x+4,y+80-round(record["baseline"]*factor)), mask)
        sd.text((x+80,y+80),char,font=ImageFont.truetype(str(OUT),75),anchor="ls",fill="#f3ead7")
    sheet.save(ART / "glyph-proof.png")
    print(json.dumps({k:v for k,v in report.items() if k != "glyphs"}, ensure_ascii=True))


if __name__ == "__main__":
    main()
