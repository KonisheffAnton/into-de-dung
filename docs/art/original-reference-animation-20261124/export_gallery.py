"""Сохраняет исходные кадры PixelLab и строит автономную галерею просмотра."""
from __future__ import annotations

import base64
import hashlib
import html
import io
import json
import re
import sys
from pathlib import Path
from typing import Any

from PIL import Image

ROOT = Path(__file__).resolve().parent
JOBS = Path("D:/Codex/home/generated_images/original-reference-animation-20261124/pixellab")
CLASS_IDS = ("fighter", "shieldbearer", "archer", "mage", "rogue")
CLASS_NAMES = {
	"fighter": "Воин", "shieldbearer": "Щитоносец", "archer": "Лучница",
	"mage": "Маг", "rogue": "Разбойник",
}
KINDS = ("idle", "death", "ability")
LABELS = {"idle": "Ожидание", "death": "Смерть", "ability": "Способность"}
PENDING_JOB_STATUSES = {"pending", "queued", "processing", "running", "active", "in_progress"}
TERMINAL_JOB_STATUSES = {"failed", "cancelled"}


def read_json(path: Path) -> Any:
	return json.loads(path.read_text(encoding="utf-8-sig"))


def sha256(data: bytes) -> str:
	return hashlib.sha256(data).hexdigest()


def flattened_pixels(image: Image.Image) -> tuple[Any, ...]:
	get_flattened_data = getattr(image, "get_flattened_data", None)
	if get_flattened_data is not None:
		values = get_flattened_data()
		return tuple(values)
	return tuple(image.getdata())


def safe_key(value: Any) -> bool:
	return isinstance(value, str) and re.fullmatch(r"[A-Za-z0-9_-]+", value) is not None


def png_metrics(raw: bytes, row: dict[str, Any], index: int) -> tuple[Image.Image, dict[str, Any]]:
	image = Image.open(io.BytesIO(raw))
	image.load()
	if image.format != "PNG" or image.size != (256, 256):
		raise ValueError(f"Кадр {index}: ожидался исходный PNG 256×256, получено {image.format} {image.size}")
	image = image.convert("RGBA")
	alpha = image.getchannel("A")
	box = alpha.getbbox()
	visible = alpha.point(lambda value: 255 if value > 0 else 0).getbbox()
	metrics = {
		"sha256_raw_png": sha256(raw), "alpha_bbox": list(box) if box else None,
		"visible_bbox": list(visible) if visible else None,
		"touches_canvas_edge": bool(box and (box[0] == 0 or box[1] == 0 or box[2] == 256 or box[3] == 256)),
	}
	return image, metrics


def save_preview_gif(out_dir: Path, frames: list[Image.Image], durations: list[int]) -> str:
	preview_frames: list[Image.Image] = []
	for frame in frames:
		background = Image.new("RGBA", (256, 256), "#182131")
		background.alpha_composite(frame)
		preview_frames.append(background.convert("RGB"))
	path = out_dir / "preview.gif"
	preview_frames[0].save(path, save_all=True, append_images=preview_frames[1:], duration=durations, loop=0, disposal=2, optimize=False)
	return path.relative_to(ROOT).as_posix()


