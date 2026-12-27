# mk_p9h.py (25 December 2026).  usage (in order39): python3 -I validation/c3gen/mk_p9h.py OUTDIR  -> OUTDIR/u188h.txt.gz, OUTDIR/u188h_codes.txt
# The Stage 1a survivors of family p9 with 128145 <= ID <= 135430 (units 188-190, parent 2187#9106), in ID order.
import gzip, sys, os, hashlib
out = sys.argv[1]; lo, hi = 128145, 135430
lines, codes = [], []
for u in (188, 189, 190):
    for l in gzip.open('data/stage1a/p9/u%d.txt.gz' % u, 'rt'):
        w = l.split(';')
        if w[0].isdigit() and lo <= int(w[0]) <= hi and w[1] == 'survive':
            lines.append((int(w[0]), l if l.endswith('\n') else l + '\n'))
    for l in open('data/stage1a/p9/u%d_codes.txt' % u):
        w = l.split(';')
        if w[0].isdigit() and lo <= int(w[0]) <= hi:
            codes.append((int(w[0]), l if l.endswith('\n') else l + '\n'))
lines.sort(); codes.sort()
assert [i for i, _ in lines] == [i for i, _ in codes], 'survivors and codes differ'
t = ''.join(l for _, l in lines).encode(); c = ''.join(l for _, l in codes).encode()
with gzip.GzipFile(os.path.join(out, 'u188h.txt.gz'), 'wb', mtime=0) as g: g.write(t)
open(os.path.join(out, 'u188h_codes.txt'), 'wb').write(c)
print(len(lines), 'groups; sha256-16 of the uncompressed unit file', hashlib.sha256(t).hexdigest()[:16],
      'codes file', hashlib.sha256(c).hexdigest()[:16])
