#!/usr/bin/env python3
"""Checks of the eight story scenes with the party, Evelyn build (EM#Story1-8).

Usage: python3 -I tools/tests/party_story_check.py DIR [AREA_PREFIX] [elara] [isolde]

DIR holds the decompiled files of an installed game: EM#EVELY.baf and EM#EVELJ.d.
AREA_PREFIX is the BG1 area prefix (BG on EET). "elara" / "isolde" name the partner
mods installed (their join files ED#ELARJ / IS#ISOLJ exist); with none, the game is
bare EET and no scene may exist. The sources in the repo (lib/party_story.tpa,
bg1/dlg/party_story.d, bg1_group.tra) are always checked. Prints "check: <reason>"
lines and exits 1 on a failure.

The design is "Shared design: story scenes" (the trigger table) with the rulings of
the controller (scene 5 on Teth, scene 6 with two raise blocks).

  story_raise       one raise block per scene (two for scene 6) with the table's
                    condition and nothing weaker: Evelyn in the party and one of
                    Elara and Isolde (OR(2)), both BG1 gates, EM#Story<n> at 0,
                    IS#Story<n> not 2, no earlier EM#Story<k> at 1. Scene 4 needs a
                    city area and EM#WDBaldur not 1; scene 5 CHAPTER 6, Teth above 0
                    and EM#WDCandle not 1; scene 6 CHAPTER 7 and one OR(2) per
                    companion (not in the party, or her talk 9 is 2); scene 7
                    SarevokBehavior above 0; scene 8 EnteredElderCity 1
  story_once        one start block per scene (StartDialogueNoSet(Player1)): Evelyn
                    and the player valid, a partner in the party, every partner in
                    the party valid, no combat, no enemy, no talk 9 ready, no quest
                    talk ready, IS#Story<n> not 2; one start state per scene in
                    EM#EVELJ with the gates, that sets EM#Story<n> 2 on every first
                    transition; only the dialogue writes 2
  story_drop        scenes 1-5 drop 1 to 3 when the chapter is past them, every scene
                    drops 1 to 3 when the Isolde build played it (IS#Story<n> 2)
  story_ch7_order   scenes 6, 7 and 8 raise in order, scene 6 has two raise blocks,
                    every start block waits for every talk 9
  story_top         story blocks above every ordinary block of the script, below
                    component 1's and the quest talk blocks
  story_lines       (source) every Elara line is behind InParty("ED#ELARA") and the
                    guard macros, every Isolde line behind InParty("IS#ISOL"), an
                    Evelyn line before and after each conditional block, no line
                    names the other partner, 2-3 player replies, text only in the .tra
  no_partner_bare   without a partner nothing of the scenes is installed and the
                    source compiles them only when a join file exists
"""
import os
import re
import sys

repo = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
args = sys.argv[1:]
d = args[0] if args else "."
rest = args[1:]
pre = "BG"
if rest and rest[0] not in ("elara", "isolde"):
    pre = rest[0]
    rest = rest[1:]
partners = [x for x in rest if x in ("elara", "isolde")]
failed = 0


def fail(msg):
    global failed
    print("check: " + msg)
    failed = 1


def rd(p):
    try:
        return open(p, encoding="latin-1").read()
    except OSError:
        return None


EM = os.path.join(repo, "EM_Evelyn")
baf = rd(os.path.join(d, "EM#EVELY.baf"))
dlg = rd(os.path.join(d, "EM#EVELJ.d"))
if baf is None:
    fail("EM#EVELY.baf was not decompiled")
if dlg is None:
    fail("EM#EVELJ.d was not decompiled")
if baf is None or dlg is None:
    sys.exit(1)

BG1 = ('GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)')
ELARA = 'InParty("ED#ELARA")'
ISOL = 'InParty("IS#ISOL")'
EM_S = 'Global("EM#Story%d","GLOBAL",%s)'
IS_S = 'Global("IS#Story%d","GLOBAL",2)'
# Her own talk 9 is bare (she is in the party); a partner's talk 9 stays 1 when the partner leaves
# the party with it ready, so it counts only while that partner is in the party.
T9 = ['!Global("EM#Talk9","GLOBAL",1)']
T9G = [['!Global("ED#ElaraTalk9","GLOBAL",1)', '!InParty("ED#ELARA")'],
       ['!Global("IS#Talk9","GLOBAL",1)', '!InParty("IS#ISOL")']]
