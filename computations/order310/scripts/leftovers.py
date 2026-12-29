#!/usr/bin/env python3
"""leftovers.py OUTDIR NPROC FILE [FILE ...] [name=X] [nn=10] [upto=2] [limit=3000] [limit1=1200] [chunk=4] [chunk1=20] [pay=300] [lab=300] [reopen]

Works through the groups S that are left by the filters, the cheapest step first.  Start it in computations/order310/scripts.
FILES: outputs of run_items.g (the lines "P;<type>;<D>;<item>;survive|typeb;...;<code>;<exponents>" are used), or files with lines <name>;...;<code of S>.
    1  the different codes                                             all.txt     <name>;<code>        copies.txt   <line number>;<all names with this code>
    2  Stages 1a and 1c for all of them (run_stages.py)                run/result.txt
    3  invariants (GEN_Fp, program fps.g) of the groups that are left  left.txt    <line number in all.txt>;<left|open>;<code>;    fp_*.txt
       (the groups that survive 1c, and the groups that are open)
    4  Stage 2 for the first group with given invariants               first.txt
    5  labels (labels.g, at most lab seconds for one group) for the groups with equal invariants, if Stage 2 for the first one took more than pay seconds, or found
       systems, or was not finished                                    lab_in.txt, lab_*.txt
    6  Stage 2 for the others, except those with a known label         second.txt
Groups with different invariants are not isomorphic, groups with equal labels are isomorphic.  Without labels Stage 2 is done for every group; for many groups of order
3^10 a label takes longer than Stage 2, or the program pq cannot compute it.  pay=0: labels for all groups with equal invariants;  lab=0: no labels.
    classes.txt   <line number>;<name>;<number of codes>;<reason>;<names of the other codes>      the groups that went to Stage 2
OUTDIR/summary.txt:  one line
    <name>;<files>;<pairs>;<survive>;<typeb>;<codes>;<rejected 1a>;<rejected 1c>;<Stage 2 done>;<open>;<groups with systems>;<systems>;<left after 1c>;<copies by label>
and the lines  SYSTEMS;...,  OPEN;...,  NOTE;...
upto=1c      only the steps 1 and 2      limit, chunk: for Stage 2, limit1, chunk1: for Stages 1a and 1c (see run_stages.py)      reopen: the open groups are tried again
A second start with the same files continues an interrupted run.
"""
import sys, os, subprocess, collections
args = [a for a in sys.argv[1:] if "=" not in a and a != "reopen"]; opt = dict(a.split("=", 1) for a in sys.argv[1:] if "=" in a); reopen = "reopen" in sys.argv[1:]
unknown = set(opt) - {"name", "nn", "upto", "limit", "limit1", "chunk", "chunk1", "lab", "pay"}
if unknown or len(args) < 3 or opt.get("upto", "2") not in ("2", "1c"): sys.exit(__doc__)
out, nproc, files = os.path.abspath(args[0]), int(args[1]), [os.path.abspath(f) for f in args[2:]]; nn = opt.get("nn", "10"); gap = os.environ.get("FSGAP", ";../../../gap")
os.makedirs(out, exist_ok=True); F = lambda n: os.path.join(out, n)
def write(n, t):
    with open(F(n) + ".new", "w") as f: f.write(t)
    os.replace(F(n) + ".new", F(n))
def lines(n): return [l.rstrip("\n") for l in open(n) if l.strip()]
# 1. the different codes
rows, seen, num, pairs = [], {}, collections.Counter(), 0
for f in files:
    for l in lines(f):
        p = l.split(";")
        if p[0] == "P":
            num[p[4]] += 1
            if p[4] not in ("survive", "typeb"): continue
            name, code = "%s_%s_%s%s" % (p[1], p[2], p[3], "_b" if p[4] == "typeb" else ""), p[10]
        elif p[0] in ("D", "T") or len(p) < 2: pairs += int(p[4]) if p[0] == "D" else 0; continue
        else: name, code = p[0], p[-1]
        if code in seen: rows[seen[code]][2].append(name)
        else: seen[code] = len(rows); rows.append([name, code, [name]])
text = "".join("%s;%s\n" % (r[0], r[1]) for r in rows)
if os.path.exists(F("all.txt")) and open(F("all.txt")).read() != text: sys.exit("all.txt exists already with other contents: take a new directory")
write("all.txt", text); write("copies.txt", "".join("%d;%s\n" % (k, ",".join(r[2])) for k, r in enumerate(rows, 1) if len(r[2]) > 1))
def stages(st, limit, chunk, *more):
    r = subprocess.run([sys.executable, "-B", "run_stages.py", F("all.txt"), F("run"), str(nproc), "stages=" + st, "limit=" + limit, "chunk=" + chunk, "nn=" + nn, *more])
    if r.returncode: sys.exit("run_stages.py stopped")
def results():                    # line number -> list of its result lines
    R = collections.defaultdict(list)
    for l in lines(F("run/result.txt")):
        p = l.split(";")
        if len(p) > 4: R[int(p[1])].append(p)
    return R
def state(rs):                    # the last decision for a group;  an "open" is overruled by a later line (reopen)
    if any(p[0] == "2" and p[4] in ("done", "incomplete") for p in rs): return "2"
    for p in reversed(rs):
        if p[4] == "reject": return p[0]
        if p[4] == "open": return "open"
    return "left"
