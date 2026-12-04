#!/usr/bin/env python3
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Not from oschess-cb-bridge: written here. See docs/third-party-notices.md.
"""Generate the name collation table of the 2CBH writer (Windows only).

ChessBase sorts the name trees of `.2lcd` with the Windows word sort,
ignoring case (CompareStringEx, flag NORM_IGNORECASE). The comparison is
the byte order of the LCMapStringEx sort key, which for the scripts below
is the concatenation of per-character weights:

    primary weights (2 bytes each) 01 diacritic weights 01 case weights
    01 01 special weights 00

(diacritic and case: 1 byte per primary weight, trailing 02s dropped;
case weights stay for a few characters such as superscripts even when
case is ignored)

where a hyphen or apostrophe has no primary weight but a special weight
(0xffff - number of primary weights before it, its own weight).

This script reads the weights of each character from Windows and writes

    src/cb2_collation_table.h    the per-character weights
    gtest/cb2_collation_pairs.h  string pairs and their CompareStringEx sign

It first checks, on every test string, that composing the per-character
weights gives exactly the sort key Windows computes for the whole string.

Usage: python scripts/cb2_collation_table.py   (from the repository root)
"""
import ctypes
import random
import sys
from pathlib import Path

K = ctypes.windll.kernel32
K.LCMapStringEx.argtypes = [ctypes.c_wchar_p, ctypes.c_uint, ctypes.c_wchar_p, ctypes.c_int,
                            ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p,
                            ctypes.c_void_p]
K.CompareStringEx.argtypes = [ctypes.c_wchar_p, ctypes.c_uint, ctypes.c_wchar_p, ctypes.c_int,
                              ctypes.c_wchar_p, ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p,
                              ctypes.c_void_p]
LOCALE, IGNORECASE, SORTKEY = "it-IT", 1, 0x400

# Latin, combining marks, Greek, Cyrillic, Vietnamese letters, punctuation;
# other code points sort after all of these, by code point (see the header).
RANGES = [(0x20, 0x7e), (0xa0, 0x24f), (0x300, 0x3ff), (0x400, 0x52f),
          (0x1e00, 0x1eff), (0x2010, 0x203a)]


def sort_key(s):
    if not s:  # LCMapStringEx rejects an empty string
        return b"\1\1\1\1\0"
    buf = ctypes.create_string_buffer(4096)
    n = K.LCMapStringEx(LOCALE, SORTKEY | IGNORECASE, s, len(s), buf, len(buf), None, None, None)
    assert n > 0, ascii(s)
    return buf.raw[:n]


def compare(a, b):
    return K.CompareStringEx(LOCALE, IGNORECASE, a, len(a), b, len(b), None, None, None) - 2


def weights(ch):
    """(primary weights, diacritic weights, case weights, special weight or 0) of one
    character, or None when its sort key does not fit the model above."""
    k = sort_key(ch)
    end = k.index(1)
    prim = [k[i] << 8 | k[i + 1] for i in range(0, end, 2)]
    secs = k[end + 1:].split(b"\1", 3)  # diacritic, case, (always empty), special + 00
    if len(secs) != 4 or secs[2] or len(prim) > 3 or 1 in secs[3][:-1]:
        return None
    if not prim and secs[0]:  # a nonspacing mark: adds to the previous diacritic weight
        ok = len(secs[0]) == 1 and not secs[1] and secs[3] == b"\0"
        return (prim, [secs[0][0]], [], 0) if ok else None
    diac, case = ([*w] + [2] * (len(prim) - len(w)) for w in secs[:2])
    if not len(diac) == len(case) == len(prim):
        return None
    special = 0
    if secs[3] != b"\0":
        sp = secs[3]
        if prim or len(sp) != 5 or sp[:2] != b"\xff\xff":
            return None
        special = sp[2] << 8 | sp[3]
    return prim, diac, case, special


def compose(s, table):
    prim, diac, case, spec = [], [], [], []
    for ch in s:
        p, d, c, sp = table[ord(ch)]
        if sp:
            spec.append((0xffff - len(prim), sp))
        if not p and d:
            if diac:
                diac[-1] += d[0]
            else:
                diac += d
            continue
        prim += p
        diac += d
        case += c
    for w in (diac, case):
        while w and w[-1] == 2:
            w.pop()
    out = b"".join(w.to_bytes(2, "big") for w in prim) + b"\1" + bytes(diac) + b"\1" + bytes(case) + b"\1\1"
    return out + b"".join(a.to_bytes(2, "big") + b.to_bytes(2, "big") for a, b in spec) + b"\0"


