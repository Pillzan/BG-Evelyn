#!/usr/bin/env python3
"""Checks of the hidden Scout kit (EM#SCOUT) in an installed game folder.

Usage: scout_check.py SUBCOMMAND GAME_DIR

Subcommands: tables, clab, spells, kit, bows; and text REPO_DIR (no game needed).
Only the game folder is read. A 2DA is taken from override/ when it is there,
else extracted from the game's biffs into a temporary folder (WeiDU --biff-get).
Prints "check: <reason>" for each failure and exits 1; exit 0 when all pass.
"""
import glob
import os
import re
import shutil
import struct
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


def need(g, name):
    """The table NAME, or None after reporting that the game has none."""
    t = g.table(name)
    if t is None:
        err("%s.2DA not found" % name)
    return t


def thief(rows, name):
    """The THIEF row of a table's rows, or None after reporting that it has none."""
    tr = find_rows(rows, "THIEF")
    if not tr:
        err("%s.2DA has no THIEF row" % name)
        return None
    return tr[0]


def thief_col(header, name):
    """Column number of THIEF in a header, or None after reporting that it has none."""
    th = col_index(header, "THIEF")
    if not th:
        err("%s.2DA has no THIEF column" % name)
        return None
    return th[0]


def check_tables(g):
    # KITLIST: one row, class 4, no unusable bits, own CLAB.
    t = need(g, "KITLIST")
    if t is None:
        return
    h, rows = t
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
    t = need(g, "KITTABLE")
    krows = t[1] if t else []
    if any(KIT in " ".join(r).upper() for r in krows):
        err("KITTABLE.2DA names %s" % KIT)
    for name in sorted({c.upper() for r in krows for c in r[1:] if c.upper().startswith("K_")}):
        t = g.table(name)
        if t and any(v == k["IDX"] for r in t[1] for v in r[1:]):
            err("%s.2DA lists the %s row number %s" % (name, KIT, k["IDX"]))

    # LUABBR / LUEMS: own HLA table.
    t = need(g, "LUABBR")
    if t:
        ab = find_rows(t[1], KIT)
        if len(ab) != 1 or ab[0][1:] != ["EMS"]:
            err("LUABBR.2DA needs exactly one row '%s EMS', has %r" % (KIT, ab))
    if g.path("LUEMS.2DA") is None:
        err("LUEMS.2DA is missing")

    # WEAPPROF: Scout column.
    t = need(g, "WEAPPROF")
    h, rows = t if t else ([], [])
    sc = col_index(h, KIT)
    th = thief_col(h, "WEAPPROF") if t else None
    if t and len(sc) != 1:
        err("WEAPPROF.2DA has %d %s columns" % (len(sc), KIT))
    elif t and th is not None:
        sc = sc[0]
        want = {90: 2, 91: 2, 96: 2, 95: 2, 105: 2, 104: 2, 103: 1, 102: 1, 115: 1, 106: 1,
                107: 1, 114: 2, 113: 2, 112: 1, 111: 1}
        idc = col_index(h, "ID")
        if not idc:
            err("WEAPPROF.2DA has no ID column")
            rows = []
        else:
            idc = idc[0]
        for r in rows:
            wid = int(r[idc])
            w = want.get(wid, int(r[th]))
            if int(r[sc]) != w:
                err("WEAPPROF.2DA row %s (%s) %s is %s, want %d" % (r[0], wid, KIT, r[sc], w))

    # BACKSTAB: x2 from level 1; level 0 as the Thief.
    t = need(g, "BACKSTAB")
    h, rows = t if t else ([], [])
    sr = find_rows(rows, KIT)
    tr = thief(rows, "BACKSTAB") if t else None
    if t and len(sr) != 1:
        err("BACKSTAB.2DA has %d %s rows" % (len(sr), KIT))
    elif tr:
        want = [tr[1]] + ["2"] * (len(tr) - 2)
        if sr[0][1:] != want:
            err("BACKSTAB.2DA %s row is %s, want level 0 as the Thief then all 2" % (KIT, " ".join(sr[0][1:])))

    # THIEFSKL: points as the Thief.
    t = need(g, "THIEFSKL")
    if t:
        sr = find_rows(t[1], KIT)
        if len(sr) != 1 or sr[0][1:] != ["40", "25"]:
            err("THIEFSKL.2DA needs exactly one row '%s 40 25', has %r" % (KIT, sr))

    # THIEFSCL: as the Thief, but no Pick Pockets and no Set Traps.
    t = need(g, "THIEFSCL")
    h, rows = t if t else ([], [])
    sc = col_index(h, KIT)
    th = thief_col(h, "THIEFSCL") if t else None
    if t and len(sc) != 1:
        err("THIEFSCL.2DA has %d %s columns" % (len(sc), KIT))
    elif t and th is not None:
        sc = sc[0]
        for r in rows:
            w = "0" if r[0].upper() in ("PICK_POCKETS", "SET_TRAPS") else r[th]
            if r[sc] != w:
                err("THIEFSCL.2DA %s %s is %s, want %s" % (r[0], KIT, r[sc], w))

    # CLASTEXT / BGCLATXT / SODCLTXT (kit names and help, where the game has the table): one Scout row
    # modelled on the Swashbuckler's, with the kit's own strings and its KITLIST row number as KITID.
    for name in ("CLASTEXT", "BGCLATXT", "SODCLTXT"):
        tt = g.table(name)
        if tt is None:
            continue
        th_, trows = tt
        sw = find_rows(trows, "SWASHBUCKLER")
        sr = find_rows(trows, KIT)
        if len(sr) != 1:
            err("%s.2DA has %d %s rows, want 1" % (name, len(sr), KIT))
            continue
        if not sw:
            err("%s.2DA has no SWASHBUCKLER row" % name)
            continue
        got = dict(zip(th_, sr[0][1:]))
        base = dict(zip(th_, sw[0][1:]))
        want = dict(base)
        want.update(KITID=k["IDX"], LOWER=k["LOWER"], MIXED=k["MIXED"], DESCSTR=k["HELP"])
        if got != want:
            err("%s.2DA %s row is %s, want %s" % (name, KIT, " ".join(sr[0][1:]), " ".join(want[c] for c in th_)))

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
        sr = find_rows(rows, KIT)
        if len(sr) != 1:
            err("%s.2DA has %d %s rows, want 1" % (name, len(sr), KIT))
            continue
        tr = thief(rows, name)
        if tr is None:
            continue
        want = list(tr[1:])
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
        sc = col_index(h, KIT)
        if len(sc) != 1:
            err("%s.2DA has %d %s columns, want 1" % (name, len(sc), KIT))
            continue
        th = thief_col(h, name)
        if th is None:
            continue
        for r in rows:
            if r[sc[0]] != r[th]:
                err("%s.2DA %s %s is %s, the Thief's is %s" % (name, r[0], KIT, r[sc[0]], r[th]))