def programs(kind, n, **var):     # one GAP process (in its own session) for each residue class of the lines of the file INFILE
    if n == 0: return []
    ps = []; m = min(nproc, n)
    for i in range(m):
        g = F("%s_%d.g" % (kind[0], i)); v = dict(OUT='"%s"' % F("%s_%d.txt" % (kind[0], i)), NN=nn, MODD=m, RESD=i, **var)
        with open(g, "w") as f: f.write("".join("%s := %s;;\n" % x for x in v.items()) + 'Read( "%s" );\n' % kind[1])
        log = open(F("%s_%d.log" % (kind[0], i)), "w")
        ps.append(subprocess.Popen(["gap", "-q", "-b", "-o", "3g", "-l", gap, g], stdin=subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True))
    for p in ps: p.wait()
    r = {}
    for i in range(m):
        if "CHUNKEND" not in open(F("%s_%d.log" % (kind[0], i)), errors="replace").read(): sys.exit("%s_%d has not finished (see its log); start again" % (kind[0], i))
        for l in lines(F("%s_%d.txt" % (kind[0], i))):
            p = l.split(";"); r[p[1]] = p[-1]
    return r
# 2. Stages 1a and 1c for all codes
if not os.path.exists(F("left.txt")):
    stages("1a,1c", opt.get("limit1", "1200"), opt.get("chunk1", "20")); R = results()
    write("left.txt", "".join("%d;%s;%s\n" % (k, state(R[k]), rows[k - 1][1]) for k in range(1, len(rows) + 1) if state(R[k]) in ("left", "open")))
L = [l.split(";") for l in lines(F("left.txt"))]; left = [int(l[0]) for l in L]; wasopen = {int(l[0]) for l in L if l[1] == "open"}
lab, fp, byfp, rep, label = {}, {}, collections.OrderedDict(), [], lambda k: lab.get(str(k), "fail")
def stage2(n, todo):
    write(n, "".join("%d;%s\n" % (k, rows[k - 1][0]) for k in todo))
    if todo: stages("1a,1c,2", opt.get("limit", "3000"), opt.get("chunk", "4"), "only=" + F(n), *(["reopen"] if reopen else []))
def second(rs):                   # the last line of Stage 2:  [ status, systems, seconds ]  or None
    p = [p for p in rs if p[0] == "2" and p[4] in ("done", "incomplete")]
    return (p[-1][4], int(p[-1][5]), int(p[-1][7]) / 1000) if p else None
if opt.get("upto", "2") == "2" and left:
    # 3. invariants      4. Stage 2 for the first group of each class (one that is not open, if there is one)
    fp = programs(("fp", "fps.g"), len(left), INFILE='"%s"' % F("left.txt"))
    for k in left: byfp.setdefault(fp[str(k)], []).append(k)
    for v in byfp.values(): v.sort(key=lambda k: (k in wasopen, k))
    rep = [v[0] for v in byfp.values()]; stage2("first.txt", rep); R = results()
    # 5. labels where they pay
    def pays(v): r = second(R[v[0]]); return len(v) > 1 and (r is None or r[0] != "done" or r[1] > 0 or r[2] >= float(opt.get("pay", "300")))
    if opt.get("lab", "300") != "0":
        need = [k for v in byfp.values() if pays(v) for k in v]
        write("lab_in.txt", "".join("%d;%s\n" % (k, rows[k - 1][1]) for k in need))
        lab = programs(("lab", "labels.g"), len(need), INFILE='"%s"' % F("lab_in.txt"), LIMIT=opt.get("lab", "300"))
    # 6. Stage 2 for the others
    more = []
    for v in byfp.values():
        have = {label(v[0])}
        for k in v[1:]:
            if label(k) == "fail" or label(k) not in have: more.append(k); have.add(label(k))
    stage2("second.txt", more); rep = sorted(rep + more)
# the summary
R = results(); st = {k: state(R[k]) for k in range(1, len(rows) + 1)}; copies = {k: [] for k in rep}; ncopies = 0; sysl = []; opn = []; note = []; cl = ""
for v in byfp.values():
    for k in v:
        if k not in copies: copies[next(j for j in v if j in copies and label(j) == label(k))].append(k); ncopies += 1
for k in rep:
    v = byfp[fp[str(k)]]; r = second(R[k]); o = [x for j in [k] + copies[k] for x in rows[j - 1][2]][1:]
    why = "no other group with these invariants" if len(v) == 1 else "label" if label(k) != "fail" else "equal invariants, no label: " + ",".join(rows[j - 1][0] for j in v if j != k)
    cl += "%d;%s;%d;%s;%s\n" % (k, rows[k - 1][0], 1 + len(copies[k]), why, ",".join(rows[j - 1][0] for j in copies[k]))
    if r and r[0] == "incomplete": note.append("NOTE;%s;number %d;the enumeration is INCOMPLETE" % (rows[k - 1][0], k))
    if r and r[1] > 0:
        sysl.append(r[1]); note.append("SYSTEMS;%s;number %d;%d systems;%s;other names: %s" % (rows[k - 1][0], k, r[1], rows[k - 1][1], ",".join(o) or "-"))
        if why.startswith("equal"): note.append("NOTE;%s;number %d;%s" % (rows[k - 1][0], k, why))
write("classes.txt", cl)
for k in (rep if rep else left):
    if st[k] in ("open", "left"): opn.append(k); note.append("OPEN;%s;number %d;%s;%s" % (rows[k - 1][0], k, ":".join((R[k] or [["not started"]])[-1])[:200], rows[k - 1][1]))
v = collections.Counter(st.values())
s = [opt.get("name", os.path.basename(out)), len(files), pairs, num["survive"], num["typeb"], len(rows), v["1a"], v["1c"], v["2"], len(opn), len(sysl), sum(sysl), len(left), ncopies]
write("summary.txt", ";".join(map(str, s)) + "\n" + "".join(x + "\n" for x in note)); print(open(F("summary.txt")).read(), end="")
assert len(rows) == v["1a"] + v["1c"] + v["2"] + len(opn) + ncopies, "the numbers do not add up"
