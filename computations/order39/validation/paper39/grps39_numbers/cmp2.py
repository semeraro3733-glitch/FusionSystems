import sys, re
sys.path.insert(0, "<scratch>/libcmp")
from number import desc, number
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../.."))  # the top directory of the repository
G = os.path.join(REPO, "computations/order39/data")
def line(f, n):
    for l in open(f):
        if re.match(r"%d[;:, ]" % n, l): return l.strip()
want = [("r4c5", 23618, 4, 5, 6561, 798624), ("r4c5", 23620, 4, 5, 6561, 798624), ("r4c5", 23622, 4, 5, 6561, 798624), ("r4c5", 23638, 4, 5, 6561, 798624), ("r4c5", 23640, 4, 5, 6561, 798624),
        ("r6c3", 52310, 6, 3, 6561, 1395495), ("r4c4", 6980491, 4, 4, 6561, 528391), ("r4c4", 6981759, 4, 4, 6561, 528438), ("r4c4", 6984357, 4, 4, 6561, 528472)]
pred = {23618: 355816130, 23620: 355816132, 23622: 355816134, 23638: 355816150, 23640: 355816152, 52310: 5937814051, 6980491: 347923739, 6981759: 347925007, 6984357: 347927605}
cf = {6980491: "u2327", 6981759: "u2328", 6984357: "u2329"}
for fam, n, r, c, o, p in want:
    f = "%s/stage1a/r4c4/%s_codes.txt" % (G, cf[n]) if n in cf else "%s/groups/%s.txt" % (G, fam)
    l = line(f, n)
    code = int(re.split(r"[;:, ]", l)[-1])
    d = desc(o, p)
    age = d.index(code) + 1 if code in d else None
    num = number(r, c, o, p, age) if age else None
    print(fam, n, "file line starts", l[:40], "| age in library list", age, "| number", num, "| predicted", pred[n], num == pred[n])