T9S = ['OR(2)' + ''.join(g) for g in T9G]


def parse_blocks(text):
    out = []
    for m in re.finditer(r"^IF\n(.*?)^THEN\n(.*?)^END", text, re.M | re.S):
        lines = [re.sub(r"\s*//.*$", "", l).strip() for l in m.group(1).split("\n") if l.strip()]
        conds, groups, i = [], [], 0
        while i < len(lines):
            mo = re.match(r"OR\((\d+)\)$", lines[i])
            if mo:
                n = int(mo.group(1))
                groups.append(lines[i + 1:i + 1 + n])
                i += 1 + n
            else:
                conds.append(lines[i])
                i += 1
        out.append({"conds": conds, "groups": groups, "act": m.group(2), "text": m.group(0)})
    for i, b in enumerate(out):
        b["i"] = i
    return out


def has_group(b, items):
    return any(sorted(g) == sorted(items) for g in b["groups"])


blocks = parse_blocks(baf)
# The group-talk start blocks also name the story globals (they wait for a ready scene), but they are
# talk blocks, not story blocks (group_check.py checks them).
story = [b for b in blocks if "EM#Story" in b["text"] and not re.search(r"EM#Talk[EIGC]\b", b["text"])]


def sets(b, n, v):
    return 'SetGlobal("EM#Story%d","GLOBAL",%d)' % (n, v) in b["act"]


def no_partner_bare():
    """Installed side for a bare game, and the source side always."""
    if not partners and ("EM#Story" in baf or "EM#Story" in dlg):
        fail("no_partner_bare: EM#Story in EM#EVELY.baf or EM#EVELJ.d although neither Elara nor Isolde is installed")
    tpa = rd(os.path.join(EM, "lib", "party_story.tpa"))
    tp2 = rd(os.path.join(EM, "EM_Evelyn.tp2")) or ""
    if tpa is None:
        fail("no_partner_bare: lib/party_story.tpa is missing")
        return
    c = re.sub(r"//[^\n]*", "", tpa)
    for f in ("party_story.d", "party_story.baf"):
        if len(re.findall(re.escape(f), c)) != 1:
            fail("no_partner_bare: lib/party_story.tpa names %s %d times (want once)" % (f, len(re.findall(re.escape(f), c))))
    m = re.search(r"ACTION_IF\s*\(\s*FILE_EXISTS_IN_GAME\s+~ED#ELARJ\.DLG~\s+OR\s+FILE_EXISTS_IN_GAME\s+~IS#ISOLJ\.DLG~\s*\)\s*BEGIN", c)
    if not m:
        fail("no_partner_bare: lib/party_story.tpa has no ACTION_IF (ED#ELARJ.DLG OR IS#ISOLJ.DLG exists) BEGIN")
    else:
        depth, end = 1, None
        for t in re.finditer(r"\b(BEGIN|END)\b", c[m.end():]):
            depth += 1 if t.group(1) == "BEGIN" else -1
            if depth == 0:
                end = m.end() + t.start()
                break
        inner = c[m.end():end] if end else ""
        for f in ("party_story.d", "party_story.baf"):
            if f not in inner:
                fail("no_partner_bare: %s is not inside the join-file check of lib/party_story.tpa" % f)
        if "EXTEND_TOP" not in inner or "EM#EVELY.BCS" not in inner:
            fail("no_partner_bare: the EXTEND_TOP of EM#EVELY.BCS is not inside the join-file check")
    for var, f in (("em_st_eo", "ED#ELARJ"), ("em_st_io", "IS#ISOLJ")):
        if not re.search(r"OUTER_SPRINT\s+%s\s+~/\*~" % var, c) or "FILE_EXISTS_IN_GAME ~%s.DLG~" % f not in c:
            fail("no_partner_bare: lib/party_story.tpa does not turn %s lines into a comment without %s.DLG" % (f, f))
    # Order in the tp2: after banters (join files and EM#EVELJ exist), before the quest story
    # (whose start block stays above), component 1 later still.
    a, b, c1 = (tp2.find(x) for x in ("lib/party_story.tpa", "lib/story.tpa", "BEGIN @4"))
    if a < 0:
        fail("no_partner_bare: EM_Evelyn.tp2 does not include lib/party_story.tpa")
    elif not (tp2.find("lib/banters.tpa") < a < b < c1):
        fail("no_partner_bare: lib/party_story.tpa must be included after banters.tpa and before story.tpa and component 1")


