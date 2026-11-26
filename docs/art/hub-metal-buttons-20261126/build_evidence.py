"""Copy native GPU evidence and arrange unretouched button crops for comparison."""
from pathlib import Path
import argparse
import shutil
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
parser = argparse.ArgumentParser()
parser.add_argument("after", type=Path)
args = parser.parse_args()
before = ROOT / "test_reports/demo-55c2a52bebdb4e25959346102e05c85d"
states = args.after if (args.after / "hub-r04-screenshots/01-normal.png").exists() else ROOT / "test_reports/demo-fd27724fef9849d5a976ac77803365f5"
screen_dir = HERE / "screens"
screen_dir.mkdir(exist_ok=True)
for name in ["dashboard-1024x720", "dashboard-1280x850", "fullscreen-scale-1920x1080",
             "fullscreen-scale-2560x1440", "fullscreen-scale-3840x2160",
             "TabMercenaries", "TabSmith", "TabDeck", "additional-1280x850"]:
    source = args.after / "hub-dashboard-screenshots" / (name + ".png")
    if source.exists():
        shutil.copyfile(source, screen_dir / source.name)
for name in ["01-normal", "02-hover", "03-pressed"]:
    shutil.copyfile(states / "hub-r04-screenshots" / (name + ".png"), screen_dir / (name + ".png"))

# Оба ряда — реальные1080p пиксели; рисунок кнопки/текст не дорисовываются.
sheet = Image.new("RGB", (1160, 320), "#191d20")
draw = ImageDraw.Draw(sheet)
font = ImageFont.truetype(str(ROOT / "assets/ui/combat_fonts/combat_letters.ttf"), 23)
small = ImageFont.truetype(str(ROOT / "assets/ui/combat_fonts/combat_letters.ttf"), 17)
sx, sy = 1920 / 1511, 1080 / 850
box = (round(25*sx), round(35*sy), round(305*sx), round(105*sy))
for row, report in enumerate([before, states]):
    y = 35 + row * 135
    draw.text((16, y-26), "Было: кожа / стандартный шрифт" if row == 0 else "Стало: матовый металл / №12", font=font, fill="#efe2c7")
    for col, state in enumerate(["normal", "hover", "pressed"]):
        native = Image.open(report / "hub-r04-screenshots" / ("scaled-1920x1080-" + state + ".png"))
        sheet.paste(native.crop(box).convert("RGB"), (16 + col * 380, y))
        draw.text((16 + col * 380, y+90), ["Обычная", "Наведение", "Нажатие"][col], font=small, fill="#d2c8b5")
draw.text((16, 302), "Фрагменты GPU-кадров1080p, масштаб1:1. Полноэкранный canvas-scale1,27×.", font=small, fill="#aca99e")
sheet.save(HERE / "comparison-1080p.png")

Image.open(screen_dir / "fullscreen-scale-3840x2160.png").crop((30, 35, 1000, 205)).save(HERE / "fullscreen-4k-detail.png")
