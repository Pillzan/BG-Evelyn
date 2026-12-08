#!/bin/sh
# Build the distributable zip in dist/: the mod folder (with README, CROSSMOD and the
# portrait inside it) and the setup launchers for every system:
#   EM_Evelyn-VERSION.zip
#     EM_Evelyn/                 the mod
#     setup-EM_Evelyn            macOS WeiDU binary
#     setup-EM_Evelyn.command    macOS launcher (double-click)
#     setup-EM_Evelyn.exe        Windows WeiDU binary
#     WeiDU-COPYING                WeiDU's GPL
# The binaries are copies of those in tools/weidu/. VERSION is read from the tp2.
#
# Only committed files are packaged: the local-only 18+ text (bg1_mature.tra), its source
# (docs/dialogues_mature.md) and any .pages file are gitignored and never ship.
#
# Linux players use their own WeiDU, renamed to setup-EM_Evelyn. See README.md.
set -eu

REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
if [ -n "$(git -C "$REPO_DIR" status --porcelain --untracked-files=no)" ]; then
  echo "package.sh: commit your changes first (the zip is built from HEAD)" >&2
  exit 1
fi
# Guard: the local-only 18+ text and .pages files must never be tracked or staged.
LEAK=$(git -C "$REPO_DIR" ls-files; git -C "$REPO_DIR" diff --cached --name-only)
if printf '%s\n' "$LEAK" | grep -Ei '(^|/)(bg1_mature\.tra|dialogues_mature\.md)$|\.pages$' >/dev/null; then
  echo "package.sh: refusing to package, a local-only 18+ or .pages file is tracked or staged:" >&2
  printf '%s\n' "$LEAK" | grep -Ei '(^|/)(bg1_mature\.tra|dialogues_mature\.md)$|\.pages$' >&2
  exit 1
fi
VERSION=$(sed -n 's/^VERSION ~\(.*\)~/\1/p' "$REPO_DIR/EM_Evelyn/EM_Evelyn.tp2")
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

# Committed files only (git archive), so nothing untracked such as .DS_Store
# ships. Commit before packaging.
(cd "$REPO_DIR" && git archive --format=tar HEAD EM_Evelyn README.md CROSSMOD.md ROADMAP.md Evelyn.png) | tar -x -C "$STAGE"
mv "$STAGE/README.md" "$STAGE/CROSSMOD.md" "$STAGE/ROADMAP.md" "$STAGE/Evelyn.png" "$STAGE/EM_Evelyn/"
cp "$REPO_DIR/tools/weidu/weidu" "$STAGE/setup-EM_Evelyn"
cp "$REPO_DIR/tools/weidu/weidu.exe" "$STAGE/setup-EM_Evelyn.exe"
cp "$REPO_DIR/tools/weidu/COPYING" "$STAGE/WeiDU-COPYING"
cat > "$STAGE/setup-EM_Evelyn.command" <<'CMD'
#!/bin/sh
cd "$(dirname "$0")"
./setup-EM_Evelyn
CMD
chmod +x "$STAGE/setup-EM_Evelyn" "$STAGE/setup-EM_Evelyn.command"

mkdir -p "$REPO_DIR/dist"
OUT="$REPO_DIR/dist/EM_Evelyn-$VERSION.zip"
rm -f "$OUT"
(cd "$STAGE" && zip -qr -X "$OUT" EM_Evelyn setup-EM_Evelyn setup-EM_Evelyn.command setup-EM_Evelyn.exe WeiDU-COPYING)
echo "$OUT"
