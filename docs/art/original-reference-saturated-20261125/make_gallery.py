"""Собирает автономную галерею сравнения переноса палитры."""
from __future__ import annotations

import html
import json
import re
import sys
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
MANIFEST_PATH = ROOT / "manifest.json"
OLD_ROOT = ROOT.parent / "original-reference-animation-20261124"
CLASS_IDS = ("fighter", "shieldbearer", "archer", "mage", "rogue")
CLASS_NAMES = {
	"fighter": "Воин", "shieldbearer": "Щитоносец", "archer": "Лучница",
	"mage": "Маг", "rogue": "Разбойник",
}
KINDS = ("idle", "death", "ability")
KIND_NAMES = {"idle": "Ожидание", "death": "Смерть", "ability": "Способность"}


def read_json(path: Path) -> Any:
	return json.loads(path.read_text(encoding="utf-8-sig"))


def image_path(relative: str, is_original: bool = False) -> Path:
	if not isinstance(relative, str) or not relative:
		raise ValueError(f"Пустой путь изображения: {relative!r}")
	path = (ROOT / relative).resolve()
	base = OLD_ROOT.resolve() if is_original else ROOT.resolve()
	if base not in path.parents:
		raise ValueError(f"Путь изображения выходит за разрешённый пакет: {relative}")
	if not path.is_file():
		raise FileNotFoundError(f"Не найден PNG: {relative}")
	return path


def frame_paths(value: Any, label: str) -> list[str]:
	if not isinstance(value, list):
		raise ValueError(f"{label}: кадры должны быть массивом путей")
	result: list[str] = []
	for item in value:
		path = item.get("path") if isinstance(item, dict) else item
		if not isinstance(path, str):
			raise ValueError(f"{label}: у кадра отсутствует path")
		result.append(path)
	return result


def load_package() -> tuple[dict[str, Any], list[dict[str, Any]], list[dict[str, str]]]:
	if not MANIFEST_PATH.is_file():
		raise FileNotFoundError(f"Ожидается manifest: {MANIFEST_PATH}")
	manifest = read_json(MANIFEST_PATH)
	clips = manifest.get("clips") if isinstance(manifest, dict) else None
	if not isinstance(clips, list) or len(clips) != 45:
		raise ValueError("manifest должен содержать все 45 клипов")
	if manifest.get("palette_verified") is not True:
		raise ValueError("manifest не подтверждает завершённую проверку переноса палитры")
	seen: set[str] = set()
	new_assets: set[str] = set()
	models: dict[str, dict[str, str]] = {}
	group_counts: dict[tuple[str, str], int] = {}
	prepared: list[dict[str, Any]] = []
	for clip in clips:
		if not isinstance(clip, dict):
			raise ValueError("Элемент clips должен быть объектом")
		key, class_id, kind = clip.get("key"), clip.get("id"), clip.get("kind")
		if not isinstance(key, str) or re.fullmatch(r"[A-Za-z0-9_-]+", key) is None or key in seen:
			raise ValueError(f"Недопустимый или повторный key: {key!r}")
		seen.add(key)
		if class_id not in CLASS_IDS or kind not in KINDS:
			raise ValueError(f"{key}: неизвестный класс или вид анимации")
		group = (class_id, kind)
		group_counts[group] = group_counts.get(group, 0) + 1
		frames = frame_paths(clip.get("frames"), key)
		original_frames = frame_paths(clip.get("original_frames"), key + " original")
		if len(frames) != 33 or len(original_frames) != 33:
			raise ValueError(f"{key}: для обеих палитр требуется по 33 кадра")
		durations = clip.get("durations_ms")
		if not isinstance(durations, list) or len(durations) != 33 or any(not isinstance(v, (int, float)) or v <= 0 for v in durations):
			raise ValueError(f"{key}: durations_ms должен содержать 33 положительных значения")
		input_rel, original_input_rel = clip.get("input"), clip.get("original_input")
		if not isinstance(input_rel, str) or not isinstance(original_input_rel, str):
			raise ValueError(f"{key}: отсутствуют пути входных моделей двух палитр")
		for relative, is_original in ((input_rel, False), (original_input_rel, True)):
			path = image_path(relative, is_original)
			with Image.open(path) as image:
				if image.format != "PNG" or image.size != (256, 256):
					raise ValueError(f"{relative}: ожидался PNG 256×256")
		if class_id not in models:
			models[class_id] = {"id": class_id, "name_ru": CLASS_NAMES[class_id], "input": input_rel, "original_input": original_input_rel}
		elif models[class_id]["input"] != input_rel or models[class_id]["original_input"] != original_input_rel:
			raise ValueError(f"{key}: пути моделей класса различаются между клипами")
		for relative in frames:
			path = image_path(relative)
			with Image.open(path) as image:
				if image.format != "PNG" or image.size != (256, 256):
					raise ValueError(f"{relative}: ожидался PNG 256×256")
			new_assets.add(relative)
		for relative in original_frames:
			path = image_path(relative, True)
			with Image.open(path) as image:
				if image.format != "PNG" or image.size != (256, 256):
					raise ValueError(f"{relative}: ожидался исходный PNG 256×256")
		new_assets.add(input_rel)
		prepared.append({
			"key": key, "id": class_id, "kind": kind, "variant": clip.get("variant"),
			"name_ru": clip.get("name_ru", ""), "ability_title": clip.get("ability_title", ""),
			"frames": frames, "original_frames": original_frames, "durations_ms": durations,
			"loop": bool(clip.get("loop")), "review_notes": clip.get("review_notes", []),
			"filmstrip": f"clips/{key}/filmstrip.png", "preview_gif": f"clips/{key}/preview.gif",
		})
	if set(models) != set(CLASS_IDS):
		raise ValueError("Для статического сравнения нужны модели всех пяти классов")
	if any(group_counts.get((class_id, kind), 0) != 3 for class_id in CLASS_IDS for kind in KINDS):
		raise ValueError("Ожидается по три варианта каждого вида анимации для каждого класса")
	if len(new_assets) != 1490:
		raise ValueError(f"Ожидалось 1490 PNG насыщенной палитры (1485 кадров и 5 моделей), найдено {len(new_assets)} путей")
	model_rows = [models[class_id] for class_id in CLASS_IDS]
	return manifest, prepared, model_rows


