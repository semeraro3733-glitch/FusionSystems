"""Compare the two outputs of ab_test.g (radical_chains switched off / on): the lines without the
time must be identical; prints the mean time per group for each parent sample."""
import sys
from collections import defaultdict
def load(p):
    d = {}
    for l in open(p):
        if l.startswith('#') or not l.strip(): continue
        w = l.rstrip('\n').split(';')
        d[w[0]] = (';'.join(w[1:-1]), int(w[-1]))
    return d
a = load(sys.argv[1]); b = load(sys.argv[2])
common = [k for k in a if k in b]
diff = [k for k in common if a[k][0] != b[k][0]]
ta = defaultdict(int); tb = defaultdict(int); n = defaultdict(int); order = []
for k in common:
    lab = k.rsplit('.', 1)[0]
    if lab not in n: order.append(lab)
    ta[lab] += a[k][1]; tb[lab] += b[k][1]; n[lab] += 1
TA = sum(ta.values()); TB = sum(tb.values())
for lab in order:
    print('%-14s %4d groups: off %.2f s, on %.2f s per group (%+.0f%%)' % (lab, n[lab], ta[lab]/n[lab]/1000, tb[lab]/n[lab]/1000, 100.0*(tb[lab]-ta[lab])/max(ta[lab],1)))
print('all %d groups: off %.2f s, on %.2f s per group (%+.0f%%); %d lines different%s' % (len(common), TA/max(len(common),1)/1000, TB/max(len(common),1)/1000, 100.0*(TB-TA)/max(TA,1), len(diff), (': ' + ', '.join(diff[:10])) if diff else ''))
