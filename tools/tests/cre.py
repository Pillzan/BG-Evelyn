#!/usr/bin/env python3
"""Assert fields of a CRE V1.0 file.

Usage: cre.py PATH key=value ...

Keys: xp (0x18), hp_max (0x26), thac0 (0x52), level (0x234), class (0x273),
alignment (0x27b, hex ok), saves (0x54-0x58 as a/b/c/d/e), script_name (0x280),
dialog (0x2cc), small_portrait (0x34), large_portrait (0x3c), override_script (0x248), default_script (0x268, empty = none),
flags (0x10, hex ok), ea (0x270), general (0x271), kit (0x244, as stored: high word first),
race (0x272), gender (0x275), animation (0x28), stats (0x238-0x23e as str/int/wis/dex/con/cha, STR bonus skipped),
xp_value (0x14),
thief skills as stored (points; the game adds race, Dexterity and effects): detect_illusion (0x64),
set_traps (0x65), lore (0x66), open_locks (0x67), move_silently (0x68), find_traps (0x69),
pick_pockets (0x6a), hide_in_shadows (0x45).
Exit 0 when every field matches; exit 1 and print a diff otherwise.
"""
import struct
import sys


def num(text):
    return int(text, 0)


def cstr(data, off, n):
    return data[off:off + n].split(b"\0", 1)[0].decode("ascii")


FIELDS = {
    "xp": (lambda d: struct.unpack_from("<i", d, 0x18)[0], num),
    "hp_max": (lambda d: struct.unpack_from("<H", d, 0x26)[0], num),
    "thac0": (lambda d: d[0x52], num),
    "level": (lambda d: d[0x234], num),
    "class": (lambda d: d[0x273], num),
    "alignment": (lambda d: d[0x27B], num),
    "saves": (lambda d: "/".join(str(b) for b in d[0x54:0x59]), str),
    "script_name": (lambda d: cstr(d, 0x280, 32), str),
    "dialog": (lambda d: cstr(d, 0x2CC, 8), str),
    "small_portrait": (lambda d: cstr(d, 0x34, 8), str),
    "large_portrait": (lambda d: cstr(d, 0x3C, 8), str),
    "override_script": (lambda d: cstr(d, 0x248, 8), str),
    "default_script": (lambda d: cstr(d, 0x268, 8), str),
    "flags": (lambda d: struct.unpack_from("<I", d, 0x10)[0], num),
    "ea": (lambda d: d[0x270], num),
    "general": (lambda d: d[0x271], num),
    "kit": (lambda d: struct.unpack_from("<I", d, 0x244)[0], num),
    "race": (lambda d: d[0x272], num),
    "gender": (lambda d: d[0x275], num),
    "animation": (lambda d: struct.unpack_from("<I", d, 0x28)[0], num),
    "stats": (lambda d: "/".join(str(d[o]) for o in (0x238, 0x23C, 0x23D, 0x23A, 0x23B, 0x23E)), str),
    "xp_value": (lambda d: struct.unpack_from("<i", d, 0x14)[0], num),
    "hide_in_shadows": (lambda d: d[0x45], num),
    "detect_illusion": (lambda d: d[0x64], num),
    "set_traps": (lambda d: d[0x65], num),
    "lore": (lambda d: d[0x66], num),
    "open_locks": (lambda d: d[0x67], num),
    "move_silently": (lambda d: d[0x68], num),
    "find_traps": (lambda d: d[0x69], num),
    "pick_pockets": (lambda d: d[0x6A], num),
}


def main(argv):
    if len(argv) < 3:
        print(__doc__, file=sys.stderr)
        return 2
    with open(argv[1], "rb") as fh:
        data = fh.read()
    if data[:8] != b"CRE V1.0":
        print("FAIL: %s is not a CRE V1.0 file" % argv[1])
        return 1
    bad = 0
    for arg in argv[2:]:
        key, _, want = arg.partition("=")
        if key not in FIELDS:
            print("FAIL: unknown key %s" % key)
            return 2
        read, conv = FIELDS[key]
        got, exp = read(data), conv(want)
        if got != exp:
            bad += 1
            print("MISMATCH %s: expected %r, got %r" % (key, exp, got))
    if bad:
        return 1
    print("OK: %d field(s) match in %s" % (len(argv) - 2, argv[1]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
