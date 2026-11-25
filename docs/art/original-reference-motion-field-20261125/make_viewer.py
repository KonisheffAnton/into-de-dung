"""Строит временный просмотр 45 анимаций на неизменённом поле."""
from __future__ import annotations

import html
import json
import math
import re
import sys
from pathlib import Path
from typing import Any

from PIL import Image

ROOT = Path(__file__).resolve().parent
MANIFEST_PATH = ROOT / "manifest.json"
SATURATED_ROOT = ROOT.parent / "original-reference-saturated-20261125"
CLASS_IDS = ("fighter", "shieldbearer", "archer", "mage", "rogue")
CLASS_NAMES = {
	"fighter": "Воин", "shieldbearer": "Щитоносец", "archer": "Лучница",
	"mage": "Маг", "rogue": "Разбойник",
}
KINDS = ("idle", "death", "ability")
KIND_NAMES = {"idle": "Ожидание", "death": "Смерть", "ability": "Способности"}


def read_json(path: Path) -> Any:
	return json.loads(path.read_text(encoding="utf-8-sig"))


def resolve_saturated(path_value: Any, label: str) -> Path:
	if not isinstance(path_value, str) or not path_value:
		raise ValueError(f"{label}: отсутствует путь")
	path = (ROOT / path_value).resolve()
	if SATURATED_ROOT.resolve() not in path.parents:
		raise ValueError(f"{label}: путь не указывает в пакет насыщенной палитры: {path_value}")
	if not path.is_file():
		raise FileNotFoundError(f"{label}: файл отсутствует: {path_value}")
	return path


def validate_png(path: Path, dimensions: tuple[int, int], label: str) -> None:
	with Image.open(path) as image:
		if image.format != "PNG" or image.size != dimensions:
			raise ValueError(f"{label}: ожидался PNG {dimensions[0]}×{dimensions[1]}")


def frame_paths(value: Any, label: str) -> list[str]:
	if not isinstance(value, list):
		raise ValueError(f"{label}: frames должен быть массивом")
	paths: list[str] = []
	for item in value:
		path = item.get("path") if isinstance(item, dict) else item
		if not isinstance(path, str):
			raise ValueError(f"{label}: путь кадра не является строкой")
		paths.append(path)
	return paths


