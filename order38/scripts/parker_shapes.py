#!/usr/bin/env python3
"""Shapes of the fusion systems in Parker's data files (MAGMA format):
for each S-block the orders of the essential subgroups (as powers of p,
from the number of pc generators listed), grouped by the compact
presentation code.  Usage: parker_shapes.py <file>"""
import re, sys, collections
def shapes(fn):
    s = open(fn).read()
    res = collections.OrderedDict()
    for b in s.split("S:=\n")[1:]:
        code = b.split("\n;")[0].strip().replace("\n", " ")
        parts = b.split("E:=sub<S|")[1:]
        sizes = []
        for p in parts:
            gens = re.match(r"\n\{([^}]*)\}", p)
            sizes.append(len([x for x in gens.group(1).split(",") if x.strip()]) if gens else -1)
        res.setdefault(code, []).append(tuple(sorted(sizes[1:], reverse=True)))
    return res
if __name__ == "__main__":
    for fn in sys.argv[1:]:
        r = shapes(fn)
        tot = sum(len(v) for v in r.values())
        print("%s: %d systems on %d codes" % (fn, tot, len(r)))
        allshapes = collections.Counter()
        for code, L in r.items():
            print("  %s -> %d: %s" % (code, len(L), sorted(collections.Counter(L).items())))
            allshapes.update(L)
        print("  multiset of essential-order shapes:", sorted(allshapes.items()))
