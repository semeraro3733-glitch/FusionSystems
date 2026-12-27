# compare the stage9b check output with the earlier results of p9 units 1 and 3 (all fields but the last, ms)
import gzip, sys, os
SP = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out')
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../..'))
def load(path, gz=False, drop_last=True):
    d = {}
    if not os.path.exists(path): return d
    f = gzip.open(path, 'rt') if gz else open(path)
    for l in f:
        l = l.rstrip('\n')
        if not l: continue
        fl = l.split(';')
        d[fl[0]] = ';'.join(fl[:-1]) if drop_last else l
    return d
s1b = load(R + '/data/stage1b/p9.txt')
tot = {}
for u in ('1', '3'):
    old = load(R + '/data/stage1a/p9/u%s.txt.gz' % u, gz=True)
    new = load(SP + '/u%s.txt' % u)
    d1 = [k for k in new if old.get(k) != new[k]]
    oc = load(R + '/data/stage1a/p9/u%s_codes.txt' % u, drop_last=False)
    nc = load(SP + '/u%s_codes.txt' % u, drop_last=False)
    d2 = [k for k in nc if oc.get(k) != nc[k]]
    # survivors among the new lines must have code lines
    surv = [k for k in new if new[k].split(';')[1] == 'survive']
    d3 = [k for k in surv if k not in nc]
    npre = load(SP + '/u%s_pre1b.txt' % u)
    d4 = [k for k in npre if s1b.get(k) != npre[k]]
    # survivors in the range that the prefilter did not reject must have a Stage 1b line here that is not a prefilter reject
    kept = [k for k in surv if k not in npre]
    d5 = [k for k in kept if k in s1b and '|Aut(S)|=not computed' in s1b[k]]
    print('u%s: %d lines (%d differ), %d survive, %d codes (%d differ, %d missing), %d prefilter rejections (%d differ from data/stage1b/p9.txt), %d kept (%d of them prefilter-rejected in data/stage1b/p9.txt)'
          % (u, len(new), len(d1), len(surv), len(nc), len(d2), len(d3), len(npre), len(d4), len(kept), len(d5)))
    for k in (d1 + d2 + d3 + d4 + d5)[:6]:
        print('  ', k, 'OLD', old.get(k, '')[:150], '| NEW', new.get(k, '')[:150], '| S1B', s1b.get(k, '')[:150], '| PRE', npre.get(k, '')[:150])
# times (ms): Stage 1a of all lines, and Stage 1b of the survivors, old (separate processes) and new (one process)
def times(path, gz=False):
    d = {}
    if not os.path.exists(path): return d
    f = gzip.open(path, 'rt') if gz else open(path)
    for l in f:
        fl = l.rstrip('\n').split(';')
        if len(fl) > 1:
            try: d[fl[0]] = int(fl[-1])
            except ValueError: pass
    return d
t1b = times(R + '/data/stage1b/p9.txt')
for u in ('1', '3'):
    ta_old = times(R + '/data/stage1a/p9/u%s.txt.gz' % u, gz=True)
    ta_new = times(SP + '/u%s.txt' % u)
    tp_new = times(SP + '/u%s_pre1b.txt' % u)
    ks = [k for k in ta_new if k in ta_old]
    if not ks: continue
    a_old = sum(ta_old[k] for k in ks); a_new = sum(ta_new[k] for k in ks)
    pk = [k for k in tp_new if k in t1b]
    b_old = sum(t1b[k] for k in pk); b_new = sum(tp_new[k] for k in pk)
    print('u%s times over %d groups: Stage 1a old %.0f s, new %.0f s; Stage 1b of %d survivors old %.0f s (batch, with Stage 1a again), new prefilter %.0f s; total old %.0f s, new %.0f s'
          % (u, len(ks), a_old / 1000, a_new / 1000, len(pk), b_old / 1000, b_new / 1000, (a_old + b_old) / 1000, (a_new + b_new) / 1000))
