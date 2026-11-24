"""Анализирует исходные цвета и готовит метаданные; PNG здесь не редактируются."""
from pathlib import Path
from collections import Counter
import hashlib, json
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT.parent / 'original-reference-animation-20261124'
REPORT = ROOT.parents[2] / 'test_reports/original-reference-saturated-20261125'

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    REPORT.mkdir(parents=True, exist_ok=True)
    source_manifest = json.loads((SOURCE / 'manifest.json').read_text(encoding='utf-8'))
    assert source_manifest['complete'] and len(source_manifest['clips']) == 45
    inventory, clips, color_counts, content_cache = [], [], Counter(), {}
    def register(source, dest, key):
        digest = sha(source)
        if digest not in content_cache:
            pixels = np.asarray(Image.open(source).convert('RGBA'))
            assert pixels.shape == (256, 256, 4)
            visible = pixels[pixels[:,:,3] > 0, :3].astype(np.uint32)
            encoded = (visible[:,0] << 16) | (visible[:,1] << 8) | visible[:,2]
            rgb, count = np.unique(encoded, return_counts=True)
            content_cache[digest] = dict(zip(rgb.tolist(), count.tolist()))
        color_counts.update(content_cache[digest])
        inventory.append({'key':key,'source':str(source),'destination':str(ROOT/dest),
                          'source_sha256':digest,'output':dest})
    for cid in ('fighter','shieldbearer','archer','mage','rogue'):
        register(SOURCE/'models'/cid/'input-256.png',f'models/{cid}/input-256.png',cid)
    for old in source_manifest['clips']:
        clip = {k:v for k,v in old.items() if k not in ('frames','filmstrip','preview_gif','preview_gif_note','acceptance')}
        key = clip['key']
        clip['original_input'] = '../original-reference-animation-20261124/' + old['input']
        clip['original_frames'] = []
        clip['frames'] = []
        clip['source_provider'] = 'PixelLab'
        clip['provider'] = 'local_palette_transfer'
        for field in ('job_id','endpoint','seed','prompt','provider_status'):
            if field in clip:clip['source_'+field]=clip.pop(field)
        clip['derivation'] = 'shared deterministic RGB palette transfer; original animation retained'
        clip['acceptance'] = 'Palette direction selected; exact transfer result awaits visual acceptance'
        clip['review_notes'] = old.get('review_notes', [])
        clip['filmstrip'] = f'clips/{key}/filmstrip.png'
        clip['preview_gif'] = f'clips/{key}/preview.gif'
        for frame in old['frames']:
            dest = f'clips/{key}/frames/frame-{frame["index"]:02d}.png'
            register(SOURCE/frame['path'],dest,key)
            clip['original_frames'].append({**frame,'path':'../original-reference-animation-20261124/'+frame['path']})
            clip['frames'].append({'index':frame['index'],'path':dest,'original_sha256':frame['sha256_raw_png']})
        clips.append(clip)
    colors = sorted(color_counts.items(), key=lambda row:(-row[1],row[0]))
    job = {'profile':str(ROOT/'palette_profile.json'),'colors':colors,'images':inventory,
           'lut_output':str(ROOT/'palette-lut.json'),'report_output':str(ROOT/'conversion.json')}
    (REPORT/'job.json').write_text(json.dumps(job,separators=(',',':')),encoding='utf-8')
    (ROOT/'source-manifest.json').write_text(json.dumps(inventory,indent=2),encoding='utf-8')
    manifest = {'expected_requests':45,'expected_series_size':45,'request_count':45,
                'completed':45,'pending':0,'failed':0,'cancelled':0,'error_count':0,'errors':[],
                'complete':True,'integration':False,'source_manifest_sha256':sha(SOURCE/'manifest.json'),
                'palette_profile_sha256':sha(ROOT/'palette_profile.json'),
                'acceptance':'User selected palette direction; exact result awaits visual acceptance','clips':clips}
    (REPORT/'manifest-prepared.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps({'images':len(inventory),'unique_images':len(content_cache),'unique_visible_rgb':len(colors),'job':str(REPORT/'job.json')}))

if __name__ == '__main__':main()
