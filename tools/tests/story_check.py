#!/usr/bin/env python3
"""Checks of Evelyn's BG1 story quest, "Tracks the Wrong Way" (v0.3.0).

Usage: story_check.py OVERRIDE_DIR DIALOG_TLK MOD_DIR [DECOMPILED_DIR MODE]

OVERRIDE_DIR is the installed game's override folder, DIALOG_TLK its
lang/en_US/dialog.tlk, MOD_DIR the repository's EM_Evelyn folder. Each task of
the quest adds a named check function and calls it from main().

check_creatures (Task 1): the quest creatures and items exist with the right
fields, names come from tra/english/bg1_story.tra, and lib/config.tpa holds a
complete set of quest points.

check_driver (Task 2, needs DECOMPILED_DIR with EM#EVELY.baf and EM#EVELJ.d and
MODE present/absent, the state of component 1): the EM#QTalk start block sits
above every ordinary talk block, EM#EVELJ has one start state per EM#QTalk value
1, 2, 3 that comes before every other start state, and (component 1 present)
every block of mature.baf waits for EM#QTalk 0.
"""
import os
import re
import struct
import sys

bad = 0


def err(msg):
    global bad
    bad += 1
    print("story_check: " + msg)


def need(path):
    if not os.path.isfile(path):
        err("missing " + os.path.basename(path))
        return None
    with open(path, "rb") as fh:
        return fh.read()


def cstr(d, off, n):
    return d[off:off + n].split(b"\0", 1)[0].decode("latin-1")


def u8(d, o):
    return d[o]


def u16(d, o):
    return struct.unpack_from("<H", d, o)[0]


def u32(d, o):
    return struct.unpack_from("<I", d, o)[0]


def tlk_loader(path):
    with open(path, "rb") as fh:
        d = fh.read()
    count, base = struct.unpack_from("<II", d, 10)

    def get(i):
        if i < 0 or i >= count:
            return None
        _t, _s, _v, _p, off, ln = struct.unpack_from("<H8sIIII", d, 18 + 26 * i)
        return d[base + off:base + off + ln].decode("latin-1").replace("\r\n", "\n")
    return get


def tra_loader(path):
    if not os.path.isfile(path):
        err("missing tra/english/bg1_story.tra")
        return {}
    with open(path, encoding="utf-8") as fh:
        text = fh.read()
    out = {}
    for m in re.finditer(r"^@(\d+)\s*=\s*~(.*?)~", text, re.S | re.M):
        out[int(m.group(1))] = m.group(2).replace("\r\n", "\n")
    return out


# CRE: (resource, name tra number, script name, override script, dialogue)
CREATURES = {
    "EM#JORAM": 2000, "EM#GRATH": 2001, "EM#GDOG": 2002,
    "EM#TESSA": 2003, "EM#TESS2": 2004, "EM#TESS3": 2005,
    "EM#QS1": 2006, "EM#QA1": 2007, "EM#QS2": 2006, "EM#QA2": 2007,
    "EM#QRLD": 2008, "EM#QS3": 2006, "EM#QA3": 2007, "EM#QFIST": 2009,
}
# Raiders: resource -> (script name = death variable of its fight, level range)
RAIDERS = {
    "EM#QS1": ("EM#QF1", (3, 3)), "EM#QA1": ("EM#QF1", (3, 3)),
    "EM#QS2": ("EM#QF2", (4, 5)), "EM#QA2": ("EM#QF2", (4, 5)), "EM#QRLD": ("EM#QF2", (5, 5)),
    "EM#QS3": ("EM#QF3", (5, 6)), "EM#QA3": ("EM#QF3", (5, 6)),
}
ITEM_NAMES = {"EM#BOW2": (2010, 2011), "EM#ORDER": (2012, 2013)}

PLACES = {  # place -> (area, who)
    "joram": ("BG3300", [None]),
    "farm": ("BG2800", ["r1", "r2", "r3", "r4", "joram"]),
    "camp": ("BG2900", ["grath", "dog1", "dog2", "tess1", "tess2", "tess3",
                        "r1", "r2", "r3", "r4", "r5", "r6", "joram"]),
    "cave": ("BG3802", ["r1", "r2", "r3", "r4", "r5", "r6", "joram"]),
    "close": ("BG3300", ["grath", "tess1", "tess2", "tess3", "fist"]),
}
AREA_SIZE = {"BG3300": (5120, 3840), "BG2800": (5120, 3840), "BG2900": (5120, 3840), "BG3802": (640, 516)}