# Levels at which the Scout's CLAB grants each ability (the draft's level progression).
CLAB_WANT = {
    "AP_EM#SC01": [1],
    "GA_EM#SC02": [1, 9, 17, 25, 33],
    "AP_EM#SC03": [4],
    "GA_EM#SC04": [6, 14, 22, 30, 38],
    "AP_EM#SC05": [10],
    "GA_EM#SC06": [15],
    "AP_EM#SC07": [20],
}
# The thief HLAs the Scout keeps (Evasion, Greater Evasion, Use Any Item, Avoid Death, Alchemy,
# Scribe Scrolls) and the four it loses (Assassination, Set Spike/Time/Exploding Trap).
HLA_KEEP = ["GA_SPCL913", "GA_SPCL914", "AP_SPCL915", "GA_SPCL917", "GA_SPCL918", "GA_SPCL919"]
HLA_DROP = ["GA_SPCL910", "GA_SPCL911", "GA_SPCL912", "GA_SPCL916"]
HLA_OWN = ["GA_EM#SC08", "GA_EM#SC09"]


def check_clab(g):
    t = need(g, "EM#SCLAB")
    if t is None:
        return
    header, rows = t
    at = {}  # ability -> levels
    for r in rows:
        for i, v in enumerate(r[1:]):
            if v != "****" and v != "*":
                at.setdefault(v.upper(), []).append(int(header[i]))
    for ab, levels in CLAB_WANT.items():
        got = sorted(at.get(ab.upper(), []))
        if not got:
            err("EM#SCLAB.2DA has no %s at level %d" % (ab, levels[0]))
        elif got != levels:
            err("EM#SCLAB.2DA has %s at levels %s, want %s" % (ab, got, levels))
    for ab in at:
        if ab == "GA_SPCL412":
            err("EM#SCLAB.2DA still has GA_SPCL412 (Set Snare)")
        elif ab not in {k.upper() for k in CLAB_WANT}:
            err("EM#SCLAB.2DA has the unexpected ability %s" % ab)

    # LUEMS: the allowed thief HLAs unchanged from LUTH0, plus the Scout's two.
    own = need(g, "LUEMS")
    th = need(g, "LUTH0")
    if own is None or th is None:
        return
    oh, orows = own
    hh, hrows = th
    if oh != hh:
        err("LUEMS.2DA columns %s differ from LUTH0.2DA's %s" % (oh, hh))
        return
    ab_col = [h.upper() for h in hh].index("ABILITY") + 1
    have = {r[ab_col].upper(): r for r in orows if r[ab_col] != "*"}
    vanilla = {r[ab_col].upper(): r for r in hrows if r[ab_col] != "*"}
    for name in HLA_KEEP:
        if name.upper() not in have:
            err("LUEMS.2DA lacks %s" % name)
        elif name.upper() in vanilla:
            want = vanilla[name.upper()][1:]
            if have[name.upper()][1:] != want:
                err("LUEMS.2DA %s is %s, LUTH0.2DA has %s" % (name, have[name.upper()][1:], want))
    for name in HLA_DROP:
        if name.upper() in have:
            err("LUEMS.2DA still has %s" % name)
    for name in HLA_OWN:
        if name.upper() not in have:
            err("LUEMS.2DA lacks %s" % name)
    allowed = {n.upper() for n in HLA_KEEP + HLA_OWN}
    for name in have:
        if name not in allowed and name not in {n.upper() for n in HLA_DROP}:
            err("LUEMS.2DA has the unexpected ability %s" % name)
    if len(have) != len(HLA_KEEP) + len(HLA_OWN):
        err("LUEMS.2DA has %d abilities, want %d" % (len(have), len(HLA_KEEP) + len(HLA_OWN)))


