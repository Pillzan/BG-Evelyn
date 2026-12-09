#!/usr/bin/env python3
"""Find and check Evelyn's Siege of Dragonspear waiting points (lib/config.tpa).

Usage: tools/sod_points.py DIR AREA X Y [OTHER_X,OTHER_Y ...]
       tools/sod_points.py DIR AREA search NEAR_X NEAR_Y [OTHER_X,OTHER_Y ...]

DIR holds AREA.ARE and AREASR.BMP (extract them from the game with WeiDU's
--biff-get; the ARE files are in EET's override/). OTHER points are spots the
ARE does not list but that must be kept clear: Elara's and Isolde's points and
the vanilla SoD companion spots from the area scripts.

A point passes when:
  - every search-map cell within 4 cells (64 x 48 px) is passable;
  - its cell is reachable (4-connected flood fill) from the area's first entrance;
  - it is at least 90 px from every actor and OTHER point, 150 px from every
    entrance, and outside every travel region's bounding box by 150 px;
  - it lies inside the ff_camp region, if the area has one.
"search" prints the passing point nearest to NEAR_X, NEAR_Y (16 px grid).
"""
import struct
import sys
from collections import deque

IMPASSABLE = {0, 8, 10, 12, 13, 14}


def read_are(path):
    d = open(path, "rb").read()
    u16 = lambda o: struct.unpack_from("<H", d, o)[0]
    u32 = lambda o: struct.unpack_from("<I", d, o)[0]
    name = lambda o: d[o:o + 32].split(b"\0")[0].decode("latin-1")
    actors = [(name(o), u16(o + 0x20), u16(o + 0x22))
              for o in (u32(0x54) + i * 0x110 for i in range(u16(0x58)))]
    regions = [(name(o), u16(o + 0x20), u16(o + 0x22), u16(o + 0x24), u16(o + 0x26), u16(o + 0x28))
               for o in (u32(0x5C) + i * 0xC4 for i in range(u16(0x5A)))]
    entrances = [(name(o), u16(o + 0x20), u16(o + 0x22))
                 for o in (u32(0x68) + i * 0x68 for i in range(u32(0x6C)))]
    containers = [(name(o), u16(o + 0x20), u16(o + 0x22))
                  for o in (u32(0x70) + i * 0xC0 for i in range(u16(0x74)))]
    return actors, regions, entrances, containers


def read_sr(path):
    d = open(path, "rb").read()
    off = struct.unpack_from("<I", d, 10)[0]
    w, h = struct.unpack_from("<ii", d, 18)
    bpp = struct.unpack_from("<H", d, 28)[0]
    assert bpp == 4, bpp
    row = ((w * 4 + 31) // 32) * 4
    cells = [[0] * w for _ in range(abs(h))]
    for y in range(abs(h)):
        src = off + (abs(h) - 1 - y) * row if h > 0 else off + y * row
        for x in range(w):
            b = d[src + x // 2]
            cells[y][x] = (b >> 4) if x % 2 == 0 else (b & 15)
    return cells


def reach(cells, sx, sy):
    h, w = len(cells), len(cells[0])
    seen = [[False] * w for _ in range(h)]
    if cells[sy][sx] in IMPASSABLE:
        return seen
    q = deque([(sx, sy)])
    seen[sy][sx] = True
    while q:
        x, y = q.popleft()
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and not seen[ny][nx] and cells[ny][nx] not in IMPASSABLE:
                seen[ny][nx] = True
                q.append((nx, ny))
    return seen


def dist(ax, ay, bx, by):
    return ((ax - bx) ** 2 + (ay - by) ** 2) ** 0.5


def box_dist(x, y, l, t, r, b):
    dx = max(l - x, 0, x - r)
    dy = max(t - y, 0, y - b)
    return (dx * dx + dy * dy) ** 0.5


def check(x, y, area, cells, seen, others, verbose):
    actors, regions, entrances, containers = area
    cx, cy = x // 16, y // 12
    h, w = len(cells), len(cells[0])
    msgs, ok = [], True
    for yy in range(cy - 4, cy + 5):
        for xx in range(cx - 4, cx + 5):
            if not (0 <= xx < w and 0 <= yy < h) or cells[yy][xx] in IMPASSABLE:
                ok = False
                msgs.append("impassable cell within 4 cells")
                break
        if not ok:
            break
    if ok and not seen[cy][cx]:
        ok = False
        msgs.append("not reachable from the first entrance")
    near = lambda items: min(((dist(x, y, i[1], i[2]), i[0]) for i in items), default=(9e9, "-"))
    a = near(actors)
    if a[0] < 90:
        ok = False
    msgs.append("nearest actor %s %d px" % (a[1], a[0]))
    o = min(((dist(x, y, ox, oy), "%d.%d" % (ox, oy)) for ox, oy in others), default=(9e9, "-"))
    if o[0] < 90:
        ok = False
    msgs.append("nearest other point [%s] %d px" % (o[1], o[0]))
    e = near(entrances)
    if e[0] < 150:
        ok = False
    msgs.append("nearest entrance %s %d px" % (e[1], e[0]))
    c = near(containers)
    msgs.append("nearest container %s %d px" % (c[1], c[0]))
    trav = [(box_dist(x, y, r[2], r[3], r[4], r[5]), r[0]) for r in regions if r[1] == 2]
    t = min(trav, default=(9e9, "-"))
    if t[0] < 150:
        ok = False
    msgs.append("nearest travel region %s %d px" % (t[1], t[0]))
    camp = [r for r in regions if r[0].lower() == "ff_camp"]
    if camp:
        inside = any(box_dist(x, y, r[2], r[3], r[4], r[5]) == 0 for r in camp)
        if not inside:
            ok = False
        msgs.append("inside ff_camp" if inside else "outside ff_camp")
    if verbose:
        print("[%d.%d] %s: %s" % (x, y, "PASS" if ok else "FAIL", "; ".join(msgs)))
    return ok


def main():
    d, area_name = sys.argv[1], sys.argv[2]
    area = read_are("%s/%s.ARE" % (d, area_name))
    cells = read_sr("%s/%sSR.BMP" % (d, area_name))
    ent = area[2][0]
    seen = reach(cells, ent[1] // 16, ent[2] // 12)
    if sys.argv[3] == "search":
        nx, ny = int(sys.argv[4]), int(sys.argv[5])
        others = [tuple(map(int, p.split(","))) for p in sys.argv[6:]]
        best = None
        for y in range(0, len(cells) * 12, 16):
            for x in range(0, len(cells[0]) * 16, 16):
                dd = dist(x, y, nx, ny)
                if (best is None or dd < best[0]) and check(x, y, area, cells, seen, others, False):
                    best = (dd, x, y)
        if not best:
            print("no passing point")
            sys.exit(1)
        check(best[1], best[2], area, cells, seen, others, True)
    else:
        x, y = int(sys.argv[3]), int(sys.argv[4])
        others = [tuple(map(int, p.split(","))) for p in sys.argv[5:]]
        sys.exit(0 if check(x, y, area, cells, seen, others, True) else 1)


if __name__ == "__main__":
    main()
