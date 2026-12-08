#!/usr/bin/env python3
"""Check Evelyn's eight BG1 talks in the decompiled EM#EVELJ.d.

Usage: talks_check.py DIR      (DIR holds the decompiled .d files)

EM#Talk odd value 2n-1 starts talk n. For each: exactly one start state with
the chapter gates of the table; 2 to 4 replies, every opening reply raises
EM#Talk by 1 and restarts EM#TalkTimer; the flirt talks (2, 3, 5, 6) offer
EM#Flirt and EM#FlirtEnd 2 only behind EM#FlirtEnd 0, the others never touch
either global.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dlg_walk as dw  # noqa: E402

GATES = {1: [], 2: [], 3: [], 4: ["GlobalGT(\"CHAPTER\",\"GLOBAL\",2)"], 5: ["GlobalGT(\"CHAPTER\",\"GLOBAL\",2)"],
         6: ["GlobalGT(\"CHAPTER\",\"GLOBAL\",2)"], 7: ["GlobalGT(\"CHAPTER\",\"GLOBAL\",4)"], 8: ["GlobalGT(\"CHAPTER\",\"GLOBAL\",4)"]}
FLIRT = {2, 3, 5, 6}
BASE = ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)']


def reachable(states, start):
    seen, todo = set(), [start]
    while todo:
        n = todo.pop()
        if n in seen or n not in states:
            continue
        seen.add(n)
        todo.extend(e["to"] for e in states[n]["edges"] if e["to"])
    return seen


def main():
    states = dw.load_dir(sys.argv[1])
    bad = 0

    def err(m):
        nonlocal bad
        print("talks_check: " + m)
        bad = 1

    for n in range(1, 9):
        v = 2 * n - 1
        pat = re.compile(r'(?<![A-Za-z!])Global\("EM#Talk","GLOBAL",%d\)' % v)
        starts = [k for k, s in states.items() if k[0] == "EM#EVELJ" and pat.search(s["trig"])]
        if len(starts) != 1:
            err(f"talk {n} (EM#Talk {v}) has {len(starts)} start states in EM#EVELJ, want 1")
            continue
        s = starts[0]
        trig = states[s]["trig"]
        for g in BASE + [dw.squash(x) for x in GATES[n]]:
            if g not in trig:
                err(f"talk {n} start state lacks {g}")
        # A start state with several SAY parts (SAY @a = @b) is a chain of single GOTOs.
        last = s
        while len(states[last]["edges"]) == 1 and not states[last]["edges"][0]["reply"] and states[last]["edges"][0]["to"] in states:
            last = states[last]["edges"][0]["to"]
        replies = [e for e in states[last]["edges"] if e["reply"]]
        if not 2 <= len(replies) <= 4:
            err(f"talk {n} start state has {len(replies)} replies, want 2 to 4")
        for e in replies:
            if 'IncrementGlobal("EM#Talk","GLOBAL",1)' not in e["act"] or 'RealSetGlobalTimer("EM#TalkTimer","GLOBAL",' not in e["act"]:
                err(f"talk {n}: an opening reply does not raise EM#Talk and restart EM#TalkTimer")
        acts = [e for k in reachable(states, s) for e in states[k]["edges"]]
        flirts = [e for e in acts if 'IncrementGlobal("EM#Flirt","GLOBAL",1)' in e["act"]]
        ends = [e for e in acts if 'SetGlobal("EM#FlirtEnd","GLOBAL",2)' in e["act"]]
        if n in FLIRT:
            if not flirts:
                err(f"talk {n} has no flirt reply")
            if not ends:
                err(f"talk {n} has no friendship reply")
            for e in flirts + ends:
                if 'Global("EM#FlirtEnd","GLOBAL",0)' not in e["cond"]:
                    err(f"talk {n}: a flirt or friendship reply is not behind EM#FlirtEnd 0")
        elif flirts or ends or any("EM#Flirt" in e["act"] for e in acts):
            err(f"talk {n} touches EM#Flirt or EM#FlirtEnd (not a flirt talk)")
    return bad


sys.exit(main())