# Effects of each spell: (kind, seconds, [(opcode, parameter1, parameter2)]). Kind AP is permanent
# (timing 9), GA is limited (timing 0, SECONDS long). AC is a plain bonus: opcode 0 with +N and
# parameter 2 = 0, as on the vanilla RING06.ITM (+1) and CLCK01.ITM (+1); attacks per round +1/2 is
# key 6 and +1 is key 1, both cumulative (type 0), so they add to Haste.
# Opcode 92 (Pick Pockets) and 277 (Set Traps) with parameter 2 = 1 set the skill to 0 (flat value).
# Opcode 142 shows a portrait icon (parameter 2 = STATES.BAM / STATDESC.2DA number): 38 Haste,
# 82 Called Shot, 62 Iron Skins, 84 Offensive Spin, 57 Perception.
SAVES = [33, 34, 35, 36, 37]
SPELLS = {
    "EM#SC01": ("AP", 0, [(91, 15, 0), (90, 10, 0), (59, 10, 0), (275, 10, 0), (92, 0, 1), (277, 0, 1)]),
    "EM#SC02": ("GA", 18, [(126, 150, 5), (0, 2, 0), (142, 0, 38)]),
    "EM#SC03": ("AP", 0, [(91, 10, 0), (276, 15, 0), (36, 1, 0)]),
    "EM#SC04": ("GA", 18, [(54, 3, 0), (73, 2, 0), (142, 0, 82)]),
    "EM#SC05": ("AP", 0, [(1, 6, 0), (0, 1, 0)]),
    "EM#SC06": ("GA", 30, [(0, 3, 0)] + [(o, 3, 0) for o in SAVES] + [(86, 20, 0), (87, 20, 0), (88, 20, 0), (89, 20, 0), (142, 0, 62)]),
    "EM#SC07": ("AP", 0, [(1, 6, 0), (54, 1, 0), (0, 1, 0)]),
    "EM#SC08": ("GA", 30, [(54, 2, 0), (1, 1, 0), (0, 2, 0), (142, 0, 84)]),
    "EM#SC09": ("GA", 30, [(292, 0, 1), (101, 0, 74), (142, 0, 57)] + [(o, 4, 0) for o in SAVES]),
}


