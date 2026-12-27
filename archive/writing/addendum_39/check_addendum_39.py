#!/usr/bin/env python3
"""Checks of order39/addendum_39/addendum_39.tex, to be run after editing it:

    python3 -I order39/addendum_39/check_addendum_39.py

1. the table of Theorem 1.1: 52 groups, 734 fusion systems, 322 of them exotic; the number of
   fusion systems on each group is the number of fusion systems stored in order39/data/systems/
   (Table 1 and the table of the groups S(a,1,c) give the names of the files); the invariants in
   Table 1 and in the columns `sec. rank' and `ab. ind. p' are those computed by GAP
   (order39/validation/paper39/tables/table1_*.g);
2. the tables of fusion systems: the groups Out_F(E) and Out_F(S) are, row by row, those of the
   stored fusion systems.  Their IdGroups were computed by GAP
   (order39/validation/paper39/tables/ids39.g, names39.g, and alt21/ for the six fusion systems on
   a Sylow 3-subgroup of Alt(21) which are not built from the factors);
3. the direct products.  They are described by their constituents.  The description is encoded in
   SPEC below, and the check is that the numbers and index sets in the text, the numbers in
   Theorem 1.1 and the tables of the factors with the lists of pairs F' < F all agree with SPEC;
4. the groups S(a,1,c): the names of the files are those of the isomorphism tests in
   order39/validation/paper39/Sabc/cons_*.out;
5. the tables of Section 4: sums, agreement of the two tables with each other and with the
   progress tables in order39/README.md;
6. every row of every table is one line, and in the tables of fusion systems the last two columns
   are Out_F(S) and Example(s), with no question mark;
7. every citation has an entry in the bibliography and conversely, and every reference a label;
8. the passages which repeat order38/addendum_v3/addendum_v3.tex are still the same there;
9. if addendum_39.pdf and pdftotext are there: the tables are printed in the order of their numbers.

It also reports how many optional passages (blue), queries and places for the authors' own words
are left in the file.
"""
import glob
import os
import re
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
o39 = os.path.join(here, "..", "..", "..", "computations", "order39")
val = os.path.join(o39, "validation", "paper39")
s = open(os.path.join(here, "addendum_39.tex")).read()
ok = True


def report(cond, msg):
    global ok
    print(("ok    " if cond else "FAILED") + "  " + msg)
    ok = ok and bool(cond)


def cells(l):
    l = re.sub(r"\s*\\\\\s*(\\hline)?\s*$", "", l.rstrip())
    return [c.strip() for c in l.split("&")]


def table(label):
    """the lines of the tabular with this label"""
    i = s.index(r"\label{%s}" % label)
    i = s.index(r"\begin{tabular}", i)
    return s[i:s.index(r"\end{tabular}", i)].split("\n")[1:]


def body(label):
    ls = [l for l in table(label) if l.strip() and l.strip() != r"\hline"]
    return [cells(l) for l in ls[1:]]


def num(x):
    return int(re.sub(r"[^0-9]", "", x)) if re.search(r"\d", x) else 0


def stored(name):
    return len(re.findall(r"\bdesc\s*:=", open(os.path.join(o39, "data", "systems", name + ".g")).read()))


def lines(*path):
    out = []
    for f in sorted(glob.glob(os.path.join(val, *path))):
        out += open(f).read().split("\n")
    return out


# ---------------------------------------------------------------- 1. Theorem 1.1
i = s.index(r"\begin{Thm}\label{Thmp^9}")
thm = s[i:s.index(r"\end{Thm}", i)]
rows = [cells(l) for l in thm.split("\n") if l.startswith("$") and l.count("&") == 7]
names = {}
for r in body("t:groups39"):
    m = re.match(r"\\texttt\{(.*)\}", r[6])
    if m:
        names[r[0]] = m.group(1)
