#!/bin/sh
# Structural checks of the installed EET component 0, run by check-install.sh
# while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/eet-files.txt tools/tests/eet-checks.sh
#
# Decompiles from GAME_DIR/override into a temporary folder $TMP (the game
# folder is only read) and asserts what the mod installs. Exit 0 = pass;
# otherwise prints "check: <reason>" lines and exits 1. Later tasks append
# assertions above the final exit block, using fail() and $TMP.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
[ -f "$GAME_DIR/EET/EET.tp2" ] || { echo "check: $GAME_DIR is not an EET game (no EET/EET.tp2)"; exit 1; }
WEIDU="$REPO_DIR/tools/weidu/weidu"
OV="$GAME_DIR/override"
LOG="$GAME_DIR/WeiDU.log"

FAILED=0
fail() { echo "check: $1"; FAILED=1; }

# Decompile work folder: the game's data is linked in, output goes to $TMP/out.
TMP=$(mktemp -d)
# EM_KEEP=DIR keeps a copy of the decompiled files ($TMP/t3) for debugging a failed check.
trap '[ -z "${EM_KEEP:-}" ] || cp -R "$TMP/t3" "$EM_KEEP"; rm -rf "$TMP"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$TMP/$x"; done
mkdir "$TMP/out"

# --- WeiDU.log: component 0 is installed, and before EET_end ------------------
EM_LINE=$(grep -ni '^~EM_EVELYN/EM_EVELYN.TP2~ #0 #0 ' "$LOG" | head -1 | cut -d: -f1)
EETEND_LINE=$(grep -ni '^~EET_END/EET_END.TP2~' "$LOG" | tail -1 | cut -d: -f1)
if [ -z "$EM_LINE" ]; then
  fail "WeiDU.log has no ~EM_EVELYN/EM_EVELYN.TP2~ #0 #0"
elif [ -n "$EETEND_LINE" ] && [ "$EETEND_LINE" -lt "$EM_LINE" ]; then
  fail "EET_end is listed before EM_Evelyn in WeiDU.log"
elif [ -z "$EETEND_LINE" ] && [ "${EM_TEST_SKIP_EET_END:-}" != 1 ]; then
  fail "EET_end is missing from WeiDU.log (it must be installed after the mod)"
fi

# --- Portraits are 24-bit BMPs of the right size -------------------------------
python3 -I - "$OV" <<'PY' || FAILED=1
import struct, sys, os
ov = sys.argv[1]
bad = 0
for stem in ("EM#EVEL", "EM#JORA", "EM#GRAT", "EM#ALDO", "EM#PELL"):
  for suffix, (w, h) in {"L": (210, 330), "M": (169, 266), "S": (54, 84)}.items():
    p = os.path.join(ov, f"{stem}{suffix}.BMP")
    if not os.path.exists(p):
        continue  # reported by check-install.sh
    d = open(p, "rb").read(30)
    gw, gh = struct.unpack("<ii", d[18:26])
    bpp = struct.unpack("<H", d[28:30])[0]
    if d[:2] != b"BM" or (gw, abs(gh), bpp) != (w, h, 24):
        print(f"check: {stem}{suffix}.BMP is {gw}x{gh} {bpp}-bit, want {w}x{h} 24-bit"); bad = 1
sys.exit(bad)
PY

# --- Evelyn: creature, bow, NPC table rows (Task 2) ----------------------------
CRE_PY="$REPO_DIR/tools/tests/cre.py"
python3 -I "$CRE_PY" "$OV/EM#EVELY.CRE" level=1 class=4 alignment=0x21 \
  race=1 gender=2 animation=0x6110 stats=15/18/16/12/14/13 script_name='EM#EVELY' \
  dialog='EM#EVELY' override_script='EM#EVELY' default_script= \
  small_portrait='EM#EVELS' large_portrait='EM#EVELL' ea=128 hp_max=8 thac0=20 saves=13/14/12/16/15 \
  open_locks=20 find_traps=20 move_silently=0 hide_in_shadows=0 pick_pockets=0 detect_illusion=0 set_traps=0 lore=3 \
  || FAILED=1
EM_VOICE=$(sed -n 's/^OUTER_SPRINT em_voice[[:space:]]*~\([A-Za-z0-9_]*\)~.*/\1/p' "$REPO_DIR/EM_Evelyn/lib/config.tpa")
[ -n "$EM_VOICE" ] || fail "no em_voice in lib/config.tpa"
python3 -I - "$OV" "$GAME_DIR" "$EM_VOICE" <<'PY' || FAILED=1
import os, struct, sys
ov, game, voice = sys.argv[1:4]
bad = 0
def err(m):
    global bad
    print("check: " + m); bad = 1
def cstr(d, off, n): return d[off:off+n].split(b"\0", 1)[0].decode("latin-1")
cre = open(os.path.join(ov, "EM#EVELY.CRE"), "rb").read()

# Soundset: every slot of the em_voice column (read from lib/config.tpa) of CHARSND.2DA.
lines = open(os.path.join(ov, "CHARSND.2DA"), encoding="latin-1").read().splitlines()
col = [h.upper() for h in lines[2].split()].index(voice.upper()) + 1
n = 0
for l in lines[3:]:
    r = l.split()
    if len(r) <= col or not r[0].isdigit() or int(r[0]) >= 100 or int(r[0]) == 74: continue
    n += 1
    got = struct.unpack_from("<i", cre, 0xa4 + int(r[0]) * 4)[0]
    if got != int(r[col]): err(f"EM#EVELY.CRE sound slot {r[0]} is {got}, want {voice} {r[col]}")
if n == 0: err(f"no CHARSND.2DA slot compared for {voice}")

# Items: EM#BOW in a weapon slot (9-12), a quiver of arrows, a sword, armour, potions.
ioff, icnt = struct.unpack_from("<II", cre, 0x2bc)
items = [(cstr(cre, ioff + i * 0x14, 8).upper(), struct.unpack_from("<H", cre, ioff + i * 0x14 + 8)[0]) for i in range(icnt)]
soff = struct.unpack_from("<I", cre, 0x2b8)[0]
slots = struct.unpack_from("<40H", cre, soff)
def slot_of(res):
    return [s for s, ix in enumerate(slots) if ix != 0xFFFF and ix < icnt and items[ix][0] == res]
if not any(9 <= s <= 12 for s in slot_of("EM#BOW")): err(f"EM#BOW is not in a weapon slot (slots {slot_of('EM#BOW')})")
for res, label in (("AROW01", "arrows"), ("SW1H07", "short sword"), ("LEAT01", "leather armour"), ("POTN08", "healing potions")):
    if not slot_of(res): err(f"EM#EVELY.CRE carries no {label} ({res})")
if slot_of("AROW01") and not any(13 <= s <= 15 for s in slot_of("AROW01")): err("arrows are not in a quiver slot")
if slot_of("LEAT01") and 1 not in slot_of("LEAT01"): err("leather armour is not worn")

# EM#BOW: opcode 319, power 1, parameter 2 = 11, resource EM#EVELY, among the equipping effects.
itm = open(os.path.join(ov, "EM#BOW.ITM"), "rb").read()
foff = struct.unpack_from("<I", itm, 0x6a)[0]
first, count = struct.unpack_from("<HH", itm, 0x6e)
found = False
for i in range(first, first + count):
    o = foff + i * 0x30
    op, tgt, power = struct.unpack_from("<HBB", itm, o)
    p1, p2 = struct.unpack_from("<ii", itm, o + 4)
    if op == 319 and power == 1 and p2 == 11 and cstr(itm, o + 0x14, 8).upper() == "EM#EVELY": found = True
if not found: err("EM#BOW.ITM has no equipping opcode 319 (power 1, parameter 2 = 11) naming EM#EVELY")
if struct.unpack_from("<H", itm, 0x1c)[0] != 0xf: err("EM#BOW.ITM is not a bow")

# NPC tables: BGDIALOG and BGBANTER have the row, the six others do not.
def rows(t):
    p = os.path.join(ov, t + ".2DA")
    if not os.path.exists(p): return None
    return [l.split() for l in open(p, encoding="latin-1").read().splitlines()[3:] if l.split()]
want = {"BGDIALOG": ["EM#EVELP", "EM#EVELJ", "EM#EVELD"], "BGBANTER": ["EM#EVELB"]}
for t, cols in want.items():
    r = rows(t)
    mine = [x for x in (r or []) if x[0].upper() == "EM#EVELY"]
    if len(mine) != 1: err(f"{t}.2DA has {len(mine)} EM#EVELY rows (want 1)"); continue
    got = [c.upper() for c in mine[0][1:]]
    if got[:len(cols)] != cols or any(c != "***" for c in got[len(cols):]): err(f"{t}.2DA row is '{' '.join(mine[0])}', want 'EM#EVELY {' '.join(cols)}'")
# EET_end, installed after the mod, fills in the missing rows of every NPC itself;
# the mod's own installation adds none, which only shows without EET_end
# (EM_TEST_SKIP_EET_END=1 tools/tests/check-install.sh ...).
eet_end = "~EET_END/EET_END.TP2~" in open(os.path.join(game, "WeiDU.log"), encoding="latin-1").read().upper()
for t in (() if eet_end else ("BDDIALOG", "PDIALOG", "25DIALOG", "BDBANTER", "INTERDIA", "25BANTER")):
    r = rows(t)
    if r and any(x[0].upper() == "EM#EVELY" for x in r): err(f"{t}.2DA has an EM#EVELY row (BG1 only)")
sys.exit(bad)
PY