if not partners:
    no_partner_bare()
    if not failed:
        print("party_story_check: all checks passed (no partner: no story scenes)")
    sys.exit(failed)

# --- classify the script blocks --------------------------------------------------
raise_b, start_b, drop_b, cross_b = {}, {}, {}, {}
for b in story:
    if "StartDialog" in b["act"]:
        for n in range(1, 9):
            if EM_S % (n, "1") in b["conds"]:
                start_b.setdefault(n, []).append(b)
        continue
    kind = False
    for n in range(1, 9):
        if sets(b, n, 1):
            raise_b.setdefault(n, []).append(b)
            kind = True
        if sets(b, n, 3):
            (cross_b if IS_S % n in b["conds"] else drop_b).setdefault(n, []).append(b)
            kind = True
    if not kind:
        fail("story_once: a script block names EM#Story but neither raises, drops nor starts a scene:\n" + b["text"].strip())

if re.search(r'SetGlobal\("(?:IS#Story|ED#)', baf) or re.search(r'SetGlobal\("IS#Story', dlg):
    fail("story_once: something writes IS#Story (it is the Isolde build's)")

# --- story_raise -----------------------------------------------------------------
cities = ["%s%s" % (pre, c) for c in ("0100", "0200", "0300", "0600", "0700", "0800", "1100", "1300")]
S6 = ['Global("EM#Story6","GLOBAL",2)', 'Global("EM#Story6","GLOBAL",3)']
S7 = ['Global("EM#Story7","GLOBAL",2)', 'Global("EM#Story7","GLOBAL",3)']
TALK9 = [['!InParty("ED#ELARA")', 'Global("ED#ElaraTalk9","GLOBAL",2)'],
         ['!InParty("IS#ISOL")', 'Global("IS#Talk9","GLOBAL",2)'],
         ['!InParty("EM#EVELY")', 'Global("EM#Talk9","GLOBAL",2)']]
PARTNER_OR = [ELARA, ISOL]
TABLE = {
    1: (['Global("CHAPTER","GLOBAL",3)'], []),
    2: (['Global("CHAPTER","GLOBAL",4)'], []),
    3: (['Global("CHAPTER","GLOBAL",5)'], []),
    4: (['Global("CHAPTER","GLOBAL",5)', '!Global("EM#WDBaldur","GLOBAL",1)'], [['AreaCheck("%s")' % c for c in cities]]),
    5: (['Global("CHAPTER","GLOBAL",6)', 'GlobalGT("Teth","GLOBAL",0)', '!Global("EM#WDCandle","GLOBAL",1)'], []),
    6: (['Global("CHAPTER","GLOBAL",7)'], TALK9),
    7: (['GlobalGT("SarevokBehavior","GLOBAL",0)'], [S6]),
    8: (['Global("EnteredElderCity","GLOBAL",1)'], [S6, S7]),
}
for n in range(1, 9):
    bl = raise_b.get(n, [])
    nb = 2 if n == 6 else 1
    if len(bl) != nb:
        fail("story_raise: %d raise blocks for scene %d (want %d)" % (len(bl), n, nb))
        continue
    want, wgroups = TABLE[n]
    variants = [(want, wgroups)]
    if n == 6:
        variants = [(want, wgroups), (['Global("CHAPTER","GLOBAL",7)', 'GlobalGT("SarevokBehavior","GLOBAL",0)'], [])]
    for b in bl:
        v = [x for x in variants if len(x[1]) + 1 == len(b["groups"])]
        if not v:
            fail("story_raise: scene %d raise block has %d OR groups" % (n, len(b["groups"])))
            continue
        want, wgroups = v[0]
        need = list(BG1) + ['InParty(Myself)', EM_S % (n, "0"), '!' + IS_S % n] + want
        need += ['!' + EM_S % (k, "1") for k in range(1, n)]
        for c in need:
            if c not in b["conds"]:
                fail("story_raise: scene %d raise block lacks %s" % (n, c))
        got = sorted(sorted(g) for g in b["groups"])
        exp = sorted(sorted(g) for g in wgroups + [PARTNER_OR])
        if got != exp:
            fail("story_raise: scene %d raise block has OR groups %s, want %s" % (n, got, exp))
        extra = [c for c in b["conds"] if c not in need]
        if extra:
            fail("story_raise: scene %d raise block has conditions outside the table: %s" % (n, extra))
    if n == 6 and len(set(len(b["groups"]) for b in bl)) != 2:
        fail("story_raise: scene 6 needs one raise block with the three talk 9 groups and one without")

