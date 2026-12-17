"""
Генератор bitmap-шрифта (формат AngelCode BMFont, .fnt + .png) для Connect IQ.

Garmin не умеет TTF на часах, поэтому цифры времени рендерятся заранее
в картинку-атлас. Скрипт берёт любой TTF и делает шрифт нужной высоты.

Пример:
    python tools/make_font.py fonts/Saira-BlackItalic.ttf 83 resources-360/fonts/time
    python tools/make_font.py fonts/Saira-BlackItalic.ttf 90 resources-390/fonts/time
    python tools/make_font.py fonts/Saira-BlackItalic.ttf 96 resources-416/fonts/time
    python tools/make_font.py fonts/Saira-BlackItalic.ttf 105 resources-454/fonts/time
    python tools/make_font.py fonts/Saira-BlackItalic.ttf 108 resources-466/fonts/time

Аргументы: путь к TTF, высота цифр в пикселях, путь вывода без расширения.
Опционально --chars "0123456789" и --spacing 4.
"""
import argparse
import os

from PIL import Image, ImageDraw, ImageFont


def find_size(ttf: str, digit_height: int) -> int:
    """Подбирает кегль так, чтобы высота цифры '0' была digit_height пикселей."""
    def height(size: int) -> int:
        box = ImageFont.truetype(ttf, size).getbbox("0", anchor="ls")
        return box[3] - box[1]

    return min(range(4, digit_height * 3),
               key=lambda s: abs(height(s) - digit_height))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("ttf")
    ap.add_argument("digit_height", type=int)
    ap.add_argument("out")
    ap.add_argument("--chars", default="0123456789")
    ap.add_argument("--spacing", type=int, default=0,
                    help="доп. расстояние между символами, px")
    args = ap.parse_args()

    size = find_size(args.ttf, args.digit_height)
    font = ImageFont.truetype(args.ttf, size)

    # Габариты каждого символа относительно базовой линии.
    boxes = {ch: font.getbbox(ch, anchor="ls") for ch in args.chars}
    top = min(b[1] for b in boxes.values())
    bottom = max(b[3] for b in boxes.values())
    line_h = bottom - top
    base = -top  # расстояние от верха строки до базовой линии

    pad = 2
    x = pad
    atlas_w = sum((b[2] - b[0]) + pad for b in boxes.values()) + pad
    atlas_h = line_h + pad * 2
    mask = Image.new("L", (atlas_w, atlas_h), 0)
    draw = ImageDraw.Draw(mask)

    lines = []
    for ch, (l, t, r, b) in boxes.items():
        w, h = r - l, b - t
        y = pad + (t - top)
        draw.text((x - l, pad - top), ch, font=font, fill=255, anchor="ls")
        # Родные отступы шрифта: у курсива соседние цифры частично заходят друг под друга.
        advance = round(font.getlength(ch)) + args.spacing
        lines.append(
            f"char id={ord(ch)} x={x} y={y} width={w} height={h} "
            f"xoffset={l} yoffset={t - top} xadvance={advance} page=0 chnl=15"
        )
        x += w + pad

    # Белые цифры на чёрном фоне без прозрачности: сглаживание Garmin берёт из яркости,
    # а прозрачность превращает в чёрно-белую маску с зубчатыми краями.
    atlas = mask.convert("RGB")
    png_name = os.path.basename(args.out) + ".png"
    os.makedirs(os.path.dirname(args.out) or ".", exist_ok=True)
    atlas.save(args.out + ".png")

    with open(args.out + ".fnt", "w", encoding="ascii", newline="\n") as f:
        f.write(
            f'info face="{os.path.splitext(os.path.basename(args.ttf))[0]}" '
            f'size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 '
            f"smooth=1 aa=1 padding=0,0,0,0 spacing={pad},{pad}\n"
        )
        f.write(
            f"common lineHeight={line_h} base={base} scaleW={atlas_w} "
            f"scaleH={atlas_h} pages=1 packed=0\n"
        )
        f.write(f'page id=0 file="{png_name}"\n')
        f.write(f"chars count={len(lines)}\n")
        f.write("\n".join(lines) + "\n")

    print(f"{args.out}: size={size}px, digits {line_h}px, atlas {atlas_w}x{atlas_h}")


if __name__ == "__main__":
    main()