def cre(ov, name):
    d = need(os.path.join(ov, name + ".CRE"))
    if d is not None and d[:8] != b"CRE V1.0":
        err(name + ".CRE is not a CRE V1.0 file")
        return None
    return d


def cre_items(d):
    off, n = u32(d, 0x2bc), u32(d, 0x2c0)
    return [cstr(d, off + 20 * i, 8) for i in range(n)]


def check_creatures(ov, tlk, mod):
    get = tlk_loader(tlk)
    tra = tra_loader(os.path.join(mod, "tra", "english", "bg1_story.tra"))
    for name, num in CREATURES.items():
        d = cre(ov, name)
        if d is None:
            continue
        want = tra.get(num)
        if want is None:
            err("bg1_story.tra has no @%d for %s" % (num, name))
        for off in (0x08, 0x0c):
            ref = u32(d, off)
            if get(ref) != want:
                err("%s.CRE name strref at 0x%x does not say @%d of bg1_story.tra" % (name, off, num))
        if u8(d, 0x270) != 128:
            err("%s is not NEUTRAL (ea 128)" % name)
        if cstr(d, 0x280, 32) != {"EM#JORAM": "EM#JORAM"}.get(name, RAIDERS.get(name, (name,))[0]):
            err("%s has script name %s" % (name, cstr(d, 0x280, 32)))
    j = cre(ov, "EM#JORAM")
    if j is not None:
        if cstr(j, 0x2cc, 8) != "EM#JORAM":
            err("EM#JORAM has dialogue %s" % cstr(j, 0x2cc, 8))
        if u8(j, 0x273) != 2 or u8(j, 0x234) != 6 or u8(j, 0x272) != 1:
            err("EM#JORAM is not a level 6 human fighter")
    g = cre(ov, "EM#GRATH")
    if g is not None:
        if u8(g, 0x272) != 7:
            err("EM#GRATH is not a half-orc (race 7)")
        if u8(g, 0x273) != 2 or u8(g, 0x234) != 5:
            err("EM#GRATH is not a level 5 fighter")
        if cstr(g, 0x2cc, 8) != "EM#GRATH":
            err("EM#GRATH has dialogue %s" % cstr(g, 0x2cc, 8))
    dog = cre(ov, "EM#GDOG")
    if dog is not None and u32(dog, 0x28) != 0x7401:
        err("EM#GDOG is not the vanilla war dog animation (0x7401)")
    t = cre(ov, "EM#TESSA")
    if t is not None and cstr(t, 0x2cc, 8) != "EM#TESSA":
        err("EM#TESSA has dialogue %s" % cstr(t, 0x2cc, 8))
    for name in ("EM#TESSA", "EM#TESS2", "EM#TESS3"):
        d = cre(ov, name)
        if d is not None and u8(d, 0x273) != 155:
            err("%s is not INNOCENT (class 155)" % name)
    for name, (script, (lo, hi)) in RAIDERS.items():
        d = cre(ov, name)
        if d is None:
            continue
        if cstr(d, 0x248, 8) != "EM#QFOE":
            err("%s has override script %s, want EM#QFOE" % (name, cstr(d, 0x248, 8)))
        if cstr(d, 0x280, 32) != script:
            err("%s has script name %s, want %s" % (name, cstr(d, 0x280, 32), script))
        if not lo <= u8(d, 0x234) <= hi:
            err("%s is level %d, want %d to %d" % (name, u8(d, 0x234), lo, hi))
    q1, q3 = cre(ov, "EM#QS1"), cre(ov, "EM#QS3")
    if q1 is not None and q3 is not None and not u8(q1, 0x234) < u8(q3, 0x234):
        err("the farm raiders are not weaker than the cave raiders")
    ld = cre(ov, "EM#QRLD")
    if ld is not None and "EM#ORDER" not in cre_items(ld):
        err("EM#QRLD does not carry EM#ORDER")
    need(os.path.join(ov, "EM#QFOE.BCS"))
    check_items(ov, get, tra)
    check_points(mod)


def abilities(d):
    off, n = u32(d, 0x64), u16(d, 0x68)
    return [off + 0x38 * i for i in range(n)]


