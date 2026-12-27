#!/usr/bin/env python3
"""Run enum58.g for a list of parents in parts, with a watchdog: a GAP process that writes no line to its log for WAIT seconds is stopped and
the remaining parents are started again with the next random seed.  A parent that fails TRIES times is reported as FAILED.
usage: run_enum58.py K ids.txt outprefix orb58 WORKER NWORKERS [WAIT] [MODES]"""
import subprocess, sys, os, time
K, idf, pre, orb, w, nw = int(sys.argv[1]), sys.argv[2], sys.argv[3], sys.argv[4], int(sys.argv[5]), int(sys.argv[6])
WAIT = int(sys.argv[7]) if len(sys.argv) > 7 else 60
MODES = sys.argv[8] if len(sys.argv) > 8 else '"A","B"'
here = os.path.dirname(os.path.abspath(__file__))
ids = [int(x) for x in open(idf).read().replace('\n', ',').split(',') if x.strip()][w::nw]
out, log = f"{pre}_{w}.txt", f"{pre}_{w}.log"
tries = {}; seed = 1
def done():
    d = set()
    if os.path.exists(log):
        for l in open(log):
            if l.startswith("DONE "): d.add(int(l.split()[2]))
    return d
while True:
    d = done(); todo = [i for i in ids if i not in d and tries.get(i, 0) < 5]
    if not todo: break
    size0 = os.path.getsize(log) if os.path.exists(log) else 0; last = time.time()
    p = subprocess.Popen(["gap", "-q", "-b", "-o", "3g", "-l", ";../../../gap", "-c",
        f'KK := {K}; IDS := {todo[:200]}; MODES := [ {MODES} ]; OUTFI := "{out}"; LOGFI := "{log}"; G58_ORB := "{orb}"; TL := 10^9; SEED := {seed};', "enum58.g"],
        cwd=here, stdin=subprocess.DEVNULL, stdout=open(f"{pre}_{w}.run", "a"), stderr=subprocess.STDOUT, start_new_session=True)
    while p.poll() is None:
        time.sleep(1); s = os.path.getsize(log) if os.path.exists(log) else 0
        if s != size0: size0 = s; last = time.time()
        if time.time() - last > WAIT:
            os.killpg(p.pid, 9); p.wait(); break
    d2 = done(); rest = [i for i in todo[:200] if i not in d2]
    if rest: tries[rest[0]] = tries.get(rest[0], 0) + 1; seed += 1
f = [i for i in ids if i not in done()]
open(f"{pre}_{w}.end", "w").write("FAILED " + str(f) + "\n" if f else "COMPLETE\n")