# --- story_once ------------------------------------------------------------------
SAFE = ["InParty(Myself)", "IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)",
        "!StateCheck(Myself,STATE_SLEEPING)", "CombatCounter(0)", "!See([ENEMY])",
        'Global("EM#QTalk","GLOBAL",0)'] + T9 + list(BG1)
for n in range(1, 9):
    bl = start_b.get(n, [])
    if len(bl) != 1:
        fail("story_once: %d start blocks for scene %d (want 1)" % (len(bl), n))
        continue
    b = bl[0]
    for c in SAFE + [EM_S % (n, "1"), '!' + IS_S % n]:
        if c not in b["conds"]:
            fail("story_once: scene %d start block lacks %s" % (n, c))
    for g in ([ELARA, ISOL], ['!InParty("ED#ELARA")', 'IsValidForPartyDialogue("ED#ELARA")'],
              ['!InParty("IS#ISOL")', 'IsValidForPartyDialogue("IS#ISOL")']):
        if not has_group(b, g):
            fail("story_once: scene %d start block lacks the OR group %s" % (n, g))
    # Scene 4 starts only in a city area, scene 5 only in Candlekeep (BG26xx): their lines name the place.
    for g in T9G:
        if not has_group(b, g):
            fail("story_once: scene %d start block lacks the OR group %s (a partner's talk 9 counts only while she is in the party)" % (n, g))
        if g[0] in b["conds"]:
            fail("story_once: scene %d start block has a bare %s" % (n, g[0]))
    want_g = 5 + (n in (4, 5))
    if len(b["groups"]) != want_g:
        fail("story_once: scene %d start block has %d OR groups (want %d)" % (n, len(b["groups"]), want_g))
    if n == 4 and not has_group(b, ['AreaCheck("%s")' % c for c in cities]):
        fail("story_once: scene 4 start block lacks the city area OR list")
    if n == 5 and not any(len(g) >= 1 and all(re.match(r'AreaCheck\("%s26\d\d"\)$' % pre, x) for x in g) for g in b["groups"]):
        fail("story_once: scene 5 start block lacks the Candlekeep area OR list")
    if "StartDialogNoSet(Player1)" not in b["act"] and "StartDialogueNoSet(Player1)" not in b["act"]:
        fail("story_once: scene %d start block does not use StartDialogueNoSet(Player1)" % n)

states = {}
for m in re.finditer(r"^IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/\s*)?)?~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END", dlg, re.M | re.S):
    states[int(m.group(2))] = (m.group(1), m.group(3))
for n in range(1, 9):
    st = [k for k, (t, _) in states.items() if re.search(r'(?<!!)Global\("EM#Story%d","GLOBAL",1\)' % n, t)]
    if len(st) != 1:
        fail("story_once: %d start states for scene %d in EM#EVELJ (want 1)" % (len(st), n))
        continue
    t, body = states[st[0]]
    tq = re.sub(r"\s+", "", t)
    need = list(BG1) + ['!' + IS_S % n] + T9 + T9S
    for c in need:
        if re.sub(r"\s+", "", c) not in tq:
            fail("story_once: the start state of scene %d lacks %s" % (n, c))
    if re.sub(r"\s+", "", "OR(2) " + ELARA + " " + ISOL) not in tq:
        fail("story_once: the start state of scene %d lacks OR(2) InParty Elara / Isolde" % n)
    trs = [x for x in re.split(r"(?m)^\s+(?=IF ~)", body) if x.startswith("IF ~")]
    if not trs or not all('SetGlobal("EM#Story%d","GLOBAL",2)' % n in x for x in trs):
        fail("story_once: a transition of the start state of scene %d does not set EM#Story%d 2" % (n, n))
