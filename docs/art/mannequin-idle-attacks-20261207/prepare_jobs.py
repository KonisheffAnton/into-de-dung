"""Prepare provider requests; admission is an explicit separate operation."""
import base64
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
SOURCE = ROOT.parent / 'mannequin-loadouts-20261207'
RAW = Path('D:/Codex/home/generated_images/mannequin-idle-attacks-20261207')
CHARACTER = '46b88ed9-9987-4d27-b906-2110eb463026'
items = json.loads((SOURCE / 'manifest.json').read_text(encoding='utf-8'))['items']

weapons = {
    'sword': 'one one-handed sword in RIGHT hand; EMPTY LEFT arm relaxed down beside the hip',
    'greatsword': 'one large two-handed sword, both hands stay attached to its long grip',
    'dagger': 'one short dagger in RIGHT hand; EMPTY LEFT arm relaxed down beside the hip',
    'dual-daggers': 'exactly two short daggers, one in each hand',
    'greataxe': 'one large axe on a long wooden haft, both hands on the same haft',
    'dual-axes': 'exactly two small one-handed axes, one in each hand',
    'mace': 'one compact dark steel ball mace on a wooden haft in RIGHT hand; EMPTY LEFT arm down',
    'dual-maces': 'exactly two compact steel ball maces on wooden hafts, one in each hand',
    'greatmace': 'one large spherical spiked steel mace ball on a long wooden haft, both hands on haft',
    'bow': 'one wooden bow held in LEFT hand, nocked arrow, RIGHT hand holding the drawn string',
    'crossbow': 'one wooden crossbow with transverse bow, RIGHT trigger hand and LEFT support hand',
    'musket': 'one old-fashioned wooden-stock musket, RIGHT trigger hand and LEFT fore-end support hand',
    'shield-sword': 'one sword in RIGHT hand, one round wooden iron-rimmed shield in LEFT hand',
    'shield-dagger': 'one short dagger in RIGHT hand, one round wooden iron-rimmed shield in LEFT hand',
    'shield-axe': 'one small axe in RIGHT hand, one round wooden iron-rimmed shield in LEFT hand',
    'shield-mace': 'one small steel ball mace in RIGHT hand, one round wooden iron-rimmed shield in LEFT hand',
}
attacks = {
    'dagger': 'RIGHT forearm makes one quick short forward dagger thrust, pulls back and returns the dagger low to its exact starting position.',
    'dual-daggers': 'Make one short cut with the RIGHT dagger followed by one short cut with the LEFT dagger. Keep both daggers attached to their own hands and return both low to the starting pose.',
    'greataxe': 'Lift the SAME axe with BOTH hands together and deliver one compact diagonal chopping strike forward and down. Both hands remain on its long haft throughout. Recover the exact starting diagonal guard.',
    'dual-axes': 'Perform one compact diagonal chop with the RIGHT axe followed by one with the LEFT axe. Keep exactly two unchanged axeheads, each attached to its own hand and haft. Return both axes low.',
    'mace': 'Raise the RIGHT forearm and swing the SAME compact mace once forward and diagonally down. The steel ball stays connected to the shaft and the shaft to the fist. Return to the exact low starting grip.',
    'dual-maces': 'Make one short forward swing with the RIGHT mace followed by one with the LEFT mace. Exactly two steel balls stay on their own wooden shafts in their respective hands. Return to the starting pose.',
    'greatmace': 'Using BOTH hands on the SAME wooden shaft, lift the spherical mace and make one compact heavy diagonal strike forward and down. Keep the same round spiked ball, no hammer shape. Recover the exact starting guard.',
    'bow': 'Aim the SAME bow briefly, release ONE arrow forward, let the string relax, then smoothly prepare the next arrow and return to the exact starting drawn-bow pose. LEFT hand holds the bow, RIGHT hand handles the string.',
    'crossbow': 'Aim the SAME crossbow forward, release ONE bolt with a small string snap and tiny recoil, then smoothly return to the exact ready stance with the crossbow still in both hands. Keep stock, transverse bow and trigger grip unchanged.',
    'musket': 'Aim the SAME old-fashioned musket and fire ONE shot with a tiny brief muzzle flash and modest shoulder recoil. Keep both hands on the gun, recover the exact initial ready stance, then hold still. No large smoke cloud.',
    'shield-sword': 'The RIGHT arm makes one short diagonal sword cut forward and down and returns low. The LEFT hand continuously holds the SAME round shield in front of the left side of the torso.',
    'shield-dagger': 'The RIGHT arm makes one quick short dagger thrust and retracts to its starting low grip. The LEFT hand continuously holds the SAME round shield in front of the left side of the torso.',
    'shield-axe': 'The RIGHT arm raises the SAME small axe and makes one compact diagonal chop, then returns low. The LEFT hand continuously holds the SAME round shield in front of the left side of the torso.',
    'shield-mace': 'The RIGHT arm raises and swings the SAME small ball mace once forward and down, then returns low. The LEFT hand continuously holds the SAME round shield in front of the left side of the torso.',
}
common = ('Keep the same bald FACELESS stocky mannequin, grey sleeveless undershirt and briefs, '
          'same body proportions, weapon shapes and pixel palette. Maintain the SAME southeast '
          'three-quarter FRONT orientation and camera throughout. Feet planted in the same spots; '
          'no walking, stepping, translation, spin or turn away. Whole body and weapon remain '
          'inside the 256 canvas with margin. No extra limbs, weapons, armor, hair, face or trails. ')