# Proficiencies (opcode 233): Long Bow 2 pips (id 104), nothing else, none above the Scout
# column of WEAPPROF.2DA (the kit's own column, EM#SCOUT).
(cd "$TMP" && "$WEIDU" --game . --out out --biff-get WEAPPROF.2DA >/dev/null 2>&1)
PROFS=$(python3 -I "$REPO_DIR/tools/tests/cre_fx.py" fx "$OV/EM#EVELY.CRE" | awk '$1==233{print $2":"$3}' | sort | tr '\n' ' ')
[ "$PROFS" = "2:104 " ] || fail "EM#EVELY.CRE proficiencies are '$PROFS', want '2:104 '"
WP="$TMP/out/WEAPPROF.2DA"; [ -f "$OV/WEAPPROF.2DA" ] && WP="$OV/WEAPPROF.2DA"
python3 -I "$REPO_DIR/tools/tests/cre_fx.py" profs "$OV/EM#EVELY.CRE" "$WP" EM#SCOUT || FAILED=1
# Level 1 Scout: Quickstep (GA_EM#SC02, spell EM#SC02) is her only innate, known and memorized once.
# The kit's level 1 passive (AP_EM#SC01) is baked in as six permanent effects (opcodes 91, 90, 59, 275, and 92 and 277 set to 0).
SPELLS=$(python3 -I "$REPO_DIR/tools/tests/cre_fx.py" spells "$OV/EM#EVELY.CRE" | tr '\n' ';') || fail "cre_fx.py spells crashed on EM#EVELY.CRE"
[ "$SPELLS" = "known EM#SC02 2;mem EM#SC02;" ] || fail "EM#EVELY.CRE spells are '$SPELLS', want only 'known EM#SC02 2;mem EM#SC02;'"
KITFX=$(python3 -I "$REPO_DIR/tools/tests/cre_fx.py" fx "$OV/EM#EVELY.CRE" | awk '$1==91||$1==90||$1==59||$1==275||$1==92||$1==277{print $1":"$2":"$3":"$4}' | sort | tr '\n' ' ')
[ "$KITFX" = "275:10:0:9 277:0:1:9 59:10:0:9 90:10:0:9 91:15:0:9 92:0:1:9 " ] || fail "EM#EVELY.CRE kit effects (opcode:p1:p2:timing) are '$KITFX', want '275:10:0:9 277:0:1:9 59:10:0:9 90:10:0:9 91:15:0:9 92:0:1:9 ' (Wilderness Training, Pick Pockets and Set Traps set to 0)"
python3 -I "$REPO_DIR/tools/tests/scout_check.py" kit "$GAME_DIR" || FAILED=1
python3 -I "$REPO_DIR/tools/tests/scout_check.py" bows "$GAME_DIR" || FAILED=1

