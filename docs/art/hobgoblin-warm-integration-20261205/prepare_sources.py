"""Import the selected external frames; preserve pixels and clean the corpse hold."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path
from PIL import Image

HERE=Path(__file__).resolve().parent
DEFAULT_EXTERNAL=Path(r'D:\Codex\home\visualizations\2026\12\05\01a245d2-7c95-78a2-ad39-10ef9fdf9e07')
FRAME=256
def sha(data:bytes)->str:return hashlib.sha256(data).hexdigest()

def build(external:Path,check:bool)->None:
    selected=external/'troglodyte-selected-refinement-20261205'
    polish=external/'troglodyte-motion-polish-20261205'
    specifications={
        'idle':(selected/'pixellab/idle-3/frames',True,[83]*33),
        'buff':(polish/'dig/frames',False,[83]*32+[600]),
        'death':(polish/'death',False,[60]*32+[1500]),
    }
    outputs:dict[Path,bytes]={}
    manifest={'base_commit':'93054a6065b8b61eafd02e8b76627892d8df6ad2',
              'selected_reference':'warm-grey user attachment; not cold03 or bone equipment variants',
              'death_cleanup':'source frame024 replaces frames012..032; initial fall/settling000..011 unchanged',
              'source_facing_x':-1,'texture_scale':0.375,'anchor':[128,200],
              'height_ratio_to_warrior':0.75,'native64_claim':False,'clips':{}}
    all_rendered={}
    for key,(folder,loop,durations) in specifications.items():
        paths=[folder/f'{i:03}.png' for i in range(33)]
        if not all(p.is_file() for p in paths):raise ValueError(f'Incomplete source {folder}')
        original=[Image.open(p).convert('RGBA') for p in paths]
        if any(im.size!=(FRAME,FRAME) for im in original):raise ValueError(f'Bad source geometry: {key}')
        mapping=[24 if key=='death' and i>=12 else i for i in range(33)]
        frames=[original[index] for index in mapping]
        sheet=Image.new('RGBA',(2048,1280),(0,0,0,0))
        checks=[]
        for i,im in enumerate(frames):
            box=im.getbbox()
            if box is None or min(box[:2])<=0 or max(box[2:])>=256:raise ValueError(f'Empty/clipped {key}/{i}')
            x,y=i%8*256,i//8*256;sheet.paste(im,(x,y))
            assert sheet.crop((x,y,x+256,y+256)).tobytes()==im.tobytes()
            checks.append({'frame':i,'source_frame':mapping[i],
                           'original_file_sha256':sha(paths[i].read_bytes()),
                           'selected_file_sha256':sha(paths[mapping[i]].read_bytes()),
                           'selected_rgba_sha256':sha(im.tobytes()),'alpha_bbox':box})
        import io
        data=io.BytesIO();sheet.save(data,format='PNG');sheet_bytes=data.getvalue()
        meta={'key':key,'actual_frames':33,'loop':loop,'canvas':[256,256],'anchor':[128,200],
              'durations_ms':durations,'duration_ms':sum(durations),'columns':8,
              'source_directory':str(folder),'source_mapping':mapping,
              'spritesheet_sha256':sha(sheet_bytes),'frame_checks':checks,
              'provenance':'Selected PixelLab frames; buff includes protected original upper drawing and masked PixelLab lower-body edits.'}
        outputs[HERE/'sources'/key/'spritesheet.png']=sheet_bytes
        outputs[HERE/'sources'/key/'clip.json']=(json.dumps(meta,ensure_ascii=False,indent=2)+'\n').encode('utf-8')
        manifest['clips'][key]={'source_directory':str(folder),'spritesheet_sha256':sha(sheet_bytes),
                                 'source_mapping':mapping,'duration_ms':sum(durations),'frames':33}
        all_rendered[key]=frames
    still=(specifications['idle'][0]/'000.png').read_bytes()
    outputs[HERE/'sources/still.png']=still
    manifest['still_sha256']=sha(still)
    # Freeze only the settled corpse. First-frame/face art and fall timing stay intact.
    assert all(all_rendered['death'][i].tobytes()==all_rendered['death'][12].tobytes() for i in range(12,33))
    for i in range(12):assert all_rendered['death'][i].tobytes()==Image.open(specifications['death'][0]/f'{i:03}.png').convert('RGBA').tobytes()
    outputs[HERE/'sources/manifest.json']=(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n').encode('utf-8')
    if check:
        mismatches=[str(p.relative_to(HERE)) for p,v in outputs.items() if not p.exists() or p.read_bytes()!=v]
        if mismatches:raise ValueError('Different source package: '+', '.join(mismatches))
        print('PASS: 99 atlas cells preserve selected RGBA; death000..011 exact, corpse012..032 stable; timing unchanged.')
    else:
        for p,v in outputs.items():p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(v)
        print('Prepared self-contained 256px source atlases; 99 selected frames and still.')

if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--external-root',type=Path,default=DEFAULT_EXTERNAL);parser.add_argument('--check',action='store_true')
    args=parser.parse_args();build(args.external_root,args.check)
