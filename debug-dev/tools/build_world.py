"""Puts all areas on one big map: crops them, joins their exits up, and moves
them around until areas that lead to each other are close and nothing
overlaps. Needs the pictures from render_maps.py. Takes a few minutes.

  python build_world.py          -> work/gen/world.json, for gen_tables.py and build_page.py

Areas move if the maps or pictures change; the same input gives the same map.
"""

import base64, collections, io, json, os, random
from multiprocessing import Pool
import numpy as np
from PIL import Image
from paths import GEN, IMG, need

START = 10  # Holy Forest
FINAL = {
    104,
    105,
    106,
    109,
    127,
    128,
    129,
    146,
    147,
    148,
}  # only on the way to endings C and D
DROP = {
    7,
    29,
    44,
    58,
    59,
    61,
    86,
    97,
    98,
    99,
    100,
    103,
    112,
    120,
    121,
    122,
    123,
    124,
    125,
    126,
    139,
    140,
    141,
    145,
}
SAME = {86: 85, 103: 45, 99: 6, 100: 9, 98: 2}  # story versions of another map
NAMES = {
    104: "Behind the library",
    110: "A dark place",
    148: "Ending D's last room",
}  # these have no name in the game
GAP = 9  # wanted space between areas that lead to each other
SEEDS = 28  # layouts to try


def picture(im, size=None, quality=60):
    if size:
        im = im.copy()
        im.thumbnail((size, size))
    f = io.BytesIO()
    im.save(f, "webp", quality=quality, method=5)
    return base64.b64encode(f.getvalue()).decode()


def crop(m, im):
    """The part of a map with something on it: x0, y0, x1, y1 in tiles."""
    a = np.asarray(im).astype(int).reshape(m["h"], 16, m["w"], 16, 3)
    ys, xs = np.nonzero((a.max((1, 3)) - a.min((1, 3))).max(-1) > 14)
    pts = [(e[0], e[1]) for k in ("exits", "items", "fires", "boss") for e in m[k]]
    px, py = [p[0] for p in pts], [p[1] for p in pts]
    if len(xs) >= 20:
        box = (
            min([xs.min()] + px),
            min([ys.min()] + py),
            max([xs.max()] + px) + 1,
            max([ys.max()] + py) + 1,
        )
    elif pts:
        box = min(px) - 6, min(py) - 5, max(px) + 7, max(py) + 6
    else:
        box = 0, 0, m["w"], m["h"]
    return [
        int(v)
        for v in (
            max(0, box[0] - 1),
            max(0, box[1] - 1),
            min(m["w"], box[2] + 1),
            min(m["h"], box[3] + 1),
        )
    ]


