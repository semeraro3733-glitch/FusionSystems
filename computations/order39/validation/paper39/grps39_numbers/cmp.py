# Compare our groups with the GRPS39 library (read as text only): position and code
import gzip, re, json, os, sys
SP = "<scratch>"
EX = SP + "/grps39/ex/lib/Desc_%s/%s.g.gz"
def desc(o, i):
    t = gzip.open(EX % (o, i), "rt").read()
    m = re.fullmatch(r"\s*desc_%s_%s:=\[([0-9,\s]*)\];\s*" % (o, i), t)
    assert m, (o, i, t[:80])
    l = [int(x) for x in m.group(1).split(",")]
    assert l[0] == len(l) - 1, (o, i, l[0], len(l))
    return l[1:]
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../.."))  # the top directory of the repository
G = os.path.join(REPO, "computations/order39/data/groups")
codes = json.load(open(SP + "/tab39/codes.json"))["codes"]
fam = { "r2c8": 17593, "r3c4": 88975118, "r3c5": 91756405, "r4c4": 340943249, "r4c5": 355792513, "r6c3": 5937761742 }
want = { "r2c8": [3], "r3c5": [39817, 61011, 115488], "r3c4": [116444, 124374], "r4c4": [6980491, 6981759, 6984357],
         "r4c5": [23618, 23620, 23622, 23638, 23640], "r6c3": [52310] }
par = { ("r2c8",3): None }
libs = {}
for f in sorted(os.listdir(SP + "/grps39/ex/lib/Desc_6561")): libs[(6561, int(f.split(".")[0]))] = desc(6561, f.split(".")[0])
for f in sorted(os.listdir(SP + "/grps39/ex/lib/Desc_2187")): libs[(2187, int(f.split(".")[0]))] = desc(2187, f.split(".")[0])
print("library lists:", {k: len(v) for k, v in libs.items()})
for f, l in want.items():
    for n in l:
        lab = "%s.%d" % (f, n)
        ours = None
        p = "%s/%s.txt" % (G, f)
        if os.path.exists(p):
            for line in open(p):
                if line.startswith("%d;" % n): ours = line.strip().split(";"); break
        c = codes.get(lab)
        c = int(c) if c is not None else None
        hits = [(k, v.index(c) + 1) for k, v in libs.items() if c in v] if c is not None else []
        print(lab, "predicted number", fam[f] + n - 1, "| our line", ours[:4] if ours else None, "| code from file equals:", (int(ours[4]) == c) if ours and c else None, "| in library:", hits)
