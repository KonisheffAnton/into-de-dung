"""Inspection sheets pair each source pose with its transferred counterpart."""
import json,math
from pathlib import Path
from PIL import Image,ImageDraw
R=Path(__file__).resolve().parent
for meta_path in (R/'clips').glob('*/clip.json'):
    dest=meta_path.parent;meta=json.loads(meta_path.read_text(encoding='utf-8'))
    signature_file=dest/'motion-contact-signature.json'
    if (dest/'motion-contact-2.png').exists() and signature_file.exists() and json.loads(signature_file.read_text())['signature']==meta['signature']:continue
    for part,indices in enumerate([range(18),range(18,33)],1):
        out=Image.new('RGB',(1536,math.ceil(len(indices)/3)*280),(42,43,50));draw=ImageDraw.Draw(out)
        for slot,i in enumerate(indices):
            x=slot%3*512;y=slot//3*280
            for col,p in enumerate([R/'references'/meta['action']/f'{i:02}.png',dest/'frames'/f'{i:02}.png']):
                im=Image.open(p).convert('RGBA');out.paste(im,(x+col*256,y+24),im)
            draw.text((x+4,y+4),f'frame {i}: ordinary | {meta["key"]}',fill='white')
        out.save(dest/f'motion-contact-{part}.png')
    signature_file.write_bytes((json.dumps({'signature':meta['signature']})+'\n').encode())
    print(meta['key'],flush=True)
