"""Read-only pixel analysis of source/output pairs; updates audit metadata only."""
from pathlib import Path
import hashlib, json
import numpy as np
from PIL import Image

ROOT=Path(__file__).resolve().parent
SOURCE=ROOT.parent/'original-reference-animation-20261124'

def read(path):return json.loads(path.read_text(encoding='utf-8'))
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def rgb_code(p):
    p=p.astype(np.uint32)
    return (p[...,0]<<16)|(p[...,1]<<8)|p[...,2]

def main():
    inventory=read(ROOT/'source-manifest.json')
    lut={int(k):v for k,v in read(ROOT/'palette-lut.json').items()}
    assert len(lut)==len(set(lut.values()))
    table=np.full(1<<24,-1,dtype=np.int32)
    keys=np.array(list(lut),dtype=np.uint32)
    table[keys]=np.array(list(lut.values()),dtype=np.int32)
    lookup,models={},{}
    report={'images_checked':0,'source_hashes_unchanged':True,'alpha_differing_pixels':0,
            'invisible_rgba_differing_pixels':0,'mapping_mismatches':0,'merged_adjacent_color_edges':0,
            'near_black_changed_pixels':0,'unique_source_rgb':len(lut),'unique_target_rgb':len(set(lut.values())),
            'visible_rgb_changed_pixels':0,'visible_pixels':0,'models':[]}
    for row in inventory:
        source=Path(row['source']);target=ROOT/row['output']
        assert sha(source)==row['source_sha256'],source
        a=np.asarray(Image.open(source).convert('RGBA'))
        b=np.asarray(Image.open(target).convert('RGBA'))
        assert a.shape==b.shape==(256,256,4)
        visible=a[:,:,3]>0
        aa=rgb_code(a);bb=rgb_code(b)
        alpha_diff=int(np.count_nonzero(a[:,:,3]!=b[:,:,3]))
        invisible_diff=int(np.count_nonzero(np.any(a!=b,axis=2)&~visible))
        mapped_diff=int(np.count_nonzero(table[aa[visible]]!=bb[visible]))
        dark=visible & (a[:,:,:3].max(axis=2)<=32)
        black_diff=int(np.count_nonzero(aa[dark]!=bb[dark]))
        collapsed=0
        for dx,dy in [(1,0),(0,1)]:
            s=(slice(0,256-dy),slice(0,256-dx));t=(slice(dy,256),slice(dx,256))
            valid=visible[s]&visible[t]
            collapsed+=int(np.count_nonzero(valid&(aa[s]!=aa[t])&(bb[s]==bb[t])))
        assert alpha_diff==invisible_diff==mapped_diff==black_diff==collapsed==0,row['output']
        report['images_checked']+=1
        report['visible_pixels']+=int(np.count_nonzero(visible))
        report['visible_rgb_changed_pixels']+=int(np.count_nonzero((aa!=bb)&visible))
        info={'sha256_png':sha(target),'original_sha256':row['source_sha256'],
              'alpha_bbox':list(Image.fromarray(a[:,:,3]).getbbox()),'palette_verified':True}
        lookup[row['output']]=info
        if row['output'].startswith('models/'):
            models[row['key']]=b
            def stats(p):
                q=p[:,:,:3][visible].astype(np.float32)/255
                high=q.max(axis=1);low=q.min(axis=1)
                return {'mean_hsv_saturation':round(float(np.mean(np.divide(high-low,high,out=np.zeros_like(high),where=high>0))),4),
                        'mean_value':round(float(np.mean(high)),4)}
            report['models'].append({'id':row['key'],'before':stats(a),'after':stats(b),**info})
    manifest=read(ROOT/'manifest.json');old=read(SOURCE/'manifest.json')
    assert len(manifest['clips'])==45
    old_by_key={c['key']:c for c in old['clips']}
    for clip in manifest['clips']:
        original=old_by_key[clip['key']]
        assert clip['durations_ms']==original['durations_ms'] and clip['loop']==original['loop']
        assert clip['canvas']==original['canvas'] and clip['anchor']==original['anchor']
        assert len(clip['frames'])==33
        for index,frame in enumerate(clip['frames']):
            assert frame['index']==index
            frame.update(lookup[frame['path']])
        first=np.asarray(Image.open(ROOT/clip['frames'][0]['path']).convert('RGBA'))
        assert np.array_equal(first,models[clip['id']]),clip['key']
        clip['palette_verified']=True
        out=ROOT/'clips'/clip['key']/'clip.json'
        out.write_text(json.dumps(clip,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    assert report['images_checked']==1490
    preparation=read(SOURCE/'source-preparation.json')
    source_sheet=Path(preparation[0]['source'])
    before_sheet=np.asarray(Image.open(source_sheet).convert('RGBA'))
    after_sheet=np.asarray(Image.open(ROOT/'lower-row-palette.png').convert('RGBA'))
    assert before_sheet.shape==after_sheet.shape
    mask=np.zeros(before_sheet.shape[:2],dtype=bool)
    for item in preparation:
        x1,y1,x2,y2=item['crop']
        model=np.asarray(Image.open(SOURCE/'models'/item['id']/'input-256.png').convert('RGBA'))
        mask[y1:y2,x1:x2]|=model[:,:,3]>0
    assert np.array_equal(before_sheet[:,:,3],after_sheet[:,:,3])
    assert np.array_equal(before_sheet[~mask],after_sheet[~mask])
    assert np.array_equal(table[rgb_code(before_sheet)[mask]],rgb_code(after_sheet)[mask])
    report['sheet']={'size':[before_sheet.shape[1],before_sheet.shape[0]],'mask_pixels':int(mask.sum()),
                     'outside_mask_changed_pixels':0,'alpha_changed_pixels':0,'upper_row_unchanged':True,
                     'source_sha256':sha(source_sheet),'output_sha256':sha(ROOT/'lower-row-palette.png')}
    report.update({'clips_checked':45,'animation_frames_checked':1485,'first_frames_equal_models':45,
                   'timing_order_anchor_preserved':True,'passed':True})
    manifest['palette_verified']=True
    manifest['palette_lut_sha256']=sha(ROOT/'palette-lut.json')
    (ROOT/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    (ROOT/'audit.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(report))

if __name__=='__main__':main()
