#!/usr/bin/env python3
"""Check Evelyn's fourteen BG1 talks in the decompiled EM#EVELJ.d.

Usage: talks_check.py DIR      (DIR holds the decompiled .d files)

EM#Talk odd value 2n-1 starts talk n. For each: exactly one start state with
the chapter gates of the table; 2 to 4 replies, every opening reply raises
EM#Talk by 1 and restarts EM#TalkTimer; the flirt talks (2, 5, 7, 8, 9, 14) offer
EM#Flirt and EM#FlirtEnd 2 only behind EM#FlirtEnd 0, the others never touch
either global.
"""
import itertools
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dlg_walk as dw  # noqa: E402

G3 = ["GlobalGT(\"CHAPTER\",\"GLOBAL\",2)"]
G5 = ["GlobalGT(\"CHAPTER\",\"GLOBAL\",4)"]
GATES = {n: [] for n in range(1, 6)}
GATES.update({n: G3 for n in range(6, 11)})
GATES.update({n: G5 for n in range(11, 15)})
FLIRT = {2, 5, 7, 8, 9, 14}
BASE = ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)']


TRIG = re.compile(r'(!?)(GlobalGT|GlobalLT|Global)\("([^"]+)","GLOBAL",(\d+)\)|OR\((\d+)\)')


def holds(cond, g):
    """Evaluate a squashed condition of Global/GlobalGT/GlobalLT (with ! and OR(n)) over g."""
    ok, pending, group = True, 0, []
    for m in TRIG.finditer(cond):
        if m.group(5):
            pending, group = int(m.group(5)), []
            continue
        neg, fn, name, val = m.group(1), m.group(2), m.group(3), int(m.group(4))
        cur = g.get(name, 0)
        r = {"Global": cur == val, "GlobalGT": cur > val, "GlobalLT": cur < val}[fn]
        r = (not r) if neg else r
        if pending:
            group.append(r)
            pending -= 1
            if not pending:
                ok = ok and any(group)
        else:
            ok = ok and r
    return ok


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

    for n in range(1, 15):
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
        # A start state with several SAY parts (SAY @a = @b) is a chain of single GOTOs; one
        # that branches on EM#FlirtEnd (talk 14) has mutually exclusive non-reply GOTOs,
        # each leading to a state of its own with the opening replies.
        reply_states, todo, seen = [], [s], set()
        while todo:
            k = todo.pop()
            if k in seen or k not in states:
                continue
            seen.add(k)
            if any(e["reply"] for e in states[k]["edges"]):
                reply_states.append(k)
                continue
            plain = [e for e in states[k]["edges"] if e["to"]]
            if len(plain) > 1:
                fe = [re.search(r'Global\("EM#FlirtEnd","GLOBAL",\d\)', e["cond"]) for e in plain]
                if not all(fe) or len({m.group(0) for m in fe}) != len(plain):
                    err(f"talk {n}: branches of {k[1]} are not told apart by distinct EM#FlirtEnd values")
            todo.extend(e["to"] for e in plain)
        if not reply_states:
            err(f"talk {n} has no state with opening replies")
        replies = []
        for k in reply_states:
            rs = [e for e in states[k]["edges"] if e["reply"]]
            if not 2 <= len(rs) <= 4:
                err(f"talk {n} start state has {len(rs)} replies, want 2 to 4")
            replies.extend(rs)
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
    talk9(states, err)
    return bad


