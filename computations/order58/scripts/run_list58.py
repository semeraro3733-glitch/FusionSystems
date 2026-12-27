#!/usr/bin/env python3
"""Run one stage for a list of groups of order 5^8 on several cores, with a watchdog; resumable (start the same command again).
usage (in the directory order58/scripts):   python3 run_list58.py STAGE LIST OUT NPROC [WAIT] [BFIRST BLAST]
  STAGE = al   LIST = entries of enum58.g (the file LIST.al is needed); OUT = the surviving entries, "S;<entry>;<candidates>".  Only the blocks BFIRST .. BLAST of 50 lines
               (counted from 0) are treated if these numbers are given;
  STAGE = 1a   LIST = the output of the stage al (or entries); OUT = one line per group, "<id>;<status>;<pass>;<ms>;<reason, or invariants and candidates>";
  STAGE = 1n   the stage 1a followed by the rules (N1)-(N10) of natural.g; LIST as for 1a, or the output of the stage 1a (its survivors are treated); OUT as for 1a;
  STAGE = 1b   LIST = the output of the stage 1a or 1n; OUT = one line per survivor, "<id>;<status>;...;<ms>".
Worker w writes OUT.w; a worker that writes nothing for WAIT seconds (default 900) is stopped and started again, and the group gets a line "<id>;timeout;.." (1a, 1n: at once,
1b: after three attempts).  At the end the parts are joined to OUT in the order of LIST, and OUT.report is written and printed (counts, and a hash of the lines without times)."""
import subprocess, sys, os, time, hashlib
here = os.path.dirname(os.path.abspath(__file__)); stage, lst, out, nproc = sys.argv[1], os.path.abspath(sys.argv[2]), os.path.abspath(sys.argv[3]), int(sys.argv[4])
WAIT = int(sys.argv[5]) if len(sys.argv) > 5 else 900; B = (int(sys.argv[6]), int(sys.argv[7])) if len(sys.argv) > 7 else None
script = {'al': 'run_altest58.g', '1a': 'run_stage1a58.g', '1n': 'run_stage1n58.g', '1b': 'run_stage1b58.g'}[stage]; one = stage in ('1a', '1n')
def rd(f): return [l.rstrip('\n') for l in open(f) if l.endswith('\n') and l != '\n'] if os.path.exists(f) else []
def gid(l): w = l.split(';'); return f'{w[0]}.{w[1]}.{w[7]}'
L = rd(lst); fi = lst
if stage == '1n' and L and L[0].split(';')[1:2] in (['survive'], ['reject'], ['timeout'], ['error']): ids = [l.split(';')[0] for l in L if l.split(';')[1:2] == ['survive']]
elif one:
    if L and L[0].startswith('S;'): L = [';'.join(l.split(';')[1:9]) for l in L if l.startswith('S;')]
    fi = out + '.list'; open(fi, 'w').write(''.join(l + '\n' for l in L)); ids = [gid(l) for l in L]
elif stage == '1b': ids = [l.split(';')[0] for l in L if l.split(';')[1:2] == ['survive']]
else: nb = (len(L) + 49)//50; B = B or (0, nb-1); ids = list(range(B[0], min(B[1], nb-1)+1))
part = lambda w: f'{out}.{w}'
def finished(w):
    if stage == 'al': return {int(l.split(';')[1]) for l in rd(part(w)) if l.startswith('P;')}
    return {l.split(';')[0] for l in rd(part(w)) if l != 'END'}
def todo(w):
    d = finished(w)
    if stage == 'al': return [b for b in ids if b % nproc == w and b not in d]
    return [x for i, x in enumerate(ids, 1) if i % nproc == w and x not in d]
def start(w):
    v = f'FI := "{fi}"; OUTFI := "{part(w)}"; WORKER := {w}; NWORKERS := {nproc};' + (f' BFIRST := {B[0]}; BLAST := {B[1]};' if stage == 'al' else '')
    return subprocess.Popen(['gap', '-q', '-b', '-o', '3500m', '-l', ';../../../gap', '-c', v, script], cwd=here, stdin=subprocess.DEVNULL, stdout=open(part(w) + '.run', 'a'), stderr=subprocess.STDOUT, start_new_session=True)
size = lambda w: os.path.getsize(part(w)) if os.path.exists(part(w)) else 0
procs = {w: start(w) for w in range(nproc) if todo(w)}; seen = {w: (size(w), time.time()) for w in procs}; fails = {}; failed = []
while procs:
    time.sleep(1)
    for w in list(procs):
        p = procs[w]; s = size(w); slow = False
        if s != seen[w][0]: seen[w] = (s, time.time())
        dead = p.poll() is not None
        if not dead and time.time() - seen[w][1] > WAIT: os.killpg(p.pid, 9); p.wait(); dead = slow = True
        if not dead: continue
        t = todo(w)
        if not t: del procs[w]; continue
        cur = open(part(w) + '.cur').read().split()[0] if one and os.path.exists(part(w) + '.cur') else t[0]; fails[cur] = fails.get(cur, 0) + 1
        if one and cur in t and (slow or fails[cur] >= 2): open(part(w), 'a').write(f'{cur};timeout;0;0;stopped after {WAIT} s or two crashes\n')
        if stage == 'al' and fails[cur] >= 3: failed.append(cur); del procs[w]; continue
        procs[w] = start(w); seen[w] = (size(w), time.time())
if stage == 'al':
    S = {l for w in range(nproc) for l in rd(part(w)) if l.startswith('S;')}; key = {l: i for i, l in enumerate(L)}
    J = sorted(S, key=lambda l: key[';'.join(l.split(';')[1:9])]); d = set().union(*[finished(w) for w in range(nproc)]); miss = [b for b in ids if b not in d]
    n = sum(min(50, len(L)-50*b) for b in ids if b in d); core = J; head = f'blocks {B[0]}..{B[1]} entries={n} survive={len(J)} missing_blocks={miss}'
else:
    D = {l.split(';')[0]: l for w in range(nproc) for l in rd(part(w)) if l != 'END'}; J = [D[x] for x in ids if x in D]; miss = [x for x in ids if x not in D]
    core = [';'.join(l.split(';')[:3] + l.split(';')[4:]) if one else l.rsplit(';', 1)[0] for l in J]; st = [l.split(';')[1] for l in J]
    head = f'groups={len(J)} ' + ' '.join(f'{x}={st.count(x)}' for x in sorted(set(st))) + f' missing={len(miss)}'
open(out, 'w').write(''.join(l + '\n' for l in J)); h = hashlib.sha256(''.join(l + '\n' for l in core).encode()).hexdigest()[:16]
rep = f'ORDER58 {stage} {os.path.basename(lst)} {head} hash={h}\n'; open(out + '.report', 'w').write(rep); print(rep, end='')
