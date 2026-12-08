# Compares the survivors of enum425 with filter version 1 (surv425_[ab].txt) and version 2 (surv425v2_[ab].txt):
# lost groups (must be none), new groups, changed masks, and the groups that version 2 adds to the family q425
# (survivors whose mask is not 2: II.0 alone is excluded by Lemma II.0; masks among {2, 4, 6} by Lemma II.0 and B1).
# Writes q425_add.txt (lines "<39 digits> <mask v2> <node> <orbit size mod T>" in enumeration order).
import sys
from collections import Counter
def read(names):
    d = {}; order = []
    for nm in names:
        for l in open(nm):
            f = l.split()
            d[f[0]] = (int(f[1]), int(f[2]), int(f[3])); order.append(f[0])
    return d, order
v1, o1 = read(["surv425_a.txt", "surv425_b.txt"])
v2, o2 = read(["surv425v2_a.txt", "surv425v2_b.txt"])
print("v1 survivors", len(v1), " v2 survivors", len(v2))
lost = [k for k in v1 if k not in v2]
print("lost (in v1, not in v2):", len(lost))
new = [k for k in o2 if k not in v1]
print("new in v2:", len(new), Counter(v2[k][0] for k in new).most_common(12))
chg = Counter((v1[k][0], v2[k][0]) for k in v1 if k in v2 and v1[k][0] != v2[k][0])
print("changed masks (v1, v2):", sorted(chg.items()))
excl = {2, 4, 6}
q1 = set(k for k in v1 if v1[k][0] != 2)
q2 = [k for k in o2 if v2[k][0] not in excl]
add = [k for k in q2 if k not in q1]
drop = [k for k in q1 if v2.get(k, (0,))[0] in excl or k not in v2]
print("q425 (v1):", len(q1), " q425 with v2 masks (not in {2, 4, 6}):", len(q2), " to add:", len(add), " no longer needed:", len(drop))
print("masks of the groups to add:", Counter(v2[k][0] for k in add).most_common(12))
with open("q425_add.txt", "w") as f:
    for k in add:
        m, node, osz = v2[k]
        f.write("%s %d %d %d\n" % (k, m, node, osz))
