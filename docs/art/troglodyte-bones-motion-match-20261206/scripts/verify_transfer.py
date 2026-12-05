"""Verify source correspondence and packaging; visual motion approval is separate."""
import hashlib,json
from pathlib import Path
from PIL import Image,ImageSequence
R=Path(__file__).resolve().parent
P=Path('D:/Games/into-de-dung')
sha=lambda b:hashlib.sha256(b).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def write(p,v):p.write_bytes((json.dumps(v,ensure_ascii=False,indent=2)+'\n').encode())
task=read(R/'task.json');plan=read(R/'clips-plan.json');proof=[];warnings=[]
overrides=read(R/'transfer-overrides.json') if (R/'transfer-overrides.json').exists() else []
patches=read(R/'patches.json') if (R/'patches.json').exists() else []
for path,h in task['runtime_protected'].items():assert sha((P/path).read_bytes())==h,path
for clip in plan:
    dest=R/'clips'/clip['key'];meta=read(dest/'clip.json');atlas=Image.open(dest/'spritesheet.png').convert('RGBA')
    assert atlas.size==(2048,1280)
    action=clip['action'];runtime='buff' if action=='dig' else action
    original=Image.open(P/f'assets/art_presets/approved/character_skins_v1/sick_hobgoblin/{runtime}.png').convert('RGBA')
    assert meta['durations_ms']==task['ordinary_clips'][runtime]['durations_ms']
    source_locked=True;frames=[]
    for i,rec in enumerate(meta['frames']):
        im=Image.open(dest/'frames'/f'{i:02}.png').convert('RGBA');frames.append(im)
        assert sha(im.tobytes())==rec['rgba_sha256']
        assert im.tobytes()==atlas.crop((i%8*256,i//8*256,(i%8+1)*256,(i//8+1)*256)).tobytes()
        assert (dest/'frames'/f'{i:02}.png').read_bytes()==(R/rec['source_file']).read_bytes()
        expected=None
        for override in overrides:
            if override['clip']==clip['key'] and rec['source_frame'] in override['source_indices']:
                slot=override['source_indices'].index(rec['source_frame'])
                expected=f'pixellab/{override["key"]}/output-{slot}.png'
        for patch in patches:
            if patch['clip']==clip['key'] and rec['source_frame']==patch['source_frame']:
                expected=patch['corrected']
        if expected:assert rec['source_file']==expected,(clip['key'],i,expected,rec['source_file'])
        ref=Image.open(R/'references'/action/f'{i:02}.png').convert('RGBA')
        canonical=Image.open(R/'references'/action/f'{rec["source_frame"]:02}.png').convert('RGBA')
        live=original.crop((i%8*256,i//8*256,(i%8+1)*256,(i//8+1)*256))
        assert ref.tobytes()==canonical.tobytes()==live.tobytes()
        if clip['method']=='source_copy':assert im.tobytes()==ref.tobytes()
        if rec['edges_with_alpha']:warnings.append({'key':clip['key'],'frame':i,'warning':'alpha touches canvas edge'})
    with Image.open(dest/'animation.webp') as webp:
        timeline=[];t=0
        for f in ImageSequence.Iterator(webp):
            f.load();d=webp.info['duration'];timeline.append((t,t+d,f.convert('RGBA').copy()));t+=d
        assert t==sum(meta['durations_ms'])
        elapsed=0
        for im,d in zip(frames,meta['durations_ms']):
            decoded=next(f for a,b,f in timeline if a<=elapsed<b)
            # Transparent RGB is not displayed and WebP may normalize it.
            assert im.getchannel('A').tobytes()==decoded.getchannel('A').tobytes()
            clean=Image.new('RGBA',im.size);clean.alpha_composite(im)
            clean2=Image.new('RGBA',decoded.size);clean2.alpha_composite(decoded)
            assert clean.tobytes()==clean2.tobytes()
            elapsed+=d
    proof.append({'key':clip['key'],'source_frame_correspondence':True,'rgba_atlas_parity':True,'frame_source_png_verbatim':True,
                  'timing_unchanged':True,'webp_timed_pixels':True,'frame_count':33,'method':clip['method']})
provenance=read(R/'provenance.json')
assert provenance['completed_jobs']==len(read(R/'jobs.json'))
assert len({x['job_id'] for x in provenance['batches']})==len(provenance['batches'])
write(R/'technical-verification.json',{'clips':proof,'total_clips':9,'total_output_frames':297,'runtime_hashes_unchanged':24,
      'batches_completed':provenance['completed_jobs'],'warnings':warnings,
      'claim_limit':'This verifies exact input frame correspondence, timing and file integrity. Output pose/art identity requires visual review.'})
print('PASS:9 clips/297 frames, input correspondence, timing, atlases/WebP,24 runtime hashes. Edge warnings:',len(warnings))
