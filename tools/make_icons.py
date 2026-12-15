"""
Собирает значки циферблата в шрифт: на часах значок рисуется буквой и красится в любой цвет.

Источник:   docs/icons.svg -> tools/icons-source.png (та же лента, 10 пикселей на клетку,
            прозрачный фон; откройте SVG в браузере и сохраните как PNG)
Результат:  resources-390|416|454/fonts/icons_s|m|l.fnt + .png

Запуск из корня репозитория:  python tools/make_icons.py
Номер буквы для каждого значка — список ICONS, те же буквы в source/MchiIcon.mc.
"""
from PIL import Image

ICONS = ["heart", "bolt", "week", "fitness", "fatigue", "form", "runner", "stress", "flag", "aerobic", "lactate", "check", "sun", "partly", "cloud", "rain", "snow", "storm", "fog", "steps", "route", "flame"]
SIZES = {"s": 19, "m": 27, "l": 37}   # пикселей на экране 416


def main() -> None:
    strip = Image.open("tools/icons-source.png").convert("RGBA").getchannel("A")
    cell = strip.height
    assert strip.width == cell * len(ICONS), "в ленте другое число значков"
    for screen in (390, 416, 454):
        for name, base in SIZES.items():
            px = round(base * screen / 416)
            step = px + 2
            atlas = Image.new("L", (step * len(ICONS) + 2, px + 4), 0)
            chars = []
            for i in range(len(ICONS)):
                icon = strip.crop((i * cell, 0, (i + 1) * cell, cell)).resize((px, px), Image.LANCZOS)
                x = 2 + i * step
                atlas.paste(icon, (x, 2))
                chars.append(f"char id={65 + i} x={x} y=2 width={px} height={px} "
                             f"xoffset=0 yoffset=0 xadvance={px} page=0 chnl=15")
            out = f"resources-{screen}/fonts/icons_{name}"
            # Белое на чёрном без прозрачности: так Garmin сохраняет сглаживание.
            atlas.convert("RGB").save(out + ".png")
            with open(out + ".fnt", "w", encoding="ascii", newline="\n") as f:
                f.write(f'info face="icons" size={px} bold=0 italic=0 charset="" unicode=1 stretchH=100 '
                        "smooth=1 aa=1 padding=0,0,0,0 spacing=2,2\n"
                        f"common lineHeight={px} base={px} scaleW={atlas.width} scaleH={atlas.height} pages=1 packed=0\n"
                        f'page id=0 file="icons_{name}.png"\n'
                        f"chars count={len(chars)}\n" + "\n".join(chars) + "\n")
    print(len(ICONS), "icons")


if __name__ == "__main__":
    main()
