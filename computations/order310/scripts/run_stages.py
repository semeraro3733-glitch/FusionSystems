#!/usr/bin/env python3
"""run_stages.py INFILE OUTDIR NPROC [stages=1a,1c] [limit=1200] [chunk=20] [nn=10] [only=FILE] [reopen]

Runs stages.g on the groups of INFILE (lines <name>;...;<code>) with NPROC processes; start it in computations/order310/scripts.
stages   any of 1a, 1c, 2 (2 = enumeration of the fusion systems; also 1b, 1p, see stages.g); a group goes to the next stage if it survives
limit    a group that gives no new line of output for so many seconds, or that stops GAP (memory limit), gets the line
             <stage>;<number>;<name>;<number>;open;<reason>
         and the others go on;  reopen: these groups are tried again (Stage 2 continues from its checkpoint)
chunk    number of groups for one GAP process
only     a file with line numbers of INFILE (first entry of each line before ";"): only these groups
OUTDIR/result.txt has the lines of all groups (see stages.g), a second start continues an interrupted run.
The root path of GAP is FSGAP (default ";../../../gap").
"""
import sys, os, subprocess, time, signal
inf, out, nproc = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2]), int(sys.argv[3])
opt = dict(x.split("=", 1) if "=" in x else (x, "") for x in sys.argv[4:])
unknown = set(opt) - {"stages", "limit", "chunk", "nn", "only", "reopen"}
if unknown: sys.exit("unknown options: %s" % sorted(unknown))
stages = opt.get("stages", "1a,1c").split(","); limit = int(opt.get("limit", 1200)); chunk = int(opt.get("chunk", 20)); nn = opt.get("nn", "10")
names = [l.split(";")[0] for l in open(inf) if l.strip()]
os.makedirs(out, exist_ok=True); res = os.path.join(out, "result.txt"); open(res, "a").close()
gap = os.environ.get("FSGAP", ";../../../gap"); reopen = "reopen" in opt
start_size = os.path.getsize(res)
def status():                      # done: numbers of the finished groups;  last: number -> number of its lines
    done, count, pos = set(), {}, 0
    for l in open(res):
        pos += len(l.encode())
        if not l.endswith("\n"): continue
        p = l.rstrip("\n").split(";")
        if len(p) < 5: continue
        k = int(p[1]); count[k] = count.get(k, 0) + 1
        if p[4] == "open" and reopen and pos <= start_size: continue
        if p[4] in ("reject", "open") or p[0] == stages[-1]: done.add(k)
    return done, count
def start(block, no):
    g = os.path.join(out, "job_%d.g" % no)
    with open(g, "w") as f:
        f.write('SetPrintFormattingStatus( "*stdout*", false );; SetInfoLevel( InfoWarning, 0 );;\nINFILE := "%s";; OUT := "%s";; WORK := "%s";; NN := %s;; STAGES := %s;; LINES := %s;;\nRead( "stages.g" );\n'
                % (inf, res, out, nn, str(stages).replace("'", '"'), block))
    log = open(os.path.join(out, "job_%d.log" % no), "w")
    return dict(p=subprocess.Popen(["gap", "-q", "-b", "-o", "3g", "-l", gap, g], stdin=subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True), block=block, t=time.time(), seen=-1, no=no)
done, count = status(); want = range(1, len(names) + 1)
if "only" in opt: want = sorted({int(l.split(";")[0]) for l in open(opt["only"]) if l.strip()})
todo = [i for i in want if i not in done]; total = len(todo)
run = []; no = max([0] + [int(f[4:-2]) for f in os.listdir(out) if f.startswith("job_") and f.endswith(".g")]); t0 = time.time()
while todo or run:
    while todo and len(run) < nproc:
        no += 1; run.append(start(sorted(todo[:chunk]), no)); todo = todo[chunk:]
    time.sleep(2); done, count = status(); keep = []
    for j in run:
        n = sum(count.get(i, 0) for i in j["block"])
        if n > j["seen"]: j["seen"] = n; j["t"] = time.time()
        left = [i for i in j["block"] if i not in done]; ended = j["p"].poll() is not None; reason = None
        if ended and left: reason = "GAP stopped (memory limit or error, see job_%d.log)" % j["no"]
        elif not ended and time.time() - j["t"] > limit + 30 and left: reason = "time limit %d s" % limit
        if reason:
            if not ended:
                try: os.killpg(j["p"].pid, signal.SIGKILL)
                except ProcessLookupError: pass
                j["p"].wait()
            b = left[0]; n = stages[min(count.get(b, 0), len(stages) - 1)] if not reopen else stages[-1]
            with open(res, "a") as f: f.write("%s;%d;%s;%d;open;%s\n" % (n, b, names[b - 1], b, reason))
            if left[1:]: todo = left[1:] + todo
        elif not ended: keep.append(j)
    run = keep
done, count = status()
print("groups %d, tried %d, finished %d, seconds %d" % (len(names), total, len(done), time.time() - t0))
