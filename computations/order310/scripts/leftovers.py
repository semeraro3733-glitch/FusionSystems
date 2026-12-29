#!/usr/bin/env python3
"""leftovers.py OUTDIR NPROC FILE [FILE ...] [name=X] [nn=10] [upto=2] [iso=60] [known=FILE,...] [limit=3000] [limit1=1200] [chunk=4] [chunk1=20] [reopen]

Works through the groups S that are left by the filters:  first the isomorphism classes, then the three stages for one group of each class.
Start it in computations/order310/scripts.
FILES: outputs of run_items.g (the lines "P;<type>;<D>;<item>;survive|typeb;...;<code>;<exponents>" are used), or files with lines <name>;...;<code of S>.
    1  the different codes                                                         all.txt     <name>;<code>        copies.txt   <line number>;<all names with this code>
    2  invariants (GEN_Fp, program fps.g)                                          fp_*.txt
    3  isomorphism tests (iso.g, at most iso seconds for a pair) for the groups with equal invariants       iso_in.txt, iso_*.txt, first.txt (one group of each class)
    4  Stages 1a and 1c for one group of each class (run_stages.py)                run/result.txt
    5  Stage 2 for those that are left                                             second.txt, run/result.txt
Groups with different invariants are not isomorphic.  Two groups are only taken as isomorphic if an isomorphism was found (iso.g);  so an error in the test, or a pair without
an answer, can only have the effect that two isomorphic groups are both treated.   iso=0: no tests, every group is treated.
known=FILE,...  files known.txt of earlier runs:  a group isomorphic to a group there is not treated again
    known.txt     <name>;<1a|1c|done|incomplete|open>;<systems>;<invariants>;<code>      the groups treated in this run (1a, 1c: rejected in this stage)
    classes.txt   <line number>;<name>;<number of codes>;<names of the other codes>      the same groups with their copies
OUTDIR/summary.txt:  one line
    <name>;<files>;<pairs>;<survive>;<typeb>;<codes>;<isomorphic to a known group>;<groups treated>;<rejected 1a>;<rejected 1c>;<Stage 2 done>;<open>;<groups with systems>;<systems>
and the lines  SYSTEMS;...,  OPEN;...,  KNOWN;... (copies of known groups with systems),  NOTE;...
upto=iso, upto=1c: only the steps up to 3, 4      limit, chunk: for Stage 2, limit1, chunk1: for Stages 1a and 1c (see run_stages.py)      reopen: the open groups are tried again
A second start with the same files continues an interrupted run.  Results that are already in run/result.txt (for groups with these line numbers) are used.
"""
import sys, os, subprocess, collections
args = [a for a in sys.argv[1:] if "=" not in a and a != "reopen"]; opt = dict(a.split("=", 1) for a in sys.argv[1:] if "=" in a); reopen = "reopen" in sys.argv[1:]
unknown = set(opt) - {"name", "nn", "upto", "limit", "limit1", "chunk", "chunk1", "iso", "known"}; upto = opt.get("upto", "2")
if unknown or len(args) < 3 or upto not in ("2", "1c", "iso"): sys.exit(__doc__)
out, nproc, files = os.path.abspath(args[0]), int(args[1]), [os.path.abspath(f) for f in args[2:]]; nn = opt.get("nn", "10"); gap = os.environ.get("FSGAP", ";../../../gap")
os.makedirs(out + "/run", exist_ok=True); F = lambda n: os.path.join(out, n)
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
text = "".join("%s;%s\n" % (r[0], r[1]) for r in rows); N = len(rows)
if os.path.exists(F("all.txt")) and open(F("all.txt")).read() != text: sys.exit("all.txt exists already with other contents: take a new directory")
write("all.txt", text); write("copies.txt", "".join("%d;%s\n" % (k, ",".join(r[2])) for k, r in enumerate(rows, 1) if len(r[2]) > 1))
def stages(st, limit, chunk, only, *more):
    r = subprocess.run([sys.executable, "-B", "run_stages.py", F("all.txt"), F("run"), str(nproc), "stages=" + st, "limit=" + limit, "chunk=" + chunk, "nn=" + nn, "only=" + F(only), *more])
    if r.returncode: sys.exit("run_stages.py stopped")
def results():                    # line number -> list of its result lines
    R = collections.defaultdict(list)
    if os.path.exists(F("run/result.txt")):
        for l in lines(F("run/result.txt")):
            p = l.split(";")
            if len(p) > 4: R[int(p[1])].append(p)
    return R
def state(rs):                    # the last decision for a group:  1a, 1c (rejected), left (after 1c), 2 (Stage 2 finished), open, new;  an "open" is overruled by a later line (reopen)
    if any(p[0] == "2" and p[4] in ("done", "incomplete") for p in rs): return "2"
    for p in reversed(rs):
        if p[4] == "reject": return p[0]
        if p[4] == "open": return "open"
    return "left" if any(p[0] == "1c" for p in rs) else "new"
def programs(kind, n, **var):     # one GAP process (in its own session) for each residue class of the lines (or classes) of the file INFILE
    if n == 0: return {}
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
    for f in sorted(os.listdir(out)):
        if f.startswith(kind[0] + "_") and f.endswith(".txt") and f[len(kind[0]) + 1:-4].isdigit():
            for l in lines(F(f)): p = l.split(";"); r[p[1]] = p[-1]
    return r
