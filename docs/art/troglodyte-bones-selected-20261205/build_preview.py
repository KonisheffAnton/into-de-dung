"""Собирает статичное сравнение выбранных костяных вариантов."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


PACKAGE = Path(__file__).resolve().parent
SOURCES = PACKAGE / "sources"
RESULTS = PACKAGE / "equipped"
PREVIEW = PACKAGE / "preview"
SCALE = 2
BACKGROUND = (30, 36, 45, 255)
PANEL = (38, 46, 57, 255)
TEXT = (239, 233, 220, 255)
MUTED = (180, 190, 202, 255)
CELL = (24, 29, 37, 255)


def font(size: int, bold: bool = False) -> ImageFont.ImageFont:
    candidates = (
        ["C:/Windows/Fonts/arialbd.ttf", "C:/Windows/Fonts/segoeuib.ttf"]
        if bold
        else ["C:/Windows/Fonts/arial.ttf", "C:/Windows/Fonts/segoeui.ttf"]
    )
    for candidate in candidates:
        path = Path(candidate)
        if path.is_file():
            return ImageFont.truetype(str(path), size)
    return ImageFont.load_default()


def required_inputs() -> dict[str, Path]:
    paths = {
        "A1": RESULTS / "A1.png",
        "B3": RESULTS / "B3.png",
        "C1": RESULTS / "C1.png",
        "B2": SOURCES / "B2.png",
    }
    missing = [str(path) for path in paths.values() if not path.is_file()]
    if missing:
        raise FileNotFoundError("Сборка остановлена: отсутствуют PNG:\n- " + "\n- ".join(missing))
    for key, path in paths.items():
        with Image.open(path) as image:
            if image.size != (256, 256):
                raise ValueError(f"Ожидался холст 256x256 для {key}: {path} ({image.size})")
    return paths


def text_center(draw: ImageDraw.ImageDraw, text: str, center_x: int, y: int,
                typeface: ImageFont.ImageFont, color: tuple[int, int, int, int]) -> None:
    box = draw.textbbox((0, 0), text, font=typeface)
    draw.text((center_x - (box[2] - box[0]) // 2, y), text, font=typeface, fill=color)


def draw_pixel_image(canvas: Image.Image, path: Path, x: int, y: int, scale: int) -> None:
    with Image.open(path) as opened:
        image = opened.convert("RGBA")
    image = image.resize((image.width * scale, image.height * scale), Image.Resampling.NEAREST)
    canvas.alpha_composite(image, (x, y))


def build_overview(paths: dict[str, Path]) -> None:
    cell_width, gap, margin, image_scale = 544, 22, 24, SCALE
    width, height = margin * 2 + cell_width * 3 + gap * 2, 710
    canvas = Image.new("RGBA", (width, height), BACKGROUND)
    draw = ImageDraw.Draw(canvas)
    draw.text((margin, 24), "Костяные комплекты", font=font(32, True), fill=TEXT)
    draw.text((margin, 70), "Руки, позы и доспехи сохранены", font=font(18), fill=MUTED)
    labels = ["A1 · обмотки на кости", "B3 · прежняя броня, кость с ремешками",
              "C1 · прежние броня и шлем, кость с ремешками"]
    keys = ["A1", "B3", "C1"]
    image_size = 256 * image_scale
    for index, (key, label) in enumerate(zip(keys, labels, strict=True)):
        x = margin + index * (cell_width + gap)
        draw.rounded_rectangle((x, 112, x + cell_width, 680), radius=12, fill=PANEL)
        text_center(draw, label, x + cell_width // 2, 130, font(17, True), TEXT)
        image_x = x + (cell_width - image_size) // 2
        image_y = 174
        draw.rounded_rectangle((image_x - 8, image_y - 8, image_x + image_size + 8, image_y + image_size + 8),
                               radius=7, fill=CELL)
        draw_pixel_image(canvas, paths[key], image_x, image_y, image_scale)
    canvas.convert("RGB").save(PREVIEW / "overview.png")


def draw_crop(canvas: Image.Image, path: Path, box: tuple[int, int, int, int],
              x: int, y: int, scale: int) -> tuple[int, int]:
    with Image.open(path) as opened:
        crop = opened.convert("RGBA").crop(box)
    crop = crop.resize((crop.width * scale, crop.height * scale), Image.Resampling.NEAREST)
    canvas.alpha_composite(crop, (x, y))
    return crop.size


def build_before_after(paths: dict[str, Path]) -> None:
    width, height = 1180, 1600
    canvas = Image.new("RGBA", (width, height), BACKGROUND)
    draw = ImageDraw.Draw(canvas)
    draw.text((36, 26), "До / после и форма костяного оружия", font=font(30, True), fill=TEXT)
    draw.text((36, 68), "Полные исходные холсты сохранены в одинаковом масштабе.",
              font=font(17), fill=MUTED)
    columns = [90, 462, 834]
    rows = [
        ("A1 · обмотки на кости", "A1"),
        ("B3 · вид оружия слева", "B3", "bone_left"),
        ("C1 · вид оружия справа", "C1", "bone_right"),
    ]
    full_scale = 1
    row_y = [150, 630, 1110]
    for row_index, row in enumerate(rows):
        caption, variant = row[0], row[1]
        y = row_y[row_index]
        draw.rounded_rectangle((28, y, width - 28, y + 450), radius=10, fill=PANEL)
        draw.text((48, y + 6), caption, font=font(16, True), fill=MUTED)
        row_paths = [SOURCES / f"{variant}.png", paths[variant], paths["B2"]]
        after_label = "Обмотки · A1" if variant == "A1" else f"Доработка · {variant}"
        labels = [f"До · {variant}", after_label, "Образец · B2"]
        for x, image_path, label in zip(columns, row_paths, labels, strict=True):
            text_center(draw, label, x + 128, y + 26, font(16, True), TEXT)
            draw_pixel_image(canvas, image_path, x, y + 54, full_scale)
    canvas.convert("RGB").save(PREVIEW / "before-after.png")


def build_bone_details(paths: dict[str, Path]) -> None:
    width, height = 1180, 1430
    canvas = Image.new("RGBA", (width, height), BACKGROUND)
    draw = ImageDraw.Draw(canvas)
    draw.text((36, 24), "Форма костяного оружия", font=font(30, True), fill=TEXT)
    draw.text((36, 68), "Локальные области общего холста · ×2 nearest", font=font(17), fill=MUTED)
    columns = [90, 462, 834]
    rows = [
        ("A1 · кость с обмотками", [SOURCES / "A1.png", paths["A1"], paths["B2"]],
         [(104, 128, 238, 204), (104, 128, 238, 204), (160, 40, 248, 200)],
         ["До · A1", "Обмотки · A1", "Образец · B2"]),
        ("B3 · оружие слева", [SOURCES / "B3.png", paths["B3"], paths["B2"]],
         [(8, 38, 98, 204), (8, 38, 98, 204), (160, 40, 248, 200)],
         ["До · B3", "Доработка · B3", "Образец · B2"]),
        ("C1 · оружие справа", [SOURCES / "C1.png", paths["C1"], paths["B2"]],
         [(144, 36, 250, 208), (144, 36, 250, 208), (160, 40, 248, 200)],
         ["До · C1", "Доработка · C1", "Образец · B2"]),
    ]
    for row_index, (title, images, boxes, labels) in enumerate(rows):
        y = 124 + row_index * 430
        draw.rounded_rectangle((28, y, width - 28, y + 420), radius=10, fill=PANEL)
        draw.text((48, y + 12), title, font=font(17, True), fill=MUTED)
        for x, path, box, label in zip(columns, images, boxes, labels, strict=True):
            text_center(draw, label, x + 128, y + 42, font(16, True), TEXT)
            draw_crop(canvas, path, box, x, y + 72, 2)
    canvas.convert("RGB").save(PREVIEW / "bone-details.png")


def build_index() -> None:
    (PREVIEW / "index.html").write_text(
        """<!doctype html>