def join_exits(i, m, known):
    """Exit tiles side by side that lead to the same map become one exit."""
    groups = collections.defaultdict(list)
    for x, y, to, tx, ty in m["exits"]:
        to = SAME.get(to, to)
        if to in known and to != i:
            groups[to].append((x, y, tx, ty))
    out = []
    for to, left in groups.items():
        while left:
            group = [left.pop(0)]
            for q in group:  # grows while it runs
                near = [
                    p for p in left if abs(p[0] - q[0]) <= 1 and abs(p[1] - q[1]) <= 1
                ]
                group += near
                left = [p for p in left if p not in near]
            n = len(group)
            out.append(
                [
                    sum(p[0] for p in group) / n,
                    sum(p[1] for p in group) / n,
                    to,
                    group[n // 2][2],
                    group[n // 2][3],
                ]
            )
    return out


def load_areas():
    maps = json.load(open(need("maps.json", "export_maps.rb"), encoding="utf-8"))
    ids = [int(k) for k in maps if int(k) not in DROP]
    areas = {}
    for i in ids:
        m, file = maps[str(i)], os.path.join(IMG, f"{i}.webp")
        im = Image.open(
            need(os.path.join("img", f"{i}.webp"), "render_maps.py")
        ).convert("RGB")
        x0, y0, x1, y1 = crop(m, im)
        im = im.crop((x0 * 16, y0 * 16, x1 * 16, y1 * 16))
        bosses, items = {}, {}
        for b in m["boss"]:
            if b[2] not in bosses:
                bosses[b[2]] = [b[0] - x0, b[1] - y0] + b[2:]
        for x, y, kind, text in m["items"]:
            items.setdefault((x, y), [x - x0, y - y0, kind, text])
        areas[i] = dict(
            i=i,
            n=NAMES.get(i) or m["name"],
            w=x1 - x0,
            h=y1 - y0,
            x0=x0,
            y0=y0,
            ex=[[e[0] - x0, e[1] - y0] + e[2:] for e in join_exits(i, m, set(ids))],
            it=list(items.values()),
            fi=[[x - x0, y - y0] for x, y in m["fires"]],
            bo=list(bosses.values()),
            f=int(i in FINAL),
            img=picture(im),
            th=picture(im, 200, 65),
        )
    for a in areas.values():
        for e in a["ex"]:
            e[3] -= areas[e[2]]["x0"]
            e[4] -= areas[e[2]]["y0"]
    # parts of one zone get numbers
    count, part = (
        collections.Counter(a["n"] for a in areas.values()),
        collections.Counter(),
    )
    for i in sorted(areas):
        a = areas[i]
        if count[a["n"]] > 1:
            part[a["n"]] += 1
            a["p"] = part[a["n"]]
        # big areas are shrunk a little so small rooms stay visible
        a["s"] = (max(a["w"], a["h"], 10) / 40) ** -0.5
        a["W"], a["H"] = a["w"] * a["s"], a["h"] * a["s"]
    return areas


def join_areas(areas):
    """[area, area, middle of the exits on the first, on the second]"""
    pairs = {}
    for i, a in areas.items():
        for x, y, to, tx, ty in a["ex"]:
            here = (x + 0.5) * a["s"], (y + 0.5) * a["s"]
            there = (tx + 0.5) * areas[to]["s"], (ty + 0.5) * areas[to]["s"]
            pairs.setdefault((min(i, to), max(i, to)), []).append(
                (here, there) if i < to else (there, here)
            )
    middle = lambda l, j: np.mean([q[j] for q in l], 0)
    return [(a, b, middle(l, 0), middle(l, 1)) for (a, b), l in pairs.items()]


def side(a, p):
    """Which way you leave an area at this point."""
    r = np.array([p[0] / a["W"] - 0.5, p[1] / a["H"] - 0.5])
    r = r / (max(abs(r)) + 1e-6)
    return r / (np.linalg.norm(r) + 1e-6)


def overlaps(P, WH, room):
    """Which areas are on top of each other, and how to push them apart."""
    c = P + WH / 2
    dx = c[:, None] - c[None]
    over = (WH[:, None] + WH[None]) / 2 + np.array(room) - abs(dx)
    hit = (over > 0).all(-1)
    np.fill_diagonal(hit, False)
    flat = over[:, :, 0] < over[:, :, 1]
    sign = np.sign(dx) + (dx == 0) * 0.5
    push = np.zeros_like(dx)
    push[..., 0] = np.where(hit & flat, sign[..., 0] * over[..., 0], 0)
    push[..., 1] = np.where(hit & ~flat, sign[..., 1] * over[..., 1], 0)
    return bool((over[hit].min(-1) > 0.3).any()), push.sum(1)


def layout(job):
    """One try: (how bad it is, positions, lines that cross, still overlapping?)"""
    seed, areas, edges = job
    rnd = random.Random(seed)
    idx = {i: n for n, i in enumerate(areas)}
    WH = np.array([[a["W"], a["H"]] for a in areas.values()])
    N = len(areas)
    adj = collections.defaultdict(list)
    for a, b, pa, pb in edges:
        adj[a].append((b, pa, pb))
        adj[b].append((a, pb, pa))
    # start: every area next to the exit that leads there
    P, done, todo = np.zeros((N, 2)), {START}, [START]
    while len(done) < N:
        if not todo:
            lone = next(i for i in areas if i not in done)
            done.add(lone)
            todo = [lone]
            P[idx[lone]] = (rnd.uniform(-200, 200), 260)
        a = todo.pop(0)
        around = adj[a][:]
        rnd.shuffle(around)
        for b, pa, pb in around:
            if b not in done:
                P[idx[b]] = (
                    P[idx[a]]
                    + pa
                    + side(areas[a], pa) * GAP * 2
                    - pb
                    + np.array([rnd.uniform(-3, 3), rnd.uniform(-3, 3)])
                )
                done.add(b)
                todo.append(b)
    # then exits pull areas together and overlapping areas push each other away
    I, J = np.array([idx[e[0]] for e in edges]), np.array([idx[e[1]] for e in edges])
    PA, PB = np.array([e[2] for e in edges]), np.array([e[3] for e in edges])
    DA = np.array([side(areas[e[0]], e[2]) for e in edges])
    DB = np.array([side(areas[e[1]], e[3]) for e in edges])
    steps = 2500
    for t in range(steps):
        f = t / steps
        F, C = np.zeros((N, 2)), np.zeros(N) + 1e-6
        D = (P[J] + PB) - (P[I] + PA) - (DA - DB) * GAP * 0.5
        k = 0.35 * (1 - f * 0.75)
        np.add.at(F, I, D * k * 0.5)
        np.add.at(F, J, -D * k * 0.5)
        np.add.at(C, I, 1)
        np.add.at(C, J, 1)
        F /= np.maximum(C, 1)[:, None] ** 0.6
        push = overlaps(P, WH, (5, 8))[1]
        P[:, 1] -= (P[:, 1] - P[:, 1].mean()) * 0.006 * (1 - f)
        P += F * (1 if f < 0.85 else 0.15) + push * (0.02 + 0.4 * f)
    for _ in range(9000):
        hit, push = overlaps(P, WH, (4, 7))
        if not hit:
            break
        P += push * 0.3
    # how good is it? short lines, few crossings, wide rather than tall
    A, B = P[I] + PA, P[J] + PB
    turn = lambda p, q, r: (q[..., 0] - p[..., 0]) * (r[..., 1] - p[..., 1]) - (
        q[..., 1] - p[..., 1]
    ) * (r[..., 0] - p[..., 0])
    bad = 0
    for i in range(len(A)):
        a, b = A[i], B[i]
        bad += (
            (turn(a[None], b[None], A) * turn(a[None], b[None], B) < 0)
            & (turn(A, B, a[None]) * turn(A, B, b[None]) < 0)
        ).sum()
        for n in range(20):  # lines that run under another area
            p = a + (b - a) * (n + 0.5) / 20
            inside = ((p > P) & (p < P + WH)).all(1)
            inside[[I[i], J[i]]] = False
            bad += 0.15 * inside.sum()
    size = (P + WH).max(0) - P.min(0)
    score = (
        np.linalg.norm(A - B, axis=1).sum()
        + bad * 12
        + size[0]
        + 2 * size[1]
        + max(0, 1.2 * size[1] - size[0]) * 3
    )
    return score, P, bad, hit


if __name__ == "__main__":
    areas = load_areas()
    edges = join_areas(areas)
    with Pool() as pool:
        tries = pool.map(layout, [(s, areas, edges) for s in range(SEEDS)])
    _, P, bad, hit = min(tries, key=lambda r: r[0] + (1e9 if r[3] else 0))
    P -= P.min(0)
    print(
        len(areas),
        "areas,",
        len(edges),
        "connections, crossings",
        round(float(bad)),
        "- STILL OVERLAPPING" if hit else "",
    )
    for a, p in zip(areas.values(), P):
        a["X"], a["Y"], a["s"] = (
            round(float(p[0]), 2),
            round(float(p[1]), 2),
            round(a["s"], 4),
        )
        a["ex"] = [[round(e[0], 1), round(e[1], 1)] + e[2:] for e in a["ex"]]
        del a["W"], a["H"]
    json.dump(
        list(areas.values()),
        open(os.path.join(GEN, "world.json"), "w", encoding="utf-8"),
        ensure_ascii=False,
        separators=(",", ":"),
        default=int,
    )
