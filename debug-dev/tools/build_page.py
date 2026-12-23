"""Makes "BLACK SOULS world map.html": the whole game on one page you can
zoom, search and plan routes on. Needs maps.json, people.json and world.json.

  python build_page.py           -> work/gen/BLACK SOULS world map.html

The page contains the game's artwork: it's for yourself, not for the repository.
"""

import base64, io, json, os
from PIL import Image
from paths import GEN, graphics, need, norm

HERE = os.path.dirname(os.path.abspath(__file__))
load = lambda name, by: json.load(open(need(name, by), encoding="utf-8"))
WORLD, PEOPLE = load("world.json", "build_world.py"), load(
    "people.json", "export_maps.rb"
)
FILES = graphics("Characters")
THINGS = (
    "14遺体",
    "Hexagram",
    "Damage",
    "Vehicle",
    "Behavior",
    "Insane3",
)  # objects, though not marked with "!"
SHEET = 1024  # width of the picture with all sprites
_open, numbers, pics, texts = {}, {}, [], []


def sprite(name, index, direction, step):
    """One figure cut out of a character sheet."""
    name = norm(name)
    if name not in _open:
        _open[name] = Image.open(FILES[name.lower()]).convert("RGBA")
    im, step = _open[name], step if step < 3 else 1
    row = (direction - 2) // 2
    if "$" in name[:2]:  # one figure per file
        w, h = im.width // 3, im.height // 4
        x, y = step * w, row * h
    else:  # eight figures per file
        w, h = im.width // 12, im.height // 8
        x, y = (index % 4 * 3 + step) * w, (index // 4 * 4 + row) * h
    return im.crop((x, y, x + w, y + h))


def number(*key):
    if key not in numbers:
        numbers[key] = len(pics)
        pics.append(sprite(*key))
    return numbers[key]


def describe(kind, p):
    """The text shown when you point at someone."""
    clean = lambda s: s.replace("Lewd Demonbeast ", "")
    if kind == "e":
        return "|".join(
            f"{clean(n)}: {hp:,} HP" + (f", weak to {weak}" if weak else "")
            for n, _, hp, weak in p["foes"][:9]
        )
    if kind == "p":
        if p["foes"] and p["asks"]:
            return (
                clean(p["foes"][0][0])
                .split(" (")[0]
                .replace("Cursed Brother ", "")
                .replace("Cursed Sister ", "")
            )
        return "Someone you can talk to" if p["talks"] else ""
    return ""


for a in WORLD:
    x0, y0 = a.pop("x0"), a.pop("y0")
    bosses = {(b[0], b[1]): b[3] for b in a["bo"]}
    items = {(t[0], t[1]) for t in a["it"]}
    fires = {tuple(f) for f in a["fi"]}
    a["sp"] = []
    for p in PEOPLE[str(a["i"])]:
        x, y, name = p["x"] - x0, p["y"] - y0, p["file"]
        if not (0 <= x < a["w"] and 0 <= y < a["h"]) or (x, y) in fires:
            continue
        if name == "!Flame" and (
            (x, y) in items or (a["i"] == 10 and y == 0)
        ):  # drawn by the page; the developers' test pickup
            continue
        # b boss, o object, c chest, e enemy, p person
        if (x, y) in bosses and (not p["asks"] or bosses[x, y] == "story"):
            kind = "b"
        elif name[0] == "!" or name.startswith(THINGS):
            kind = "c" if name == "!Chest" else "o"
        else:
            kind = "e" if (p["foes"] and not p["asks"]) or p["trigger"] == 2 else "p"
        t = describe(kind, p)
        if t and t not in texts:
            texts.append(t)
        a["sp"].append(
            [
                x,
                y,
                number(name, p["index"], p["dir"], p["step"]),
                kind,
                texts.index(t) if t else -1,
                0 if name[0] == "!" or name[:2] == "$!" else 1,
            ]
        )
    a["sp"].sort(key=lambda s: s[1])
fire = number("!Flame", 2, 4, 1)

# all sprites on one sheet, tallest first
x = y = row = 0
spots = [None] * len(pics)
for i in sorted(range(len(pics)), key=lambda i: -pics[i].height):
    p = pics[i]
    if x + p.width > SHEET:
        x, y, row = 0, y + row, 0
    spots[i] = [x, y, p.width, p.height]
    x, row = x + p.width, max(row, p.height)
sheet = Image.new("RGBA", (SHEET, y + row))
for p, s in zip(pics, spots):
    sheet.paste(p, tuple(s[:2]))
f = io.BytesIO()
sheet.save(f, "webp", lossless=True)

data = json.dumps(
    {
        "W": WORLD,
        "T": texts,
        "R": spots,
        "fire": fire,
        "A": base64.b64encode(f.getvalue()).decode(),
    },
    ensure_ascii=False,
    separators=(",", ":"),
)
page = (
    open(os.path.join(HERE, "world_page.html"), encoding="utf-8")
    .read()
    .replace("@@DATA@@", data.replace("</", "<\\/"))
)
out = os.path.join(GEN, "BLACK SOULS world map.html")
open(out, "w", encoding="utf-8").write(page)
print(out, f"{len(page) / 1e6:.1f} MB")
