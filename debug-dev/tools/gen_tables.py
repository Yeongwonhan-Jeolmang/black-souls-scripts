"""Makes the big tables inside RouteFinder.rb and WorldMap.rb.
Needs maps.json, route.json, world.json and the pictures.

  python gen_tables.py            compare with what's in the scripts
  python gen_tables.py --write    put the new tables in the scripts
"""

import base64, collections, json, os, re, sys, zlib
import numpy as np
from PIL import Image
from build_world import FINAL
from paths import IMG, SCRIPTS, need

WRITE = "--write" in sys.argv
load = lambda name, by: json.load(open(need(name, by), encoding="utf-8"))
MAPS, STORY = load("maps.json", "export_maps.rb"), load("story.json", "export_maps.rb")
ROUTE, WORLD = load("route.json", "gen_routes.rb"), load("world.json", "build_world.py")
AREAS = {a["i"]: a for a in WORLD}

# Names for maps that have none, or that aren't on the world map themselves.
ZONE_NAMES = {110: "A dark place", 86: "Observed River", 103: "Valley Checkpoint"}
NOT_BOSSES = {"Black Vanguard Lindamea", "Black Condemner Miranda"}  # they walk around
MORE_BONFIRES = {107: 142}  # lit by a switch, but not on the game's warp list


def text(s):
    return json.dumps(s, ensure_ascii=False)


def condition(c):
    return "[" + ", ".join([":" + c[0]] + [text(v) for v in c[1:]]) + "]"


def pages(l):
    return (
        "["
        + ", ".join(
            f"[[{', '.join(condition(c) for c in conds)}], {'nil' if to is None else json.dumps(to)}]"
            for conds, to in l
        )
        + "]"
    )


def table(lines, brackets="[]"):
    return (
        f"{brackets[0]}\n"
        + "".join(f"    {l},\n" for l in lines)
        + f"  {brackets[1]}\n"
    )


def put(mod, tables):
    path = os.path.join(SCRIPTS, mod + ".rb")
    src = open(path, encoding="utf-8", newline="").read()
    for name, new in tables.items():
        new = f"  {name} = {new}"
        old = re.search(
            r"^  %s = (?:[\[{]\n.*?^  [\]}]\n|[^\n]*\n)" % name, src, re.M | re.S
        )
        if not old:
            sys.exit(f"{mod}.rb has no table {name}")
        if old.group(0) == new:
            print(mod, name + ": the same")
            continue
        src = src[: old.start()] + new + src[old.end() :]
        print(
            mod,
            name
            + (
                ": written"
                if WRITE
                else ": DIFFERENT (use --write to put the new one in the script)"
            ),
        )
    if WRITE:
        open(path, "w", encoding="utf-8", newline="").write(src)


# --- Route Finder -----------------------------------------------------------
def route_tables():
    # every boss once; Behemoth has a second place, the Summit
    bosses, number = [], {}
    for i, (m, x, y, name, page) in enumerate(ROUTE["boss"]):
        again = any(b[0] == name for b in bosses)
        if (
            page in ("final", "companions")
            or name in NOT_BOSSES
            or (again and not (name == "Behemoth" and m == 66))
        ):
            continue
        number[i] = len(bosses)
        bosses.append((name, m, x, y))
    points = []
    for spot, (_, near) in ROUTE["reach"]:
        l = []
        for (kind, i), *rest in near:
            if kind == "b" and i not in number:
                continue
            l.append(
                f"[:{kind},{number[i] if kind == 'b' else i},{','.join(map(str, rest))}]"
            )
        if l:
            points.append(f"{json.dumps(spot)} => [{','.join(l)}]")

    # zones in walking order from the Holy Forest
    leads = collections.defaultdict(set)
    for spot, (ways, _) in ROUTE["reach"]:
        for way in ways:
            leads[spot[0]].update(to[0] for _, to in ROUTE["exits"][way[0]][2] if to)
    order = [10]
    for m in order:  # grows while it runs
        order += [n for n in sorted(leads[m]) if n not in order]
    names = {**{i: a["n"] for i, a in AREAS.items()}, **ZONE_NAMES}
    zones = {}
    for m in order + [86, 103]:
        if names.get(m) and m not in FINAL and m not in zones.get(names[m], []):
            zones.setdefault(names[m], []).append(m)

    exits = [
        f"[{m}, {json.dumps(tiles)}, {json.dumps(p[0][1]) if len(p) == 1 and not p[0][0] else ':pages, ' + pages(p)}]"
        for m, tiles, p in ROUTE["exits"]
    ]
    small = lambda x: json.dumps(x, separators=(",", ":"))
    return {
        "EXITS": table(exits),
        "GATES": table([pages(g) for g in ROUTE["gates"]]),
        "REACH": table(
            [f"{small(spot)} => {small(ways)}" for spot, (ways, _) in ROUTE["reach"]],
            "{}",
        ),
        "REACH_POINTS": table(points, "{}"),
        "BONFIRES": table(
            [f"[{text(n)}, {m}, {x}, {y}, {s}]" for m, x, y, n, s in ROUTE["fires"]]
        ),
        "BOSSES": table([f"[{text(n)}, {m}, {x}, {y}]" for n, m, x, y in bosses]),
        "ZONES": table([f"[{text(n)}, {json.dumps(l)}]" for n, l in zones.items()]),
        "SPLIT": json.dumps(ROUTE["split"]) + "\n",
    }