def build_previews(clips: list[dict[str, Any]]) -> None:
	for clip in clips:
		images: list[Image.Image] = []
		for relative in clip["frames"]:
			with Image.open(image_path(relative)) as source:
				images.append(source.convert("RGBA"))
		out_dir = ROOT / "clips" / clip["key"]
		out_dir.mkdir(parents=True, exist_ok=True)
		filmstrip = Image.new("RGBA", (256 * 5, 256), "#182131")
		indexes = [0, 8, 16, 24, 32]
		for column, index in enumerate(indexes):
			filmstrip.alpha_composite(images[index], (column * 256, 0))
		filmstrip.save(ROOT / clip["filmstrip"])
		gif_frames: list[Image.Image] = []
		for image in images:
			background = Image.new("RGBA", (256, 256), "#182131")
			background.alpha_composite(image)
			gif_frames.append(background.convert("RGB"))
		gif_frames[0].save(ROOT / clip["preview_gif"], save_all=True, append_images=gif_frames[1:], duration=clip["durations_ms"], loop=0, disposal=2, optimize=False)


def build_model_comparison(models: list[dict[str, str]]) -> None:
	label_width, label_height, cell_size = 110, 24, 256
	canvas = Image.new("RGBA", (label_width + cell_size * len(models), label_height * 2 + cell_size * 2), "#182131")
	draw = ImageDraw.Draw(canvas)
	font = ImageFont.load_default()
	for column, model in enumerate(models):
		x = label_width + column * cell_size
		name = model["id"]
		bounds = draw.textbbox((0, 0), name, font=font)
		draw.text((x + (cell_size - (bounds[2] - bounds[0])) // 2, 5), name, fill="#e8eef5", font=font)
	for row, field in enumerate(("original_input", "input")):
		y = label_height + row * (label_height + cell_size)
		label = "ORIGINAL" if row == 0 else "SATURATED"
		bounds = draw.textbbox((0, 0), label, font=font)
		draw.text((5, y + (cell_size - (bounds[3] - bounds[1])) // 2), label, fill="#e8eef5", font=font)
		for column, model in enumerate(models):
			with Image.open(image_path(model[field], field == "original_input")) as source:
				image = source.convert("RGBA")
			cell = Image.new("RGBA", (cell_size, cell_size), "#182131")
			cell.alpha_composite(image)
			canvas.alpha_composite(cell, (label_width + column * cell_size, y))
	canvas.convert("RGB").save(ROOT / "models-before-after.png")


def build_gallery(clips: list[dict[str, Any]], models: list[dict[str, str]]) -> None:
	for model in models:
		model["name"] = html.escape(model["name_ru"])
		model["new_src"] = html.escape(model["input"], quote=True)
		model["original_src"] = html.escape(model["original_input"], quote=True)
	model_cards = "".join(
		f'<article class="model-card"><h3>{m["name"]}</h3><div class="model-pair"><figure><img src="{m["original_src"]}" alt="Исходная палитра: {m["name"]}"><figcaption>Исходная</figcaption></figure><figure><img src="{m["new_src"]}" alt="Насыщенная палитра: {m["name"]}"><figcaption>Насыщенная</figcaption></figure></div></article>'
		for m in models
	)
	rows: list[str] = []
	for class_id in CLASS_IDS:
		for kind in KINDS:
			rows.append(f'<section><h3>{CLASS_NAMES[class_id]} · {KIND_NAMES[kind]}</h3><div class="grid" data-group="{class_id}-{kind}"></div></section>')
	sections = f'<section><h2>Пять исходных моделей</h2><p><a href="models-before-after.png">Сравнительный лист PNG · исходная строка сверху, насыщенная снизу</a></p><div class="model-grid">{model_cards}</div></section>'
	sections += "".join(f'<section class="class-section"><h2>{CLASS_NAMES[cid]}</h2>{"".join(row for row in rows if f"{cid}-" in row)}</section>' for cid in CLASS_IDS)
	serialized = json.dumps(clips, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
	(ROOT / "gallery.css").write_text(CSS, encoding="utf-8")
	(ROOT / "gallery.html").write_text(HTML.replace("__SECTIONS__", sections).replace("__DATA__", serialized), encoding="utf-8")


CSS = r'''*{box-sizing:border-box}body{margin:0;background:#101723;color:#e8eef5;font:16px/1.45 system-ui,sans-serif}header{padding:16px 22px;background:#1a2434;position:sticky;top:0;z-index:3}h1{margin:0 0 8px;font-size:24px}h2{margin:22px 0 8px}h3{margin:5px 0 9px}.controls{display:flex;gap:8px;flex-wrap:wrap;align-items:center}button,select{background:#2b3c54;border:1px solid #60718b;border-radius:6px;color:#fff;padding:7px 12px;cursor:pointer}main{max-width:1600px;margin:auto;padding:16px 22px}.class-section{border-top:1px solid #47566a;padding-top:8px}.model-grid{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:10px}.grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px}.model-card,article{min-width:0;background:#1b2739;border:1px solid #34465e;border-radius:9px;padding:10px}.model-pair{display:grid;grid-template-columns:1fr 1fr;gap:5px}.model-pair figure{margin:0;text-align:center}.model-pair img{display:block;width:100%;max-width:112px;aspect-ratio:1;object-fit:contain;margin:auto;background:#202b3d;image-rendering:pixelated}.model-pair figcaption,.meta{color:#c0ccda;font-size:13px}.stage{height:250px;display:grid;place-items:center;background:var(--stage,#182131);overflow:hidden}.stage canvas{width:153px;height:153px;image-rendering:pixelated}.large .stage{height:532px;display:block;overflow:auto}.large .stage canvas{display:block;width:512px;height:512px;max-width:none;max-height:none}.scrub{width:100%}.review-note{padding:8px;background:#493a25;border-left:4px solid #ffd27d;color:#ffe2ae}.pending{border-color:#ac8745}.error{color:#ff9999}.pending-label{color:#ffd27d}footer{padding:16px 22px;color:#ff9999}@media(max-width:1050px){.model-grid{grid-template-columns:repeat(3,minmax(0,1fr))}}@media(max-width:850px){header{position:static}.grid{grid-template-columns:repeat(2,minmax(0,1fr))}}@media(max-width:600px){main{padding:12px}.model-grid{grid-template-columns:repeat(2,minmax(0,1fr))}.grid{grid-template-columns:1fr}}'''

HTML = r'''<!doctype html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Насыщенная палитра · сравнение</title><link rel="stylesheet" href="gallery.css"></head><body><header><h1>Перенос насыщенной палитры на анимации</h1><div class="controls"><button id="mode">Сейчас: насыщенная · показать оригинал</button><button id="toggle">Пауза</button><button id="replay">Повторить</button><select id="speed"><option value="1">Скорость 1×</option><option value="0.5">0,5×</option><option value="1.5">1,5×</option></select><button id="scale">Увеличить ×2</button><select id="background"><option value="#182131">Тёмный фон</option><option value="#92999f">Серый фон</option><option value="#e4ddc8">Светлый фон</option></select></div></header><main><p>Цвет перенесён; движение прежнее; не внедрено. Переключение палитры сохраняет текущий кадр и позицию воспроизведения.</p><p><a href="field-gpu.png">Сравнение в поле GPU</a> · <a href="lower-row-palette.png">Нижняя строка палитры</a></p><div id="errors" class="error"></div>__SECTIONS__</main><script>
"use strict";
const CLIPS=__DATA__;let paused=false,speed=1,last=0,sourceMode='saturated',players=[];
const esc=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
for(const clip of CLIPS){
	const group=document.querySelector(`[data-group="${clip.id}-${clip.kind}"]`);if(!group)continue;
	const card=document.createElement('article');const title=clip.name_ru||clip.key||'Без названия';
	const notes=Array.isArray(clip.review_notes)?clip.review_notes:[];
	const noteMarkup=notes.length?`<p class="review-note"><strong>Пометка:</strong> ${notes.map(esc).join(' · ')}</p>`:'';
	card.innerHTML=`<h3>${esc(clip.variant||'')} · ${esc(title)}</h3><div class="stage"><canvas width="256" height="256"></canvas></div><input class="scrub" type="range" min="0" max="32" value="0" aria-label="Кадр"><p class="meta">33 кадра · ${clip.loop?'цикл':'удержание последнего кадра'}</p>${noteMarkup}<p class="meta"><a href="${esc(clip.filmstrip)}">Filmstrip</a> · <a href="${esc(clip.preview_gif)}">GIF · повторяется</a></p>`;
	group.appendChild(card);
	const player={clip,card,canvas:card.querySelector('canvas'),slider:card.querySelector('input'),index:0,elapsed:0,images:{original:new Image(),saturated:new Image()},paths:{original:'',saturated:''},tokens:{original:0,saturated:0},reportedErrors:new Set()};
	for(const mode of ['original','saturated']){
		player.images[mode].onload=()=>{if(sourceMode===mode)draw(player)};
		player.images[mode].onerror=()=>{document.querySelector('#errors').textContent=`Не удалось загрузить ${mode==='original'?'исходный':'насыщенный'} кадр ${player.index} клипа ${clip.name_ru||clip.key}`};
	}
	player.slider.oninput=()=>{paused=true;document.querySelector('#toggle').textContent='Играть';player.index=Number(player.slider.value);player.elapsed=0;draw(player)};
	players.push(player);draw(player);
}
function draw(player){
	const mode=sourceMode,frames=mode==='original'?player.clip.original_frames:player.clip.frames,path=frames[player.index];
	if(player.paths[mode]!==path){
		player.paths[mode]=path;const image=player.images[mode],token=++player.tokens[mode];
		image.onload=()=>{if(player.tokens[mode]===token&&sourceMode===mode)drawImage(player,image)};
		image.onerror=()=>{if(player.tokens[mode]===token)reportLoadError(player,mode,path)};
		image.src=path;if(image.complete){if(image.naturalWidth>0)drawImage(player,image);else reportLoadError(player,mode,path)}
		return;
	}
	const image=player.images[mode];if(image.complete&&image.naturalWidth>0)drawImage(player,image);
}
function reportLoadError(player,mode,path){const key=mode+':'+path;if(player.reportedErrors.has(key))return;player.reportedErrors.add(key);const message=`Не удалось загрузить ${mode==='original'?'исходный':'насыщенный'} кадр ${player.index} клипа ${player.clip.name_ru||player.clip.key}`;player.card.insertAdjacentHTML('beforeend',`<p class="error">${esc(message)}</p>`);document.querySelector('#errors').textContent+=`\n${message}`}
function drawImage(player,image){const ctx=player.canvas.getContext('2d');ctx.clearRect(0,0,256,256);ctx.drawImage(image,0,0);player.slider.value=player.index}
function tick(now){if(!last)last=now;const delta=Math.min(100,now-last);last=now;if(!paused)for(const p of players){p.elapsed+=delta*speed;while(p.elapsed>=(p.clip.durations_ms[p.index]||90)){p.elapsed-=p.clip.durations_ms[p.index]||90;if(p.index<p.clip.frames.length-1)p.index++;else if(p.clip.loop)p.index=0;else{p.elapsed=0;break}draw(p)}}requestAnimationFrame(tick)}
document.querySelector('#mode').onclick=()=>{sourceMode=sourceMode==='saturated'?'original':'saturated';for(const p of players)draw(p);document.querySelector('#mode').textContent=sourceMode==='saturated'?'Сейчас: насыщенная · показать оригинал':'Сейчас: оригинал · показать насыщенную'};
document.querySelector('#toggle').onclick=()=>{paused=!paused;document.querySelector('#toggle').textContent=paused?'Играть':'Пауза'};
document.querySelector('#replay').onclick=()=>{for(const p of players){p.index=0;p.elapsed=0;draw(p)}paused=false;document.querySelector('#toggle').textContent='Пауза'};
document.querySelector('#speed').onchange=e=>speed=Number(e.target.value);
document.querySelector('#scale').onclick=e=>{document.body.classList.toggle('large');e.target.textContent=document.body.classList.contains('large')?'Малый размер':'Увеличить ×2'};
document.querySelector('#background').onchange=e=>document.documentElement.style.setProperty('--stage',e.target.value);
requestAnimationFrame(tick);
</script></body></html>'''


def main() -> int:
	_, clips, models = load_package()
	build_previews(clips)
	build_model_comparison(models)
	build_gallery(clips, models)
	print(json.dumps({"clips": len(clips), "models": len(models), "previews": len(clips), "model_comparison": str(ROOT / "models-before-after.png"), "gallery": str(ROOT / "gallery.html")}, ensure_ascii=False))
	return 0


if __name__ == "__main__":
	sys.exit(main())
