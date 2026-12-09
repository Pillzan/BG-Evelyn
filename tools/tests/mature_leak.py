#!/usr/bin/env python3
"""Fail if text of the local-only 18+ strings is in any file git tracks or would track (not ignored).

Usage: mature_leak.py REPO_DIR

The words are not written here: they are read at test time from the ignored
EM_Evelyn/tra/english/bg1_mature.tra.
  - Its "// LEAKCHECK:" comment line lists distinctive words (explicit
    vocabulary that has no business in a committed file). Each is searched with
    `git grep -iw` in every tracked file.
  - Every string from @5000 on is cut into runs of eight words; a run found in a
    tracked file means text was copied there.
Without the tra file (a clean clone) there is nothing to read and the check passes.
Prints one "mature_leak: ..." line per problem; exit 0 = none.
"""
import re
import subprocess
import sys

repo = sys.argv[1]
tra = repo + "/EM_Evelyn/tra/english/bg1_mature.tra"
try:
    text = open(tra, encoding="utf-8").read()
except OSError:
    print("mature_leak: no bg1_mature.tra here, nothing to check")
    sys.exit(0)

problems = []
words = []
for m in re.finditer(r"^//\s*LEAKCHECK:(.*)$", text, re.M):
    words += m.group(1).split()
if not words:
    problems.append("bg1_mature.tra has no '// LEAKCHECK: word word ...' line")
for w in words:
    r = subprocess.run(["git", "-C", repo, "grep", "-I", "--untracked", "-n", "-i", "-w", "-F", "-e", w],
                       capture_output=True, text=True)
    if r.returncode == 0:
        for line in r.stdout.splitlines():
            problems.append(f"a tracked file holds a word of the 18+ text: {line[:60]}")

# Eight-word runs of every string.
tracked = subprocess.run(["git", "-C", repo, "ls-files", "--cached", "--others", "--exclude-standard"], capture_output=True, text=True).stdout.split("\n")


def norm(s):
    return re.sub(r"[^a-z0-9']+", " ", s.lower().replace("’", "'")).strip()


corpus = ""
for f in tracked:
    if f and not f.startswith(".superpowers/"):
        try:
            corpus += " " + norm(open(f"{repo}/{f}", encoding="utf-8", errors="replace").read())
        except OSError:
            pass
corpus = " " + corpus + " "
for m in re.finditer(r"^@(\d+)\s*=\s*~(.*?)~", text, re.M | re.S):
    if int(m.group(1)) < 5000:
        continue
    toks = norm(m.group(2)).split()
    for i in range(len(toks) - 7):
        run = " ".join(toks[i:i + 8])
        if f" {run} " in corpus:
            problems.append(f"a run of eight words of @{m.group(1)} is in a tracked file")
            break

# stease_leak (Task 13): the teasing text is @5300-@5499. The strings must exist in the local tra
# (otherwise the run above checked nothing of them), their eight-word runs are covered by the
# loop above (every string from @5000), and a public file may refer to them only by number,
# and only the banter source mature_tease.d may.
ids = [int(m.group(1)) for m in re.finditer(r"^@(\d+)\s*=", text, re.M)]
if not any(5300 <= i <= 5499 for i in ids):
    problems.append("stease_leak: bg1_mature.tra has no text in @5300-@5499")
refs = subprocess.run(["git", "-C", repo, "grep", "-I", "--untracked", "-n", "-E", r"@5[34][0-9][0-9]\b"],
                      capture_output=True, text=True)
for line in refs.stdout.splitlines():
    f = line.split(":", 1)[0]
    if f not in ("EM_Evelyn/bg1/dlg/mature_tease.d",) and not f.startswith(".superpowers/") and f != "tools/tests/mature_leak.py" and f != "tools/tests/mature_check.py":
        problems.append(f"stease_leak: a public file refers to a teasing string: {line[:60]}")

# mtrio_leak: the 18+ trio banter text is @5500-@5599, in the local tra only; a public file may
# name those strings only in bg1/dlg/mature_trio.d, and they must exist locally.
if not any(5500 <= i <= 5599 for i in ids):
    problems.append("mtrio_leak: bg1_mature.tra has no text in @5500-@5599")
refs = subprocess.run(["git", "-C", repo, "grep", "-I", "--untracked", "-n", "-E", r"@55[0-9][0-9]\b"],
                      capture_output=True, text=True)
for line in refs.stdout.splitlines():
    f = line.split(":", 1)[0]
    if f not in ("EM_Evelyn/bg1/dlg/mature_trio.d", "tools/tests/mature_leak.py", "tools/tests/mature_check.py") and not f.startswith(".superpowers/"):
        problems.append(f"mtrio_leak: a public file refers to a trio-banter string: {line[:60]}")

for p in problems:
    print("mature_leak: " + p)
sys.exit(1 if problems else 0)
