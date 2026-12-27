# validation/q425_u51/write_results.py (13 December 2026): checks u51.log and writes the Stage 2 result logs of the
# block q425.152362 - q425.152487.  Every group must have a line "#U51 <idx> candidates ..." whose prefilter verdict
# is [ true, ... ] (rejected), and every non-normal abelian candidate of order 3^6 must have been dropped by the lemma
# ("-> true"); otherwise nothing is written.  Existing result logs are left alone (reported).
import re, sys, os
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../.."))  # the top directory of the repository
D = os.path.join(REPO, 'computations/order39')
log = open(D + '/validation/q425_u51/u51.log').read().replace('\\\n', '')
want = list(range(152362, 152488))
summ = {}
for m in re.finditer(r'^#U51 (\d+) candidates (\[[^\]]*\]), dropped by the lemma (\d+), left (\[[^\]]*\]); prefilter: \[ (true|false)', log, re.M):
    summ[int(m.group(1))] = (m.group(2), int(m.group(3)), m.group(4), m.group(5))
cand = {}
for m in re.finditer(r'^#U51 (\d+) cand 3\^6 .*-> (true|false)', log, re.M):
    cand.setdefault(int(m.group(1)), []).append(m.group(2))
bad = [i for i in want if i not in summ or summ[i][3] != 'true' or 'false' in cand.get(i, []) or summ[i][1] != len(cand.get(i, []))]
print('groups', len(want), 'with summary', sum(1 for i in want if i in summ), 'bad', bad[:20])
if bad or '#U51 DONE' not in log:
    print('not writing'); sys.exit(1)
from collections import Counter
print('candidate patterns', Counter(summ[i][0] for i in want))
print('dropped by the lemma', Counter(summ[i][1] for i in want))
txt = 'decided by Lemma U51 + e34 + R3a (validation/q425_u51/notes.md, main session)'
n = 0
for i in want:
    fn = D + '/logs/stage2_q425.%d_result.log' % i
    if os.path.exists(fn):
        print('exists', fn, open(fn).read().strip()[:120]); continue
    open(fn, 'w').write('q425.%d;0;0;%s\n' % (i, txt)); n += 1
print('written', n)
