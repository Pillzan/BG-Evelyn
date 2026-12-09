#!/usr/bin/env python3
"""Checks of the hidden Scout kit (EM#SCOUT) in an installed game folder.

Usage: scout_check.py SUBCOMMAND GAME_DIR

Subcommands: tables, clab, spells, kit, bows (later tasks fill the last four in).
Only the game folder is read. A 2DA is taken from override/ when it is there,
else extracted from the game's biffs into a temporary folder (WeiDU --biff-get).
Prints "check: <reason>" for each failure and exits 1; exit 0 when all pass.
"""
import os
import shutil
import subprocess
import sys
import tempfile

KIT = "EM#SCOUT"
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
WEIDU = os.path.join(REPO, "tools", "weidu", "weidu")

bad = []


def err(msg):
    bad.append(msg)
    print("check: " + msg)


class Game:
    def __init__(self, game_dir):
        self.dir = game_dir
        self.tmp = tempfile.mkdtemp()
        for x in ("chitin.key", "data", "lang"):
            os.symlink(os.path.join(game_dir, x), os.path.join(self.tmp, x))
        os.mkdir(os.path.join(self.tmp, "out"))
        self.cache = {}

    def close(self):
        shutil.rmtree(self.tmp, ignore_errors=True)

    def path(self, name):
        """Path of NAME (e.g. KITLIST.2DA) in override/, else extracted; None if the game has none."""
        ov = os.path.join(self.dir, "override")
        for f in os.listdir(ov):
            if f.upper() == name.upper():
                return os.path.join(ov, f)
        out = os.path.join(self.tmp, "out", name.upper())
        if not os.path.exists(out):
            subprocess.run([WEIDU, "--game", ".", "--out", "out", "--biff-get", name.upper()],
                           cwd=self.tmp, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        return out if os.path.exists(out) else None

    def table(self, name):
        """(header, rows): header names the columns after the label; each row is [label, values...]."""
        if name not in self.cache:
            p = self.path(name + ".2DA")
            if p is None:
                self.cache[name] = None
            else:
                lines = open(p, encoding="latin1").read().splitlines()
                rows = [l.split() for l in lines[3:] if l.strip()]
                self.cache[name] = (lines[2].split(), rows)
        return self.cache[name]


def find_rows(rows, label):
    return [r for r in rows if r[0].upper() == label.upper()]


def col_index(header, label):
    return [i + 1 for i, h in enumerate(header) if h.upper() == label.upper()]


def num(text):
    return int(text, 0)


def check_tables(g):
    # KITLIST: one row, class 4, no unusable bits, own CLAB.
    h, rows = g.table("KITLIST")
    mine = [r for r in rows if r[1].upper() == KIT]
    if not mine:
        err("KITLIST.2DA has no %s row" % KIT)
        return
    if len(mine) > 1:
        err("KITLIST.2DA has %d %s rows" % (len(mine), KIT))
    k = dict(zip(["IDX"] + h, mine[0]))
    if num(k["CLASS"]) != 4:
        err("KITLIST.2DA %s CLASS is %s, want 4" % (KIT, k["CLASS"]))
    if num(k["UNUSABLE"]) != 0:
        err("KITLIST.2DA %s UNUSABLE is %s, want 0x00000000" % (KIT, k["UNUSABLE"]))
    if k["ABILITIES"].upper() != "EM#SCLAB":
        err("KITLIST.2DA %s ABILITIES is %s, want EM#SCLAB" % (KIT, k["ABILITIES"]))
    if num(k["KITIDS"]) != 0x4000 + int(k["IDX"]):
        err("KITLIST.2DA %s KITIDS %s is not 0x4000 + row %s" % (KIT, k["KITIDS"], k["IDX"]))

    # KITTABLE: not selectable at character creation (not by name, not by row number in any K_*.2DA).
    kh, krows = g.table("KITTABLE")
    if any(KIT in " ".join(r).upper() for r in krows):
        err("KITTABLE.2DA names %s" % KIT)
    for name in sorted({c.upper() for r in krows for c in r[1:] if c.upper().startswith("K_")}):
        t = g.table(name)
        if t and any(v == k["IDX"] for r in t[1] for v in r[1:]):
            err("%s.2DA lists the %s row number %s" % (name, KIT, k["IDX"]))

    # LUABBR / LUEMS: own HLA table.
    _, lrows = g.table("LUABBR")
    ab = find_rows(lrows, KIT)
    if len(ab) != 1 or ab[0][1:] != ["EMS"]:
        err("LUABBR.2DA needs exactly one row '%s EMS', has %r" % (KIT, ab))
    if g.path("LUEMS.2DA") is None:
        err("LUEMS.2DA is missing")

    # WEAPPROF: Scout column.
    h, rows = g.table("WEAPPROF")
    sc, th = col_index(h, KIT), col_index(h, "THIEF")
    if len(sc) != 1:
        err("WEAPPROF.2DA has %d %s columns" % (len(sc), KIT))
    else:
        sc, th = sc[0], th[0]
        want = {90: 2, 91: 2, 96: 2, 95: 2, 105: 2, 104: 2, 103: 1, 102: 1, 115: 1, 106: 1,
                107: 1, 114: 2, 113: 2, 112: 1, 111: 1}
        idc = col_index(h, "ID")[0]
        for r in rows:
            wid = int(r[idc])
            w = want.get(wid, int(r[th]))
            if int(r[sc]) != w:
                err("WEAPPROF.2DA row %s (%s) %s is %s, want %d" % (r[0], wid, KIT, r[sc], w))

    # BACKSTAB: x2 from level 1; level 0 as the Thief.
    h, rows = g.table("BACKSTAB")
    sr, tr = find_rows(rows, KIT), find_rows(rows, "THIEF")
    if len(sr) != 1:
        err("BACKSTAB.2DA has %d %s rows" % (len(sr), KIT))
    elif tr:
        want = [tr[0][1]] + ["2"] * (len(tr[0]) - 2)
        if sr[0][1:] != want:
            err("BACKSTAB.2DA %s row is %s, want level 0 as the Thief then all 2" % (KIT, " ".join(sr[0][1:])))

    # THIEFSKL: points as the Thief.
    _, rows = g.table("THIEFSKL")
    sr = find_rows(rows, KIT)
    if len(sr) != 1 or sr[0][1:] != ["40", "25"]:
        err("THIEFSKL.2DA needs exactly one row '%s 40 25', has %r" % (KIT, sr))

    # THIEFSCL: as the Thief, but no Pick Pockets and no Set Traps.
    h, rows = g.table("THIEFSCL")
    sc, th = col_index(h, KIT), col_index(h, "THIEF")
    if len(sc) != 1:
        err("THIEFSCL.2DA has %d %s columns" % (len(sc), KIT))
    else:
        sc, th = sc[0], th[0]
        for r in rows:
            w = "0" if r[0].upper() in ("PICK_POCKETS", "SET_TRAPS") else r[th]
            if r[sc] != w:
                err("THIEFSCL.2DA %s %s is %s, want %s" % (r[0], KIT, r[sc], w))

    # Every other EE table: one Scout row or column, equal to the Thief's.
    by_row = ["CLASWEAP", "ALIGNMNT", "DUALCLAS", "ABCLASRQ", "ABCLSMOD", "ABDCDSRQ", "ABDCSCRQ",
              "CLSRCREQ", "CLSWPBON", "HPCLASS", "NUMWSLOT", "TRAPLIMT", "SNEAKATT", "CRIPPSTR"]
    by_col = ["CLASCOLR", "CLASISKL", "CLASTHAC", "BDSTWEAP"]
    for name in by_row:
        t = g.table(name)
        if t is None:
            err("%s.2DA not found" % name)
            continue
        h, rows = t
        sr, tr = find_rows(rows, KIT), find_rows(rows, "THIEF")
        if len(sr) != 1:
            err("%s.2DA has %d %s rows, want 1" % (name, len(sr), KIT))
            continue
        want = list(tr[0][1:])
        if name == "ALIGNMNT":  # not evil: the three evil columns are 0
            for i, c in enumerate(h):
                if c.upper().endswith("_E"):
                    want[i] = "0"
        if sr[0][1:] != want:
            err("%s.2DA %s row is %s, want %s" % (name, KIT, " ".join(sr[0][1:]), " ".join(want)))
    # 25STWEAP.2DA (starting equipment) gets an all-"*" column from ADD_KIT: no item is given.
    t = g.table("25STWEAP")
    if t is not None:
        sc = col_index(t[0], KIT)
        if len(sc) != 1:
            err("25STWEAP.2DA has %d %s columns, want 1" % (len(sc), KIT))
        elif any(r[sc[0]] != "*" for r in t[1]):
            err("25STWEAP.2DA %s column gives starting equipment, want all *" % KIT)
    for name in by_col:
        t = g.table(name)
        if t is None:
            if name != "BDSTWEAP":  # Siege of Dragonspear's table: not every game has it
                err("%s.2DA not found" % name)
            continue
        h, rows = t
        sc, th = col_index(h, KIT), col_index(h, "THIEF")
        if len(sc) != 1:
            err("%s.2DA has %d %s columns, want 1" % (name, len(sc), KIT))
            continue
        for r in rows:
            if r[sc[0]] != r[th[0]]:
                err("%s.2DA %s %s is %s, the Thief's is %s" % (name, r[0], KIT, r[sc[0]], r[th[0]]))


def main(argv):
    if len(argv) != 3 or argv[1] not in ("tables",):
        print(__doc__, file=sys.stderr)
        return 2
    g = Game(argv[2])
    try:
        if argv[1] == "tables":
            check_tables(g)
    finally:
        g.close()
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