# --- Meeting, Pell, recruitment and dismissal (Task 3) ---------------------------
# Decompile the scripts and dialogues into $TMP/t3 (the game folder is only read).
T3="$TMP/t3"
mkdir -p "$T3"
SPAWN_SCRIPT=$(python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$OV/BG3300.ARE" 2>/dev/null)
[ "$SPAWN_SCRIPT" = BG3300 ] || fail "override/BG3300.ARE names script '$SPAWN_SCRIPT', want BG3300"
for f in "$SPAWN_SCRIPT.BCS" EM#EVELY.BCS EM#PELL.BCS EM#EVELY.DLG EM#EVELP.DLG EM#EVELJ.DLG EM#PELL.DLG; do
  if [ -f "$OV/$f" ]; then cp "$OV/$f" "$T3/$f"; else fail "override/$f is missing"; fi
done
(cd "$TMP" && ls t3 | sed 's|^|t3/|' | tr '\n' '\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out t3 >"$TMP/decompile3.log" 2>&1)
for b in EM#EVELY EM#PELL; do [ -s "$T3/$b.baf" ] || fail "could not decompile $b.BCS"; done
for b in EM#EVELY EM#EVELP EM#EVELJ EM#PELL; do [ -f "$T3/$b.d" ] || fail "could not decompile $b.DLG"; done
[ -f "$T3/$SPAWN_SCRIPT.baf" ] || fail "could not decompile $SPAWN_SCRIPT.BCS"
DW="$REPO_DIR/tools/tests/dlg_walk.py"

# Spawn block in BG3300's script: guard, chapter gate, both creatures, in one block.
/usr/bin/awk '
  /^IF/ { g = c = e = p = 0 }
  index($0, "Global(\"EM#Spawned\",\"GLOBAL\",0)") { g = 1 }
  index($0, "GlobalLT(\"CHAPTER\",\"GLOBAL\",8)") { c = 1 }
  index($0, "CreateCreature(\"EM#EVELY\"") { e = 1 }
  index($0, "CreateCreature(\"EM#PELL\"") { p = 1 }
  /^END/ { if (g && c && e && p) found = 1 }
  END { exit !found }' "$T3/$SPAWN_SCRIPT.baf" || fail "BG3300's script has no EM#Spawned block that creates EM#EVELY and EM#PELL (chapter below 8)"
grep -q 'SetGlobal("EM#Spawned","GLOBAL",1)' "$T3/$SPAWN_SCRIPT.baf" || fail "BG3300's spawn block does not set EM#Spawned"

# Never-joined Evelyn and Pell leave when BG1 is over (CHAPTER 8 on).
for b in EM#EVELY EM#PELL; do
  /usr/bin/awk '
    /^IF/ { c = d = 0 }
    index($0, "GlobalGT(\"CHAPTER\",\"GLOBAL\",7)") { c = 1 }
    index($0, "DestroySelf()") { d = 1 }
    /^END/ { if (c && d) found = 1 }
    END { exit !found }' "$T3/$b.baf" || fail "$b.BCS has no DestroySelf() block for CHAPTER above 7"
done
/usr/bin/awk '
  /^IF/ { n = t = d = 0 }
  index($0, "Global(\"EM#TalkTimerStarted\",\"GLOBAL\",0)") { t = 1 }
  index($0, "DestroySelf()") { d = 1 }
  /^END/ { if (t && d) found = 1 }
  END { exit !found }' "$T3/EM#EVELY.baf" || fail "EM#EVELY.BCS destroys Evelyn without 'never joined' (EM#TalkTimerStarted 0)"

# Pell: neutral commoner with his own name, script name and dialogue.
python3 -I "$REPO_DIR/tools/tests/cre.py" "$OV/EM#PELL.CRE" ea=128 script_name='EM#PELL' dialog='EM#PELL' \
  override_script='EM#PELL' default_script= || FAILED=1

# The meeting: three answers at the trader moment (helped = 1, watched or stayed out = 2),
# each of them reaches the join offer (JoinParty()); the party-full reply never joins.
python3 -I "$DW" "$T3" via EM#EVELY 'SetGlobal("EM#Pell","GLOBAL",' 'JoinParty()' 3 || FAILED=1
python3 -I "$DW" "$T3" via EM#EVELY 'SetGlobal("EM#Pell","GLOBAL",1)' 'JoinParty()' 1 || FAILED=1
python3 -I "$DW" "$T3" via EM#EVELY 'SetGlobal("EM#Pell","GLOBAL",2)' 'JoinParty()' 2 || FAILED=1
python3 -I "$DW" "$T3" condavoid EM#EVELY 'NumInPartyGT(5)' 'JoinParty()' 2 || FAILED=1
grep -q 'NumInPartyLT(6)' "$T3/EM#EVELY.d" || fail "EM#EVELY.d has no NumInPartyLT(6) condition on the join reply"
grep -q 'SetGlobal("EM#Met","GLOBAL",1)' "$T3/EM#EVELY.d" || fail "EM#EVELY.d never sets EM#Met"
grep -q 'GlobalLT("CHAPTER","GLOBAL",8)' "$T3/EM#EVELY.d" || fail "EM#EVELY.d has no chapter gate on the later offer"
python3 -I "$DW" "$T3" some EM#EVELY 'Global\("EM#Met","GLOBAL",1\)' 'JoinParty()' || FAILED=1
# The third answer to "would you happen to be one" declines and she stays.
grep -q 'EM#Met' "$T3/EM#EVELY.d" || fail "EM#EVELY.d has no EM#Met"
[ "$(grep -c 'JoinParty()' "$T3/EM#EVELY.d")" = 1 ] || fail "EM#EVELY.d should join her in exactly one place"
grep -q 'SetGlobal("EM#KickedOut","GLOBAL",0)' "$T3/EM#EVELY.d" || fail "EM#EVELY.d does not clear EM#KickedOut on joining"
# EM#EVELJ exists (Task 4 fills it).
[ -f "$T3/EM#EVELJ.d" ] || fail "EM#EVELJ.DLG is missing"

# Post dialogue: in every Candlekeep area (BG26xx) there is no "wait here"
# (a bare SetGlobal EM#KickedOut 1); "go back to Beregost" (MoveGlobal) is always offered.
CK_AREAS=$(cd "$OV" && ls BG26[0-9][0-9].ARE 2>/dev/null | sed 's/\.ARE$//' | tr '\n' ' ')
[ -n "$CK_AREAS" ] || fail "no BG26xx area in override/ to compare the Candlekeeping check with"
CK_TRIG=$(python3 -I - "$T3/EM#EVELP.d" <<'PY'
import re, sys
t = re.sub(r"\s+", "", open(sys.argv[1], encoding="latin-1").read())
m = re.search(r'IF(?:WEIGHT#-?\d+)?(?:/\*.*?\*/)?~(Global\("EM#KickedOut","GLOBAL",0\)OR\(\d+\)[^~]*)~THENBEGIN', t)
print(m.group(1) if m else "")
PY
)
[ -n "$CK_TRIG" ] || fail "EM#EVELP.d has no dismissed-in-Candlekeeping state (Global ... OR(n) AreaCheck...)"
for a in $CK_AREAS; do
  case "$CK_TRIG" in *"AreaCheck(\"$a\")"*) ;; *) fail "EM#EVELP.d: the Candlekeep check lacks $a" ;; esac
done
python3 -I "$DW" "$T3" replies EM#EVELP 'Global\("EM#KickedOut","GLOBAL",0\)OR\(\d+\)AreaCheck' '' 2 || FAILED=1
python3 -I "$DW" "$T3" avoid EM#EVELP 'Global\("EM#KickedOut","GLOBAL",0\)OR\(\d+\)AreaCheck' '=SetGlobal("EM#KickedOut","GLOBAL",1)' || FAILED=1
python3 -I "$DW" "$T3" replies EM#EVELP '^Global\("EM#KickedOut","GLOBAL",0\)$' '' 3 || FAILED=1
python3 -I "$DW" "$T3" some EM#EVELP 'Global\("EM#KickedOut","GLOBAL",0\)OR\(\d+\)AreaCheck' 'MoveGlobal("BG3300",Myself,[' || FAILED=1
python3 -I "$DW" "$T3" some EM#EVELP '^Global\("EM#KickedOut","GLOBAL",0\)$' 'MoveGlobal("BG3300",Myself,[' || FAILED=1
python3 -I "$DW" "$T3" some EM#EVELP '^Global\("EM#KickedOut","GLOBAL",0\)$' '=SetGlobal("EM#KickedOut","GLOBAL",1)' || FAILED=1
# Rejoin offer while waiting; with a full party she stays (the BG1 rejoin offer and the SoD reunion, v0.8.0).
python3 -I "$DW" "$T3" some EM#EVELP '^Global\("EM#KickedOut","GLOBAL",1\)$' 'JoinParty()' || FAILED=1
python3 -I "$DW" "$T3" condavoid EM#EVELP 'NumInPartyGT(5)' 'JoinParty()' 2 || FAILED=1

# --- No literal asterisks in player-visible text (BG:EE shows them as typed) -------
for t in "$REPO_DIR"/EM_Evelyn/tra/english/*.tra; do
  grep -v '^[[:space:]]*//' "$t" | grep -q '\*' && fail "$(basename "$t") has a literal * in a string"
done

# --- Talks 1-8, the flirt counter, leaving at the end of BG1 (Task 4) -----------
. "$REPO_DIR/tools/tests/chapter-gate.sh"
# With component 1 installed its blocks sit on top of her script (mature_check.py checks them);
# the checks below are about the component 0 talk blocks only, so those are left out of the copy
# (the world comment blocks, EM#W..., are checked in their own section; the quest blocks, EM#Q...,
# by story_check.py, the six talks C, EM#TalkC, by talks_check.py, the SoD march talk, EM#SoD..., in the
# SoD section).
EBAF="$T3/EM#EVELY.core.baf"
/usr/bin/awk '/^IF/ { blk = "" } { blk = blk $0 "\n" } /^END/ { if (index(blk, "EM#Mature") == 0 && index(blk, "EM#Scene") == 0 && index(blk, "EM#W") == 0 && index(blk, "EM#Q") == 0 && index(blk, "EM#TalkE") == 0 && index(blk, "EM#TalkI") == 0 && index(blk, "EM#TalkG") == 0 && index(blk, "EM#TalkC") == 0 && index(blk, "SetGlobal(\"EM#Story") == 0 && index(blk, "EM#SoD") == 0) printf "%s\n", blk }' "$T3/EM#EVELY.baf" > "$EBAF"
# (WeiDU decompiles StartDialogueNoSet as StartDialogNoSet, so the checks match StartDialog.)
# Every raise block (timer expired) and every start block carries the chapter
# gates and every condition that makes it safe to talk.
for blk in 'RealGlobalTimerExpired("EM#TalkTimer"' 'StartDialog'; do
  for need in 'InParty(Myself)' 'IsValidForPartyDialogue(Myself)' 'IsValidForPartyDialogue(Player1)' \
              '!StateCheck(Myself,STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' \
              'GlobalLT("CHAPTER","GLOBAL",8)' 'Global("SOD_fromimport","GLOBAL",0)'; do
    gate_blocks "$EBAF" "$blk" "EM#EVELY.baf blocks with $blk" "$need"
  done
done
# Review Focus 1: no start block fires while Elara's or Isolde's talk 9 is ready.
gate_blocks "$EBAF" 'StartDialog' "EM#EVELY.baf start blocks" '!Global("ED#ElaraTalk9","GLOBAL",1)'
gate_blocks "$EBAF" 'StartDialog' "EM#EVELY.baf start blocks" '!Global("IS#Talk9","GLOBAL",1)'
# ... but only while that partner can speak: a dead or departed partner with a pending
# talk 9 must not block Evelyn for the rest of Chapter 7 (OR(2) of the two lines).
for pair in 'OR(2)!Global("ED#ElaraTalk9","GLOBAL",1)!IsValidForPartyDialogue("ED#ELARA")' \
            'OR(2)!Global("IS#Talk9","GLOBAL",1)!IsValidForPartyDialogue("IS#ISOL")'; do
  r=$(/usr/bin/awk -v want="$pair" '
    function done_block() {
      if (inblk && index(blk, "StartDialog") > 0) { n++; sq = blk; gsub(/[ \t\n]/, "", sq); if (index(tolower(sq), tolower(want)) == 0) bad++ }
      inblk = 0; blk = ""
    }
    /^IF/ { done_block(); inblk = 1 }
    inblk { blk = blk $0 "\n" }
    /^END/ { done_block() }
    END { printf "%d %d\n", n, bad }' "$EBAF")
  [ "${r% *}" -gt 0 ] && [ "${r#* }" = 0 ] || fail "EM#EVELY.baf start blocks ($r blocks, bad): missing $pair"
done
# The start block names every ready value (1, 3, ... 27).
for v in 1 3 5 7 9 11 13 15 17 19 21 23 25 27; do
  gate_blocks "$EBAF" '!Global("EM#Talk9"' "EM#EVELY.baf start block for EM#Talk $v" "Global(\"EM#Talk\",\"GLOBAL\",$v)"
done
# The raise blocks of talks 6-10 need chapter 3+, 11-14 chapter 5+.
for w in 10 12 14 16 18; do
  gate_blocks "$EBAF" "Global(\"EM#Talk\",\"GLOBAL\",$w)" "EM#EVELY.baf raise of talk after EM#Talk $w" 'GlobalGT("CHAPTER","GLOBAL",2)'
done
for w in 20 22 24 26; do
  gate_blocks "$EBAF" "Global(\"EM#Talk\",\"GLOBAL\",$w)" "EM#EVELY.baf raise of talk after EM#Talk $w" 'GlobalGT("CHAPTER","GLOBAL",4)'
done
# First pass in the party starts the first timer and marks her as having joined.
/usr/bin/awk '
  /^IF/ { i = z = s = t = 0 }
  index($0, "InParty(Myself)") { i = 1 }
  index($0, "Global(\"EM#TalkTimerStarted\",\"GLOBAL\",0)") { z = 1 }
  index($0, "SetGlobal(\"EM#TalkTimerStarted\",\"GLOBAL\",1)") { s = 1 }
  index($0, "RealSetGlobalTimer(\"EM#TalkTimer\",\"GLOBAL\",") { t = 1 }
  /^END/ { if (i && z && s && t) found = 1 }
  END { exit !found }' "$EBAF" || fail "EM#EVELY.BCS has no first-join block (InParty, EM#TalkTimerStarted 0 -> 1, starts EM#TalkTimer)"
# Siege of Dragonspear (v0.8.0): she goes on with the party. The only DestroySelf() left in her script is
# the never-joined cleanup (EM#TalkTimerStarted 0), and nothing makes her leave the party.
/usr/bin/awk '
  /^IF/ { t = d = 0 }
  index($0, "Global(\"EM#TalkTimerStarted\",\"GLOBAL\",0)") { t = 1 }
  index($0, "DestroySelf()") { d = 1 }
  /^END/ { if (d && !t) bad++ }
  END { exit bad > 0 }' "$EBAF" || fail "EM#EVELY.BCS destroys an Evelyn who has joined (the SoD exit must be gone, v0.8.0)"
grep -q 'LeaveParty()' "$EBAF" && fail "EM#EVELY.BCS still makes her leave the party (the SoD exit must be gone, v0.8.0)"
# The fourteen talks: start states, gates, replies, flirt counter and friendship ending.
python3 -I "$REPO_DIR/tools/tests/talks_check.py" "$T3" || FAILED=1
# No hard-coded text in the talk dialogue.
if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/talks.d" 2>/dev/null; then
  fail "talks.d has text outside the .tra files"
fi

# --- Talk 9, Chapter 7 (Task 5) ------------------------------------------------
# Timer: starts only in Chapter 7 once talk 6 is done (EM#Talk >= 12); the
# raise block carries the safety conditions; the start block waits for Elara's
# and Isolde's talk 9 (unset globals of an absent mod read 0 and do not block).
for need in 'InParty(Myself)' 'GlobalLT("CHAPTER","GLOBAL",8)' 'Global("SOD_fromimport","GLOBAL",0)' \
            'Global("CHAPTER","GLOBAL",7)' 'GlobalGT("EM#Talk","GLOBAL",11)' 'Global("EM#Talk9","GLOBAL",0)'; do
  gate_blocks "$EBAF" 'RealSetGlobalTimer("EM#Talk9Timer"' "EM#EVELY.baf talk 9 timer start" "$need"
  gate_blocks "$EBAF" 'RealGlobalTimerExpired("EM#Talk9Timer"' "EM#EVELY.baf talk 9 raise" "$need"
done
gate_blocks "$EBAF" 'RealSetGlobalTimer("EM#Talk9Timer"' "EM#EVELY.baf talk 9 timer start" 'Global("EM#Talk9TimerStarted","GLOBAL",0)'
gate_blocks "$EBAF" 'RealSetGlobalTimer("EM#Talk9Timer"' "EM#EVELY.baf talk 9 timer start" 'SetGlobal("EM#Talk9TimerStarted","GLOBAL",1)'
gate_blocks "$EBAF" 'RealGlobalTimerExpired("EM#Talk9Timer"' "EM#EVELY.baf talk 9 raise" 'Global("EM#Talk9TimerStarted","GLOBAL",1)'
gate_blocks "$EBAF" 'RealGlobalTimerExpired("EM#Talk9Timer"' "EM#EVELY.baf talk 9 raise" 'SetGlobal("EM#Talk9","GLOBAL",1)'
for need in 'IsValidForPartyDialogue(Myself)' 'IsValidForPartyDialogue(Player1)' '!StateCheck(Myself,STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])'; do
  gate_blocks "$EBAF" 'RealGlobalTimerExpired("EM#Talk9Timer"' "EM#EVELY.baf talk 9 raise" "$need"
done
# Her own start block: a StartDialog block with a positive Global("EM#Talk9",1)
# (the ordinary start block has !Global("EM#Talk9",1)) that also waits for the others.
/usr/bin/awk '
  /^IF/ { s = i = e = p = c = k = sl = ch = so = en = 0 }
  index($0, "InParty(Myself)") { i = 1 }
  /^[ \t]*Global\("EM#Talk9","GLOBAL",1\)/ { s = 1 }
  index($0, "!IsValidForPartyDialogue(\"ED#ELARA\")") { e = 1 }
  index($0, "!IsValidForPartyDialogue(\"IS#ISOL\")") { p = 1 }
  index($0, "StartDialog") { k = 1 }
  index($0, "IsValidForPartyDialogue(Myself)") { sl = 1 }
  index($0, "CombatCounter(0)") { c = 1 }
  index($0, "GlobalLT(\"CHAPTER\",\"GLOBAL\",8)") { ch = 1 }
  index($0, "Global(\"SOD_fromimport\",\"GLOBAL\",0)") { so = 1 }
  index($0, "!See([ENEMY])") { en = 1 }
  /^END/ { if (i && s && e && p && k && sl && c && ch && so && en) found = 1 }
  END { exit !found }' "$EBAF" || fail "EM#EVELY.BCS has no talk 9 start block (EM#Talk9 1, not while ED#ElaraTalk9 or IS#Talk9 is 1)"
# The never-joined cleanup is still the first block (the SoD exit is gone from v0.8.0).
/usr/bin/awk '/^IF/ { n++; blk = "" } { blk = blk $0 "\n" } /^END/ { if (n == 1) { exit !(index(blk, "Global(\"EM#TalkTimerStarted\",\"GLOBAL\",0)") && index(blk, "DestroySelf()")) } }' "$EBAF" \
  || fail "EM#EVELY.BCS: the never-joined cleanup is not the first block"
# Dialogue: one start state, three endings (talks_check.py above). Text only in .tra.
if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/talk9.d" 2>/dev/null; then
  fail "talk9.d has text outside the .tra files"
fi
[ -f "$REPO_DIR/EM_Evelyn/bg1/dlg/talk9.d" ] || fail "EM_Evelyn/bg1/dlg/talk9.d is missing"
# The three endings and EM#Talk9 -> 2 are checked structurally by talks_check.py above.

# --- World comments (v0.2.0 Task 1) ----------------------------------------------
# Every world block (those naming an EM#W... global, except the one that starts the
# gap) carries InParty(Myself), CombatCounter(0), both BG1 gates and, when it sets its
# own once-global EM#W<Name> to 1, the test Global("EM#W<Name>","GLOBAL",0). The story scene
# blocks that read EM#WDBaldur / EM#WDCandle are left out (party_story_check.py). There are
# about 30 one-liners (DisplayStringHead) and 5 small dialogue raise blocks.
r=$(/usr/bin/awk '
  function done_block(   m, name) {
    if (inblk && index(blk, "\"EM#W") > 0 && index(blk, "EM#WTimerStarted") == 0 && index(blk, "SetGlobal(\"EM#Story") == 0) {
      n++
      if (index(blk, "InParty(Myself)") == 0 || index(blk, "CombatCounter(0)") == 0 || index(blk, "GlobalLT(\"CHAPTER\",\"GLOBAL\",8)") == 0 || index(blk, "Global(\"SOD_fromimport\",\"GLOBAL\",0)") == 0) bad++
      if (index(blk, "DisplayStringHead") > 0) lines++
      if (match(blk, /SetGlobal\("EM#W[A-Za-z0-9]+","GLOBAL",1\)/)) {
        name = substr(blk, RSTART + 11, RLENGTH - 11); sub(/".*/, "", name)
        if (index(blk, "Global(\"" name "\",\"GLOBAL\",0)") == 0) once++
      }
    }
    inblk = 0; blk = ""
  }
  /^IF/ { done_block(); inblk = 1 }
  inblk { blk = blk $0 "\n" }
  /^END/ { done_block() }
  END { printf "%d %d %d %d\n", n, bad, lines, once }' "$T3/EM#EVELY.baf")
set -- $r
[ "$1" -ge 39 ] || fail "EM#EVELY.baf has only $1 world blocks (want 30 one-liners and 9 raise blocks)"
[ "$2" = 0 ] || fail "$2 world blocks lack InParty(Myself), CombatCounter(0) or a BG1 gate"
[ "$3" -ge 28 ] || fail "EM#EVELY.baf has only $3 world one-liners (DisplayStringHead), want about 30"
[ "$4" = 0 ] || fail "$4 world blocks set their EM#W global without testing it for 0 first"
# The five small dialogues start from one block, and every state of world.d is in EM#EVELJ.
/usr/bin/awk '
  /^IF/ { b = ""; w = 0 }
  { b = b $0 "\n" }
  /^END/ { if (index(b, "StartDialog") && index(b, "\n    Global(\"EM#WDNashkel\",\"GLOBAL\",1)") && index(b, "\n    Global(\"EM#WDDurlag\",\"GLOBAL\",1)") && index(b, "IsValidForPartyDialogue(Player1)")) found = 1 }
  END { exit !found }' "$T3/EM#EVELY.baf" || fail "EM#EVELY.baf has no world dialogue start block (StartDialog, EM#WD... 1, safe to talk)"
for g in WDNashkel WDCloakwood WDBaldur WDCandle WDDurlag WDCatacomb WDMaze WDUlgoth WDIsle; do
  grep -q "SetGlobal(\"EM#$g\",\"GLOBAL\",2)" "$T3/EM#EVELJ.d" || fail "EM#EVELJ.d never sets EM#$g to 2"
done
# The four late-place dialogues (catacombs BG2619, the maze BG0123, Ulgoth's Beard BG1000,
# Balduran's Isle BG2000) each have their own raise and start block, both naming the area; the
# dialogue state names it too, so the window opens nowhere else.
for pair in WDCatacomb:2619 WDMaze:0123 WDUlgoth:1000 WDIsle:2000; do
  g=${pair%%:*}; a=${pair##*:}
  /usr/bin/awk -v g="$g" -v a="$a" '
    /^IF/ { b = "" }
    { b = b $0 "\n" }
    /^END/ { if (index(b, "AreaCheck(\"BG" a "\")") && index(b, "Global(\"EM#" g "\",\"GLOBAL\",1)") && index(b, "StartDialog")) s = 1
             if (index(b, "AreaCheck(\"BG" a "\")") && index(b, "SetGlobal(\"EM#" g "\",\"GLOBAL\",1)")) r = 1 }
    END { exit !(s && r) }' "$T3/EM#EVELY.baf" || fail "EM#EVELY.baf lacks the raise or start block of $g in BG$a"
  grep -q "AreaCheck(\"BG$a\")" "$T3/EM#EVELJ.d" || fail "EM#EVELJ.d: the $g dialogue does not repeat AreaCheck BG$a"
done
if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/world.d" 2>/dev/null; then
  fail "world.d has text outside the .tra files"
fi

# --- Scout dialogue (v0.6.0) ---------------------------------------------------
# bg1/baf/scout.baf is added below world.baf; its blocks are world blocks too (they name
# EM#W... globals), so the checks above cover their gates. Here: the counts of each kind.
grep -q '~EM_Evelyn/tra/english/bg1_scout_talk.tra~' "$REPO_DIR/EM_Evelyn/EM_Evelyn.tp2" ||
  fail "the LANGUAGE block does not list bg1_scout_talk.tra"
for f in scout_world scout_banters; do
  if [ -f "$REPO_DIR/EM_Evelyn/bg1/dlg/$f.d" ] && grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/$f.d"; then
    fail "$f.d has text outside the .tra files"
  fi
done
r=$(/usr/bin/awk '
  function done_block() {
    if (inblk && index(blk, "DisplayStringHead") > 0 && match(blk, /Global\("EM#WX[A-Za-z]+","GLOBAL",0\)/)) places++
    inblk = 0; blk = ""
  }
  /^IF/ { done_block(); inblk = 1 }
  inblk { blk = blk $0 "\n" }
  /^END/ { done_block() }
  END { printf "%d\n", places }' "$T3/EM#EVELY.baf")
[ "$r" -ge 14 ] || fail "EM#EVELY.baf has only $r Scout place lines (EM#WX...), want 14"
# Creature warnings (EM#WZ<Type>): seen enemy of a type, before any fight, own timer.
# Camp remarks (EM#WCamp 0-7): later outdoor rests, after the first-rest line.
r=$(/usr/bin/awk '
  function done_block(   k) {
    if (inblk && index(blk, "DisplayStringHead") > 0 && match(blk, /Global\("EM#WZ[A-Za-z]+","GLOBAL",0\)/)) {
      warn++
      if (index(blk, "See([ENEMY.0.") == 0 || index(blk, "CombatCounter(0)") == 0 || index(blk, "RealGlobalTimerExpired(\"EM#WZTimer\"") == 0) wbad++
    }
    if (inblk && index(blk, "DisplayStringHead") > 0 && match(blk, /Global\("EM#WCamp","GLOBAL",[0-7]\)/)) {
      k = substr(blk, RSTART + 27, 1); seen[k] = 1
      if (index(blk, "PartyRested()") == 0 || index(blk, "AreaType(OUTDOOR)") == 0 || index(blk, "Global(\"EM#WRestOut\",\"GLOBAL\",1)") == 0 || index(blk, "RealGlobalTimerExpired(\"EM#WCampTimer\"") == 0) cbad++
    }
    if (inblk && index(blk, "SetGlobal(\"EM#WTimerStarted2\",\"GLOBAL\",1)") > 0 && index(blk, "\"EM#WZTimer\"") > 0 && index(blk, "\"EM#WCampTimer\"") > 0) start = 1
    inblk = 0; blk = ""
  }
  /^IF/ { done_block(); inblk = 1 }
  inblk { blk = blk $0 "\n" }
  /^END/ { done_block() }
  END { for (k in seen) camp++; printf "%d %d %d %d %d\n", warn, wbad, camp, cbad, start }' "$T3/EM#EVELY.baf")
set -- $r
[ "$1" = 12 ] || fail "EM#EVELY.baf has $1 creature warnings (EM#WZ...), want 12"
[ "$2" = 0 ] || fail "$2 creature warnings lack See([ENEMY.0.<race>]), CombatCounter(0) or the EM#WZTimer test"
[ "$3" = 8 ] || fail "EM#EVELY.baf has $3 camp remarks (EM#WCamp 0-7), want 8"
[ "$4" = 0 ] || fail "$4 camp remarks lack PartyRested(), AreaType(OUTDOOR), EM#WRestOut 1 or the EM#WCampTimer test"
[ "$5" = 1 ] || fail "EM#EVELY.baf has no block that starts EM#WZTimer and EM#WCampTimer (EM#WTimerStarted2)"
# Four small Scout dialogues. Each has its own start block that repeats the dialogue's
# place (or night outdoors), a reset block that puts a ready dialogue back to 0 once the
# party has left that place, and a start state in EM#EVELJ guarded by the same place, so a
# dialogue never plays far from where it belongs (v0.6.0 review).
for gm in "WDCamp TimeOfDay(NIGHT)" "WDRoute AreaCheck(\"BG2400\")" "WDCarnival AreaCheck(\"BG4900\")" "WDAmbush AreaCheck(\"BG3800\")"; do
  g=${gm%% *}; m=${gm#* }
  /usr/bin/awk -v g="$g" -v m="$m" '
    /^IF/ { b = "" }
    { b = b $0 "\n" }
    /^END/ {
      want = "Global(\"EM#" g "\",\"GLOBAL\",1)"
      if (index(b, "StartDialog") && index(b, want) && index(b, m) && index(b, "IsValidForPartyDialogue(Player1)") && !index(b, "OR(4)")) start = 1
      if (index(b, want) && index(b, "SetGlobal(\"EM#" g "\",\"GLOBAL\",0)")) reset = 1
    }
    END { exit !(start && reset) }' "$T3/EM#EVELY.baf" || fail "EM#EVELY.baf lacks the start block with its place, or the reset block, for EM#$g"
  /usr/bin/awk -v g="$g" -v m="$m" '
    /^IF / { t = ""; intrig = 1 }
    intrig { t = t $0 "\n" }
    /THEN BEGIN/ { if (intrig && index(t, "Global(\"EM#" g "\",\"GLOBAL\",1)") && index(t, m)) ok = 1; intrig = 0 }
    END { exit !ok }' "$T3/EM#EVELJ.d" || fail "EM#EVELJ.d has no EM#$g start state guarded by its place ($m)"
done
# Every Scout place line, camp remark and small-dialogue raise carries the whole of em_w_safe
# (here: no enemy in sight and the player free to talk, beside the gates checked above).
r=$(/usr/bin/awk '
  function done_block() {
    if (inblk && (match(blk, /Global\("EM#WX[A-Za-z]+","GLOBAL",0\)/) || index(blk, "Global(\"EM#WCamp\",\"GLOBAL\",") || match(blk, /SetGlobal\("EM#WD(Camp|Route|Carnival|Ambush)","GLOBAL",1\)/))) {
      n++
      if (index(blk, "!See([ENEMY])") == 0 || index(blk, "IsValidForPartyDialogue(Player1)") == 0) bad++
    }
    inblk = 0; blk = ""
  }
  /^IF/ { done_block(); inblk = 1 }
  inblk { blk = blk $0 "\n" }
  /^END/ { done_block() }
  END { printf "%d %d\n", n, bad }' "$T3/EM#EVELY.baf")
set -- $r
[ "$1" -ge 26 ] || fail "only $1 Scout place, camp and raise blocks found (want 14 + 8 + 4)"
[ "$2" = 0 ] || fail "$2 Scout place, camp or raise blocks lack !See([ENEMY]) or IsValidForPartyDialogue(Player1)"
# The ambush dialogue waits while her quest leads to the raiders' cave on the same road
# (EM#Q 6 and 7); the camp dialogue never raises in a town-like outdoor area.
/usr/bin/awk '
  /^IF/ { b = "" }
  { b = b $0 "\n" }
  /^END/ {
    if (index(b, "SetGlobal(\"EM#WDAmbush\",\"GLOBAL\",1)") && index(b, "GlobalLT(\"EM#Q\",\"GLOBAL\",6)") && index(b, "GlobalGT(\"EM#Q\",\"GLOBAL\",7)")) amb = 1
    if (index(b, "SetGlobal(\"EM#WDCamp\",\"GLOBAL\",1)") && index(b, "!AreaCheck(\"BG4900\")") && index(b, "!AreaCheck(\"BG2300\")")) camp = 1
  }
  END { exit !(amb && camp) }' "$T3/EM#EVELY.baf" || fail "the ambush raise lacks the EM#Q gate, or the camp raise does not leave out BG4900 and BG2300"
for g in WDCamp WDRoute WDCarnival WDAmbush; do
  grep -q "SetGlobal(\"EM#$g\",\"GLOBAL\",2)" "$T3/EM#EVELJ.d" || fail "EM#EVELJ.d never sets EM#$g to 2"
  grep -q "SetGlobal(\"EM#$g\",\"GLOBAL\",1)" "$T3/EM#EVELY.baf" || fail "EM#EVELY.baf never raises EM#$g"
done

# --- Banters with Elara and Isolde (Task 6) -------------------------------------
# EM#EVELB is her banter file. The pieces that need Elara's or Isolde's banter
# file (ED#ELARB, IS#ISOLB) exist only if that file is in the game: on bare EET
# nothing references either file and no ED#/IS# resource mentions EM#.
T6="$TMP/t6"
mkdir -p "$T6"
PARTNERS=""
[ -f "$OV/ED#ELARB.DLG" ] && PARTNERS="$PARTNERS elara"
[ -f "$OV/IS#ISOLB.DLG" ] && PARTNERS="$PARTNERS isolde"
for f in EM#EVELB ED#ELARB IS#ISOLB; do
  [ -f "$OV/$f.DLG" ] && cp "$OV/$f.DLG" "$T6/$f.DLG"
done
# Vanilla BG1 companions' banter files (banters with them, bg1/dlg/vanilla_banters.d).
for f in BIMOEN BJAHEI BKHALI BMINSC_ BKIVAN BCORAN BVICON BEDWIN_ BDYNAH BBRANW BAJANT BSAFAN BGARRI BXZAR BMONTA BKAGAI BTIAX BFALDO BSHART BALORA BELDOT; do
  [ -f "$OV/$f.DLG" ] && cp "$OV/$f.DLG" "$T6/$f.DLG"
done
# SoD companions' join files (banters with them, bg1/dlg/sod_banters.d, v0.8.0).
for f in JAHEIRAJ MINSCJ DORNJ NEERAJ BDCORWIJ BDGLINTJ BDVOGHIJ BDMKHIIJ; do
  [ -f "$OV/$f.DLG" ] && cp "$OV/$f.DLG" "$T6/$f.DLG"
done
if [ -f "$T6/EM#EVELB.DLG" ]; then
  (cd "$TMP" && ls t6 | sed 's|^|t6/|' | tr '\n' '\0' |
    xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out t6 >"$TMP/decompile6.log" 2>&1)
  [ -f "$T6/EM#EVELB.d" ] || fail "could not decompile EM#EVELB.DLG"
  # shellcheck disable=SC2086
  python3 -I "$REPO_DIR/tools/tests/banter_states.py" "$T6" $PARTNERS || FAILED=1
else
  fail "override/EM#EVELB.DLG is missing"
fi
if [ -z "$PARTNERS" ]; then
  # Review Focus 3: bare EET. No other mod's file mentions EM#, and nothing of hers names theirs.
  for f in "$OV"/ED#* "$OV"/IS#*; do
    [ -f "$f" ] || continue
    grep -q 'EM#' "$f" && fail "$(basename "$f") mentions EM# (Elara and Isolde are not installed)"
  done
  for f in EM#EVELB EM#EVELJ EM#EVELY; do
    for t in ED#ELARB IS#ISOLB; do
      grep -qa "$t" "$OV/$f.DLG" 2>/dev/null && fail "$f.DLG mentions $t on bare EET"
    done
  done
fi
# She never writes Elara's or Isolde's globals (not in the sources, not in the decompiled banters).
if grep -rnE '(SetGlobal|IncrementGlobal|SetGlobalTimer|RealSetGlobalTimer)\("(ED|IS)#' "$REPO_DIR/EM_Evelyn" --include='*.d' --include='*.baf' --include='*.tpa' --include='*.tp2'; then
  fail "EM_Evelyn writes a global of Elara's or Isolde's mod"
fi
# Banter text only in .tra files; the compile steps are guarded by the existence of the partner's file.
for f in elara isolde trio elara_group isolde_group trio_group trio_c vanilla_banters mature_tease mature_trio; do
  if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/$f.d" 2>/dev/null; then
    fail "$f.d has text outside the .tra files"
  fi
done
if [ -f "$REPO_DIR/EM_Evelyn/lib/banters.tpa" ]; then
  grep -q 'FILE_EXISTS_IN_GAME ~ED#ELARB.DLG~' "$REPO_DIR/EM_Evelyn/lib/banters.tpa" || fail "banters.tpa does not guard elara.d with ED#ELARB.DLG"
  grep -q 'FILE_EXISTS_IN_GAME ~IS#ISOLB.DLG~' "$REPO_DIR/EM_Evelyn/lib/banters.tpa" || fail "banters.tpa does not guard isolde.d with IS#ISOLB.DLG"
else
  fail "EM_Evelyn/lib/banters.tpa is missing"
fi

# --- Optional 18+ component 1 (Task 6) -------------------------------------------
# The text (bg1_mature.tra) and the source doc are local only. Structure is checked
# here; with EM_MATURE=1 the component is installed and its blocks and states are
# checked, otherwise they must be absent.
RA="$REPO_DIR/EM_Evelyn/tra/english/bg1_mature.tra"
for f in EM_Evelyn/tra/english/bg1_mature.tra docs/dialogues_mature.md; do
  git -C "$REPO_DIR" check-ignore -q "$f" || fail "$f is not in .gitignore"
  [ -z "$(git -C "$REPO_DIR" ls-files -- "$f")" ] || fail "$f is tracked by git"
done
git -C "$REPO_DIR" ls-files | grep -qi 'mature\.tra' && fail "git tracks a mature .tra file"
# The LANGUAGE block (all components) must not list it: component 0 has to install without it.
grep -E '^[[:space:]]+~EM_Evelyn/tra/english/bg1_mature.tra~[[:space:]]*$' "$REPO_DIR/EM_Evelyn/EM_Evelyn.tp2" >/dev/null &&
  fail "the LANGUAGE block lists bg1_mature.tra (component 0 would need it)"
[ -f "$REPO_DIR/EM_Evelyn/bg1/dlg/mature.d" ] || fail "EM_Evelyn/bg1/dlg/mature.d is missing"
[ -f "$REPO_DIR/EM_Evelyn/bg1/baf/mature.baf" ] || fail "EM_Evelyn/bg1/baf/mature.baf is missing"
[ -f "$REPO_DIR/EM_Evelyn/lib/mature.tpa" ] || fail "EM_Evelyn/lib/mature.tpa is missing"
if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/mature.d" 2>/dev/null; then
  fail "mature.d has text outside the .tra files"
fi
# No text of the 18+ strings in any tracked file (words and phrases are read from the ignored tra).
python3 -I "$REPO_DIR/tools/tests/mature_leak.py" "$REPO_DIR" || FAILED=1
# Component 1 refuses without the tra file: WeiDU runs from a scratch folder that has the mod
# without it; the refusal text is the one in setup.tra (@5). Nothing is installed.
RT="$TMP/refuse"
mkdir -p "$RT/EM_Evelyn"
cp -R "$REPO_DIR/EM_Evelyn/." "$RT/EM_Evelyn/"
rm -f "$RT/EM_Evelyn/tra/english/bg1_mature.tra"
cp "$WEIDU" "$RT/setup-EM_Evelyn"
mkdir -p "$RT/override"
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$RT/$x"; done
REFUSAL=$(sed -n 's/^@5 *= *~\(.*\)~.*/\1/p' "$REPO_DIR/EM_Evelyn/tra/english/setup.tra")
[ -n "$REFUSAL" ] || fail "setup.tra has no @5 (refusal text for component 1)"
(cd "$RT" && ./setup-EM_Evelyn --language 0 --use-lang en_US --no-exit-pause --noautoupdate \
  --skip-at-view --log "$RT/refuse.debug" --force-install-list 1 </dev/null >"$RT/out.txt" 2>&1)
grep -qF "$REFUSAL" "$RT/out.txt" "$RT/refuse.debug" 2>/dev/null || fail "component 1 does not refuse with the @5 text without bg1_mature.tra (see $RT/out.txt)"
grep -qi '^~EM_EVELYN/EM_EVELYN.TP2~ #0 #1 ' "$LOG" && [ ! -f "$RA" ] && fail "component 1 is in WeiDU.log without bg1_mature.tra"
if grep -qi '^~EM_EVELYN/EM_EVELYN.TP2~ #0 #1 ' "$LOG"; then
  MODE=present
else
  MODE=absent
fi
python3 -I "$REPO_DIR/tools/tests/mature_check.py" "$T3" "$MODE" "$T6" || FAILED=1

# --- Interjections into BG1 dialogues (Task 7) -----------------------------------
# Thirty-four I_C_T2 lines from EM#EVELJ. Each patched dialogue is decompiled from the
# installed override (under a ZZ name, since WeiDU prefers a same-named BG2 resource
# in the game's BIFs, then renamed back) and checked by interjections_check.py:
# one Evelyn transition per target state, her gates, and every original transition
# (and every Elara or Isolde chain on the same state) still reached.
T7="$TMP/t7"
mkdir -p "$T7/in"
for n in TARNES BRAGE BASSIL NEB PRISM MULAHE TRANZI TAZOK DAVAEO KOVERA BELT SAREVO FALDOR DRUIDC FIREBE CHARLE MENDA1 DRIENN ALBERT OGRMA3 RIELTA RAMAZI BRIELB FLAM5 SHOAL ELMINS KARLAT ALATOS MELICA LANDRI; do
  r=$n; [ -f "$OV/${n}_.DLG" ] && r=${n}_
  if [ -f "$OV/$r.DLG" ]; then
    cp "$OV/$r.DLG" "$T7/in/ZZ$r.DLG"
  else
    fail "override/$r.DLG is missing (Evelyn patches it)"
  fi
done
for f in EM#EVELJ ED#E2J IS#I2J; do
  [ -f "$OV/$f.DLG" ] && cp "$OV/$f.DLG" "$T7/in/$f.DLG"
done
(cd "$TMP" && ls t7/in | sed 's|^|t7/in/|' | tr '\n' '\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out t7 >"$TMP/decompile7.log" 2>&1)
for f in "$T7"/ZZ*.d; do
  [ -f "$f" ] || continue
  b=$(basename "$f" .d); b=${b#ZZ}
  sed "s/~ZZ$b~/~$b~/" "$f" > "$T7/$b.d"
  rm "$f"
done
for f in EM#EVELJ ED#E2J IS#I2J; do
  [ -f "$T7/$f.d" ] || [ ! -f "$OV/$f.DLG" ] || fail "could not decompile $f.DLG"
done
python3 -I "$REPO_DIR/tools/tests/interjections_check.py" "$T7" || FAILED=1
# Every interjection is an I_C_T2 from EM#EVELJ with the chapter gate (chapter-gate.sh style).
IJD="$REPO_DIR/EM_Evelyn/bg1/dlg/interjections.d"
if [ -f "$IJD" ]; then
  [ "$(grep -c '^I_C_T2 ' "$IJD")" = 36 ] || fail "interjections.d does not hold exactly 36 I_C_T2 blocks"
  [ "$(grep -c '== ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @' "$IJD")" = 36 ] \
    || fail "interjections.d: not every line carries InParty, IsValidForPartyDialogue and the chapter gates"
  if grep -E 'SAY[[:space:]]+~|THEN[[:space:]]+~' "$IJD" 2>/dev/null; then
    fail "interjections.d has text outside the .tra files"
  fi
else
  fail "EM_Evelyn/bg1/dlg/interjections.d is missing"
fi
for r in $(seq 1000 1027); do
  grep -q "^@$r = " "$REPO_DIR/EM_Evelyn/tra/english/bg1_interjections.tra" 2>/dev/null || fail "bg1_interjections.tra has no @$r"
done

# --- Story quest "Tracks the Wrong Way" (v0.3.0) ---------------------------------
# Task 3: step 1 in Beregost. Joram's script and dialogue are decompiled into $T3 next to
# Evelyn's and Pell's (story_check.py check_step1 reads them), then the walks.
for f in EM#JORAM.BCS EM#JORAM.DLG; do
  if [ -f "$OV/$f" ]; then cp "$OV/$f" "$T3/$f"; else fail "override/$f is missing"; fi
done
(cd "$TMP" && printf 't3/EM#JORAM.BCS\0t3/EM#JORAM.DLG\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out t3 >"$TMP/decompile3j.log" 2>&1)
[ -s "$T3/EM#JORAM.baf" ] || fail "could not decompile EM#JORAM.BCS"
[ -f "$T3/EM#JORAM.d" ] || fail "could not decompile EM#JORAM.DLG"
# Task 5: step 3 in Larswood. Grath's and the farmer's dialogues and Grath's script are decompiled into $T3
# too, with Elara's and Isolde's interjection dialogues when their mods are installed (check_step3 reads them).
for f in EM#GRATH.DLG EM#TESSA.DLG EM#GFOE.BCS; do
  if [ -f "$OV/$f" ]; then cp "$OV/$f" "$T3/$f"; else fail "override/$f is missing"; fi
done
# Elara's and Isolde's lines are I_C_T lines "== ED#ELARJ" and "== IS#ISOLJ"; on EET those names are the BG1 stubs
# and WeiDU files the lines in ED#E2J and IS#I2J, which are decompiled here.
for f in ED#E2J IS#I2J; do
  [ -f "$OV/$f.DLG" ] && cp "$OV/$f.DLG" "$T3/$f.DLG"
done
(cd "$TMP" && printf 't3/EM#GRATH.DLG\0t3/EM#TESSA.DLG\0t3/EM#GFOE.BCS\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out t3 >"$TMP/decompile3g.log" 2>&1)
for f in ED#E2J IS#I2J; do
  [ -f "$T3/$f.DLG" ] && (cd "$TMP" && printf "t3/$f.DLG\0" |
    xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out t3 >"$TMP/decompile3$f.log" 2>&1)
done
[ -f "$T3/EM#GRATH.d" ] || fail "could not decompile EM#GRATH.DLG"
[ -f "$T3/EM#TESSA.d" ] || fail "could not decompile EM#TESSA.DLG"
[ -s "$T3/EM#GFOE.baf" ] || fail "could not decompile EM#GFOE.BCS"
# Task 7: step 6, the close in Beregost. The Flaming Fist guard's dialogue and script and the farmer's script are
# decompiled into $T3 too (check_close reads them with Grath's, Pell's and Evelyn's).
for f in EM#QFIST.DLG EM#QFIST.BCS EM#TESSA.BCS; do
  if [ -f "$OV/$f" ]; then cp "$OV/$f" "$T3/$f"; else fail "override/$f is missing"; fi
done
(cd "$TMP" && printf 't3/EM#QFIST.DLG\0t3/EM#QFIST.BCS\0t3/EM#TESSA.BCS\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out t3 >"$TMP/decompile3f.log" 2>&1)
[ -f "$T3/EM#QFIST.d" ] || fail "could not decompile EM#QFIST.DLG"
[ -s "$T3/EM#QFIST.baf" ] || fail "could not decompile EM#QFIST.BCS"
[ -s "$T3/EM#TESSA.baf" ] || fail "could not decompile EM#TESSA.BCS"
# Task 1: quest creatures, items and points (tools/tests/story_check.py).
python3 -I "$REPO_DIR/tools/tests/story_check.py" "$OV" "$GAME_DIR/lang/en_US/dialog.tlk" "$REPO_DIR/EM_Evelyn" "$T3" "$MODE" || FAILED=1
# Tasks 2 and 3: the EM#QTalk driver in her script, the three quest start states in EM#EVELJ, component 1
# waiting for them (check_driver), and step 1 (check_step1); $T3 and $MODE are set above.
# Task 3 walks:
python3 -I "$DW" "$T3" replies EM#JORAM 'Global\("EM#Q","GLOBAL",1\)' '' 2 || FAILED=1
python3 -I "$DW" "$T3" some EM#JORAM 'Global\("EM#Q","GLOBAL",1\)' 'SetGlobal("EM#Q","GLOBAL",2)' || FAILED=1
python3 -I "$DW" "$T3" via EM#JORAM 'SetGlobal("EM#Q","GLOBAL",2)' 'AddJournalEntry' 3 || FAILED=1
python3 -I "$DW" "$T3" via EM#JORAM 'SetGlobal("EM#Q","GLOBAL",1)' 'SetGlobal("EM#QDecl","GLOBAL",1)' 2 || FAILED=1

# Task 7: no creation block and no EM#QTalk block of any quest script lacks the BG1 chapter gates (the end of BG1
# is the one block that erases the journal after the chapter; it creates nothing and starts no talk).
for f in EM#EVELY EM#JORAM EM#GFOE EM#PELL EM#TESSA EM#QFIST; do
  gate_quest_blocks "$T3/$f.baf" "$f.baf quest blocks"
done

# --- Talks about the group (BG1 group dialogue, Task 9) --------------------------
# The raise and start blocks of EM#TalkE/I/G are left out of the core copy above (they follow their own
# rules), and checked here with the three dialogue states.
python3 -I "$REPO_DIR/tools/tests/group_check.py" "$T3" || FAILED=1
if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/talks_group.d" 2>/dev/null; then
  fail "talks_group.d has text outside the .tra files"
fi
# Talks C (bg1/dlg/talks_c.d): the dialogue and the script blocks are checked by talks_check.py above.
if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/talks_c.d" 2>/dev/null; then
  fail "talks_c.d has text outside the .tra files"
fi

# --- Flirt teasing (BG1 group dialogue, Task 11) -----------------------------------
# EM#Tease1-3 openings in the banter files decompiled into $T6 above ($PARTNERS names the installed partners).
# shellcheck disable=SC2086
python3 -I "$REPO_DIR/tools/tests/group_check.py" --tease "$T6" $PARTNERS || FAILED=1
for f in tease_elara tease_isolde tease_trio; do
  if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/$f.d" 2>/dev/null; then
    fail "$f.d has text outside the .tra files"
  fi
done

# --- Story scenes with the party (BG1 group dialogue, Task 12) ----------------------
# EM#Story1-8 in her script and EM#EVELJ (party_story_check.py); the scenes exist only with Elara or Isolde
# installed (their join files), none on bare EET.
STORY_PARTNERS=""
[ -f "$OV/ED#ELARJ.DLG" ] && STORY_PARTNERS="$STORY_PARTNERS elara"
[ -f "$OV/IS#ISOLJ.DLG" ] && STORY_PARTNERS="$STORY_PARTNERS isolde"
# shellcheck disable=SC2086
python3 -I "$REPO_DIR/tools/tests/party_story_check.py" "$T3" BG $STORY_PARTNERS || FAILED=1
if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/party_story.d" 2>/dev/null; then
  fail "party_story.d has text outside the .tra files"
fi

# --- Hidden Scout kit: class tables, abilities (scout_check.py tables, clab, spells) --
python3 -I "$REPO_DIR/tools/tests/scout_check.py" tables "$GAME_DIR" || FAILED=1
python3 -I "$REPO_DIR/tools/tests/scout_check.py" clab "$GAME_DIR" || FAILED=1
python3 -I "$REPO_DIR/tools/tests/scout_check.py" spells "$GAME_DIR" || FAILED=1
# Text: Evelyn is a Scout, not a ranger (reads the .tra files, not the game).
python3 -I "$REPO_DIR/tools/tests/scout_check.py" text "$REPO_DIR" || FAILED=1

# --- Siege of Dragonspear, wave 1 (v0.8.0): tables, rejoin points, dismissal, the end of SoD ---------------
python3 -I - "$OV" <<'PY' || FAILED=1
import os, sys
ov = sys.argv[1]
bad = 0
def row(table, key):
    for l in open(os.path.join(ov, table), encoding="latin-1").read().splitlines():
        r = l.split()
        if r and r[0].upper() == key: return [x.upper() for x in r]
    return None
r = row("BDDIALOG.2DA", "EM#EVELY")
if r != ["EM#EVELY", "EM#EVELP", "EM#EVELJ", "EM#EVELD"]:
    print("check: BDDIALOG.2DA row for EM#EVELY is %s, want EM#EVELP EM#EVELJ EM#EVELD" % r); bad = 1
r = row("BDBANTER.2DA", "EM#EVELY")
if r != ["EM#EVELY", "EM#EVELB"]:
    print("check: BDBANTER.2DA row for EM#EVELY is %s, want EM#EVELB" % r); bad = 1
sys.exit(bad)
PY
TS="$TMP/tsod"
mkdir -p "$TS"
for f in BD0101.BCS BD7100.BCS BD3000.BCS BDCUT61.BCS K#TELBGT.BCS; do
  if [ -f "$OV/$f" ]; then cp "$OV/$f" "$TS/$f"; else fail "override/$f is missing"; fi
done
(cd "$TMP" && ls tsod | sed 's|^|tsod/|' | tr '\n' '\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out tsod >"$TMP/decompile-sod.log" 2>&1)
# Each rejoin script moves a former companion out of the party to her point, once per stage, before chapter 13.
for a in BD0101 BD7100 BD3000; do
  /usr/bin/awk '
    /^IF/ { b = n = d = c = m = 0 }
    index($0, "BeenInParty(\"EM#EVELY\")") { b = 1 }
    index($0, "!InParty(\"EM#EVELY\")") { n = 1 }
    index($0, "!Dead(\"EM#EVELY\")") { d = 1 }
    index($0, "GlobalLT(\"CHAPTER\",\"GLOBAL\",13)") { c = 1 }
    index($0, "MoveGlobal(\"" AREA "\",\"EM#EVELY\"") { m = 1 }
    /^END/ { if (b && n && d && c && m) found = 1 }
    END { exit !found }' AREA="$a" "$TS/$a.baf" || fail "$a.BCS has no EM#EVELY rejoin block (BeenInParty, out of the party, alive, chapter < 13, MoveGlobal to $a)"
done
grep -q 'SetGlobal("EM#EETParting","GLOBAL",3)' "$TS/BDCUT61.baf" || fail "BDCUT61.BCS does not record EM#EETParting 3"
grep -q 'ActionOverride("EM#EVELY",LeaveParty())' "$TS/K#TELBGT.baf" || fail "K#TELBGT.BCS does not make her leave the party before EET destroys it"
for v in 1 2; do
  grep -q "SetGlobal(\"EM#EETParting\",\"GLOBAL\",$v)" "$TS/K#TELBGT.baf" || fail "K#TELBGT.BCS does not record EM#EETParting $v"
done
# Post dialogue: the SoD states (reunion, palace, camps, closing areas, after the arrest).
for v in 'Global("EM#SoDMet","GLOBAL",0)' 'MoveGlobal("BD0101",Myself' 'MoveGlobal("BD1000",Myself' 'MoveGlobal("BD7100",Myself' 'MoveGlobal("BD3000",Myself' 'AreaCheck("BD4700")' 'GlobalGT("CHAPTER","GLOBAL",12)' 'SetGlobal("bd_joined","LOCALS",0)'; do
  grep -qF "$v" "$T3/EM#EVELP.d" || fail "EM#EVELP.DLG has no SoD state with $v"
done
# No literal text in the SoD source.
for f in sod sod_flirt sod_banters sod_interjections sod_talks sod_elara sod_isolde sod_trio; do
  if grep -E 'SAY[[:space:]]+~|REPLY[[:space:]]+~' "$REPO_DIR/EM_Evelyn/bg1/dlg/$f.d" 2>/dev/null; then
    fail "$f.d has text outside the .tra files"
  fi
done

# --- Siege of Dragonspear, wave 2 (v0.8.0): romance follow-up, banters, interjections ---------------------
# Reunion lines after the kiss and after the race, and the march talk: five start states in EM#EVELJ
# (EM#SoDFlirt 1, chapters 8-12), started by the bottom blocks of her script. The start-block needle has
# its indent so that the SoD talk blocks' !Global("EM#SoDFlirt","GLOBAL",1) does not match.
for v in 'Global("EM#FlirtEnd","GLOBAL",1)' 'SetGlobal("EM#SoDFlirt","GLOBAL",2)'; do
  grep -qF "$v" "$T3/EM#EVELP.d" || fail "EM#EVELP.DLG has no SoD reunion line with $v"
done
n=$(python3 -I - "$T3/EM#EVELJ.d" <<'PY'
import re, sys
t = open(sys.argv[1], encoding="latin-1").read()
print(sum(1 for m in re.finditer(r"IF\s+(?:WEIGHT\s+#-?\d+\s*)?(?:/\*.*?\*/\s*)?~([^~]*)~\s+THEN\s+BEGIN", t, re.S)
          if 'Global("EM#SoDFlirt","GLOBAL",1)' in m.group(1) and 'GlobalLT("CHAPTER","GLOBAL",13)' in m.group(1)))
PY
)
[ "$n" = 5 ] || fail "EM#EVELJ.DLG has $n march-talk start states (EM#SoDFlirt 1, chapter below 13), want 5"
gate_blocks "$T3/EM#EVELY.baf" 'SetGlobal("EM#SoDFlirt","GLOBAL",1)' "EM#EVELY.baf raise of the SoD march talk" 'GlobalLT("CHAPTER","GLOBAL",13)'
gate_blocks "$T3/EM#EVELY.baf" '  Global("EM#SoDFlirt","GLOBAL",1)' "EM#EVELY.baf start of the SoD march talk" 'GlobalGT("CHAPTER","GLOBAL",7)'
# Ten banters with the SoD companions, each once, in SoD's march only.
cp "$OV/EM#EVELB.DLG" "$TS/" 2>/dev/null || fail "override/EM#EVELB.DLG is missing"
for f in BDLIIA BDCAELAR BDBENCE BDHEPHER BDFSCOUT BDDUGRAF BDDELANC BDDEEP BDNEDERL BDDARNAS; do cp "$OV/$f.DLG" "$TS/" 2>/dev/null || fail "override/$f.DLG is missing"; done
(cd "$TMP" && ls tsod/*.DLG | tr '\n' '\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out tsod >"$TMP/decompile-sod2.log" 2>&1)
for g in Jaheira Jaheira2 Minsc Minsc2 Corwin Glint Voghiln MKhiin Dorn Neera; do
  grep -q "SetGlobal(\"EM#SoDB$g\",\"GLOBAL\",1)" "$TS/EM#EVELB.d" || fail "EM#EVELB.DLG has no SoD banter EM#SoDB$g"
done
python3 -I - "$TS/EM#EVELB.d" <<'PY' || FAILED=1
import re, sys
t = open(sys.argv[1], encoding="latin-1").read()
bad = 0
for m in re.finditer(r"IF\s+(?:WEIGHT\s+#-?\d+\s*)?(?:/\*.*?\*/\s*)?~([^~]*)~\s+THEN\s+BEGIN", t, re.S):
    trig = m.group(1)
    if "EM#SoDB" in trig and not ('GlobalGT("CHAPTER","GLOBAL",' in trig and 'GlobalLT("CHAPTER","GLOBAL",13)' in trig):
        print("check: an SoD banter in EM#EVELB.DLG lacks the chapter 8-12 gate"); bad = 1
sys.exit(bad)
PY
# --- Siege of Dragonspear, wave 3 (v0.8.0): talks with the player, banters with Elara, Isolde and the trio ---
# Six talks in EM#EVELJ (EM#SoDTalk 2n-1, SoD only), raised and started by her script.
for n in 1 2 3 4 5 6; do
  python3 -I - "$T3/EM#EVELJ.d" "$n" <<'PY' || FAILED=1
import re, sys
t = open(sys.argv[1], encoding="latin-1").read(); n = int(sys.argv[2])
ok = [m for m in re.finditer(r"IF\s+(?:WEIGHT\s+#-?\d+\s*)?(?:/\*.*?\*/\s*)?~([^~]*)~\s+THEN\s+BEGIN", t, re.S)
      if 'Global("EM#SoDTalk","GLOBAL",%d)' % (2 * n - 1) in m.group(1)
      and 'Global("SOD_fromimport","GLOBAL",1)' in m.group(1) and 'GlobalLT("CHAPTER","GLOBAL",13)' in m.group(1)]
if len(ok) != 1: print("check: EM#EVELJ.DLG has %d start states for SoD talk %d, want 1" % (len(ok), n)); sys.exit(1)
if t.count('SetGlobal("EM#SoDTalk","GLOBAL",%d)' % (2 * n)) != 3: print("check: SoD talk %d does not set EM#SoDTalk %d on its three replies" % (n, 2 * n)); sys.exit(1)
PY
  gate_blocks "$T3/EM#EVELY.baf" "SetGlobal(\"EM#SoDTalk\",\"GLOBAL\",$((2 * n - 1)))" "EM#EVELY.baf raise of SoD talk $n" 'GlobalLT("CHAPTER","GLOBAL",13)'
done
gate_blocks "$T3/EM#EVELY.baf" 'SetGlobal("EM#SoDTalk","GLOBAL",' "EM#EVELY.baf SoD talk raise blocks" 'Global("SOD_fromimport","GLOBAL",1)'
gate_blocks "$T3/EM#EVELY.baf" 'SetGlobal("EM#SoDTalk","GLOBAL",' "EM#EVELY.baf SoD talk raise blocks" '!Global("EM#SoDFlirt","GLOBAL",1)'
gate_blocks "$T3/EM#EVELY.baf" 'SetGlobal("EM#SoDTalk","GLOBAL",' "EM#EVELY.baf SoD talk raise blocks" 'CombatCounter(0)'
# Banters with Elara, Isolde and the trio: only with their mods; counters and the SoD gate.
WANT_E=0; WANT_I=0
[ -f "$OV/ED#ELARB.DLG" ] && WANT_E=1
[ -f "$OV/IS#ISOLB.DLG" ] && WANT_I=1
for f in ED#ELARB IS#ISOLB; do [ -f "$OV/$f.DLG" ] && cp "$OV/$f.DLG" "$TS/"; done
(cd "$TMP" && for f in ED#ELARB IS#ISOLB; do [ -f "tsod/$f.DLG" ] && printf 'tsod/%s.DLG\0' "$f"; done |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out tsod >"$TMP/decompile-sod3.log" 2>&1)
cnt() { cat "$TS"/EM#EVELB.d "$TS"/ED#ELARB.d "$TS"/IS#ISOLB.d 2>/dev/null | grep -c "$1"; }
[ "$(cnt 'IncrementGlobal("EM#BElaraSoD"')" = $((6 * WANT_E)) ] || fail "SoD banters with Elara: $(cnt 'IncrementGlobal("EM#BElaraSoD"') openings, want $((6 * WANT_E))"
[ "$(cnt 'IncrementGlobal("EM#BIsoldeSoD"')" = $((6 * WANT_I)) ] || fail "SoD banters with Isolde: $(cnt 'IncrementGlobal("EM#BIsoldeSoD"') openings, want $((6 * WANT_I))"
[ "$(cnt 'IncrementGlobal("EM#BTrioSoD"')" = $((2 * WANT_E * WANT_I)) ] || fail "SoD trio banters: wrong number of EM#BTrioSoD openings"
[ "$(cnt 'SetGlobal("EM#BTrioSoDJ"')" = $((WANT_E * WANT_I)) ] || fail "SoD jealousy banter: wrong number of openings"
python3 -I - "$TS" <<'PY' || FAILED=1
import glob, re, sys
bad = 0
for f in glob.glob(sys.argv[1] + "/*.d"):
    t = open(f, encoding="latin-1").read()
    for m in re.finditer(r"IF\s+(?:WEIGHT\s+#-?\d+\s*)?(?:/\*.*?\*/\s*)?~([^~]*)~\s+THEN\s+BEGIN", t, re.S):
        g = m.group(1)
        if any(k in g for k in ("EM#BElaraSoD", "EM#BIsoldeSoD", "EM#BTrioSoD")):
            if not ('GlobalLT("CHAPTER","GLOBAL",13)' in g and 'GlobalGT("bd_plot","GLOBAL",' in g and '!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")' in g):
                print("check: an SoD partner banter in %s lacks the SoD gates or the shared timer" % f.split("/")[-1]); bad = 1
sys.exit(bad)
PY
# Interjection answers: Elara's two and Isolde's two only with their mods.
grep -rqs 'ED#E2J\|ED#ELARJ' "$REPO_DIR/EM_Evelyn/bg1/dlg/sod_interjections.d" && fail "sod_interjections.d names Elara's join file directly (it must come from lib/sod.tpa)"

# --- Siege of Dragonspear, wave 4 (v0.8.0): scout senses in SoD ---------------------------------------
# 11 place lines, 8 creature warnings, 6 camp remarks; every block gated to SoD's march (chapter 8-12).
[ "$(grep -c 'SetGlobal("EM#SoDX[A-Z][A-Za-z]*","GLOBAL",1)' "$T3/EM#EVELY.baf")" -ge 11 ] || fail "EM#EVELY.BCS: fewer than 11 SoD place lines (EM#SoDX<Place>)"
[ "$(grep -c 'SetGlobal("EM#SoDZ' "$T3/EM#EVELY.baf")" = 8 ] || fail "EM#EVELY.BCS: want 8 SoD creature warnings (EM#SoDZ<Type>)"
[ "$(grep -c 'SetGlobal("EM#SoDCamp"' "$T3/EM#EVELY.baf")" = 6 ] || fail "EM#EVELY.BCS: want 6 SoD camp remarks (EM#SoDCamp)"
for pre in EM#SoDX EM#SoDZ EM#SoDCamp; do
  for g in 'GlobalLT("CHAPTER","GLOBAL",13)' 'GlobalGT("CHAPTER","GLOBAL",7)' 'CombatCounter(0)' 'InParty(Myself)'; do
    gate_blocks "$T3/EM#EVELY.baf" "SetGlobal(\"$pre" "EM#EVELY.baf SoD scout blocks ($pre)" "$g"
  done
  /usr/bin/awk -v pre="SetGlobal(\"$pre" '/^IF/ { blk = "" } { blk = blk $0 "\n" } /^END/ { if (index(blk, pre) && (index(blk, "StartDialog") || index(blk, "Create") || index(blk, "Give") || index(blk, "Enemy()"))) bad++ } END { exit bad > 0 }' "$T3/EM#EVELY.baf" \
    || fail "EM#EVELY.BCS: an SoD scout block ($pre) does more than speak and set its own globals"
done

# Twelve interjections, each once.
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
  grep -qs "EM#SoDI$i\"" "$TS"/*.d || fail "no SoD interjection EM#SoDI$i in the decompiled SoD dialogues"
done

# --- Later tasks append checks here ---------------------------------------------

if [ "$FAILED" = 0 ]; then echo "eet-checks: all checks passed"; exit 0; fi
exit 1