if re.search(r'SetGlobal\("EM#Story\d","GLOBAL",[13]\)', dlg):
    fail("story_once: EM#EVELJ sets EM#Story to 1 or 3 (only the script does)")
if re.search(r'SetGlobal\("EM#Story\d","GLOBAL",2\)', baf):
    fail("story_once: the script sets EM#Story to 2 (only the dialogue does)")

# --- story_drop ------------------------------------------------------------------
DROP = {1: 3, 2: 4, 3: 5, 4: 5, 5: 6}
for n in range(1, 9):
    bl = drop_b.get(n, [])
    if n in DROP:
        if len(bl) != 1:
            fail("story_drop: %d chapter drop blocks for scene %d (want 1)" % (len(bl), n))
        else:
            want = [EM_S % (n, "1"), 'GlobalGT("CHAPTER","GLOBAL",%d)' % DROP[n]]
            if sorted(bl[0]["conds"]) != sorted(want) or bl[0]["groups"]:
                fail("story_drop: scene %d drop block is %s, want %s" % (n, bl[0]["conds"], want))
    elif bl:
        fail("story_drop: scene %d has a drop block (it never drops on the chapter)" % n)
    cl = cross_b.get(n, [])
    if len(cl) != 1:
        fail("story_drop: %d Isolde-played drop blocks for scene %d (want 1)" % (len(cl), n))
    else:
        want = [EM_S % (n, "1"), IS_S % n]
        if sorted(cl[0]["conds"]) != sorted(want) or cl[0]["groups"]:
            fail("story_drop: scene %d Isolde-played drop block is %s, want %s" % (n, cl[0]["conds"], want))

# --- story_ch7_order -------------------------------------------------------------
for n in (6, 7, 8):
    for b in raise_b.get(n, []):
        for k in range(1, n):
            if '!' + EM_S % (k, "1") not in b["conds"]:
                fail("story_ch7_order: scene %d is raised while scene %d may be ready" % (n, k))
        if any(sets(b, k, 3) for k in range(1, 9)):
            fail("story_ch7_order: scene %d raise block also drops a scene" % n)
for n, ks in ((7, (6,)), (8, (6, 7))):
    for b in raise_b.get(n, []):
        for k in ks:
            ok = [g for g in b["groups"] if any("EM#Story%d" % k in x for x in g)]
            want = sorted(['Global("EM#Story%d","GLOBAL",2)' % k, 'Global("EM#Story%d","GLOBAL",3)' % k])
            if len(ok) != 1 or sorted(ok[0]) != want:
                fail("story_ch7_order: scene %d can be raised while scene %d is 0 or 1" % (n, k))

# --- story_top -------------------------------------------------------------------
def kind(b):
    t = b["text"]
    # The group talks and talks C (raise and start blocks at the bottom) also read the story,
    # joke and quest globals as things to wait for; they are ordinary blocks.
    if re.search(r"EM#Talk[EIGC]\b", t):
        return "other"
    if "EM#Story" in t:
        return "story"
    # Component 1's SoD scenes (EM#SoDScene, v0.8.0) sit on top with its BG1 jokes and scenes.
    if "EM#Mature" in t or "EM#Scene" in t or "EM#SoDScene" in t:
        return "mature"
    # A world comment block (EM#W...) sits at the bottom even when it only reads quest
    # state (the Scout ambush dialogue waits on EM#Q, v0.6.0).
    if re.search(r'"EM#W[A-Za-z0-9]*"', t):
        return "other"
    if "EM#Q" in t:
        return "quest"
    return "other"


if len(story) != 8 + 1 + 8 + 5 + 8:
    fail("story_top: %d story blocks in EM#EVELY.baf (want 30: 9 raise, 8 start, 5 chapter drops, 8 Isolde-played drops)" % len(story))
