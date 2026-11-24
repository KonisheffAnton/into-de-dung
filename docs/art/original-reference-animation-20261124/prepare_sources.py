"""Package exact bottom-row crops for PixelLab background removal; no repainting."""
from pathlib import Path
import base64, json, hashlib
from PIL import Image

ROOT = Path(__file__).resolve().parent
JOBS = Path('D:/Codex/home/generated_images/original-reference-animation-20261124')
SOURCE = ROOT.parent / 'original-reference-characters-20261124/five-classes-concept-v2.png'
MODELS = {
 'fighter': (57, 'brown haired bearded warrior, steel armor, burgundy scarf, cream tabard, sword'),
 'shieldbearer': (319, 'helmeted knight, dark blue cloth, wooden shield and short sword'),
 'archer': (599, 'female archer with olive green hood, red braid, bow and quiver'),
 'mage': (858, 'old gray haired blue robed wizard with wooden staff and blue gem'),
 'rogue': (1140, 'charcoal hooded rogue, burgundy scarf, two silver daggers'),
}

def main():
 image = Image.open(SOURCE).convert('RGBA')
 rows = []
 for idx, (key, (x, description)) in enumerate(MODELS.items()):
  folder = ROOT / 'models' / key
  folder.mkdir(parents=True, exist_ok=True)
  crop = image.crop((x, 688, x+256, 944))
  target = folder / 'crop-256.png'
  crop.save(target)
  job = JOBS / 'source-prep' / key
  job.mkdir(parents=True, exist_ok=True)
  if (job / 'submit-started.json').exists():
   raise RuntimeError('Already attempted: '+key)
  req = {'image': {'base64': base64.b64encode(target.read_bytes()).decode(), 'format':'png'},
   'image_size': {'width':256, 'height':256}, 'background_removal_task':'remove_complex_background',
   'text': 'Keep ONLY the complete human '+description+'. Include every boot, hand, weapon and accessory. Remove ALL stone pedestal, floor tiles, ground shadow and navy background. Do not remove the boots or equipment.',
   'seed':2026112400+idx}
  (job/'request.json').write_text(json.dumps(req), encoding='utf-8')
  rows.append({'id':key,'source':str(SOURCE),'source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(),
   'crop':[x,688,x+256,944],'rescale':False,'description':description})
 (ROOT/'source-preparation.json').write_text(json.dumps(rows,indent=2),encoding='utf-8')
 print('Prepared five exact 256x256 crops, no POST yet')

if __name__ == '__main__': main()