NAMES = [  # synthetic: tricky Latin, Cyrillic, Greek and punctuation cases
    "Muller", "Müller", "Mueller", "MULLER", "Straße", "Strasse", "Strase", "Æsir", "Aesir",
    "Åström", "Astrom", "Østergaard", "Ostergaard", "Łukaszewski", "Lukaszewski", "İnce",
    "Ince", "ince", "Çelik", "Celik", "Šimek", "Simek", "Núñez", "Nunez", "Dvořák", "Dvorak",
    "D'Été", "D'Ete", "Dete", "D’Agostino", "DAgostino", "D'Agostino", "co-op", "coop",
    "Co-Op", "Anne-Marie", "Anne Marie", "AnneMarie", "Anne-Marie ", "van der Berg",
    "Van der Berg", "vanderBerg", "O'Neil", "ONeil", "O Neil", "Smith, J.", "Smith J",
    "Smith", "Smith.", "Smith (2)", "Smith 2", "Smith2", "Smith_2", "Smith-2", "10", "9",
    "1a", "a1", "A1", "_x", "x_", "(x)", "x", "", " ", "-", "'", "--", "Карпов", "карпов",
    "Каспаров", "Ёлкин", "Елкин", "Іванчук", "Їжак", "Παπαδόπουλος", "Αλεξίου", "Nguyễn",
    "Nguyen", "Trần", "Tran", "Đinh", "Dinh", "œuvre", "oeuvre", "Ĳsselmeer", "IJsselmeer",
    "ǅokić", "Džokić", "Dzokic", "Džokić", "Németh", "Németh", "́a", "Zürich", "Zurich", "Ölaf", "Olaf", "a–b", "a-b", "ab",
]


def main():
    table, skipped = {}, []
    for lo, hi in RANGES:
        for cp in range(lo, hi + 1):
            w = weights(chr(cp))
            if w:
                table[cp] = w
            else:
                skipped.append(cp)
    # no nonspacing marks: a random run of them overflows a diacritic weight
    # (names have at most one per letter; NAMES covers those)
    chars = [chr(cp) for cp, (p, d, c, sp) in table.items() if p or not d]
    rng = random.Random(2026)
    alphabet = chars + list("aeiou nrstl-'") * 20
    strings = NAMES + ["".join(rng.choice(alphabet) for _ in range(rng.randint(1, 8)))
                       for _ in range(3000)]
    for s in strings:
        assert compose(s, table) == sort_key(s), (ascii(s), compose(s, table).hex(), sort_key(s).hex())
    # pairs: every name against its neighbours, random strings in pairs
    pairs = [(a, b) for i, a in enumerate(NAMES) for b in NAMES[i + 1:i + 6]]
    rnd = strings[len(NAMES):]
    pairs += list(zip(rnd[0::2], rnd[1::2]))
    for a, b in pairs:
        assert (compose(a, table) > compose(b, table)) - (compose(a, table) < compose(b, table)) == compare(a, b)

    root = Path(__file__).resolve().parent.parent
    rows = []
    for cp, (p, d, c, sp) in table.items():
        p3, d3, c3 = (w + [0] * (3 - len(w)) for w in (p, d, c))
        rows.append(f"\t{{0x{cp:04x}, {len(p)}, {{0x{p3[0]:04x}, 0x{p3[1]:04x}, 0x{p3[2]:04x}}}, "
                    f"{{{d3[0]}, {d3[1]}, {d3[2]}}}, {{{c3[0]}, {c3[1]}, {c3[2]}}}, 0x{sp:04x}}},")
    head = (f"// Generated by scripts/cb2_collation_table.py on Windows (locale {LOCALE},\n"
            "// NORM_IGNORECASE): do not edit. One row per code point, sorted:\n"
            "// {code point, number of primary weights, primary weights, diacritic weights,\n"
            "//  case weights, special weight (hyphen, apostrophe; 0 = none)}.\n"
            "// A row with no primary weight and a diacritic weight is a nonspacing mark.\n"
            f"// Left out ({len(skipped)}, keys beyond the model): "
            + " ".join(f"{cp:04x}" for cp in skipped) + "\n")
    (root / "src" / "cb2_collation_table.h").write_text(
        head + "// SPDX-License-Identifier: GPL-2.0-or-later\n\n#pragma once\n\n"
        "// clang-format off\nconstexpr cb2::CollationWeights kCollationTable[] = {\n"
        + "\n".join(rows) + "\n};\n// clang-format on\n", encoding="utf-8", newline="\n")

    def lit(s):
        return 'u8"' + "".join(c if 0x20 <= ord(c) < 0x7f and c not in '"\\' else
                               "".join(f"\\x{b:02x}" for b in c.encode()) + '" u8"'
                               for c in s) + '"'
    prow = [f"\t{{{lit(a)}, {lit(b)}, {compare(a, b)}}}," for a, b in pairs]
    (root / "gtest" / "cb2_collation_pairs.h").write_text(
        f"// Generated by scripts/cb2_collation_table.py: CompareStringEx({LOCALE},\n"
        "// NORM_IGNORECASE) on synthetic strings. Do not edit.\n"
        "// SPDX-License-Identifier: GPL-2.0-or-later\n\n#pragma once\n\n"
        "struct CollationPair {\n\tconst char8_t* a;\n\tconst char8_t* b;\n\tint sign;\n};\n\n"
        "// clang-format off\nconstexpr CollationPair kCollationPairs[] = {\n"
        + "\n".join(prow) + "\n};\n// clang-format on\n", encoding="utf-8", newline="\n")
    print(f"{len(table)} code points ({len(skipped)} left out), {len(strings)} strings composed, {len(pairs)} pairs")


if __name__ == "__main__":
    sys.exit(main())
