#!/usr/bin/env python3
"""Check Evelyn's fourteen BG1 talks in the decompiled EM#EVELJ.d.

Usage: talks_check.py DIR      (DIR holds the decompiled .d files)

EM#Talk odd value 2n-1 starts talk n. For each: exactly one start state with
the chapter gates of the table; 2 to 4 replies, every opening reply raises
EM#Talk by 1 and restarts EM#TalkTimer; the flirt talks (2, 5, 7, 8, 9, 14) offer
EM#Flirt and EM#FlirtEnd 2 only behind EM#FlirtEnd 0, the others never touch
either global.

Talks C (nine more, EM#TalkC odd 2n-1, text @7000-@7179): one start state each in EM#EVELJ with
the chapter gates (1-2 any, 3-4 CHAPTER 3+, 5-6 CHAPTER 5+, 7-8 CHAPTER 6+, 9 CHAPTER 7 and EM#Talk9 2), three opening replies that make
EM#TalkC even and restart EM#TalkTimer, one to three follow-up states per reply that all end
in EXIT, no flirt and no write to EM#Talk, EM#Flirt, EM#FlirtEnd. When EM#EVELY.baf is in DIR,
its raise blocks are simulated over every chapter, EM#Talk, EM#TalkC and group-talk value (a C
talk raises only at the cap of the ordinary talks, in its chapter, with nothing else ready),
and the start block is checked for every odd value.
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
    talks_c(states, err)
    talks_c_script(err)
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


WRITE_ORD = re.compile(r'(?:SetGlobal|IncrementGlobal)\("EM#(?:Talk|Flirt|FlirtEnd)","GLOBAL"')
G6 = ['GlobalGT("CHAPTER","GLOBAL",5)']
G9 = ['Global("CHAPTER","GLOBAL",7)', 'Global("EM#Talk9","GLOBAL",2)']
C_GATES = {1: [], 2: [], 3: G3, 4: G3, 5: G5, 6: G5, 7: G6, 8: G6, 9: G9}
TALK9_C = ['OR(2)!Global("ED#ElaraTalk9","GLOBAL",1)!IsValidForPartyDialogue("ED#ELARA")',
           'OR(2)!Global("IS#Talk9","GLOBAL",1)!IsValidForPartyDialogue("IS#ISOL")']
SAFE_C = ['InParty(Myself)', 'IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)',
          '!StateCheck(Myself,STATE_SLEEPING)', 'CombatCounter(0)', '!See([ENEMY])']


def talks_c(states, err):
    """Talks C in EM#EVELJ: start states, replies, follow-up states, EXIT, no flirt."""
    for n in range(1, 10):
        v = 2 * n - 1
        pat = re.compile(r'(?<![A-Za-z!])Global\("EM#TalkC","GLOBAL",%d\)' % v)
        starts = [k for k, s in states.items() if k[0] == "EM#EVELJ" and pat.search(s["trig"])]
        if len(starts) != 1:
            err(f"talk C{n} (EM#TalkC {v}) has {len(starts)} start states in EM#EVELJ, want 1")
            continue
        s = starts[0]
        trig = states[s]["trig"]
        for g in BASE + [dw.squash(x) for x in C_GATES[n]]:
            if g not in trig:
                err(f"talk C{n} start state lacks {g}")
        if n <= 2 and "CHAPTER" in trig.replace('GlobalLT("CHAPTER","GLOBAL",8)', ""):
            err(f"talk C{n} is any chapter but its start state has another CHAPTER gate")
        replies = [e for e in states[s]["edges"] if e["reply"]]
        if len(replies) != 3 or len(states[s]["edges"]) != 3:
            err(f"talk C{n} start state has {len(replies)} replies of {len(states[s]['edges'])} transitions, want 3 of 3")
        for e in replies:
            if 'IncrementGlobal("EM#TalkC","GLOBAL",1)' not in e["act"] or 'RealSetGlobalTimer("EM#TalkTimer","GLOBAL",' not in e["act"]:
                err(f"talk C{n}: an opening reply does not raise EM#TalkC to even and restart EM#TalkTimer")
            if not e["to"] or e["to"] not in states:
                err(f"talk C{n}: an opening reply has no follow-up state")
                continue
            seen, todo, ends = set(), [e["to"]], 0
            while todo:
                k = todo.pop()
                if k in seen:
                    continue
                seen.add(k)
                for x in states[k]["edges"]:
                    if WRITE_ORD.search(x["act"]) or "EM#Flirt" in x["act"]:
                        err(f"talk C{n} writes EM#Talk, EM#Flirt or EM#FlirtEnd")
                    if x["to"]:
                        todo.append(x["to"])
                    else:
                        ends += 1
                if states[k]["trig"] != "" and k != e["to"]:
                    err(f"talk C{n}: a follow-up state has a trigger")
            # A decompiled "SAY @a = @b" is two states joined by one plain GOTO: count the pair once.
            linked = [k for k in seen if len(states[k]["edges"]) == 1 and not states[k]["edges"][0]["reply"]
                      and states[k]["edges"][0]["to"]]
            if not 1 <= len(seen) - len(linked) <= 3:
                err(f"talk C{n}: a reply leads to {len(seen) - len(linked)} follow-up states, want 1 to 3")
            if ends == 0 or any(x["to"] and x["to"][0] != "EM#EVELJ" for k in seen for x in states[k]["edges"]):
                err(f"talk C{n}: a follow-up path does not end in EXIT inside EM#EVELJ")
            if any(x["reply"] and "EM#Flirt" in x["act"] for k in seen for x in states[k]["edges"]):
                err(f"talk C{n} has a flirt reply")


