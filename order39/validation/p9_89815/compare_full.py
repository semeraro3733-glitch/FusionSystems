# p9.89815 (14 December 2026): check of the orbit reduction in scripts/e7r4.g (FS39_E7R4_ORBITS).
# e7cands_v2.out: one hyperplane per N(T)-orbit ([0,0,1], c in C_V(T), and [0,1,0]); e7cands_full_v2.out: all 13
# hyperplanes containing [V, T] (FS39_E7R4_ORBITS := false).  Both lists end with "remove duplicates (equal groups)".
# Check: per hyperplane the number of lifts ("lifts containing T") in the full run equals that of the representative of
# its orbit, and the multiset of [ order, StructureDescription ] of the full list equals 9 copies of the block of the
# first representative plus 4 copies of the block of the second, minus the equal groups removed (groups that leave two
# of the hyperplanes invariant), with no type occurring more often than the copies allow.
# usage: python3 -I compare_full.py   (from order39/)
import re
from collections import Counter
D = 'validation/p9_89815/'
def hyp(f):
    cur = None; lifts = {}; kind = {}
    for l in open(D + f):
        m = re.match(r'#e7r4 hyperplane \[ (\d), (\d), (\d) \] c in C_V\(T\): (\w+), table candidates (\d+)', l)
        if m: cur = m.group(1, 2, 3); kind[cur] = m.group(4); lifts[cur] = 0; continue
        m = re.match(r'#e7r4\s+lifts containing T: (\d+)', l)
        if m: lifts[cur] += int(m.group(1))
    return kind, lifts
ko, lo = hyp('e7cands_v2.out'); kf, lf = hyp('e7cands_full_v2.out')
print('representatives:', [(k, ko[k], lo[k]) for k in ko])
print('all hyperplanes:', Counter(kf.values()), 'lifts per false hyperplane', sorted(set(lf[k] for k in kf if kf[k] == 'false')))
Co = [l.strip() for l in open(D + 'e7cands_v2.out') if l.startswith('#C ')]
Cf = [l.strip() for l in open(D + 'e7cands_full_v2.out') if l.startswith('#C ')]
nf = lo[('0', '1', '0')]; nt = len(Co) - nf          # the representative [0,0,1] comes first: nt Levi candidates
Mt = Counter(Co[:nt]); Mf = Counter(Co[nt:])
exp = Counter()
for k, v in Mt.items(): exp[k] += 9 * v
for k, v in Mf.items(): exp[k] += 4 * v
full = Counter(Cf)
print('orbit run %d = %d (true block) + %d (false block); full run %d after removing equal groups; 9 * %d + 4 * %d = %d'
      % (len(Co), nt, nf, len(Cf), nt, nf, 9 * nt + 4 * nf))
over = [k for k in full if full[k] > exp[k]]
print('types more frequent in the full run than 9 + 4 copies allow:', over if over else 'none')
dup = exp - full
print('equal groups removed in the full run: %d' % sum(dup.values()))
for k, v in sorted(dup.items()): print('   ', k, v)
print('first block of the full run identical (in order) to the true block:', Cf[:nt] == Co[:nt])
print('RESULT', 'consistent' if not over and sum(dup.values()) == 9 * nt + 4 * nf - len(Cf) else 'INCONSISTENT')