def validate_package() -> tuple[dict[str, Any], list[dict[str, Any]]]:
	if not MANIFEST_PATH.is_file():
		raise FileNotFoundError(f"Ожидается manifest: {MANIFEST_PATH}")
	manifest = read_json(MANIFEST_PATH)
	if manifest.get("canvas") != [1280, 720]:
		raise ValueError("Разрешение поля в manifest должно быть 1280×720")
	background = manifest.get("background")
	validate_png(resolve_saturated(background, "background"), (1280, 720), "background")
	capture = read_json(SATURATED_ROOT / "capture.json")
	figures = capture.get("figures")
	if not isinstance(figures, list) or {item.get("id") for item in figures} != set(CLASS_IDS):
		raise ValueError("capture.json должен содержать точные положения всех пяти классов")
	capture_by_id = {item["id"]: item for item in figures}
	groups = manifest.get("groups")
	if not isinstance(groups, list) or len(groups) != 9:
		raise ValueError("manifest должен содержать девять групп анимаций")
	seen_groups: set[tuple[str, int]] = set()
	group_counts: dict[str, int] = {}
	frame_count = 0
	for group in groups:
		if not isinstance(group, dict) or group.get("kind") not in KINDS or group.get("variant") not in (1, 2, 3):
			raise ValueError("У группы неизвестный kind/variant")
		key = (group["kind"], group["variant"])
		if key in seen_groups or group.get("key") != f"{key[0]}-{key[1]}":
			raise ValueError(f"Повторная или неверно названная группа: {key}")
		seen_groups.add(key)
		group_counts[group["kind"]] = group_counts.get(group["kind"], 0) + 1
		actors = group.get("actors")
		if not isinstance(actors, list) or len(actors) != len(CLASS_IDS):
			raise ValueError(f"{group['key']}: нужно ровно пять фигур")
		if [actor.get("id") for actor in actors if isinstance(actor, dict)] != list(CLASS_IDS):
			raise ValueError(f"{group['key']}: фигуры должны идти в согласованном порядке классов")
		durations = group.get("durations_ms")
		if not isinstance(durations, list) or len(durations) != 33 or any(not isinstance(value, (int, float)) or value <= 0 for value in durations):
			raise ValueError(f"{group['key']}: требуются 33 положительных интервала")
		if not isinstance(group.get("loop"), bool):
			raise ValueError(f"{group['key']}: loop должен быть bool")
		if group["loop"] != (group["kind"] == "idle"):
			raise ValueError(f"{group['key']}: ожидание должно зацикливаться, остальные клипы должны удерживать финальный кадр")
		for actor in actors:
			actor_id = actor["id"]
			if actor.get("name_ru") != CLASS_NAMES[actor_id]:
				raise ValueError(f"{group['key']}/{actor_id}: имя класса не совпало")
			if actor.get("clip_key") != f"{actor_id}-{group['kind']}-{group['variant']}":
				raise ValueError(f"{group['key']}/{actor_id}: clip_key не совпал с группой")
			origin = actor.get("origin")
			capture_figure = capture_by_id[actor_id]
			if not isinstance(origin, list) or len(origin) != 2 or origin != capture_figure.get("canvas_origin"):
				raise ValueError(f"{group['key']}/{actor_id}: origin отличается от capture.json")
			scale = actor.get("scale")
			if not isinstance(scale, (int, float)) or not math.isclose(float(scale), float(capture_figure.get("scale", -1)), abs_tol=1e-7):
				raise ValueError(f"{group['key']}/{actor_id}: scale отличается от capture.json")
			paths = frame_paths(actor.get("frames"), f"{group['key']}/{actor_id}")
			if len(paths) != 33:
				raise ValueError(f"{group['key']}/{actor_id}: нужны все 33 кадра")
			for path in paths:
				validate_png(resolve_saturated(path, f"{group['key']}/{actor_id}"), (256, 256), path)
			frame_count += len(paths)
			notes = actor.get("review_notes", [])
			if not isinstance(notes, list) or any(not isinstance(note, str) for note in notes):
				raise ValueError(f"{group['key']}/{actor_id}: review_notes должен быть массивом строк")
		for field, expected_format in (("webp", "WEBP"), ("gif", "GIF")):
			relative = group.get(field)
			if not isinstance(relative, str) or not relative or (ROOT / relative).resolve().parent != (ROOT / "renders").resolve():
				raise ValueError(f"{group['key']}: неверный путь {field}")
			path = ROOT / relative
			if not path.is_file():
				raise FileNotFoundError(f"{group['key']}: отсутствует preview {relative}")
			with Image.open(path) as image:
				if image.format != expected_format:
					raise ValueError(f"{relative}: ожидался {expected_format}")
		filmstrip = group.get("filmstrip")
		if not isinstance(filmstrip, str) or (ROOT / filmstrip).resolve().parent != (ROOT / "renders").resolve():
			raise ValueError(f"{group['key']}: неверный путь filmstrip")
		with Image.open(ROOT / filmstrip) as image:
			if image.format != "PNG":
				raise ValueError(f"{filmstrip}: ожидался PNG")
	if group_counts != {"idle": 3, "death": 3, "ability": 3} or frame_count != 1485:
		raise ValueError(f"Ожидалось по три группы на вид и 1485 кадров; обнаружено {group_counts}, {frame_count}")
	return manifest, groups


