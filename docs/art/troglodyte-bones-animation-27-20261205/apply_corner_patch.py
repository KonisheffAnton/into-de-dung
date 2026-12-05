"""Copy the PixelLab-generated empty corner inside an 8x8 mask. No drawing/API."""
from pathlib import Path
from io import BytesIO
import base64, hashlib, json
from PIL import Image
import numpy as np
R=Path(__file__).resolve().parent
load=lambda p:json.loads(p.read_text(encoding='utf-8-sig'))
sha=lambda b:hashlib.sha256(b).hexdigest()
result_path=R/'pixellab/prepare-corner-clean-r2/job-latest.json'
if result_path.exists():
    result=load(result_path);assert result['status']=='completed'
    data=base64.b64decode(result['last_response']['image']['base64'])
    (R/'pixellab/prepare-corner-clean-r2/raw.png').write_bytes(data)
else:
    data=(R/'pixellab/prepare-corner-clean-r2/raw.png').read_bytes()
raw_patch=Image.open(BytesIO(data)).convert('RGBA')
patch=raw_patch.crop((0,0,8,8))
assert not patch.getchannel('A').getbbox(), 'Provider did not return a fully transparent corner'
jobs={j['key']:j for j in load(R/'jobs.json')}
plan=load(R/'corner-clean-plan.json')
overrides={};count=0
for key,indices in plan.items():
    response_path=R/'pixellab'/jobs[key]['provider_key']/'job-latest.json'
    response=load(response_path) if response_path.exists() else None
    overrides[key]={'frames':{},'provider_patch_job':'prepare-corner-clean-r2'}
    dest=R/'corrected-frames'/key;dest.mkdir(parents=True,exist_ok=True)
    for i in indices:
        raw=base64.b64decode(response['last_response']['images'][i]['base64']) if response else (R/'clips'/key/'frames'/f'{i:03}.png').read_bytes()
        source=Image.open(BytesIO(raw)).convert('RGBA');before=np.array(source)
        # The correction square is separated from all actual character pixels.
        assert not before[8:24,:24,3].any() and not before[:24,8:24,3].any(), (key,i)
        final=source.copy();final.paste(patch,(0,0));after=np.array(final)
        changed=np.any(before!=after,axis=2)
        assert not changed[8:,:].any() and not changed[:,8:].any()
        path=dest/f'{i:03}.png';final.save(path)
        overrides[key]['frames'][str(i)]={'path':path.relative_to(R).as_posix(),
            'sha256':sha(path.read_bytes()),'raw_sha256':sha(raw),
            'outside_mask_rgba_exact':True,'mask_rect':[0,0,8,8],
            'removed_opaque_pixels':int(np.count_nonzero(before[:8,:8,3])),
            'patch_response_sha256':sha(data)}
        count+=1
(R/'pixel-patches.json').write_bytes((json.dumps(overrides,indent=2)+'\n').encode())
print(json.dumps({'corrected_frames':count,'clips':list(overrides),'outside_8x8_rgba_exact':True,
                  'provider_corner_alpha_zero':True,'source_image_retouch':False}))
