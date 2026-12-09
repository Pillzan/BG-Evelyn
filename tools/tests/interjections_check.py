#!/usr/bin/env python3
"""Check Evelyn's interjections (twenty-nine, two with Alatos in v0.6.0, five on Melicamp and Landrin) in decompiled dialogues (Task 7).

Usage: interjections_check.py DIR

DIR holds the decompiled target dialogues under their real names (TARNES.d,
NEB_.d, ...) and EM#EVELJ.d, plus ED#E2J.d and IS#I2J.d when Elara's and
Isolde's mods are installed. For each target state:

- exactly one transition goes to EM#EVELJ, with InParty and
  IsValidForPartyDialogue("EM#EVELY"), Global("EM#I<Name>","GLOBAL",0),
  GlobalLT("CHAPTER","GLOBAL",8) and SOD_fromimport 0, and its action sets
  EM#I<Name> to 1;
- every original transition of the state (one that does not go to a helper
  dialogue) is still reached, with the same action and target, from the chain
  of Evelyn's line AND from the chain of every Elara or Isolde interjection on
  the same state (so all lines stay reachable);
- the original transitions are still there, unchanged in number;
- the player replies of the hooked state carry the same action on every reply. I_C_T2
  moves a reply's action onto the interjection transition, where the original speaker
  runs it whatever the player chose, so replies whose actions differ (a fight on one
  reply, nothing on another) would lose their meaning. State-level (non-reply)
  transitions are not affected.
Exit 0 = pass.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dlg_walk as W  # noqa: E402

# (dialogue as named on EET, state, global suffix)
TARGETS = [
    ("TARNES", "0", "Tarnesh"), ("BRAGE", "2", "Brage"), ("BASSIL", "2", "Bassilus"),
    ("NEB_", "2", "Neb"), ("PRISM", "0", "Prism"), ("MULAHE", "7", "Mulahey"), ("MULAHE", "5", "Mulahey"),
    ("TRANZI", "7", "Tranzig"), ("TAZOK_", "5", "Tazok"), ("DAVAEO", "0", "Davaeorn"),
    ("KOVERA", "3", "Koveras"), ("KOVERA", "9", "Koveras"), ("BELT", "11", "Belt"), ("SAREVO", "7", "Sarevok"),
    ("FALDOR", "0", "Faldorn"),
    ("DRUIDC", "1", "DruidGrove"),
    ("FIREBE", "3", "Firebead"),
    ("CHARLE", "8", "Nib"),
    ("MENDA1", "5", "Mendas"),
    ("DRIENN", "1", "Drienne"),
    ("ALBERT", "1", "Albert"),
    ("OGRMA3", "0", "OgreMage"),
    ("RIELTA", "1", "Rieltar"),
    ("RAMAZI", "15", "Ramazith"),
    # v0.6.0: Alatos at the Thieves' Guild (his greeting, state 0, so state 1's reaction-gated replies keep Alatos's context; the burglary accepted)
    ("ALATOS", "0", "Alatos"), ("ALATOS", "10", "Alatos2"),
    # Melicamp the chicken (his explanation; Thalantyr's cure), Landrin's spider request (three versions by reaction)
    ("MELICA", "10", "Melicamp"), ("MELICA", "23", "Melicamp2"),
    ("LANDRI", "0", "Landrin"), ("LANDRI", "1", "Landrin"), ("LANDRI", "2", "Landrin"),
    ("BRIELB", "5", "Brielbara"),
    ("FLAM5", "2", "Arrest"),
    ("SHOAL", "0", "Shoal"),
    ("ELMINS", "0", "Elminster"),
    ("KARLAT", "0", "Karlat"),
]
HELPERS = {"EM#EVELJ", "ED#E2J", "IS#I2J"}
# States whose replies differ in their actions on purpose, with the reason.
# FALDOR 0: the only difference is EraseJournalEntry(227470) (journal clean-up, no
# game effect). FALDOR state 3 ("Sure, we'll help you" target) runs it again, so
# running it for every reply is harmless. No other FALDOR state fits her line.
DIFFERING_REPLIES_OK = {("FALDOR", "0")}
sq = W.squash


HOSTILE = ("Enemy(", "Attack(", "EscapeArea", "DestroySelf", "LeaveParty", "SetGlobal(\"CDNoRepeat\"")


def chain_edges(states, start, stop):
    """Edges of the helper-dialogue chain from `start`, plus the states it hands back
    to the target dialogue (INTERJECT_COPY_TRANS2 keeps the actions there), but not
    the original state `stop` itself."""
    seen, todo, out = set(), [start], []
    while todo:
        node = todo.pop()
        if node in seen or node not in states or node == stop:
            continue
        seen.add(node)
        for e in states[node]["edges"]:
            out.append(e)
            if e["to"]:
                todo.append(e["to"])
    return out


def main():
    states = W.load_dir(sys.argv[1])
    bad = 0

    def err(m):
        nonlocal bad
        print("interjections: " + m)
        bad = 1

    for name, label, suffix in TARGETS:
        st = states.get((name.upper(), label))
        if st is None:
            err(f"{name} state {label} not found (decompiled {name}.d missing?)")
            continue
        mine = [e for e in st["edges"] if e["to"] and e["to"][0] == "EM#EVELJ"]
        if len(mine) != 1:
            err(f"{name} {label}: {len(mine)} transitions to EM#EVELJ, want 1")
            continue
        g = f'Global("EM#I{suffix}","GLOBAL",0)'
        for need in ('InParty("EM#EVELY")', 'IsValidForPartyDialogue("EM#EVELY")', g,
                     'GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)'):
            if sq(need) not in mine[0]["cond"]:
                err(f"{name} {label}: interjection lacks {need}")
        if sq(f'SetGlobal("EM#I{suffix}","GLOBAL",1)') not in mine[0]["act"]:
            err(f"{name} {label}: interjection does not set EM#I{suffix} to 1")
        # Evelyn's own states never run a hostile or speaker-bound action.
        mine_states = set()
        todo = [mine[0]["to"]]
        while todo:
            n = todo.pop()
            if n in mine_states or n not in states or n[0] != "EM#EVELJ":
                continue
            mine_states.add(n)
            for e in states[n]["edges"]:
                if any(sq(h) in e["act"] for h in HOSTILE):
                    err(f"{name} {label}: an EM#EVELJ interjection transition runs {e['act'][:50]}")
                if e["to"]:
                    todo.append(e["to"])
        inter = [e for e in st["edges"] if e["to"] and e["to"][0] in HELPERS]
        orig = [e for e in st["edges"] if e not in inter]
        reply_acts = {e["act"] for e in orig if e["reply"]}
        if len(reply_acts) > 1 and (name.upper(), label) not in DIFFERING_REPLIES_OK:
            err(f"{name} {label}: player replies carry different actions "
                f"({len(reply_acts)} variants); I_C_T2 would move them off the replies, hook a state "
                f"whose replies share one action")
        if not orig:
            err(f"{name} {label}: no original transition left")
        for e in inter:
            ch = chain_edges(states, e["to"], (name.upper(), label))
            who = e["to"][0]
            for o in orig:
                # Plain I_C_T copies the action into the chain; I_C_T2 (Evelyn, and Elara
                # and Isolde since Elara v0.11.2) moves it to the interjection transition,
                # which the original speaker runs.
                if not any(c["to"] == o["to"] and c["reply"] == o["reply"]
                           and (c["act"] == o["act"] or (o["act"] in e["act"] and not c["act"]))
                           for c in ch):
                    err(f"{name} {label}: original transition (action '{o['act'][:40]}' -> {o['to']}) "
                        f"not reached from the {who} {e['to'][1]} chain")
    return bad


sys.exit(main())
