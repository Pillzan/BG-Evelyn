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
trap 'rm -rf "$TMP"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$TMP/$x"; done
mkdir "$TMP/out"

# --- WeiDU.log: component 0 is installed, and before EET_end ------------------
EM_LINE=$(grep -ni '^~EM_EVELYN/EM_EVELYN.TP2~ #0 #0 ' "$LOG" | head -1 | cut -d: -f1)
EETEND_LINE=$(grep -ni '^~EET_END/EET_END.TP2~' "$LOG" | tail -1 | cut -d: -f1)
if [ -z "$EM_LINE" ]; then
  fail "WeiDU.log has no ~EM_EVELYN/EM_EVELYN.TP2~ #0 #0"
elif [ -n "$EETEND_LINE" ] && [ "$EETEND_LINE" -lt "$EM_LINE" ]; then
  fail "EET_end is listed before EM_Evelyn in WeiDU.log"
fi

# --- Portraits are 24-bit BMPs of the right size -------------------------------
python3 -I - "$OV" <<'PY' || FAILED=1
import struct, sys, os
ov = sys.argv[1]
bad = 0
for suffix, (w, h) in {"L": (210, 330), "M": (169, 266), "S": (54, 84)}.items():
    p = os.path.join(ov, f"EM#EVEL{suffix}.BMP")
    if not os.path.exists(p):
        continue  # reported by check-install.sh
    d = open(p, "rb").read(30)
    gw, gh = struct.unpack("<ii", d[18:26])
    bpp = struct.unpack("<H", d[28:30])[0]
    if d[:2] != b"BM" or (gw, abs(gh), bpp) != (w, h, 24):
        print(f"check: EM#EVEL{suffix}.BMP is {gw}x{gh} {bpp}-bit, want {w}x{h} 24-bit"); bad = 1
sys.exit(bad)
PY

# --- Later tasks append checks here ---------------------------------------------

if [ "$FAILED" = 0 ]; then echo "eet-checks: all checks passed"; exit 0; fi
exit 1
