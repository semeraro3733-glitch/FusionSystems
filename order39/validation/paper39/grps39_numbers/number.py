# The number SmallGroup(19683, i) of our groups in GRPS39: parsed from the package's own table of parents (read as text)
import re, json, sys, os, gzip
sys.path.insert(0, "<scratch>/libcmp")
SP = "<scratch>"
t = open(SP + "/grps39/repo/gap/class_matrix_39.g").read()
t = t.replace("\\\n", "")
i = t.index("class_matrix_39:=") + len("class_matrix_39:=")
j = t.index(";", i)
body = re.sub(r"\s+", "", t[i:j])
assert re.fullmatch(r"[\[\]0-9,]*", body), "unexpected characters"
M = json.loads(body)
tot = sum(p[2] for r in M for c in r for p in c)
print("table: ", len(M), "ranks; total number of groups", tot, "(+ the elementary abelian group = 5937876645:", tot + 1 == 5937876645 or tot == 5937876645, ")")
def number(rank, cl, order, pid, age):
    n = 0
    for r in range(1, 10):
        for c in range(1, 10):
            row = M[r-1][c-1] if c-1 < len(M[r-1]) else []
            if (r, c) == (rank, cl):
                for p in row:
                    if (p[0], p[1]) == (order, pid):
                        assert 1 <= age <= p[2], (p, age)
                        return n + age
                    n += p[2]
                raise KeyError((order, pid))
            n += sum(p[2] for p in row)
def first(rank, cl):
    n = 0
    for r in range(1, 10):
        for c in range(1, 10):
            row = M[r-1][c-1] if c-1 < len(M[r-1]) else []
            if (r, c) == (rank, cl): return n + 1
            n += sum(p[2] for p in row)
def desc(o, i):
    t = gzip.open(SP + "/grps39/ex/lib/Desc_%s/%s.g.gz" % (o, i), "rt").read()
    m = re.fullmatch(r"\s*desc_%s_%s:=\[([0-9,\s]*)\];\s*" % (o, i), t)
    l = [int(x) for x in m.group(1).split(",")]
    assert l[0] == len(l) - 1
    return l[1:]
def nparents(rank, cl): return M[rank-1][cl-1]
if __name__ == "__main__":
    for rc in [(2,8),(3,4),(3,5),(4,3),(4,4),(4,5),(5,3),(6,2),(6,3),(7,2)]: print(rc, "first number", first(*rc))
    for rank, cl, o, p in [(2,8,6561,2221),(3,5,6561,225997),(3,5,6561,236111),(3,5,6561,255991),(3,4,2187,1286),(4,4,6561,528391),(4,4,6561,528438),(4,4,6561,528472),(4,5,6561,798624),(6,3,6561,1395495),(5,3,2187,9107),(5,3,2187,9109),(5,3,6561,1379028),(4,3,2187,6576),(6,2,729,504)]:
        try: print((rank, cl, o, p), "ages 1..%d have the numbers" % [x for x in nparents(rank, cl) if x[:2] == [o, p]][0][2], number(rank, cl, o, p, 1), "-", number(rank, cl, o, p, [x for x in nparents(rank, cl) if x[:2] == [o, p]][0][2]))
        except Exception as e: print((rank, cl, o, p), "??", repr(e))
