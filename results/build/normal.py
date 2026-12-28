#!/usr/bin/env python3
"""Collects the lines #NORMAL that normal.g has printed for the fusion systems in results/.

    python3 results/build/normal.py <outputs of normal.g>

writes normal.txt.  There must be a line for every fusion system in results/.  If there are several for one fusion system, they must
agree, up to the entries "?" (not decided) in some of them.

If normal.g is run only for some of the fusion systems on a group (option ONLYJ), then it can happen that it finds O^{p'}(F), but not its
number.  The line ends with "no ?" in this case (for a fusion system which was not treated at all, the line ends with "? ?").  Then
O^{p'}(F) is one of the fusion systems F' on the same group with O^{p'}(F') = F', and |Out_{F'}(S)| is known.  If there is only one such
F', then its number is filled in.
"""
import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))
res = os.path.join(here, "..")
HEAD = """# Which fusion systems are simple?  The lines #NORMAL printed by normal.g, collected by normal.py:
# folder/group  number  |Out_F(S)|  |H_0|  |Out_{O^{p'}(F)}(S)|  T  simple  O
# T: the orders (as exponents of p) of the minimal strongly closed subgroups of F.  simple: yes or no, or ? for the direct products F_1 x F_2, to which the test does not apply.  O: = if O^{p'}(F) = F, or the number of
# O^{p'}(F) in the same file, or - if O^p(O^{p'}(F)) is not O^{p'}(F), so that O^{p'}(F) is not in the lists, or ? if it was not computed.  H_0 is defined in normal.g.  The entries ? are filled in by index.py.
"""


def order_of(folder):
    p, n = folder.split("_")
    return int(p), int(n)


def merge(a, b):
    """two lines for the same fusion system"""
    out = []
    for i, (x, y) in enumerate(zip(a, b)):
        if x != y and "?" not in (x, y) and not (i == 4 and "?" in (a[7], b[7])):
            sys.exit("different lines: %s / %s" % (" ".join(a), " ".join(b)))
        out.append(y if x == "?" or (i == 4 and a[7] == "?") else x)
    return out


lines = {}
for f in sys.argv[1:]:
    for l in open(f):
        if l.startswith("#NORMAL "):
            w = l.split()[1:]
            if len(w) != 8:
                sys.exit("%s: %s" % (f, l))
            key = (w[0], int(w[1]))
            lines[key] = merge(lines[key], w) if key in lines else w

want = []
for d in sorted((x for x in os.listdir(res) if re.fullmatch(r"\d_\d+", x)), key=order_of):
    for g in sorted((x[:-2] for x in os.listdir(os.path.join(res, d)) if x.endswith(".g")), key=lambda x: (len(x), x)):
        n = len(re.findall(r"\bdesc\s*:=", open(os.path.join(res, d, g + ".g")).read()))
        want += [(d + "/" + g, j) for j in range(1, n + 1)]
missing = [k for k in want if k not in lines]
if missing or len(lines) != len(want):
    sys.exit("missing: %d of %d fusion systems, for example %s" % (len(missing), len(want), missing[:5]))
for g in sorted({k[0] for k in want}):
    group = [lines[k] for k in want if k[0] == g]
    if all(w[6] == "no" or w[7] == "=" for w in group):
        for w in group:
            if w[7] == "?":
                candidates = [x[1] for x in group if x[7] == "=" and x[2] == w[4]]
                if len(candidates) == 1:
                    w[7] = candidates[0]
with open(os.path.join(here, "normal.txt"), "w") as f:
    f.write(HEAD + "".join(" ".join(lines[k]) + "\n" for k in want))
print("normal.txt: %d fusion systems; simple: %d, not decided: %d; O^{p'}(F) not computed: %d"
      % (len(want), sum(lines[k][6] == "yes" for k in want), sum(lines[k][6] == "?" for k in want), sum(lines[k][7] == "?" for k in want)))