def check_items(ov, get, tra):
    for name, (n_ref, d_ref) in ITEM_NAMES.items():
        d = need(os.path.join(ov, name + ".ITM"))
        if d is None:
            continue
        for off, num in ((0x08, n_ref), (0x0c, n_ref), (0x50, d_ref), (0x54, d_ref)):
            if tra.get(num) is None:
                err("bg1_story.tra has no @%d for %s" % (num, name))
            elif get(u32(d, off)) != tra[num]:
                err("%s.ITM text at 0x%x does not say @%d of bg1_story.tra" % (name, off, num))
    b2 = need(os.path.join(ov, "EM#BOW2.ITM"))
    b1 = need(os.path.join(ov, "EM#BOW.ITM"))
    if b2 is None or b1 is None:
        return
    if u16(b2, 0x1c) != 0x0f:
        err("EM#BOW2 is not a bow (category 0x0f)")
    if u32(b2, 0x60) != 1:
        err("EM#BOW2 enchantment is %d, want 1" % u32(b2, 0x60))
    if not u32(b2, 0x18) & 0x40:
        err("EM#BOW2 is not flagged magical")
    if u32(b1, 0x60) != 0:
        err("EM#BOW changed (enchantment %d)" % u32(b1, 0x60))
    ab, ab1 = abilities(b2), abilities(b1)
    if not ab or len(ab) != len(ab1):
        err("EM#BOW2 has %d abilities, EM#BOW %d" % (len(ab), len(ab1)))
    # Ability fields: THAC0 bonus word at 0x14, dice thrown byte at 0x18, damage
    # bonus word at 0x1a, feature count word at 0x1e. Only the two bonuses change.
    for a, a1 in zip(ab, ab1):
        if struct.unpack_from("<h", b2, a + 0x14)[0] != 2:
            err("EM#BOW2 ability THAC0 bonus is not 2")
        if struct.unpack_from("<h", b2, a + 0x1a)[0] != 2:
            err("EM#BOW2 ability damage bonus is not 2")
        if b2[a + 0x18] != b1[a1 + 0x18]:
            err("EM#BOW2 ability dice thrown differs from EM#BOW")
        if u16(b2, a + 0x1e) != u16(b1, a1 + 0x1e):
            err("EM#BOW2 ability feature count differs from EM#BOW")
    # Opcode 319 (item usability by script name, parameter 2 = 11) for EM#EVELY, as EM#BOW.
    # An item's feature block (0x30 bytes): opcode short at 0, parameter 2 at 8, resource at 0x14.
    fx_off, eq_first, eq_n = u32(b2, 0x6a), u16(b2, 0x6e), u16(b2, 0x70)
    found = False
    for i in range(eq_first, eq_first + eq_n):
        e = fx_off + 0x30 * i
        if u16(b2, e) == 319 and u32(b2, e + 0x08) == 11 and cstr(b2, e + 0x14, 8).upper() == "EM#EVELY":
            found = True
    if not found:
        err("EM#BOW2 has lost the opcode 319 restriction to EM#EVELY")


def check_points(mod):
    path = os.path.join(mod, "lib", "config.tpa")
    with open(path, encoding="utf-8") as fh:
        text = fh.read()
    vals = {}
    for m in re.finditer(r"^OUTER_SET\s+(em_q_\w+)\s*=\s*(\d+)", text, re.M):
        vals[m.group(1)] = int(m.group(2))
    areas = dict(re.findall(r"^OUTER_SPRINT\s+(em_q_\w+_area)\s+~(\w+)~", text, re.M))
    for place, (area, whos) in PLACES.items():
        if areas.get("em_q_%s_area" % place) != area:
            err("config.tpa: em_q_%s_area is not %s" % (place, area))
        for who in whos:
            stem = "em_q_%s" % place if who is None else "em_q_%s_%s" % (place, who)
            for suf in ("x", "y", "face"):
                if stem + "_" + suf not in vals:
                    err("config.tpa: %s_%s is not set" % (stem, suf))
            if stem + "_x" in vals and stem + "_y" in vals:
                w, h = AREA_SIZE[area]
                if not (0 < vals[stem + "_x"] < w and 0 < vals[stem + "_y"] < h):
                    err("config.tpa: %s is outside %s" % (stem, area))
            f = vals.get(stem + "_face")
            if f is not None and not 0 <= f <= 15:
                err("config.tpa: %s_face %d is not a DIR.IDS number" % (stem, f))
    # No two points of one place share a spot.
    for place, (area, whos) in PLACES.items():
        seen = {}
        for who in whos:
            stem = "em_q_%s" % place if who is None else "em_q_%s_%s" % (place, who)
            p = (vals.get(stem + "_x"), vals.get(stem + "_y"))
            if p in seen:
                err("config.tpa: %s and %s share the point %s" % (stem, seen[p], p))
            seen[p] = stem


def blocks_of(text):
    """Script blocks (IF ... END) of a decompiled BAF, whitespace squashed, in file order."""
    return [re.sub(r"\s+", "", m.group(0)) for m in re.finditer(r"^IF\b.*?^END\b", text, re.S | re.M)]


