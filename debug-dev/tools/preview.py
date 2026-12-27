"""Draws the screens saved by preview.rb and preview_battle.rb. See there.

    python tools/preview.py            everything that was saved
    python tools/preview.py battle     only names that start with this

Uses the game's own font, window frame and icons. Text that's too wide is
squeezed, as the engine does. Map pictures appear if maps.json is there
(export_maps.rb).
"""

import glob, json, os, sys
from PIL import Image, ImageChops, ImageDraw, ImageFont
from paths import DEV, GAME, GEN

OUT = os.path.join(DEV, "work", "preview")
FONTS = [
    f
    for f in glob.glob(os.path.join(GAME, "Fonts", "*.*"))
    if "lolita" in os.path.basename(f).lower()
]
FILES = sorted(glob.glob(os.path.join(OUT, (sys.argv + [""])[1] + "*.json")))
if not FONTS:
    sys.exit(f"The game's Lolita font isn't in {os.path.join(GAME, 'Fonts')}.")
if not FILES:
    sys.exit("Nothing to draw: run preview.rb or preview_battle.rb first.")
SQUEEZE = 0.6  # the engine doesn't make text narrower than this
_fonts, _files = {}, {}


def font(size):
    if size not in _fonts:
        _fonts[size] = ImageFont.truetype(
            FONTS[0], size, layout_engine=ImageFont.Layout.BASIC
        )
    return _fonts[size]


def rgba(c):
    c = [int(v) for v in c]
    return tuple(c[:3] + [c[3] if len(c) > 3 else 255])


def whole(*v):
    return [int(round(x)) for x in v]


