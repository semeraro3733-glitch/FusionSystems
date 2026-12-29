#!/usr/bin/env python3
"""merge_parts.py WORK LINE MODD OUTFILE

Joins the checkpoints WORK/part_<LINE>_<MODD>_<r>_ckpt.txt, r = 0, ..., MODD-1 (stage2_part.g), to one checkpoint OUTFILE for stages.g
(there the name must be <OUTDIR>/st2_<line>_ckpt.txt).  Stops if a part is missing, if the first lines differ, or if a group Aut_F(S) has no result.
"""
import sys
work, line, modd, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]; blocks, head = {}, None
for r in range(modd):
    l = open("%s/part_%d_%d_%d_ckpt.txt" % (work, line, modd, r)).read().split("\n")
    if head is None: head = l[0]
    if l[0] != head: sys.exit("part %d: other first line" % r)
    k = 1
    while k < len(l) and l[k].startswith("B "):
        w = l[k].split(" "); i, n = int(w[1]), int(w[4])
        if i % modd != r or l[k + 2 * n + 1] != "E %d" % i: sys.exit("part %d, number %d: damaged" % (r, i))
        blocks[i] = l[k:k + 2 * n + 2]; k += 2 * n + 2
total = int(head.split(" ")[1]); missing = [i for i in range(1, total + 1) if i not in blocks]
if missing: sys.exit("%d of %d numbers are missing, the first ones %s" % (len(missing), total, missing[:10]))
with open(out, "w") as f:
    f.write(head + "\n")
    for i in range(1, total + 1): f.write("\n".join(blocks[i]) + "\n")
print("%d groups Aut_F(S), %d systems, %d s" % (total, sum(int(b[0].split(" ")[4]) for b in blocks.values()), sum(int(b[0].split(" ")[6]) for b in blocks.values()) / 1000))