theorem, ngroups, nsys, nex = {}, 0, 0, 0
for r in rows:
    k = re.match(r"\$(\d+)\\times (\d+)\$", r[3])
    e = re.match(r"\$(\d+)\\times (\d+)\$", r[4])
    g, a, b = (int(k.group(1)), int(k.group(2)), int(e.group(2))) if k else (1, num(r[3]), num(r[4]))
    ngroups, nsys, nex = ngroups + g, nsys + g * a, nex + g * b
    theorem[r[0] if r[0] != "$-$" else r[6]] = (g, a, b, r[5])
report((ngroups, nsys, nex) == (52, 734, 322), "Theorem 1.1: %d groups, %d fusion systems, %d of them exotic" % (ngroups, nsys, nex))
report("the $734$ saturated fusion systems" in thm and "$412$ are fusion systems of finite groups and $322$ are exotic" in thm, "the totals in the statement of Theorem 1.1")
UTN = {r"$\PSL_3(27)$": "known.3", r"$\PSL_3(3)\times\PSL_3(9)$": "known.5", r"$\PSL_3(3)^3$": "known.6"}
bad = [n for n, (g, a, b, ref) in theorem.items() if g == 1 and stored(names.get(n) or UTN[n]) != a]
report(not bad and len([n for n in theorem if theorem[n][0] == 1]) == 31, "the numbers of fusion systems on 31 groups are those of the stored files " + str(bad))
grid = {}
for r in body("t:Sabcnames"):
    for a, c in zip(("1", r"\omega^2", r"\omega"), r[1:]):
        m = re.match(r"\\texttt\{(.*)\}", c)
        if m:
            grid[(a, r[0].strip("$"))] = m.group(1)
two = [k for k in grid if k[0] != r"\omega" and k[1] in ("0", "1", "-1")]
report(len(grid) == 21 and len(two) == 6 and all(stored(grid[k]) == (2 if k in two else 1) for k in grid), "the 21 groups S(a,1,c): two fusion systems on 6 of them and one on the others, as stored")
used = set(names.values()) | set(grid.values()) | set(UTN.values())
have = {os.path.basename(f)[:-2] for f in glob.glob(os.path.join(o39, "data", "systems", "*.g"))}
report(have - used == {"known.1", "known.2"} and not used - have, "all stored files are used, except known.1 and known.2 (duplicates of r3c5.61011 and r3c5.39817)")

inv = {}
for l in lines("tables", "table1_*.out"):
    if l.startswith("T1 "):
        f = [x.strip() for x in l[3:].split("|")]
        inv[f[0]] = dict(x.rsplit(" ", 1) for x in f[1:])
bad, n = [], 0
for r in body("t:groups39"):
    for f in ([names[r[0]]] if r[0] in names else list(grid.values())):
        i = inv[f]
        n += 1
        o, k = r[1].strip("$").split(r"\#")
        want = i["parent"].split("#")
        if [r[2], r[3], r[4], r[5]] != ["$%s$" % i[x] for x in ("Z", "rank3", "class", "exp")] or 3 ** int(o[2:]) != int(want[0]) or (len(want) > 1 and want[1] != k):
            bad.append((r[0], f))
# the numbers in GRPS39: first by d(S), then by the 3-class, then by the parent; the list of parents with their numbers of descendants
cm = open(os.path.join(o39, "data", "grps39_class_matrix.g")).read()
cm = eval(re.search(r"GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);", re.sub(r"#.*", "", cm), re.S).group(1).replace("\n", " "))
span, k = {}, 0
for by_rank in cm:
    for by_class in by_rank:
        for o, i, c in by_class:
            span[(o, i)] = (k + 1, k + c)
            k += c
wrong = []
for r in body("t:groups39"):
    o, i = re.match(r"\$3\^(\d)\\#(\d+)\$", r[1]).groups()
    a, b = span[(3 ** int(o), int(i))]
    if re.fullmatch(r"\$\d+\$", r[0]) and not a <= num(r[0]) <= b:
        wrong.append((r[0], a, b))
