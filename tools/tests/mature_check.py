#!/usr/bin/env python3
"""Check the optional 18+ component (EM_Evelyn component 1) in decompiled files.

Usage: mature_check.py DIR absent|present [BDIR]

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
  - the four 18+ teasing banters (Task 13: stease_gate, stease_envy; see the block at the
    end). They need BDIR, the folder with the decompiled EM#EVELB.d (and ED#ELARB.d /
    IS#ISOLB.d when those mods are installed).
Prints one "mature_check: ..." line per problem; exit 0 = none.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dlg_walk as dw  # noqa: E402

DIR, MODE = sys.argv[1], sys.argv[2]
BDIR = sys.argv[3] if len(sys.argv) > 3 else None
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
problems = []


def err(m):
    problems.append(m)


baf_text = open(os.path.join(DIR, "EM#EVELY.baf"), encoding="latin-1").read()
dlg_text = open(os.path.join(DIR, "EM#EVELJ.d"), encoding="latin-1").read()
# mtrio: the 18+ trio banter (EM#MTrio, bg1/dlg/mature_trio.d) belongs to component 1 only.
REPO0 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MTRIO_OK = {"lib/mature.tpa", "bg1/dlg/mature_trio.d"}
for root, _, files in os.walk(os.path.join(REPO0, "EM_Evelyn")):
    for f in files:
        full = os.path.join(root, f)
        rel = os.path.relpath(full, os.path.join(REPO0, "EM_Evelyn"))
        if rel in MTRIO_OK or f == "bg1_mature.tra" or not f.lower().endswith((".d", ".baf", ".tpa", ".tp2", ".tra")):
            continue
        s = open(full, encoding="utf-8", errors="replace").read()
        if "EM#MTrio" in s or "mature_trio" in s:
            err(f"mtrio_source: component 0 file {rel} names the 18+ trio banter")
_src = os.path.join(REPO0, "EM_Evelyn", "bg1", "dlg", "mature_trio.d")
if os.path.exists(_src):
    _s = open(_src, encoding="utf-8").read()
    if sorted(set(int(x) for x in re.findall(r"@(\d+)", _s))) != list(range(5500, 5513)):
        err("mtrio_source: mature_trio.d does not use @5500-@5512 exactly")
    for w in ('GlobalGT("CHAPTER","GLOBAL",4)', 'GlobalGT("EM#BTrio3","GLOBAL",1)', 'Global("EM#MTrio","GLOBAL",0)'):
        if w not in _s:
            err(f"mtrio_source: mature_trio.d lacks {w}")
else:
    err("mtrio_source: bg1/dlg/mature_trio.d is missing")


def mtrio_states(bdir, present):
    bst = dw.load_dir(bdir)
    hits = {k: v for k, v in bst.items() if "EM#MTrio" in v["trig"] + "".join(e["act"] for e in v["edges"])}
    if not present:
        for k in hits:
            err(f"mtrio: component 1 is not installed but {k[0]} state {k[1]} mentions EM#MTrio")
        return
    if not {"ED#ELARB", "IS#ISOLB", "EM#EVELB"} <= {k[0] for k in bst}:
        return
    op = [(k, v) for k, v in hits.items() if re.search(r'Global\("EM#MTrio","GLOBAL",0\)', v["trig"])]
    if len(op) != 1:
        err(f"mtrio: {len(op)} opening states keyed on Global(EM#MTrio,0), want 1")
        return
    (f, label), st = op[0]
    if f != "IS#ISOLB":
        err(f"mtrio: opens in {f}, want IS#ISOLB")
    for w in ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)', 'GlobalGT("CHAPTER","GLOBAL",4)',
              'GlobalGT("EM#BTrio3","GLOBAL",1)', 'RealGlobalTimerExpired("EM#BTimer","GLOBAL")',
              'InParty("ED#ELARA")', 'IsValidForPartyDialogue("ED#ELARA")', 'See("ED#ELARA")',
              'InParty("EM#EVELY")', 'IsValidForPartyDialogue("EM#EVELY")', 'See("EM#EVELY")']:
        if w not in st["trig"]:
            err(f"mtrio: opening trigger lacks {w}")
    a = "".join(e["act"] for e in st["edges"])
    if 'SetGlobal("EM#MTrio","GLOBAL",1)' not in a or 'RealSetGlobalTimer("EM#BTimer"' not in a:
        err("mtrio: the opening does not set EM#MTrio 1 and restart EM#BTimer")
    seen, todo = set(), [(f, label)]
    while todo:
        k = todo.pop()
        if k in seen or k not in bst:
            continue
        seen.add(k)
        todo += [e["to"] for e in bst[k]["edges"] if e["to"]]
    if {k[0] for k in seen} != {"ED#ELARB", "IS#ISOLB", "EM#EVELB"}:
        err("mtrio: the chain does not speak in all three banter files")
    if len(seen) != 13:
        err(f"mtrio: the chain has {len(seen)} states, want 13")


if MODE == "absent" and BDIR:
    mtrio_states(BDIR, False)
if MODE == "absent":
    for name, t in (("EM#EVELY.baf", baf_text), ("EM#EVELJ.d", dlg_text)):
        for g in ("EM#Mature", "EM#Scene1", "EM#Scene2", "EM#Scene3", "EM#Scene4"):
            if g in t:
                err(f"component 1 is not installed but {name} mentions {g}")
    if BDIR:
        for f in os.listdir(BDIR):
            if f.lower().endswith(".d") and "EM#STease" in open(os.path.join(BDIR, f), encoding="latin-1").read():
                err(f"component 1 is not installed but {f} mentions EM#STease")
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

# --- 18+ teasing (Task 13) --------------------------------------------------------
# After each scene Elara and Isolde tease Evelyn; she teases back. Four banters opened
# from EM#EVELB (bg1/dlg/mature_tease.d, text in the local bg1_mature.tra @5300-@5499).
#   stease_gate  tease n needs EM#Scene<n> 2, Evelyn in the party, one of Elara / Isolde
#                (as many as are installed) in the party, valid and in sight, a male
#                protagonist, the BG1 gates, EM#BTimer expired; the opening sets
#                EM#STease<n> 1 and restarts EM#BTimer. Checked on the decompiled
#                EM#EVELB.d: the "at least one partner" part is evaluated over every
#                true/false assignment of its atoms.
#   stease_envy  (source) every partner line is behind InParty of that partner; the
#                envy line of Elara is behind GlobalGT("ED#ElaraFlirt","GLOBAL",0),
#                that of Isolde behind GlobalGT("IS#Flirt","GLOBAL",0), her last line;
#                every Evelyn line is unconditional (the banter reads whole with either
#                partner or both) and no line names the other partner.
ATOM = re.compile(r'!?\w+\((?:[^()]|\([^()]*\))*\)')


def trig_parts(trig):
    """A squashed trigger as (plain atoms, [OR groups as lists of atoms])."""
    atoms = ATOM.findall(trig)
    plain, groups, i = [], [], 0
    while i < len(atoms):
        m = re.fullmatch(r'OR\((\d+)\)', atoms[i])
        if m:
            n = int(m.group(1))
            groups.append(atoms[i + 1:i + 1 + n])
            i += 1 + n
        else:
            plain.append(atoms[i])
            i += 1
    return plain, groups


def stease(bdir):
    import itertools
    bst = dw.load_dir(bdir)
    partners = [(p, dv) for p, dv, f in (("elara", "ED#ELARA", "ED#ELARB"), ("isolde", "IS#ISOL", "IS#ISOLB"))
                if os.path.exists(os.path.join(bdir, f + ".d")) or any(k[0] == f for k in bst)]
    openings = {}
    for n in (1, 2, 3, 4):
        openings[n] = [(k, v) for k, v in bst.items() if k[0] == "EM#EVELB" and
                       re.search(r'(?<![A-Za-z!])Global\("EM#STease%d","GLOBAL",0\)' % n, v["trig"])]
    if not partners:
        for k, v in bst.items():
            if "EM#STease" in v["trig"] + "".join(e["act"] for e in v["edges"]):
                err(f"stease_gate: no partner banter file is installed but {k[0]} state {k[1]} mentions EM#STease")
        return
    for n, found in openings.items():
        if len(found) != 1:
            err(f"stease_gate: tease {n} has {len(found)} opening states in EM#EVELB, want 1")
            continue
        (k, st) = found[0]
        plain, groups = trig_parts(st["trig"])
        base = ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)', 'Gender(Player1,MALE)',
                'Global("EM#Scene%d","GLOBAL",2)' % n, 'Global("EM#STease%d","GLOBAL",0)' % n,
                'RealGlobalTimerExpired("EM#BTimer","GLOBAL")', 'InParty("EM#EVELY")',
                'IsValidForPartyDialogue("EM#EVELY")', 'CombatCounter(0)', '!See([ENEMY])']
        for w in base:
            if w not in plain:
                err(f"stease_gate: tease {n} opening lacks {w}")
        need = {dv: ['InParty("%s")' % dv, 'IsValidForPartyDialogue("%s")' % dv, 'See("%s")' % dv] for _, dv in partners}
        want_atoms = sorted(a for v in need.values() for a in v)
        mentioned = set(plain) | {a for g in groups for a in g}
        for a in want_atoms:
            if a not in mentioned:
                err(f"stease_gate: tease {n} opening never mentions {a}")
        wrong = 0
        for bits in itertools.product((False, True), repeat=len(want_atoms)):
            val = dict(zip(want_atoms, bits))
            got = all(val[a] for a in plain if a in val) and all(any(val.get(a, True) for a in g) for g in groups)
            spec = any(all(val[a] for a in v) for v in need.values())
            if got != spec:
                wrong += 1
        if wrong:
            err(f"stease_gate: tease {n} opening is wrong for {wrong} of {2 ** len(want_atoms)} partner states "
                "(want: at least one installed partner in the party, valid and in sight)")
        a = "".join(e["act"] for e in st["edges"])
        if f'SetGlobal("EM#STease{n}","GLOBAL",1)' not in a:
            err(f"stease_gate: tease {n} opening does not set EM#STease{n} 1")
        if not ('RealSetGlobalTimer("EM#BTimer","GLOBAL",1200)' in a or 'RealSetGlobalTimer("EM#BTimer","GLOBAL",FOUR_HOURS)' in a):
            err(f"stease_gate: tease {n} opening does not restart EM#BTimer")
    # a partner who is not installed is not mentioned in any tease state
    for p, dv, f in (("elara", "ED#ELARA", "ED#ELARB"), ("isolde", "IS#ISOL", "IS#ISOLB")):
        if any(x == dv for _, x in partners):
            continue
        for k, v in bst.items():
            blob = v["trig"] + "".join(e["act"] + str(e["to"]) for e in v["edges"])
            if "EM#STease" in blob and (dv in blob or f in blob):
                err(f"stease_gate: {p} is not installed but {k[0]} state {k[1]} of a tease mentions her")


def stease_source():
    path = os.path.join(REPO, "EM_Evelyn", "bg1", "dlg", "mature_tease.d")
    try:
        src = open(path, encoding="utf-8").read()
    except OSError:
        err("stease_envy: EM_Evelyn/bg1/dlg/mature_tease.d is missing")
        return
    clean = re.sub(r"(?m)//[^\n]*", "", src)
    chains = [c for c in re.split(r"(?m)^(?=CHAIN\b)", clean) if c.startswith("CHAIN")]
    if len(chains) != 4:
        err(f"stease_envy: mature_tease.d has {len(chains)} CHAINs, want 4")
    PART = {"ED#ELARB": ('InParty("ED#ELARA")', 'GlobalGT("ED#ElaraFlirt","GLOBAL",0)', "Elara", 'ED#ElaraFlirtEnd'),
            "IS#ISOLB": ('InParty("IS#ISOL")', 'GlobalGT("IS#Flirt","GLOBAL",0)', "Isolde", 'IS#FlirtEnd')}
    try:
        tra = open(os.path.join(REPO, "EM_Evelyn", "tra", "english", "bg1_mature.tra"), encoding="utf-8").read()
        defined = {int(x): v for x, v in re.findall(r"^@(\d+)\s*=\s*~(.*?)~", tra, re.M | re.S)}
    except OSError:
        defined = {}
    used = []
    for c in chains:
        head = re.match(r"CHAIN\s+IF\s+~[^~]*~\s+THEN\s+~?EM#EVELB~?\s+(\S+)\s*\n\s*@(\d+)", c, re.S)
        if not head:
            err("stease_envy: a CHAIN does not open with Evelyn's line: " + c.splitlines()[0][:60])
            continue
        name = head.group(1)
        seq = [("EM#EVELB", None, int(head.group(2)))]
        # a partner line may sit inside a /* ... */ guard (the partner's file is not installed)
        for m in re.finditer(r"==\s*~?(?P<sp>[\w#]+)~?\s*(?:IF\s*~(?P<cond>[^~]*)~\s*THEN\s*)?@(?P<ref>\d+)", c[head.end():]):
            seq.append((m.group("sp"), m.group("cond"), int(m.group("ref"))))
        used += [r for _, _, r in seq]
        if seq[-1][0] != "EM#EVELB":
            err(f"stease_envy: CHAIN {name} does not end with an Evelyn line")
        for key, (inp, flirt, who, fend) in PART.items():
            lines = [(cond, ref) for sp, cond, ref in seq if sp == key]
            envy = []
            for cond, ref in lines:
                cs = dw.squash(cond or "")
                dv = inp[len('InParty("'):-2]
                for g in (inp, 'IsValidForPartyDialogue("%s")' % dv, 'See("%s")' % dv):
                    if dw.squash(g) not in cs:
                        err(f"stease_envy: {key} line @{ref} in {name} is not behind {g} (a partner who is not valid or not in sight must be skipped)")
                if dw.squash(flirt) in cs:
                    envy.append(ref)
                    if dw.squash('!Global("%s","GLOBAL",2)' % fend) not in cs:
                        err(f"stease_envy: {who}'s envy line @{ref} in {name} lacks !Global(\"{fend}\",\"GLOBAL\",2)")
            if len(lines) < 3:
                err(f"stease_envy: {name} has {len(lines)} lines of {who}, want teasing lines and one envy line")
            elif len(envy) != 1:
                err(f"stease_envy: {name} has {len(envy)} {who} envy lines (behind {flirt}), want 1")
            elif envy[0] != lines[-1][1]:
                err(f"stease_envy: {who}'s envy line in {name} is not her last line")
        STOP = set("about after again against always because before being could every first great heard might never other should still their there these thing those through where which while would your yours".split())

        def words(t):
            return {w for w in re.findall(r"[a-z']+", t.lower()) if len(w) >= 5 and w not in STOP}
        for idx, (sp, cond, ref) in enumerate(seq):
            if sp == "EM#EVELB":
                if cond:
                    err(f"stease_envy: Evelyn's line @{ref} in {name} is conditional (she must read whole with either partner)")
                for nm in ("Elara", "Isolde"):
                    if nm in defined.get(ref, ""):
                        err(f"stease_envy: Evelyn's line @{ref} in {name} names {nm} (she may be absent)")
                # pair_readable: an Evelyn line must not pick up words of the partner lines just before
                # it (the run of partner lines since her previous line), or it dangles when that partner
                # is the one who is absent. Words she uses herself earlier in the chain are allowed.
                if idx > 0 and defined:
                    j = idx - 1
                    run = []
                    while j >= 0 and seq[j][0] != "EM#EVELB":
                        run.append(seq[j][2])
                        j -= 1
                    own = set()
                    for k in range(j + 1):
                        if seq[k][0] == "EM#EVELB":
                            own |= words(defined.get(seq[k][2], ""))
                    mine = words(defined.get(ref, "")) - own
                    for r in run:
                        shared = mine & words(defined.get(r, ""))
                        if shared:
                            err(f"stease_envy: Evelyn's line @{ref} in {name} echoes @{r} of one partner ({', '.join(sorted(shared))}); "
                                "she must react to the situation, not to a quote")
            elif sp not in PART:
                err(f"stease_envy: CHAIN {name} has a line by {sp}")
            else:
                other = "Isolde" if PART[sp][2] == "Elara" else "Elara"
                if other in defined.get(ref, ""):
                    err(f"stease_envy: {PART[sp][2]}'s line @{ref} in {name} names {other} (she may be absent)")
        i = 0
        while i < len(seq):
            if seq[i][0] != "EM#EVELB":
                j = i
                while j < len(seq) and seq[j][0] != "EM#EVELB":
                    j += 1
                if i == 0 or j >= len(seq):
                    err(f"stease_envy: CHAIN {name} has partner lines without an Evelyn line on both sides")
                i = j
            else:
                i += 1
    if not any(5300 <= k <= 5499 for k in defined):
        err("stease_envy: bg1_mature.tra has no text in @5300-@5499")
    for r in sorted(set(used)):
        if defined and r not in defined:
            err(f"stease_envy: mature_tease.d uses @{r}, which bg1_mature.tra does not define")
        if not 5300 <= r <= 5499:
            err(f"stease_envy: mature_tease.d uses @{r}, outside @5300-@5499")
    for r in (k for k in defined if 5300 <= k <= 5499):
        if r not in set(used):
            err(f"stease_envy: @{r} is defined but never used")


stease_source()
if BDIR:
    mtrio_states(BDIR, True)
    stease(BDIR)
else:
    err("stease_gate: no BDIR (decompiled EM#EVELB.d) given")

for p in problems:
    print("mature_check: " + p)
sys.exit(1 if problems else 0)
