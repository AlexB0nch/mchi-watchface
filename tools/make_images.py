"""
Готовит картинки для циферблата.

Источники:
  tools/elephant-source.png  слоник, растровая копия docs/elephant.svg

Результат:
  resources/drawables/launcher_icon.png         иконка в списке циферблатов (60x60)
  resources-390|416|454/drawables/elephant.png  слоник на дороге недели

Запуск из корня репозитория:  python tools/make_images.py
Чтобы перерисовать слоника: поменяйте docs/elephant.svg, откройте его в браузере,
сохраните как PNG с прозрачным фоном в tools/elephant-source.png.
"""
from PIL import Image, ImageDraw

INK = (12, 10, 34, 255)      # #0C0A22 — фон mchi.site
LIME = (198, 243, 43, 255)   # #C6F32B — акцент mchi.site

# Ширина слоника под размер экрана
ELEPHANT_WIDTH = {"390": 79, "416": 84, "454": 92}


def load(path: str) -> Image.Image:
    img = Image.open(path).convert("RGBA")
    return img.crop(img.getbbox())


def fit_width(img: Image.Image, w: int) -> Image.Image:
    return img.resize((w, round(img.height * w / img.width)), Image.LANCZOS)


def main() -> None:
    elephant = load("tools/elephant-source.png")
    for size, w in ELEPHANT_WIDTH.items():
        fit_width(elephant, w).save(f"resources-{size}/drawables/elephant.png")

    icon = Image.new("RGBA", (60, 60), (0, 0, 0, 0))
    d = ImageDraw.Draw(icon)
    d.ellipse((0, 0, 59, 59), fill=INK, outline=LIME, width=2)
    small = fit_width(elephant, 46)
    icon.alpha_composite(small, ((60 - small.width) // 2, (60 - small.height) // 2 + 1))
    icon.save("resources/drawables/launcher_icon.png")
    print("ok")


if __name__ == "__main__":
    main()
