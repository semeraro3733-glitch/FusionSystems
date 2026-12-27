#!/usr/bin/env python3
"""Compares the recomputation (from 25 October, GAP 4.16.1) with the record
of the first run kept in data/pre_loss_25oct/stage1b_survivors.tex (the Stage
1b survivors up to 23 October, 16:40, with their numbers of Stage 2 systems).

  * Stage 2: for every group with a result in both, the numbers of systems;
  * Stage 1b: below the point up to which the main sweep is complete, every
    old Stage 1b survivor must be a Stage 1a survivor now, and among those
    already through Stage 1b the survivors must agree.
    python3 -I scripts/compare_pre_loss.py
"""
import glob, os, re

base = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
old = {}
for l in open(os.path.join(base, "data", "pre_loss_25oct", "stage1b_survivors.tex")):
    m = re.match(r"\s*(\d+) &", l)
    if m:
        cells = [c.strip() for c in l.split("&")]
        n = re.match(r"\$?(\d+)", cells[7]) if len(cells) > 7 else None
        old[int(m.group(1))] = int(n.group(1)) if n else None
new2 = {}
for l in open(os.path.join(base, "data", "stage2.txt")):
    p = l.split(";")
    if len(p) > 1 and p[0].isdigit():
        new2[int(p[0])] = p[1]
s1a = {}
for fn in glob.glob(os.path.join(base, "data", "stage1a", "part_*.txt")):
    for l in open(fn):
        p = l.split(";")
        if len(p) > 2 and p[0].isdigit():
            s1a[int(p[0])] = p[1]
s1b = {}
for l in open(os.path.join(base, "data", "stage1b.txt")):
    p = l.split(";")
    if len(p) > 1 and p[0].isdigit():
        s1b[int(p[0])] = p[1]
# the main sweep is complete up to the smallest last id of the four processes
lims = []
for r in range(4):
    fn = os.path.join(base, "data", "stage1a", "part_%d.txt" % r)
    ids = [int(l.split(";")[0]) for l in open(fn) if l[:1].isdigit()] if os.path.exists(fn) else [0]
    lims.append(max(ids) if ids else 0)
lim = min(lims)

both = [i for i in new2 if i in old and old[i] is not None]
diff2 = [(i, old[i], new2[i]) for i in sorted(both) if str(old[i]) != new2[i]]
print("Stage 2: %d groups with results in both runs, %d differ %s" % (len(both), len(diff2), diff2[:20]))
print("Stage 2: groups with systems now: %s" % sorted((i, new2[i]) for i in new2 if new2[i] not in ("0", "error")))
oldb = {i for i in old if i <= lim}
not1a = sorted(i for i in oldb if s1a.get(i) != "survive")
done = [i for i in oldb if i in s1b]
lost1b = sorted(i for i in done if s1b[i] != "survive")
newonly = sorted(i for i, s in s1b.items() if s == "survive" and i <= lim and i not in old and i < 995998)
print("Stage 1b up to %d: %d old survivors; not Stage 1a survivors now: %s; through Stage 1b now %d, rejected now: %s; new survivors not in the old table: %s"
      % (lim, len(oldb), not1a[:20], len(done), lost1b[:20], newonly[:20]))
