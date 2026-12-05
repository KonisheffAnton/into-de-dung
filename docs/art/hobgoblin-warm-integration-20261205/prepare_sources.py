"""Import selected frames, clean audited dig specks, and freeze the death hold."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path
from PIL import Image

HERE=Path(__file__).resolve().parent
DEFAULT_EXTERNAL=Path(r'D:\Codex\home\visualizations\2026\12\05\01a245d2-7c95-78a2-ad39-10ef9fdf9e07')
FRAME=256
AUDIT_PATH=HERE.parent/'hobgoblin-dig-cleanup-20261205/components.json'
REPAIR_ROOT=HERE.parent/'hobgoblin-dig-cleanup-20261205'
# Только изолированные пиксели из зафиксированного аудита. RGB сохраняется;
# причина в том, что удаляется лишь альфа этих точек, без изменения тела.
DIG_CLEANUP_MAP={
    11:[(171,113),(171,114)],
    12:[(173,113),(173,114),(174,113)],
    13:[(84,90),(84,91),(84,92),(85,90),(85,91),(85,92),(86,90),(86,91),(86,92),
        (175,112),(175,113),(175,114),(176,112),(176,113),(177,112),(177,113)],
    14:[(81,94),(81,95),(81,96),(81,97),(82,92),(82,93),(82,94),(82,95),
        (83,92),(83,93),(83,94),(83,95),(178,114),(179,114),(83,98)],
    15:[(78,96),(78,97),(78,98),(79,93),(79,94),(79,95),(79,96),(79,97),
        (80,93),(80,94),(80,95),(80,96)],
    16:[(67,110),(67,111),(67,112),(68,110),(68,111),(68,112),(69,110),(69,111),(69,112),
        (75,94),(75,95),(75,96),(75,97),(76,94),(76,95),(76,96),(76,97)],
    27:[(140,26),(140,27),(141,26),(141,27),(107,49)],
    28:[(140,26),(140,27),(141,26),(141,27)],
}
def sha(data:bytes)->str:return hashlib.sha256(data).hexdigest()

def validate_cleanup_audit()->None:
    if set(DIG_CLEANUP_MAP)!={11,12,13,14,15,16,27,28}:
        raise ValueError('Dig cleanup frame set changed')
    if sum(len(points) for points in DIG_CLEANUP_MAP.values())!=74:
        raise ValueError('Dig cleanup must contain exactly 74 audited points')
    expected={frame:sorted(points) for frame,points in DIG_CLEANUP_MAP.items()}
    rows=json.loads(AUDIT_PATH.read_text(encoding='utf-8'))
    observed={}
    for row in rows:
        points=[tuple(point) for component in row.get('extra_components',[]) for point in component.get('pixels',[])]
        if points: observed[int(row['frame'])]=sorted(points)
    if observed!=expected:
        raise ValueError('Dig cleanup coordinates differ from the fixed component audit')

def alpha_components(image:Image.Image)->list[set[tuple[int,int]]]:
    alpha=image.getchannel('A')
    remaining={(x,y) for y in range(FRAME) for x in range(FRAME) if alpha.getpixel((x,y))>0}
    components=[]
    while remaining:
        seed=remaining.pop();component={seed};stack=[seed]
        while stack:
            x,y=stack.pop()
            for ny in range(max(0,y-1),min(FRAME,y+2)):
                for nx in range(max(0,x-1),min(FRAME,x+2)):
                    point=(nx,ny)
                    if point in remaining:
                        remaining.remove(point);component.add(point);stack.append(point)
        components.append(component)
    return components

def validate_source_components(images:list[Image.Image])->None:
    rows=json.loads(AUDIT_PATH.read_text(encoding='utf-8'))
    if len(rows)!=33 or len(images)!=33:raise ValueError('Component audit must describe all 33 dig frames')
    for row,image in zip(rows,images):
        if int(row['frame'])<0 or int(row['frame'])>=33:raise ValueError('Invalid frame in component audit')
        expected_extras=[set(tuple(point) for point in component['pixels']) for component in row.get('extra_components',[])]
        components=alpha_components(image)
        if not components:raise ValueError(f'No alpha component in buff/{int(row["frame"]):03}')
        body=max(components,key=len)
        actual_extras=[component for component in components if component is not body]
        if len(body)!=int(row['body_area']) or sorted(actual_extras,key=lambda item:(len(item),sorted(item)))!=sorted(expected_extras,key=lambda item:(len(item),sorted(item))):
            raise ValueError(f'Current source alpha components differ from audit in buff/{int(row["frame"]):03}')

def clean_dig_frames(images:list[Image.Image])->dict:
    validate_cleanup_audit()
    if len(images)!=33 or len(DIG_CLEANUP_MAP)!=8:
        raise ValueError('Unexpected dig cleanup frame count')
    validate_source_components(images)
    pre_hashes={}
    post_hashes={}
    original_bytes=[]
    removed=[]
    for frame,image in enumerate(images):
        raw=image.tobytes()
        original_bytes.append(raw)
        pre_hashes[f'{frame:03}']=sha(raw)
    for frame,points in DIG_CLEANUP_MAP.items():
        image=images[frame]
        for x,y in points:
            before=image.getpixel((x,y))
            if before[3]==0: raise ValueError(f'Expected audited opaque pixel absent: buff/{frame:03} ({x},{y})')
            after=(before[0],before[1],before[2],0)
            image.putpixel((x,y),after)
            removed.append({'frame':frame,'xy':[x,y],'before_rgba':list(before),'after_rgba':list(after)})
    observed_changes=0
    allowed={frame:set(points) for frame,points in DIG_CLEANUP_MAP.items()}
    for frame,image in enumerate(images):
        raw=image.tobytes()
        post_hashes[f'{frame:03}']=sha(raw)
        before=original_bytes[frame]
        for offset in range(0,len(raw),4):
            old=before[offset:offset+4]
            new=raw[offset:offset+4]
            if old==new: continue
            x=(offset//4)%FRAME; y=(offset//4)//FRAME
            if (x,y) not in allowed.get(frame,set()) or old[:3]!=new[:3] or old[3]==0 or new[3]!=0:
                raise ValueError(f'Unexpected dig pixel change: frame {frame:03} ({x},{y})')
            observed_changes+=1
    if observed_changes!=74 or observed_changes!=len(removed):
        raise ValueError(f'Expected exactly 74 changed alpha pixels; got {observed_changes}')
    return {'method':'fixed audited detached-pixel alpha removal; RGB channels preserved',
            'audit':AUDIT_PATH.relative_to(HERE.parents[2]).as_posix(),
            'expected_frames':[11,12,13,14,15,16,27,28],
            'removed_pixel_count':len(removed),'pre_cleanup_rgba_sha256':pre_hashes,
            'post_cleanup_rgba_sha256':post_hashes,'removed_pixels':removed}

def apply_selected_repairs(images:list[Image.Image])->dict:
    metadata=json.loads((REPAIR_ROOT/'repairs.json').read_text(encoding='utf-8'))
    if [row['frame'] for row in metadata['frames']]!=[5,6,7,8,13]:
        raise ValueError('Unexpected set of selected PixelLab repair frames')
    for row in metadata['frames']:
        frame=row['frame'];prior=images[frame]
        selected_path=REPAIR_ROOT/row['file']
        if sha(selected_path.read_bytes())!=row['file_sha256']:raise ValueError('Selected repair file hash mismatch')
        selected=Image.open(selected_path).convert('RGBA')
        mask=Image.open(REPAIR_ROOT/row['allowed_mask']).convert('L')
        if selected.size!=(256,256) or mask.size!=(256,256):raise ValueError('Repair geometry changed')
        if sha(prior.tobytes())!=row['before_rgba_sha256'] or sha(selected.tobytes())!=row['after_rgba_sha256']:
            raise ValueError('Repair input/output RGBA mismatch')
        if selected.crop(tuple(row['protected_face_box'])).tobytes()!=prior.crop(tuple(row['protected_face_box'])).tobytes():
            raise ValueError('Repair changes protected face/eyes')
        floor=row['locked_contact_from_y']
        if selected.crop((0,floor,256,256)).tobytes()!=prior.crop((0,floor,256,256)).tobytes():
            raise ValueError('Repair changes protected contact band')
        for y in range(256):
            for x in range(256):
                if prior.getpixel((x,y))!=selected.getpixel((x,y)) and mask.getpixel((x,y))!=255:
                    raise ValueError(f'Repair outside mask: {frame} ({x},{y})')
        if len(alpha_components(selected))!=1:raise ValueError(f'Repair introduced detached pixels: {frame}')
        images[frame]=selected
    return metadata

def build(external:Path,check:bool)->None:
    validate_cleanup_audit()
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
        frames=[original[index].copy() for index in mapping]
        cleanup=clean_dig_frames(frames) if key=='buff' else None
        repairs=apply_selected_repairs(frames) if key=='buff' else None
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
        if cleanup is not None:
            meta['cleanup_validation']=cleanup
            meta['selected_repairs']=repairs
            meta['provenance']='74 audited detached alpha pixels removed, then selected masked PixelLab cloth/forearm/RGB repairs applied. Original PixelLab hand fragment restored in frame13. Face/eyes and all pixels outside recorded masks are exact; timing unchanged.'
        outputs[HERE/'sources'/key/'spritesheet.png']=sheet_bytes
        outputs[HERE/'sources'/key/'clip.json']=(json.dumps(meta,ensure_ascii=False,indent=2)+'\n').encode('utf-8')
        manifest['clips'][key]={'source_directory':str(folder),'spritesheet_sha256':sha(sheet_bytes),
                                 'source_mapping':mapping,'duration_ms':sum(durations),'frames':33}
        if cleanup is not None:
            manifest['clips'][key]['cleanup_validation']={
                'method':cleanup['method'],'audit':cleanup['audit'],
                'expected_frames':cleanup['expected_frames'],
                'removed_pixel_count':cleanup['removed_pixel_count'],
                'clip_metadata':'buff/clip.json contains per-frame pre/post RGBA hashes and exact removed RGBA values'}
            manifest['clips'][key]['selected_repairs']={'base_commit':repairs['base_commit'],'frames':[r['frame'] for r in repairs['frames']],
                'metadata':'docs/art/hobgoblin-dig-cleanup-20261205/repairs.json'}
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
        print('PASS: 74 detached pixels removed; 5 masked PixelLab repairs, protected face/eyes and outside-mask RGBA exact; 99 cells validated.')
    else:
        for p,v in outputs.items():p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(v)
        print('Prepared 256px atlases with 74-point cleanup and 5 selected masked PixelLab repairs; timing unchanged.')

if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--external-root',type=Path,default=DEFAULT_EXTERNAL);parser.add_argument('--check',action='store_true')
    args=parser.parse_args();build(args.external_root,args.check)
