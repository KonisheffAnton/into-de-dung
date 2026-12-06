#!/usr/bin/env python3
"""Собирает три утверждённых троглодитских облика из исходных PNG без правок."""
from __future__ import annotations
import argparse, hashlib, json, sys
from collections import Counter
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
REFINED_CLIPS = ROOT / "docs/art/troglodyte-ab-refine-c1-death-20261206/clips"
WHOLE_NINE_CLIPS = ROOT / "docs/art/troglodyte-bones-whole-nine-20261206/clips"
STILLS = ROOT / "docs/art/troglodyte-ab-refine-c1-death-20261206/sources"
BASE = ROOT / "assets/art_presets/approved/character_skins_v1"
FRAME = 256
PLAYBACK_SPEED = 0.85
SKINS = {
    "trog_club": ("A1", "Трог с дубиной", "A1"),
    "trog_warrior": ("B3", "Трог воин", "B3"),
    "trog_warhound": ("C1", "Трог пёс войны", "C1"),
}
CLIPS = {"idle": "idle", "buff": "dig", "death": "death"}
CLIP_SOURCES = {
    "A1": {action: REFINED_CLIPS / f"A1-{action}" for action in ("idle", "dig", "death")},
    "B3": {action: REFINED_CLIPS / f"B3-{action}" for action in ("idle", "dig", "death")},
    "C1": {
        "idle": WHOLE_NINE_CLIPS / "C1-idle",
        "dig": WHOLE_NINE_CLIPS / "C1-dig",
        "death": REFINED_CLIPS / "C1-death",
    },
}

def sha(data: bytes) -> str: return hashlib.sha256(data).hexdigest()
def rel(path: Path) -> str: return path.relative_to(ROOT).as_posix()

