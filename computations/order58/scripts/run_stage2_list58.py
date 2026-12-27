#!/usr/bin/env python3
"""Stage 2 (run_stage2_58.g) for the survivors of Stage 1b, one GAP process per group, on several cores; resumable (start the same command again).
usage (in the directory order58/scripts):   python3 run_stage2_list58.py LIST DIR NPROC [LIMIT] [MEM]
  LIST = the output of Stage 1b (lines "<id>;survive;..." are used), or a file with one id per line;  DIR = directory of the results (DIR/logs, DIR/data/systems are made);
  LIMIT = seconds of wall time per group (default 1800);  MEM = memory limit of GAP (default 3g).
Every finished group has the file DIR/logs/stage2_<id>_result.log: "<id>;<number of systems>;<ms>;<descriptions>".  A group that was stopped or crashed is listed in
DIR/open.txt with the reason; its checkpoint is kept, and a new start (with a larger LIMIT) continues it.  At the end DIR/report.txt is written and printed."""
import subprocess, sys, os, time, hashlib
here = os.path.dirname(os.path.abspath(__file__)); lst, d, nproc = sys.argv[1], os.path.abspath(sys.argv[2]), int(sys.argv[3])
LIMIT = int(sys.argv[4]) if len(sys.argv) > 4 else 1800; MEM = sys.argv[5] if len(sys.argv) > 5 else '3g'
os.makedirs(d + '/logs', exist_ok=True); os.makedirs(d + '/data/systems', exist_ok=True)
L = [l.strip() for l in open(lst) if l.strip() and l.strip() != 'END']; ids = []
for l in L:
    w = l.split(';')
    if (len(w) == 1 or w[1] == 'survive') and w[0] not in ids: ids.append(w[0])
res = lambda i: f'{d}/logs/stage2_{i}_result.log'
def done(i): return os.path.exists(res(i)) and open(res(i)).read().endswith('\n')
queue = [i for i in ids if not done(i)]; run = {}; opened = []
def start(i):
    v = f'ID := "{i}"; DIR := "{d}";'
    return subprocess.Popen(['gap', '-q', '-b', '-o', MEM, '-l', ';../../../gap', '-c', v, 'run_stage2_58.g'], cwd=here, stdin=subprocess.DEVNULL, stdout=open(f'{d}/logs/stage2_{i}.run', 'w'), stderr=subprocess.STDOUT, start_new_session=True)
while queue or run:
    while queue and len(run) < nproc: i = queue.pop(0); run[i] = (start(i), time.time())
    time.sleep(0.5)
    for i, (p, t) in list(run.items()):
        if p.poll() is None and time.time() - t > LIMIT: os.killpg(p.pid, 9); p.wait(); opened.append(f'{i};stopped after {LIMIT} s'); del run[i]
        elif p.poll() is not None:
            if not done(i): opened.append(f'{i};no result, exit code {p.returncode}')
            del run[i]
open(d + '/open.txt', 'w').write(''.join(x + '\n' for x in opened))
R = [open(res(i)).read().strip() for i in ids if done(i)]; core = [';'.join(r.split(';')[:2] + r.split(';')[3:]) for r in R]; n = [int(r.split(';')[1]) for r in R]
rep = f'ORDER58 stage2 {os.path.basename(lst)} groups={len(ids)} finished={len(R)} with_systems={sum(x > 0 for x in n)} systems={sum(n)} open={len(opened)} hash={hashlib.sha256(chr(10).join(core).encode()).hexdigest()[:16]}\n'
rep += ''.join(r + '\n' for r in R if r.split(';')[1] != '0') + ''.join('OPEN ' + x + '\n' for x in opened); open(d + '/report.txt', 'w').write(rep); print(rep, end='')