def talk9(states, err):
    """Talk 9 (Chapter 7, EM#Talk9): one start state, three distinct endings."""
    bad = 0
    pat = re.compile(r'(?<![A-Za-z!])Global\("EM#Talk9","GLOBAL",1\)')
    starts = [k for k, s in states.items() if k[0] == "EM#EVELJ" and pat.search(s["trig"])]
    if len(starts) != 1:
        err(f"talk 9 has {len(starts)} start states in EM#EVELJ, want 1")
        return 1
    s = starts[0]
    for g in BASE:
        if g not in states[s]["trig"]:
            err(f"talk 9 start state lacks {g}")
    last = s
    while len(states[last]["edges"]) == 1 and not states[last]["edges"][0]["reply"] and states[last]["edges"][0]["to"] in states:
        last = states[last]["edges"][0]["to"]
    replies = [e for e in states[last]["edges"] if e["reply"]]
    if not 2 <= len(replies) <= 4:
        err(f"talk 9 start state has {len(replies)} replies, want 2 to 4")
    for e in replies:
        if 'SetGlobal("EM#Talk9","GLOBAL",2)' not in e["act"]:
            err("talk 9: an opening reply does not set EM#Talk9 2")
    nodes = reachable(states, s)
    edges = [e for k in nodes for e in states[k]["edges"]]
    for e in edges:
        for m in re.findall(r'SetGlobal\("EM#Talk9","GLOBAL",(\d+)\)', e["act"]):
            if m != "2":
                err(f"talk 9 sets EM#Talk9 {m}, only 2 is allowed")
        if re.search(r'EM#Flirt"', e["act"]) and 'SetGlobal("EM#FlirtEnd"' not in e["act"]:
            err("talk 9 changes EM#Flirt (it only sets EM#FlirtEnd)")
    def reaches(e, needle):
        return dw.edge_reaches(states, e, dw.squash(needle))

    # The states are found by shape (a decompiled dialogue has numbered states):
    # "choose" is the state that tests EM#Flirt on plain transitions, "queue" the
    # one that tests ED#ElaraFlirtEnd and not EM#Flirt.
    plain = {k: [e for e in states[k]["edges"] if not e["reply"]] for k in nodes}
    choose_k = [k for k in nodes if any("EM#Flirt" in e["cond"] for e in plain[k])]
    queue_k = [k for k in nodes if any("ED#ElaraFlirtEnd" in e["cond"] for e in plain[k]) and k not in choose_k]
    if len(choose_k) != 1 or len(queue_k) != 1:
        err(f"talk 9 has {len(choose_k)} choice states and {len(queue_k)} queue states, want 1 and 1")
        return 1
    choose, queue = states[choose_k[0]], states[queue_k[0]]

    def is_peak(t):
        return any(e["reply"] and 'SetGlobal("EM#FlirtEnd","GLOBAL",1)' in e["act"] for x in chain_of(t) for e in states[x]["edges"])

    def chain_of(t):
        out = [t]
        while len(states[t]["edges"]) == 1 and not states[t]["edges"][0]["reply"] and states[t]["edges"][0]["to"] in states:
            t = states[t]["edges"][0]["to"]
            out.append(t)
        return out

    # Kiss: the gate leads to a state whose "yes" reply is the only way to FlirtEnd 1;
    # a decline reply gives friendship (2).
    kiss = [e for e in choose["edges"] if is_peak(e["to"])]
    if len(kiss) != 1:
        err(f"talk 9 has {len(kiss)} kiss gates (transitions to the peak state), want 1")
    else:
        peak = chain_of(kiss[0]["to"])[-1]
        yes = [e for e in states[peak]["edges"] if e["reply"] and 'SetGlobal("EM#FlirtEnd","GLOBAL",1)' in e["act"]]
        no = [e for e in states[peak]["edges"] if e["reply"] and 'SetGlobal("EM#FlirtEnd","GLOBAL",2)' in e["act"]]
        if len(yes) != 1 or len(no) != 1 or len([e for e in states[peak]["edges"] if e["reply"]]) != 2:
            err("talk 9 kiss state wants exactly two replies: accept (EM#FlirtEnd 1) and decline (EM#FlirtEnd 2)")
    with_one = [e for e in edges if 'SetGlobal("EM#FlirtEnd","GLOBAL",1)' in e["act"]]
    if len(with_one) != 1:
        err(f"talk 9 sets EM#FlirtEnd 1 in {len(with_one)} places, want 1 (the accept reply)")

    # The Infinity Engine does not promise "first true transition wins" for
    # non-reply transitions, so every state's transitions must be mutually
    # exclusive. Walk all global combinations through the choice and queue
    # states: exactly one transition is true and it is the right one.
    queue_to = {}
    for flirt, fend, e_end, i_end in itertools.product(range(5), range(3), (0, 1), (0, 1)):
        g = {"EM#Flirt": flirt, "EM#FlirtEnd": fend, "ED#ElaraFlirtEnd": e_end, "IS#FlirtEnd": i_end}
        tag = f"EM#Flirt {flirt}, EM#FlirtEnd {fend}, ED#ElaraFlirtEnd {e_end}, IS#FlirtEnd {i_end}"
        if flirt > 2 and fend == 0 and not e_end and not i_end:
            want = "peak"
        elif flirt >= 1 and fend == 0 and (e_end or i_end):
            want = "queue"
        else:
            want = "friend"
        true = [e for e in choose["edges"] if holds(e["cond"], g)]
        if len(true) != 1:
            err(f"talk 9 choice has {len(true)} true transitions for {tag}, want exactly 1")
        else:
            t = true[0]["to"]
            got = "peak" if is_peak(t) else "queue" if t == queue_k[0] else "friend"
            if got != want:
                err(f"talk 9 choice goes to the {got} ending for {tag}, want {want}")
            sets2 = 'SetGlobal("EM#FlirtEnd","GLOBAL",2)' in true[0]["act"]
            if sets2 != (want == "queue" or (want == "friend" and fend == 0)):
                err(f"talk 9 choice sets EM#FlirtEnd 2 wrongly for {tag}")
        if e_end or i_end:
            qt = [e for e in queue["edges"] if holds(e["cond"], g)]
            if len(qt) != 1:
                err(f"talk 9 queue has {len(qt)} true transitions for {tag}, want exactly 1")
            else:
                queue_to.setdefault("elara" if e_end else "isolde", set()).add(qt[0]["to"])
    if len(queue_to.get("elara", ())) != 1 or len(queue_to.get("isolde", ())) != 1 or queue_to.get("elara") == queue_to.get("isolde"):
        err("talk 9 queue must name Elara (ED#ElaraFlirtEnd 1) or else Isolde, one state each")
    # Queue: the gate sets 2 and never reaches 1.
    q = [e for e in choose["edges"] if e["to"] == queue_k[0]]
    if not q:
        err("talk 9 has no queue gate")
    for e in q:
        if not reaches(e, 'SetGlobal("EM#FlirtEnd","GLOBAL",2)'):
            err("talk 9 queue ending never sets EM#FlirtEnd 2")
        if reaches(e, 'SetGlobal("EM#FlirtEnd","GLOBAL",1)'):
            err("talk 9 queue ending reaches EM#FlirtEnd 1")
    # The queue and friendship endings carry no way to EM#FlirtEnd 1 (checked above: only one place).
    return bad


sys.exit(main())