def check_driver(decomp, mode):
    path = os.path.join(decomp, "EM#EVELY.baf")
    if not os.path.isfile(path):
        err("no decompiled EM#EVELY.baf in " + decomp)
        return
    blocks = blocks_of(open(path, encoding="latin-1").read())
    # The driver: starts the dialogue on EM#QTalk above 0.
    drivers = [i for i, b in enumerate(blocks) if 'GlobalGT("EM#QTalk","GLOBAL",0)' in b and "StartDialog" in b]
    if len(drivers) != 1:
        err("EM#EVELY.baf has %d EM#QTalk start blocks, want 1" % len(drivers))
    else:
        b = blocks[drivers[0]]
        for need in ('InParty(Myself)', 'GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)',
                     'IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)',
                     '!StateCheck(Myself,STATE_SLEEPING)', 'CombatCounter(0)', '!See([ENEMY])',
                     'OR(2)!Global("ED#ElaraTalk9","GLOBAL",1)!IsValidForPartyDialogue("ED#ELARA")',
                     'OR(2)!Global("IS#Talk9","GLOBAL",1)!IsValidForPartyDialogue("IS#ISOL")'):
            if need not in b:
                err("EM#QTalk start block lacks " + need)
        # An ordinary talk block raises or starts a talk on EM#Talk (not the quest's, not component 1's,
        # not a world comment); the driver must come before the first one.
        for i, o in enumerate(blocks):
            if i == drivers[0]:
                continue
            ordinary = ('IncrementGlobal("EM#Talk"' in o or "Global(\"EM#Talk\",\"GLOBAL\"" in o) \
                and not any(k in o for k in ("EM#QTalk", "EM#Mature", "EM#Scene", "EM#W"))
            if ordinary and i < drivers[0]:
                err("an ordinary talk block (number %d) is above the EM#QTalk start block (number %d)" % (i + 1, drivers[0] + 1))
                break
        else:
            if not any(("EM#Talk" in o and "StartDialog" in o) for o in blocks):
                err("found no ordinary talk start block to compare the EM#QTalk block with")
    # The dialogue: one start state per value, each before every other start state.
    dpath = os.path.join(decomp, "EM#EVELJ.d")
    if not os.path.isfile(dpath):
        err("no decompiled EM#EVELJ.d in " + decomp)
        return
    # Start states: the states with a non-empty trigger. The decompiler prints the real position in
    # the dialogue's trigger table as WEIGHT (the engine tries the lowest first); where it prints none,
    # the state's own number is its position.
    text = re.sub(r"/\*.*?\*/", "", open(dpath, encoding="latin-1").read(), flags=re.S)
    starts = []
    for m in re.finditer(r"IF\s+(?:WEIGHT\s+#(?P<w>-?\d+)\s*)?~(?P<trig>[^~]*)~\s+THEN\s+BEGIN\s+(?P<label>\S+)", text):
        trig = re.sub(r"\s+", "", m.group("trig"))
        if not trig:
            continue
        w = int(m.group("w")) if m.group("w") is not None else int(m.group("label")) if m.group("label").isdigit() else 0
        starts.append((w, trig, m.group("label")))
    qw = {}
    for v in (1, 2, 3):
        pat = 'Global("EM#QTalk","GLOBAL",%d)' % v
        hits = [x for x in starts if pat in x[1]]
        if len(hits) != 1:
            err("EM#EVELJ has %d start states for EM#QTalk %d, want 1" % (len(hits), v))
            continue
        qw[v] = hits[0][0]
        for g in ('GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)'):
            if g not in hits[0][1]:
                err("EM#QTalk %d start state lacks %s" % (v, g))
    others = [x for x in starts if "EM#QTalk" not in x[1]]
    if qw and others and max(qw.values()) >= min(x[0] for x in others):
        err("an EM#QTalk start state (weight %d) is not before every ordinary start state (lowest weight %d)"
            % (max(qw.values()), min(x[0] for x in others)))
    if mode == "present":
        mat = [b for b in blocks if "EM#Mature" in b or "EM#Scene" in b]
        if not mat:
            err("component 1 is installed but EM#EVELY.baf has none of its blocks")
        for b in mat:
            if 'Global("EM#QTalk","GLOBAL",0)' not in b:
                err("a component 1 block does not wait for EM#QTalk 0: " + b[:120])


def main(argv):
    if len(argv) not in (4, 6):
        print(__doc__, file=sys.stderr)
        return 2
    ov, tlk, mod = argv[1:4]
    check_creatures(ov, tlk, mod)
    if len(argv) == 6:
        check_driver(argv[4], argv[5])
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
