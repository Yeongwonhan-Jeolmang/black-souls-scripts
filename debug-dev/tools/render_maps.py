"""Draws the game's maps from its own tilesets. Needs maps.json (export_maps.rb).

  python render_maps.py          all maps at half size -> work/gen/img
  python render_maps.py 27 10    these maps at full size -> work/gen/27.png ...

The pictures show the game's artwork, so keep them out of the repository
(the work folder is ignored).
"""

import base64, json, os, sys
import numpy as np
from PIL import Image
from paths import GEN, IMG, graphics, need, norm

SKIP = {
    7,
    29,
    44,
    58,
    59,
    61,
    97,
    112,
    120,
    121,
    122,
    123,
    124,
    125,
    126,
    145,
}  # tests and cutscenes
maps = json.load(open(need("maps.json", "export_maps.rb"), encoding="utf-8"))
tilesets = json.load(open(need("tilesets.json", "export_maps.rb"), encoding="utf-8"))
TILESETS, PARALLAXES = graphics("Tilesets"), graphics("Parallaxes")

# Which quarters of an autotile make up each of its shapes: x and y of the
# top left, top right, bottom left and bottom right quarter.
FLOOR = """
  24142313 20142313 24302313 20302313 24142331 20142331 24302331 20302331
  24142113 20142113 24302113 20302113 24142131 20142131 24302131 20302131
  04140313 04300313 04140331 04300331 22122313 22122331 22122113 22122131
  24342333 24342133 20342333 20342133 24142515 20142515 24302515 20302515
  04340333 22122515 02120313 02120331 22322333 22322133 24342535 20342535
  04140515 04300515 02320333 02120515 04340535 22322535 02320535 00100111
""".split()
WALL = """
  22122111 02120111 20102111 00100111 22322131 02320131 20302131 00300131
  22122313 02120313 20102313 00100313 22322333 02320333 20302333 00300333
""".split()
WATERFALL = """
  20102111 00100111 20302131 00300131
""".split()

_sheets, _tiles = {}, {}


def sheet(name):
    if name not in _sheets:
        _sheets[name] = (
            np.asarray(Image.open(TILESETS[norm(name).lower()]).convert("RGBA"))
            if name
            else None
        )
    return _sheets[name]


def cut(s, x, y, w, h):
    out = np.zeros((h, w, 4), np.uint8)
    if s is not None and x >= 0 and y >= 0:
        part = s[y : y + h, x : x + w]
        out[: part.shape[0], : part.shape[1]] = part
    return out


