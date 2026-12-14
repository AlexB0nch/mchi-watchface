"""
Готовит картинки для циферблата из исходного логотипа МЧИ (tools/logo-source.png):
  resources/drawables/mchi_logo.png      — логотип для циферблата (ширина 56 px)
  resources/drawables/launcher_icon.png  — иконка в списке циферблатов (70x70)

Запуск из корня репозитория:  python tools/make_images.py
"""
from PIL import Image, ImageDraw

SRC = "tools/logo-source.png"
INK = (12, 10, 34, 255)      # #0C0A22 — фон mchi.site
LIME = (198, 243, 43, 255)   # #C6F32B — акцент mchi.site


def trimmed(img: Image.Image) -> Image.Image:
    return img.crop(img.getbbox())


def main() -> None:
    logo = trimmed(Image.open(SRC).convert("RGBA"))

    w = 56
    h = round(logo.height * w / logo.width)
    logo.resize((w, h), Image.LANCZOS).save("resources/drawables/mchi_logo.png")

    icon = Image.new("RGBA", (70, 70), (0, 0, 0, 0))
    d = ImageDraw.Draw(icon)
    d.ellipse((0, 0, 69, 69), fill=INK, outline=LIME, width=2)
    lw = 50
    lh = round(logo.height * lw / logo.width)
    small = logo.resize((lw, lh), Image.LANCZOS)
    icon.alpha_composite(small, ((70 - lw) // 2, (70 - lh) // 2 + 2))
    icon.save("resources/drawables/launcher_icon.png")
    print("ok:", (w, h), "logo;", "70x70 launcher icon")


if __name__ == "__main__":
    main()
