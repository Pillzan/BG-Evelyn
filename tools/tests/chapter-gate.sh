# Sourced by eet-checks.sh (not run on its own). Adapted from Elara's chapter-gate.sh.
#
# BG1-only content must stop after chapter 7: on EET the party can return to BG1
# areas in SoD, SoA and ToB. Every talk raise block and talk start block of
# Evelyn's script must carry GlobalLT("CHAPTER","GLOBAL",8) and
# Global("SOD_fromimport","GLOBAL",0) (SoD begins in chapter 7, and BDSODTRN sets
# SOD_fromimport 1), and every condition that makes it safe to talk.
#
# Needs the caller's fail() and a decompiled .baf file.

# gate_blocks FILE.baf TEXT LABEL [GATE]: every IF..END block of FILE that
# contains TEXT (case-insensitive) must contain GATE (default: the chapter
# gate); at least one block must match.
gate_blocks() {
  [ -f "$1" ] || { fail "$3: $1 was not decompiled"; return; }
  gate=${4:-'GlobalLT("CHAPTER","GLOBAL",8)'}
  r=$(/usr/bin/awk -v re="$2" -v gate="$gate" '
    function done_block() {
      if (inblk && index(tolower(blk), tolower(re)) > 0) { n++; if (index(tolower(blk), tolower(gate)) == 0) bad++ }
      inblk = 0; blk = ""
    }
    /^IF/ { done_block(); inblk = 1 }
    inblk { blk = blk $0 "\n" }
    /^END/ { done_block() }
    END { printf "%d %d\n", n, bad }' "$1")
  n=${r% *}; bad=${r#* }
  [ "$n" -gt 0 ] || fail "$3: no block contains $2 (nothing to check)"
  [ "$bad" = 0 ] || fail "$3: $bad of $n blocks lack $gate"
}

# gate_blocks_none FILE.baf TEXT LABEL BAD: no IF..END block containing TEXT contains BAD.
gate_blocks_none() {
  r=$(/usr/bin/awk -v re="$2" -v bad="$4" '
    function done_block() {
      if (inblk && index(tolower(blk), tolower(re)) > 0 && index(tolower(blk), tolower(bad)) > 0) n++
      inblk = 0; blk = ""
    }
    /^IF/ { done_block(); inblk = 1 }
    inblk { blk = blk $0 "\n" }
    /^END/ { done_block() }
    END { printf "%d\n", n }' "$1")
  [ "$r" = 0 ] || fail "$3: $r blocks contain $4"
}
