#!/usr/bin/env python3
"""Собирает утверждённые анимации хоб-гоблина без изменения исходных PNG."""
from __future__ import annotations
import argparse, hashlib, json, math, sys
from collections import Counter
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[2]
PACKAGE = ROOT / "assets/art_presets/approved/character_skins_v1/sick_hobgoblin"
FRAME = 256
PLAYBACK_SPEED = 0.85
SOURCE_ROOT = "docs/art/hobgoblin-warm-integration-20261205/sources"
# idle_secondary intentionally aliases the selected idle sheet: the clock still
# selects a rare slot, but no second drawing is invented for this character.
CLIPS = {
    "idle": ("idle", "idle", True, [83] * 33),
    "idle_secondary": ("idle", "idle", True, [83] * 33),
    "buff": ("buff", "buff", False, [83] * 32 + [600]),
    "death": ("death", "death", False, [60] * 32 + [1500]),
}
def sha(data: bytes) -> str: return hashlib.sha256(data).hexdigest()
def rel(path: Path) -> str: return path.relative_to(ROOT).as_posix()
def outputs() -> tuple[dict[str, bytes], dict]:
    out: dict[str, bytes] = {}
    sources = []
    still_src = ROOT / SOURCE_ROOT / "still.png"
    still = still_src.read_bytes()
    with Image.open(still_src) as im:
        bbox = im.getchannel("A").getbbox()
        if im.size != (FRAME, FRAME) or im.mode != "RGBA" or bbox is None or bbox[3] - bbox[1] != 152: raise ValueError("Invalid still geometry/content: expected 256x256 RGBA and alpha bbox height 152")
    out["still.png"] = still
    sources.append({"source":rel(still_src),"destination":"still.png","sha256":sha(still),"kind":"still"})
    records = {}
    source_bytes: dict[str, bytes] = {}
    verified_source_keys: set[str] = set()
    for name, (source_key, metadata_key, loop, expected_durations) in CLIPS.items():
        folder = ROOT / SOURCE_ROOT / source_key
        meta_path, sheet_path = folder / "clip.json", folder / "spritesheet.png"
        if name == "buff":
            # Новый выбранный клип хранится отдельно, чтобы прежний исходник и его превью оставались неизменными.
            meta_path = ROOT / "docs/art/hobgoblin-dig-regenerate-20261205/runtime-clip.json"
            sheet_path = ROOT / "docs/art/hobgoblin-dig-regenerate-20261205/candidate.png"
        meta = json.loads(meta_path.read_text(encoding="utf-8")); sheet = sheet_path.read_bytes()
        if meta.get("key") != metadata_key or meta.get("actual_frames") != 33 or meta.get("loop") is not loop or meta.get("canvas") != [256,256] or meta.get("anchor") != [128,200]: raise ValueError(f"Clip metadata mismatch: {rel(meta_path)}")
        durations = meta.get("durations_ms")
        if not isinstance(durations,list) or len(durations)!=33 or any(type(x) is not int or x<=0 for x in durations): raise ValueError(f"Bad durations: {rel(meta_path)}")
        if durations != expected_durations: raise ValueError(f"Approved timing mismatch: {rel(meta_path)}")
        if source_key not in verified_source_keys:
            with Image.open(sheet_path) as atlas:
                atlas.load()
                if atlas.size != (2048,1280) or atlas.mode != "RGBA": raise ValueError(f"Bad atlas geometry: {rel(sheet_path)}")
                for i in range(33):
                    x,y=(i%8)*FRAME,(i//8)*FRAME
                    if atlas.crop((x,y,x+FRAME,y+FRAME)).getchannel("A").getbbox() is None: raise ValueError(f"Empty atlas cell {i}: {rel(sheet_path)}")
            verified_source_keys.add(source_key)
        output_name = f"{name}.png"
        out[output_name] = sheet
        source_bytes[name] = sheet
        records[name] = {"durations_ms":durations,"loop":loop,"source":rel(sheet_path),"source_sha256":sha(sheet),"destination":output_name,"source_clip_json":rel(meta_path),"source_key":source_key}
        if name != "idle_secondary": sources.append({"source":rel(sheet_path),"destination":output_name,"sha256":sha(sheet),"kind":name})
    # Keep the legacy asset path referenced by SpriteFrames byte-identical to idle.
    out["idle_secondary.png"] = source_bytes["idle_secondary"]
    sources.append({"source":rel(ROOT / SOURCE_ROOT / "idle" / "spritesheet.png"),"destination":"idle_secondary.png","sha256":sha(source_bytes["idle_secondary"]),"kind":"idle_secondary_alias","alias_of":"idle.png"})
    anim_names = list(CLIPS)
    lines = ['[gd_resource type="SpriteFrames" load_steps=137 format=3]', '']
    for name in anim_names: lines.append(f'[ext_resource type="Texture2D" path="res://assets/art_presets/approved/character_skins_v1/sick_hobgoblin/{records[name]["destination"]}" id="atlas_{name}"]')
    for name in anim_names:
        for i in range(33):
            ident=f"{name}_{i:02d}"; lines += ['',f'[sub_resource type="AtlasTexture" id="{ident}"]',f'atlas = ExtResource("atlas_{name}")',f'region = Rect2({i%8*256}, {i//8*256}, 256, 256)']
    lines += ['', '[resource]', 'animations = [']
    for aidx,name in enumerate(anim_names):
        rec=records[name]; durations=rec['durations_ms']; base=Counter(durations).most_common(1)[0][0]
        lines += ['{','"frames": [']
        for i,dur in enumerate(durations): lines.append(f'{{"duration": {dur/base:.9f}, "texture": SubResource("{name}_{i:02d}")}}' + (',' if i<32 else ''))
        lines += ['],',f'"loop": {str(rec["loop"]).lower()},',f'"name": &"{name}",',f'"speed": {1000/base*PLAYBACK_SPEED:.9f}', '},' if aidx<3 else '}']
    lines += [']','']
    out['frames.tres']='\n'.join(lines).encode()
    out['skin.tres']='\n'.join(['[gd_resource type="Resource" script_class="CharacterSkinDefinition" load_steps=4 format=3]','','[ext_resource type="Script" path="res://scripts/demo/character_skin_definition.gd" id="1_script"]','[ext_resource type="Texture2D" path="res://assets/art_presets/approved/character_skins_v1/sick_hobgoblin/still.png" id="2_still"]','[ext_resource type="SpriteFrames" path="res://assets/art_presets/approved/character_skins_v1/sick_hobgoblin/frames.tres" id="3_animations"]','','[resource]','script = ExtResource("1_script")','id = &"sick_hobgoblin"','class_id = &"sick_hobgoblin"','display_name = "Нездоровый хоб-гоблин"','still = ExtResource("2_still")','animations = ExtResource("3_animations")','anchor = Vector2(128, 200)','texture_scale = 0.375','source_facing_x = -1','shieldbearer_palette_strength = 0.0','ambient_buff_interval = 18.0','']).encode()
    manifest={"format":2,"base_commit":"6e0ed8d256fd907ff0d592659ea4e714cdf691ac","skin":"sick_hobgoblin","class_id":"sick_hobgoblin","anchor":[128,200],"canvas":[256,256],"still_alpha_bbox_height":152,"texture_scale":0.375,"source_facing_x":-1,"ambient_buff_interval":18.0,"playback_speed":PLAYBACK_SPEED,"duration_policy":"clips.*.durations_ms are unchanged source frame durations; effective runtime duration is source duration divided by playback_speed.","sheet_layout":{"size":[2048,1280],"columns":8,"frames":33},"source_pngs":sources,"clips":records,"idle_secondary_provenance":"Byte-identical alias of selected idle clip; no separate animation was authored.","buff_provenance":"Selected new whole PixelLab digging clip; only 8 detached alpha pixels were cleared, with RGB and all other RGBA pixels preserved. Face and eye closures on frames12-14/19-21 remain as generated; no local face edits. Provenance: docs/art/hobgoblin-dig-regenerate-20261205/.","death_provenance":"Selected clean fall clip with a held final pose; source PNG bytes are preserved."}
    manifest["artifact_sha256"]={k:sha(v) for k,v in sorted(out.items())}
    out['manifest.json']=(json.dumps(manifest,ensure_ascii=False,indent=2,sort_keys=True)+'\n').encode()
    durations="\n".join(f"- `{n}`: {sum(r['durations_ms'])} ms; loop `{str(r['loop']).lower()}`; per-frame durations are in manifest." for n,r in records.items())
    out['README.md']=("# Хоб-гоблин\n\nОбновлённый тёпло-серый облик `sick_hobgoblin`: still и три исходных атласа скопированы без перекраски, обрезки или нормализации PNG. Все клипы используют 33 кадра 256×256 и авторский anchor (128,200); итоговый масштаб 0.375 и facing влево дают размер тела 3/4 от Воина. `idle_secondary.png` — побайтная копия выбранного idle, чтобы редкий слот часов не вводил второй рисунок.\n\n"+durations+f"\n\nИсходные длительности выше и в manifest не изменены. Воспроизведение идёт на скорости {PLAYBACK_SPEED:.2f} от исходной; эффективная длительность каждого клипа равна source duration / {PLAYBACK_SPEED:.2f}. Пропорции длительностей кадров сохранены.\n\n`buff` — косметическое копание с интервалом 18 секунд, не новая игровая способность. Смерть сохраняет чистую конечную позу и авторскую паузу. SHA-256 исходников и результатов записаны в `manifest.json`.\n\nЗапуск: `python tools/art/build_hobgoblin_skin.py`; проверка без записи: `python tools/art/build_hobgoblin_skin.py --check`.\n").encode()
    return out,manifest
def main()->int:
    p=argparse.ArgumentParser(); p.add_argument('--check',action='store_true'); args=p.parse_args()
    expected,manifest=outputs()
    if args.check:
        bad=[n for n,b in expected.items() if not (PACKAGE/n).is_file() or (PACKAGE/n).read_bytes()!=b]
        if bad: print('FAIL: '+', '.join(bad),file=sys.stderr); return 1
        unique_clip_sources = len({record["source_key"] for record in manifest["clips"].values()})
        print(f"PASS: {len(manifest['source_pngs'])} source PNGs byte-exact; {unique_clip_sources * 33} unique atlas cells verified; deterministic outputs match")
        return 0
    PACKAGE.mkdir(parents=True,exist_ok=True)
    for n,b in expected.items(): (PACKAGE/n).write_bytes(b)
    print(f"Built {len(expected)} deterministic outputs in {PACKAGE}")
    unique_clip_sources = len({record["source_key"] for record in manifest["clips"].values()})
    print(f"PASS: {len(manifest['source_pngs'])} source PNGs byte-exact; {unique_clip_sources * 33} unique atlas cells verified")
    return 0
if __name__=='__main__':
    try: raise SystemExit(main())
    except (OSError,ValueError,KeyError,json.JSONDecodeError) as e: raise SystemExit(f"BUILD FAILED: {e}") from e
