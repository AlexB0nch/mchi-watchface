"""
Собирает editor/editor.html — редактор раскладки, который открывается двойным щелчком.

Шаблон лежит в tools/editor.src.html. Скрипт встраивает в него шрифты и слоника,
чтобы страница работала без интернета и без установки шрифтов.

Запуск из корня репозитория:  python tools/make_editor.py
Нужен пакет fonttools:        pip install fonttools
"""
import base64
import io
import json
import re

from fontTools import subset
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

LATIN = list(range(0x20, 0x7F))
CYRILLIC = list(range(0x400, 0x460))
SIGNS = [0xAB, 0xB0, 0xB7, 0xBB, 0xD7, 0x2013, 0x2014, 0x2026, 0x2116, 0x2192]


def woff(path: str, chars: list) -> str:
    font = TTFont(path)
    options = subset.Options()
    options.layout_features = ["kern"]
    cut = subset.Subsetter(options)
    cut.populate(unicodes=chars)
    cut.subset(font)
    font.flavor = "woff"
    out = io.BytesIO()
    font.save(out)
    return base64.b64encode(out.getvalue()).decode()


def digits(path: str) -> str:
    """Контуры цифр: {"0": [ширина, путь]}, кегль 1000, ось Y вниз."""
    font = TTFont(path)
    glyphs, cmap, k = font.getGlyphSet(), font.getBestCmap(), 1000 / font["head"].unitsPerEm
    out = {}
    for char in "0123456789":
        glyph = glyphs[cmap[ord(char)]]
        pen = SVGPathPen(glyphs, ntos=lambda v: f"{v:.1f}".rstrip("0").rstrip("."))
        glyph.draw(TransformPen(pen, (k, 0, 0, -k, 0, 0)))
        out[char] = [round(glyph.width * k, 1), pen.getCommands()]
    return json.dumps(out)


def elephant() -> str:
    """Содержимое docs/elephant.svg одной строкой. @U@ — место для приставки к id."""
    with open("docs/elephant.svg", encoding="utf8") as f:
        svg = f.read()
    svg = re.sub(r"<!--.*?-->", "", svg, flags=re.S)
    svg = re.sub(r"^.*?<svg[^>]*>|</svg>.*$", "", svg, flags=re.S)
    svg = re.sub(r"\n\s*", "", svg)
    return svg.replace('id="body"', 'id="@U@skin"').replace("url(#body)", "url(#@U@skin)")


def main() -> None:
    with open("tools/editor.src.html", encoding="utf8") as f:
        page = f.read()
    page = page.replace("@@ROBOTO@@", woff("fonts/RobotoCondensed-Bold.ttf", LATIN + CYRILLIC + SIGNS))
    page = page.replace("@@SAIRA@@", woff("fonts/Saira-BlackItalic.ttf", LATIN))
    page = page.replace("@@DIGITS@@", digits("fonts/Saira-BlackItalic.ttf"))
    page = page.replace("@@ELEPHANT@@", elephant())
    with open("editor/editor.html", "w", encoding="utf8", newline="\n") as f:
        f.write(page)
    print(f"editor/editor.html: {len(page) // 1024} KB")


if __name__ == "__main__":
    main()