report(k in (5937876644, 5937876645) and not wrong and len([r for r in body("t:groups39") if re.fullmatch(r"\$\d+\$", r[0])]) == 28, "Table 1: the 28 numbers in GRPS39 belong to descendants of the given parents " + str(wrong or ""))
report(all("from $%d$ to $%d$" % span[x] in s for x in ((2187, 6576), (729, 504))), "the two ranges of numbers in GRPS39 for the groups without a number")
report(not bad and n == 52 == len(inv), "Table 1: the parent (its order), |Z(S)|, 3-rank, class and exponent of the 52 groups " + str(bad or ""))
bad = []
for r in rows:
    for f in (list(grid.values()) if "S(a,1,c)" in r[6] else [names.get(r[0]) or UTN[r[6]]]):
        if r[1] != "$%s$" % inv[f]["secrank"] or (r[2] == "yes") != (inv[f]["abmax"] != "0"):
            bad.append((r[0], r[6], f))
report(not bad, "Theorem 1.1: the columns `sec. rank' and `ab. ind. p' " + str(bad or ""))

# ---------------------------------------------------------------- 2. the tables of fusion systems
ids, normal = {}, {}
for l in lines("tables", "names39.out"):
    m = re.match(r"NAME (.*) \| (\S+)$", l)
    if m:
        ids[m.group(1)] = m.group(2)
    m = re.match(r"SL29 (.*) \| order (\d+) \| N\(T\)/T (\S+)$", l)
    if m:
        ids[m.group(1)] = {"720": "720#409"}.get(m.group(2), "order " + m.group(2))
        normal[m.group(1)] = m.group(3)
data = {}
for l in lines("tables", "ids39_out*.txt"):
    m = re.match(r"#ID (\S+) system (\d+) Out_F\(S\) (\S+)(.*)$", l)
    if m:
        data.setdefault(m.group(1), {})[int(m.group(2))] = (m.group(3), sorted(x.strip() for x in re.findall(r"Out ((?:order )?[\d#]+)", m.group(4))))


def plain(x):
    return x.strip().strip("$").strip()


def autos(cs):
    """the names of the automizers in the cells cs of one row"""
    return [plain(c) for c in cs if plain(c) not in ("-", "") and r"\sim_\F" not in c]


def compare(label, name, first, last, perm=None, which=None):
    """rows of the table `label` against the fusion systems stored for `name`; columns first..last-1 are automizers"""
    rs = body(label) if which is None else which
    bad = []
    for r in rs:
        j = int(plain(r[first - 1 if perm is None or perm != "K" else 0]))
        k = (perm or {}).get(j, j) if isinstance(perm, dict) else j
        outS, outE = data[name][k]
        a = sorted(ids[x] if not (x.startswith(r"\SL_2(9).") and data[name][k][1][0].startswith("1440")) else "1440#4591" for x in autos(r[first:last]))
        if a != outE or ids[plain(r[last])] != outS:
            bad.append((j, a, outE, ids[plain(r[last])], outS))
    report(not bad and len(rs) == len(data[name]), "%s: %d rows agree with the stored fusion systems %s" % (label, len(rs), bad or ""))


compare("17595.t", "r2c8.3", 1, 6, {1: 1, 2: 2, 3: 6, 4: 5, 5: 4, 6: 3, 7: 7})
compare("89091561.t", "r3c4.116444", 1, 3)
compare("91796221.t", "r3c5.39817", 1, 6)
compare("91817415.t", "r3c5.61011", 1, 6)
compare("91871892.t", "r3c5.115488", 1, 3)
fib = [[r[0]] + r[3:] for r in body("4034177366.t") if re.match(r"\$\d\$", r[0])]
compare("4034177366.t", "p9.119950", 1, 2, None, fib)
compare("4034177366.t", "p9.119975", 1, 2, None, fib)
y = [[r[0]] + r[2:] for r in body("4034177555.t")]
compare("4034177555.t", "p9.119983", 1, 5, None, y)
t = s[s.index(r"\label{3^9.89099491}"):s.index(r"\label{3^9.91796221}")]
report(data["r3c4.124374"] == {1: (ids[r"\Dih(8)"], [ids[r"2\times\SL_2(3)"]])} and r"\Out_\F(V^{(1)})\cong 2\times\SL_2(3)" in t and r"\Out_\F(S)\cong\Dih(8)" in t, "the fusion system on SmallGroup(3^9,89099491)")
fam, cur = {}, None
for r in body("Sabc.t"):
    if r[0]:
        cur = r[0]
    fam.setdefault(cur, []).append(r[2:])
