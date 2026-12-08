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

check_step1 (Task 3, needs DECOMPILED_DIR with EM#EVELY.baf, EM#JORAM.baf/.d,
EM#PELL.baf/.d and EM#EVELJ.d): Evelyn's creation block for Joram, Joram's script
(opens the talk once, leaves after acceptance, goes in Chapter 7 if the quest never
started), every start state of EM#JORAM and the Pell warning gated on BG1, the
decline line said once (EM#QDecl), and Pell's warning with Evelyn's reply.

check_step2 (Task 4, same decompiled folder, plus MOD_DIR for the raiders' script source):
the farm creation block, Joram's arrival block (latch EM#QSp2J), nothing created on the Coast
Way before EM#Q 2 and every creation block latched in its own response, the hostile-on-sight
block of the farm raiders, Joram's script (walks to the party, raises EM#QTalk 1 only when
near, leaves at EM#Q 3), his EM#Q 3 start state, and Evelyn's clue talk walked in Python
(every path sets EM#Q 3, EM#QTalk 0 and a journal entry; one reply reaches "Now you sound
like Pell").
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


read_file = need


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


BG1 = ('GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)')


def read_blocks(decomp, name):
    path = os.path.join(decomp, name)
    if not os.path.isfile(path):
        err("no decompiled %s in %s" % (name, decomp))
        return None
    return blocks_of(open(path, encoding="latin-1").read())


def load_walk():
    import importlib.util
    spec = importlib.util.spec_from_file_location("dlg_walk", os.path.join(os.path.dirname(os.path.abspath(__file__)), "dlg_walk.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def say_map(decomp, name, get):
    """label -> text of the state's SAY lines, for a decompiled dialogue file."""
    path = os.path.join(decomp, name)
    if not os.path.isfile(path):
        err("no decompiled %s in %s" % (name, decomp))
        return {}
    text = re.sub(r"/\*.*?\*/", "", open(path, encoding="latin-1").read(), flags=re.S)
    text = re.sub(r"(?m)^\s*//.*$|\s//[^\n~]*$", "", text)
    out = {}
    for m in re.finditer(r"IF\s+(?:WEIGHT\s+#-?\d+\s*)?~[^~]*~\s+THEN\s+BEGIN\s+(\S+)\s+SAY\s+(#\d+|~[^~]*~)(?P<more>(?:\s*=\s*(?:#\d+|~[^~]*~))*)", text):
        refs = re.findall(r"#(\d+)", m.group(2) + m.group("more"))
        out[m.group(1)] = " ".join(get(int(r)) or "" for r in refs)
    return out


def check_step1(decomp, tlk):
    get = tlk_loader(tlk)
    # Evelyn's creation block: once, in Beregost, Chapters 2 to 6, with her in the party.
    blocks = read_blocks(decomp, "EM#EVELY.baf")
    if blocks is not None:
        made = [b for b in blocks if 'CreateCreature("EM#JORAM"' in b and 'AreaCheck("BG2800")' not in b]
        if len(made) != 1:
            err("EM#EVELY.baf has %d blocks that create EM#JORAM, want 1" % len(made))
        for b in made:
            for need in BG1 + ('AreaCheck("BG3300")', 'InParty(Myself)', 'GlobalGT("CHAPTER","GLOBAL",1)',
                               'GlobalLT("CHAPTER","GLOBAL",7)', 'Global("EM#QSp1","GLOBAL",0)',
                               'SetGlobal("EM#QSp1","GLOBAL",1)'):
                if need not in b:
                    err("the EM#JORAM creation block lacks " + need)
    # Joram's script.
    jb = read_blocks(decomp, "EM#JORAM.baf")
    if jb is not None:
        gone = [b for b in jb if "DestroySelf()" in b]
        if len(gone) != 1:
            err("EM#JORAM.baf has %d DestroySelf blocks, want 1" % len(gone))
        for b in gone:
            for need in ('AreaCheck("BG3300")', 'GlobalGT("CHAPTER","GLOBAL",6)', 'GlobalLT("EM#Q","GLOBAL",2)'):
                if need not in b:
                    err("Joram's Chapter 7 clean-up block lacks " + need)
        opens = [b for b in jb if "Dialogue(Player1)" in b or "StartDialogueNoSet(Player1)" in b]
        if len(opens) != 1:
            err("EM#JORAM.baf has %d blocks that start his talk, want 1" % len(opens))
        for b in opens:
            for need in ('AreaCheck("BG3300")', 'Global("EM#Q","GLOBAL",0)', 'InParty("EM#EVELY")', 'CombatCounter(0)',
                         '!See([ENEMY])', 'Global("EM#Opened","LOCALS",0)', 'SetGlobal("EM#Opened","LOCALS",1)'):
                if need not in b:
                    err("Joram's talk block lacks " + need)
        leave = [b for b in jb if "EscapeAreaDestroy(90)" in b and 'AreaCheck("BG3300")' in b]
        if len(leave) != 1 or 'Global("EM#Q","GLOBAL",2)' not in leave[0] or 'AreaCheck("BG3300")' not in leave[0]:
            err("EM#JORAM.baf has no block that makes him leave Beregost once the quest is accepted (EM#Q 2)")
        for b in jb:
            if b not in gone:
                for need in BG1:
                    if need not in b:
                        err("a Joram script block lacks %s: %s" % (need, b[:100]))
    # Pell's warning block in his script.
    pb = read_blocks(decomp, "EM#PELL.baf")
    if pb is not None:
        warn = [b for b in pb if "StartDialogueNoSet(Player1)" in b or "Dialogue(Player1)" in b]
        if len(warn) != 1:
            err("EM#PELL.baf has %d blocks that start his warning, want 1" % len(warn))
        for b in warn:
            for need in BG1 + ('Global("EM#Q","GLOBAL",2)', 'Global("EM#QSp1","GLOBAL",1)', 'Global("EM#QPellW","GLOBAL",0)',
                               'SetGlobal("EM#QPellW","GLOBAL",1)', 'InParty("EM#EVELY")', 'CombatCounter(0)', '!See([ENEMY])'):
                if need not in b:
                    err("Pell's warning block lacks " + need)
    # Dialogues.
    walk = load_walk()
    states = walk.load_dir(decomp)
    starts = [(k, v) for k, v in states.items() if k[0] == "EM#JORAM" and v["trig"]]
    if not starts:
        err("EM#JORAM has no start state")
    for (_f, label), v in starts:
        for need in BG1:
            if need not in v["trig"]:
                err("EM#JORAM start state %s lacks %s" % (label, need))
    for q in (0, 1):
        pat = 'Global("EM#Q","GLOBAL",%d)' % q
        hits = [x for x in starts if pat in x[1]["trig"]]
        if len(hits) != 1:
            err("EM#JORAM has %d start states for EM#Q %d, want 1" % (len(hits), q))
        for (_f, label), v in hits:
            if 'InParty("EM#EVELY")' not in v["trig"]:
                err("EM#JORAM start state for EM#Q %d does not need Evelyn in the party" % q)
    # The talks reach their ends: every walk (CHAIN parts included) from the EM#Q 0 start state reaches
    # acceptance with the journal entry and the decline; the EM#Q 1 start state can accept again.
    def reached_acts(start):
        seen, todo, acts = set(), [start], []
        while todo:
            n = todo.pop()
            if n in seen or n not in states:
                continue
            seen.add(n)
            for e in states[n]["edges"]:
                acts.append(e["act"])
                if e["to"]:
                    todo.append(e["to"])
        return " ".join(acts)
    for q, wants in ((0, ('SetGlobal("EM#Q","GLOBAL",2)', 'AddJournalEntry(', 'SetGlobal("EM#Q","GLOBAL",1)')),
                     (1, ('SetGlobal("EM#Q","GLOBAL",2)', 'AddJournalEntry('))):
        for (f, label), v in starts:
            if 'Global("EM#Q","GLOBAL",%d)' % q in v["trig"]:
                acts = reached_acts((f, label))
                for w in wants:
                    if w not in acts:
                        err("EM#JORAM's EM#Q %d talk never reaches %s" % (q, w))
    # Declining: Evelyn's line, once (EM#QDecl 0 -> 1).
    decl = [e for k, v in states.items() if k[0] == "EM#JORAM" for e in v["edges"] if 'SetGlobal("EM#QDecl","GLOBAL",1)' in e["act"]]
    if len(decl) != 1:
        err("EM#JORAM has %d transitions that set EM#QDecl 1, want 1" % len(decl))
    for e in decl:
        if 'Global("EM#QDecl","GLOBAL",0)' not in e["cond"]:
            err("the EM#QDecl transition does not wait for EM#QDecl 0")
        if not e["to"] or e["to"][0] != "EM#EVELJ":
            err("the EM#QDecl transition does not go to Evelyn's line (EM#EVELJ)")
    # Pell's warning: a start state of EM#PELL, Evelyn's twelve-gold reply (EM#EVELJ), a latch.
    pstarts = [(k, v) for k, v in states.items() if k[0] == "EM#PELL" and 'Global("EM#Q","GLOBAL",2)' in v["trig"]]
    if len(pstarts) != 1:
        err("EM#PELL has %d start states for EM#Q 2, want 1" % len(pstarts))
    for (_f, label), v in pstarts:
        for need in BG1 + ('Global("EM#QSp1","GLOBAL",1)', 'Global("EM#QPellW","GLOBAL",1)'):
            if need not in v["trig"]:
                err("Pell's warning start state lacks " + need)
        reach, todo = set(), [("EM#PELL", label)]
        while todo:
            n = todo.pop()
            if n in reach or n not in states:
                continue
            reach.add(n)
            todo += [e["to"] for e in states[n]["edges"] if e["to"]]
        sets = any('SetGlobal("EM#QPellW","GLOBAL",2)' in e["act"] for n in reach for e in states[n]["edges"])
        if not sets:
            err("Pell's warning never sets EM#QPellW 2 when it ends")
        says = say_map(decomp, "EM#EVELJ.d", get)
        reply = [n for n in reach if n[0] == "EM#EVELJ" and "twelve gold for the warning" in says.get(n[1], "")]
        if not reply:
            err("Pell's warning does not reach Evelyn's 'twelve gold for the warning' line (EM#EVELJ)")
    # Pell's warning comes before his older start states in the compiled order.
    ppath = os.path.join(decomp, "EM#PELL.d")
    if os.path.isfile(ppath):
        ptext = re.sub(r"/\*.*?\*/", "", open(ppath, encoding="latin-1").read(), flags=re.S)
        order = []
        for m in re.finditer(r"IF\s+(?:WEIGHT\s+#(?P<w>-?\d+)\s*)?~(?P<t>[^~]*)~\s+THEN\s+BEGIN\s+(?P<l>\S+)", ptext):
            t = re.sub(r"\s+", "", m.group("t"))
            if t:
                w = int(m.group("w")) if m.group("w") is not None else int(m.group("l")) if m.group("l").isdigit() else 0
                order.append((w, t))
        mine = [w for w, t in order if 'Global("EM#QPellW","GLOBAL",1)' in t]
        older = [w for w, t in order if 'EM#QPellW' not in t]
        if not mine or not older or max(mine) >= min(older):
            err("Pell's warning start state is not before his older start states (%s vs %s)" % (mine, older))
    # Joram's first talk: the praise and Evelyn's answer to the teasing.
    jsays = say_map(decomp, "EM#JORAM.d", get)
    alltext = " ".join(list(jsays.values()) + list(say_map(decomp, "EM#EVELJ.d", get).values()))
    for phrase in ("Grath", "Larswood", "best shot I've seen on this coast", "We could at least hear him out"):
        if phrase not in alltext:
            err("no dialogue line says '%s'" % phrase)


def walk_paths(states, start, limit=200):
    """Every path (list of nodes, list of actions) from a start state to an end."""
    out = []

    def go(node, nodes, acts):
        if len(out) > limit:
            return
        if node not in states or node in nodes:
            out.append((nodes, acts))
            return
        edges = states[node]["edges"]
        if not edges:
            out.append((nodes + [node], acts))
        for e in edges:
            if e["to"]:
                go(e["to"], nodes + [node], acts + [e["act"]])
            else:
                out.append((nodes + [node], acts + [e["act"]]))
    go(start, [], [])
    return out


def check_step2(decomp, tlk, mod):
    get = tlk_loader(tlk)
    tra = tra_loader(os.path.join(mod, "tra", "english", "bg1_story.tra"))
    blocks = read_blocks(decomp, "EM#EVELY.baf")
    if blocks is not None:
        # Every creation block is latched in its own response (Review Focus 1), and nothing is
        # created on the Coast Way before EM#Q 2 (Review Focus 2).
        for b in blocks:
            if "CreateCreature(" not in b or "EM#" not in b:
                continue
            m = re.search(r'Global\("(EM#QSp\w*)","GLOBAL",0\)', b)
            if not m or 'SetGlobal("%s","GLOBAL",1)' % m.group(1) not in b:
                err("a creation block has no latch set in its own response: " + b[:120])
            if 'AreaCheck("BG2800")' in b and 'Global("EM#Q","GLOBAL",2)' not in b:
                err("a block creates something in BG2800 without EM#Q 2: " + b[:120])
        farm = [b for b in blocks if 'AreaCheck("BG2800")' in b and 'CreateCreature("EM#QS1"' in b]
        if len(farm) != 1:
            err("EM#EVELY.baf has %d blocks that create the farm raiders, want 1" % len(farm))
        for b in farm:
            for need in BG1 + ('InParty(Myself)', 'Global("EM#Q","GLOBAL",2)', 'Global("EM#QSp2","GLOBAL",0)',
                               'SetGlobal("EM#QSp2","GLOBAL",1)'):
                if need not in b:
                    err("the farm raiders' creation block lacks " + need)
            if b.count('CreateCreature("EM#QS1"') + b.count('CreateCreature("EM#QA1"') != 4:
                err("the farm creation block does not create 4 raiders")
            if b.count("CreateCreature(") != 4:
                err("the farm creation block creates something besides the 4 raiders")
        arr = [b for b in blocks if 'AreaCheck("BG2800")' in b and 'CreateCreature("EM#JORAM"' in b]
        if len(arr) != 1:
            err("EM#EVELY.baf has %d blocks that create Joram on the Coast Way, want 1" % len(arr))
        for b in arr:
            for need in BG1 + ('InParty(Myself)', 'Global("EM#Q","GLOBAL",2)', 'Global("EM#QSp2","GLOBAL",1)',
                               'NumDeadGT("EM#QF1",3)', 'Global("EM#QTalk","GLOBAL",0)',
                               'Global("EM#QSp2J","GLOBAL",0)', 'SetGlobal("EM#QSp2J","GLOBAL",1)'):
                if need not in b:
                    err("Joram's arrival block lacks " + need)
        for b in blocks:
            if 'AreaCheck("BG2800")' in b and 'EM#QTalk","GLOBAL",1)' in b and "SetGlobal" in b:
                err("Evelyn's script raises EM#QTalk 1 on the Coast Way itself (Joram's script does)")
    # The raiders' script: hostile on sight for the farm raiders only.
    qfoe = read_file(os.path.join(mod, "bg1", "baf", "EM#QFOE.baf"))
    if qfoe is not None:
        qb = blocks_of(qfoe.decode("latin-1"))
        sight = [b for b in qb if "See([PC])" in b]
        if len(sight) != 1:
            err("EM#QFOE.baf has %d hostile-on-sight blocks, want 1" % len(sight))
        for b in sight:
            for n in BG1 + ('Name("EM#QF1",Myself)', 'Global("EM#Hostile","LOCALS",0)',
                            'SetGlobal("EM#Hostile","LOCALS",1)', "Enemy()"):
                if n not in b:
                    err("the hostile-on-sight block lacks " + n)
        if any(("EM#QF2" in b or "EM#QF3" in b) for b in qb):
            err("EM#QFOE.baf changes the fight 2 or 3 behaviour")
    # Joram's script.
    jb = read_blocks(decomp, "EM#JORAM.baf")
    if jb is not None:
        farm = [b for b in jb if 'AreaCheck("BG2800")' in b]
        for b in farm:
            for n in BG1:
                if n not in b:
                    err("a Joram block on the Coast Way lacks %s: %s" % (n, b[:100]))
        walk = [b for b in farm if "MoveToObject(Player1)" in b]
        raise_ = [b for b in farm if 'SetGlobal("EM#QTalk","GLOBAL",1)' in b]
        leave = [b for b in farm if "EscapeAreaDestroy(90)" in b]
        if len(walk) != 1 or 'Global("EM#Q","GLOBAL",2)' not in walk[0] or "!Range(Player1," not in walk[0]:
            err("Joram's script has no block that walks him to Player1 at EM#Q 2 when he is not near")
        if len(raise_) != 1:
            err("Joram's script has %d blocks that raise EM#QTalk 1 on the Coast Way, want 1" % len(raise_))
        for b in raise_:
            for n in ('Global("EM#Q","GLOBAL",2)', 'Global("EM#QTalk","GLOBAL",0)', 'InParty("EM#EVELY")',
                      "Range(Player1,", 'Global("EM#Raised","LOCALS",0)', 'SetGlobal("EM#Raised","LOCALS",1)'):
                if n not in b:
                    err("Joram's EM#QTalk block lacks " + n)
            if "!Range(Player1," in b:
                err("Joram's EM#QTalk block fires when he is not near Player1")
        if len(leave) != 1 or 'Global("EM#Q","GLOBAL",3)' not in leave[0]:
            err("Joram's script has no EscapeAreaDestroy(90) block at EM#Q 3 on the Coast Way")
    # Dialogues.
    walkmod = load_walk()
    states = walkmod.load_dir(decomp)
    j3 = [(k, v) for k, v in states.items() if k[0] == "EM#JORAM" and 'Global("EM#Q","GLOBAL",3)' in v["trig"]]
    if len(j3) != 1:
        err("EM#JORAM has %d start states for EM#Q 3, want 1" % len(j3))
    for (_f, label), v in j3:
        for n in BG1 + ('InParty("EM#EVELY")',):
            if n not in v["trig"]:
                err("EM#JORAM's EM#Q 3 start state lacks " + n)
    says = say_map(decomp, "EM#EVELJ.d", get)
    jsays = say_map(decomp, "EM#JORAM.d", get)
    starts = [k for k, v in states.items() if k[0] == "EM#EVELJ" and 'Global("EM#QTalk","GLOBAL",1)' in v["trig"]]
    if len(starts) != 1:
        err("EM#EVELJ has %d start states for EM#QTalk 1, want 1" % len(starts))
        return
    if 'Exists("EM#JORAM")' not in states[starts[0]]["trig"]:
        err('the EM#QTalk 1 start state does not wait for Exists("EM#JORAM")')
    paths = walk_paths(states, starts[0])
    pell_paths = 0
    for nodes, acts in paths:
        a = " ".join(acts)
        for n in ('SetGlobal("EM#Q","GLOBAL",3)', 'SetGlobal("EM#QTalk","GLOBAL",0)', 'AddJournalEntry('):
            if n not in a:
                err("a path of the clue talk never reaches " + n)
                break
        m = re.search(r"AddJournalEntry\(#(\d+)", a)
        if m:
            j = get(int(m.group(1))) or ""
            for w in ("Coast Way", "Larswood", "boots", "Joram"):
                if w not in j:
                    err("the step 2 journal entry does not mention " + w)
        if any("Now you sound like Pell" in (says.get(n[1], "") if n[0] == "EM#EVELJ" else "") for n in nodes):
            pell_paths += 1
    if not paths:
        err("the clue talk has no path")
    if pell_paths == 0 or pell_paths == len(paths):
        err("exactly some paths, not all, should reach 'Now you sound like Pell' (%d of %d)" % (pell_paths, len(paths)))
    # Joram answers every clue: his lines are on the walk (CHAIN parts), and the ask is there.
    reach = {n for nodes, _a in paths for n in nodes}
    jr = [n for n in reach if n[0] == "EM#JORAM"]
    if len(jr) < 4:
        err("Joram has %d lines in the clue talk, want his three answers and the request" % len(jr))
    alltext = " ".join(jsays.get(n[1], "") for n in jr) + " " + " ".join(says.get(n[1], "") for n in reach if n[0] == "EM#EVELJ")
    for phrase in ("only one here who could", "nailed", "Nothing is burned", "ruts", "Now you sound like Pell"):
        if phrase not in alltext:
            err("the clue talk never says '%s'" % phrase)
    if "meet me at Larswood" in alltext.lower():
        err("the clue talk sends Joram to Larswood: Evelyn tracks Grath alone")


def main(argv):
    if len(argv) not in (4, 6):
        print(__doc__, file=sys.stderr)
        return 2
    ov, tlk, mod = argv[1:4]
    check_creatures(ov, tlk, mod)
    if len(argv) == 6:
        check_driver(argv[4], argv[5])
        check_step1(argv[4], tlk)
        check_step2(argv[4], tlk, mod)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
