"""
Собирает значки циферблата в шрифт: на часах значок рисуется буквой и красится в любой цвет.

Источник:   docs/icons.svg -> tools/icons-source.png (та же лента, 10 пикселей на клетку,
            прозрачный фон; откройте SVG в браузере и сохраните как PNG)
Результат:  resources-360|390|416|454|466/fonts/icons_s|m|l.fnt + .png и fonts.xml

Запуск из корня репозитория:  python tools/make_icons.py
Номер буквы для каждого значка — список ICONS, те же буквы в source/MchiIcon.mc.
"""
import os
from PIL import Image

ICONS = ["heart", "bolt", "week", "fitness", "fatigue", "form", "runner", "stress", "flag", "aerobic", "lactate", "check", "sun", "partly", "cloud", "rain", "snow", "storm", "fog", "steps", "route", "flame"]
SIZES = {"s": 19, "m": 27, "l": 37}   # пикселей на экране 416
SCREENS = (360, 390, 416, 454, 466)

FONTS_XML = """<fonts>
    <!-- Цифры времени: Saira Black Italic, в Always On более тонкий SemiBold Italic. Пересобрать: tools/make_font.py -->
    <font id="TimeFont" filename="time.fnt" antialias="true" filter="0123456789"/>
    <font id="AodFont" filename="aod.fnt" antialias="true" filter="0123456789:"/>
    <!-- Значки трёх размеров, буквы A–V. Пересобрать: tools/make_icons.py -->
    <font id="IconsS" filename="icons_s.fnt" antialias="true"/>
    <font id="IconsM" filename="icons_m.fnt" antialias="true"/>
    <font id="IconsL" filename="icons_l.fnt" antialias="true"/>
</fonts>
"""


def main() -> None:
    strip = Image.open("tools/icons-source.png").convert("RGBA").getchannel("A")
    cell = strip.height
    assert strip.width == cell * len(ICONS), "в ленте другое число значков"
    for screen in SCREENS:
        os.makedirs(f"resources-{screen}/fonts", exist_ok=True)
        fonts_xml = f"resources-{screen}/fonts/fonts.xml"
        if not os.path.isfile(fonts_xml):
            with open(fonts_xml, "w", encoding="utf-8", newline="\n") as f:
                f.write(FONTS_XML)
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
    print(len(ICONS), "icons x", len(SCREENS), "screens")


if __name__ == "__main__":
    main()
