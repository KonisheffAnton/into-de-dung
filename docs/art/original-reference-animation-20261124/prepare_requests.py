"""Prepare the explicitly requested 5 x 3 x 3 PixelLab study, without runtime integration."""
from pathlib import Path
import base64, hashlib, json, shutil
from PIL import Image
import numpy as np

ROOT = Path(__file__).resolve().parent
JOBS = Path('D:/Codex/home/generated_images/original-reference-animation-20261124')
MODELS = {
 'fighter': ('Воин','Рассекающий удар','a compact brown haired bearded swordsman in steel armor, burgundy scarf and cream tabard','standing with sword lowered', 'Wind the sword back, make one broad diagonal sweeping sword slash toward screen right, follow through and recover to the original ready stance.'),
 'shieldbearer': ('Щитоносец','Поднять щиты','a compact helmeted knight with blue cloth, wooden shield and short sword','standing with shield forward and sword lowered','Lift the shield across the chest, lower the body slightly into a firm brace, absorb one imaginary impact, then smoothly return to the starting guard.'),
 'archer': ('Лучница','Выстрел из лука','a compact female archer in an olive green hood, red braid, brown boots, bow and quiver','standing with bow lowered','Raise the bow toward screen right, draw the string with clear anticipation, release one shot without a travelling projectile, let the bow arm settle and return to the original pose.'),
 'mage': ('Маг','Заклинание','a compact elderly gray haired bearded wizard in a blue robe with wooden blue-gem staff','standing with staff upright and free hand lowered','Keep the staff controlled, lift the free hand and trace one deliberate spellcasting gesture toward screen right, hold the outstretched hand briefly and recover to the original stance. No external magic effect.'),
 'rogue': ('Разбойник','Двойной удар','a compact charcoal hooded rogue with burgundy scarf and two silver daggers','standing with two daggers lowered','Draw the two daggers back, make a quick controlled one-two slashing combination toward screen right, follow through with torso and scarf, then recover to the original lowered dagger stance.'),
}
IDLES = [
 'Very quiet breathing cycle. Feet fixed. Chest rises subtly and shoulders settle, cloth follows gently. No bounce or whole-body scale. Return to the exact initial pose.',
 'Calm alert waiting cycle. Both feet planted; tiny torso weight transfer, one slight head glance, then ease back to the initial pose. No walking, attack or flourish.',
 'Relaxed ready waiting cycle. Gentle breath, small grip adjustment and delayed cape or scarf sway, then settle into the initial pose. Feet stay fixed and weapons remain controlled.',
]
DEATHS = [
 'One death: knees buckle, body sinks and tips onto its near side beside the original feet. End fully lying on side, motionless. Keep equipment attached. Never get up or loop.',
 'One death: short backward recoil, knees give way, body falls backward onto its back near the original position. End fully supine and still. No recovery, no loop.',
 'One death: shoulders sag, knees give way, body collapses forward and ends prone near the original feet. End lying down, not kneeling, completely still. No recovery or loop.',
]
COMMON = 'Animate the exact whole-body reference with its equipment intact. Preserve compact proportions, black eyes, face, costume, palette and pixel clusters. Fixed camera and facing; no zoom, turn, redesign, gore, ground, shadow or duplicate weapons. Entire figure and gear remain inside 8px canvas margins. '

def main():
 rows, checks = [], []
 for n, (key, (name, ability, description, pose, action)) in enumerate(MODELS.items()):
  folder = ROOT/'models'/key
  source = JOBS/'source-prep'/key/'transparent.png'
  image = Image.open(source).convert('RGBA')
  assert image.size == (256,256) and image.getchannel('A').getextrema() == (0,255)
  a = np.asarray(image); original = np.asarray(Image.open(folder/'crop-256.png').convert('RGBA'))
  solid = a[:,:,3] >= 128
  checks.append({'id':key,'bbox':image.getchannel('A').getbbox(),'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),
   'visible_rgb_changed':int(np.count_nonzero(np.any(a[:,:,:3]!=original[:,:,:3],axis=2)&solid)),
   'opaque_pixels':int(np.count_nonzero(solid)),'resized':False})
  shutil.copyfile(source,folder/'input-256.png')
  frame = {'base64':base64.b64encode(source.read_bytes()).decode(),'format':'png'}
  for k, kind in enumerate(('idle','death','ability')):
   for variant in range(1,4):
    clip = f'{key}-{kind}-{variant}'; job = JOBS/'pixellab'/clip; job.mkdir(parents=True,exist_ok=True)
    assert not (job/'submit-started.json').exists(), clip
    motion = IDLES[variant-1] if kind=='idle' else DEATHS[variant-1] if kind=='death' else action+[
     ' Compact controlled motion, clear anticipation and soft recovery.',
     ' Slightly longer anticipation, decisive action, delayed cloth follow-through.',
     ' Quicker action, brief held emphasis, then gentle settle and recovery.'][variant-1]
    prompt = COMMON+motion
    assert len(prompt)<=1000
    req={'first_frame':frame,'description':prompt,'frame_count':32,'seed':20261124000+n*100+k*3+variant,
     'no_background':True,'enhance_prompt':False,'direction':'south-east','view':'low top-down',
     'subject_description':description,'initial_pose':pose}
    if kind!='death': req['last_frame']=frame
    (job/'request.json').write_text(json.dumps(req),encoding='utf-8')
    (job/'prompt.txt').write_text(prompt,encoding='utf-8')
    rows.append({'key':clip,'id':key,'kind':kind,'variant':variant,'name_ru':name,'ability_title':ability,
     'prompt':prompt,'seed':req['seed'],'frame_count':32,'expected_frames':33,'endpoint':'animate-pixminimax',
     'input':f'models/{key}/input-256.png','loop':kind=='idle','return_to_first':kind!='death',
     'subject_description':description,'initial_pose':pose,'direction':'south-east','view':'low top-down'})
 (ROOT/'requests.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 (ROOT/'source-checks.json').write_text(json.dumps(checks,indent=2),encoding='utf-8')
 print(json.dumps({'prepared':len(rows),'source_checks':checks}))

if __name__=='__main__': main()