<html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Костяные варианты троглодита</title><style>
*{box-sizing:border-box}body{margin:0;background:#1e242d;color:#efe9dc;font:16px Arial,sans-serif}
main{max-width:1600px;margin:auto;padding:24px}h1{font-size:28px}p{color:#b4beca}
img{display:block;width:100%;height:auto;margin:18px 0 34px;border:1px solid #394453;image-rendering:pixelated}
</style></head><body><main><h1>Выбранные костяные варианты</h1>
<p>Статичный просмотр без сервера. Изображения открываются целиком при нажатии.</p>
<h2>Обзор A1, B3 и C1</h2><a href="overview.png"><img src="overview.png" alt="Обзор трёх выбранных вариантов"></a>
<h2>Сравнение до и после</h2><a href="before-after.png"><img src="before-after.png" alt="Исходные варианты, выбранные варианты и фрагменты оружия"></a>
<h2>Форма оружия крупно</h2><a href="bone-details.png"><img src="bone-details.png" alt="Фрагменты оружия A1, B3 и C1 с образцом B2"></a>
</main></body></html>""",
        encoding="utf-8",
    )


def main() -> None:
    paths = required_inputs()
    PREVIEW.mkdir(parents=True, exist_ok=True)
    build_overview(paths)
    build_before_after(paths)
    build_bone_details(paths)
    build_index()
    print(PREVIEW)


if __name__ == "__main__":
    main()
