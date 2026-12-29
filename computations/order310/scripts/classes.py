#!/usr/bin/env python3
"""classes.py OUTDIR NPROC NN LIMIT FILE [FILE ...]

Collects the groups S that are left by the filters and removes isomorphic copies.
FILES: outputs of run_items.g (the lines "P;<type>;<D>;<item>;survive|typeb;...;<code>;<exponents>" are used), or files with lines <name>;...;<code of S>.
Start it in computations/order310/scripts.  Results in OUTDIR:
    all.txt       <name>;<code>                        all groups
    classes.txt   <name>;<number of copies>;<code>     one group for each label (labels.g), and every group without a label (time limit LIMIT seconds)
    unlabelled.txt                                      the groups without a label
A second start continues an interrupted run.
"""
import sys, os, subprocess
out, nproc, nn, limit = os.path.abspath(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]); files = sys.argv[5:]
os.makedirs(out, exist_ok=True); gap = os.environ.get("FSGAP", ";../../../gap")
allf = os.path.join(out, "all.txt"); rows = []; seen = {}
for f in files:
    for l in open(f):
        p = l.rstrip("\n").split(";")
        if p[0] == "P":
            if p[4] == "reject": continue
            name, code = "%s_%s_%s%s" % (p[1], p[2], p[3], "_b" if p[4] == "typeb" else ""), p[10]
        elif p[0] in ("D", "T") or len(p) < 2: continue
        else: name, code = p[0], p[-1]
        if code in seen: rows[seen[code]][2].append(name)
        else: seen[code] = len(rows); rows.append([name, code, [name]])
text = "".join("%s;%s\n" % (r[0], r[1]) for r in rows)
if not (os.path.exists(allf) and open(allf).read() == text):
    if os.path.exists(allf): sys.exit("all.txt exists already with other contents: take a new directory")
    open(allf, "w").write(text)
procs = []
for i in range(nproc):
    g = os.path.join(out, "lab_%d.g" % i)
    open(g, "w").write('INFILE := "%s";; OUT := "%s/lab_%d.txt";; NN := %d;; LIMIT := %d;; MODD := %d;; RESD := %d;;\nRead( "labels.g" );\n' % (allf, out, i, nn, limit, nproc, i))
    log = open(os.path.join(out, "lab_%d.log" % i), "w")
    procs.append(subprocess.Popen(["gap", "-q", "-b", "-o", "3g", "-l", gap, g], stdin=subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True))
for p in procs: p.wait()
lab = {}
for i in range(nproc):
    if "CHUNKEND" not in open(os.path.join(out, "lab_%d.log" % i)).read(): sys.exit("lab_%d has not finished; start again" % i)
    for l in open(os.path.join(out, "lab_%d.txt" % i)):
        p = l.rstrip("\n").split(";"); lab[int(p[0])] = p[2]
assert len(lab) == len(rows), (len(lab), len(rows))
cl = {}; order = []
for k, r in enumerate(rows, 1):
    key = lab[k] if lab[k] != "fail" else "fail%d" % k
    if key not in cl: cl[key] = [r[0], r[1], 0]; order.append(key)
    cl[key][2] += len(r[2])
with open(os.path.join(out, "classes.txt"), "w") as f:
    for key in order: f.write("%s;%d;%s\n" % (cl[key][0], cl[key][2], cl[key][1]))
with open(os.path.join(out, "unlabelled.txt"), "w") as f:
    for key in order:
        if key.startswith("fail"): f.write("%s;%s\n" % (cl[key][0], cl[key][1]))
print("lines %d, different codes %d, labels %d, groups without a label %d" % (sum(len(r[2]) for r in rows), len(rows), len([k for k in order if not k.startswith("fail")]), len([k for k in order if k.startswith("fail")])))
