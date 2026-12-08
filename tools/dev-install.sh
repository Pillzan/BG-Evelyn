#!/bin/sh
# Copy the mod into an EET installation and (re)install it with WeiDU.
#
# Usage:
#   tools/dev-install.sh "/path/to/game folder" [install|uninstall|reinstall]
#
# The game path can also be given through the BGEE_DIR or BG2EE_DIR environment
# variable. The folder must contain chitin.key and EET/EET.tp2.
# - Only EET is supported: Evelyn has no BG:EE and no BG2:EE component, so any
#   other game folder is refused.
# - Component 0 is installed. With EM_MATURE=1 the optional 18+ component 1 is
#   installed too (it exists from Task 6 on).
# - EET_end must stay the last mod, so the run is wrapped: EET_end is
#   uninstalled first and reinstalled at the end (from an EXIT trap, so also
#   after a failure).
#
# Exit status: non-zero if any WeiDU step fails (checked against WeiDU.log,
# since WeiDU can exit 0 after an error) or if EET_end is not in WeiDU.log at
# the end.
#
# Test hook: EM_TEST_BAD_COMPONENT=N makes the mod install step ask for
# component N instead (to check that a failed install is reported).
# Test hook: EM_TEST_SKIP_EET_END=1 leaves EET_end uninstalled at the end (to
# check the mod in the state it has before EET_end). Any later run without it
# reinstalls EET_end.
set -eu

REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
GAME_DIR=${1:-${BGEE_DIR:-${BG2EE_DIR:-}}}
ACTION=${2:-reinstall}

if [ -z "$GAME_DIR" ] || [ ! -f "$GAME_DIR/chitin.key" ]; then
  echo "Give the game folder (the one with chitin.key) as the first argument or in BGEE_DIR / BG2EE_DIR." >&2
  exit 1
fi
case "$ACTION" in
  install|uninstall|reinstall) ;;
  *) echo "Unknown action: $ACTION (install, uninstall or reinstall)" >&2; exit 1 ;;
esac

case "$(uname -s)-$(uname -m)" in
  Darwin-*) WEIDU="$REPO_DIR/tools/weidu/weidu" ;;
  *) WEIDU=$(command -v weidu || true) ;;
esac
if [ -z "$WEIDU" ] || [ ! -x "$WEIDU" ]; then
  echo "WeiDU not found. Put the WeiDU binary in tools/weidu/ or on PATH." >&2
  exit 1
fi

cd "$GAME_DIR"
if [ ! -f EET/EET.tp2 ]; then
  echo "$GAME_DIR is not an EET game (no EET/EET.tp2): Evelyn only has an EET component (BG:EE and BG2:EE are not supported)." >&2
  exit 1
fi
EET=1
COMPONENT=0
if [ "${EM_MATURE:-}" = 1 ]; then
  COMPONENT="0 1"   # main component and the optional 18+ component
fi
WEIDU_ARGS="--language 0 --use-lang en_US --no-exit-pause --noautoupdate --skip-at-view --log setup-EM_Evelyn.debug"

em_logged() { grep -qi '^~EM_EVELYN/EM_EVELYN.TP2~' WeiDU.log 2>/dev/null; }
em_component_logged() { grep -qi "^~EM_EVELYN/EM_EVELYN.TP2~ #[0-9]* #$1 " WeiDU.log 2>/dev/null; }
eet_end_logged() { grep -qi '^~EET_END/EET_END.TP2~' WeiDU.log 2>/dev/null; }

DO_UNINSTALL=0
DO_INSTALL=0
if [ "$ACTION" != install ] && [ -f setup-EM_Evelyn ] && em_logged; then
  DO_UNINSTALL=1
fi
if [ "$ACTION" != uninstall ]; then
  DO_INSTALL=1
fi

# EET: take EET_end off before any change to the mod, and put it back on exit
# whatever happened, also on Ctrl-C or kill (INT, TERM): dash runs an EXIT trap
# only on a normal exit, not when a signal ends the script. The exit status
# keeps the first failure (130 for INT, 143 for TERM); a missing EET_end at the
# end is a failure of its own. The traps are cleared first, so the restore runs
# once even when its own exit or a second signal would trigger them again.
if [ "$EET" = 1 ] && { [ "$DO_UNINSTALL" = 1 ] || [ "$DO_INSTALL" = 1 ]; }; then
  restore_eet_end() {
    rc=$?
    [ -n "${1:-}" ] && rc=$1
    trap - EXIT
    trap '' INT TERM
    set +e
    if [ "${EM_TEST_SKIP_EET_END:-}" = 1 ]; then
      echo "dev-install: EM_TEST_SKIP_EET_END=1, leaving EET_end uninstalled" >&2
      exit "$rc"
    fi
    if ! eet_end_logged; then
      echo "dev-install: reinstalling EET_end" >&2
      ./setup-EET_end --force-install 0 --language 0 --use-lang en_US --no-exit-pause \
        --noautoupdate --skip-at-view </dev/null >/dev/null 2>&1
    fi
    if ! eet_end_logged; then
      echo "dev-install: EET_end is not in WeiDU.log; reinstall it with ./setup-EET_end" >&2
      [ "$rc" = 0 ] && rc=1
    fi
    exit "$rc"
  }
  trap restore_eet_end EXIT
  trap 'restore_eet_end 130' INT
  trap 'restore_eet_end 143' TERM
  if eet_end_logged; then
    echo "dev-install: uninstalling EET_end" >&2
    ./setup-EET_end --force-uninstall 0 --language 0 --use-lang en_US --no-exit-pause --noautoupdate </dev/null >/dev/null 2>&1 || true
    if eet_end_logged; then
      echo "dev-install: could not uninstall EET_end" >&2
      exit 1
    fi
  fi
fi

if [ "$DO_UNINSTALL" = 1 ]; then
  # Uninstall only the components WeiDU.log lists, the last one first (WeiDU
  # fails when asked to remove a component that is not installed).
  INSTALLED=""
  for c in 0 1; do   # every component the log lists, whatever EM_MATURE says
    if em_component_logged "$c"; then
      INSTALLED="$c $INSTALLED"
    fi
  done
  ./setup-EM_Evelyn $WEIDU_ARGS --force-uninstall-list $INSTALLED </dev/null
  if em_logged; then
    echo "dev-install: uninstall failed; WeiDU.log still lists EM_Evelyn (see setup-EM_Evelyn.debug)" >&2
    exit 1
  fi
fi

if [ "$DO_INSTALL" = 1 ]; then
  rm -rf EM_Evelyn
  cp -R "$REPO_DIR/EM_Evelyn" EM_Evelyn
  cp "$WEIDU" setup-EM_Evelyn
  INSTALL_COMPONENT=${EM_TEST_BAD_COMPONENT:-$COMPONENT}
  ./setup-EM_Evelyn $WEIDU_ARGS --force-install-list $INSTALL_COMPONENT </dev/null
  for c in $INSTALL_COMPONENT; do
    if ! em_component_logged "$c"; then
      echo "dev-install: component $c of EM_Evelyn is not in WeiDU.log (see setup-EM_Evelyn.debug)" >&2
      exit 1
    fi
  done
fi
