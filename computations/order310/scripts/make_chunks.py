#!/usr/bin/env python3
"""make_chunks.py NN COUNTS SIZE OUTDIR [ext:NAME:NUMBER:FILE ...]

Writes one GAP file for every chunk of about SIZE items of the main list for order 3^NN into the new directory OUTDIR, and
OUTDIR/chunks.txt (the names of the chunks).  COUNTS is the output of count_items.g.  The scripts are found in the directory from
which GAP is started (computations/order310/scripts).
"""
import sys, os
nn, counts, size, out = int(sys.argv[1]), sys.argv[2], int(sys.argv[3]), os.path.abspath(sys.argv[4])
items = {}
for l in open(counts):
    t, d, n = l.strip().split(";"); items.setdefault(t, {})[int(d)] = int(n)
os.makedirs(out)
chunks = []; tot = 0
def write(name, jobs):
    with open(os.path.join(out, name + ".g"), "w") as f:
        f.write('SetPrintFormattingStatus( "*stdout*", false );;\nGENDIR := ".";; NN := %d;; OUT := "%s";;\n' % (nn, os.path.join(out, name + ".txt")))
        f.write("JOBS := [ " + ", ".join("[ " + ", ".join(('"%s"' % x) if isinstance(x, str) else str(x) for x in j) + " ]" for j in jobs) + " ];;\n")
        f.write('Read( "./run_items.g" );\n')
    chunks.append(name)
for t in ["M", "A", "B", "C", "D", "NM", "ME"]:
    if t not in items: continue
    jobs = []; c = 0; k = 0
    for d in sorted(items[t]):
        n = items[t][d]; tot += n; a = 1
        while a <= n:
            b = min(n, a + size - c - 1); jobs.append([t, d, a, b]); c += b - a + 1; a = b + 1
            if c >= size: k += 1; write("%s_%04d" % (t, k), jobs); jobs = []; c = 0
    if jobs: k += 1; write("%s_%04d" % (t, k), jobs)
for x in sys.argv[5:]:
    _, name, n, fn = x.split(":"); n = int(n); tot += n
    for k, a in enumerate(range(1, n + 1, size)): write("%s_%04d" % (name, k + 1), [["ext", name, a, min(n, a + size - 1), os.path.abspath(fn)]])
open(os.path.join(out, "chunks.txt"), "w").write("".join(c + "\n" for c in chunks))
print(len(chunks), "chunks,", tot, "items")