def talks_c_script(err):
    """Raise and start blocks of talks C in EM#EVELY.baf (skipped when it was not decompiled)."""
    path = os.path.join(sys.argv[1], "EM#EVELY.baf")
    if not os.path.exists(path):
        return
    text = open(path, encoding="latin-1").read()
    blocks = []
    for m in re.finditer(r"^IF\s*$(.*?)^END", text, re.S | re.M):
        cond, _, act = m.group(1).partition("THEN")
        blocks.append((dw.squash(cond), dw.squash(act)))
    raises = [(c, a) for c, a in blocks if 'IncrementGlobal("EM#TalkC","GLOBAL",1)' in a]
    starts = [(c, a) for c, a in blocks if "StartDialog" in a and 'Global("EM#TalkC","GLOBAL",1)' in c]
    if len(raises) != 5:
        err(f"talks C: {len(raises)} raise blocks in EM#EVELY.baf, want 5 (three caps for talks 1-6, one for 7-8, one for 9)")
    if len(starts) != 1:
        err(f"talks C: {len(starts)} start blocks in EM#EVELY.baf, want 1")
    ej = os.path.join(sys.argv[1], "EM#EVELJ.d")
    has_story = os.path.exists(ej) and "EM#Story" in open(ej, encoding="latin-1").read()
    must = BASE + SAFE_C + TALK9_C + ['!Global("EM#Talk9","GLOBAL",1)']
    for c, a in raises:
        for need in must + ['RealGlobalTimerExpired("EM#TalkTimer","GLOBAL")', '!Global("EM#TalkE","GLOBAL",1)',
                            '!Global("EM#TalkI","GLOBAL",1)', '!Global("EM#TalkG","GLOBAL",1)', 'Global("EM#QTalk","GLOBAL",0)']:
            if need not in c:
                err(f"talks C raise block lacks {need}")
        if 'RealSetGlobalTimer("EM#TalkTimer","GLOBAL",' not in a:
            err("talks C raise block must restart EM#TalkTimer")
        if WRITE_ORD.search(a):
            err("talks C raise block writes EM#Talk, EM#Flirt or EM#FlirtEnd")
        if has_story and not all('!Global("%s#Story%d","GLOBAL",1)' % (p, k) in c for p in ("IS", "EM") for k in range(1, 9)):
            err("talks C raise block does not wait for every story scene")
    for c, a in starts:
        for need in must:
            if need not in c:
                err(f"talks C start block lacks {need}")
        if WRITE_ORD.search(a):
            err("talks C start block writes EM#Talk, EM#Flirt or EM#FlirtEnd")
        if has_story and not all('!Global("%s#Story%d","GLOBAL",1)' % (p, k) in c for p in ("IS", "EM") for k in range(1, 9)):
            err("talks C start block does not wait for every story scene")
        for v in range(0, 20):
            on = holds(strip_t9(c), {"EM#TalkC": v})
            if on != (v % 2 == 1 and v <= 17):
                err(f"talks C start block is {'on' if on else 'off'} for EM#TalkC {v}")
    # Simulate the raise blocks: exactly one fires when talk n is due, none otherwise.
    for ch in range(1, 9):
        cap = 10 if ch < 3 else 20 if ch < 5 else 28
        for talk in range(0, 30):
            for tc in range(0, 20):
                for t9 in (0, 1, 2):
                    for grp in (0, 1):
                        g = {"CHAPTER": ch, "EM#Talk": talk, "EM#TalkC": tc, "EM#QTalk": 0, "EM#Talk9": t9,
                             "EM#TalkE": grp, "EM#TalkI": 0, "EM#TalkG": 0}
                        n = tc // 2 + 1
                        due = (n <= 2 or (n <= 4 and ch >= 3) or (n <= 6 and ch >= 5) or (n <= 8 and ch >= 6)
                               or (n == 9 and ch == 7 and t9 == 2))
                        want = (ch < 8 and talk == cap and tc % 2 == 0 and tc <= 16 and not grp and t9 != 1 and due)
                        fired = sum(1 for c, a in raises if holds(strip_t9(c), g))
                        if fired != (1 if want else 0):
                            err(f"talks C raise: {fired} blocks fire at CHAPTER {ch}, EM#Talk {talk}, EM#TalkC {tc}, EM#Talk9 {t9}, group-talk ready {grp}, want {int(want)}")
                            return


def strip_t9(c):
    for x in TALK9_C:
        c = c.replace(x, "")
    return c


sys.exit(main())