def process_clip(row: dict[str, Any], review_notes: dict[str, list[str]]) -> dict[str, Any]:
	key = row.get("key")
	note_fields = {"review_notes": review_notes[key]} if isinstance(key, str) and key in review_notes else {}
	if not safe_key(key):
		raise ValueError(f"Недопустимый key: {key!r}")
	if row.get("id") not in CLASS_IDS or row.get("kind") not in KINDS:
		raise ValueError(f"{key}: неизвестные id/kind: {row.get('id')!r}/{row.get('kind')!r}")
	if row.get("variant") not in (1, 2, 3, "variant1", "variant2", "variant3"):
		raise ValueError(f"{key}: variant должен быть variant1..variant3")
	if row.get("frame_count") != 32 or row.get("expected_frames") != 33:
		raise ValueError(f"{key}: frame_count/expected_frames должен быть 32/33")
	job_dir = JOBS / key
	admission_path, job_path = job_dir / "admission.json", job_dir / "job-latest.json"
	if not admission_path.is_file() or not job_path.is_file():
		return {**row, **note_fields, "status": "pending", "reason": "Ожидаются admission.json и job-latest.json", "frames": []}
	admission, job = read_json(admission_path), read_json(job_path)
	provider_status = job.get("status")
	if provider_status in PENDING_JOB_STATUSES:
		return {**row, **note_fields, "status": "pending", "provider_status": provider_status, "reason": f"Задание выполняется: {provider_status}", "frames": []}
	if provider_status in TERMINAL_JOB_STATUSES:
		response: Any = job.get("last_response")
		detail: Any = job.get("error") or job.get("message") or (response.get("error") if isinstance(response, dict) else None)
		reason = json.dumps(detail, ensure_ascii=False) if isinstance(detail, (dict, list)) else str(detail or provider_status)
		return {**row, **note_fields, "status": provider_status, "provider_status": provider_status, "reason": reason, "frames": []}
	if provider_status != "completed":
		return {**row, **note_fields, "status": "error", "provider_status": provider_status, "reason": f"Неизвестный статус задания: {provider_status!r}", "frames": []}
	if job.get("id") != admission.get("background_job_id"):
		raise ValueError(f"{key}: job.id не совпадает с admission.background_job_id")
	images = job.get("last_response", {}).get("images")
	if not isinstance(images, list) or len(images) != row["expected_frames"]:
		raise ValueError(f"{key}: ожидалось 33 кадра, получено {len(images) if isinstance(images, list) else 'некорректное поле'}")
	input_rel = row.get("input")
	if not isinstance(input_rel, str) or not input_rel.startswith("models/"):
		raise ValueError(f"{key}: input должен быть относительным путём models/...")
	input_path = (ROOT / input_rel).resolve()
	if ROOT.resolve() not in input_path.parents or not input_path.is_file():
		raise ValueError(f"{key}: отсутствует или вне пакета входная модель {input_rel}")
	original = Image.open(input_path).convert("RGBA")
	if original.size != (256, 256):
		raise ValueError(f"{key}: входная модель должна быть 256×256")
	out_dir, frames_dir = ROOT / "pixellab" / key, ROOT / "pixellab" / key / "frames"
	frames_dir.mkdir(parents=True, exist_ok=True)
	frames_meta: list[dict[str, Any]] = []
	images_rgba: list[Image.Image] = []
	for index, item in enumerate(images):
		encoded = item.get("base64") if isinstance(item, dict) else None
		if not isinstance(encoded, str):
			raise ValueError(f"{key}: у кадра {index} отсутствует base64")
		if encoded.startswith("data:"):
			encoded = encoded.split(",", 1)[-1]
		raw = base64.b64decode(encoded, validate=True)
		image, metrics = png_metrics(raw, row, index)
		frame_path = frames_dir / f"frame-{index:02d}.png"
		if frame_path.exists() and frame_path.read_bytes() != raw:
			raise ValueError(f"{key}: существующий кадр отличается от новых исходных байтов: {frame_path}")
		frame_path.write_bytes(raw)
		images_rgba.append(image)
		frames_meta.append({"index": index, "path": frame_path.relative_to(ROOT).as_posix(), **metrics})
	first = images_rgba[0]
	first_alpha, original_alpha = flattened_pixels(first.getchannel("A")), flattened_pixels(original.getchannel("A"))
	alpha_diff = sum(a != b for a, b in zip(first_alpha, original_alpha))
	first_pixels, original_pixels = flattened_pixels(first), flattened_pixels(original)
	visible_diff = sum(
		1 for pixel, original_pixel in zip(first_pixels, original_pixels)
		if (pixel[3] > 0 or original_pixel[3] > 0) and pixel != original_pixel
	)
	durations = [90 if row["kind"] == "idle" else 70 for _ in images_rgba]
	if row["kind"] == "death":
		durations[-1] = 1500
	elif row["kind"] == "ability":
		durations[-1] = 700
	film = Image.new("RGBA", (256 * 5, 256), "#182131")
	selected = [0, len(images_rgba) // 4, len(images_rgba) // 2, 3 * len(images_rgba) // 4, len(images_rgba) - 1]
	for column, frame_index in enumerate(selected):
		film.alpha_composite(images_rgba[frame_index], (column * 256, 0))
	film_path = out_dir / "filmstrip.png"
	film_path.parent.mkdir(parents=True, exist_ok=True)
	film.save(film_path)
	preview_gif = save_preview_gif(out_dir, images_rgba, durations)
	meta = {
		**row, **note_fields, "status": "completed", "provider": "PixelLab", "provider_status": provider_status, "job_id": job["id"],
		"actual_frames": len(frames_meta), "canvas": [256, 256], "anchor": [128, 200],
		"loop": row["kind"] == "idle", "durations_ms": durations,
		"first_frame_alpha_differing_pixels": alpha_diff,
		"first_frame_visible_rgba_differing_pixels": visible_diff,
		"frames": frames_meta, "filmstrip": film_path.relative_to(ROOT).as_posix(),
		"preview_gif": preview_gif, "preview_gif_loop": True,
		"preview_gif_note": "Демонстрационный GIF повторяется; HTML-галерея удерживает последний кадр смерти и способности.",
		"provider_status": "completed",
		"integration": False, "acceptance": "Не оценено; требуется визуальный просмотр и отдельное решение",
	}
	(out_dir / "clip.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
	return meta


def build_gallery(clips: list[dict[str, Any]], expected: int, errors: list[dict[str, str]]) -> None:
	serialized = json.dumps(clips, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
	rows = []
	for class_id in CLASS_IDS:
		for kind in KINDS:
			part = [c for c in clips if c.get("id") == class_id and c.get("kind") == kind]
			rows.append(f'<section><h3>{CLASS_NAMES[class_id]} · {LABELS[kind]}</h3><div class="grid" data-group="{class_id}-{kind}"></div></section>')
	sections = "\n".join(f'<section class="class-section"><h2>{CLASS_NAMES[cid]}</h2>{"".join(s for s in rows if f"{cid}-" in s)}</section>' for cid in CLASS_IDS)
	if not clips:
		sections = '<p class="empty">Список requests.json пока пуст или ещё не создан. Галерея ждёт входные задания.</p>'
	terminal_failures = [c for c in clips if c.get("status") in TERMINAL_JOB_STATUSES]
	if terminal_failures:
		failure_rows = "".join(
			f"<li>{html.escape(str(clip.get('key', '')))} · {html.escape(str(clip.get('provider_status', clip['status'])))}: {html.escape(str(clip.get('reason', '')))}</li>"
			for clip in terminal_failures
		)
		sections += f'<section class="error"><h2>Задания завершились ошибкой</h2><ul>{failure_rows}</ul></section>'
	if errors:
		error_rows = "".join(f"<li>{html.escape(item['key'])}: {html.escape(item['error'])}</li>" for item in errors)
		sections += f'<section class="error"><h2>Ошибки экспорта</h2><ul>{error_rows}</ul></section>'
	counts = {state: sum(c.get("status") == state for c in clips) for state in ("completed", "pending", "failed", "cancelled", "error")}
	status = (
		f"Запросов {len(clips)}/{expected}: готово {counts['completed']}, в работе {counts['pending']}, "
		f"ошибок {counts['failed']}, отменено {counts['cancelled']}, некорректных состояний {counts['error']}; "
		f"полнота: {'да' if len(clips) == expected and counts['completed'] == expected and not errors else 'нет'}."
	)
	(ROOT / "gallery.css").write_text(CSS, encoding="utf-8")
	(ROOT / "gallery.html").write_text(HTML.replace("__SECTIONS__", sections).replace("__DATA__", serialized).replace("__STATUS__", html.escape(status)), encoding="utf-8")


def read_review_notes() -> dict[str, list[str]]:
	path = ROOT / "review-notes.json"
	if not path.is_file():
		return {}
	data = read_json(path)
	if not isinstance(data, dict):
		raise ValueError("review-notes.json должен быть объектом key -> массив строк")
	result: dict[str, list[str]] = {}
	for key, notes in data.items():
		if not isinstance(key, str) or not isinstance(notes, list) or any(not isinstance(note, str) for note in notes):
			raise ValueError("review-notes.json должен содержать только key и массивы текстовых пометок")
		result[key] = [note for note in notes if note.strip()]
	return result


CSS = r'''*{box-sizing:border-box}body{margin:0;background:#101723;color:#e8eef5;font:16px/1.45 system-ui,sans-serif}header{padding:18px 24px;background:#1a2434;position:sticky;top:0;z-index:2}h1{margin:0 0 8px}h2{margin:22px 0 8px;text-transform:capitalize}h3{margin:10px 0}.controls{display:flex;gap:8px;flex-wrap:wrap}button,select{background:#2b3c54;border:1px solid #60718b;border-radius:6px;color:#fff;padding:7px 12px}main{max-width:1500px;margin:auto;padding:16px 24px}.class-section{border-top:1px solid #47566a;padding-top:8px}.grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px}article{min-width:0;background:#1b2739;border:1px solid #34465e;border-radius:9px;padding:11px}.stage{height:250px;display:grid;place-items:center;background:var(--stage,#182131);overflow:hidden}canvas{width:153px;height:153px;image-rendering:pixelated}.large .stage{height:532px;display:block;overflow:auto}.large canvas{display:block;width:512px;height:512px;max-width:none;max-height:none}.scrub{width:100%}.meta,.empty{color:#c0ccda}.review-note{padding:8px;background:#493a25;border-left:4px solid #ffd27d;color:#ffe2ae}.pending{border-color:#ac8745}.error{color:#ff9999}.pending-label{color:#ffd27d}.failed{border-color:#ff786e}.cancelled{border-color:#b6a3df}.state-label{font-weight:600}.failed-label{color:#ff9999}.cancelled-label{color:#d0bbff}footer{padding:18px 24px;color:#c0ccda}@media(max-width:850px){header{position:static}.grid{grid-template-columns:repeat(2,minmax(0,1fr))}}@media(max-width:520px){main{padding:12px}.grid{grid-template-columns:1fr}}'''

HTML = r'''<!doctype html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Анимационные пробы · просмотр</title><link rel="stylesheet" href="gallery.css"></head><body><header><h1>Анимационные пробы PixelLab</h1><div class="controls"><button id="toggle">Пауза</button><button id="replay">Повторить</button><select id="speed"><option value="1">Скорость 1×</option><option value="0.5">0,5×</option><option value="1.5">1,5×</option></select><button id="scale">Увеличить ×2</button><select id="background"><option value="#182131">Тёмный фон</option><option value="#92999f">Серый фон</option><option value="#e4ddc8">Светлый фон</option></select></div></header><main><p id="status">__STATUS__</p><p>Просмотр 0,6×: canvas 153×153, пиксельная интерполяция. Увеличение ×2: 512×512, NEAREST. GIF-файлы повторяются для сравнения; в этой галерее смерть и способность удерживают последний кадр. Просмотр концептов; результаты не внедрены и не приняты.</p>__SECTIONS__</main><footer id="errors"></footer><script>
"use strict";
const CLIPS=__DATA__;let paused=false,speed=1,last=0,players=[];
const esc=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
for(const clip of CLIPS){
	const group=document.querySelector(`[data-group="${clip.id}-${clip.kind}"]`);
	if(!group)continue;
	const card=document.createElement('article');
	for(const state of ['pending','failed','cancelled','error'])card.classList.toggle(state,clip.status===state);
	const title=clip.name_ru||clip.key||'Без названия';
	const stateLabel=clip.status==='failed'?'Ошибка задания':clip.status==='cancelled'?'Задание отменено':clip.status==='error'?'Ошибка данных':'';
	const reviewNotes=Array.isArray(clip.review_notes)?clip.review_notes:[];
	const reviewMarkup=reviewNotes.length?`<p class="review-note"><strong>Пометка:</strong> ${reviewNotes.map(esc).join(' · ')}</p>`:'';
	card.innerHTML=`<h3>${esc(clip.variant||'')} · ${esc(title)}</h3><div class="stage"><canvas width="256" height="256"></canvas></div><input class="scrub" type="range" min="0" max="${Math.max(0,(clip.frames||[]).length-1)}" value="0" aria-label="Кадр"><p class="meta">${clip.status==='completed'?`${clip.actual_frames} кадров · ${clip.loop?'цикл':'удержание последнего кадра'}`:clip.status==='pending'?`<span class="pending-label">Ожидает: ${esc(clip.reason||'задание')}</span>`:`<span class="state-label ${clip.status}-label">${stateLabel} (${esc(clip.provider_status||clip.status)})</span> · ${esc(clip.reason||'Без описания')}`}</p>${reviewMarkup}<p class="meta">${clip.ability_title?esc(clip.ability_title)+' · ':''}</p><p class="meta">Исходник рядом: ${clip.status==='completed'?`<a href="${esc(clip.filmstrip)}">filmstrip.png</a> · <a href="${esc(clip.preview_gif)}">GIF · повторяется</a>`:'ещё не экспортирован'}</p>`;
	group.appendChild(card);
	if(clip.status!=='completed')continue;
	const canvas=card.querySelector('canvas'),slider=card.querySelector('input'),images=[];
	const imageLoads=clip.frames.map(frame=>new Promise(resolve=>{
		const img=new Image();images.push(img);let settled=false;
		const finish=ok=>{if(settled)return;settled=true;resolve(ok)};
		img.onload=()=>finish(true);img.onerror=()=>finish(false);img.src=frame.path;
		if(img.complete)finish(img.naturalWidth>0);
	}));
	const player={clip,canvas,slider,images,index:0,elapsed:0,ready:false};
	Promise.all(imageLoads).then(ok=>{if(!ok.every(Boolean)){card.insertAdjacentHTML('beforeend','<p class="error">Не удалось загрузить кадр</p>');document.querySelector('#errors').textContent+=' Ошибка кадра в '+clip.key;return}player.ready=true;draw(player)});
	slider.oninput=()=>{paused=true;document.querySelector('#toggle').textContent='Играть';player.index=Number(slider.value);player.elapsed=0;draw(player)};
	players.push(player);
}
function draw(p){if(!p.ready)return;const ctx=p.canvas.getContext('2d');ctx.clearRect(0,0,256,256);ctx.drawImage(p.images[p.index],0,0);p.slider.value=p.index}
function tick(now){if(!last)last=now;const delta=Math.min(100,now-last);last=now;if(!paused)for(const p of players){if(!p.ready)continue;p.elapsed+=delta*speed;while(p.elapsed>=(p.clip.durations_ms[p.index]||90)){p.elapsed-=p.clip.durations_ms[p.index]||90;if(p.index<p.images.length-1)p.index++;else if(p.clip.loop)p.index=0;else{p.elapsed=0;break}draw(p)}}requestAnimationFrame(tick)}
document.querySelector('#toggle').onclick=()=>{paused=!paused;document.querySelector('#toggle').textContent=paused?'Играть':'Пауза'};document.querySelector('#replay').onclick=()=>{for(const p of players){p.index=0;p.elapsed=0;draw(p)}paused=false;document.querySelector('#toggle').textContent='Пауза'};document.querySelector('#speed').onchange=e=>speed=Number(e.target.value);document.querySelector('#scale').onclick=e=>{document.body.classList.toggle('large');e.target.textContent=document.body.classList.contains('large')?'Малый размер':'Увеличить ×2'};document.querySelector('#background').onchange=e=>document.documentElement.style.setProperty('--stage',e.target.value);requestAnimationFrame(tick);
</script></body></html>'''


def main() -> int:
	requests_path = ROOT / "requests.json"
	if not requests_path.is_file():
		rows: list[Any] = []
	else:
		loaded = read_json(requests_path)
		if not isinstance(loaded, list):
			raise SystemExit("requests.json должен содержать массив")
		rows = loaded
	results: list[dict[str, Any]] = []
	errors: list[dict[str, str]] = []
	try:
		review_notes = read_review_notes()
	except Exception as exc:
		review_notes = {}
		errors.append({"key": "review-notes.json", "error": f"{type(exc).__name__}: {exc}"})
	seen: set[str] = set()
	for row in rows:
		key = row.get("key") if isinstance(row, dict) else "<invalid-row>"
		try:
			if key in seen:
				raise ValueError(f"Повторный key: {key}")
			if isinstance(key, str):
				seen.add(key)
			clip = process_clip(row, review_notes)
			results.append(clip)
			if clip.get("status") == "error":
				errors.append({"key": str(key), "error": str(clip.get("reason", "Некорректное состояние задания"))})
		except Exception as exc:
			errors.append({"key": str(key), "error": f"{type(exc).__name__}: {exc}"})
			extra = {"review_notes": review_notes[key]} if isinstance(key, str) and key in review_notes else {}
			results.append({**(row if isinstance(row, dict) else {}), **extra, "status": "error", "reason": str(exc), "frames": []})
	manifest = {
		"expected_requests": len(rows), "expected_series_size": 45,
		"request_count": len(rows), "completed": sum(c.get("status") == "completed" for c in results),
		"pending": sum(c.get("status") == "pending" for c in results),
		"failed": sum(c.get("status") == "failed" for c in results),
		"cancelled": sum(c.get("status") == "cancelled" for c in results),
		"error_count": sum(c.get("status") == "error" for c in results),
		"failures": [c for c in results if c.get("status") in TERMINAL_JOB_STATUSES], "errors": errors,
		"complete": len(rows) == 45 and all(c.get("status") == "completed" for c in results) and not errors,
		"integration": False, "acceptance": "Визуальное принятие пользователем не выполнено", "clips": results,
	}
	(ROOT / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
	build_gallery(results, 45, errors)
	print(json.dumps({"requests": len(rows), "completed": manifest["completed"], "pending": manifest["pending"], "failed": manifest["failed"], "cancelled": manifest["cancelled"], "error_count": manifest["error_count"], "errors": errors, "complete": manifest["complete"]}, ensure_ascii=False))
	return 1 if errors else 0


if __name__ == "__main__":
	sys.exit(main())
