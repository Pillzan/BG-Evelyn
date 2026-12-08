#!/usr/bin/env python3
"""Check the optional 18+ component (EM_Evelyn component 1) in decompiled files.

Usage: mature_check.py DIR absent|present

DIR holds the decompiled EM#EVELJ.d and EM#EVELY.baf. Only structure is
checked here (triggers, globals, replies); the text lives in the ignored
bg1_mature.tra and is never read by this script.

absent   component 1 is not installed: nothing of it may be in either file.
present  the two jokes and the four scenes are there:
  - joke 1 starts on EM#Mature 1 and ends at 2 in all three replies, joke 2
    starts on EM#Mature 3 with CHAPTER 4+ and ends at 4;
  - scene 1 (EM#Scene1, after EM#Mature 4), scene 2 (EM#Talk9 2, the kiss,
    outdoors) and scene 3 (after scene 2, the kiss) each have a raise block and
    a start block in the script and a start state in the dialogue, all with the
    gates of the brief (male protagonist, romance active, place); scene 4
    (after joke 1, romance active, wilderness: OUTDOOR not CITY, not by day)
    likewise;
  - the joke raise blocks refuse while any scene is ready;
  - each scene's opening reply sets the scene global to 2 (played), so an
    interrupted scene never replays; later it has a Continue reply and an End
    reply that both set it to 2; the End reply is the shorter way out.
Prints one "mature_check: ..." line per problem; exit 0 = none.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dlg_walk as dw  # noqa: E402

DIR, MODE = sys.argv[1], sys.argv[2]
problems = []


def err(m):
    problems.append(m)


baf_text = open(os.path.join(DIR, "EM#EVELY.baf"), encoding="latin-1").read()
dlg_text = open(os.path.join(DIR, "EM#EVELJ.d"), encoding="latin-1").read()
if MODE == "absent":
    for name, t in (("EM#EVELY.baf", baf_text), ("EM#EVELJ.d", dlg_text)):
        for g in ("EM#Mature", "EM#Scene1", "EM#Scene2", "EM#Scene3", "EM#Scene4"):
            if g in t:
                err(f"component 1 is not installed but {name} mentions {g}")
    for p in problems:
        print("mature_check: " + p)
    sys.exit(1 if problems else 0)

blocks = [dw.squash(m.group(0)) for m in re.finditer(r"^IF\b.*?^END\b", baf_text, re.S | re.M)]
states = dw.load_dir(DIR)
ev = {k: v for k, v in states.items() if k[0] == "EM#EVELJ"}

SAFE = ['InParty(Myself)', 'GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)',
        'IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)',
        '!StateCheck(Myself,STATE_SLEEPING)', 'CombatCounter(0)', '!See([ENEMY])',
        'OR(2)!Global("ED#ElaraTalk9","GLOBAL",1)!IsValidForPartyDialogue("ED#ELARA")',
        'OR(2)!Global("IS#Talk9","GLOBAL",1)!IsValidForPartyDialogue("IS#ISOL")', '!Global("EM#Talk9","GLOBAL",1)']
RAISE = SAFE + ['RealGlobalTimerExpired("EM#TalkTimer","GLOBAL")']
EVEN = ['Global("EM#Talk","GLOBAL",%d)' % v for v in range(0, 29, 2)]


def block_with(*needles):
    return [b for b in blocks if all(dw.squash(n) in b for n in needles)]


def one(found, what):
    if len(found) != 1:
        err(f"{what}: {len(found)} blocks, want 1")
        return None
    return found[0]


def has(text, wants, what):
    for w in wants:
        if dw.squash(w) not in text:
            err(f"{what} lacks {w}")


def inn_group(text, what):
    """The inn OR(n) with n AreaCheck lines of BG1 areas; returns the areas."""
    m = re.search(r'OR\((\d+)\)((?:AreaCheck\("BG\d{4}"\))+)', text)
    if not m:
        err(f"{what} has no OR(n) of AreaCheck(\"BGxxxx\") for the inn floors")
        return []
    areas = re.findall(r'AreaCheck\("(BG\d{4})"\)', m.group(2))
    if int(m.group(1)) != len(areas):
        err(f"{what}: OR({m.group(1)}) is followed by {len(areas)} AreaCheck lines")
    return areas


# --- jokes ---------------------------------------------------------------------
j1 = one(block_with('SetGlobal("EM#Mature","GLOBAL",1)'), "joke 1 raise block")
if j1:
    has(j1, RAISE + EVEN[:0] + ['Global("EM#Mature","GLOBAL",0)', 'GlobalGT("EM#Flirt","GLOBAL",1)',
                                '!Global("EM#FlirtEnd","GLOBAL",2)', 'GlobalGT("EM#Talk","GLOBAL",9)', 'OR(15)'], "joke 1 raise block")
    for e in EVEN:
        has(j1, [e], "joke 1 raise block (even EM#Talk, no talk ready)")
j2 = one(block_with('SetGlobal("EM#Mature","GLOBAL",3)'), "joke 2 raise block")
if j2:
    has(j2, RAISE + ['Global("EM#Mature","GLOBAL",2)', 'GlobalGT("CHAPTER","GLOBAL",3)', 'OR(15)'], "joke 2 raise block")
    for e in EVEN:
        has(j2, [e], "joke 2 raise block (even EM#Talk, no talk ready)")
for jb, what in ((j1, "joke 1"), (j2, "joke 2")):
    if jb:
        has(jb, ['!Global("EM#Scene%d","GLOBAL",1)' % k for k in (1, 2, 3, 4)], what + " raise block")
js = one(block_with('StartDialog', 'Global("EM#Mature","GLOBAL",1)', 'Global("EM#Mature","GLOBAL",3)'), "joke start block")
if js:
    has(js, SAFE + ['OR(2)'], "joke start block")
    for e in EVEN:
        has(js, [e], "joke start block (even EM#Talk, no talk ready)")

for n, (g_from, g_to, chapter) in {1: (1, 2, None), 2: (3, 4, 'GlobalGT("CHAPTER","GLOBAL",3)')}.items():
    starts = [k for k, v in ev.items() if re.search(r'(?<![A-Za-z!])Global\("EM#Mature","GLOBAL",%d\)' % g_from, v["trig"])]
    if len(starts) != 1:
        err(f"joke {n} has {len(starts)} start states in EM#EVELJ, want 1")
        continue
    s = starts[0]
    has(ev[s]["trig"], ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)']
        + ([chapter] if chapter else []), f"joke {n} start state")
    last = s
    while len(ev[last]["edges"]) == 1 and not ev[last]["edges"][0]["reply"] and ev[last]["edges"][0]["to"] in ev:
        last = ev[last]["edges"][0]["to"]
    rep = [e for e in ev[last]["edges"] if e["reply"]]
    if len(rep) != 3:
        err(f"joke {n} start state has {len(rep)} replies, want 3")
    for e in rep:
        if f'SetGlobal("EM#Mature","GLOBAL",{g_to})' not in e["act"] or 'RealSetGlobalTimer("EM#TalkTimer","GLOBAL",' not in e["act"]:
            err(f"joke {n}: a reply does not set EM#Mature {g_to} and restart EM#TalkTimer")

# --- scenes --------------------------------------------------------------------
MALE = 'Gender(Player1,MALE)'
ROMANCE = ['GlobalGT("EM#Flirt","GLOBAL",2)', '!Global("EM#FlirtEnd","GLOBAL",2)']
SCENES = {
    1: dict(extra=ROMANCE + ['Global("EM#Mature","GLOBAL",4)', 'GlobalGT("CHAPTER","GLOBAL",3)'], inn=True),
    2: dict(extra=['Global("EM#FlirtEnd","GLOBAL",1)', 'Global("EM#Talk9","GLOBAL",2)', 'AreaType(OUTDOOR)'], inn=False),
    3: dict(extra=['Global("EM#Scene2","GLOBAL",2)', 'Global("EM#FlirtEnd","GLOBAL",1)'], inn=True),
    4: dict(extra=ROMANCE + ['GlobalGT("EM#Mature","GLOBAL",1)', 'AreaType(OUTDOOR)', '!AreaType(CITY)',
                             '!TimeOfDay(DAY)'], inn=False),
}
inn_sets = []
for n, spec in SCENES.items():
    g = f'EM#Scene{n}'
    want = [MALE] + spec["extra"]
    raise_b = one(block_with(f'SetGlobal("{g}","GLOBAL",1)'), f"scene {n} raise block")
    if raise_b:
        has(raise_b, RAISE + want + ['OR(15)'] + EVEN + [f'Global("{g}","GLOBAL",0)'], f"scene {n} raise block")
        for other in (1, 2, 3, 4):
            if other != n:
                has(raise_b, [f'!Global("EM#Scene{other}","GLOBAL",1)'], f"scene {n} raise block")
        has(raise_b, ['!Global("EM#Mature","GLOBAL",1)', '!Global("EM#Mature","GLOBAL",3)'], f"scene {n} raise block")
        if spec["inn"]:
            inn_sets.append(tuple(inn_group(raise_b, f"scene {n} raise block")))
    start_b = one(block_with('StartDialog', f'Global("{g}","GLOBAL",1)'), f"scene {n} start block")
    if start_b:
        has(start_b, SAFE + want + [f'Global("{g}","GLOBAL",1)'] + EVEN[:0], f"scene {n} start block")
        for e in EVEN:
            has(start_b, [e], f"scene {n} start block (even EM#Talk, no talk ready)")
        if spec["inn"]:
            inn_sets.append(tuple(inn_group(start_b, f"scene {n} start block")))
    sts = [k for k, v in ev.items() if re.search(r'(?<![A-Za-z!])Global\("%s","GLOBAL",1\)' % re.escape(g), v["trig"])]
    if len(sts) != 1:
        err(f"scene {n} has {len(sts)} start states in EM#EVELJ, want 1")
        continue
    t = ev[sts[0]]["trig"]
    has(t, ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)'] + want, f"scene {n} start state")
    if spec["inn"]:
        inn_sets.append(tuple(inn_group(t, f"scene {n} start state")))
    # Continue and End: two replies set the scene global to 2; the End one is shorter.
    # The opening state's first reply already marks the scene played, so an
    # interrupted scene does not replay.
    last = sts[0]
    while len(ev[last]["edges"]) == 1 and not ev[last]["edges"][0]["reply"] and ev[last]["edges"][0]["to"] in ev:
        last = ev[last]["edges"][0]["to"]
    opening = [e for e in ev[last]["edges"] if e["reply"]]
    if not opening or any(f'SetGlobal("{g}","GLOBAL",2)' not in e["act"] or 'RealSetGlobalTimer("EM#TalkTimer","GLOBAL",' not in e["act"] for e in opening):
        err(f"scene {n}: the opening reply does not set {g} 2 and restart EM#TalkTimer")
    ch = [(k, e) for k, v in ev.items() for e in v["edges"] if e["reply"] and f'SetGlobal("{g}","GLOBAL",2)' in e["act"] and k != last]
    if len(ch) != 2:
        err(f"scene {n}: {len(ch)} replies set {g} 2, want 2 (Continue and End)")
        continue
    if ch[0][0] != ch[1][0]:
        err(f"scene {n}: the Continue and End replies are not in the same state")
    sizes = []
    for k, e in ch:
        if 'RealSetGlobalTimer("EM#TalkTimer","GLOBAL",' not in e["act"]:
            err(f"scene {n}: a Continue/End reply does not restart EM#TalkTimer")
        seen, todo, exits = set(), [e["to"]], 0
        while todo:
            x = todo.pop()
            if x is None or x in seen or x not in ev:
                continue
            seen.add(x)
            for e2 in ev[x]["edges"]:
                if e2["to"]:
                    todo.append(e2["to"])
                else:
                    exits += 1
        if not exits:
            err(f"scene {n}: a Continue/End reply never reaches EXIT")
        sizes.append(len(seen))
    if len(sizes) == 2 and sizes[0] == sizes[1]:
        err(f"scene {n}: Continue and End lead to equally long branches ({sizes[0]} states)")
    if sizes and min(sizes) > 3:
        err(f"scene {n}: the End reply plays {min(sizes)} states, want a short closing line")

if len(set(inn_sets)) > 1:
    err("the inn lists differ between scene 1 and scene 3 (blocks and states must share one list)")
if inn_sets and len(inn_sets[0]) < 10:
    err(f"the inn list has only {len(inn_sets[0])} areas")

for p in problems:
    print("mature_check: " + p)
sys.exit(1 if problems else 0)