def outputs(skin_id: str) -> dict[str, bytes]:
    model, label, still_name = SKINS[skin_id]
    folder = BASE / skin_id
    out: dict[str, bytes] = {}
    still_path = STILLS / f"{still_name}.png"
    still = still_path.read_bytes()
    with Image.open(still_path) as image:
        image.load()
        if image.size != (FRAME, FRAME) or image.mode != "RGBA" or image.getchannel("A").getbbox() is None:
            raise ValueError(f"Invalid still geometry/content: {rel(still_path)}")
    out["still.png"] = still
    sources = [{"source": rel(still_path), "destination": "still.png", "sha256": sha(still), "kind": "still"}]
    records: dict[str, dict] = {}
    clip_bytes: dict[str, bytes] = {}
    for action, source_action in CLIPS.items():
        source_folder = CLIP_SOURCES[model][source_action]
        meta_path, sheet_path = source_folder / "clip.json", source_folder / "spritesheet.png"
        meta = json.loads(meta_path.read_text(encoding="utf-8"))
        expected_key = f"{model}-{source_action}"
        if meta.get("key") != expected_key or meta.get("frame_count") != 33 or meta.get("frame_size") != [256, 256] or meta.get("columns") != 8:
            raise ValueError(f"Clip metadata mismatch: {rel(meta_path)}")
        durations = meta.get("durations_ms")
        if not isinstance(durations, list) or len(durations) != 33 or any(type(value) is not int or value <= 0 for value in durations):
            raise ValueError(f"Bad durations: {rel(meta_path)}")
        frame_metadata = meta.get("frames")
        if not isinstance(frame_metadata, list) or len(frame_metadata) != 33:
            raise ValueError(f"Bad frame metadata: {rel(meta_path)}")
        expected_sum = {"idle": 2739, "dig": 3256, "death": 3420}[source_action]
        if sum(durations) != expected_sum:
            raise ValueError(f"Approved timing mismatch: {rel(meta_path)}")
        sheet = sheet_path.read_bytes()
        with Image.open(sheet_path) as atlas:
            atlas.load()
            if atlas.size != (2048, 1280) or atlas.mode != "RGBA":
                raise ValueError(f"Bad atlas geometry: {rel(sheet_path)}")
            for index in range(33):
                x, y = (index % 8) * FRAME, (index // 8) * FRAME
                cell = atlas.crop((x, y, x + FRAME, y + FRAME))
                frame_path = source_folder / "frames" / f"{index:02}.png"
                with Image.open(frame_path) as frame:
                    frame.load()
                    if frame.size != (FRAME, FRAME) or frame.mode != "RGBA" or cell.tobytes() != frame.tobytes():
                        raise ValueError(f"Atlas/frame mismatch at {index}: {rel(sheet_path)}")
                    bbox = frame.getchannel("A").getbbox()
                    if bbox is None or list(bbox) != frame_metadata[index].get("alpha_bbox"):
                        raise ValueError(f"Alpha bounds mismatch at {index}: {rel(frame_path)}")
        name = f"{action}.png"
        out[name] = sheet
        clip_bytes[action] = sheet
        loop = action == "idle"
        records[action] = {"durations_ms": durations, "loop": loop, "source": rel(sheet_path), "source_sha256": sha(sheet), "destination": name, "source_clip_json": rel(meta_path), "source_key": expected_key}
        sources.append({"source": rel(sheet_path), "destination": name, "sha256": sha(sheet), "kind": action})
    # Вторичный idle нужен каталогу и часам даже при отсутствии отдельного клипа.
    out["idle_secondary.png"] = clip_bytes["idle"]
    sources.append({"source": records["idle"]["source"], "destination": "idle_secondary.png", "sha256": sha(clip_bytes["idle"]), "kind": "idle_secondary_alias", "alias_of": "idle.png"})
    anims = ["idle", "idle_secondary", "buff", "death"]
    lines = ['[gd_resource type="SpriteFrames" load_steps=137 format=3]', '']
    for name in anims:
        lines.append(f'[ext_resource type="Texture2D" path="res://assets/art_presets/approved/character_skins_v1/{skin_id}/{name}.png" id="atlas_{name}"]')
    for name in anims:
        for i in range(33):
            ident = f"{name}_{i:02}"
            lines += ['', f'[sub_resource type="AtlasTexture" id="{ident}"]', f'atlas = ExtResource("atlas_{name}")', f'region = Rect2({i%8*256}, {i//8*256}, 256, 256)']
    lines += ['', '[resource]', 'animations = [']
    for aidx, name in enumerate(anims):
        source_name = "idle" if name == "idle_secondary" else name
        rec = records[source_name]
        durations = rec["durations_ms"]
        base = Counter(durations).most_common(1)[0][0]
        lines += ['{', '"frames": [']
        for i, duration in enumerate(durations):
            lines.append(f'{{"duration": {duration/base:.9f}, "texture": SubResource("{name}_{i:02}")}}' + (',' if i < 32 else ''))
        lines += ['],', f'"loop": {str(name in ("idle", "idle_secondary")).lower()},', f'"name": &"{name}",', f'"speed": {1000/base*PLAYBACK_SPEED:.9f}', '},' if aidx < 3 else '}']
    lines += [']', '']
    out["frames.tres"] = '\n'.join(lines).encode()
    out["skin.tres"] = '\n'.join(['[gd_resource type="Resource" script_class="CharacterSkinDefinition" load_steps=4 format=3]', '', '[ext_resource type="Script" path="res://scripts/demo/character_skin_definition.gd" id="1_script"]', f'[ext_resource type="Texture2D" path="res://assets/art_presets/approved/character_skins_v1/{skin_id}/still.png" id="2_still"]', f'[ext_resource type="SpriteFrames" path="res://assets/art_presets/approved/character_skins_v1/{skin_id}/frames.tres" id="3_animations"]', '', '[resource]', 'script = ExtResource("1_script")', f'id = &"{skin_id}"', 'class_id = &"sick_hobgoblin"', f'display_name = "{label}"', 'still = ExtResource("2_still")', 'animations = ExtResource("3_animations")', 'anchor = Vector2(128, 200)', 'texture_scale = 0.375', 'source_facing_x = -1', 'shieldbearer_palette_strength = 0.0', 'ambient_buff_interval = 0.0', '']).encode()
    manifest = {"format": 1, "base_commit": "e55f4fc248c99159cf0f027f0148df74419c7e23", "skin": skin_id, "class_id": "sick_hobgoblin", "display_name": label, "anchor": [128, 200], "canvas": [256, 256], "texture_scale": 0.375, "source_facing_x": -1, "ambient_buff_interval": 0.0, "playback_speed": PLAYBACK_SPEED, "duration_policy": "clips.*.durations_ms are unchanged source frame durations; effective runtime duration is source duration divided by playback_speed.", "sheet_layout": {"size": [2048, 1280], "columns": 8, "frames": 33}, "source_pngs": sources, "clips": records, "clip_source_policy": "A1 and B3 idle/dig/death and C1 death use the approved troglodyte-ab-refine-c1-death-20261206 package; only C1 idle/dig use troglodyte-bones-whole-nine-20261206. Stills use the refined package; they are byte-identical to the earlier stills.", "idle_secondary_provenance": "Byte-identical alias of selected idle clip.", "runtime_loop_policy": "idle and idle_secondary loop; buff and death do not loop."}
    manifest["artifact_sha256"] = {key: sha(value) for key, value in sorted(out.items())}
    out["manifest.json"] = (json.dumps(manifest, ensure_ascii=False, indent=2, sort_keys=True) + '\n').encode()
    durations_text = '\n'.join(f'- `{name}`: {sum(record["durations_ms"])} ms; loop `{str(record["loop"]).lower()}`.' for name, record in records.items())
    source_text = "\n".join(f"- `{name}`: `{record['source']}`" for name, record in records.items())
    out["README.md"] = (f"# {label}\n\nУтверждённый облик `{skin_id}`. Still и атласы скопированы побайтно из утверждённых источников; кадры проверены по отдельным PNG. Все клипы содержат 33 кадра 256×256, anchor (128,200), масштаб 0.375 и facing влево. `idle_secondary` побайтно повторяет `idle`.\n\nИсточники клипов:\n{source_text}\n\nA1/B3 и смерть C1 взяты из `troglodyte-ab-refine-c1-death-20261206`; только idle/dig C1 остаются из `troglodyte-bones-whole-nine-20261206`. Still PNG в двух пакетах побайтно совпадают.\n\n{durations_text}\n\nSource durations и метаданные клипов выше и в manifest не изменены. Воспроизведение идёт на скорости {PLAYBACK_SPEED:.2f} от исходной; эффективная длительность каждого клипа равна source duration / {PLAYBACK_SPEED:.2f}. Пропорции длительностей кадров сохранены.\n\n`buff` использует утверждённое копание и запускается способностями игры. Манифест содержит SHA-256 исходников и результатов.\n\nСборка: `python tools/art/build_trog_skins.py`; проверка: `python tools/art/build_trog_skins.py --check`.\n").encode()
    return out

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    bad = []
    for skin_id in SKINS:
        expected = outputs(skin_id)
        folder = BASE / skin_id
        if args.check:
            bad.extend(f"{skin_id}/{name}" for name, data in expected.items() if not (folder / name).is_file() or (folder / name).read_bytes() != data)
        else:
            folder.mkdir(parents=True, exist_ok=True)
            for name, data in expected.items():
                (folder / name).write_bytes(data)
    if bad:
        print("FAIL: " + ", ".join(bad), file=sys.stderr)
        return 1
    print(f"PASS: {len(SKINS)} skins; {len(SKINS) * 3 * 33} atlas cells match source frames; PNG bytes and generated metadata are deterministic")
    return 0

if __name__ == "__main__":
    try: raise SystemExit(main())
    except (OSError, ValueError, KeyError, json.JSONDecodeError) as error: raise SystemExit(f"BUILD FAILED: {error}") from error
