"""
Готовит картинки для циферблата.

Источники:
  tools/heroes/*.png   герои: крупные картинки с прозрачным фоном

Результат:
  resources-360|390|416|454|466/drawables/<герой>.png   герой на дороге недели
  resources/drawables/launcher_icon.png                 иконка в списке циферблатов (60x60)

Запуск из корня репозитория:  python tools/make_images.py
Свой герой: положите PNG с прозрачным фоном в tools/heroes, добавьте имя в HEROES,
в tools/make_settings.py (HERO) и в MchiFaceView.mc (loadHero).
"""
import os
from PIL import Image, ImageDraw

INK = (12, 10, 34, 255)      # #0C0A22 — фон mchi.site
LIME = (198, 243, 43, 255)   # #C6F32B — акцент mchi.site

# Длинная сторона на экране 416 пикселей
HEROES = {"donkey": 74, "turtle": 74, "sloth": 74, "hedgehog": 74, "snail": 68, "elephant": 74}
SCREENS = (360, 390, 416, 454, 466)


def load(name: str) -> Image.Image:
    img = Image.open(f"tools/heroes/{name}.png").convert("RGBA")
    return img.crop(img.getbbox())


def fit(img: Image.Image, side: float) -> Image.Image:
    k = side / max(img.size)
    return img.resize((round(img.width * k), round(img.height * k)), Image.LANCZOS)


def main() -> None:
    for screen in SCREENS:
        os.makedirs(f"resources-{screen}/drawables", exist_ok=True)
    for name, side in HEROES.items():
        src = load(name)
        for screen in SCREENS:
            fit(src, side * screen / 416).save(f"resources-{screen}/drawables/{name}.png")
    lines = "\n".join(f'    <bitmap id="Hero{n.capitalize()}" filename="{n}.png" packingFormat="png"/>' for n in HEROES)
    for screen in SCREENS:
        with open(f"resources-{screen}/drawables/drawables.xml", "w", encoding="utf-8", newline="\n") as f:
            f.write("<drawables>\n    <!-- Герои на дороге недели. packingFormat=\"png\" нужен: картинку с палитрой"
                    " Garmin не умеет поворачивать и масштабировать -->\n" + lines + "\n</drawables>\n")

    icon = Image.new("RGBA", (60, 60), (0, 0, 0, 0))
    ImageDraw.Draw(icon).ellipse((0, 0, 59, 59), fill=INK, outline=LIME, width=2)
    small = fit(load("donkey"), 47)
    icon.alpha_composite(small, ((60 - small.width) // 2, (60 - small.height) // 2))
    icon.save("resources/drawables/launcher_icon.png")
    print(len(HEROES), "heroes x", len(SCREENS), "screens")


if __name__ == "__main__":
    main()
