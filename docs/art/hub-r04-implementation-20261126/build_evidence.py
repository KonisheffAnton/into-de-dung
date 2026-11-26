"""Arrange unmodified Godot captures for the R04 review (no retouching)."""
from pathlib import Path
import argparse
import shutil
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument('report', type=Path)
args = parser.parse_args()
out = HERE / 'screens'
out.mkdir(exist_ok=True)
folders = ['hub-dashboard-screenshots', 'hub-approved-screenshots',
           'hub-deck-screenshots', 'hub-sections-screenshots', 'hub-r04-screenshots']
for folder in folders:
    source = args.report / folder
    if source.is_dir():
        target = out / folder
        target.mkdir(exist_ok=True)
        for png in source.glob('*.png'):
            shutil.copyfile(png, target / png.name)

# These are crops from native normal/hover/pressed input, not simulated UI states.
if not (args.report / 'hub-r04-screenshots').is_dir():
    print('Copied available captures; retained the prior native button-state sheet.')
    raise SystemExit(0)
canvas = Image.new('RGB', (948, 216), '#201b1b')
draw = ImageDraw.Draw(canvas)
font = ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf', 19)
for index, (name, title) in enumerate([('01-normal', 'Обычная'), ('02-hover', 'Наведение'), ('03-pressed', 'Нажатие')]):
    image = Image.open(args.report / 'hub-r04-screenshots' / (name+'.png'))
    crop = image.crop((24, 32, 306, 109))
    x = index * 316 + 17
    draw.text((x, 20), title, font=font, fill='#eddbb9')
    canvas.paste(crop, (x, 64))
    draw.text((x, 165), 'Godot · фактическое состояние', font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf', 14), fill='#b8aa95')
canvas.save(HERE / 'button-states.png')
print('Copied native captures and arranged button states:', out)