first_s = min((b["i"] for b in story), default=None)
last_s = max((b["i"] for b in story), default=None)
if story:
    for b in blocks:
        k = kind(b)
        if k == "other" and b["i"] < last_s:
            fail("story_top: an ordinary block (block %d) is above a story block (block %d)" % (b["i"], last_s))
            break
    for b in blocks:
        if kind(b) in ("mature", "quest") and b["i"] > first_s:
            fail("story_top: a %s block (block %d) is below a story block (block %d); the scenes sit below them" % (kind(b), b["i"], first_s))
            break

# --- story_talk9 (source) ----------------------------------------------------------
# A partner's talk 9 is set to 1 by her own script and cleared only by her dialogue, so it stays 1
# when she leaves the party: every new gate on it is OR(2) !Global(talk 9) !InParty(partner).
for rel in (("lib", "party_story.tpa"), ("bg1", "dlg", "party_story.d")):
    t = rd(os.path.join(EM, *rel))
    if t is None:
        fail("story_talk9: %s is missing" % "/".join(rel))
        continue
    t = re.sub(r"(?m)//[^\n]*", "", t)
    for g, who in (("ED#ElaraTalk9", "em_elara_dv"), ("IS#Talk9", "em_isolde_dv")):
        bare = len(re.findall(r'!Global\("%s","GLOBAL",1\)' % g, t))
        ored = len(re.findall(r'OR\(2\)\s*!Global\("%s","GLOBAL",1\)\s*!InParty\("%%%s%%"\)' % (g, who), t))
        if bare != ored or not ored:
            fail("story_talk9: %s has %d checks of %s but %d of them are OR(2) with !InParty(%%%s%%)" % ("/".join(rel), bare, g, ored, who))

# --- story_lines (source) --------------------------------------------------------
tra = rd(os.path.join(EM, "tra", "english", "bg1_group.tra"))
src = rd(os.path.join(EM, "bg1", "dlg", "party_story.d"))
if tra is None or src is None:
    fail("story_lines: bg1_group.tra or bg1/dlg/party_story.d is missing")