def tile(ts, i):
    """One tile: (32x32 picture, the part that hangs over below or None)"""
    if (ts, i) in _tiles:
        return _tiles[ts, i]
    names, hang = tilesets[ts]["names"], None
    if i < 2048:  # plain tiles, sheets A5 and B to E
        s = (
            sheet(names[4 if i >= 1536 else 5 + i // 256])
            if i < 1024 or i >= 1536
            else None
        )
        out = cut(s, (i // 128 % 2 * 8 + i % 8) * 32, i % 256 // 8 % 16 * 32, 32, 32)
        _tiles[ts, i] = out, None
        return _tiles[ts, i]
    out = np.zeros((32, 32, 4), np.uint8)
    kind, shape = divmod(i - 2048, 48)
    tx, ty = kind % 8, kind // 8
    shapes, table = FLOOR, False
    if i < 2816:  # A1: water and waterfalls
        n = 0
        if kind < 4:
            bx, by = ((0, 0), (0, 3), (6, 0), (6, 3))[kind]
        else:
            bx, by = tx // 4 * 8, ty * 6 + tx // 2 % 2 * 3
            if kind % 2:
                bx, shapes = bx + 6, WATERFALL
    elif i < 4352:  # A2: ground, and tables that hang over a bit
        n, bx, by = 1, tx * 2, (ty - 2) * 3
        table = bool(tilesets[ts]["flags"][i] & 0x80)
    elif i < 5888:  # A3: buildings
        n, bx, by, shapes = 2, tx * 2, (ty - 6) * 2, WALL
    else:  # A4: walls
        n, bx, by = 3, tx * 2, int((ty - 10) * 2.5 + (0.5 if ty % 2 else 0))
        if ty % 2:
            shapes = WALL
    s, quarters = sheet(names[n]), shapes[shape % len(shapes)]
    for j in range(4):
        qx, qy = int(quarters[j * 2]), int(quarters[j * 2 + 1])
        x, y = j % 2 * 16, j // 2 * 16
        part = cut(s, (bx * 2 + qx) * 16, (by * 2 + qy) * 16, 16, 16)
        if not (table and qy in (1, 5)):
            out[y : y + 16, x : x + 16] = part
            continue
        under = (0, 3, 2, 1)[qx] if qy == 1 else qx
        out[y : y + 16, x : x + 16] = cut(
            s, (bx * 2 + under) * 16, (by * 2 + 3) * 16, 16, 16
        )
        room = out[y + 8 : y + 24, x : x + 16]
        part_in = part[: len(room)]
        room[:] = np.where(part_in[:, :, 3:] > 0, part_in, room)
        if j >= 2:
            if hang is None:
                hang = np.zeros((8, 32, 4), np.uint8)
            hang[:, x : x + 16] = part[8:]
    _tiles[ts, i] = out, hang
    return _tiles[ts, i]


def blend(onto, picture):
    a = picture[:, :, 3:].astype(np.uint16)
    onto[:] = ((picture[:, :, :3] * a + onto * (255 - a)) // 255).astype(np.uint8)


def render(m):
    """A whole map at full size, as a picture."""
    w, h, ts = m["w"], m["h"], str(m["ts"])
    flags = tilesets[ts]["flags"]
    layers = np.frombuffer(base64.b64decode(m["tiles"]), "<u2").reshape(4, h, w)
    canvas = np.zeros((h * 32, w * 32, 3), np.uint8)
    canvas[:] = (10, 10, 14)
    if m["par"]:
        back = Image.open(PARALLAXES[norm(m["par"]).lower()]).convert("RGB")
        if not m["par"].startswith(
            "yuka"
        ):  # "yuka" pictures are floors that line up with the tiles
            k = max(w * 32 / back.width, h * 32 / back.height)
            back = back.resize((int(back.width * k) + 1, int(back.height * k) + 1))
        back = np.asarray(back)
        canvas[:] = np.tile(
            back, (h * 32 // back.shape[0] + 1, w * 32 // back.shape[1] + 1, 1)
        )[: h * 32, : w * 32]

    def put(x, y, i, hanging=None):
        picture, hang = tile(ts, i)
        if picture[:, :, 3].any():
            blend(canvas[y * 32 : y * 32 + 32, x * 32 : x * 32 + 32], picture)
        if hang is not None and hanging is not None and y + 1 < h:
            hanging.append((x, y, hang))

    above = []  # tiles drawn over people
    for z in (0, 1, 2):
        if z == 2:  # shadows lie on the lower two layers
            for y, x in zip(*np.nonzero(layers[3] & 15)):
                for b in range(4):
                    if layers[3, y, x] >> b & 1:
                        top, left = y * 32 + b // 2 * 16, x * 32 + b % 2 * 16
                        canvas[top : top + 16, left : left + 16] //= 2
        hanging = []
        for y, x in zip(*np.nonzero(layers[z])):
            i = int(layers[z, y, x])
            if z and flags[i] & 0x10:
                above.append((x, y, i))
            else:
                put(x, y, i, hanging)
        for x, y, hang in hanging:
            blend(canvas[y * 32 + 32 : y * 32 + 40, x * 32 : x * 32 + 32], hang)
    for x, y, i, _ in m["evt"]:
        put(x, y, i)
    for x, y, i in above:
        put(x, y, i)
    return Image.fromarray(canvas)


if __name__ == "__main__":
    if sys.argv[1:]:
        for k in sys.argv[1:]:
            render(maps[k]).save(os.path.join(GEN, f"{k}.png"))
            print(os.path.join(GEN, f"{k}.png"))
    else:
        todo = [k for k in maps if int(k) not in SKIP]
        for k in todo:
            m = maps[k]
            render(m).resize((m["w"] * 16, m["h"] * 16), Image.BOX).save(
                os.path.join(IMG, f"{k}.webp"), quality=62, method=4
            )
        print(len(todo), "maps drawn")