def generate_viewer(manifest: dict[str, Any], groups: list[dict[str, Any]]) -> None:
	viewer_groups = [{
		"key": group["key"], "kind": group["kind"], "variant": group["variant"],
		"durations_ms": group["durations_ms"], "loop": group["loop"],
		"webp": group["webp"], "gif": group["gif"],
		"filmstrip": group.get("filmstrip"),
		"actors": [{
			"id": actor["id"], "name_ru": actor["name_ru"], "clip_key": actor["clip_key"],
			"origin": actor["origin"], "scale": actor["scale"],
			"frames": frame_paths(actor["frames"], f"{group['key']}/{actor['id']}"),
			"review_notes": actor.get("review_notes", []),
		} for actor in group["actors"]],
	} for group in groups]
	data = json.dumps(viewer_groups, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
	background = json.dumps(manifest["background"], ensure_ascii=False)
	(ROOT / "viewer.css").write_text(CSS, encoding="utf-8")
	(ROOT / "viewer.html").write_text(HTML.replace("__GROUPS__", data).replace("__BACKGROUND__", background), encoding="utf-8")
	(ROOT / "viewer-checks.json").write_text(json.dumps({
		"manifest_groups": len(groups), "groups_by_kind": {kind: sum(group["kind"] == kind for group in groups) for kind in KINDS},
		"actors_per_group": 5, "frame_paths_validated": 1485, "canvas": [1280, 720],
		"background_validated": manifest["background"], "preview_formats": {"webp": 9, "gif": 9},
		"filmstrips": 9, "preload_frames_per_group": 33, "frame_sets_per_group": 5,
		"clock_waits_for_preload_and_background": True, "partial_frame_sets_drawn": False,
		"stale_group_loads_ignored": True, "background_and_frame_errors_reported": True,
		"clip_error_clears_on_group_change": True,
		"origins_scale_checked_against": "../original-reference-saturated-20261125/capture.json",
		"manifest_modified": False, "raw_images_modified": False, "integration": False,
	}, ensure_ascii=False, indent=2), encoding="utf-8")


CSS = r'''*{box-sizing:border-box}body{margin:0;background:#101723;color:#e8eef5;font:16px/1.45 system-ui,sans-serif}header{padding:14px 20px;background:#1a2434;position:sticky;top:0;z-index:3}h1{margin:0 0 8px;font-size:23px}.controls{display:flex;align-items:center;gap:8px;flex-wrap:wrap}button,select{background:#2b3c54;border:1px solid #60718b;border-radius:6px;color:#fff;padding:7px 11px;cursor:pointer}main{padding:14px 20px}.status{color:#c2cedd;margin:4px 0 10px}.field-scroll{width:100%;max-height:calc(100vh - 145px);overflow:auto;background:#0b111a;border:1px solid #34465e}.field{display:block;width:1280px;height:720px;image-rendering:pixelated}.large .field{width:2560px;height:1440px}.legend{display:flex;gap:14px;flex-wrap:wrap;padding:8px 0;color:#e6edf5}.reviews{margin:6px 0 10px;padding:8px 12px;background:#1b2739;border-left:4px solid #ffd27d;border-radius:4px}.reviews ul{margin:4px 0;padding-left:22px}.error{color:#ff9999}.links{display:flex;gap:14px;padding:8px 0}a{color:#f0c27a}@media(max-width:600px){header{position:static;padding:12px}main{padding:10px}.field-scroll{max-height:65vh}}'''

HTML = r'''<!doctype html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Полевой просмотр анимаций</title><link rel="stylesheet" href="viewer.css"></head><body><header><h1>Анимации на поле · временный просмотр</h1><div class="controls"><select id="kind"><option value="idle">Ожидание</option><option value="death">Смерть</option><option value="ability">Способности</option></select><select id="variant"><option value="1">Вариант 1</option><option value="2">Вариант 2</option><option value="3">Вариант 3</option></select><button id="toggle">Пауза</button><button id="replay">Повторить</button><select id="speed"><option value="1">Скорость 1×</option><option value="0.5">0,5×</option><option value="1.5">1,5×</option></select><input id="scrub" type="range" min="0" max="32" value="0" aria-label="Кадр"><button id="scale">Поле 1×</button></div></header><main><p class="status">Временный предпросмотр на существующем поле. Не внедрено.</p><div id="load-status" class="status" aria-live="polite"></div><div id="legend" class="legend"></div><div id="reviews" class="reviews"></div><div class="links"><a id="webp" href="#">WebP-превью</a><a id="gif" href="#">GIF-превью</a><a id="filmstrip" href="#">Лента кадров</a></div><div id="errors" class="error"></div><div class="field-scroll"><canvas id="field" class="field" width="1280" height="720"></canvas></div></main><script>
"use strict";
const GROUPS=__GROUPS__,BACKGROUND=__BACKGROUND__;
const $=id=>document.getElementById(id);let currentGroup=null,currentState=null,selectionToken=0,index=0,elapsed=0,paused=false,speed=1,lastTime=0,backgroundImage=new Image(),backgroundReady=false,backgroundError='';
const esc=value=>String(value).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
backgroundImage.onload=()=>{backgroundReady=true;backgroundError='';showErrors();drawField()};backgroundImage.onerror=()=>{backgroundError='Не удалось загрузить фон поля';showErrors();$('load-status').textContent='Ожидается фон поля'};backgroundImage.src=BACKGROUND;
function pathList(actor){return actor.frames.map(frame=>typeof frame==='string'?frame:frame.path)}
function showErrors(){const clipError=currentState&&currentState.error?currentState.error:'';$('errors').textContent=[backgroundError,clipError].filter(Boolean).join(' · ')}
function updateGroup(){const kind=$('kind').value,variant=Number($('variant').value),group=GROUPS.find(item=>item.kind===kind&&item.variant===variant);if(!group)return;selectionToken++;currentGroup=group;index=0;elapsed=0;currentState={token:selectionToken,frames:new Array(33),ready:false,error:'',loadedCount:0,actors:group.actors.map(actor=>({...actor,framePaths:pathList(actor)}))};$('scrub').value='0';$('webp').href=group.webp;$('gif').href=group.gif;$('filmstrip').href=group.filmstrip||'#';$('legend').innerHTML=currentState.actors.map(actor=>`<span>${esc(actor.name_ru)}</span>`).join('');const notes=currentState.actors.flatMap(actor=>(actor.review_notes||[]).map(note=>`<li><strong>${esc(actor.name_ru)}:</strong> ${esc(note)}</li>`));$('reviews').innerHTML=notes.length?`<strong>Пометки текущей группы</strong><ul>${notes.join('')}</ul>`:'<span>Известных пометок для этой группы нет.</span>';showErrors();$('load-status').textContent='Загрузка кадров: 0 / 33 наборов';drawField();preloadGroup(currentState)}
function preloadGroup(state){const frameLoads=[];for(let frameIndex=0;frameIndex<33;frameIndex++){const frameLoad=Promise.all(state.actors.map(actor=>new Promise(resolve=>{const image=new Image();let settled=false;const finish=ok=>{if(settled)return;settled=true;resolve({ok,image,actor,path:actor.framePaths[frameIndex]})};image.onload=()=>finish(true);image.onerror=()=>finish(false);image.src=actor.framePaths[frameIndex];if(image.complete)finish(image.naturalWidth>0)}))).then(results=>({frameIndex,results}));frameLoads.push(frameLoad)}Promise.all(frameLoads).then(batches=>{if(currentState!==state||state.token!==selectionToken)return;const failures=[];for(const batch of batches){const bad=batch.results.find(item=>!item.ok);if(bad)failures.push(bad);else state.frames[batch.frameIndex]=batch.results.map(item=>item.image)}if(failures.length){const bad=failures[0];state.error=`Не удалось загрузить кадр клипа ${bad.actor.clip_key}: ${bad.path}`;state.ready=false;$('load-status').textContent='Загрузка остановлена: ошибка кадра';showErrors();drawField();return}state.loadedCount=33;state.ready=true;state.error='';elapsed=0;$('load-status').textContent='Все 33 набора кадров загружены';showErrors();drawField()});let completed=0;for(const frameLoad of frameLoads)frameLoad.then(()=>{if(currentState!==state||state.token!==selectionToken)return;completed++;$('load-status').textContent=`Загрузка кадров: ${completed} / 33 наборов`})}
function drawField(){const canvas=$('field'),ctx=canvas.getContext('2d');ctx.imageSmoothingEnabled=false;ctx.clearRect(0,0,1280,720);if(!backgroundReady)return;ctx.drawImage(backgroundImage,0,0,1280,720);if(!currentGroup||!currentState)return;if(!currentState.ready){$('scrub').value=String(index);return}const images=currentState.frames[index];for(let actorIndex=0;actorIndex<currentState.actors.length;actorIndex++){const actor=currentState.actors[actorIndex],image=images[actorIndex],scale=Number(actor.scale);ctx.drawImage(image,Number(actor.origin[0]),Number(actor.origin[1]),image.width*scale,image.height*scale)}$('scrub').value=String(index)}
function tick(now){if(!lastTime)lastTime=now;const delta=Math.min(100,now-lastTime);lastTime=now;if(!paused&&currentGroup&&currentState&&currentState.ready&&backgroundReady){elapsed+=delta*speed;const durations=currentGroup.durations_ms;while(elapsed>=durations[index]){elapsed-=durations[index];if(index<32)index++;else if(currentGroup.loop)index=0;else{elapsed=0;break}drawField()}}requestAnimationFrame(tick)}
$('kind').onchange=updateGroup;$('variant').onchange=updateGroup;$('toggle').onclick=()=>{paused=!paused;$('toggle').textContent=paused?'Играть':'Пауза'};$('replay').onclick=()=>{index=0;elapsed=0;paused=false;$('toggle').textContent='Пауза';drawField()};$('speed').onchange=event=>speed=Number(event.target.value);$('scrub').oninput=event=>{paused=true;$('toggle').textContent='Играть';index=Number(event.target.value);elapsed=0;drawField()};$('scale').onclick=event=>{document.body.classList.toggle('large');event.target.textContent=document.body.classList.contains('large')?'Поле 2×':'Поле 1×'};
updateGroup();requestAnimationFrame(tick);
</script></body></html>'''


def main() -> int:
	manifest, groups = validate_package()
	generate_viewer(manifest, groups)
	print(json.dumps({"groups": len(groups), "actors": 45, "frames": 1485, "webp_gif_pairs": 9, "html": str(ROOT / "viewer.html")}, ensure_ascii=False))
	return 0


if __name__ == "__main__":
	sys.exit(main())