else:
    defined = {int(x): v for x, v in re.findall(r"^@(\d+)\s*=\s*~(.*?)~", tra, re.M | re.S)}
    clean = re.sub(r"(?m)//[^\n]*", "", src)
    used = sorted({int(x) for x in re.findall(r"@(\d+)", clean)})
    for x in used:
        if x not in defined:
            fail("story_lines: party_story.d uses @%d, which bg1_group.tra does not define" % x)
        elif not 3600 <= x <= 3999:
            fail("story_lines: party_story.d uses @%d, outside @3600-@3999" % x)
    for x in (k for k in defined if 3600 <= k <= 3999):
        if x not in used:
            fail("story_lines: @%d is defined but never used" % x)
    if re.search(r"\+\+\s*~", clean) or re.search(r"(?m)^\s*(?:%em_st_\w+%\s*)?(?:==\s*~?[\w#]+~?\s*(?:IF\s*~[^~]*~\s*THEN\s*)?)?~", clean):
        fail("story_lines: party_story.d has hardcoded text")
    chains = re.split(r"(?m)^(?=CHAIN\b)", clean)
    chains = [c for c in chains if c.startswith("CHAIN")]
    TOK = re.compile(r"(%em_st_[a-z]+%\s*)?(?:==\s*~?(?P<sp>[\w#]+)~?\s*(?:IF\s*~(?P<cond>[^~]*)~\s*THEN\s*)?)@(?P<ref>\d+)\s*(?P<close>%em_st_[a-z]+%)?")
    GUARD = {"ED#ELARJ": ("em_st_eo", "em_st_ec", "InParty(\"%em_elara_dv%\")", "InParty(\"ED#ELARA\")", "Elara"),
             "IS#ISOLJ": ("em_st_io", "em_st_ic", "InParty(\"%em_isolde_dv%\")", "InParty(\"IS#ISOL\")", "Isolde")}
    replies = {}
    scene_of = {}
    for c in chains:
        head = re.match(r"CHAIN\s+(?:IF\s+(?:WEIGHT\s+#-?\d+\s+)?~[^~]*~\s+THEN\s+)?(\S+)\s+(\S+)\s*\n\s*@(\d+)", c)
        if not head:
            fail("story_lines: a CHAIN does not open with Evelyn's line: " + c.splitlines()[0])
            continue
        if head.group(1) != "EM#EVELJ":
            fail("story_lines: CHAIN %s opens with %s, not EM#EVELJ" % (head.group(2), head.group(1)))
        seq = [("EM#EVELJ", None, int(head.group(3)), None, None)]
        body = c[head.end():]
        for m in re.finditer(r"(?P<open>%em_st_[a-z]+%)?\s*==\s*~?(?P<sp>[\w#]+)~?\s*(?:IF\s*~(?P<cond>[^~]*)~\s*THEN\s*)?@(?P<ref>\d+)\s*(?P<close>%em_st_[a-z]+%)?", body):
            seq.append((m.group("sp"), m.group("cond"), int(m.group("ref")), m.group("open"), m.group("close")))
        name = head.group(2)
        # Evelyn first and last; every partner line behind its condition and guard macros
        if seq[-1][0] != "EM#EVELJ":
            fail("story_lines: CHAIN %s does not end with an Evelyn line" % name)
        for sp, cond, ref, o, cl in seq:
            text = defined.get(ref, "")
            if sp == "EM#EVELJ":
                for nm in ("Elara", "Isolde"):
                    if nm in text:
                        fail("story_lines: Evelyn's line @%d names %s (she may be absent)" % (ref, nm))
            elif sp in GUARD:
                og, cg, c1, c2, nm = GUARD[sp]
                if cond is None or cond.strip() not in (c1, c2):
                    fail("story_lines: %s line @%d in %s is not behind %s" % (sp, ref, name, c2))
                if o is None or o.strip() != "%" + og + "%" or cl != "%" + cg + "%":
                    fail("story_lines: %s line @%d in %s is not wrapped in %%%s%% ... %%%s%%" % (sp, ref, name, og, cg))
                other = "Isolde" if nm == "Elara" else "Elara"
                if other in text:
                    fail("story_lines: %s's line @%d names %s (she may be absent)" % (nm, ref, other))
            else:
                fail("story_lines: CHAIN %s has a line by %s" % (name, sp))
        # An Evelyn line before and after each run of partner lines
        i = 0
        while i < len(seq):
            if seq[i][0] != "EM#EVELJ":
                j = i
                while j < len(seq) and seq[j][0] != "EM#EVELJ":
                    j += 1
                if i == 0 or j >= len(seq):
                    fail("story_lines: CHAIN %s has a conditional block without an Evelyn line on both sides" % name)
                i = j
            else:
                i += 1
        if name in ("EM#EVELJ",):
            pass
    for m in re.finditer(r"(?m)^\s*(?:\+\+|\+\s*~[^~]*~\s*\+)\s*@(\d+)\s+EXTERN\s+(\S+)\s+(\S+)", clean):
        if m.group(2) != "EM#EVELJ":
            fail("story_lines: a player reply goes EXTERN %s (replies lead to Evelyn)" % m.group(2))
        replies.setdefault(m.group(3)[:-1] if m.group(3)[-1] in "abc" else m.group(3), []).append(int(m.group(1)))
    # every line that names a partner join file is inside the guard macros
    for ln in clean.splitlines():
        for f, (og, cg, *_r) in GUARD.items():
            if f in ln and ("%" + og + "%" not in ln and "%" + cg + "%" not in ln):
                fail("story_lines: a line names %s outside the guard macros: %s" % (f, ln.strip()))
    for n in range(1, 9):
        base = 3600 + 40 * (n - 1)
        if not re.search(r"(?m)^CHAIN IF WEIGHT #-1 ~[^~]*~ THEN EM#EVELJ em_story%d\s*\n\s*@%d\b" % (n, base), clean):
            fail("story_lines: scene %d does not open with CHAIN IF WEIGHT #-1 ... EM#EVELJ em_story%d @%d" % (n, n, base))
        if not any(base <= x < base + 40 for x in used):
            fail("story_lines: scene %d uses no text in @%d-@%d" % (n, base, base + 39))
        rl = replies.get("em_story%d" % n, [])
        if len(rl) not in (2, 3):
            fail("story_lines: scene %d has %d player replies (want 2 or 3)" % (n, len(rl)))

no_partner_bare()
if not failed:
    print("party_story_check: all checks passed")
sys.exit(failed)
