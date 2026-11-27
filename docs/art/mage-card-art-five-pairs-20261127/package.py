"""Собирает сравнительную галерею из неизменённых исходников провайдеров."""
from pathlib import Path
import hashlib
import html
import json
from PIL import Image, ImageDraw, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parent
BRIEF = json.loads((ROOT / 'briefs.json').read_text('utf-8'))
PROVIDERS = [('imagegen', 'ImageGen'), ('pixellab', 'PixelLab')]
SPELLS = [('shield', 'Магический щит'), ('undead', 'Поднятие нежити'),
          ('freeze', 'Заморозка'), ('heal', 'Исцеление')]
FONT = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 21)
SMALL = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 17)
TITLE = ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', 30)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    previews = ROOT / 'previews'
    previews.mkdir(exist_ok=True)
    entries, sections, blocked = [], [], []
    for spell, spell_title in SPELLS:
        variants = [v for v in BRIEF['variants'] if v['spell'] == spell]
        sheet = Image.new('RGB', (1740, 830), '#181c25')
        draw = ImageDraw.Draw(sheet)
        draw.text((24, 14), spell_title, font=TITLE, fill='#f3deae')
        draw.text((24, 57), 'Верх: ImageGen    /    Низ: PixelLab    •    пять одинаковых заданий', font=FONT, fill='#c3cbd8')
        cards = []
        for column, variant in enumerate(variants):
            figures = []
            for row, (provider, label) in enumerate(PROVIDERS):
                image_path = ROOT / provider / (variant['id'] + '.png')
                relative = image_path.relative_to(ROOT).as_posix()
                if provider == 'pixellab':
                    raw_path = ROOT / provider / variant['id'] / 'image.png'
                    if raw_path.exists():
                        if not image_path.exists():
                            image_path.write_bytes(raw_path.read_bytes())
                        assert sha(image_path) == sha(raw_path), relative + ': differs from provider original'
                    else:
                        assert not image_path.exists(), relative + ': missing provider original'
                x, y = 20 + column * 344, 105 + row * 360
                draw.text((x, y), label + ' · ' + variant['id'], font=FONT, fill='#ffffff')
                draw.text((x, y + 26), variant['title'].split(' — ', 1)[1], font=SMALL, fill='#c3cbd8')
                if image_path.exists():
                    with Image.open(image_path) as original:
                        original.load()
                        rgba = original.convert('RGBA')
                        assert rgba.getextrema()[3] == (255, 255), relative + ': expected opaque'
                        ratio = original.width / original.height
                        assert 1.9 <= ratio <= 2.1, relative + ': unexpected aspect ratio'
                        entries.append({'provider': provider, 'id': variant['id'], 'file': relative,
                                        'size': list(original.size), 'sha256': sha(image_path), 'opaque': True})
                        # Только масштаб для просмотра; исходники не пересохраняются.
                        sheet.paste(ImageOps.contain(original.convert('RGB'), (324, 162), Image.Resampling.LANCZOS), (x, y + 54))
                        thumb = ImageOps.contain(original.convert('RGB'), (226, 104), Image.Resampling.LANCZOS)
                        sheet.paste(thumb, (x, y + 223))
                        draw.text((x + 215, y + 247), '226×104', font=SMALL, fill='#9ca7bc')
                    figures.append(f'<figure><figcaption>{label} · {variant["id"]}</figcaption><a href="{relative}"><img class="large" src="{relative}" alt="{html.escape(variant["title"])} — {label}" loading="lazy"></a><div class="sizes"><img src="{relative}" width="226" height="104" alt="226×104"><img src="{relative}" width="112" height="52" alt="112×52"></div><small>226×104 / 112×52 — проверка читаемости</small></figure>')
                else:
                    error_path = ROOT / provider / variant['id'] / 'error.json'
                    error = json.loads(error_path.read_text('utf-8')) if error_path.exists() else {}
                    unavailable = error.get('http_status') == 402
                    message = 'Нет баланса PixelLab' if unavailable else 'Ожидается результат'
                    if unavailable:
                        blocked.append({'provider': provider, 'id': variant['id'], 'reason': 'HTTP 402: Insufficient resources. Remaining: 0'})
                    draw.text((x, y + 95), message, font=FONT, fill='#9ca7bc')
                    figures.append(f'<figure><figcaption>{label} · {variant["id"]}</figcaption><p>{message}</p><small>Задание сохранено; готового рисунка здесь нет.</small></figure>')
            cards.append(f'<article><h3>{html.escape(variant["title"])} <span>{variant["id"]}</span></h3><div class="pair">{"".join(figures)}</div></article>')
        sheet.save(previews / (spell + '.jpg'), quality=94)
        sections.append(f'<section id="{spell}"><h2>{spell_title}</h2><a href="previews/{spell}.jpg">Лист всех десяти вариантов</a>{"".join(cards)}</section>')
    assert len({e['sha256'] for e in entries}) == len(entries), 'Duplicate source images'
    manifest = json.loads((ROOT / 'imagegen-manifest.json').read_text('utf-8'))
    for item in manifest:
        assert sha(Path(item['source'])) == sha(ROOT / 'imagegen' / (item['id'] + '.png'))
    validation = {'expected': 40, 'actual': len(entries), 'complete': len(entries) == 40,
                  'unique_sources': True, 'imagegen_byte_exact_copy': True,
                  'pixellab_byte_exact_copy': True, 'images': entries, 'blocked': blocked,
                  'runtime_integration': False, 'user_art_acceptance': 'pending'}
    (ROOT / 'validation.json').write_text(json.dumps(validation, ensure_ascii=False, indent=2) + '\n', 'utf-8')
    page = '''<!doctype html><html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Карты мага — 40 иллюстраций</title><style>
    *{box-sizing:border-box}body{margin:0;background:#181c25;color:#d7deea;font:16px/1.55 system-ui,sans-serif}header,main{max-width:1260px;margin:auto;padding:24px}header{padding-bottom:4px}h1,h2,h3{color:#f3deae}h1{margin-bottom:6px}h2{margin:45px 0 8px}h3{margin:0 0 14px;font-size:21px}h3 span{float:right;color:#8f9cb4}a{color:#9dcafc}nav{display:flex;flex-wrap:wrap;gap:14px;margin:24px 0}nav a{padding:8px 14px;border:1px solid #56647b;border-radius:8px;text-decoration:none}article{margin:20px 0 28px;padding:20px;background:#242b38;border:1px solid #3f4a60;border-radius:12px}.pair{display:grid;grid-template-columns:1fr 1fr;gap:24px}figure{margin:0;min-width:0}figcaption{font-weight:bold;margin:0 0 8px}img.large{display:block;width:100%;aspect-ratio:2;object-fit:contain;background:#12161f}.sizes{display:flex;align-items:end;gap:12px;margin-top:15px;overflow:auto}.sizes img{object-fit:contain;background:#12161f;flex-shrink:0}small{color:#9aa7bd}footer{padding:28px 0;color:#9aa7bd}@media(max-width:700px){.pair{grid-template-columns:1fr}header,main{padding:16px}article{padding:14px}h1{font-size:27px}}
    </style><header><h1>Карты мага — 40 иллюстраций</h1><p>По пять вариантов каждого заклинания от ImageGen и PixelLab. Одинаковые задания, отдельные исходные PNG. Клик по рисунку открывает оригинал.</p><p>Это концепты для выбора. В игру не внедрены. Уменьшенные изображения показаны без рамки карты; содержимое исходников не ретушировалось.</p><nav>'''
    page += ''.join(f'<a href="#{key}">{title}</a>' for key, title in SPELLS)
    page += '</nav></header><main>' + ''.join(sections) + '<footer>Задания: <a href="briefs.json">briefs.json</a> · <a href="README.md">Описание пакета</a> · <a href="validation.json">Проверка файлов</a></footer></main></html>'
    page = page.replace('Карты мага — 40 иллюстраций', f'Карты мага — {len(entries)} из 40 иллюстраций')
    if blocked:
        page = page.replace('<nav>', '<p><strong>PixelLab H05 не выполнен: закончился баланс генераций (HTTP 402, Remaining: 0). Остальные39 рисунков готовы.</strong></p><nav>')
    (ROOT / 'index.html').write_text(page, 'utf-8')
    print(json.dumps({'images': len(entries), 'complete': len(entries) == 40, 'sheets': 4}))


if __name__ == '__main__':
    main()
