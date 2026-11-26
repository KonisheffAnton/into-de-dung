"""Copy real GPU frames and arrange native crops; no repainting or rescaling."""
from pathlib import Path
import argparse
import hashlib
import json
import shutil
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
parser = argparse.ArgumentParser()
parser.add_argument("report", type=Path)
args = parser.parse_args()
source = args.report / "hub-dashboard-screenshots"
screens = HERE / "screens"
screens.mkdir(exist_ok=True)
for name in ["fullscreen-scale-1920x1080", "dashboard-1024x720", "TabMercenaries", "TabSmith", "TabDeck", "selected-hover"]:
    shutil.copyfile(source / (name + ".png"), screens / (name + ".png"))

font = ImageFont.truetype(str(ROOT / "assets/ui/combat_fonts/combat_letters.ttf"), 22)
before = ROOT / "docs/art/hub-forged-metal-20261126/screens/fullscreen-scale-1920x1080.png"
sheet = Image.new("RGB", (1920, 260), "#191d20")
draw = ImageDraw.Draw(sheet)
for row, path in enumerate([before, source / "fullscreen-scale-1920x1080.png"]):
    y = row * 130
    draw.text((20, y + 5), "Было: мечи в подписи" if row == 0 else "Стало: выбранная пластина раскалена", font=font, fill="#efe2c7")
    sheet.paste(Image.open(path).crop((0, 16, 1920, 108)).convert("RGB"), (0, y + 35))
sheet.save(HERE / "comparison-1080p.png")

states = Image.new("RGB", (960, 105), "#191d20")
draw = ImageDraw.Draw(states)
for index, (name, label) in enumerate([
    ("TabMercenaries", "Не выбрана"),
    ("dashboard-1280x850", "Выбрана"),
    ("selected-hover", "Выбрана + наведение"),
]):
    draw.text((index * 320 + 8, 5), label, font=font, fill="#efe2c7")
    states.paste(Image.open(source / (name + ".png")).crop((18, 18, 325, 82)).convert("RGB"), (index * 320 + 6, 36))
states.save(HERE / "tab-states.png")
Image.open(source / "fullscreen-scale-3840x2160.png").crop((30, 35, 1000, 205)).save(HERE / "detail-4k.png")

runtime = ["scripts/demo/hub_metal_style_box.gd", "scenes/demo/hub/expedition_dashboard.tscn",
           "assets/ui/hub/r04/tab_selected.tres", "assets/ui/hub/r04/tab_selected_hover.tres",
           "tests/test_hub_dashboard.gd"]
manifest = []
for name in runtime:
    data = (ROOT / name).read_bytes()
    assert data == (args.report / "project" / name).read_bytes(), name
    manifest.append({"path": name, "sha256": hashlib.sha256(data).hexdigest(), "matches_tested_copy": True})
(HERE / "runtime-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
print("Copied GPU screenshots; all 5 changed runtime/test files match isolated snapshot.")
