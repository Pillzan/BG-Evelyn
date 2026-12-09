#!/usr/bin/env python3
"""Walk decompiled dialogue (.D) files across GOTO and EXTERN links.

Usage:
  dlg_walk.py DIR reach  FILE START_TRIGGER_REGEX ACTION_NEEDLE
  dlg_walk.py DIR replies FILE START_TRIGGER_REGEX ACTION_NEEDLE COUNT
  dlg_walk.py DIR avoid  FILE START_TRIGGER_REGEX ACTION_NEEDLE
  dlg_walk.py DIR some   FILE START_TRIGGER_REGEX ACTION_NEEDLE
  dlg_walk.py DIR via    FILE ACTION1 ACTION2 COUNT
  dlg_walk.py DIR condavoid FILE COND ACTION COUNT

DIR holds the decompiled FILE.d files (names without extension, any case).
Triggers and actions have their whitespace removed before matching. A state is
identified by (file, label), so a CHAIN that crosses files is followed.

reach    every transition of the start state(s) that has REPLY text and whose
         own action or any later action holds ACTION_NEEDLE ... precisely:
         from each reply of a start state, a walk reaches a transition whose
         action holds ACTION_NEEDLE. (The start state needs at least 1 reply.)
replies  the start state(s) have exactly COUNT replies, and each reply's walk
         reaches ACTION_NEEDLE.
some     like reach, but only one reply of each start state has to get there.
avoid    no walk from the start state(s) reaches a transition whose action
         holds ACTION_NEEDLE (used for "wait here" in Candlekeep).
A needle starting with "=" must equal the whole action.
via      exactly COUNT reply transitions in FILE have an action holding ACTION1
         and each of them reaches ACTION2.
condavoid exactly COUNT transitions of FILE have a condition holding COND, and
         none of them reaches ACTION.
Exit 0 on success; failures are printed and give exit 1.
"""
import os
import re
import sys

# WeiDU puts a /* Triggers after states ... */ comment after WEIGHT when the weights reorder the states.
STATE = re.compile(r"IF\s+(?:WEIGHT\s+#-?\d+\s*)?(?:/\*.*?\*/\s*)?~(?P<trig>[^~]*)~\s+THEN\s+BEGIN\s+(?P<label>\S+)", re.S)
TRANS = re.compile(
    r"IF\s+~(?P<cond>[^~]*)~\s+THEN\s+"
    r"(?P<reply>REPLY\s+(?:~[^~]*~|#\d+)\s*(?:\[[^\]]*\]\s*)?)?"
    r"(?:DO\s+~(?P<act>[^~]*)~\s*)?"
    r"(?:(?:UNSOLVED_|SOLVED_)?JOURNAL\s+(?:~[^~]*~|#\d+)\s*)?"
    r"(?:(?:GOTO\s+(?P<goto>\S+))|(?:EXTERN\s+~?(?P<ef>[^\s~]+)~?\s+(?P<el>\S+))|(?P<exit>EXIT))",
    re.S,
)


def squash(text):
    return re.sub(r"\s+", "", text)


def load_file(path, name, states):
    text = open(path, encoding="latin-1").read()
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    starts = [(s.start(), s.group("label"), s.group("trig")) for s in STATE.finditer(text)]
    for i, (pos, label, trig) in enumerate(starts):
        end = starts[i + 1][0] if i + 1 < len(starts) else len(text)
        body = text[pos:end]
        header = STATE.match(body)
        edges = []
        for m in TRANS.finditer(body, header.end()):
            target = None
            if m.group("goto"):
                target = (name, m.group("goto"))
            elif m.group("ef"):
                target = (m.group("ef").upper(), m.group("el"))
            edges.append({"cond": squash(m.group("cond")), "act": squash(m.group("act") or ""), "reply": bool(m.group("reply")), "to": target})
        states[(name, label)] = {"trig": squash(trig), "edges": edges}


def load_dir(d):
    states = {}
    for f in os.listdir(d):
        if f.lower().endswith(".d"):
            load_file(os.path.join(d, f), f[:-2].upper(), states)
    return states


def hit(act, needle):
    """needle '=X' matches an action equal to X; otherwise a substring."""
    return act == needle[1:] if needle.startswith("=") else needle in act


def walk(states, start, needle):
    """True if a walk from the state `start` reaches a transition action with needle."""
    seen, todo = set(), [start]
    while todo:
        node = todo.pop()
        if node in seen or node not in states:
            continue
        seen.add(node)
        for e in states[node]["edges"]:
            if hit(e["act"], needle):
                return True
            if e["to"]:
                todo.append(e["to"])
    return False


def edge_reaches(states, e, needle):
    if hit(e["act"], needle):
        return True
    return bool(e["to"]) and walk(states, e["to"], needle)


def main():
    d, mode, file, regex, needle = sys.argv[1:6]
    states = load_dir(d)
    file = file.upper()
    if mode == "via":
        act1, act2, count = squash(regex), needle, int(sys.argv[6])
        found = [e for k, v in states.items() if k[0] == file for e in v["edges"] if e["reply"] and act1 in e["act"]]
        bad = 0
        if len(found) != count:
            print(f"dlg_walk: {file} has {len(found)} replies with '{act1}', want {count}")
            bad = 1
        for e in found:
            if not edge_reaches(states, e, squash(act2)):
                print(f"dlg_walk: a {file} reply with '{act1}' never reaches '{act2}'")
                bad = 1
        return bad
    if mode == "condavoid":
        cond, act, count = squash(regex), squash(needle), int(sys.argv[6])
        found = [e for k, v in states.items() if k[0] == file for e in v["edges"] if cond in e["cond"]]
        bad = 0
        if len(found) != count:
            print(f"dlg_walk: {file} has {len(found)} transitions with condition '{cond}', want {count}")
            bad = 1
        for e in found:
            if edge_reaches(states, e, act):
                print(f"dlg_walk: a {file} transition with condition '{cond}' reaches '{act}'")
                bad = 1
        return bad
    starts = [k for k, v in states.items() if k[0] == file and re.search(regex, v["trig"])]
    if not starts:
        print(f"dlg_walk: no state of {file} has a trigger matching {regex}")
        return 1
    bad = 0
    needle = squash(needle)
    for s in starts:
        edges = states[s]["edges"]
        replies = [e for e in edges if e["reply"]]
        if mode == "avoid":
            if walk(states, s, needle):
                print(f"dlg_walk: {file} state {s[1]} ({states[s]['trig'][:40]}) reaches '{needle}'")
                bad = 1
            continue
        if not replies:
            print(f"dlg_walk: {file} state {s[1]} has no replies")
            bad = 1
        if mode == "replies" and len(replies) != int(sys.argv[6]):
            print(f"dlg_walk: {file} state {s[1]} has {len(replies)} replies, want {sys.argv[6]}")
            bad = 1
        if mode == "some":
            if not any(edge_reaches(states, e, needle) for e in replies):
                print(f"dlg_walk: no reply of {file} state {s[1]} reaches '{needle}'")
                bad = 1
            continue
        for i, e in enumerate(replies):
            if not edge_reaches(states, e, needle):
                print(f"dlg_walk: {file} state {s[1]} reply {i + 1} never reaches '{needle}'")
                bad = 1
    return bad


if __name__ == "__main__":
    sys.exit(main())
