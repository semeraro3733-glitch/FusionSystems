# how the parents of the family r4c3 (and r3c3) are divided between the parts of Table 16; how often groups are counted twice
import re, os
from collections import defaultdict, Counter
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../.."))  # the top directory of the repository
os.chdir(os.path.join(REPO, 'computations/order39'))
text = re.sub(r'#.*', '', open('data/grps39_class_matrix.g').read())
cm = eval(re.search(r'GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);', text, re.S).group(1).replace('\n', ' '))
for fam, d in (('r4c3', 4), ('r3c3', 3)):
    par = cm[d - 1][2]
    print(fam, 'parents', Counter(o for o, i, c in par), 'groups', {o: sum(c for q, i, c in par if q == o) for o in {x[0] for x in par}})
    where = defaultdict(lambda: defaultdict(int))
    for l in open('data/stage1a/%s_units.txt' % fam):
        w = l.strip().split(';')
        if not w[0].isdigit(): continue
        u = int(w[0])
        for x in w[3].split(','):
            pi, r = x.split(':'); a, b = (r.split('-') + r.split('-'))[:2]
            part = ('448-670' if 448 <= u <= 670 else 'other') if fam == 'r4c3' else 'units'
            where[int(pi) - 1][part] += int(b) - int(a) + 1
    c = Counter((par[p][0], tuple(sorted(w))) for p, w in where.items()); print(fam, 'parents by the parts in which their descendants are:', dict(c))
    for p, w in where.items():
        if len(w) > 1: print('   divided parent', par[p], dict(w))
    print(fam, 'groups in units', sum(sum(w.values()) for w in where.values()))