def second(rs):                   # the last line of Stage 2:  [ status, systems, seconds ]  or None
    p = [p for p in rs if p[0] == "2" and p[4] in ("done", "incomplete")]
    return (p[-1][4], int(p[-1][5]), int(p[-1][7]) / 1000) if p else None
# 2. invariants      3. isomorphism tests
write("fp_in.txt", "".join("%d;%s\n" % (k, r[1]) for k, r in enumerate(rows, 1)))
fp = programs(("fp", "fps.g"), N, INFILE='"%s"' % F("fp_in.txt")); assert len(fp) == N, "invariants are missing"
old = [l.split(";") for f in opt.get("known", "").split(",") if f for l in lines(f)]; kn = collections.defaultdict(list); byfp = collections.OrderedDict(); iso = {}
for i, p in enumerate(old):
    if p[1] in ("1a", "1c", "done"): kn[p[3]].append(i)
for k in range(1, N + 1): byfp.setdefault(fp[str(k)], []).append(k)
if opt.get("iso", "60") != "0" and N:
    if not os.path.exists(F("iso_in.txt")):         # (the groups that have results already come first)
        R = results(); t = ""; c = 0
        for f, v in byfp.items():
            l = [("K%d" % i, old[i][4]) for i in kn[f]] + [(str(k), rows[k - 1][1]) for k in sorted(v, key=lambda k: (state(R[k]) in ("new", "open"), k))]
            if len(l) > 1: c += 1; t += "".join("%s;%d;%s\n" % (k, c, code) for k, code in l)
        write("iso_in.txt", t)
    iso = programs(("iso", "iso.g"), len({l.split(";")[1] for l in lines(F("iso_in.txt"))}), INFILE='"%s"' % F("iso_in.txt"), LIMIT=opt.get("iso", "60"))
first = lambda k: iso.get(str(k), str(k))            # the first group isomorphic to the group k (as a string; "K<n>": the n-th known group)
rep = [k for k in range(1, N + 1) if first(k) == str(k)]; copies = {k: [] for k in rep}; ncopies = nknown = 0; note = []
for k in range(1, N + 1):
    r = first(k)
    if r[0] == "K":
        nknown += 1; q = old[int(r[1:])]
        if q[2] not in ("-", "0"): note.append("KNOWN;%s;number %d;isomorphic to %s;%s systems" % (rows[k - 1][0], k, q[0], q[2]))
    elif r != str(k): copies[int(r)].append(k); ncopies += 1
write("first.txt", "".join("%d;%s\n" % (k, rows[k - 1][0]) for k in rep))
# 4. Stages 1a and 1c      5. Stage 2
if upto != "iso" and rep:
    stages("1a,1c", opt.get("limit1", "1200"), opt.get("chunk1", "20"), "first.txt", *(["reopen"] if reopen else [])); R = results()
    if upto == "2":
        left = [k for k in rep if state(R[k]) in ("left", "open", "2")]; write("second.txt", "".join("%d;%s\n" % (k, rows[k - 1][0]) for k in left))
        if left: stages("1a,1c,2", opt.get("limit", "3000"), opt.get("chunk", "4"), "second.txt", *(["reopen"] if reopen else []))
# the summary
R = results(); st = {k: state(R[k]) for k in rep}; sysl = []; cl = kt = ""; v = collections.Counter(st.values()); nopen = 0
for k in rep:
    r = second(R[k]); o = [x for j in [k] + copies[k] for x in rows[j - 1][2]][1:]; name = rows[k - 1][0]
    cl += "%d;%s;%d;%s\n" % (k, name, 1 + len(copies[k]), ",".join(rows[j - 1][0] for j in copies[k]))
    kt += "%s;%s;%s;%s;%s\n" % (name, r[0] if r else st[k] if st[k] in ("1a", "1c") else "open", r[1] if r else "-", fp[str(k)], rows[k - 1][1])
    if r and r[0] == "incomplete": note.append("NOTE;%s;number %d;the enumeration is INCOMPLETE" % (name, k))
    if r and r[1] > 0: sysl.append(r[1]); note.append("SYSTEMS;%s;number %d;%d systems;%s;other names: %s" % (name, k, r[1], rows[k - 1][1], ",".join(o) or "-"))
    if st[k] in ("open", "left", "new"): nopen += 1; note.append("OPEN;%s;number %d;%s;%s" % (name, k, ":".join((R[k] or [["not started"]])[-1])[:200], rows[k - 1][1]))
    d = {state(R[j]) for j in [k] + copies[k]} - {"new", "open", "left"}         # isomorphic groups that were treated separately must have the same result
    if len(d) > 1 or ("left" in {state(R[j]) for j in copies[k]} and st[k] in ("1a", "1c")): note.append("NOTE;%s;number %d;DIFFERENT RESULTS for isomorphic groups: %s" % (name, k, [(j, state(R[j])) for j in [k] + copies[k]]))
write("classes.txt", cl); write("known.txt", kt)
s = [opt.get("name", os.path.basename(out)), len(files), pairs, num["survive"], num["typeb"], N, nknown, len(rep), v["1a"], v["1c"], v["2"], nopen, len(sysl), sum(sysl)]
write("summary.txt", ";".join(map(str, s)) + "\n" + "".join(x + "\n" for x in note)); print(open(F("summary.txt")).read(), end="")
assert N == ncopies + nknown + len(rep) and len(rep) == v["1a"] + v["1c"] + v["2"] + nopen, "the numbers do not add up"