# --- World Map --------------------------------------------------------------
def dots(a):
    """An area with one dot per tile in 16 colours: (colours, packed dots)"""
    box = [v * 16 for v in (a["x0"], a["y0"], a["x0"] + a["w"], a["y0"] + a["h"])]
    im = Image.open(os.path.join(IMG, f"{a['i']}.webp")).convert("RGB").crop(box)
    im = im.resize((a["w"], a["h"]), Image.BOX).quantize(16, dither=0)
    colours = (im.getpalette()[:48] + [0] * 48)[:48]
    d = np.asarray(im).flatten()
    if len(d) % 2:
        d = np.append(d, 0)
    return (
        bytes(colours).hex(),
        base64.b64encode(
            zlib.compress((d[0::2] << 4 | d[1::2]).astype(np.uint8).tobytes(), 9)
        ).decode(),
    )


def world_tables():
    ids = sorted(AREAS)
    areas, exits, fires = [], [], []
    lit = {**MORE_BONFIRES, **{f[0]: f[4] for f in ROUTE["fires"]}}
    for i in ids:
        a = AREAS[i]
        name = a["n"] + (f" {a['p']}" if "p" in a else "")
        colours, packed = dots(a)
        areas.append(
            f"{i} => [{text(name)}, {a['w']}, {a['h']}, {a['x0']}, {a['y0']}, {a['s']:.3f}, {a['X']:.1f}, {a['Y']:.1f}, "
            f"{'true' if a['f'] else 'false'},\n      \"{colours}\",\n      \"{packed}\"]"
        )
        if a["ex"]:
            l = [
                [
                    round(e[0] + a["x0"], 1),
                    round(e[1] + a["y0"], 1),
                    e[2],
                    e[3] + AREAS[e[2]]["x0"],
                    e[4] + AREAS[e[2]]["y0"],
                ]
                for e in a["ex"]
            ]
            exits.append(f"{i} => {json.dumps(l)}".replace(".0,", ","))
    for a in WORLD:
        if a["fi"]:
            fires.append(
                f"{a['i']} => [{', '.join(f'''[{x + a['x0']}, {y + a['y0']}, {lit.get(a['i'], 'nil')}]''' for x, y in a['fi'])}]"
            )
    items = [
        f"{i} => [{', '.join(f'[{x}, {y}, {e}, :{k}]' for x, y, e, k in MAPS[str(i)]['pickups'])}]"
        for i in ids
        if MAPS[str(i)]["pickups"]
    ]
    return {
        "AREAS": table(areas, "{}"),
        "EXITS": table(exits, "{}"),
        "ITEMS": table(items, "{}"),
        "BONFIRES": table(fires, "{}"),
        "STORY": json.dumps(STORY) + "\n",
    }


put("RouteFinder", route_tables())
put("WorldMap", world_tables())
