import sys, re, collections
sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0])
from cmp import parse
a = parse(sys.argv[1]); b = parse(sys.argv[2])
cnt = collections.Counter(); ta = tb = 0.0
reasons = collections.Counter()
for lab in a:
    if lab not in b: print("missing in new:", lab); continue
    ka, t1a, t2a = a[lab]; kb, t1b, t2b = b[lab]
    ta += (t1a + t2a) / 1000
    if kb[0] == '1b reject (pre-filter)':
        tb += float(kb[-1].split()[0]) / 1000
        reasons[re.sub(r'\[[^]]*\]', '[..]', kb[1])[:140]] += 1
        if 'k=0' in ka: cnt['pre-filter reject, reference k=0'] += 1
        elif len(ka) > 2 and ka[2] == 'reject': cnt['pre-filter reject, reference Stage 1b reject'] += 1
        elif 'k=NA' in ka: cnt['pre-filter reject, no reference Stage 2 result'] += 1
        else: cnt['PROBLEM: pre-filter reject, reference ' + ';'.join(ka)[:120]] += 1
    else:
        tb += (t1b + t2b) / 1000
        if ka == kb or [x.replace('k=NA', 'k=0') for x in ka] == kb: cnt['not pre-rejected, same lines'] += 1
        else: cnt['DIFFERENT'] += 1; print("DIFFERENT", lab, '\n  ref:', ';'.join(ka)[:250], '\n  new:', ';'.join(kb)[:250])
for k, v in sorted(cnt.items()): print(f"{v:4d}  {k}")
print(f"Stage 1b + Stage 2 time: {ta:.0f} s -> {tb:.0f} s")
for k, v in reasons.most_common(8): print(f"  {v:3d} x {k}")
