"""Compare every full GPU frame with the unchanged field and original sprite texels."""
from pathlib import Path
import hashlib,json,math
import numpy as np
from PIL import Image

ROOT=Path(__file__).resolve().parent
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
    manifest=read(ROOT/'manifest.json');capture=read(ROOT/'capture.json')
    groups={g['key']:g for g in capture['groups']}
    empty=np.asarray(Image.open(ROOT/manifest['background']).convert('RGBA'))
    initial=np.asarray(Image.open(ROOT.parent/'original-reference-saturated-20261125/field-gpu.png').convert('RGBA'))
    assert sha(ROOT/manifest['background'])==manifest['background_sha256']
    assert sha(ROOT.parent/'original-reference-saturated-20261125/manifest.json')==manifest['source_manifest_sha256']
    assert not capture['failed_checks'] and capture['snapshot_unchanged']
    figures={p['id']:p for p in capture['placements']}
    results=[];frame_count=0;source_count=0;visible_samples=0
    for group in manifest['groups']:
        canvases=np.zeros(empty.shape[:2],dtype=bool);coords=[]
        for actor in group['actors']:
            place=figures[actor['id']]
            assert actor['origin']==place['origin'] and actor['anchor']==place['anchor'] and actor['scale']==place['scale']
            x,y=map(int,actor['origin']);scale=actor['scale']
            extent=math.ceil(256*scale)
            xs=np.arange(x,x+extent);ys=np.arange(y,y+extent)
            sx=np.floor((xs+.5-x)/scale).astype(int);sy=np.floor((ys+.5-y)/scale).astype(int)
            assert sx.min()>=0 and sx.max()<256 and sy.min()>=0 and sy.max()<256
            assert x>=0 and y>=0 and x+extent<=1280 and y+extent<=720
            canvases[y:y+extent,x:x+extent]=True
            coords.append((x,y,extent,sx,sy))
        mismatches=0;outside=0
        for index,captured in enumerate(groups[group['key']]['frames']):
            assert index==captured['index'] and sha(Path(captured['path']))==captured['sha256']
            actual=np.asarray(Image.open(captured['path']).convert('RGBA'))
            expected=empty.copy()
            for actor,(x,y,extent,sx,sy) in zip(group['actors'],coords):
                source_path=ROOT/actor['frames'][index]
                assert sha(source_path)==actor['sha256_frames'][index]
                sprite=np.asarray(Image.open(source_path).convert('RGBA'))
                assert sprite.shape==(256,256,4) and np.isin(sprite[:,:,3],[0,255]).all()
                sample=sprite[sy[:,None],sx[None,:]];opaque=sample[:,:,3]==255
                expected[y:y+extent,x:x+extent][opaque]=sample[opaque]
                source_count+=1;visible_samples+=int(opaque.sum())
            changed=np.any(actual!=expected,axis=2)
            mismatches+=int(changed.sum())
            outside+=int((np.any(actual!=empty,axis=2)&~canvases).sum())
            assert not changed.any(),(group['key'],index,int(changed.sum()))
            if index==0:assert np.array_equal(actual,initial),(group['key'],'first frame drift')
            frame_count+=1
        results.append({'key':group['key'],'frames':33,'rgba_pixel_mismatches':mismatches,'changed_pixels_outside_canvases':outside})
        print('PASS',group['key'],'33 full GPU frames pixel-exact',flush=True)
    report={'passed':True,'gpu_frames':frame_count,'verified_source_frames':source_count,
            'compared_full_rgba_pixels':frame_count*1280*720,'opaque_actor_samples':visible_samples,
            'source_alpha_values':[0,255],'all_nine_first_frames_match_static_field':True,
            'field_unchanged':True,'fixed_origins_and_anchors':True,'snapshot_unchanged':True,
            'groups':results,'runtime_integration':False}
    (ROOT/'pixel-checks.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')

if __name__=='__main__':main()
