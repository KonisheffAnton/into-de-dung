"""Exact nearest-neighbor display copies; source sprites remain unchanged."""
from pathlib import Path
import hashlib
import json
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
SOURCES = ROOT.parent / "bones-ribs-skull-twenty-20261124"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    selected = json.loads((SOURCES / "selection.json").read_text(encoding="utf-8"))
    label = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 30)
    small = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 19)
    rows = []
    for number in range(51, 56):
        name = f"PL{number}"
        source = SOURCES / selected[name]
        before = sha(source)
        sprite = Image.open(source).convert("RGBA")
        assert sprite.size == (64, 64)
        enlarged = sprite.resize((512, 512), Image.Resampling.NEAREST)
        # Каждый исходный пиксель должен занять ровно квадрат 8×8, включая прозрачность.
        for y in range(64):
            for x in range(64):
                block = enlarged.crop((x * 8, y * 8, (x + 1) * 8, (y + 1) * 8))
                assert block.getextrema() == tuple((c, c) for c in sprite.getpixel((x, y)))
        bounds = sprite.getchannel("A").getbbox()
        assert bounds and bounds[1] >= 12 and bounds[3] <= 50
        card = Image.new("RGBA", (560, 410), "#202127")
        draw = ImageDraw.Draw(card)
        draw.text((24, 16), name, font=label, fill="#ded8c9")
        # Убираем только пустые верхнее и нижнее поля, чтобы пять карточек удобнее сравнивались.
        card.alpha_composite(enlarged.crop((0, 12 * 8, 512, 50 * 8)), (24, 58))
        draw.text((24, 378), "64×64 → ×8 · без сглаживания", font=small, fill="#c6c0b4")
        card.convert("RGB").save(ROOT / (name + "-large.png"))
        assert sha(source) == before
        rows.append({"id": name, "source": str(source), "source_sha256": before,
                     "source_size": [64, 64], "display_scale": 8,
                     "filter": "NEAREST", "all_4096_rgba_blocks_exact": True,
                     "layout_crop_original_coordinates": [0, 12, 64, 50],
                     "cropped_margins_fully_transparent": True,
                     "output": name + "-large.png"})
    (ROOT / "large-check.json").write_text(json.dumps({"result": "PASS", "variants": rows},
        ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("PASS: PL51–PL55, all RGBA pixels repeated in exact 8x8 blocks; sources unchanged")


if __name__ == "__main__":
    main()
