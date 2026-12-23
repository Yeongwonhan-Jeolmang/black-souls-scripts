"""Draws the screens saved by preview.rb. See there.

Windows are drawn as plain boxes, and item icons are left out. Map pictures
appear if maps.json is there (export_maps.rb).
"""

import glob, json, os, sys
from PIL import Image, ImageDraw, ImageFont
from paths import DEV, GAME, GEN

OUT = os.path.join(DEV, "work", "preview")
FONTS = [
    f
    for f in glob.glob(os.path.join(GAME, "Fonts", "*.*"))
    if "lolita" in os.path.basename(f).lower()
]
if not FONTS:
    sys.exit(f"The game's Lolita font isn't in {os.path.join(GAME, 'Fonts')}.")
if not glob.glob(os.path.join(OUT, "*.json")):
    sys.exit("Nothing to draw: run preview.rb first.")
_fonts = {}


def font(size):
    if size not in _fonts:
        _fonts[size] = ImageFont.truetype(
            FONTS[0], size, layout_engine=ImageFont.Layout.BASIC
        )
    return _fonts[size]


def draw(im, ops):
    pen = ImageDraw.Draw(im)
    for o in ops:
        if o[0] in ("fill", "grad"):
            x, y, w, h = [int(v) for v in o[1:5]]
            colour = tuple(int(v) for v in o[5])
            if w > 0 and h > 0:  # replaces what's there, as the engine does
                im.paste(
                    colour if len(colour) == 4 else colour + (255,),
                    (x, y, x + w, y + h),
                )
        elif o[0] == "text":
            _, x, y, w, h, text, align, size, colour, outline = o[:10]
            f = font(int(size))
            x += {0: 0, 1: (w - f.getlength(text)) / 2, 2: w - f.getlength(text)}[align]
            pen.text(
                (x, y + h / 2),
                text,
                font=f,
                fill=tuple(int(v) for v in colour[:3]) + (255,),
                anchor="lm",
                stroke_width=1 if outline else 0,
                stroke_fill=(0, 0, 0, 255),
            )


def background(area):
    if not area or not os.path.exists(os.path.join(GEN, "maps.json")):
        return None
    from render_maps import maps, render

    m, x, y, w, h, left, top, across, down = area
    im = render(maps[str(m)]).crop(
        (left * 32, top * 32, (left + across) * 32, (top + down) * 32)
    )
    return im.resize((int(w), int(h)), Image.BOX), (int(x), int(y))


for path in sorted(glob.glob(os.path.join(OUT, "*.json"))):
    data = json.load(open(path, encoding="utf-8"))
    im = Image.new("RGBA", (640, 480), (40, 44, 50, 255))
    back = background(data["area"])
    full = [s for s in data["sprites"] if s["w"] == 640 and s["h"] == 480]
    if back and not full:
        im.paste(*back)
    for n, s in enumerate(data["sprites"]):
        layer, b = Image.new("RGBA", im.size), Image.new("RGBA", (s["w"], s["h"]))
        draw(b, s["ops"])
        if (s["zx"], s["zy"]) != (1, 1):
            b = b.resize(
                (max(1, round(s["w"] * s["zx"])), max(1, round(s["h"] * s["zy"]))),
                Image.NEAREST,
            )
        layer.paste(b, (int(s["x"] - s["ox"]), int(s["y"] - s["oy"])))
        im.alpha_composite(layer)
        if back and full and n == 0:  # over the screen's own backdrop
            im.paste(*back)
    for w in data["windows"]:
        box = Image.new("RGBA", (int(w["w"]), int(w["h"])), (12, 12, 22, 255))
        ImageDraw.Draw(box).rectangle(
            (0, 0, box.width - 1, box.height - 1), outline=(170, 170, 190)
        )
        inner = Image.new(
            "RGBA",
            (max(1, box.width - 24), max(1, box.height - 24 + int(w["oy"]))),
            (12, 12, 22, 255),
        )
        x, y, cw, ch = w["cursor"]
        if cw > 0 and ch > 0:
            ImageDraw.Draw(inner).rectangle((x, y, x + cw, y + ch), fill=(60, 60, 110))
        draw(inner, w["ops"])
        box.paste(inner.crop((0, int(w["oy"]), inner.width, inner.height)), (12, 12))
        im.paste(box, (int(w["x"]), int(w["y"])))
    im.convert("RGB").save(path[:-5] + ".png")
    print(path[:-5] + ".png")
