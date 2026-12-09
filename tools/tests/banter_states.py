#!/usr/bin/env python3
"""Check Evelyn's banters with Elara and Isolde in decompiled dialogue.

Usage: banter_states.py DIR [elara] [isolde]

DIR holds the decompiled .d files (EM#EVELB.d, and ED#ELARB.d / IS#ISOLB.d when
those mods are installed). Name the partners whose mods are installed:

  elara    six banters keyed on EM#BElara 0-5: 0, 2, 4 open in EM#EVELB (Evelyn
           speaks first), 1, 3, 5 in ED#ELARB (Elara speaks first)
  isolde   the same with EM#BIsolde and IS#ISOLB
  both     two trio openings keyed on EM#BTrio 0-1 in EM#EVELB
  both     (and) three more trio openings keyed on EM#BTrio3 0-2, opened in ED#ELARB, IS#ISOLB, EM#EVELB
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

# pair2_order: five more banters per partner, keyed on the new counter 0-4 and on
# the old counter at 6. Evelyn opens 1, 3, 5; the partner 2, 4. Banters 1-2 need
# CHAPTER above 2, 3-5 above 4.
GATE2 = {0: 2, 1: 2, 2: 4, 3: 4, 4: 4}
for p in PARTNERS:
    counter, pfile, dv, label = PART[p]
    for n in range(5):
        evelyn_opens = n % 2 == 0
        who = "EM#EVELY" if not evelyn_opens else dv
        wants = BASE + [f'IsValidForPartyDialogue("{who}")', f'See("{who}")', f'InParty("{who}")', TIMER,
                        f'Global("{counter}","GLOBAL",6)', f'GlobalGT("CHAPTER","GLOBAL",{GATE2[n]})']
        opening(counter + "2", n, "EM#EVELB" if evelyn_opens else pfile, wants, f"{label} pair2 banter {n + 1}")

# trio2_order: eight more trio banters on EM#BTrio2 0-7, all opened by Evelyn.
# 1-2 any chapter; 3-4 CHAPTER above 2 and EM#BTrio above 0; 5-8 CHAPTER above 4
# and EM#BTrio 2. trio_both: every one needs both partners in the party, valid, in sight.
if len(PARTNERS) == 2:
    both2 = []
    for p in ("elara", "isolde"):
        dv = PART[p][2]
        both2 += [f'IsValidForPartyDialogue("{dv}")', f'See("{dv}")', f'InParty("{dv}")']
    for n in range(8):
        extra = []
        if n >= 4:
            extra = ['GlobalGT("CHAPTER","GLOBAL",4)', 'Global("EM#BTrio","GLOBAL",2)']
        elif n >= 2:
            extra = ['GlobalGT("CHAPTER","GLOBAL",2)', 'GlobalGT("EM#BTrio","GLOBAL",0)']
        opening("EM#BTrio2", n, "EM#EVELB", BASE + both2 + [TIMER] + extra, f"trio2 banter {n + 1}")
    for k, v in states.items():
        blob = v["trig"] + "".join(e["act"] for e in v["edges"])
        if "EM#BTrio" in blob and k[0] == "EM#EVELB":
            for w in both2:
                if dw.squash(w) not in v["trig"]:
                    err(f"trio_both: {k[0]} state {k[1]} uses EM#BTrio without {w}")

# trio3_order: three more trio banters on EM#BTrio3 0-2, each opened by a different one of
# the three: 1 Elara (any chapter, EM#BTrio2 above 1), 2 Isolde (CHAPTER above 2, EM#BTrio2
# above 3), 3 Evelyn (CHAPTER above 4, EM#BTrio2 above 7). The opener's own banter file holds
# the opening; its trigger names the other two; all three files speak in the chain.
if len(PARTNERS) == 2:
    TRIO3 = [("ED#ELARB", ["EM#EVELY", "IS#ISOL"], 'GlobalGT("EM#BTrio2","GLOBAL",1)', None),
             ("IS#ISOLB", ["ED#ELARA", "EM#EVELY"], 'GlobalGT("EM#BTrio2","GLOBAL",3)', 2),
             ("EM#EVELB", ["ED#ELARA", "IS#ISOL"], 'GlobalGT("EM#BTrio2","GLOBAL",7)', 4)]
    for n, (ofile, others, prev, ch) in enumerate(TRIO3):
        wants = BASE + [TIMER, prev]
        for w in others:
            wants += [f'IsValidForPartyDialogue("{w}")', f'See("{w}")', f'InParty("{w}")']
        if ch is not None:
            wants.append(f'GlobalGT("CHAPTER","GLOBAL",{ch})')
        opening("EM#BTrio3", n, ofile, wants, f"trio3 banter {n + 1}")
        got = openings("EM#BTrio3", n)
        if len(got) == 1:
            seen, todo = set(), [(got[0][0], got[0][1])]
            while todo:
                k = todo.pop()
                if k in seen or k not in states:
                    continue
                seen.add(k)
                todo += [e["to"] for e in states[k]["edges"] if e["to"]]
            if {k[0] for k in seen} != {"ED#ELARB", "IS#ISOLB", "EM#EVELB"}:
                err(f"trio3 banter {n + 1}: the chain does not speak in all three banter files")
    for k, v in states.items():
        if "EM#BTrio3" in v["trig"] + "".join(e["act"] for e in v["edges"]):
            if not re.search(r'Global(GT)?\("EM#BTrio3","GLOBAL",[012]\)', v["trig"]) and "EM#BTrio3" in v["trig"]:
                err(f"trio3: {k[0]} state {k[1]} reads EM#BTrio3 without a value 0-2")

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
    "Imoen": ("BIMOEN", "IMOEN2", "CC"), "Jaheira": ("BJAHEI", "JAHEIRA", "CEC"),
    "Khalid": ("BKHALI", "KHALID", "CE"), "Minsc": ("BMINSC_", "MINSC", "CEC"),
    "Kivan": ("BKIVAN", "KIVAN", "CEE"), "Coran": ("BCORAN", "CORAN", "CEC"),
    "Viconia": ("BVICON", "VICONIA", "CE"), "Edwin": ("BEDWIN_", "EDWIN", "CEC"),
    "Dynaheir": ("BDYNAH", "DYNAHEIR", "C"), "Branwen": ("BBRANW", "BRANWEN", "E"),
    "Ajantis": ("BAJANT", "AJANTIS", "C"), "Safana": ("BSAFAN", "SAFANA", "EC"),
    "Garrick": ("BGARRI", "GARRICK", "C"), "Xzar": ("BXZAR", "XZAR", "C"),
    "Montaron": ("BMONTA", "MONTARON", "EC"), "Kagain": ("BKAGAI", "KAGAIN", "C"),
    "Tiax": ("BTIAX", "TIAX", "E"),
    # Scout dialogue (v0.6.0, bg1/dlg/scout_banters.d)
    "Faldorn": ("BFALDO", "FALDORN", "CE"), "Sharteel": ("BSHART", "SHARTEEL", "CE"),
    "Alora": ("BALORA", "ALORA", "C"), "Eldoth": ("BELDOT", "ELDOTH", "E"),
}
# Banter n (0-based) of a companion needs CHAPTER above GATE_V[n]: banter 2 Chapter 3+,
# banter 3 (the Scout banters of v0.6.0) Chapter 4+.
GATE_V = [None, 2, 3]
for name, (vfile, dv, order) in VANILLA.items():
    if not any(k[0] == vfile for k in states) and not any(f"EM#V{name}" in v["trig"] for v in states.values()):
        continue  # the companion's banter file is not in the game: the pair is left out
    for n, who in enumerate(order):
        partner = dv if who == "E" else "EM#EVELY"
        wants = BASE + [f'IsValidForPartyDialogue("{partner}")', f'See("{partner}")', f'InParty("{partner}")', TIMER]
        if GATE_V[n] is not None:
            wants.append(f'GlobalGT("CHAPTER","GLOBAL",{GATE_V[n]})')
        opening(f"EM#V{name}", n, "EM#EVELB" if who == "E" else vfile, wants, f"{name} banter {n + 1}")

# The partner's mod is absent: no banter state, no reference to its banter file.
for p in ("elara", "isolde"):
    if p in PARTNERS:
        continue
    counter, pfile, dv, label = PART[p]
    q = "EM#BQueueE" if p == "elara" else "EM#BQueueI"
    for k, v in states.items():
        blob = v["trig"] + "".join(e["act"] + str(e["to"]) for e in v["edges"])
        for bad in (pfile, dv, counter, counter + "2", q):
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