def read_spl(path):
    """(header type, ability count, [(opcode, p1, p2, timing, duration)]) of an SPL V1 file."""
    d = open(path, "rb").read()
    if d[:8] != b"SPL V1  ":
        return None
    typ, = struct.unpack("<H", d[0x1c:0x1e])
    abil_off, abil_n, fx_off = struct.unpack("<IHI", d[0x64:0x6e])
    fx = []
    for i in range((len(d) - fx_off) // 48):
        e = d[fx_off + 48 * i:fx_off + 48 * i + 48]
        op, tgt, pw, p1, p2, tm, rd, dur = struct.unpack("<HBBiiBBI", e[:18])
        fx.append((op, p1, p2, tm, dur))
    target = struct.unpack("<H", d[abil_off + 12:abil_off + 14])[0] if abil_n else None
    strs = struct.unpack("<IIII", d[0x08:0x10] + d[0x50:0x58])  # name, identified name, description (both)
    icons = (d[0x3a:0x42], d[abil_off + 4:abil_off + 12] if abil_n else b"")
    return typ, abil_n, target, fx, strs, icons


def check_spells(g):
    for res, (kind, secs, want) in SPELLS.items():
        p = g.path(res + ".SPL")
        if p is None or not os.path.exists(p):
            err("%s.SPL is missing" % res)
            continue
        spl = read_spl(p)
        if spl is None:
            err("%s.SPL is not an SPL V1 file" % res)
            continue
        typ, abil_n, target, fx, strs, icons = spl
        n = int(res[-1])
        if len(set((strs[0], strs[1]))) != 1 or strs[0] in (0xFFFFFFFF, 63992, 9999999):
            err("%s.SPL name strrefs %d, %d are not its own text" % (res, strs[0], strs[1]))
        if len(set((strs[2], strs[3]))) != 1 or strs[2] in (0xFFFFFFFF, 70400, 9999999):
            err("%s.SPL description strrefs %d, %d are not its own text" % (res, strs[2], strs[3]))
        for ic in icons:
            if ic.rstrip(b"\0")[:2].upper() not in (b"SP",) or ic.rstrip(b"\0")[-1:].upper() not in (b"B", b"C"):
                err("%s.SPL icon %r is not a vanilla spell icon" % (res, ic))
        if typ != 4:
            err("%s.SPL type is %d, want 4 (innate)" % (res, typ))
        if abil_n != 1 or target != 5:
            err("%s.SPL needs one ability aimed at the caster (5), has %d aimed at %s" % (res, abil_n, target))
        timing = 9 if kind == "AP" else 0
        for op, p1, p2 in want:
            got = [e for e in fx if e[:3] == (op, p1, p2)]
            if len(got) != 1:
                err("%s.SPL has %d effects opcode %d (%d, %d), want 1" % (res, len(got), op, p1, p2))
                continue
            if got[0][3] != timing:
                err("%s.SPL opcode %d has timing %d, want %d" % (res, op, got[0][3], timing))
            if kind == "GA" and got[0][4] != secs:
                err("%s.SPL opcode %d lasts %d s, want %d" % (res, op, got[0][4], secs))
        if len(fx) != len(want):
            err("%s.SPL has %d effects, want %d" % (res, len(fx), len(want)))


def check_kit(g):
    """The CRE's kit (0x244, high word first) is 0x4000 + the KITLIST.2DA row of EM#SCOUT."""
    t = need(g, "KITLIST")
    if t is None:
        return
    mine = [r for r in t[1] if r[1].upper() == KIT]
    if len(mine) != 1:
        err("KITLIST.2DA has %d %s rows, want 1" % (len(mine), KIT))
        return
    want = 0x4000 + int(mine[0][0])
    p = g.path("EM#EVELY.CRE")
    if p is None:
        err("EM#EVELY.CRE not found")
        return
    d = open(p, "rb").read()
    got, = struct.unpack_from("<I", d, 0x244)
    if got != want << 16:
        err("EM#EVELY.CRE kit at 0x244 is 0x%08x, want 0x%08x (0x%04x high word first)" % (got, want << 16, want))


THIEF_BIT = 0x00400000
RANGER_BIT = 0x00200000


def item_flags(path):
    d = open(path, "rb").read()
    return d, struct.unpack_from("<I", d, 0x1e)[0]


def check_bows(g):
    """Her two bows: Thief bit clear, the other usability bits as BOW03.ITM's (the Ranger bit may differ),
    opcode 319 (power 1, parameter 2 = 11, resource EM#EVELY) still on the item."""
    base = g.path("BOW03.ITM")
    if base is None:
        err("BOW03.ITM not found")
        return
    _, base_flags = item_flags(base)
    for res in ("EM#BOW", "EM#BOW2"):
        p = g.path(res + ".ITM")
        if p is None or not os.path.exists(p):
            err("%s.ITM not found" % res)
            continue
        d, flags = item_flags(p)
        if flags & THIEF_BIT:
            err("%s.ITM is unusable by Thieves (flags 0x%08x)" % (res, flags))
        if (flags ^ base_flags) & ~(THIEF_BIT | RANGER_BIT) & 0xFFFFFFFF:
            err("%s.ITM usability flags 0x%08x differ from BOW03.ITM's 0x%08x beyond the Thief and Ranger bits" % (res, flags, base_flags))
        foff, = struct.unpack_from("<I", d, 0x6a)
        first, count = struct.unpack_from("<HH", d, 0x6e)
        found = False
        for i in range(first, first + count):
            o = foff + i * 0x30
            op, _tgt, power = struct.unpack_from("<HBB", d, o)
            p2, = struct.unpack_from("<i", d, o + 8)
            if op == 319 and power == 1 and p2 == 11 and d[o + 0x14:o + 0x1c].split(b"\0", 1)[0].upper() == b"EM#EVELY":
                found = True
        if not found:
            err("%s.ITM has no equipping opcode 319 (power 1, parameter 2 = 11) naming EM#EVELY" % res)


# Strings in EM_Evelyn/tra/english/*.tra that may still say "ranger". Each number
# is a reviewed decision; Evelyn is a Scout now, so none is allowed so far.
# bg1_mature.tra is local only (gitignored) and not checked.
RANGER_ALLOWED = set()


def check_text(repo):
    """No string says "ranger" unless its number is in RANGER_ALLOWED."""
    word = re.compile(r"\brangers?\b", re.I)
    files = sorted(glob.glob(os.path.join(repo, "EM_Evelyn", "tra", "english", "*.tra")))
    if not files:
        err("no .tra files under %s" % repo)
    for f in files:
        if os.path.basename(f) == "bg1_mature.tra":
            continue
        num = None  # number of the string the current line belongs to
        for line in open(f, encoding="utf-8").read().splitlines():
            m = re.match(r"@(\d+)\s*=", line)
            if m:
                num = int(m.group(1))
            if num is not None and word.search(line) and num not in RANGER_ALLOWED:
                err("@%s in %s says ranger" % (num, os.path.basename(f)))


def main(argv):
    if len(argv) != 3 or argv[1] not in ("tables", "clab", "spells", "kit", "bows", "text"):
        print(__doc__, file=sys.stderr)
        return 2
    if argv[1] == "text":
        check_text(argv[2])
        return 1 if bad else 0
    g = Game(argv[2])
    try:
        if argv[1] == "tables":
            check_tables(g)
        elif argv[1] == "clab":
            check_clab(g)
        elif argv[1] == "spells":
            check_spells(g)
        elif argv[1] == "kit":
            check_kit(g)
        else:
            check_bows(g)
    finally:
        g.close()
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
