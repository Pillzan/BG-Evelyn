#!/usr/bin/env python3
"""Check Evelyn's banters with Elara and Isolde in decompiled dialogue.

Usage: banter_states.py DIR [elara] [isolde]

DIR holds the decompiled .d files (EM#EVELB.d, and ED#ELARB.d / IS#ISOLB.d when
those mods are installed). Name the partners whose mods are installed:

  elara    six banters keyed on EM#BElara 0-5: 0, 2, 4 open in EM#EVELB (Evelyn
           speaks first), 1, 3, 5 in ED#ELARB (Elara speaks first)
  isolde   the same with EM#BIsolde and IS#ISOLB
  both     two trio openings keyed on EM#BTrio 0-1 in EM#EVELB
  each     one queue opening per partner (EM#BQueueE / EM#BQueueI) in EM#EVELB

Every opening state needs the BG1 gates, the partner's script name in
IsValidForPartyDialogue and See (for Evelyn's openings in ED#ELARA / IS#ISOL,
for the partner's openings in EM#EVELY), the shared timer EM#BTimer, and an
action that raises the counter and restarts the timer. Banters 3-4 need
CHAPTER 3+, 5-6 CHAPTER 5+.

With no partner named (bare EET) EM#EVELB must not mention ED#ELARB, IS#ISOLB or
any banter global: nothing may reference a mod that is not installed.
Prints one "banter_states: ..." line per problem; exit 0 = none.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dlg_walk as dw  # noqa: E402

DIR = sys.argv[1]
PARTNERS = sys.argv[2:]
states = dw.load_dir(DIR)
problems = []

BASE = ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)']
TIMER = 'RealGlobalTimerExpired("EM#BTimer","GLOBAL")'
GATE = {0: None, 1: None, 2: 2, 3: 2, 4: 4, 5: 4}  # chapter below which GlobalGT is needed


def err(m):
    problems.append(m)


def openings(counter, n):
    """States whose trigger holds Global(counter, n), as (file, label, state)."""
    pat = re.compile(r'(?<![A-Za-z!])Global\("%s","GLOBAL",%d\)' % (re.escape(counter), n))
    return [(k[0], k[1], v) for k, v in states.items() if pat.search(v["trig"])]


def acts(state):
    return "".join(e["act"] for e in state["edges"])


def need(trig, wants, what):
    for w in wants:
        if dw.squash(w) not in trig:
            err(f"{what}: trigger lacks {w}")


def timer_set(a):
    # The decompiler writes 1200 seconds as FOUR_HOURS (TIME.IDS).
    return ('RealSetGlobalTimer("EM#BTimer","GLOBAL",1200)' in a
            or 'RealSetGlobalTimer("EM#BTimer","GLOBAL",FOUR_HOURS)' in a)


def opening(counter, n, expect_file, wants, what, extra_act=None):
    got = openings(counter, n)
    if len(got) != 1:
        err(f"{what}: {len(got)} opening states keyed on Global({counter},{n}), want 1")
        return
    f, label, st = got[0]
    if f != expect_file:
        err(f"{what}: opens in {f}, want {expect_file}")
    need(st["trig"], wants, what)
    a = acts(st)
    if extra_act:
        if extra_act not in a:
            err(f"{what}: opening action lacks {extra_act}")
    elif f'IncrementGlobal("{counter}","GLOBAL",1)' not in a:
        err(f"{what}: opening action lacks IncrementGlobal({counter})")
    if not timer_set(a):
        err(f"{what}: opening action lacks RealSetGlobalTimer(EM#BTimer, 1200)")


PART = {
    "elara": ("EM#BElara", "ED#ELARB", "ED#ELARA", "Elara"),
    "isolde": ("EM#BIsolde", "IS#ISOLB", "IS#ISOL", "Isolde"),
}

for p in PARTNERS:
    counter, pfile, dv, label = PART[p]
    for n in range(6):
        evelyn_opens = n % 2 == 0
        who = "EM#EVELY" if not evelyn_opens else dv
        wants = BASE + [f'IsValidForPartyDialogue("{who}")', f'See("{who}")', f'InParty("{who}")', TIMER]
        if GATE[n] is not None:
            wants.append(f'GlobalGT("CHAPTER","GLOBAL",{GATE[n]})')
        opening(counter, n, "EM#EVELB" if evelyn_opens else pfile, wants, f"{label} banter {n + 1}")

if len(PARTNERS) == 2:
    both = []
    for p in ("elara", "isolde"):
        dv = PART[p][2]
        both += [f'IsValidForPartyDialogue("{dv}")', f'See("{dv}")', f'InParty("{dv}")']
    for n, gate in ((0, 2), (1, 4)):
        opening("EM#BTrio", n, "EM#EVELB",
                BASE + both + [TIMER, f'GlobalGT("CHAPTER","GLOBAL",{gate})'], f"trio banter {n + 1}")

for p, g, q in (("elara", "ED#ElaraFlirt", "EM#BQueueE"), ("isolde", "IS#Flirt", "EM#BQueueI")):
    if p not in PARTNERS:
        continue
    dv = PART[p][2]
    opening(q, 0, "EM#EVELB",
            BASE + [f'IsValidForPartyDialogue("{dv}")', f'See("{dv}")', f'InParty("{dv}")', TIMER,
                    f'GlobalGT("{g}","GLOBAL",1)', 'GlobalGT("EM#Flirt","GLOBAL",0)'],
            f"{PART[p][3]} queue banter", extra_act=f'SetGlobal("{q}","GLOBAL",1)')

# Banters with the vanilla BG1 companions (bg1/dlg/vanilla_banters.d): per companion
# the banter file (EET names), script name and who opens each banter (E = Evelyn in
# EM#EVELB, C = the companion's own file). Banter 2 of a pair needs CHAPTER 3+.
VANILLA = {
    "Imoen": ("BIMOEN", "IMOEN2", "EC"), "Jaheira": ("BJAHEI", "JAHEIRA", "CE"),
    "Khalid": ("BKHALI", "KHALID", "CE"), "Minsc": ("BMINSC_", "MINSC", "CE"),
    "Kivan": ("BKIVAN", "KIVAN", "CE"), "Coran": ("BCORAN", "CORAN", "CE"),
    "Viconia": ("BVICON", "VICONIA", "CE"), "Edwin": ("BEDWIN_", "EDWIN", "CE"),
    "Dynaheir": ("BDYNAH", "DYNAHEIR", "C"), "Branwen": ("BBRANW", "BRANWEN", "E"),
    "Ajantis": ("BAJANT", "AJANTIS", "C"), "Safana": ("BSAFAN", "SAFANA", "E"),
    "Garrick": ("BGARRI", "GARRICK", "C"), "Xzar": ("BXZAR", "XZAR", "C"),
    "Montaron": ("BMONTA", "MONTARON", "E"), "Kagain": ("BKAGAI", "KAGAIN", "C"),
    "Tiax": ("BTIAX", "TIAX", "E"),
}
for name, (vfile, dv, order) in VANILLA.items():
    if not any(k[0] == vfile for k in states) and not any(f"EM#V{name}" in v["trig"] for v in states.values()):
        continue  # the companion's banter file is not in the game: the pair is left out
    for n, who in enumerate(order):
        partner = dv if who == "E" else "EM#EVELY"
        wants = BASE + [f'IsValidForPartyDialogue("{partner}")', f'See("{partner}")', f'InParty("{partner}")', TIMER]
        if n == 1:
            wants.append('GlobalGT("CHAPTER","GLOBAL",2)')
        opening(f"EM#V{name}", n, "EM#EVELB" if who == "E" else vfile, wants, f"{name} banter {n + 1}")

# The partner's mod is absent: no banter state, no reference to its banter file.
for p in ("elara", "isolde"):
    if p in PARTNERS:
        continue
    counter, pfile, dv, label = PART[p]
    q = "EM#BQueueE" if p == "elara" else "EM#BQueueI"
    for k, v in states.items():
        blob = v["trig"] + "".join(e["act"] + str(e["to"]) for e in v["edges"])
        for bad in (pfile, dv, counter, q):
            if bad in blob:
                err(f"{label} is not installed but {k[0]} state {k[1]} mentions {bad}")
if len(PARTNERS) < 2:
    for k, v in states.items():
        if "EM#BTrio" in v["trig"] + "".join(e["act"] for e in v["edges"]):
            err(f"a partner is missing but {k[0]} state {k[1]} mentions EM#BTrio")
# The banter file itself references only files that exist (EXTERN targets).
have = {k[0] for k in states}
for k, v in states.items():
    if k[0] != "EM#EVELB":
        continue
    for e in v["edges"]:
        if e["to"] and e["to"][0] not in have:
            err(f"EM#EVELB state {k[1]} goes to {e['to'][0]}, which is not installed")

for p in problems:
    print("banter_states: " + p)
sys.exit(1 if problems else 0)