free_arm = ('The empty LEFT arm stays relaxed DOWN on screen RIGHT for EVERY frame: shoulder low, '
            'elbow nearly straight, loose hand visible at the OUTSIDE upper thigh. Never lift this '
            'empty hand, bend it behind the torso or hide it behind the back. ')
plans = []
for index, item in enumerate(items):
    key = item['id']
    source = SOURCE / item['imagePath']
    encoded = {'base64': base64.b64encode(source.read_bytes()).decode()}
    for mode in ['idle', 'attack']:
        if mode == 'attack' and key in ['sword', 'greatsword']:
            continue  # Reuse the already corrected whole-body attack clips.
        if mode == 'idle':
            action = ('A very subtle stationary IDLE breathing cycle. Slowly inhale then exhale once, '
                      'with at most a tiny chest and shoulder motion. Keep the exact weapon grip and '
                      'arm pose from the reference, no attack or weapon flourish. Weapons move only '
                      'with their holding hands, without sliding, changing size or wobbling. '
                      'The feet, head direction and silhouette stay steady. Finish in the exact '
                      'starting pose for a seamless calm loop. ')
            if key == 'bow':
                action += 'Keep the arrow nocked and the string drawn, do not release an arrow. '
        else:
            action = ('One stationary practice attack and recovery. Brief preparation, clear single '
                      'attack sequence, then a controlled return and short still hold in the exact '
                      'starting pose. ' + attacks[key] + ' Only a small knee bend is allowed. ')
        action += common
        if key in ['sword', 'dagger', 'mace']:
            action += free_arm
        if key.startswith('shield-'):
            action += 'Keep the shield attached to its LEFT hand and visible; no shield flip or swapping hands. '
        body = {
            'character_id': CHARACTER, 'animation_name': f'mannequin-20261207-{key}-{mode}-v1',
            'mode': 'pixminimax', 'directions': ['south-east'], 'frame_count': 32,
            'keep_first_frame': True, 'custom_start_frame': encoded, 'end_frame': encoded,
            'action_description': action,
            'subject_description': 'Bald faceless stocky mannequin in plain grey sleeveless undershirt and briefs; ' + weapons[key],
            'initial_pose': 'Exact supplied southeast-facing stance and grip. Same planted feet. ' + weapons[key],
            'seed': 612800 + index * 2 + (mode == 'attack'),
        }
        assert len(body['subject_description']) <= 300 and len(body['initial_pose']) <= 300
        name = f'{key}-{mode}'
        (RAW / f'{name}-request.json').write_text(json.dumps(body), encoding='utf-8')
        plans.append({'id': name, 'loadout': key, 'mode': mode, 'source': source.relative_to(REPO).as_posix(),
                      'request': {k: v for k, v in body.items() if k not in ['custom_start_frame', 'end_frame']},
                      'end_frame_same_as_start': True})
(ROOT / 'briefs.json').write_text(json.dumps(plans, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print(json.dumps({'prepared_requests': len(plans), 'walking_requests': 0, 'paid_jobs_submitted': 0}))