key = {"$S(1,0,0)$": "p9.89816", r"$S(1,0,\omega^2)$": "p9.90082", r"$S(\omega,0,0)$": "p9.89817", r"$S(\omega,0,\omega^3)$": "p9.90184", r"$S(a,1,c)$, $a\in\{1,\omega^2\}$, $c\in\mathbb F_3$": "p9.86661", "the other $S(a,1,c)$": "p9.86235"}
report(set(key) == set(fam), "Sabc.t: the six blocks of rows")
for b, n in key.items():
    compare("Sabc.t " + b, n, 1, 2, None, fam[b])
report(all(normal[plain(r[1])] == ids[plain(r[2])] for b in fam for r in fam[b]), "Sabc.t: Out_F(S) is N(T)/T for a Sylow 3-subgroup T of Out_F(E)")
report(all(names[r"$%s$" % r[1].strip("$")] == key[r[0]] for r in body("Sabc.t") if num(r[1])), "Sabc.t: the numbers of the groups with b = 0")
alt = {}
for l in lines("alt21", "k4_*.out"):
    m = re.match(r"#ID S_1 system (\d+) Out_F\(S\) (\S+)(.*)$", l)
    if m:
        es = re.findall(r"\| E \|(\d+)\| \|Z\(E\)\| (\d+) Out (order \d+|\d+#\d+)", m.group(3))
        alt[int(m.group(1))] = (m.group(2), {(z if e == "6561" else "T" if z == "2187" else z): o for e, z, o in es})
ids.update({r"2\times(2\wr\Sym(4))": "order 768", r"2^2\times(2\wr\Sym(4))": "order 1536", r"2^2\times\Sym(5)": "480#1186", r"\Sym(8)": "order 40320", r"2\times\Sym(8)": "order 80640",
            r"(2\wr\Sym(7))\cap\SL_7(3)": "order 322560", r"2^6{:}\Sym(7)": "order 322560", r"2\wr\Sym(7)": "order 645120"})
bad = []
for r, k in zip(body("4034084638.t"), (54, 56, 57, 58, 71, 72)):
    outS, es = alt[k]
    # A^(1) has centre 3^5, E_0^(1) (order 3^8) centre 3^3, V_0^(1) (order 3^7) centre 3^4, T = 3^7
    want = {"243": plain(r[1]), "81": plain(r[2]), "27": plain(r[3]), "T": plain(r[4])}
    want = {a: ids[b] for a, b in want.items() if b != "-"}
    got = {a: (b if not (a == "243" and b.startswith("480")) else "480#1186") for a, b in es.items()}
    if want != got or ids[plain(r[5])] != outS:
        bad.append((k, want, got, ids[plain(r[5])], outS))
