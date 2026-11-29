import sys, collections
def load(fn):
    d = collections.OrderedDict()
    for line in open(fn):
        line = line.rstrip('\n')
        if not line or line.startswith('#'):
            continue
        f = line.split(';')
        d[f[0]] = (';'.join(f[1:-1]), int(f[-1]))
    return d
a = load(sys.argv[1]); b = load(sys.argv[2])
common = [k for k in a if k in b]
diff = [k for k in common if a[k][0] != b[k][0]]
picks = collections.OrderedDict()
for k in common:
    p = k.rsplit('.', 1)[0]
    picks.setdefault(p, []).append(k)
ta = tb = 0
for p, ks in picks.items():
    sa = sum(a[k][1] for k in ks); sb = sum(b[k][1] for k in ks)
    ta += sa; tb += sb
    print("%-12s %3d groups: off %.2f s, on %.2f s per group (%+.0f%%)" % (p, len(ks), sa / len(ks) / 1000, sb / len(ks) / 1000, 100.0 * (sb - sa) / sa if sa else 0))
print("all %d groups: off %.2f s, on %.2f s per group (%+.0f%%); %d lines different" % (len(common), ta / len(common) / 1000, tb / len(common) / 1000, 100.0 * (tb - ta) / ta, len(diff)))
surv = sum(1 for k in common if a[k][0].split(';')[1] == 'survive')
print("lines with status survive: %d" % surv)
for k in diff[:10]:
    print("DIFF", k, "\n  off:", a[k][0][:300], "\n  on: ", b[k][0][:300])
