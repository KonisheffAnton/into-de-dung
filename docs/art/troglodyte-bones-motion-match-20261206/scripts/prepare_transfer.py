"""One result per outfit/action, using existing motion frames, never text animation."""
import base64,hashlib,json
from pathlib import Path
from PIL import Image
R=Path(__file__).resolve().parent
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def write(p,v):p.write_bytes((json.dumps(v,ensure_ascii=False,indent=2)+'\n').encode())
def enc(p):return {'image':{'type':'base64','base64':base64.b64encode(p.read_bytes()).decode()},'size':{'width':256,'height':256}}
task=read(R/'task.json');jobs=[];clips=[]
preserve='The supplied animation frames are the exact motion template. Keep the pose, body location, scale, head position, hand and foot positions pixel-aligned to each input frame. Do not copy the standing pose of the outfit reference. Preserve the input face, muzzle and tusk. Match each INPUT frame eye state exactly, including closed eyelids and blinks. Open eyes are solid yellow without pupils. Never reopen eyes that are closed in the input frame. Preserve the warm grey skin, brown loincloth and thin outline. Do not redraw the anatomy, invent animation, add poses, change expression, shift or resize the character. Every output frame corresponds to the same input frame in unchanged order. Keep the transparent background clean, with no background or effects. '
gear={'A1':'Transfer the single massive femur club with its brown leather grip wraps from the reference, replacing the stone in the hand on the RIGHT of the image. Keep the holding hand and arm in the exact pose of the animation frame; adapt only the weapon angle to that grip. No body armor or helmet. ',
      'B3':'Transfer the worn bone rib armor, waist armor and skull shoulder armor faithfully from the reference. Keep shape and colors consistent, naturally following the existing pose. ',
      'C1':'Transfer the worn bone rib armor, waist armor, SOLID BONE SHOULDER PLATE WITHOUT EYE SOCKETS and skull helmet faithfully from the reference. Keep shape and colors consistent, naturally following the existing pose. The skull helmet follows the existing head pose; preserve the input face and its exact eye state beneath it, including CLOSED eyelids when the input eyes are closed. '}
for action,runtime in [('idle','idle'),('death','death'),('dig','buff')]:
    seen={};mapping=[]
    for i in range(33):
        im=Image.open(R/'references'/action/f'{i:02}.png').convert('RGBA')
        h=hashlib.sha256(im.tobytes()).hexdigest()
        seen.setdefault(h,i);mapping.append(seen[h])
    for model in ['A1','B3','C1']:
        key=f'{model}-{action}'
        row={'key':key,'model':model,'action':action,'frame_count':33,'durations_ms':task['ordinary_clips'][runtime]['durations_ms'],
             'source_index_by_frame':mapping,'method':'source_copy' if model=='A1' and action=='dig' else 'transfer-outfit-v2','batches':[]}
        if row['method']=='source_copy':
            row['reason']='A1 has no worn armor/helmet; without the held bone during digging its appearance is the ordinary troglodyte.'
            clips.append(row);continue
        remaining=list(seen.values())
        if key=='B3-dig':
            row['batches'].append('B3-dig-sample')
            sample=read(R/'pixellab/B3-dig-sample/mapping.json')
            remaining=[i for i in remaining if i not in sample['input_indices']]
            jobs.append({'key':'B3-dig-sample',**sample})
        instructions=preserve+gear[model]
        if action=='dig':
            instructions+='Only transfer WORN armor and helmet. Completely IGNORE the reference weapon, and preserve both EMPTY hands exactly as the animation inputs. No handheld bone or stone, ground, dirt, dust, splashes, debris, loose bones or objects. '
        elif model!='A1':
            side='LEFT' if model=='B3' else 'RIGHT'
            instructions+=f'Transfer the massive femur club with brown leather grip wraps to the hand on the {side} of the image as in the reference; replace/remove the original stone. Keep both hands and arms in the exact animation pose and place the club into the existing grip, adjusting the weapon only. '
        if action=='death':
            instructions+='The character follows the exact supplied fatal collapse and prone corpse frames. No blood or gore, no puddles, no rebound or extra movement. Keep the weapon physically next to its hand as the body falls, replacing the input stone.'
        assert len(instructions)<=2000,(key,len(instructions))
        for n,start in enumerate(range(0,len(remaining),3)):
            indices=remaining[start:start+3]
            if len(indices)==1:indices.append(indices[0])
            batch=f'{key}-batch-{n:02}'
            d=R/'pixellab'/batch;d.mkdir(parents=True,exist_ok=True)
            m={'model':model,'action':action,'input_indices':indices}
            payload={'reference_image':enc(R/'sources'/f'{model}.png'),'frames':[enc(R/'references'/action/f'{i:02}.png') for i in indices],
                     'image_size':{'width':256,'height':256},'seed':2026120602+len(jobs),'no_background':True,'additional_instructions':instructions}
            if not (d/'submit-started.json').exists():
                write(d/'request.json',payload);write(d/'mapping.json',m);(d/'prompt.txt').write_bytes((instructions+'\n').encode())
            jobs.append({'key':batch,**m});row['batches'].append(batch)
        clips.append(row)
if (R/'extra-jobs.json').exists():jobs=read(R/'extra-jobs.json')+jobs
write(R/'jobs.json',jobs);write(R/'clips-plan.json',clips)
print(f'{len(clips)} clips; {len(jobs)} bounded transfer batches; A1 dig reuses the exact ordinary frames.')