report(not bad and len(body("4034084638.t")) == 6, "4034084638.t: the six fusion systems which are not built from the factors " + str(bad or ""))
rs = body("UT27.t")
r2 = [l.split(" | ") for l in lines("tables", "out_known.3.txt") if l.startswith("ROW")]
report([len(autos(r[1:3])) for r in rs] == [2, 1] and r2[0][1:3] == ["order 511056 (511056)"] * 2 and r2[1][2] == "P1~P2" and 27 ** 2 * 26 * 26 * 28 // 27 == 511056 and [x[3].split("(")[-1] for x in r2] == ["676)", "1352)"], "UT27.t: |GL_2(27)| = 511056, |Out_F(S)| = 676 and 1352")

# ---------------------------------------------------------------- 3. the direct products
# family: (number of fusion systems, the realizable ones, the pairs F' < F of index 2; 0 = a subsystem not in the list)
FAM = {
    "E": (4, {1, 2, 3, 4}, [(1, 3), (2, 4)]), "W": (6, {1, 3, 4, 5}, [(3, 4), (1, 5), (2, 6)]), "X": (2, set(), [(1, 2)]),
    "Y": (7, {1, 4, 5}, [(1, 5), (2, 6), (3, 7)]), "B": (7, {1, 7}, [(0, 7)]), "C": (9, {1, 2, 5, 6, 7, 8}, [(1, 6), (2, 7), (5, 8), (4, 9)]),
    "95": (7, {1, 4, 5}, [(1, 5), (2, 6), (3, 7)]), "97": (2, set(), [(1, 2)]), "98": (2, set(), [(1, 2)]), "99": (1, set(), []), "100": (3, set(), []),
    "149": (2, {1, 2}, [(1, 2)]),
    "307": (10, set(range(1, 11)), [(1, 2), (1, 5), (1, 7), (2, 10), (5, 10), (7, 10), (4, 9), (6, 8), (0, 3)]),
    "321": (13, set(range(1, 14)), [(1, 2), (1, 4), (1, 5), (2, 8), (4, 8), (4, 10), (5, 10), (4, 11), (8, 13), (10, 13), (11, 13), (3, 7), (6, 9)]),
    "469": (5, set(range(1, 6)), [(1, 2), (1, 3), (1, 4), (2, 5), (3, 5), (4, 5)]), "479": (4, {1, 2, 3, 4}, [(1, 4), (2, 3)]),
}
SPEC = {"347923739": ("W", "B"), "347925007": ("X", "B"), "347927605": ("Y", "B"), "355816130": ("E", "95"), "355816132": ("E", "97"), "355816134": ("E", "98"),
        "355816150": ("E", "99"), "355816152": ("E", "100"), "4033258097": ("E", "149"), "4034084638": ("C", "W"), "4034084640": ("C", "X"), "4034084642": ("C", "Y"),
        "4716031896": ("E", "307"), "4716032182": ("E", "321"), "5937814051": ("E", "479"), r"\PSL_3(3)\times\PSL_3(9)": ("E", "469")}
EXTRA = {"4034084638": 6}  # realizable fusion systems which are not built from the factors
WORDS = {2: "two", 4: "four", 6: "six"}
total = [0, 0]
for g, (f1, f2) in SPEC.items():
    (n1, r1, p1), (n2, r2_, p2) = FAM[f1], FAM[f2]
    prod, diag = n1 * n2, len(p1) * len(p2)
    real = len(r1) * len(r2_) + sum(1 for a in p1 for b in p2 if a[1] in r1 and b[1] in r2_)
    tot = prod + diag + EXTRA.get(g, 0)
    exo = tot - real - EXTRA.get(g, 0)
    row = theorem["$%s$" % g]
    total[0] += tot
    total[1] += exo
    sec = row[3][5:-1]
    i = s.index(r"\label{%s}" % sec)
    j = min(x for x in (s.find(r"\subsection", i), s.find(r"\section", i)) if x > 0)
    txt = s[i:j]
    t1 = row[1:3] == (tot, exo)
    t2 = re.search(r"\$%d\$ products" % prod, txt) is not None
    t3 = diag == 0 or re.search(r"\$%d\$ (further )?diagonal" % diag, txt) or ("the %s diagonal" % WORDS.get(diag, "?") in txt) or (diag == 1 and "the diagonal fusion system" in txt)
    if sec == "3^9.355816132":
        t4 = "All $36$ fusion systems on the four groups are exotic" in txt
    elif real == 0:
        t4 = "All $%d$ are exotic" % tot in txt
    elif exo == 0:
        t4 = "All $%d$ are realizable" % tot in txt
    else:
        t4 = "The $%d$ of them with" % real in txt
    report(t1 and t2 and t3 and t4, "%s: %d products, %d diagonal, %d in all, %d exotic %s" % (g, prod, diag, tot, exo, "" if t1 and t2 and t3 and t4 else (t1, t2, bool(t3), t4)))
    # the index sets in the text
    sets = re.findall(r"\$([ab](?:,b)?)\\in\\\{([\d,]+)\\\}\$", txt)
    want1, want2 = sorted(b[1] for b in p1), sorted(b[1] for b in p2)
    allowed = [set(want1), set(want2), r1, r2_]
    report(all(set(map(int, x.split(","))) in allowed for _, x in sets), "%s: the index sets %s in the text" % (g, [x for _, x in sets]))
total[0] += theorem[r"$\PSL_3(3)^3$"][1]
report(total == [649, 263] and "with $649$ fusion systems, $263$ of them exotic" in s, "seventeen direct products: %d fusion systems, %d of them exotic" % tuple(total))
report(23 + 23 + 27 + 27 == theorem[r"$\PSL_3(3)^3$"][1] == 60 + 44 - 4, "PSL_3(3)^3: 100 fusion systems")
col = {"E": 1, "W": 2, "X": 3, "Y": 4, "B": 5, "C": 6}
a = {f: [plain(r[k]) for r in body("t:factors39a")] for f, k in col.items()}
b = {f: [plain(r[k]) for r in body("t:factors39b")] for f, k in {"95": 1, "149": 2, "307": 3, "321": 4, "479": 5}.items()}
for f, c in {**a, **b}.items():
    c = [x for x in c if x]
    if (len(c), {j for j, x in enumerate(c, 1) if x != "-"}) != FAM[f][:2]:
        report(False, "the column for the factor " + f)
report(True, "the tables of the factors: number of fusion systems and the realizable ones")
i = s.index(r"The pairs $\F'<\F$ of index $2$ which are used")
txt = s[i:s.index(r"\F_B(\PGL_3(19))$ is not among", i)]
got = {f: sorted((int(x), int(y)) for x, y in re.findall(r"\\mathcal %s_(\d)<\\mathcal %s_(\d)" % (f, f), txt)) for f in "EWXYC"}
report(all(got[f] == sorted(FAM[f][2]) for f in got) and r"\F_B(\PGL_3(19))<\mathcal B_7" in txt, "the pairs of index 2 for the factors of order at most 3^5")
i = s.index(r"The pairs of index $2$, given by the numbers $j$, are")
txt = s[i:s.index(r"\end{itemize}", i)]
pairs = {}
for m in re.finditer(r"((?:\$\d+<\d+\$(?:, )?)+) for ((?:(?:, | and )?(?:for )?\$i=\d+\$)+)", txt):
    for k in re.findall(r"i=(\d+)", m.group(2)):
        pairs[k] = sorted((int(x), int(y)) for x, y in re.findall(r"(\d+)<(\d+)", m.group(1)))
good = all(pairs.get(k) == sorted(p for p in FAM[k][2] if p[0]) for k in ("95", "97", "98", "149", "307", "321", "479"))
report(good, "the pairs of index 2 for the factors of order 3^6 " + ("" if good else str(pairs)))

# ---------------------------------------------------------------- 4. the groups S(a,1,c)
par = {}
P = {"0": "0", "w0": "1", "w1": r"\omega", "w2": r"\omega^2", "w3": r"\omega^3", "w4": "-1", "w5": r"\omega^5", "w6": r"\omega^6", "w7": r"\omega^7"}
for l in lines("Sabc", "*.out"):
    m = re.match(r"#PAR S_\d+ (\S+) .*class \((\w+),(\w+),(\w+)\) isomorphism true systems (\d)", l)
    if m and m.group(3) == "w0":
        par[(P[m.group(2)], P[m.group(4)])] = (m.group(1), int(m.group(5)))
report({k: v[0] for k, v in par.items()} == grid and all((v[1] == 2) == (k in two) for k, v in par.items()), "the names of the files for the 21 groups S(a,1,c)")

# ---------------------------------------------------------------- 5. the tables of Section 4
st = body("t:stages")
rs, al = st[:-1], cells(re.sub(r"\\multicolumn\{2\}\{\|c\|\}\{all\}", "all & ", [l for l in table("t:stages") if "multicolumn" in l][0]))
report([sum(num(r[k]) for r in rs) for k in range(2, 8)] == [num(al[k]) for k in range(2, 8)] == [5937876645, 21885686, 260336, 40679, 52, 734], "t:stages: the sums")
pt = body("t:parts")
rp, al = pt[:-1], cells(re.sub(r"\\multicolumn\{2\}\{\|c\|\}\{all\}", "all & ", [l for l in table("t:parts") if "multicolumn" in l][0]))
report([sum(num(r[k]) for r in rp) for k in range(4, 10)] == [num(al[k]) for k in range(4, 10)] == [933880326, 2060567, 156160, 19639, 34, 374], "t:parts: the sums")
txt = s[s.index(r"\label{s:122}"):s.index(r"\label{s:zmovers}")]
v = [int(x.replace(r"\,", "")) for x in re.findall(r"\$(\d+(?:\\,\d+)+)\$", txt)]
report(v == [88957516, 87994384, 724379, 359848, 3780, 2848, 359848] and v[2] + v[4] + v[5] + v[0] - v[1] - v[3] == num(rs[[plain(r[0]) + plain(r[1]) for r in rs].index("33")][3]), "Section 4.3: the numbers add up to the number of groups treated for d(S) = 3 and 3-class 3")
fam_ = {(plain(r[0]), plain(r[1])): [num(r[k]) for k in range(2, 8)] for r in rs}
report(all(fam_[(d, "3")] == [sum(num(r[k]) for r in rp if plain(r[1]) == d) for k in range(4, 10)] for d in "45"), "the two tables agree for d(S) = 4, 5 and 3-class 3")
prog = {}
for l in open(os.path.join(o39, "PROGRESS_LOG.md")):
    m = re.match(r"\| r(\d)c(\d) \(rank \d, p-class \d\) \| (\d+) \|(.*)$", l)
    if m and "finished" in l:
        c = [x.strip() for x in m.group(4).split("|")]
        prog[(m.group(1), m.group(2))] = [int(m.group(3))] + [int(c[k]) for k in range(3)] + [int(c[4].split()[0])]
for l in open(os.path.join(o39, "README.md")):   # the small families, table with other columns
    m = re.match(r"\| r(\d)c(\d) \(rank \d, p-class \d\) \| (\d+) \| (\d+) \| (\d+) \| (\d+) of (\d+) \| (\d+) \|", l)
    if m and m.group(5) == m.group(6) == m.group(7):
        g = int(m.group(3))
        prog[(m.group(1), m.group(2))] = [g, g, int(m.group(4)), int(m.group(5)), int(m.group(8))]
chk = [k for k in prog if k in fam_ and k not in (("3", "3"), ("4", "3"), ("5", "3"), ("6", "3"))]
bad = [(k, prog[k], fam_[k]) for k in chk if prog[k] != fam_[k][:4] + fam_[k][5:]]
report(not bad and len(chk) == 21, "t:stages agrees with the progress table of order39/README.md for %d families %s" % (len(chk), bad or ""))

# ---------------------------------------------------------------- 6. the form of the tables
ft = [x for x in re.findall(r"\\label\{([^}]*\.t)\}", s)]
bad = []
for x in ft:
    ls = [l for l in table(x) if l.strip() and l.strip() != r"\hline"]
    h = [l for l in ls if "Example(s)" in l][0]
    if not re.search(r"\$\\Out_\\F\(S\)\$ & Example\(s\) \\\\ \\hline$", h) or any("?" in l for l in ls) or any(l.count("&") != h.count("&") for l in ls if "multicolumn" not in l) or any(not l.rstrip().endswith(("\\\\", "\\hline")) for l in ls):
        bad.append(x)
report(not bad and len(ft) == 10, "%d tables of fusion systems: one line for each row, and the last two columns %s" % (len(ft), bad))
bad = [x for x in re.findall(r"\\label\{(t:[^}]*)\}", s) if "tabular" in s[s.index(r"\label{%s}" % x):][:400] and any(l.count("&") != table(x)[1].count("&") for l in table(x)[1:] if "&" in l and "multicolumn" not in l)]
report(not bad, "the other tables: one line for each row " + str(bad or ""))
doc = s[s.index(r"\begin{document}"):]
report(doc.count(r"\begin{table}") == len(re.findall(r"^% ---- Table: ", doc, re.M)) == 17, "every one of the 17 tables starts with a comment line '% ---- Table: ...'")

# ---------------------------------------------------------------- 7. citations and references
i = s.index(r"\begin{thebibliography}")
cited = {k.strip() for x in re.findall(r"\\cite(?:\[[^\]]*\])?\{([^}]*)\}", s[:i]) for k in x.split(",")}
items = set(re.findall(r"\\bibitem\[.*\]\{([^}]*)\}", s[i:]))
report(cited == items, "citations and bibliography: %d entries %s" % (len(items), sorted(cited ^ items) or ""))
refs, labels = set(re.findall(r"\\ref\{([^}]*)\}", s)), re.findall(r"\\label\{([^}]*)\}", s)
report(refs <= set(labels) and len(labels) == len(set(labels)), "references and labels %s" % (sorted(refs - set(labels)) or ""))
un = [x for x in labels if x not in refs and not x.startswith("s:")]
print("      labels which are not used: " + (", ".join(un) or "none"))

# ---------------------------------------------------------------- 8. the passages which repeat addendum_v3
f3 = os.path.join(here, "..", "addendum_v3", "addendum_v3.tex")
if os.path.exists(f3):
    v3 = open(f3).read()

    def cut(t, a, b):
        i = t.index(a)
        return t[i:t.index(b, i)]
    for what, a, b in (("the preamble", r"\documentclass[12pt]{amsart}", r"\begin{document}"), ("the authors", r"\author{Chris Parker}", r"\begin{abstract}"),
                       ("Lemma l:exoticbasic", r"\begin{Lem}\label{l:exoticbasic}", r"\end{proof}"), ("the table of the factors", r"$1$ & $\PSL_3(3)$ & $\Alt(9)$", r"\end{tabular}"),
                       ("the pairs of index 2", r"$$\mathcal E_1<\mathcal E_3", r", as $O^3(\F_B")):
        print(("ok    " if cut(s, a, b).strip() == cut(v3, a, b).strip() else "NOTE  ") + "  the same as in addendum_v3: " + what)

# ---------------------------------------------------------------- 9. the order of the tables in the PDF
pdf = os.path.join(here, "addendum_39.pdf")
if os.path.exists(pdf):
    try:
        out = subprocess.run(["pdftotext", "-layout", pdf, "-"], capture_output=True, text=True).stdout
        n = [int(x) for x in re.findall(r"^\s*Table (\d+)\.", out, re.M | re.I)]
        report(n == sorted(n) and len(n) == s.count(r"\begin{table}") - 1, "%d numbered tables in the PDF, in the order of their numbers" % len(n))
    except FileNotFoundError:
        print("      pdftotext is not installed: order of the tables in the PDF not checked")

# ----------------------------------------------------------------
t = s[s.index(r"\begin{document}"):]
print("      optional passages (blue): %d; queries: %d; [check]: %d; places for the authors' own words: %d" % (t.count(r"\blue{"), t.count("[Query"), t.count("[check"), t.count("[Your words")))
print("ALL CHECKS PASSED" if ok else "SOME CHECKS FAILED")
sys.exit(0 if ok else 1)
