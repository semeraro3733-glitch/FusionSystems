#!/usr/bin/env python3
"""Stage 1a for the groups SmallGroup(7^7, id), id = FIRST .. LAST, on NPROC cores (resumable: start the same command again).
usage: python3 run_stage1a.py FIRST LAST NPROC [WAIT]        (in the directory order77/scripts)
Every process writes data/stage1a/<FIRST>_<LAST>_<w>.txt.  A process that writes no line for WAIT seconds (default 900) is stopped, the group it was working on gets the line
"id;timeout;0;stopped after WAIT s;0", and the process is started again.  At the end the parts are checked and joined to data/stage1a/<FIRST>_<LAST>.txt, and
data/stage1a/<FIRST>_<LAST>.report is written (see ../HELPERS.md)."""
import subprocess, sys, os, time, hashlib
here = os.path.dirname(os.path.abspath(__file__)); first, last, nproc = map(int, sys.argv[1:4]); WAIT = int(sys.argv[4]) if len(sys.argv) > 4 else 900
out = os.path.join(here, '..', 'data', 'stage1a'); os.makedirs(out, exist_ok=True); base = os.path.join(out, f'{first}_{last}')
def fn(w): return f'{base}_{w}.txt'
def lines(f): return [l.rstrip('\n') for l in open(f) if l.count(';') >= 3 and l.endswith('\n')] if os.path.exists(f) else []
def todo(w): d = {int(l.split(';')[0]) for l in lines(fn(w))}; return [i for i in range(first, last+1) if i % nproc == w and i not in d]
def start(w):
    return subprocess.Popen(['gap', '-q', '-b', '-o', '3g', '-l', ';../../../gap', '-c', f'FIRST := {first}; LAST := {last}; W := {w}; NW := {nproc}; OUTFI := "{fn(w)}";', 'stage1a.g'],
        cwd=here, stdin=subprocess.DEVNULL, stdout=open(f'{base}_{w}.run', 'a'), stderr=subprocess.STDOUT, start_new_session=True)
def size(w): return os.path.getsize(fn(w)) if os.path.exists(fn(w)) else 0
procs = {w: start(w) for w in range(nproc) if todo(w)}; seen = {w: (size(w), time.time()) for w in procs}; fails = {}
while procs:
    time.sleep(2)
    for w in list(procs):
        p = procs[w]; s = size(w)
        if s != seen[w][0]: seen[w] = (s, time.time())
        dead = p.poll() is not None
        if not dead and time.time() - seen[w][1] > WAIT: os.killpg(p.pid, 9); p.wait(); dead = True
        if not dead: continue
        t = todo(w)
        if not t: del procs[w]; continue
        cur = int(open(fn(w) + '.cur').read().split()[0]) if os.path.exists(fn(w) + '.cur') else t[0]
        fails[cur] = fails.get(cur, 0) + 1
        slow = time.time() - seen[w][1] > WAIT
        if cur in t and (slow or fails[cur] >= 2): open(fn(w), 'a').write(f'{cur};timeout;0;stopped after {WAIT} s or two crashes;0\n')
        procs[w] = start(w); seen[w] = (size(w), time.time())
L = sorted({int(l.split(';')[0]): l for w in range(nproc) for l in lines(fn(w))}.items())
assert [i for i, l in L] == list(range(first, last+1)), 'groups are missing'
open(base + '.txt', 'w').write(''.join(l + '\n' for i, l in L))
def ranges(v):
    r = []
    for i in v:
        if r and r[-1][1] == i-1: r[-1][1] = i
        else: r.append([i, i])
    return ','.join(str(a) if a == b else f'{a}-{b}' for a, b in r) or '-'
S = [i for i, l in L if l.split(';')[1] == 'survive']; E = [i for i, l in L if l.split(';')[1] in ('error', 'timeout')]
# the hash of the lines without the time
h = hashlib.sha256(''.join(l.rsplit(';', 1)[0] + '\n' for i, l in L).encode()).hexdigest()[:16]
ps = [sum(1 for i, l in L if l.split(';')[1] == 'reject' and l.split(';')[2] == str(k)) for k in (0, 1, 2)]
rep = f'ORDER77 1a {first} {last} n={len(L)} rejected={ps[0]}+{ps[1]}+{ps[2]} survive={len(S)} problems={len(E)} hash={h}\nS {ranges(S)}\nE {ranges(E)}\n'
rep += f'END sha={hashlib.sha256(rep.encode()).hexdigest()[:16]}\n'; open(base + '.report', 'w').write(rep); print(rep)
