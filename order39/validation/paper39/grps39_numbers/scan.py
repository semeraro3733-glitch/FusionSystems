# scan part k of n of the library list of one parent with the cheap invariants; write the positions with a wanted value
import sys, collections
sys.path.insert(0, "<scratch>/libcmp")
import io, contextlib
with contextlib.redirect_stdout(io.StringIO()): from number import desc
from dec import cheap
o, p, k, n = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
want = { 9107: {(((1, 0), (1, 0), (2, 0), (2, 0)), 2, 2, 0): "a", (((0, 0), (2, 0), (2, 0), (2, 0)), 2, 2, 0): "b"},
         9109: {(((2, 0), (2, 0), (2, 0), (2, 0)), 2, 2, 0): "c"} }[p]
d = desc(o, p); cnt = collections.Counter()
f = open("<scratch>/libcmp/hit_%d_%d.txt" % (p, k), "w")
for i in range(k, len(d), n):
    v = cheap(d[i]); cnt[v] += 1
    if v in want: f.write("%d %s %d\n" % (i + 1, want[v], d[i]))
f.close()
if k == 0:
    print(p, "part 0:", len(cnt), "values;", cnt.most_common(12))
print("part", k, "done", sum(cnt.values()))
