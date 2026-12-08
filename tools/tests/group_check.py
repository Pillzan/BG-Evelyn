#!/usr/bin/env python3
"""Check Evelyn's three BG1 talks about the group (E: Elara, I: Isolde, G: both).

Usage: group_check.py DIR      (DIR holds the decompiled EM#EVELY.baf and EM#EVELJ.d)

Once-globals EM#TalkE, EM#TalkI, EM#TalkG: 0 not ready, 1 ready, 2 done.
Script: per talk three raise blocks, one per cap of the ordinary talks
(EM#Talk 10 with CHAPTER below 3, 20 with CHAPTER below 5, 28), each with the
BG1 gates, the safety lines, the timer expired, the subject in the party and
her bond (EM#BElara / EM#BIsolde above 1; G: both, CHAPTER above 4), and no
other group talk ready. A start block per talk with the same gates, the
subject in the party and no talk 9 ready. Nothing in them writes EM#Talk,
EM#Flirt or EM#FlirtEnd. Dialogue: one start state per talk in EM#EVELJ with the
same gates, 2 or 3 opening replies that set the once-global to 2 and restart
EM#TalkTimer, and no write to EM#Talk, EM#Flirt or EM#FlirtEnd.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dlg_walk as dw  # noqa: E402

BASE = ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)']
SAFE = ['InParty(Myself)', 'IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)',
        '!StateCheck(Myself,STATE_SLEEPING)', 'CombatCounter(0)', '!See([ENEMY])']
TALK9 = ['OR(2)!Global("ED#ElaraTalk9","GLOBAL",1)!IsValidForPartyDialogue("ED#ELARA")',
         'OR(2)!Global("IS#Talk9","GLOBAL",1)!IsValidForPartyDialogue("IS#ISOL")',
         '!Global("EM#Talk9","GLOBAL",1)']
ELARA = ['InParty("ED#ELARA")', 'GlobalGT("EM#BElara","GLOBAL",1)']
ISOLDE = ['InParty("IS#ISOL")', 'GlobalGT("EM#BIsolde","GLOBAL",1)']
SUBJECT = {"E": ELARA, "I": ISOLDE, "G": ELARA + ISOLDE + ['GlobalGT("CHAPTER","GLOBAL",4)']}
CAPS = [(10, 'GlobalLT("CHAPTER","GLOBAL",3)'), (20, 'GlobalLT("CHAPTER","GLOBAL",5)'), (28, None)]
FORBID = ['"EM#Talk","GLOBAL"', '"EM#Flirt","GLOBAL"', '"EM#FlirtEnd","GLOBAL"']
# A write to one of these (SetGlobal/IncrementGlobal), not a test of them.
WRITE = re.compile(r'(?:SetGlobal|IncrementGlobal)\("EM#(?:Talk|Flirt|FlirtEnd)","GLOBAL"')

bad = 0


def err(m):
    global bad
    print("group_check: " + m)
    bad = 1


def baf_blocks(path):
    text = open(path, encoding="latin-1").read()
    out = []
    for m in re.finditer(r"^IF\s*$(.*?)^END", text, re.S | re.M):
        body = m.group(1)
        cond, _, act = body.partition("THEN")
        out.append((dw.squash(cond), dw.squash(act)))
    return out


def has(cond, need):
    return need in cond


def check_script(d):
    path = os.path.join(d, "EM#EVELY.baf")
    if not os.path.exists(path):
        err("EM#EVELY.baf was not decompiled")
        return
    blocks = baf_blocks(path)
    for x in "EIG":
        g = f'"EM#Talk{x}","GLOBAL"'
        raises = [(c, a) for c, a in blocks if f'SetGlobal({g},1)' in a]
        starts = [(c, a) for c, a in blocks if 'StartDialog' in a and f'Global({g},1)' in c]
        want = 1 if x == "G" else 3
        if len(raises) != want:
            err(f"talk {x}: {len(raises)} raise blocks, want {want}")
        if len(starts) != 1:
            err(f"talk {x}: {len(starts)} start blocks, want 1")
        if x == "G" and raises:
            ords = [i for i, (c, a) in enumerate(blocks) if 'IncrementGlobal("EM#Talk","GLOBAL",1)' in a
                    and 'Global("EM#Talk","GLOBAL",24)' in c]
            gi = blocks.index(raises[0])
            if not ords or gi > min(ords):
                err("talk G raise block must come before the ordinary Chapter 5 raise block")
        seen = set()
        for c, a in raises:
            for need in BASE + SAFE + SUBJECT[x] + [f'Global({g},0)', 'RealGlobalTimerExpired("EM#TalkTimer","GLOBAL")']:
                if not has(c, need):
                    err(f"talk {x} raise block lacks {need}")
            for o in "EIG":
                if o != x and not has(c, f'!Global("EM#Talk{o}","GLOBAL",1)'):
                    err(f"talk {x} raise block does not wait for a ready talk {o}")
            if WRITE.search(a):
                err(f"talk {x} raise block writes EM#Talk, EM#Flirt or EM#FlirtEnd")
            if x == "G":
                if 'RealSetGlobalTimer("EM#TalkTimer","GLOBAL",' not in a:
                    err("talk G raise block must restart EM#TalkTimer (the ordinary raise would otherwise take the slot)")
            elif 'RealSetGlobalTimer' in a:
                err(f"talk {x} raise block restarts a timer (the opening reply does that)")
            if x == "G":
                if not has(c, 'OR(3)Global("EM#Talk","GLOBAL",24)Global("EM#Talk","GLOBAL",26)Global("EM#Talk","GLOBAL",28)'):
                    err("talk G raise is not OR(3) of EM#Talk 24, 26, 28")
                seen = {10, 20, 28}
                continue
            for n, ch in CAPS:
                if has(c, f'Global("EM#Talk","GLOBAL",{n})'):
                    if ch and not has(c, ch):
                        err(f"talk {x} raise at EM#Talk {n} lacks {ch}")
                    seen.add(n)
        if seen != {10, 20, 28}:
            err(f"talk {x} raise blocks cover EM#Talk {sorted(seen)}, want 10, 20, 28")
        for c, a in starts:
            for need in BASE + SAFE + SUBJECT[x] + TALK9:
                if not has(c, need):
                    err(f"talk {x} start block lacks {need}")
            if WRITE.search(a):
                err(f"talk {x} start block writes EM#Talk, EM#Flirt or EM#FlirtEnd")


def check_dialogue(d):
    states = dw.load_dir(d)
    for x in "EIG":
        pat = re.compile(r'(?<![A-Za-z!])Global\("EM#Talk%s","GLOBAL",1\)' % x)
        starts = [k for k, s in states.items() if k[0] == "EM#EVELJ" and pat.search(s["trig"])]
        if len(starts) != 1:
            err(f"talk {x}: {len(starts)} start states in EM#EVELJ, want 1")
            continue
        s = starts[0]
        trig = states[s]["trig"]
        for need in BASE + SUBJECT[x]:
            if need not in trig:
                err(f"talk {x} start state lacks {need}")
        rs = [e for e in states[s]["edges"] if e["reply"]]
        if not 2 <= len(rs) <= 3:
            err(f"talk {x} start state has {len(rs)} replies, want 2 or 3")
        for e in rs:
            if f'SetGlobal("EM#Talk{x}","GLOBAL",2)' not in e["act"] or \
               'RealSetGlobalTimer("EM#TalkTimer","GLOBAL",' not in e["act"]:
                err(f"talk {x}: an opening reply does not set EM#Talk{x} 2 and restart EM#TalkTimer")
        seen, todo = set(), [s]
        while todo:
            k = todo.pop()
            if k in seen or k not in states:
                continue
            seen.add(k)
            for e in states[k]["edges"]:
                if WRITE.search(e["act"]):
                    err(f"talk {x} writes EM#Talk, EM#Flirt or EM#FlirtEnd")
                if e["to"]:
                    todo.append(e["to"])


if __name__ == "__main__":
    check_script(sys.argv[1])
    check_dialogue(sys.argv[1])
    sys.exit(bad)
