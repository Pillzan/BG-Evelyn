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

check_step3 (Task 5, same decompiled folder plus the override folder, which tells whether Elara's and Isolde's
joined dialogues are installed): Evelyn's creation block for Grath's camp (BG2900, EM#Q 3, latch
EM#QSp3), the two arrival blocks (talk way, attack way; latch EM#QSp3R; six camp raiders with the captain,
Joram at the edge, Tessans hidden on the talk way), the Tessans' flight and the end-of-fight block
(EM#Q 5, EM#QTalk 2), Joram's, the raiders' and Grath's scripts, Grath's talk walked in Python (the
talking way reaches the Tessan account, the twist, EM#QGrath 1 and the journal; the hostile way
EM#QGrath 2 and Enemy()), and the Elara and Isolde lines (only with their joined dialogues).

check_step45 (Task 6, same decompiled folder plus MOD_DIR): Evelyn's after-fight talk (two start states for
EM#QTalk 2, EM#QGrath 1 or 3 and EM#QGrath 2, every path to EM#Q 6, EM#QTalk 0 and a journal entry naming the
cave on the South Beregost Road; the dark branch reads the order when the party has it and the dead men's trail
when not), the cave creation blocks (BG3802, EM#Q 6, latch EM#QSp4, Joram only while EM#QJoram is 0 and he is
not dead, nothing in BG3802 below EM#Q 6), the cave raiders' hostile-on-sight block, Joram's cave script (opens
his last charm, turns hostile when attacked, surrenders below 25 percent HP once, leaves when handed over), his
two cave start states walked in Python (the charm, Evelyn's answer, Enemy(); the surrender with the kill reply
EM#QJoram 1 and Enemy() and the hand-over reply EM#QJoram 2), his death blocks (EM#QJoram 1 in the cave, else 3),
the early-kill fallback (EM#QJoram 3 below EM#Q 4 advances to EM#Q 6, resets EM#QTalk, costs reputation once)
and the three ends of the cave (EM#Q 7).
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
                        "r1", "r2", "r3", "r4", "r5", "r6", "joram", "hide"]),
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
        want = {2: 2, 3: 3}.get(v, 1)   # the after-fight talk has one opening state per EM#QGrath branch (Task 6), the closing talk three (Task 7)
        if len(hits) != want:
            err("EM#EVELJ has %d start states for EM#QTalk %d, want %d" % (len(hits), v, want))
            continue
        qw[v] = max(h[0] for h in hits)
        for h in hits:
            for g in ('GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)'):
                if g not in h[1]:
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
        made = [b for b in blocks if 'CreateCreature("EM#JORAM"' in b and 'AreaCheck("BG2800")' not in b
                and 'AreaCheck("BG2900")' not in b and 'AreaCheck("BG3802")' not in b]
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
        opens = [b for b in jb if ("Dialogue(Player1)" in b or "StartDialogueNoSet(Player1)" in b) and 'AreaCheck("BG3802")' not in b]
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
        warn = [b for b in pb if ("StartDialogueNoSet(Player1)" in b or "Dialogue(Player1)" in b) and 'Global("EM#Q","GLOBAL",7)' not in b]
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
        sight = [b for b in qb if "See([PC])" in b.replace("!See([PC])", "") and 'Name("EM#QF1",Myself)' in b]
        if len(sight) != 1:
            err("EM#QFOE.baf has %d hostile-on-sight blocks, want 1" % len(sight))
        for b in sight:
            for n in BG1 + ('Name("EM#QF1",Myself)', 'Global("EM#Hostile","LOCALS",0)',
                            'SetGlobal("EM#Hostile","LOCALS",1)', "Enemy()"):
                if n not in b:
                    err("the hostile-on-sight block lacks " + n)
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
        if len(leave) != 1 or 'GlobalGT("EM#Q","GLOBAL",2)' not in leave[0]:
            err("Joram's script has no EscapeAreaDestroy(90) block from EM#Q 3 on the Coast Way")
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
        m = re.search(r"AddJournalEntry\(#?(\d+)", a)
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


def blocks_with(blocks, *needles):
    return [b for b in blocks if all(n in b for n in needles)]


def check_step3(decomp, tlk, mod, ov):
    get = tlk_loader(tlk)
    tra = tra_loader(os.path.join(mod, "tra", "english", "bg1_story.tra"))
    camp = 'AreaCheck("BG2900")'
    blocks = read_blocks(decomp, "EM#EVELY.baf")
    if blocks is not None:
        # Nothing is created in Larswood before EM#Q 3, and every creation block is latched in its own response.
        for b in blocks:
            if camp in b and "CreateCreature(" in b and not ('Global("EM#Q","GLOBAL",3)' in b or 'Global("EM#Q","GLOBAL",4)' in b):
                err("a block creates something in BG2900 below EM#Q 3: " + b[:120])
        made = blocks_with(blocks, camp, 'CreateCreature("EM#GRATH"')
        if len(made) != 1:
            err("EM#EVELY.baf has %d blocks that create Grath, want 1" % len(made))
        for b in made:
            for n in BG1 + ('InParty(Myself)', 'Global("EM#Q","GLOBAL",3)', 'Global("EM#QSp3","GLOBAL",0)',
                            'SetGlobal("EM#QSp3","GLOBAL",1)', 'SetGlobal("EM#Q","GLOBAL",4)'):
                if n not in b:
                    err("Grath's creation block lacks " + n)
            for res, count in (("EM#GRATH", 1), ("EM#GDOG", 2), ("EM#TESSA", 1), ("EM#TESS2", 1), ("EM#TESS3", 1)):
                if b.count('CreateCreature("%s"' % res) != count:
                    err("Grath's creation block does not create %d of %s" % (count, res))
            if b.count("CreateCreature(") != 6:
                err("Grath's creation block creates %d creatures, want 6" % b.count("CreateCreature("))
        # The two arrival blocks: the talking way (QGrath 1) and the attack way (QGrath 2).
        arrive = blocks_with(blocks, camp, 'CreateCreature("EM#QRLD"')
        if len(arrive) != 2:
            err("EM#EVELY.baf has %d blocks that create the camp raiders, want 2 (talk way, attack way)" % len(arrive))
        for b in arrive:
            for n in BG1 + ('InParty(Myself)', 'Global("EM#Q","GLOBAL",4)', 'Global("EM#QSp3R","GLOBAL",0)',
                            'SetGlobal("EM#QSp3R","GLOBAL",1)', 'CreateCreature("EM#JORAM"'):
                if n not in b:
                    err("an arrival block lacks " + n)
            raiders = sum(b.count('CreateCreature("%s"' % r) for r in ("EM#QS2", "EM#QA2", "EM#QRLD"))
            if raiders != 6 or b.count('CreateCreature("EM#QRLD"') != 1:
                err("an arrival block creates %d raiders (%d captains), want 6 with 1 captain" % (raiders, b.count('CreateCreature("EM#QRLD"')))
            if b.count("CreateCreature(") != 7:
                err("an arrival block creates %d creatures, want 7 (six raiders and Joram)" % b.count("CreateCreature("))
        talk_way = [b for b in arrive if 'Global("EM#QGrath","GLOBAL",1)' in b]
        hit_way = [b for b in arrive if 'Global("EM#QGrath","GLOBAL",2)' in b]
        if len(talk_way) != 1 or len(hit_way) != 1:
            err("the arrival blocks are not one for EM#QGrath 1 and one for EM#QGrath 2")
        for b in talk_way:
            for who in ("EM#TESSA", "EM#TESS2", "EM#TESS3"):
                if not re.search(r'ActionOverride\("%s",MoveToPoint\(\[\d+\.\d+\]\)\)' % who, b):
                    err("the talk-way arrival does not move %s to the hiding point" % who)
            m = re.findall(r"MoveToPoint\(\[(\d+)\.(\d+)\]\)", b)
            if len(set(m)) != 1:
                err("the Tessans do not all move to the same hiding point")
        for b in hit_way:
            for n in ('Dead("EM#GRATH")', 'NumDeadGT("EM#GDOG",1)', "!Exists(", "AddJournalEntry("):
                if n not in b:
                    err("the attack-way arrival lacks " + n)
            if "MoveToPoint" in b:
                err("the attack-way arrival moves the Tessans (they have fled)")
            m = re.search(r"AddJournalEntry\(#?(\d+)", b)
            if m and "Larswood" not in (get(int(m.group(1))) or ""):
                err("the attack-way journal entry does not mention Larswood")
        flee = blocks_with(blocks, camp, 'Global("EM#QGrath","GLOBAL",2)', "EscapeAreaDestroy(")
        flee = [b for b in flee if "CreateCreature(" not in b]
        if len(flee) != 1:
            err("EM#EVELY.baf has %d blocks that make the Tessans flee, want 1" % len(flee))
        for b in flee:
            for n in BG1 + ('Global("EM#Q","GLOBAL",4)', 'Global("EM#QSp3F","GLOBAL",0)', 'SetGlobal("EM#QSp3F","GLOBAL",1)',
                            'ActionOverride("EM#TESSA",EscapeAreaDestroy(', 'ActionOverride("EM#TESS2",EscapeAreaDestroy(',
                            'ActionOverride("EM#TESS3",EscapeAreaDestroy('):
                if n not in b:
                    err("the Tessans' flight block lacks " + n)
        over = blocks_with(blocks, 'NumDeadGT("EM#QF2",5)')
        if len(over) != 1:
            err("EM#EVELY.baf has %d end-of-fight blocks (NumDeadGT EM#QF2 5), want 1" % len(over))
        for b in over:
            for n in BG1 + ('InParty(Myself)', 'Global("EM#Q","GLOBAL",4)', 'Global("EM#QSp3R","GLOBAL",1)',
                            'SetGlobal("EM#Q","GLOBAL",5)', 'SetGlobal("EM#QTalk","GLOBAL",2)'):
                if n not in b:
                    err("the end-of-fight block lacks " + n)
        dead = blocks_with(blocks, 'Dead("EM#GRATH")', 'SetGlobal("EM#QGrath","GLOBAL",3)')
        dead = [b for b in dead if "CreateCreature(" not in b]
        if len(dead) != 1 or 'Global("EM#QGrath","GLOBAL",1)' not in dead[0] or 'SetGlobal("EM#QGrath","GLOBAL",2)' in dead[0]:
            err("EM#EVELY.baf has no block that marks Grath dead after the talking way (EM#QGrath 1 -> 3)")
        rep = [b for b in blocks_with(blocks, "ReputationInc(") if 'EM#QJoram' not in b]   # Task 6's fallback has its own
        if len(rep) != 1:
            err("EM#EVELY.baf has %d reputation blocks, want 1 (Grath killed on the attack way)" % len(rep))
        for b in rep:
            for n in BG1 + ('InParty(Myself)', 'Global("EM#QGrath","GLOBAL",2)', 'Dead("EM#GRATH")', 'Global("EM#QRep","GLOBAL",0)',
                            'SetGlobal("EM#QRep","GLOBAL",1)', "ReputationInc(-2)"):
                if n not in b:
                    err("the reputation block lacks " + n)
        for b in dead:
            for n in BG1 + ('InParty(Myself)',):
                if n not in b:
                    err("the Grath-dead block lacks " + n)
    # Joram leaves.
    jb = read_blocks(decomp, "EM#JORAM.baf")
    if jb is not None:
        leave = blocks_with(jb, camp, "EscapeAreaDestroy(90)")
        if len(leave) != 1:
            err("EM#JORAM.baf has %d blocks that make him leave Larswood, want 1" % len(leave))
        for b in leave:
            for n in BG1 + ('GlobalGT("EM#Q","GLOBAL",3)', 'Global("EM#QSp3R","GLOBAL",1)'):
                if n not in b:
                    err("Joram's Larswood block lacks " + n)
    # The raiders turn hostile on arrival and walk to the party.
    qfoe = read_file(os.path.join(mod, "bg1", "baf", "EM#QFOE.baf"))
    if qfoe is not None:
        qb = blocks_of(qfoe.decode("latin-1"))
        arr = blocks_with(qb, 'Name("EM#QF2",Myself)', 'Global("EM#QSp3R","GLOBAL",1)')
        if len(arr) != 1:
            err("EM#QFOE.baf has %d hostile-on-arrival blocks for EM#QF2, want 1" % len(arr))
        for b in arr:
            for n in BG1 + ('Global("EM#Hostile","LOCALS",0)', 'SetGlobal("EM#Hostile","LOCALS",1)', "Enemy()"):
                if n not in b:
                    err("the EM#QF2 hostile-on-arrival block lacks " + n)
        walk = blocks_with(qb, 'Name("EM#QF2",Myself)', "MoveToObject(Player1)")
        if len(walk) != 1 or '!See([PC])' not in walk[0] or '!See(NearestEnemyOf(Myself))' not in walk[0] or 'Global("EM#Hostile","LOCALS",1)' not in walk[0]:
            err("EM#QFOE.baf has no block that walks the hostile camp raiders to the party")
        for b in qb:
            for n in BG1:
                if n not in b:
                    err("an EM#QFOE block lacks %s: %s" % (n, b[:100]))
    # Grath's and the dogs' script.
    gb = read_blocks(decomp, "EM#GFOE.baf")
    if gb is not None:
        for b in gb:
            for n in BG1:
                if n not in b:
                    err("an EM#GFOE block lacks %s: %s" % (n, b[:100]))
        opens = [b for b in gb if ("Dialogue(Player1)" in b or "StartDialogueNoSet(Player1)" in b) and 'Global("EM#Q","GLOBAL",7)' not in b]
        if len(opens) != 1:
            err("EM#GFOE.baf has %d blocks that start Grath's talk, want 1" % len(opens))
        for b in opens:
            for n in ('Name("EM#GRATH",Myself)', camp, 'Global("EM#Q","GLOBAL",4)', 'Global("EM#QGrath","GLOBAL",0)',
                      'InParty("EM#EVELY")', 'IsValidForPartyDialogue("EM#EVELY")', 'CombatCounter(0)', '!See([ENEMY])',
                      'Global("EM#Opened","LOCALS",0)', 'SetGlobal("EM#Opened","LOCALS",1)'):
                if n not in b:
                    err("Grath's talk block lacks " + n)
        first = blocks_with(gb, "AttackedBy(", 'SetGlobal("EM#QGrath","GLOBAL",2)')
        if len(first) != 1 or 'Global("EM#QGrath","GLOBAL",0)' not in first[0] or "Enemy()" not in first[0]:
            err("Grath's script has no block that turns an attack before the talk into EM#QGrath 2 and Enemy()")
        if not blocks_with(gb, 'Global("EM#QGrath","GLOBAL",2)', 'Global("EM#QSp3R","GLOBAL",0)', "Enemy()", "!Allegiance(Myself,ENEMY)", camp):
            err("Grath's script does not turn him and the dogs hostile on EM#QGrath 2")
        ally = blocks_with(gb, "ChangeEnemyAlly(Myself,ALLY)")
        if len(ally) != 1:
            err("Grath's script has %d blocks that make him and the dogs fight for the party, want 1" % len(ally))
        for b in ally:
            for n in ('Global("EM#QGrath","GLOBAL",1)', 'Global("EM#QSp3R","GLOBAL",1)', 'Global("EM#Q","GLOBAL",4)', camp):
                if n not in b:
                    err("the ally block lacks " + n)
        back = blocks_with(gb, "ChangeEnemyAlly(Myself,NEUTRAL)")
        if len(back) != 1 or 'GlobalGT("EM#Q","GLOBAL",4)' not in back[0]:
            err("Grath's script has no block that makes them neutral again once EM#Q is above 4")
    # Dialogues.
    walkmod = load_walk()
    states = walkmod.load_dir(decomp)
    gsays = say_map(decomp, "EM#GRATH.d", get)
    tsays = say_map(decomp, "EM#TESSA.d", get)
    esays = say_map(decomp, "EM#EVELJ.d", get)
    allstarts = [k for k, v in states.items() if k[0] == "EM#GRATH" and v["trig"] and 'Global("EM#Q","GLOBAL",7)' not in v["trig"]]
    starts = [k for k in allstarts if 'Global("EM#QGrath","GLOBAL",0)' in states[k]["trig"]]
    if len(starts) != 1:
        err("EM#GRATH has %d start states for EM#QGrath 0, want 1" % len(starts))
    for k in allstarts:
        for n in BG1 + ('InParty("EM#EVELY")',):
            if n not in states[k]["trig"]:
                err("Grath's start state %s lacks %s" % (k[1], n))
    conds = [e["cond"] for k, v in states.items() if k[0] == "EM#GRATH" for e in v["edges"] if e["reply"]]
    if not any('!Dead("EM#TESSA")' in c and 'Exists("EM#TESSA")' in c and "!Exists" not in c for c in conds):
        err("Grath's talk reply to the farmer needs !Dead and Exists of EM#TESSA")
    if not any('Dead("EM#TESSA")' in c and '!Exists("EM#TESSA")' in c and "OR(2)" in c and "!Dead" not in c for c in conds):
        err("Grath's relay reply needs OR(2) Dead(EM#TESSA) !Exists(EM#TESSA)")
    later = [k for k in allstarts if k not in starts]
    if len(later) != 2 or not all('Global("EM#QGrath","GLOBAL",1)' in states[k]["trig"] for k in later) \
            or sorted(('Global("EM#Q","GLOBAL",4)' in states[k]["trig"], 'Global("EM#Q","GLOBAL",5)' in states[k]["trig"]) for k in later) != [(False, True), (True, False)]:
        err("EM#GRATH wants one start state each for EM#QGrath 1 with EM#Q 4 and EM#Q 5, exclusive with the first")
    for k in starts:
        if 'Global("EM#Q","GLOBAL",4)' not in states[k]["trig"]:
            err("Grath's first start state lacks EM#Q 4")
    tstarts = [k for k, v in states.items() if k[0] == "EM#TESSA" and v["trig"] and 'Global("EM#Q","GLOBAL",7)' not in v["trig"]]
    if sorted(('Global("EM#Q","GLOBAL",4)' in states[k]["trig"], 'Global("EM#Q","GLOBAL",5)' in states[k]["trig"]) for k in tstarts) != [(False, True), (True, False)]:
        err("EM#TESSA wants one start state at EM#Q 4 and one at EM#Q 5")
    for k in tstarts:
        for n in BG1:
            if n not in states[k]["trig"]:
                err("EM#TESSA start state %s lacks %s" % (k[1], n))
    if starts:
        paths = walk_paths(states, starts[0])
        talk, hit = 0, 0
        for nodes, acts in paths:
            a = " ".join(acts)
            way1 = 'SetGlobal("EM#QGrath","GLOBAL",1)' in a
            way2 = 'SetGlobal("EM#QGrath","GLOBAL",2)' in a
            if way1 == way2:
                err("a path of Grath's talk sets EM#QGrath %s" % ("1 and 2" if way1 else "neither 1 nor 2"))
                continue
            text = " ".join(
                {"EM#GRATH": gsays, "EM#TESSA": tsays, "EM#EVELJ": esays}.get(n[0], {}).get(n[1], "") for n in nodes)
            if way1:
                talk += 1
                if not any(n[0] == "EM#TESSA" for n in nodes) and "kept them alive as long as I could" not in text:
                    err("a talking path reaches neither the Tessan account (EM#TESSA) nor Grath's own account")
                if "AddJournalEntry(" not in a:
                    err("a talking path has no journal entry")
                for w in ("Joram", "tracker", "never needed Grath"):
                    if w not in text:
                        err("a talking path never says '%s'" % w)
                m = re.search(r"AddJournalEntry\(#?(\d+)", a)
                if m:
                    j = get(int(m.group(1))) or ""
                    for w in ("Larswood", "Joram", "tracker"):
                        if w not in j:
                            err("the talk-way journal entry does not mention " + w)
            else:
                hit += 1
                if "Enemy()" not in a:
                    err("a hostile path of Grath's talk never reaches Enemy()")
                if any(n[0] == "EM#TESSA" for n in nodes):
                    err("a hostile path reaches the Tessan account")
        if not any(n[0] == "EM#TESSA" for nodes, _a in paths for n in nodes) or \
                not any("kept them alive as long as I could" in gsays.get(n[1], "") for nodes, _a in paths for n in nodes if n[0] == "EM#GRATH"):
            err("Grath's talk has no path through the farmer and no path where Grath tells it (farmer dead)")
        if talk == 0 or hit == 0:
            err("Grath's talk has %d talking paths and %d hostile paths, want both" % (talk, hit))
    # The Tessan who is clicked later: no jokes, nothing new.
    # Elara and Isolde: one line each at the reveal, only with their joined dialogues.
    have_e = os.path.isfile(os.path.join(ov, "ED#ELARJ.DLG")) or os.path.isfile(os.path.join(ov, "ED#ELARJ.dlg"))
    have_i = os.path.isfile(os.path.join(ov, "IS#ISOLJ.DLG")) or os.path.isfile(os.path.join(ov, "IS#ISOLJ.dlg"))
    # Decompiled states have numbers for labels: find the two by their text (Elara speaks after Evelyn's twist,
    # Isolde after her answer to Grath's warning, so that each has a state of her own to hook).
    evel = [("EM#EVELJ", lab) for lab, t in esays.items() if "never needed Grath" in t]
    ready = [("EM#EVELJ", lab) for lab, t in esays.items() if "I will fix it" in t]
    sleeping = '!StateCheck("%s",STATE_SLEEPING)'
    # On EET WeiDU files "== ED#ELARJ" / "== IS#ISOLJ" lines in ED#E2J / IS#I2J (the BG1 names are stubs).
    for have, who, dlg, target, name in ((have_e, "ED#ELARA", "ED#E2J", evel, "EM#QElara"),
                                         (have_i, "IS#ISOL", "IS#I2J", ready, "EM#QIsolde")):
        mine = []
        if len(target) == 1:
            mine = [e for e in states[target[0]]["edges"] if e["to"] and e["to"][0] == dlg]
        if have:
            if len(target) != 1:
                err("the reveal state for %s's line is missing" % dlg)
            elif len(mine) != 1:
                err("%s has %d lines on the reveal, want 1" % (dlg, len(mine)))
            for e in mine:
                for n in ('InParty("%s")' % who, 'IsValidForPartyDialogue("%s")' % who, sleeping % who,
                          'Global("%s","GLOBAL",0)' % name, 'GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)'):
                    if n not in e["cond"]:
                        err("%s's line on the reveal lacks %s" % (dlg, n))
                if 'SetGlobal("%s","GLOBAL",1)' % name not in e["act"]:
                    err("%s's line does not set %s" % (dlg, name))
                if 'SetGlobal("ED#' in e["act"] or 'SetGlobal("IS#' in e["act"]:
                    err("an interjection writes an ED# or IS# global")
            # Both chains reach the end of the talk.
            if len(target) == 1 and mine:
                reach = {n for nodes, _a in (walk_paths(states, starts[0]) if starts else []) for n in nodes}
                if mine[0]["to"] not in reach:
                    err("%s's line is not on any path of Grath's talk" % dlg)
        elif mine:
            err("%s is not installed but its line is compiled" % dlg)
    if have_e:
        ed = say_map(decomp, "ED#E2J.d", get)
        if not any("The fault is in the lie" in t for t in ed.values()):
            err("ED#E2J has no text 'The fault is in the lie'")
    if have_i:
        isd = say_map(decomp, "IS#I2J.d", get)
        if not any("sent a tracker ahead" in t for t in isd.values()):
            err("IS#I2J has no text 'sent a tracker ahead'")
    # Without Elara's or Isolde's mod, no ED# or IS# name in any decompiled quest file of this task.
    for name in ("EM#GRATH.d", "EM#TESSA.d", "EM#GFOE.baf"):
        path = os.path.join(decomp, name)
        if os.path.isfile(path):
            text = open(path, encoding="latin-1").read()
            for pre, have in (("ED#", have_e), ("IS#", have_i)):
                if not have and pre in text:
                    err("%s mentions %s without that mod" % (name, pre))
    path = os.path.join(decomp, "EM#EVELJ.d")
    if os.path.isfile(path):
        text = open(path, encoding="latin-1").read()
        for names, have in ((("ED#E2J", "ED#ELARJ"), have_e), (("IS#I2J", "IS#ISOLJ"), have_i)):
            for pre in names:
                if not have and pre in text:
                    err("EM#EVELJ.d mentions %s without that mod" % pre)
    # The captain's order can be dropped (item and creature slot), so the party can pick it up.
    order = need(os.path.join(ov, "EM#ORDER.ITM"))
    if order is not None and not u32(order, 0x18) & 0x04:
        err("EM#ORDER is not droppable")
    ld = cre(ov, "EM#QRLD")
    if ld is not None:
        off, n = u32(ld, 0x2bc), u32(ld, 0x2c0)
        for i in range(n):
            if cstr(ld, off + 20 * i, 8) == "EM#ORDER" and u32(ld, off + 20 * i + 0x10) & 0x08:
                err("EM#QRLD carries EM#ORDER as undroppable")
    # Journal: both Step 3 entries are in the quest's journal list.
    tpa = open(os.path.join(mod, "lib", "story.tpa"), encoding="utf-8").read()
    jl = re.search(r"ADD_JOURNAL\s+TITLE[^\n]*", tpa)
    for num in (2079, 2080):
        if not jl or "@%d" % num not in jl.group(0):
            err("ADD_JOURNAL does not list @%d" % num)
        if tra.get(num) is None or "Larswood" not in tra[num]:
            err("@%d is missing or does not mention Larswood" % num)


def reach_states(states, start):
    seen, todo = set(), [start]
    while todo:
        k = todo.pop()
        if k in seen or k not in states:
            continue
        seen.add(k)
        todo.extend(e["to"] for e in states[k]["edges"] if e["to"])
    return seen


def check_step45(decomp, tlk, mod, ov):
    get = tlk_loader(tlk)
    tra = tra_loader(os.path.join(mod, "tra", "english", "bg1_story.tra"))
    cave = 'AreaCheck("BG3802")'
    blocks = read_blocks(decomp, "EM#EVELY.baf")
    if blocks is not None:
        # Nothing is created in the cave below EM#Q 6, and every creation block is latched.
        for b in blocks:
            if cave in b and "CreateCreature(" in b and 'Global("EM#Q","GLOBAL",6)' not in b:
                err("a block creates something in BG3802 without EM#Q 6: " + b[:120])
            if "CreateCreature(" in b and "EM#" in b:
                m = re.search(r'Global\("(EM#QSp\w*)","GLOBAL",0\)', b)
                if not m or 'SetGlobal("%s","GLOBAL",1)' % m.group(1) not in b:
                    err("a creation block has no latch set in its own response: " + b[:120])
            if any(k in b for k in ("EM#QJoram", cave, 'NumDeadGT("EM#QF3"')):
                for n in BG1 + ("InParty(Myself)",):
                    if n not in b:
                        err("a step 4/5 block of Evelyn's script lacks %s: %s" % (n, b[:100]))
        made = blocks_with(blocks, cave, "CreateCreature(")
        if len(made) != 2:
            err("EM#EVELY.baf has %d blocks that create the cave, want 2 (with and without Joram)" % len(made))
        withj = [b for b in made if 'CreateCreature("EM#JORAM"' in b]
        without = [b for b in made if 'CreateCreature("EM#JORAM"' not in b]
        for b in made:
            for n in ('Global("EM#Q","GLOBAL",6)', 'Global("EM#QSp4","GLOBAL",0)', 'SetGlobal("EM#QSp4","GLOBAL",1)'):
                if n not in b:
                    err("a cave creation block lacks " + n)
            if b.count('CreateCreature("EM#QS3"') != 3 or b.count('CreateCreature("EM#QA3"') != 3:
                err("a cave creation block does not create 3 swordsmen and 3 archers")
            if b.count("CreateCreature(") != 6 + b.count('CreateCreature("EM#JORAM"'):
                err("a cave creation block creates something besides the raiders and Joram")
        if len(withj) != 1 or 'Global("EM#QJoram","GLOBAL",0)' not in withj[0] or '!Dead("EM#JORAM")' not in withj[0]:
            err("the cave block with Joram needs EM#QJoram 0 and !Dead(EM#JORAM)")
        if len(without) != 1 or "OR(2)" not in without[0] or '!Global("EM#QJoram","GLOBAL",0)' not in without[0] \
                or 'Dead("EM#JORAM")' not in without[0]:
            err("the cave block without Joram needs OR(2) !Global(EM#QJoram,0) Dead(EM#JORAM)")
        # Joram's death.
        dead = blocks_with(blocks, 'Dead("EM#JORAM")', 'Global("EM#QJoram","GLOBAL",0)', "SetGlobal(\"EM#QJoram\"")
        dead = [b for b in dead if "CreateCreature(" not in b]
        in_cave = [b for b in dead if 'SetGlobal("EM#QJoram","GLOBAL",1)' in b]
        before = [b for b in dead if 'SetGlobal("EM#QJoram","GLOBAL",3)' in b]
        if len(dead) != 2 or len(in_cave) != 1 or len(before) != 1:
            err("want one death block that sets EM#QJoram 1 and one that sets 3 (found %d, %d, %d)" % (len(dead), len(in_cave), len(before)))
        for b in in_cave:
            if 'Global("EM#Q","GLOBAL",6)' not in b or '!Global("EM#Q","GLOBAL",6)' in b or 'Global("EM#QSp4","GLOBAL",1)' not in b:
                err("the in-the-cave death block needs EM#Q 6 and the cave created (EM#QSp4 1)")
        for b in before:
            if "OR(2)" not in b or '!Global("EM#Q","GLOBAL",6)' not in b or '!Global("EM#QSp4","GLOBAL",1)' not in b:
                err("the before-the-cave death block needs OR(2) !Global(EM#Q,6) !Global(EM#QSp4,1)")
        # The early-kill fallback.
        fb = blocks_with(blocks, 'Global("EM#QJoram","GLOBAL",3)', 'GlobalLT("EM#Q","GLOBAL",4)', 'SetGlobal("EM#Q","GLOBAL",6)')
        if len(fb) != 1:
            err("EM#EVELY.baf has %d early-kill fallback blocks, want 1" % len(fb))
        for b in fb:
            for n in ('SetGlobal("EM#Q","GLOBAL",6)', 'SetGlobal("EM#QTalk","GLOBAL",0)', "AddJournalEntry(", 'GlobalGT("EM#Q","GLOBAL",1)'):
                if n not in b:
                    err("the early-kill fallback lacks " + n)
            m = re.search(r"AddJournalEntry\(#?(\d+)", b)
            j = get(int(m.group(1))) if m else None
            if not j or "South Beregost Road" not in j or "order" not in j:
                err("the fallback journal entry does not name the cave and the order")
        # The three ends of the cave.
        done = blocks_with(blocks, 'Global("EM#Q","GLOBAL",6)', 'NumDeadGT("EM#QF3",5)', 'SetGlobal("EM#Q","GLOBAL",7)')
        if len(done) != 3:
            err("EM#EVELY.baf has %d cave-done blocks, want 3 (Joram killed, handed over, dead before)" % len(done))
        for want in (1, 2, 3):
            hit = [b for b in done if 'Global("EM#QJoram","GLOBAL",%d)' % want in b]
            if len(hit) != 1:
                err("no single cave-done block for EM#QJoram %d" % want)
                continue
            if 'AddJournalEntry(' not in hit[0]:
                err("the cave-done block for EM#QJoram %d has no journal entry" % want)
            if want == 1 and 'Dead("EM#JORAM")' not in hit[0]:
                err("the cave-done block for EM#QJoram 1 does not wait for Joram's death")
    # The cave raiders turn hostile on sight.
    qfoe = read_file(os.path.join(mod, "bg1", "baf", "EM#QFOE.baf"))
    if qfoe is not None:
        qb = blocks_of(qfoe.decode("latin-1"))
        sight = blocks_with(qb, 'Name("EM#QF3",Myself)', "See([PC])", 'Global("EM#Hostile","LOCALS",0)', 'SetGlobal("EM#Hostile","LOCALS",1)', "Enemy()")
        sight = [b for b in sight if "!See([PC])" not in b]
        if len(sight) != 1:
            err("EM#QFOE.baf has %d hostile-on-sight blocks for EM#QF3, want 1" % len(sight))
        for b in qb:
            for n in BG1:
                if n not in b:
                    err("an EM#QFOE block lacks %s: %s" % (n, b[:100]))
    # Joram's script in the cave.
    jb = read_blocks(decomp, "EM#JORAM.baf")
    if jb is not None:
        cj = [b for b in jb if cave in b]
        for b in cj:
            for n in BG1:
                if n not in b:
                    err("a Joram block in the cave lacks %s: %s" % (n, b[:100]))
            if 'Global("EM#Q","GLOBAL",6)' not in b and 'Global("EM#QJoram","GLOBAL",2)' not in b:
                err("a Joram block in the cave does not wait for EM#Q 6: " + b[:100])
        opener = [b for b in cj if re.search(r"(Dialog|StartDialog\w*)\(Player1\)", b) and "HPPercentLT" not in b]
        if len(opener) != 1:
            err("EM#JORAM.baf has %d blocks that open his cave talk, want 1" % len(opener))
        for b in opener:
            for n in ('Global("EM#Q","GLOBAL",6)', 'Global("EM#QJoram","GLOBAL",0)', 'Global("EM#Opened","LOCALS",0)',
                      'SetGlobal("EM#Opened","LOCALS",1)', 'InParty("EM#EVELY")', 'IsValidForPartyDialogue("EM#EVELY")', "See(Player1)"):
                if n not in b:
                    err("Joram's cave opening block lacks " + n)
        att = blocks_with(cj, "AttackedBy(", "Enemy()", 'SetGlobal("EM#Opened","LOCALS",1)')
        if len(att) != 1:
            err("EM#JORAM.baf has %d blocks that turn an attack in the cave into Enemy() (and no charm), want 1" % len(att))
        for b in att:
            for n in ('Global("EM#Surr","LOCALS",0)', "!Allegiance(Myself,ENEMY)"):
                if n not in b:
                    err("Joram's attacked block lacks " + n)
            if 'Global("EM#Opened","LOCALS",0)' in b:
                err("Joram's attacked block depends on EM#Opened 0")
        sur = blocks_with(cj, "HPPercentLT(Myself,25)")
        if len(sur) != 1:
            err("EM#JORAM.baf has %d surrender blocks, want 1" % len(sur))
        for b in sur:
            for n in ('Global("EM#Q","GLOBAL",6)', 'Global("EM#QJoram","GLOBAL",0)', 'Global("EM#Surr","LOCALS",0)',
                      'SetGlobal("EM#Surr","LOCALS",1)', "ChangeEnemyAlly(Myself,NEUTRAL)", 'Global("EM#Opened","LOCALS",1)') :
                if n not in b:
                    err("Joram's surrender block lacks " + n)
            if "ClearAllActions()" not in b or b.index("ClearAllActions()") > b.index("ChangeEnemyAlly("):
                err("Joram's surrender block does not ClearAllActions() before ChangeEnemyAlly")
            if not re.search(r"StartDialog\w*\(Player1\)", b):
                err("Joram's surrender block does not start his talk with Player1")
        away = blocks_with(cj, 'Global("EM#QJoram","GLOBAL",2)', "EscapeAreaDestroy(")
        if len(away) != 1:
            err("EM#JORAM.baf has %d blocks that take Joram out of the cave once he is handed over, want 1" % len(away))
    # His dialogue, walked.
    walkmod = load_walk()
    states = walkmod.load_dir(decomp)
    jsays = say_map(decomp, "EM#JORAM.d", get)
    esays = say_map(decomp, "EM#EVELJ.d", get)
    jstarts = [k for k, v in states.items() if k[0] == "EM#JORAM" and 'Global("EM#Q","GLOBAL",6)' in v["trig"]]
    charm = [k for k in jstarts if 'Global("EM#Surr","LOCALS",0)' in states[k]["trig"]]
    surr = [k for k in jstarts if 'Global("EM#Surr","LOCALS",1)' in states[k]["trig"]]
    if len(charm) != 1 or len(surr) != 1 or len(jstarts) != 2:
        err("EM#JORAM has %d, %d, %d cave start states (charm, surrender, all), want 1, 1, 2" % (len(charm), len(surr), len(jstarts)))
    for k in jstarts:
        t = states[k]["trig"]
        for n in BG1 + ('InParty("EM#EVELY")', 'AreaCheck("BG3802")', 'Global("EM#QJoram","GLOBAL",0)'):
            if n not in t:
                err("Joram's cave start state %s lacks %s" % (k[1], n))
    for k, v in states.items():
        if k[0] == "EM#JORAM" and v["trig"] and k not in jstarts and 'AreaCheck("BG3802")' in v["trig"]:
            err("a Joram start state outside the cave steps fires in the cave: " + k[1])
    if len(charm) == 1:
        paths = walk_paths(states, charm[0])
        if not paths:
            err("Joram's charm has no path")
        full = 0
        for nodes, acts in paths:
            text = " ".join((jsays if n[0] == "EM#JORAM" else esays).get(n[1], "") for n in nodes)
            if "You know me" not in text:
                err("a path of Joram's charm lacks 'You know me'")
            if any(n[0] == "EM#EVELJ" for n in nodes) and "what a man does" in text:
                full += 1
            if "Enemy()" not in " ".join(acts):
                err("Joram's charm does not end in Enemy()")
        if not full:
            err("no path of Joram's charm has Evelyn's answer ('what a man does')")
    if len(surr) == 1:
        paths = walk_paths(states, surr[0])
        kill = [(n, a) for n, a in paths if 'SetGlobal("EM#QJoram","GLOBAL",1)' in " ".join(a)]
        hand = [(n, a) for n, a in paths if 'SetGlobal("EM#QJoram","GLOBAL",2)' in " ".join(a)]
        if len(kill) < 1 or len(hand) < 1 or len(kill) + len(hand) != len(paths):
            err("Joram's surrender talk has %d kill, %d hand-over of %d paths; every path must be one of the two" % (len(kill), len(hand), len(paths)))
        if not all("Enemy()" in " ".join(a) for _n, a in kill):
            err("the kill reply does not turn Joram hostile again (Enemy())")
        if not all("ClearAllActions()" in " ".join(a) for _n, a in hand):
            err("the hand-over reply does not ClearAllActions() (party attack orders would kill him)")
        if any("Enemy()" in " ".join(a) for _n, a in hand):
            err("the hand-over reply turns Joram hostile")
        if len([e for e in states[surr[0]]["edges"] if e["reply"]]) != 2:
            err("Joram's surrender state wants exactly 2 replies")
    # Evelyn's after-fight talk.
    starts = [k for k, v in states.items() if k[0] == "EM#EVELJ" and 'Global("EM#QTalk","GLOBAL",2)' in v["trig"]]
    good = [k for k in starts if 'Global("EM#QGrath","GLOBAL",1)' in states[k]["trig"] and 'Global("EM#QGrath","GLOBAL",3)' in states[k]["trig"]]
    dark = [k for k in starts if 'Global("EM#QGrath","GLOBAL",2)' in states[k]["trig"]]
    if len(starts) != 2 or len(good) != 1 or len(dark) != 1 or set(good) & set(dark):
        err("EM#EVELJ wants two exclusive after-fight start states (EM#QGrath 1 or 3, EM#QGrath 2), found %d" % len(starts))
        return
    if "OR(2)" not in states[good[0]]["trig"] or any(n in states[dark[0]]["trig"] for n in ('"EM#QGrath","GLOBAL",1)', '"EM#QGrath","GLOBAL",3)')):
        err("the after-fight start states are not exclusive on EM#QGrath")
    for k in starts:
        for n in BG1:
            if n not in states[k]["trig"]:
                err("an after-fight start state lacks " + n)
    for name, k in (("good", good[0]), ("dark", dark[0])):
        paths = walk_paths(states, k)
        if not paths:
            err("the %s after-fight talk has no path" % name)
        replies = {n for nodes, _a in paths for n in nodes}
        reachable = reach_states(states, k)
        for nodes, acts in paths:
            a = " ".join(acts)
            for n in ('SetGlobal("EM#Q","GLOBAL",6)', 'SetGlobal("EM#QTalk","GLOBAL",0)', "AddJournalEntry("):
                if n not in a:
                    err("a path of the %s after-fight talk never reaches %s" % (name, n))
            m = re.search(r"AddJournalEntry\(#?(\d+)", a)
            j = (get(int(m.group(1))) or "") if m else ""
            if "South Beregost Road" not in j or "cave" not in j:
                err("the %s after-fight journal entry does not name the cave on the South Beregost Road" % name)
            text = " ".join(esays.get(n[1], "") for n in nodes if n[0] == "EM#EVELJ")
            if "South Beregost Road" not in text:
                err("a %s after-fight path never names the South Beregost Road" % name)
            for w in ("lol", "haha"):
                if w in text.lower():
                    err("a joke in the after-fight talk")
        # three player replies on the plan state; one of them is "it was not your fault" and she disagrees.
        conds = " ".join(e["cond"] for kk in reachable for e in states[kk]["edges"])
        if len([1 for kk in reachable for e in states[kk]["edges"] if e["reply"]]) < 3:
            err("the %s after-fight talk has fewer than three replies" % name)
        alltext = " ".join(esays.get(kk[1], "") for kk in reachable if kk[0] == "EM#EVELJ")
        if "That part is mine" not in alltext:
            err("the %s after-fight talk has no answer in which she disagrees with 'it was not your fault'" % name)
        if name == "dark":
            if 'PartyHasItem("EM#ORDER")' not in conds or '!PartyHasItem("EM#ORDER")' not in conds:
                err("the dark after-fight talk needs a branch for PartyHasItem(EM#ORDER) and one for !PartyHasItem")
            if not any("order" in esays.get(kk[1], "").lower() and "folded" in esays.get(kk[1], "") for kk in reachable if kk[0] == "EM#EVELJ"):
                err("the dark after-fight talk never reads the order")
            if not any("clay" in esays.get(kk[1], "") for kk in reachable if kk[0] == "EM#EVELJ"):
                err("the dark after-fight talk has no trail-reading path")
        # Joram already dead (EM#QJoram 3): variant plan and journal, exclusive transitions.
        if 'Global("EM#QJoram","GLOBAL",3)' not in conds or "past answering" not in alltext:
            err("the %s after-fight talk has no variant for a dead Joram (EM#QJoram 3)" % name)
        jset = set()
        for nodes, acts in paths:
            m = re.search(r"AddJournalEntry\(#?(\d+)", " ".join(acts))
            if m:
                jset.add(get(int(m.group(1))) or "")
        # The walk follows every conditional transition (the answer states hold all four exclusive endings).
        if not any("Joram is dead" in t for t in jset) or not any("Joram is dead" not in t for t in jset):
            err("the %s after-fight talk lacks the journal entries for Joram alive and dead" % name)
        if name != "dark":
            if 'Global("EM#QGrath","GLOBAL",3)' not in conds:
                err("the good after-fight talk has no line for Grath's death (EM#QGrath 3)")
    # Joram carries the order and can drop it.
    jc = cre(ov, "EM#JORAM")
    if jc is not None:
        off, n = u32(jc, 0x2bc), u32(jc, 0x2c0)
        items = [(cstr(jc, off + 20 * i, 8), u32(jc, off + 20 * i + 0x10)) for i in range(n)]
        mine = [f for r, f in items if r == "EM#ORDER"]
        if len(mine) != 1:
            err("EM#JORAM does not carry EM#ORDER")
        elif mine[0] & 0x08:
            err("EM#JORAM carries EM#ORDER as undroppable")
    # Journal.
    tpa = open(os.path.join(mod, "lib", "story.tpa"), encoding="utf-8").read()
    jl = re.search(r"ADD_JOURNAL\s+TITLE[^\n]*", tpa)
    for num in range(2098, 2100):
        if not jl or "@%d" % num not in jl.group(0):
            err("ADD_JOURNAL does not list @%d" % num)
    for num in (2113, 2114):
        if not jl or "@%d" % num not in jl.group(0):
            err("ADD_JOURNAL does not list @%d" % num)
        if "South Beregost Road" not in tra.get(num, "") or "Joram is dead" not in tra.get(num, ""):
            err("@%d does not name the cave road and Joram's death" % num)
    for num in range(2109, 2113):
        if not jl or "@%d" % num not in jl.group(0):
            err("ADD_JOURNAL does not list @%d" % num)
        if "South Beregost Road" not in tra.get(num, "") and num != 2110 and num != 2109:
            err("@%d does not name the South Beregost Road" % num)
    for num in (2109, 2110, 2111):
        if "cave" not in tra.get(num, ""):
            err("@%d does not mention the cave" % num)


# --- check_close (Task 7): a tiny evaluator for the squashed triggers of decompiled files ---------------------------

ATOM = re.compile(r"(!?)(\w+)\(([^()]*)\)")


def atom_true(neg, name, args, world):
    """Value of one trigger atom in a world: {'g': globals, 'items': held items, 'dead': dead names}. Atoms the
    world knows nothing about (InParty, AreaCheck, IsValidForPartyDialogue ...) hold."""
    parts = [a.strip().strip('"') for a in args.split(",")]
    val = None
    if name in ("Global", "GlobalGT", "GlobalLT"):
        have = world["g"].get(parts[0], 0)
        want = int(parts[2])
        val = have == want if name == "Global" else have > want if name == "GlobalGT" else have < want
    elif name == "PartyHasItem":
        val = parts[0] in world["items"]
    elif name == "Dead":
        val = parts[0] in world["dead"]
    elif name == "Exists":
        val = parts[0] not in world["dead"]
    if val is None:
        return True
    return (not val) if neg else val


def cond_true(cond, world):
    atoms = [(m.group(1) == "!", m.group(2), m.group(3)) for m in ATOM.finditer(cond)]
    i = 0
    while i < len(atoms):
        neg, name, args = atoms[i]
        if name == "OR" and not neg:
            n = int(args)
            val = any(atom_true(a[0], a[1], a[2], world) for a in atoms[i + 1:i + 1 + n])
            i += 1 + n
        else:
            val = atom_true(neg, name, args, world)
            i += 1
        if not val:
            return False
    return True


def walk_world(states, start, world, what, limit=400):
    """Every path (nodes, actions) from a start state in one world: only the transitions whose condition holds."""
    out = []

    def go(node, nodes, acts):
        if len(out) > limit:
            return
        st = states.get(node)
        if st is None or node in nodes:
            out.append((nodes, acts))
            return
        edges = [e for e in st["edges"] if cond_true(e["cond"], world)]
        plain = [e for e in edges if not e["reply"]]
        if len(plain) > 1:
            # The engine takes the last true transition of a state. A CHAIN line with a condition is entered by its
            # conditional transition (to another speaker's state, possibly of another file); the unconditional one is
            # the fallback that skips the line. Two true conditional transitions to states of the same file are ours,
            # and a bug: they must be exclusive.
            cond = [e for e in plain if e["cond"]]
            if len([e for e in cond if e["to"] and e["to"][0] == node[0]]) > 1:
                err("%s: two transitions of %s hold at once (not exclusive)" % (what, node[1]))
            take = cond[-1] if cond else plain[-1]
            edges = [e for e in edges if e["reply"] or e is take]
        if not edges:
            out.append((nodes + [node], acts))
            return
        for e in edges:
            if e["to"]:
                go(e["to"], nodes + [node], acts + [e["act"]])
            else:
                out.append((nodes + [node], acts + [e["act"]]))
    go(start, [], [])
    return out


def world_of(items=(), dead=(), **g):
    base = {"CHAPTER": 4, "SOD_fromimport": 0, "EM#Q": 7, "EM#QGrath": 1, "EM#QJoram": 1, "EM#Talk": 19}
    base.update({k.replace("__", "#"): v for k, v in g.items()})
    return {"g": base, "items": set(items), "dead": set(dead)}


def check_close(decomp, tlk, mod, ov):
    get = tlk_loader(tlk)
    tra = tra_loader(os.path.join(mod, "tra", "english", "bg1_story.tra"))
    close = 'AreaCheck("BG3300")'
    blocks = read_blocks(decomp, "EM#EVELY.baf")
    if blocks is not None:
        # The creation blocks of the close (Beregost, EM#Q 7), each latched by an EM#QSp5* global in its own response.
        made = [b for b in blocks if "CreateCreature(" in b and close in b and 'Global("EM#Q","GLOBAL",7)' in b]
        want = {"EM#GRATH": 'Global("EM#QGrath","GLOBAL",1)', "EM#QFIST": 'Global("EM#QJoram","GLOBAL",2)'}
        for t in ("EM#TESSA", "EM#TESS2", "EM#TESS3"):
            want[t] = 'OR(2)Global("EM#QGrath","GLOBAL",1)Global("EM#QGrath","GLOBAL",3)'
        if len(made) != len(want):
            err("EM#EVELY.baf has %d creation blocks at the close, want %d" % (len(made), len(want)))
        for res, cond in want.items():
            mine = [b for b in made if 'CreateCreature("%s"' % res in b]
            if len(mine) != 1:
                err("EM#EVELY.baf has %d blocks that create %s at the close, want 1" % (len(mine), res))
                continue
            b = mine[0]
            for n in BG1 + ("InParty(Myself)", cond):
                if n not in b:
                    err("the close block that creates %s lacks %s" % (res, n))
            m = re.search(r'Global\("(EM#QSp5\w*)","GLOBAL",0\)', b)
            if not m or 'SetGlobal("%s","GLOBAL",1)' % m.group(1) not in b:
                err("the close block that creates %s has no EM#QSp5 latch set in its own response" % res)
            if res != "EM#QFIST" and 'Global("EM#QGClose","GLOBAL",0)' not in b:
                err("the close block that creates %s does not wait for EM#QGClose 0 (no copy once the part is done)" % res)
            if res.startswith("EM#TESS") and '!Dead("%s")' % res not in b:
                err("the close block that creates %s does not check !Dead" % res)
        # Re-recruit (Review Focus 1): every CreateCreature of the script sits in a response that sets an EM#QSp*
        # latch which the same block tests 0.
        for b in blocks:
            if "CreateCreature(" not in b or "EM#" not in b:
                continue
            m = re.search(r'Global\("(EM#QSp\w*)","GLOBAL",0\)', b)
            if not m or 'SetGlobal("%s","GLOBAL",1)' % m.group(1) not in b:
                err("a creation block has no EM#QSp latch tested 0 and set in its own response: " + b[:100])
            if "GlobalLT(\"CHAPTER\",\"GLOBAL\",8)" not in b:
                err("a creation block lacks the chapter gate: " + b[:100])
        # The closing talk is raised exactly twice over: when the parts are done in Beregost, or when the party
        # leaves Beregost; both latched by EM#QSp6 in the same response, both at EM#Q 7 with EM#QTalk 0.
        raise3 = [b for b in blocks if 'SetGlobal("EM#QTalk","GLOBAL",3)' in b]
        if len(raise3) != 2:
            err("EM#EVELY.baf has %d blocks that raise EM#QTalk 3, want 2" % len(raise3))
        for b in raise3:
            for n in BG1 + ("InParty(Myself)", 'Global("EM#Q","GLOBAL",7)', 'Global("EM#QTalk","GLOBAL",0)',
                            'Global("EM#QSp6","GLOBAL",0)', 'SetGlobal("EM#QSp6","GLOBAL",1)'):
                if n not in b:
                    err("a block that raises EM#QTalk 3 lacks " + n)
        parts = [b for b in raise3 if close in b and "!" + close not in b]
        leave = [b for b in raise3 if "!" + close in b]
        if len(parts) != 1 or len(leave) != 1:
            err("the closing talk wants one block for the parts done in Beregost and one for leaving it")
        for b in parts:
            for n in ('Global("EM#QPell","GLOBAL",1)', 'OR(3)Global("EM#QGrath","GLOBAL",0)Global("EM#QGrath","GLOBAL",2)Global("EM#QGClose","GLOBAL",1)',
                      'Global("EM#QFClose","GLOBAL",1)'):
                if n not in b:
                    err("the closing talk's parts block lacks " + n)
        for b in leave:
            if 'Global("EM#QArr","GLOBAL",1)' not in b:
                err("the closing talk's leaving block does not need the arrival in Beregost (EM#QArr 1)")
        arr = [b for b in blocks if 'SetGlobal("EM#QArr","GLOBAL",1)' in b]
        if len(arr) != 1 or close not in arr[0] or 'Global("EM#Q","GLOBAL",7)' not in arr[0]:
            err("EM#EVELY.baf wants one arrival block (BG3300, EM#Q 7) that sets EM#QArr")
        # Skipped parts: Grath, the farmer, the guard, Pell are dead or absent.
        pskip = [b for b in blocks if 'Dead("EM#PELL")' in b and 'SetGlobal("EM#QPell","GLOBAL",1)' in b]
        if not pskip or not all('!Global("EM#QPellW","GLOBAL",2)' in b for b in pskip):
            err("Pell's part is not skipped when his warning never played (!EM#QPellW 2)")
        gskip = [b for b in blocks if 'Dead("EM#GRATH")' in b and 'SetGlobal("EM#QGClose","GLOBAL",1)' in b]
        if not gskip or not all('ActionOverride("EM#TESS3",EscapeAreaDestroy(30))' in b for b in gskip):
            err("the Tessans do not leave when Grath dies in Beregost")
        camp = [b for b in blocks if 'AreaCheck("BG2900")' in b and "DestroySelf()" in b and 'GlobalGT("EM#Q","GLOBAL",6)' in b]
        if len(camp) != 1 or 'ActionOverride("EM#TESS2",DestroySelf())' not in camp[0] or 'ActionOverride("EM#TESS3",DestroySelf())' not in camp[0]:
            err("Evelyn's script does not remove the camp copies of the son and the daughter at EM#Q 7")
        for latch, who in (("EM#QPell", "EM#PELL"), ("EM#QFClose", "EM#QFIST"), ("EM#QGClose", "EM#GRATH"), ("EM#QGClose", "EM#TESSA")):
            skip = [b for b in blocks if 'Dead("%s")' % who in b and 'SetGlobal("%s","GLOBAL",1)' % latch in b and "CreateCreature(" not in b]
            if not skip:
                err("no block skips the part of %s (Dead(%s) sets %s)" % (who, who, latch))
        # No creation or EM#QTalk block lacks the chapter gate; the end of BG1 is the one block that works after it.
        for b in blocks:
            if ('SetGlobal("EM#QTalk"' in b or 'GlobalGT("EM#QTalk"' in b) and not all(n in b for n in BG1):
                err("an EM#QTalk block lacks the BG1 gates: " + b[:100])
        ends = [b for b in blocks if 'GlobalGT("CHAPTER","GLOBAL",7)' in b and "EraseJournalEntry(" in b]
        if len(ends) != 1:
            err("EM#EVELY.baf has %d end-of-BG1 journal blocks, want 1" % len(ends))
        for b in ends:
            if "InParty" in b:
                err("the end-of-BG1 block needs no InParty(Myself) (her script only runs where she is)")
            for n in ('GlobalGT("EM#Q","GLOBAL",0)', 'GlobalLT("EM#Q","GLOBAL",8)',
                      'Global("EM#QEnd","GLOBAL",0)', 'SetGlobal("EM#QEnd","GLOBAL",1)'):
                if n not in b:
                    err("the end-of-BG1 block lacks " + n)
            if "CreateCreature(" in b or "StartDialog" in b or 'GlobalLT("CHAPTER"' in b:
                err("the end-of-BG1 block creates or talks, or keeps the BG1 chapter gate")
    # The journal entries of the quest: the erase list is every open entry, the three close entries are written
    # as QUEST_DONE and listed in ADD_JOURNAL.
    tpa = open(os.path.join(mod, "lib", "story.tpa"), encoding="utf-8").read()
    jl = re.search(r"ADD_JOURNAL\s+TITLE[^\n]*", tpa)
    nums = [int(x) for x in re.findall(r"@(\d+)", jl.group(0))] if jl else []
    openn = [n for n in nums if n in (2021, 2052, 2079, 2080, 2098, 2099, 2109, 2110, 2111, 2112, 2113, 2114)]
    closen = [n for n in nums if n not in openn and n != 2020]
    if len(closen) != 3:
        err("ADD_JOURNAL lists %d close entries, want 3" % len(closen))
    erased = set()
    if blocks:
        for b in blocks:
            if 'GlobalGT("CHAPTER","GLOBAL",7)' in b and "EraseJournalEntry(" in b:
                erased = {get(int(x)) for x in re.findall(r"EraseJournalEntry\(#?(\d+)\)", b)}
    if erased != {tra.get(n) for n in openn}:
        err("the end-of-BG1 block does not erase exactly the %d open quest entries" % len(openn))
    # Dialogues.
    walkmod = load_walk()
    states = walkmod.load_dir(decomp)
    esays = say_map(decomp, "EM#EVELJ.d", get)
    sm = {"EM#EVELJ": esays}
    for f in ("EM#GRATH", "EM#TESSA", "EM#QFIST", "EM#PELL"):
        sm[f] = say_map(decomp, f + ".d", get)

    def path_text(nodes):
        return " ".join(sm.get(n[0], {}).get(n[1], "") for n in nodes)

    # Grath's close, the bow, the farmer's thanks.
    gs = [k for k, v in states.items() if k[0] == "EM#GRATH" and 'Global("EM#Q","GLOBAL",7)' in v["trig"]]
    if len(gs) != 1:
        err("EM#GRATH has %d start states at EM#Q 7, want 1" % len(gs))
    else:
        t = states[gs[0]]["trig"]
        for n in BG1 + ('Global("EM#QGrath","GLOBAL",1)', 'Global("EM#QGClose","GLOBAL",0)', 'InParty("EM#EVELY")', 'AreaCheck("BG3300")',
                        'OR(2)Global("EM#Q","GLOBAL",7)Global("EM#Q","GLOBAL",8)'):
            if n not in t:
                err("Grath's close start state lacks " + n)
        for label, items, dead in (("with the bow", {"EM#BOW"}, ()), ("without the bow", (), ()),
                                   ("with the farmer dead", {"EM#BOW"}, {"EM#TESSA"}),
                                   ("with the son dead", {"EM#BOW"}, {"EM#TESS2"}),
                                   ("with the daughter dead", (), {"EM#TESS3"})):
            w = world_of(items=items, dead=dead)
            paths = walk_world(states, gs[0], w, "Grath's close " + label)
            if len(paths) != 1:
                err("Grath's close %s has %d paths, want 1" % (label, len(paths)))
                continue
            nodes, acts = paths[0]
            a, text = " ".join(acts), path_text(nodes)
            for n in ('GiveItemCreate("EM#BOW2","EM#EVELY",0,0,0)', 'SetGlobal("EM#QGClose","GLOBAL",1)', "EscapeAreaDestroy("):
                if n not in a:
                    err("Grath's close %s never reaches %s" % (label, n))
            if "good wood" not in text.lower() or "dogs" not in text:
                err("Grath's close %s lacks his bow line or his dog line" % label)
            if "EM#BOW" in items:
                for n in ('TakePartyItem("EM#BOW")', 'DestroyItem("EM#BOW")'):
                    if n not in a:
                        err("Grath's close %s never reaches %s" % (label, n))
                if "This is made the same way" in text:
                    err("Grath's close %s says the line for no bow" % label)
            else:
                if "TakePartyItem" in a or "DestroyItem" in a:
                    err("Grath's close %s takes or destroys an item" % label)
                if "I would have liked to see the old one. This is made the same way." not in text:
                    err("Grath's close %s has not his other line" % label)
            if "farmer dead" in label:
                if "you gave us our lives" in text or "stood by us" in text:
                    err("the farmer thanks them in Grath's close although he is dead")
            elif "dead" in label:
                # A child died at the camp: the short thanks, nothing about the boy or the girl (@2162).
                if "stood by us" not in text or "you gave us our lives" in text or "My boy is mending" in text or "My girl sleeps" in text:
                    err("Grath's close %s: the farmer's thanks must be the short one without the children" % label)
            elif "you gave us our lives" not in text or "My boy is mending" not in text or "stood by us" in text:
                err("the farmer does not give the full thanks in Grath's close %s" % label)
    # The farmer's own thanks when Grath fell, and the Flaming Fist guard.
    fs = [k for k, v in states.items() if k[0] == "EM#TESSA" and 'Global("EM#QGrath","GLOBAL",3)' in v["trig"]]
    if len(fs) != 2:
        err("EM#TESSA has %d start states for EM#QGrath 3, want 2 (the full thanks and the short one)" % len(fs))
    else:
        for k in fs:
            t = states[k]["trig"]
            for n in BG1 + ('OR(2)Global("EM#Q","GLOBAL",7)Global("EM#Q","GLOBAL",8)', 'Global("EM#QGClose","GLOBAL",0)', 'AreaCheck("BG3300")'):
                if n not in t:
                    err("the farmer's close start state lacks " + n)
        for label, dead in (("all three alive", ()), ("the son dead", {"EM#TESS2"}), ("the daughter dead", {"EM#TESS3"}),
                            ("both children dead", {"EM#TESS2", "EM#TESS3"})):
            w = world_of(dead=dead, EM__QGrath=3)
            mine = [k for k in fs if cond_true(states[k]["trig"], w)]
            if len(mine) != 1:
                err("the farmer's close with %s has %d start states that hold, want exactly 1" % (label, len(mine)))
                continue
            paths = walk_world(states, mine[0], w, "the farmer's close with " + label)
            if not paths or any('SetGlobal("EM#QGClose","GLOBAL",1)' not in " ".join(a) for _n, a in paths) \
                    or not all("Grath" in path_text(n) for n, _a in paths):
                err("the farmer's close with %s does not name Grath and set EM#QGClose 1" % label)
            text = " ".join(path_text(n) for n, _a in paths)
            if dead:
                if "children" in text.split("Say it for both")[0] or "stood by us" not in text:
                    err("the farmer's close with %s must be the short thanks without the children" % label)
            elif "my children" not in text:
                err("the farmer's close with %s must be the full thanks" % label)
    fi = [k for k, v in states.items() if k[0] == "EM#QFIST"]
    starts = [k for k in fi if states[k]["trig"]]
    if len(starts) != 1:
        err("EM#QFIST has %d start states, want 1" % len(starts))
    else:
        t = states[starts[0]]["trig"]
        for n in BG1 + ('OR(2)Global("EM#Q","GLOBAL",7)Global("EM#Q","GLOBAL",8)', 'Global("EM#QJoram","GLOBAL",2)', 'Global("EM#QFClose","GLOBAL",0)', 'AreaCheck("BG3300")'):
            if n not in t:
                err("the Fist guard's start state lacks " + n)
        paths = walk_world(states, starts[0], world_of(EM__QJoram=2), "the Fist guard's talk")
        if not paths or any('SetGlobal("EM#QFClose","GLOBAL",1)' not in " ".join(a) or "EscapeAreaDestroy(" not in " ".join(a)
                            for _n, a in paths) or not all("cells" in path_text(n) for n, _a in paths):
            err("the Fist guard's talk lacks 'cells', EM#QFClose 1 or his leaving")
    # Pell's close.
    ps = [k for k, v in states.items() if k[0] == "EM#PELL" and 'Global("EM#QPell","GLOBAL",0)' in v["trig"]]
    if len(ps) != 2:
        err("EM#PELL has %d close start states, want 2" % len(ps))
    for k in ps:
        t = states[k]["trig"]
        for n in BG1 + ('OR(2)Global("EM#Q","GLOBAL",7)Global("EM#Q","GLOBAL",8)', 'Global("EM#QPellW","GLOBAL",2)', 'InParty("EM#EVELY")'):
            if n not in t:
                err("a Pell close start state lacks " + n)
    for val, gold in ((2, True), (1, False)):
        mine = [k for k in ps if 'Global("EM#Pell","GLOBAL",%d)' % val in states[k]["trig"]]
        if len(mine) != 1:
            err("EM#PELL has %d close states for EM#Pell %d, want 1" % (len(mine), val))
            continue
        paths = walk_world(states, mine[0], world_of(EM__Pell=val, EM__QPell=0), "Pell's close")
        if not paths:
            err("Pell's close for EM#Pell %d has no path" % val)
        for nodes, acts in paths:
            a, text = " ".join(acts), path_text(nodes)
            if 'SetGlobal("EM#QPell","GLOBAL",1)' not in a:
                err("Pell's close for EM#Pell %d never sets EM#QPell 1" % val)
            if ("GiveGoldForce(9)" in a) != gold:
                err("Pell's close for EM#Pell %d %s GiveGoldForce(9)" % (val, "lacks" if gold else "has"))
            if "You were right" not in text:
                err("Pell's close for EM#Pell %d has no apology from her" % val)
            if gold and "You were right. It won't cost you anything to hear it, for once." not in text:
                err("Pell's close for EM#Pell 2 lacks her apology line")
            if gold and "difference between twelve and three" not in text:
                err("Pell's close for EM#Pell 2 does not say the difference between twelve and three")
            if not gold and "told you so" not in text.lower():
                err("Pell's close for EM#Pell 1 has no 'told you so'")
    # The closing talk: three exclusive opening states; every world reaches EM#Q 8, EM#QTalk 0 and the right entry.
    starts = [k for k, v in states.items() if k[0] == "EM#EVELJ" and 'Global("EM#QTalk","GLOBAL",3)' in v["trig"]]
    if len(starts) != 3:
        err("EM#EVELJ has %d closing-talk start states, want 3" % len(starts))
    for k in starts:
        for n in BG1:
            if n not in states[k]["trig"]:
                err("a closing-talk start state lacks " + n)
    entries = {n: tra.get(n, "") for n in closen}
    for g in (0, 1, 2, 3):
        for j in (1, 2, 3):
            for t in (19, 20):
                w = world_of(EM__QGrath=g, EM__QJoram=j, EM__Talk=t, EM__QTalk=3)
                what = "the closing talk (QGrath %d, QJoram %d, Talk %d)" % (g, j, t)
                hit = [k for k in starts if cond_true(states[k]["trig"], w)]
                if len(hit) != 1:
                    err("%s opens with %d start states, want 1" % (what, len(hit)))
                    continue
                paths = walk_world(states, hit[0], w, what)
                if not paths:
                    err(what + " has no path")
                for nodes, acts in paths:
                    a, text = " ".join(acts), path_text(nodes)
                    for n in ('SetGlobal("EM#Q","GLOBAL",8)', 'SetGlobal("EM#QTalk","GLOBAL",0)', "AddJournalEntry("):
                        if n not in a:
                            err("%s never reaches %s" % (what, n))
                    if not (re.findall(r"EraseJournalEntry\(#?(\d+)\)", a) and
                            {get(int(x)) for x in re.findall(r"EraseJournalEntry\(#?(\d+)\)", a)} == {tra.get(n) for n in openn}):
                        err("%s does not erase every open quest entry" % what)
                    m = re.search(r"AddJournalEntry\(#?(\d+),QUEST_DONE\)", a)
                    j_text = (get(int(m.group(1))) or "") if m else ""
                    if not m:
                        err("%s writes no QUEST_DONE entry" % what)
                    want = "Grath was an honest man" if g == 2 else "Flaming Fist" if j == 2 else "Joram is dead"
                    if want not in j_text:
                        err("%s writes the wrong close entry (wants '%s')" % (what, want))
                    if g == 2:
                        if "Mother will be thrilled" in text or "I am not leaving" not in text:
                            err(what + " is not the sombre talk that stays in the party")
                    else:
                        if "Mother will be thrilled" not in text:
                            err(what + " lacks her laugh at herself")
                        if g == 1 and "only honest man in the woods" not in text:
                            err(what + " lacks the joke about the only honest man in the woods")
                        if g == 3 and "Grath is dead" not in text:
                            err(what + " does not mention that Grath is dead")
                        if j == 2 and "cells" not in text:
                            err(what + " does not mention Joram taken away")
                    if (t > 19) != ("man on the ridge" in text):
                        err(what + " refers to talk 10 wrongly (only when it has played)")
                    if not any(e["reply"] for n in nodes for e in states[n]["edges"]):
                        err(what + " offers no reply")
                    for word in ("lol", "haha"):
                        if word in text.lower():
                            err(what + " has a joke word")
    for num, bad in ((2131, "you both"), (2117, "two strangers"), (2135, "the pair of you"), (2121, "unslings")):
        if bad in tra.get(num, ""):
            err("@%d still says '%s' (party size or who carries the bow)" % (num, bad))
    if tra.get(2133, "")[:60] == tra.get(2136, "")[:60] or "You were right. It won't cost" in tra.get(2136, ""):
        err("@2133 and @2136 repeat the same apology")
    for n, t in entries.items():
        if not t.startswith("Tracks the Wrong Way"):
            err("@%d does not start with the quest title" % n)
    # Elara and Isolde: one line each in the closing talk, only with their joined dialogues.
    have_e = os.path.isfile(os.path.join(ov, "ED#ELARJ.DLG")) or os.path.isfile(os.path.join(ov, "ED#ELARJ.dlg"))
    have_i = os.path.isfile(os.path.join(ov, "IS#ISOLJ.DLG")) or os.path.isfile(os.path.join(ov, "IS#ISOLJ.dlg"))
    tail1 = [("EM#EVELJ", lab) for lab, t in esays.items() if "Thank you for walking all of it with me" in t]
    tail2 = [("EM#EVELJ", lab) for lab, t in esays.items() if "The road is long" in t]
    sleeping = '!StateCheck("%s",STATE_SLEEPING)'
    for have, who, dlg, target, name in ((have_e, "ED#ELARA", "ED#E2J", tail1, "EM#QElara2"),
                                         (have_i, "IS#ISOL", "IS#I2J", tail2, "EM#QIsolde2")):
        if len(target) != 1:
            err("the closing talk has %d states for %s's hook, want 1" % (len(target), dlg))
            continue
        mine = [e for e in states[target[0]]["edges"] if e["to"] and e["to"][0] == dlg]
        if have:
            if len(mine) != 1:
                err("%s has %d lines in the closing talk, want 1" % (dlg, len(mine)))
            for e in mine:
                for n in ('InParty("%s")' % who, 'IsValidForPartyDialogue("%s")' % who, sleeping % who,
                          'Global("%s","GLOBAL",0)' % name, 'GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)'):
                    if n not in e["cond"]:
                        err("%s's closing line lacks %s" % (dlg, n))
                if 'SetGlobal("%s","GLOBAL",1)' % name not in e["act"]:
                    err("%s's closing line does not set %s" % (dlg, name))
                if 'SetGlobal("ED#' in e["act"] or 'SetGlobal("IS#' in e["act"]:
                    err("a closing line writes an ED# or IS# global")
        elif mine:
            err("%s is not installed but its closing line is compiled" % dlg)
    # No ED# or IS# names in the new quest files without those mods.
    for name in ("EM#QFIST.d", "EM#QFIST.baf", "EM#TESSA.baf", "EM#GRATH.d"):
        path = os.path.join(decomp, name)
        if os.path.isfile(path):
            text = open(path, encoding="latin-1").read()
            for pre, have in (("ED#", have_e), ("IS#", have_i)):
                if not have and pre in text:
                    err("%s mentions %s without that mod" % (name, pre))
    # The scripts that open the talks: the BG1 gates, the quest values, a latch, the dialogue started.
    for fname, needs in (("EM#GFOE.baf", ('Global("EM#Q","GLOBAL",7)', 'Global("EM#QGrath","GLOBAL",1)', 'Global("EM#QGClose","GLOBAL",0)')),
                         ("EM#TESSA.baf", ('Global("EM#Q","GLOBAL",7)', 'Global("EM#QGrath","GLOBAL",3)', 'Global("EM#QGClose","GLOBAL",0)')),
                         ("EM#QFIST.baf", ('Global("EM#Q","GLOBAL",7)', 'Global("EM#QJoram","GLOBAL",2)', 'Global("EM#QFClose","GLOBAL",0)')),
                         ("EM#PELL.baf", ('Global("EM#Q","GLOBAL",7)', 'Global("EM#QPell","GLOBAL",0)', 'Global("EM#QPellW","GLOBAL",2)'))):
        bl = read_blocks(decomp, fname)
        if bl is None:
            continue
        op = [b for b in bl if all(n in b for n in needs) and re.search(r"Dialog|StartDialog", b)]
        if fname != "EM#PELL.baf" and op and 'OR(2)Global("EM#Q","GLOBAL",7)Global("EM#Q","GLOBAL",8)' not in op[0]:
            err("%s's close block does not accept EM#Q 7 or 8" % fname)
        if fname in ("EM#GFOE.baf", "EM#TESSA.baf"):
            rm = [b for b in bl if "DestroySelf()" in b and 'GlobalGT("EM#Q","GLOBAL",6)' in b and 'AreaCheck("BG2900")' in b]
            if len(rm) != 1:
                err("%s has %d blocks that remove the camp copies at EM#Q 7, want 1" % (fname, len(rm)))
            for b in rm:
                for n in BG1:
                    if n not in b:
                        err("%s's camp removal block lacks %s" % (fname, n))
        if len(op) != 1:
            err("%s has %d blocks that open the close talk, want 1" % (fname, len(op)))
            continue
        for n in BG1 + ("CombatCounter(0)", "!See([ENEMY])", "Range(Player1,"):
            if n not in op[0]:
                err("%s's close block lacks %s" % (fname, n))
        if not re.search(r'SetGlobal\("EM#\w+","(LOCALS|GLOBAL)",1\)', op[0]):
            err("%s's close block sets no latch" % fname)


def check_final(decomp, tlk, mod):
    """The final whole-branch review fixes: the rewards, the order of Evelyn's story blocks, the early-kill ruling,
    the camp end-of-fight block, the strings."""
    get = tlk_loader(tlk)
    tra = tra_loader(os.path.join(mod, "tra", "english", "bg1_story.tra"))
    blocks = read_blocks(decomp, "EM#EVELY.baf")
    if blocks is not None:
        drivers = [i for i, b in enumerate(blocks) if 'GlobalGT("EM#QTalk","GLOBAL",0)' in b and "StartDialog" in b]
        if len(drivers) != 1:
            err("EM#EVELY.baf has %d EM#QTalk drivers, want 1" % len(drivers))
        else:
            di = drivers[0]
            d = blocks[di]
            # The driver is self-limiting for talk 1: only on the farm, only with Joram alive.
            for n in ('OR(2)!Global("EM#QTalk","GLOBAL",1)AreaCheck("BG2800")', 'OR(2)!Global("EM#QTalk","GLOBAL",1)!Dead("EM#JORAM")'):
                if n not in d:
                    err("the EM#QTalk driver lacks " + n)
            # Every block that only records state sits above the driver.
            def idx(*needles, without=()):
                return [i for i, b in enumerate(blocks) if all(n in b for n in needles) and not any(w in b for w in without)]
            records = {
                "Grath's fall (EM#QGrath 3)": idx('SetGlobal("EM#QGrath","GLOBAL",3)'),
                "the reputation for killing Grath (EM#QRep)": idx('SetGlobal("EM#QRep","GLOBAL",1)'),
                "the early-kill reputation (EM#QRepJ)": idx('SetGlobal("EM#QRepJ","GLOBAL",1)'),
                "Joram's death in the cave": idx('SetGlobal("EM#QJoram","GLOBAL",1)', 'Dead("EM#JORAM")', without=("CreateCreature(",)),
                "Joram's death before the cave": idx('SetGlobal("EM#QJoram","GLOBAL",3)', 'Dead("EM#JORAM")', without=("CreateCreature(",)),
                "the early-kill fallback": idx('SetGlobal("EM#Q","GLOBAL",6)', 'Global("EM#QJoram","GLOBAL",3)'),
                "the arrival in Beregost (EM#QArr)": idx('SetGlobal("EM#QArr","GLOBAL",1)'),
                "Grath's skip": idx('Dead("EM#GRATH")', 'SetGlobal("EM#QGClose","GLOBAL",1)'),
                "the farmer's skip": idx('Dead("EM#TESSA")', 'SetGlobal("EM#QGClose","GLOBAL",1)', without=("CreateCreature(",)),
                "the Fist guard's skip": idx('Dead("EM#QFIST")', 'SetGlobal("EM#QFClose","GLOBAL",1)', without=("CreateCreature(",)),
                "Pell's skip": idx('Dead("EM#PELL")', 'SetGlobal("EM#QPell","GLOBAL",1)'),
            }
            for what, hits in records.items():
                if len(hits) < 1:
                    err("no block records " + what)
                for i in hits:
                    if i > di:
                        err("the block that records %s (number %d) is below the EM#QTalk driver (number %d)" % (what, i + 1, di + 1))
            # The skips of the close come before every creation block of the close (the Tessans never spawn and flee).
            made = idx('CreateCreature(', 'AreaCheck("BG3300")', 'Global("EM#Q","GLOBAL",7)')
            skips = [i for w, hits in records.items() if "skip" in w for i in hits]
            if made and skips and max(skips) > min(made):
                err("a skip block of the close (number %d) is below a creation block of the close (number %d)" % (max(skips) + 1, min(made) + 1))
        # The early kill: the rep applies below EM#Q 4 (also before the offer is accepted), the fallback only at EM#Q 2 or 3.
        rep = [b for b in blocks if 'SetGlobal("EM#QRepJ","GLOBAL",1)' in b]
        if len(rep) != 1 or "ReputationInc(-2)" not in rep[0] or 'Global("EM#QJoram","GLOBAL",3)' not in rep[0] \
                or 'GlobalLT("EM#Q","GLOBAL",4)' not in rep[0] or 'Global("EM#QRepJ","GLOBAL",0)' not in rep[0] \
                or 'GlobalGT("EM#Q","GLOBAL",1)' in rep[0]:
            err("the early-kill reputation block (EM#QJoram 3, EM#Q below 4 with no lower bound, latch EM#QRepJ) is wrong")
        fb = [b for b in blocks if 'SetGlobal("EM#Q","GLOBAL",6)' in b and 'Global("EM#QJoram","GLOBAL",3)' in b]
        if len(fb) != 1 or 'GlobalGT("EM#Q","GLOBAL",1)' not in fb[0] or 'GlobalLT("EM#Q","GLOBAL",4)' not in fb[0] \
                or "ReputationInc" in fb[0]:
            err("the early-kill fallback must need EM#Q above 1 and below 4 and leave the reputation to its own block")
        # The end of the camp fight: wherever Evelyn rejoins.
        eof = [b for b in blocks if 'SetGlobal("EM#Q","GLOBAL",5)' in b and 'SetGlobal("EM#QTalk","GLOBAL",2)' in b]
        if len(eof) != 1:
            err("EM#EVELY.baf has %d end-of-camp-fight blocks, want 1" % len(eof))
        else:
            for n in BG1 + ("InParty(Myself)", 'Global("EM#Q","GLOBAL",4)', 'NumDeadGT("EM#QF2",5)'):
                if n not in eof[0]:
                    err("the end-of-camp-fight block lacks " + n)
            if "AreaCheck(" in eof[0]:
                err("the end-of-camp-fight block must not need the camp (the talk plays wherever she rejoins)")
    # The early-kill start state of the clue talk needs Joram alive.
    states = load_walk().load_dir(decomp)
    t1 = [v for k, v in states.items() if k[0] == "EM#EVELJ" and 'Global("EM#QTalk","GLOBAL",1)' in v["trig"]]
    if len(t1) != 1 or 'Exists("EM#JORAM")' not in t1[0]["trig"] or '!Dead("EM#JORAM")' not in t1[0]["trig"]:
        err("the clue talk's start state needs Exists and !Dead of EM#JORAM")
    # The rewards: every transition that ends the quest (EM#Q 8) gives 2500 XP to the party; reputation +1 exactly on
    # the good ends (the close entries @2159 and @2160), none on the dark end (@2161).
    good = {tra.get(2159), tra.get(2160)}
    dark = tra.get(2161)
    ends = [(k, e) for k, v in states.items() if k[0] == "EM#EVELJ" for e in v["edges"] if 'SetGlobal("EM#Q","GLOBAL",8)' in e["act"]]
    if len(ends) != 6:
        err("EM#EVELJ has %d transitions that set EM#Q 8, want 6" % len(ends))
    for k, e in ends:
        a = e["act"]
        if "AddexperienceParty(2500)" not in a:
            err("the transition of %s that sets EM#Q 8 gives no AddexperienceParty(2500)" % k[1])
        m = re.search(r"AddJournalEntry\(#?(\d+)", a)
        entry = get(int(m.group(1))) if m else None
        if entry in good and "ReputationInc(1)" not in a:
            err("the good end of %s gives no ReputationInc(1)" % k[1])
        if entry == dark and "ReputationInc" in a:
            err("the dark end of %s gives reputation" % k[1])
        if entry not in good and entry != dark:
            err("the transition of %s that sets EM#Q 8 has an unknown close entry" % k[1])
    # The strings: no unused placeholder, the journal entry of the farm matches the clue talk.
    for n in (2015, 2016, 2018, 2019):
        if n in tra:
            err("bg1_story.tra still has the unused string @%d" % n)
    if "placeholder" in open(os.path.join(mod, "tra", "english", "bg1_story.tra"), encoding="utf-8").read().lower():
        err("bg1_story.tra still talks about placeholders")
    if "away from the road" in tra.get(2052, "") or "along the road" not in tra.get(2052, ""):
        err("the farm journal entry (@2052) does not match the ruts of the clue talk (@2041)")


def check_portraits(ov):
    """Task 7b: the four quest NPCs carry their own portraits (CRE 0x34 small, 0x3c large) and the
    BMPs are 24-bit, uncompressed, of the right size (L 210x330, S 54x84)."""
    for crename, stem in (("EM#JORAM", "EM#JORA"), ("EM#GRATH", "EM#GRAT"), ("EM#TESSA", "EM#ALDO"), ("EM#PELL", "EM#PELL")):
        d = cre(ov, crename)
        if d is not None:
            for off, suffix in ((0x34, "S"), (0x3c, "L")):
                got = cstr(d, off, 8)
                if got != stem + suffix:
                    err("%s.CRE offset 0x%x is %r, want %r" % (crename, off, got, stem + suffix))
        for suffix, (w, h) in (("L", (210, 330)), ("S", (54, 84))):
            raw = need(os.path.join(ov, "%s%s.BMP" % (stem, suffix)))
            if raw is None:
                continue
            gw, gh = struct.unpack("<ii", raw[18:26])
            bpp, comp = struct.unpack("<H", raw[28:30])[0], struct.unpack("<I", raw[30:34])[0]
            if raw[:2] != b"BM" or (gw, abs(gh), bpp, comp) != (w, h, 24, 0):
                err("%s%s.BMP is %dx%d %d-bit (compression %d), want %dx%d 24-bit uncompressed" % (stem, suffix, gw, abs(gh), bpp, comp, w, h))


def main(argv):
    if len(argv) not in (4, 6):
        print(__doc__, file=sys.stderr)
        return 2
    ov, tlk, mod = argv[1:4]
    check_creatures(ov, tlk, mod)
    check_portraits(ov)
    if len(argv) == 6:
        check_driver(argv[4], argv[5])
        check_step1(argv[4], tlk)
        check_step2(argv[4], tlk, mod)
        check_step3(argv[4], tlk, mod, ov)
        check_step45(argv[4], tlk, mod, ov)
        check_close(argv[4], tlk, mod, ov)
        check_final(argv[4], tlk, mod)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