def faded(im, opacity):
    if opacity >= 255:
        return im
    im = im.copy()
    im.putalpha(im.getchannel("A").point(lambda a: a * int(opacity) // 255))
    return im


def over(im, top, x, y):
    """Puts one picture on another, also when it sticks out."""
    layer = Image.new("RGBA", im.size)
    layer.paste(top, (int(x), int(y)))
    im.alpha_composite(layer)


def text(im, op):
    _, x, y, w, h, words, align, size, colour, outline = op[:10]
    if not words.strip() or w <= 0 or h <= 0:
        return
    f = font(int(size))
    wide = f.getlength(words)
    line = Image.new("RGBA", (int(wide) + 8, int(size) * 2 + 4))
    ImageDraw.Draw(line).text(
        (3, line.height / 2),
        words,
        font=f,
        fill=rgba(colour),
        anchor="lm",
        stroke_width=1 if outline else 0,
        stroke_fill=(0, 0, 0, rgba(colour)[3] * 3 // 4),
    )
    if wide > w:
        fit = max(w / wide, SQUEEZE)
        line = line.resize((max(1, int(line.width * fit)), line.height), Image.BILINEAR)
        wide *= fit
    x += {0: 0, 1: (w - wide) / 2, 2: w - wide}[align]
    over(im, line, x - 3, y + h / 2 - line.height / 2)


class Pictures:
    """The bitmaps of one screen, drawn when they're first needed."""

    def __init__(self, table):
        self.table, self.done = table, {}

    def __getitem__(self, n):
        n = str(n)
        if n not in self.done:
            b = self.table[n]
            size = (max(1, int(b["w"])), max(1, int(b["h"])))
            if b["file"] and os.path.exists(b["file"]):
                if b["file"] not in _files:
                    _files[b["file"]] = Image.open(b["file"]).convert("RGBA")
                im = _files[b["file"]].copy()
            else:
                im = Image.new("RGBA", size)
            self.done[n] = im
            for op in b["ops"]:
                self.paint(im, op)
        return self.done[n]

    def paint(self, im, op):
        kind = op[0]
        if kind == "text":
            text(im, op)
        elif kind in ("fill", "grad", "clear"):
            x, y, w, h = whole(*op[1:5])
            if w <= 0 or h <= 0:
                return
            a = rgba(op[5]) if kind != "clear" else (0, 0, 0, 0)
            im.paste(
                a, (x, y, x + w, y + h)
            )  # replaces what's there, as the engine does
            if kind == "grad":
                b = rgba(op[6])
                for i in range(w):
                    part = tuple(p + (q - p) * i // max(1, w - 1) for p, q in zip(a, b))
                    im.paste(part, (x + i, y, x + i + 1, y + h))
        elif kind == "blt":
            _, x, y, src, r, opacity = op
            x0, y0, w, h = whole(*r)
            over(im, faded(self[src].crop((x0, y0, x0 + w, y0 + h)), opacity), x, y)
        elif kind == "sblt":
            _, to, src, r, opacity = op
            x0, y0, w, h = whole(*r)
            tx, ty, tw, th = whole(*to)
            if tw > 0 and th > 0 and w > 0 and h > 0:
                piece = self[src].crop((x0, y0, x0 + w, y0 + h)).resize((tw, th))
                over(im, faded(piece, opacity), tx, ty)


def frame(size, skin, left, top, side, edge):
    """A box from the corners and edges of a part of the window picture."""
    w, h = size
    im = Image.new("RGBA", size)
    cut = lambda x, y, a, b: skin.crop((left + x, top + y, left + x + a, top + y + b))
    inner = side - 2 * edge
    mid = (max(1, w - 2 * edge), max(1, h - 2 * edge))
    im.paste(cut(edge, 0, inner, edge).resize((mid[0], edge)), (edge, 0))
    im.paste(
        cut(edge, side - edge, inner, edge).resize((mid[0], edge)), (edge, h - edge)
    )
    im.paste(cut(0, edge, edge, inner).resize((edge, mid[1])), (0, edge))
    im.paste(
        cut(side - edge, edge, edge, inner).resize((edge, mid[1])), (w - edge, edge)
    )
    for x, sx in ((0, 0), (w - edge, side - edge)):
        for y, sy in ((0, 0), (h - edge, side - edge)):
            im.paste(cut(sx, sy, edge, edge), (x, y))
    return im, mid, cut


def window(w, pictures):
    size = whole(w["w"], w["h"])
    skin = pictures[w["skin"]] if w["skin"] is not None else None
    real = skin is not None and skin.width >= 128 and skin.height >= 128
    box = Image.new("RGBA", size)
    if w["opacity"] > 0:
        if real:
            back = skin.crop((0, 0, 64, 64)).resize(
                (max(1, size[0] - 4), max(1, size[1] - 4))
            )
            over(box, faded(back, w["back"]), 2, 2)
            over(box, frame(size, skin, 64, 0, 64, 16)[0], 0, 0)
        else:
            over(box, Image.new("RGBA", size, (12, 12, 22, w["back"])), 0, 0)
            ImageDraw.Draw(box).rectangle(
                (0, 0, size[0] - 1, size[1] - 1), outline=(170, 170, 190)
            )
        box = faded(box, w["opacity"])
    if w["open"] < 255:  # half open: no text yet
        box = box.resize((size[0], max(1, size[1] * w["open"] // 255)))
        return box, (size[1] - box.height) // 2
    pad = int(w["pad"])
    inside = Image.new("RGBA", (max(1, size[0] - 2 * pad), max(1, size[1] - 2 * pad)))
    x, y, cw, ch = whole(*w["cursor"])
    if cw > 0 and ch > 0:
        if real:
            mark, mid, cut = frame((cw, ch), skin, 64, 64, 32, 2)
            mark.paste(
                cut(2, 2, 28, 28).resize((max(1, cw - 4), max(1, ch - 4))), (2, 2)
            )
            over(inside, faded(mark, 200), x - w["ox"], y - w["oy"])
        else:
            over(
                inside,
                Image.new("RGBA", (cw, ch), (90, 90, 150, 160)),
                x - w["ox"],
                y - w["oy"],
            )
    if w["contents"] is not None:
        over(inside, pictures[w["contents"]], -w["ox"], -w["oy"])
    over(box, inside, pad, pad)
    return box, 0


def sprite(s, pictures):
    x, y, w, h = whole(*s["src"])
    im = pictures[s["bitmap"]].crop((x, y, x + w, y + h))
    if s["mirror"]:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    if (s["zx"], s["zy"]) != (1, 1):
        im = im.resize(
            (max(1, round(w * s["zx"])), max(1, round(h * s["zy"]))), Image.NEAREST
        )
    return faded(im, s["opacity"])


def background(area):
    if not area or not os.path.exists(os.path.join(GEN, "maps.json")):
        return None
    from render_maps import maps, render

    m, x, y, w, h, left, top, across, down = area
    im = render(maps[str(m)]).crop(
        (left * 32, top * 32, (left + across) * 32, (top + down) * 32)
    )
    return im.resize((int(w), int(h)), Image.BOX), (int(x), int(y))


for path in FILES:
    data = json.load(open(path, encoding="utf-8"))
    pictures = Pictures(data["bitmaps"])
    im = Image.new("RGBA", (640, 480), (40, 44, 50, 255))
    back = background(data["area"])
    full = [
        s
        for s in data["items"]
        if s["kind"] == "sprite" and pictures[s["bitmap"]].size == (640, 480)
    ]
    if back and not full:
        im.paste(*back)
    first = True
    for o in data["items"]:
        layer = Image.new("RGBA", im.size)
        if o["kind"] == "window":
            box, down = window(o, pictures)
            layer.paste(box, (int(o["x"]), int(o["y"]) + down))
        else:
            layer.paste(
                sprite(o, pictures),
                (int(o["x"] - o["ox"] * o["zx"]), int(o["y"] - o["oy"] * o["zy"])),
            )
        if o.get("clip"):
            x, y, w, h = whole(*o["clip"])
            seen = Image.new("RGBA", im.size)
            seen.paste(layer.crop((x, y, x + w, y + h)), (x, y))
            layer = seen
        if o.get("blend"):  # 1 = its light is added, 2 = taken away
            light = Image.new("RGB", im.size)
            light.paste(layer.convert("RGB"), mask=layer.getchannel("A"))
            mix = ImageChops.add if o["blend"] == 1 else ImageChops.subtract
            im = mix(im.convert("RGB"), light).convert("RGBA")
        else:
            im.alpha_composite(layer)
        if (
            back and full and first and o["kind"] == "sprite"
        ):  # over the screen's own backdrop
            im.paste(*back)
            first = False
    im.convert("RGB").save(path[:-5] + ".png")
    print(path[:-5] + ".png")
