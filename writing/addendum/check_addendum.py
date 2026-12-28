#!/usr/bin/env python3
"""Checks of addendum.tex, to be run after editing it (about five seconds; Python 3.8 or later, no other
program is needed, but the last check uses pdftotext if it is installed):

    python3 writing/addendum/check_addendum.py

It compares the paper with the data of the computations in this repository.

A. the orders 3^8, 5^7, 7^6
   1. the rows of the tables of fusion systems are those of the tables in computations/order38/tables,
      order57/tables and order76/tables (in some tables the columns have another order, see PERM);
   2. the ten direct products.  The paper describes the fusion systems on them by their constituents.
      The description is encoded in SPEC; it must give exactly the fusion systems of the tables, and the
      numbers in the tables of the direct products, and the index sets in the text, must be those of SPEC;
   3. the numbers of fusion systems and of exotic fusion systems in the theorems of Section 2.
B. the order 3^9
   1. the theorem and the table of the groups against the stored fusion systems
      (computations/order39/data/systems) and the invariants computed by GAP
      (computations/order39/validation/paper39);
   2. the tables of fusion systems: the groups Out_F(E) and Out_F(S), row by row;
   3. the sixteen direct products of two groups, as in A.2, and the table of the factors;
   4. the 21 groups S(a,1,c).
C. the tables of the section on the computation: sums, agreement with each other, with the lists of
   survivors and with the progress tables in computations/order39.
D. the families: the numbers of groups and fusion systems of order 3^10 (the formulas are checked by
   computations/families/general/check_two_families.py).
E. the orders 5^8 and 7^7
   1. the tables of fusion systems, row by row, against the fusion systems stored in results/5_8 and results/7_7: the
      order of Out_F(S), the orders of the automizers and the numbers of S-classes of essential subgroups;
   2. the three direct products, as in A.2, against the stored fusion systems;
   3. the two theorems, and the numbers of groups in the section on the computation.
F. the folder results/ contains as many fusion systems on each group as the theorems say; the marks realizable and exotic.
   The three tables of the introduction (summary, types of groups, simple exotic fusion systems), the numbers in the section
   on simple fusion systems and the lists at the beginning of the six sections with the fusion systems are compared with
   results/index.tsv.
G. the form of the file: one line for each row of a table, no question marks among the examples, citations
   and bibliography, references and labels, the order of the tables in addendum.pdf, and the numbers of sections and
   statements of the paper that are quoted in the README files of this repository.

It also reports how many optional passages (blue), queries and places for the authors' own words are left.
"""
import collections
import glob
import itertools
import lzma
import os
import re
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
root = os.path.join(here, "..", "..")
comp = os.path.join(root, "computations")
val = os.path.join(comp, "order39", "validation", "paper39")
s = open(os.path.join(here, "addendum.tex")).read()
doc = s[s.index(r"\begin{document}"):]

ROW = re.compile(r"^\$ ?\d+\$ &")
ok = True
theorem_counts = {}         # (order, group) -> number of fusion systems in the theorems


def report(cond, msg):
    global ok
    print(("ok    " if cond else "FAILED") + "  " + msg.rstrip())
    ok = ok and bool(cond)


def cells(l):
    """the cells of a table row"""
    l = re.sub(r"\s*\\\\\s*(\\hline)?\s*$", "", l.rstrip())
    return [c.strip() for c in l.split("&")]


def rows(txt):
    return [cells(l) for l in txt.split("\n") if ROW.match(l)]


def read(*path):
    return open(os.path.join(comp, *path)).read()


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


def plain(x):
    return x.strip().strip("$").strip()



# ========================================================================= A. the orders 3^8, 5^7, 7^6
# the tables of the file, by label
tables, heads = {}, {}
for t in re.findall(r"\\begin\{table\}.*?\\end\{table\}", s, re.S):
    m = re.search(r"\\label\{([^}]*)\}", t)
    if m:
        tables[m.group(1)] = rows(t)
        h = [l for l in t.split("\n") if l.startswith("$\\F$ &")]
        if h:
            heads[m.group(1)] = cells(h[0])

# ---------------- the rows of the tables
def handmade(label, *path):
    """the rows after the line `% ---- label' in a file with tables which were written by hand"""
    t = read(*path)
    return rows(t[t.index("% ---- " + label + "\n"):].split("% ---- ")[1])


def number(r):
    return int(r[0].strip("$ "))


def renumber(rs):
    return [["$%d$" % k] + r[1:] for k, r in enumerate(rs, 1)]


GENERATED = {
    "704128.t": rows(read("order38", "tables", "systems", "sys_704128.tex")),
    "704148.t": rows(read("order38", "tables", "systems", "sys_704148.tex")),
    "704154.t": rows(read("order38", "tables", "systems", "sys_704154.tex")),
    # the six fusion systems on W x W which are not built from the factors
    "528387.t": renumber([r for r in rows(read("order38", "tables", "systems", "prod_528387.tex")) if r[1] == "$-$"]),
    "7^6.262t0": rows(read("order76", "tables", "sys_262_factors.tex")),
    "7^6.302t": rows(read("order76", "tables", "sys_302.tex")),
    # the unipotent radicals called E_1, E_2, E_3 in the generated table are Q_1, Q_2, Q_3 here, as in [PS21, A.5.7]
    "7^6.773t": [[c.replace("$E_1\\sim_\\F E_3$", "$Q_1\\sim_\\F Q_3$") for c in r]
                 for r in rows(read("order76", "tables", "sys_773.tex"))],
    "7^6.780t": rows(read("order76", "tables", "sys_780.tex")),
    "7^6.794t1": rows(read("order76", "tables", "sys_794_1.tex")),
    "7^6.794t2": rows(read("order76", "tables", "sys_794_2.tex")),
    "7^6.807t": rows(read("order76", "tables", "sys_807.tex")),
}
for lab in ("3^8.2221t", "3^8.2223t", "3^8.2224t", "3^8.2225t", "3^8.2226t"):
    # the exotic fusion systems of [DRV07] are called F_DRV(3^8,i) here, as in the original paper
    GENERATED[lab] = [[c.replace("$\\F(3^8,", "$\\FDRV(3^8,") for c in r]
                      for r in handmade(lab, "order38", "tables", "systems", "maxclass.tex")]
GENERATED["5^7.1287t"] = handmade("5^7.1287t", "order57", "tables", "sys_1287.tex")
GENERATED["5^7.23224t"] = handmade("5^7.23224t", "order57", "tables", "sys_23224.tex")
# the columns of the generated table in the order of the columns of the file
PERM = {
    # j, E_0^(1), E_0^(2), A^(1), A^(2), V_0^(1), V_0^(2), T, S, Example  ->  A^(1), V_0^(1), E_0^(1), T
    "528387.t": [0, 4, 6, 2, 8, 9, 10],
    # S, |V^F|, V, |W^F|, W  ->  V, |V^F|, W, |W^F|, S
    "7^6.262t0": [0, 3, 2, 5, 4, 1, 6],
    # V_0, E_0, gamma_1  ->  A = gamma_1, V_0, E_0
    "5^7.1287t": [0, 3, 1, 2, 4, 5],
    # A, Q, E  ->  A, V_0 = E, E_0 = Q
    "5^7.23224t": [0, 1, 3, 2, 4, 5],
    # E_1 = 7^{1+4}, E_2 = 7^4  ->  Q = E_2, R = E_1, as in [PS21, A.5.8]
    "7^6.780t": [0, 2, 1, 3, 4],
}


def same(a, b):
    """equal up to spaces after the opening dollar sign of the number"""
    return [[c.replace("$ ", "$") for c in r] for r in a] == [[c.replace("$ ", "$") for c in r] for r in b]


bad = []
for lab, ref in GENERATED.items():
    if lab in PERM:
        ref = [[r[k] for k in PERM[lab]] for r in ref]
    if lab not in tables or not same(tables[lab], ref):
        bad.append(lab)
report(not bad, "rows of %d tables agree with the generated tables%s"
       % (len(GENERATED), "" if not bad else "; different: " + ", ".join(bad)))

# ---------------- the direct products
# The fusion systems on the factors: family -> number of fusion systems, the realizable ones, and for
# each index k > 1 the fusion systems with a normal subsystem of index k (Section 2.2).
FAM = {
    "E3": dict(n=4, real={1, 2, 3, 4}, sub={2: {3, 4}}),                    # 3^{1+2}_+
    "W": dict(n=6, real={1, 3, 4, 5}, sub={2: {4, 5, 6}}),                  # SmallGroup(3^4,7)
    "X": dict(n=2, real=set(), sub={2: {2}}),                               # SmallGroup(3^4,8)
    "Y": dict(n=7, real={1, 4, 5}, sub={2: {5, 6, 7}}),                     # SmallGroup(3^4,9)
    "B": dict(n=7, real={1, 7}, sub={2: {7}}),                              # SmallGroup(3^5,26)
    "C": dict(n=9, real={1, 2, 5, 6, 7, 8}, sub={2: {6, 7, 8, 9}}),         # SmallGroup(3^5,51)
    "L": dict(n=3, real={1, 2, 3}, sub={2: {2}}),                           # 5^{1+2}_+
    "P": dict(n=30, real={1, 11, 21, 22, 23, 26},                           # SmallGroup(5^4,7)
              sub={2: set(range(11, 21)) | {23, 24, 25, 26, 28, 29, 30}, 4: {23, 24, 25, 28, 29, 30}}),
    "Q": dict(n=58, real={12, 20, 53}, sub={2: {12, 14, 17, 21, 36, 39, 44, 47, 52, 53, 56, 58}}),    # SmallGroup(5^5,30)
    "P7": dict(n=8, real={3, 6}, sub={2: {2, 6, 7, 8}, 3: {5, 8}}),         # SmallGroup(7^4,7)
    "E7": dict(n=13, real=set(range(1, 14)) - {8, 10, 13},                  # 7^{1+2}_+
               sub={2: {4, 6, 9, 11, 12, 13}, 3: {7}, 6: {11}}),
}
# the groups X of order 2k of the fusion systems (F wr 2)_X
WREATH_X = {2: ["4", "2\\times 2"], 3: ["6", "\\Sym(3)"], 4: ["8", "4\\times2", "\\Dih(8)", "\\mathrm Q_8"], 6: ["\\Dih(12)"]}
# group -> (p, n, the families of the two factors, number of fusion systems not built from the factors,
#           generated tables)
SPEC = {
    528387: (3, 8, ("W", "W"), 6, [("order38", "tables", "systems", "prod_528387.tex")]),
    528389: (3, 8, ("W", "X"), 0, [("order38", "tables", "systems", "prod_528389.tex")]),
    528391: (3, 8, ("W", "Y"), 0, [("order38", "tables", "systems", "prod_528391.tex")]),
    528436: (3, 8, ("X", "X"), 0, [("order38", "tables", "systems", "prod_528436.tex")]),
    528438: (3, 8, ("X", "Y"), 0, [("order38", "tables", "systems", "prod_528438.tex")]),
    528472: (3, 8, ("Y", "Y"), 0, [("order38", "tables", "systems", "prod_528472.tex")]),
    798624: (3, 8, ("E3", "B"), 0, [("order38", "tables", "systems", "prod_798624.tex")]),
    1387745: (3, 8, ("E3", "C"), 0, [("order38", "tables", "systems", "prod_1387745.tex")]),
    32953: (5, 7, ("L", "P"), 0, [("order57", "tables", "prod_32953.tex")]),
    262: (7, 6, ("E7", "E7"), 0, [("order76", "tables", "prod_262_%d.tex" % k) for k in (1, 2, 3)]),
}


def constructions(f1, f2):
    """the fusion systems built from the factors: (kind, k or X, (a, b)) -> realizable?"""
    F1, F2 = FAM[f1], FAM[f2]
    res = {}
    both = lambda a, b: a in F1["real"] and b in F2["real"]
    for a in range(1, F1["n"] + 1):
        for b in range(1, F2["n"] + 1):
            if f1 != f2 or a <= b:
                res[("product", None, (a, b))] = both(a, b)
    for k in sorted(set(F1["sub"]) & set(F2["sub"])):
        for a in sorted(F1["sub"][k]):
            for b in sorted(F2["sub"][k]):
                if f1 != f2 or a <= b:
                    res[("diagonal", k, (a, b))] = both(a, b)
                    if k == 4:      # the quotient is cyclic of order 4 and has two automorphisms: the types 4 and 4'
                        res[("diagonal", "4'", (a, b))] = both(a, b)
    if f1 == f2:
        for a in range(1, F1["n"] + 1):
            res[("wreath", None, (a, a))] = a in F1["real"]
        for k in sorted(F1["sub"]):
            for a in sorted(F1["sub"][k]):
                for x in WREATH_X[k]:
                    res[("wreath", x, (a, a))] = a in F1["real"]
    return res


FACTOR = r"(?:\\mathcal ([A-Z])_\{?(\d+)\}?|\\F\(5\^4,7,(\d+)\))"


def factor(m, k):
    """(letter, index) of the k-th factor matched by FACTOR"""
    letter, a, b = m.group(3 * k + 1), m.group(3 * k + 2), m.group(3 * k + 3)
    return ("P", int(b)) if b else (letter, int(a))


def parse(desc, fams):
    """a Description cell of a generated table -> (kind, k or X, (a, b)), with the factors in the order fams"""
    d = desc.strip("$")
    letters = dict((f[0], f) for f in fams)      # E -> E3 or E7

    def pair(x, y):
        x, y = (letters[x[0]], x[1]), (letters[y[0]], y[1])
        if fams[0] == fams[1]:
            a, b = sorted((x[1], y[1]))
        else:
            (a,), (b,) = [[t[1] for t in (x, y) if t[0] == f] for f in fams]
        return (a, b)
    m = re.fullmatch(FACTOR + r"\\times ?" + FACTOR, d)
    if m:
        return ("product", None, pair(factor(m, 0), factor(m, 1)))
    m = re.fullmatch(r"\(" + FACTOR + r"\\times ?" + FACTOR + r"\)_\{\\triangle ?(\d*)\}", d)
    if m:
        return ("diagonal", int(m.group(7) or 2), pair(factor(m, 0), factor(m, 1)))
    m = re.fullmatch(FACTOR + r"\\wr 2", d)
    if m:
        return ("wreath", None, pair(factor(m, 0), factor(m, 0)))
    m = re.fullmatch(r"\(" + FACTOR + r"\\wr 2\)_\{(.*)\}", d)
    if m:
        return ("wreath", m.group(4), pair(factor(m, 0), factor(m, 0)))
    assert d == "-", desc
    return ("other", None, None)


def fmt(xs):
    return "\\{" + ",".join(str(x) for x in sorted(xs)) + "\\}"


def section(label):
    """the text from a label to the next heading"""
    a = s.index("\\label{%s}" % label)
    return s[a:min(x for x in (s.find(h, a) for h in ("\\subsubsection*{", "\\subsection{", "\\section{", "\\part{")) if x > 0)]


def num0(x):
    """the number in a cell of a table; an empty cell is 0"""
    return int(plain(x)) if plain(x) else 0


# the names of the factors in the tables of the direct products
SYMBOL = {"E3": "3^{1+2}_+", "W": "W", "X": "X", "Y": "Y", "B": "B", "C": "C", "L": "5^{1+2}_+", "P": "5^4\\#7", "Q": "5^5\\#30", "E7": "7^{1+2}_+",
          "P7": "7^4\\#7"}


def together(label):
    """the last row of a table of direct products, without the cell `together'"""
    r = [l for l in table(label) if "together" in l]
    assert len(r) == 1
    return [num0(c) for c in cells(r[0])[1:]]


FAM_A, WREATH_A = FAM, WREATH_X      # used again in part E
spec_counts = {}
bad_data, bad_text = [], []
sum38 = [0] * 7
for g, (p, n, fams, others, files) in SPEC.items():
    cons = constructions(*fams)
    gen = sum((rows(read(*f)) for f in files), [])
    got = {}
    nother = 0
    for r in gen:
        key = parse(r[1], fams)
        real = r[-1] != "$-$"
        if key[0] == "other":
            nother += 1
            if not real:
                bad_data.append("%d: a fusion system not built from the factors is exotic" % g)
            continue
        if key in got:
            bad_data.append("%d: %s twice" % (g, r[1]))
        got[key] = real
    if got != cons:
        only_spec = sorted(set(cons) - set(got), key=str)
        only_gen = sorted(set(got) - set(cons), key=str)
        diff = sorted((k for k in set(cons) & set(got) if cons[k] != got[k]), key=str)
        bad_data.append("%d: not in the tables %s, not in SPEC %s, realizability %s" % (g, only_spec, only_gen, diff))
    if nother != others:
        bad_data.append("%d: %d fusion systems not built from the factors" % (g, nother))
    kinds = lambda kind: [k for k in cons if k[0] == kind]
    P, D, Wr = len(kinds("product")), len(kinds("diagonal")), len(kinds("wreath"))
    R = sum(cons.values()) + others          # the fusion systems not built from the factors are realizable
    N = len(cons) + others
    spec_counts[g] = (N, N - R)
    # ---- (b) the numbers in the table of the direct products of order 3^8, and the text for the two other groups
    F1, F2 = FAM[fams[0]], FAM[fams[1]]
    if n == 8:
        want = [P, D, Wr, others, N, R, N - R]
        row = [r for r in body("t:products38") if r[0] == "$%d$" % g]
        if len(row) != 1 or plain(row[0][1]) != "\\times ".join(SYMBOL[f] for f in fams) or [num0(c) for c in row[0][2:]] != want:
            bad_text.append("%d: the row of t:products38 should contain %s" % (g, want))
        sum38 = [x + y for x, y in zip(sum38, want)]
        continue
    if g == 32953:
        t = section("5^7.32953")
        assert F1["sub"][2] == {2} and F1["real"] == {1, 2, 3}
        need = ["$%d$ products" % P, "$%d$ diagonal fusion systems $(\\mathcal L_2\\times\\F(5^4,7,b))_\\triangle$" % D,
                "$b\\in\\{11,\\dots,20\\}\\cup%s$" % fmt(x for x in F2["sub"][2] if x > 20),
                "all $%d$ fusion systems" % N, "The $%d$ of them with $b\\in%s$ are realizable and the other $%d$ are exotic" % (R, fmt(F2["real"]), N - R),
                "those with $j\\in%s$ are realizable" % fmt(F2["real"]), "$1\\le j\\le %d$" % F2["n"]]
    else:
        assert g == 262
        t = section("7^6.262")
        d2 = len([k for k in cons if k[0] == "diagonal" and k[1] == 2])
        w2 = len([k for k in cons if k[0] == "wreath" and k[1] in WREATH_X[2]])
        assert D == d2 + 2 and Wr == F1["n"] + w2 + 3 and F1["sub"][3] == {7} and F1["sub"][6] == {11}
        need = ["The $%d$ fusion systems on $S$ are" % N, "the $%d$ products" % P, "the $%d$ diagonal fusion systems" % d2,
                "in $%s$" % fmt(F1["sub"][2]), "the two diagonal fusion systems $(\\mathcal E_7\\times\\mathcal E_7)_{\\triangle 3}$",
                "$(\\mathcal E_{11}\\times\\mathcal E_{11})_{\\triangle 6}$",
                "$%d$ fusion systems of wreath type: the $%d$ fusion systems $\\mathcal E_a\\wr 2$" % (Wr, F1["n"]),
                "the $%d$ fusion systems $(\\mathcal E_a\\wr 2)_4$ and $(\\mathcal E_a\\wr 2)_{2\\times2}$ with $a\\in%s$" % (w2, fmt(F1["sub"][2])),
                "$(\\mathcal E_7\\wr 2)_{\\Sym(3)}$, $(\\mathcal E_7\\wr 2)_6$ and $(\\mathcal E_{11}\\wr 2)_{\\Dih(12)}$",
                "The $%d$ fusion systems whose constituents are among the %s realizable" % (R, {10: "ten"}[len(F1["real"])]),
                "The other $%d$, those with a constituent $\\mathcal E_8$, $\\mathcal E_{10}$ or $\\mathcal E_{13}$, are exotic" % (N - R),
                "$\\mathcal E_1,\\dots,\\mathcal E_{%d}$ for the $%d$ saturated" % (F1["n"], F1["n"])]
        assert set(range(1, 14)) - F1["real"] == {8, 10, 13}
        # the pairs F' < F
        m = re.search(r"are (.*?) of index \$2\$, (.*?) of index \$3\$ and (.*?) of index \$6\$", t)
        pairs = dict((k, set(int(x) for x in re.findall(r"<\\mathcal E_\{?(\d+)\}?", m.group(i)))) for i, k in ((1, 2), (2, 3), (3, 6)))
        if pairs != F1["sub"]:
            bad_text.append("262: the pairs F' < F")
    miss = [x for x in need if x not in t]
    if miss:
        bad_text.append("%d: not found in the text: %s" % (g, miss))
if sum38 != together("t:products38"):
    bad_text.append("the last row of t:products38 should contain %s" % sum38)
report(not bad_data, "direct products: the description by constituents gives exactly the %d fusion systems of the generated tables%s"
       % (sum(v[0] for v in spec_counts.values()), "" if not bad_data else "; " + "; ".join(bad_data)))
report(not bad_text, "direct products of order 3^8, 5^7 and 7^6: the numbers and index sets%s" % ("" if not bad_text else "; " + "; ".join(bad_text)))

# ---- (c) the table of the fusion systems on the factors of order 3^8 and the pairs F' < F
i = s.index("\\label{t:factors38}")
t = s[i:s.index("\\end{table}", i)]
order = ["E3", "W", "X", "Y", "B", "C"]
good = [c.strip("$") for c in cells([l for l in t.split("\n") if l.startswith("$j$")][0])] == \
    ["j"] + ["\\mathcal %s_j" % f[0] for f in order]
col = dict((f, {}) for f in order)
for l in t.split("\n"):
    m = re.match(r"^\$(\d+)\$ &", l)
    if m:
        c = [x.strip() for x in re.sub(r"\s*\\\\\s*(\\hline)?\s*$", "", l).split("&")]
        good = good and len(c) == 7
        for f, x in zip(order, c[1:]):
            if x:
                col[f][int(m.group(1))] = x != "$-$"
for f in order:
    good = good and sorted(col[f]) == list(range(1, FAM[f]["n"] + 1)) and set(a for a in col[f] if col[f][a]) == FAM[f]["real"]
i = s.index("The pairs $\\F'<\\F$ of index $2$")
t = s[i:s.index("where $\\F_B(\\PGL_3(19))$", i)]
for f in order:
    larger = set(int(x) for x in re.findall(r"<\\mathcal %s_(\d)" % f[0], t))
    smaller = set(int(x) for x in re.findall(r"\\mathcal %s_(\d)<" % f[0], t))
    good = good and larger == FAM[f]["sub"][2] and (f == "B" or len(smaller) == len(larger))
report(good, "the table of the fusion systems on the factors of order 3^8 and the pairs F' < F")

# ---------------- the theorems
def last(r):
    return r[-1]


counts = dict((lab, (len(r), sum(1 for l in r if last(l) == "$-$" or "FDRV" in last(l)))) for lab, r in tables.items())
where = {"Thmp^8": {2221: ["3^8.2221t"], 2223: ["3^8.2223t"], 2224: ["3^8.2224t"], 2225: ["3^8.2225t"],
                    2226: ["3^8.2226t"], 704128: ["704128.t"], 704148: ["704148.t"], 704154: ["704154.t"]},
         "Thmp^7": {1287: ["5^7.1287t"], 23224: ["5^7.23224t"]},
         "Thmp^6": {302: ["7^6.302t"], 773: ["7^6.773t"], 780: ["7^6.780t"], 794: ["7^6.794t1", "7^6.794t2"],
                    807: ["7^6.807t"]}}
totals = {"Thmp^8": (305, 204), "Thmp^7": (147, 111), "Thmp^6": (273, 149)}
for thm in ("Thmp^8", "Thmp^7", "Thmp^6"):
    a = s.index("\\begin{Thm}\\label{%s}" % thm)
    statement = s[a:s.index("\\end{Thm}", a)]
    n = e = 0
    good = True
    for g, sfs, exo in re.findall(r"^\$(\d+)\$ & \$\d+\$ & \w+ & \$(\d+)\$ & \$(\d+)\$ &", statement, re.M):
        g, sfs, exo = int(g), int(sfs), int(exo)
        n += sfs
        e += exo
        theorem_counts[{"Thmp^8": "3_8", "Thmp^7": "5_7", "Thmp^6": "7_6"}[thm], str(g)] = sfs
        if g in where[thm]:
            got = tuple(map(sum, zip(*[counts[l] for l in where[thm][g]])))
        elif g in SPEC:
            got = spec_counts[g]
        else:       # the six groups M' and M_f of order 5^7, one exotic fusion system each
            got = counts["5^7.1297t"] if thm == "Thmp^7" else None
        if got != (sfs, exo):
            good = False
            print("        SmallGroup(%s,%d): %s in the theorem, %s in the tables" % (thm[-3:], g, (sfs, exo), got))
    good = good and (n, e) == totals[thm]
    good = good and "the $%d$ saturated fusion systems" % n in statement and "$%d$ are exotic" % e in statement
    good = good and "$%d$ are fusion systems of finite groups" % (n - e) in statement
    report(good, "Theorem with label %s: %d fusion systems, %d exotic" % (thm, n, e))
report(counts.get("5^7.1297t") == (1, 1) and len(re.findall(r"^\$1\d\d\d\$ & \$4\$ & no & \$1\$ & \$1\$ & \\ref\{5\^7\.1297\}", s, re.M)) == 6,
       "the six groups M' and M_f")

# ==================================================================================== B. the order 3^9
def stored(name):
    return len(re.findall(r"\bdesc\s*:=", open(os.path.join(comp, "order39", "data", "systems", name + ".g")).read()))


def lines(*path):
    out = []
    for f in sorted(glob.glob(os.path.join(val, *path))):
        out += open(f).read().split("\n")
    return out


# ---------------- the theorem of the introduction
i = s.index(r"\begin{Thm}\label{Thmp^9}")
thm = s[i:s.index(r"\end{Thm}", i)]
rows = [cells(l) for l in thm.split("\n") if l.startswith("$") and l.count("&") == 7]
# the labels of the groups in the computation: ../../results/build/groups39.g
names, grid = {}, {}
FIELD9 = {"0": "0", "1": "1", "w1": r"\omega", "w2": r"\omega^2", "w3": r"\omega^3", "w4": "-1", "w5": r"\omega^5", "w6": r"\omega^6", "w7": r"\omega^7"}
UTNAME = {"UT3_27": r"$\mathrm{UT}_3(27)$", "UT3_3_x_UT3_9": r"$3^{1+2}_+\times\mathrm{UT}_3(9)$", "UT3_3_x_UT3_3_x_UT3_3": "$(3^{1+2}_+)^3$"}
for f, lab in re.findall(r'^\[ "([^"]*)", "[^"]*", "([^"]*)",', open(os.path.join(root, "results", "build", "groups39.g")).read(), re.M):
    m = re.fullmatch(r"S_(\w+?)_1_(\w+)", f)
    if m:
        grid[(FIELD9[m.group(1)], FIELD9[m.group(2)])] = lab
    else:
        names[UTNAME.get(f, "$%s$" % f)] = lab
theorem, ngroups, nsys, nex = {}, 0, 0, 0
for r in rows:
    k = re.match(r"\$(\d+)\\times (\d+)\$", r[3])
    e = re.match(r"\$(\d+)\\times (\d+)\$", r[4])
    g, a, b = (int(k.group(1)), int(k.group(2)), int(e.group(2))) if k else (1, num(r[3]), num(r[4]))
    ngroups, nsys, nex = ngroups + g, nsys + g * a, nex + g * b
    theorem[r[0] if r[0] != "$-$" else r[6]] = (g, a, b, r[5])
    if r[0] != "$-$":
        theorem_counts["3_9", plain(r[0])] = a
report((ngroups, nsys, nex) == (52, 734, 322), "Theorem with label Thmp^9: %d groups, %d fusion systems, %d of them exotic" % (ngroups, nsys, nex))
report("the $734$ saturated fusion systems" in thm and "$412$ are fusion systems of finite groups and $322$ are exotic" in thm, "the totals in the statement of the theorem")
UTN = {r"$\PSL_3(27)$": "known.3", r"$\PSL_3(3)\times\PSL_3(9)$": "known.5", r"$\PSL_3(3)^3$": "known.6"}
bad = [n for n, (g, a, b, ref) in theorem.items() if g == 1 and stored(names.get(n) or UTN[n]) != a]
report(not bad and len([n for n in theorem if theorem[n][0] == 1]) == 31, "the numbers of fusion systems on 31 groups are those of the stored files " + str(bad))
for f, n in (("UT3_27", r"$\PSL_3(27)$"), ("UT3_3_x_UT3_9", r"$\PSL_3(3)\times\PSL_3(9)$"), ("UT3_3_x_UT3_3_x_UT3_3", r"$\PSL_3(3)^3$")):
    theorem_counts["3_9", f] = theorem[n][1]
two = [k for k in grid if k[0] != r"\omega" and k[1] in ("0", "1", "-1")]
report(len(grid) == 21 and len(two) == 6 and all(stored(grid[k]) == (2 if k in two else 1) for k in grid), "the 21 groups S(a,1,c): two fusion systems on 6 of them and one on the others, as stored")
used = set(names.values()) | set(grid.values()) | set(UTN.values())
have = {os.path.basename(f)[:-2] for f in glob.glob(os.path.join(comp, "order39", "data", "systems", "*.g"))}
for a, c in grid:
    f = "S_%s_1_%s" % tuple([k for k in FIELD9 if FIELD9[k] == x][0] for x in (a, c))
    theorem_counts["3_9", f] = 2 if (a, c) in two else 1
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
cm = open(os.path.join(comp, "order39", "data", "grps39_class_matrix.g")).read()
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
report(k in (5937876644, 5937876645) and not wrong and len([r for r in body("t:groups39") if re.fullmatch(r"\$\d+\$", r[0])]) == 28, "t:groups39: the 28 numbers in GRPS39 belong to descendants of the given parents " + str(wrong or ""))
report(all("from $%d$ to $%d$" % span[x] in s for x in ((2187, 6576), (729, 504))), "the two ranges of numbers in GRPS39 for the groups without a number")
report(not bad and n == 52 == len(inv), "t:groups39: the parent (its order), |Z(S)|, 3-rank, class and exponent of the 52 groups " + str(bad or ""))
bad = []
for r in rows:
    for f in (list(grid.values()) if "S(a,1,c)" in r[6] else [names.get(r[0]) or UTN[r[6]]]):
        if r[1] != "$%s$" % inv[f]["secrank"] or (r[2] == "yes") != (inv[f]["abmax"] != "0"):
            bad.append((r[0], r[6], f))
report(not bad, "the theorem: the columns `sec. rank' and `ab. ind. p' " + str(bad or ""))

# ---------------- the tables of fusion systems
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
t = section("3^9.89099491")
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

# ---------------- the direct products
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
SYMBOL9 = dict({"E": "3^{1+2}_+", "469": r"\mathrm{UT}_3(9)"}, **{f: f for f in "WXYBC"})
total = [0, 0]
rows39 = body("t:products39")[:-1]
bad = []
for g, (f1, f2) in SPEC.items():
    (n1, r1, p1), (n2, r2_, p2) = FAM[f1], FAM[f2]
    prod, diag, extra = n1 * n2, len(p1) * len(p2), EXTRA.get(g, 0)
    real = len(r1) * len(r2_) + sum(1 for a in p1 for b in p2 if a[1] in r1 and b[1] in r2_) + extra
    tot = prod + diag + extra
    total[0] += tot
    total[1] += tot - real
    name = SYMBOL9[f1] + r"\times " + SYMBOL9.get(f2, r"3^6\#" + f2)
    row = [r for r in rows39 if plain(r[1]).replace(r"\times\mathrm", r"\times \mathrm") == name]
    if len(row) != 1 or row[0][0] != ("$%s$" % g if g.isdigit() else "$-$") or [num0(c) for c in row[0][2:]] != [prod, diag, extra, tot, real, tot - real] \
            or theorem["$%s$" % g] != (1, tot, tot - real, r"\ref{3^9.products}"):
        bad.append((g, [prod, diag, extra, tot, real, tot - real], row, theorem["$%s$" % g]))
total[0] += theorem[r"$\PSL_3(3)^3$"][1]
last = [r for r in rows39 if r[1] == "$(3^{1+2}_+)^3$"]
report(not bad and len(rows39) == 17 and len(last) == 1 and [num0(c) for c in last[0][-3:]] == [100, 100, 0] and together("t:products39")[-3:] == [total[0], total[0] - total[1], total[1]] == [649, 386, 263],
       "t:products39: seventeen direct products with %d fusion systems, %d of them exotic %s" % (total[0], total[1], bad or ""))
report(23 + 23 + 27 + 27 == theorem[r"$\PSL_3(3)^3$"][1] == 60 + 44 - 4, "PSL_3(3)^3: 100 fusion systems")
col = {"E": 1, "W": 2, "X": 3, "Y": 4, "B": 5, "C": 6}
a = {f: [plain(r[k]) for r in body("t:factors38")] for f, k in col.items()}
b = {f: [plain(r[k]) for r in body("t:factors39b")] for f, k in {"95": 1, "149": 2, "307": 3, "321": 4, "479": 5}.items()}
for f, c in {**a, **b}.items():
    c = [x for x in c if x]
    if (len(c), {j for j, x in enumerate(c, 1) if x != "-"}) != FAM[f][:2]:
        report(False, "the column for the factor " + f)
report(True, "the tables of the factors: number of fusion systems and the realizable ones")


def index_set(x):
    """a list like 2,10^2,11,\\dots,20 -> how often each number occurs"""
    c = collections.Counter()
    x = plain(x).split(",")
    for k, y in enumerate(x):
        if y == r"\dots":
            c.update(range(int(x[k - 1]) + 1, int(x[k + 1])))
        elif y != "none":
            j, _, m = y.partition("^")
            c[int(j)] += int(m or 1)
    return c


FACTORS = {"3^{1+2}_+": "E3", r"W=3^4\#7": "W", r"X=3^4\#8": "X", r"Y=3^4\#9": "Y", r"B=3^5\#26": "B", r"C=3^5\#51": "C", r"\mathrm{UT}_3(9)=3^6\#469": "469",
           "5^{1+2}_+": "L", r"5^4\#7": "P", r"5^5\#30": "Q", "7^{1+2}_+": "E7", r"7^4\#7": "P7"}
factor_of = {}
bad, seen = [], set()
for r in body("t:factors"):
    f = FACTORS.get(plain(r[0])) or r[0].strip("$").split("\\#")[1]
    seen.add(f)
    n, x = num(r[3]), r[4]
    factor_of[f] = [n, x, set(index_set(r[5]))]
    everything = set(range(1, n + 1))
    real = everything if x == "all" else everything - set(index_set(x[11:])) if x.startswith("all except ") else set(index_set(x))
    factor_of[f][1] = real
    b = "E" if f == "E3" else f
    if b in FAM and (n, real, index_set(r[5])) != (FAM[b][0], FAM[b][1], collections.Counter(y for _, y in FAM[b][2])):
        bad.append(f)
    if f in FAM_A and (n, real, set(index_set(r[5]))) != (FAM_A[f]["n"], FAM_A[f]["real"], FAM_A[f]["sub"].get(2, set())):
        bad.append(f)
report(not bad and seen == set(FAM_A) | set(FAM) - {"E"} and len(seen) == 21, "t:factors: the 21 factors, the numbers of fusion systems, the realizable ones and those with a subsystem of index 2 %s" % (bad or ""))
t = section("s:constructions")
need = ["$\\F(5^4,7,j)$ with $j\\in%s$ has one of index $4$" % fmt(FAM_A["P"]["sub"][4]), "$\\F(7^4,7,j)$ with $j\\in%s$ has one of index $3$" % fmt(FAM_A["P7"]["sub"][3]),
        "there is one of index $3$ in $\\mathcal E_7$ and one of index $6$ in $\\mathcal E_{11}$",
        "$6\\cdot7=42$ products", "$3\\cdot3=9$ diagonal fusion systems", "with $a\\in%s$ and $b\\in%s$. Of these $51$" % (fmt(FAM_A["W"]["sub"][2]), fmt(FAM_A["Y"]["sub"][2])),
        "the $14$ with $a\\in%s$ and $b\\in%s$ are realizable, and the other $37$ are exotic" % (fmt(FAM_A["W"]["real"]), fmt(FAM_A["Y"]["real"]))]
miss = [x for x in need if x not in t]
report(FAM_A["E7"]["sub"][3] == {7} and FAM_A["E7"]["sub"][6] == {11} and spec_counts[528391] == (51, 37) and not miss, "the index sets and the example in the section on direct products %s" % (miss or ""))
i = s.index(r"The pairs $\F'<\F$ of index $2$ which are used")
txt = s[i:s.index(r"\F_B(\PGL_3(19))$ is not among", i)]
got = {f: sorted((int(x), int(y)) for x, y in re.findall(r"\\mathcal %s_(\d)<\\mathcal %s_(\d)" % (f, f), txt)) for f in "EWXYC"}
report(all(got[f] == sorted(FAM[f][2]) for f in got) and r"\F_B(\PGL_3(19))<\mathcal B_7" in txt, "the pairs of index 2 for the factors of order at most 3^5")
i = s.index(r"The pairs of index $2$ for the groups of order $3^6$, given by the numbers $j$, are")
txt = s[i:s.index(r"\end{itemize}", i)]
pairs = {}
for m in re.finditer(r"((?:\$\d+<\d+\$(?:, )?)+) for ((?:(?:, | and )?(?:for )?\$i=\d+\$)+)", txt):
    for k in re.findall(r"i=(\d+)", m.group(2)):
        pairs[k] = sorted((int(x), int(y)) for x, y in re.findall(r"(\d+)<(\d+)", m.group(1)))
good = all(pairs.get(k) == sorted(p for p in FAM[k][2] if p[0]) for k in ("95", "97", "98", "149", "307", "321", "479"))
report(good, "the pairs of index 2 for the factors of order 3^6 " + ("" if good else str(pairs)))

# ---------------- the groups S(a,1,c)
par = {}
P = {"0": "0", "w0": "1", "w1": r"\omega", "w2": r"\omega^2", "w3": r"\omega^3", "w4": "-1", "w5": r"\omega^5", "w6": r"\omega^6", "w7": r"\omega^7"}
for l in lines("Sabc", "*.out"):
    m = re.match(r"#PAR S_\d+ (\S+) .*class \((\w+),(\w+),(\w+)\) isomorphism true systems (\d)", l)
    if m and m.group(3) == "w0":
        par[(P[m.group(2)], P[m.group(4)])] = (m.group(1), int(m.group(5)))
report({k: v[0] for k, v in par.items()} == grid and all((v[1] == 2) == (k in two) for k, v in par.items()), "the names of the files for the 21 groups S(a,1,c)")

# =================================================================== C. the section on the computation
# ---------------- the orders 3^8, 5^7, 7^6 and 7^7
def lines_in(*path):
    return [l for l in read(*path).split("\n") if l.strip()]


st3 = dict((r[0], [num(x) for x in r[1:]]) for r in body("t:stagesthree"))
surv = {"$3^8$": (len(lines_in("order38", "data", "stage1a_survivors.txt")), len(lines_in("order38", "data", "stage1b_survivors.txt")))}
for o, d in (("$5^7$", "order57"), ("$7^6$", "order76")):
    survive = lambda f: len([l for l in lines_in(d, "data", f) if l.split(";")[1] == "survive"])
    surv[o] = (survive("stage1a.txt"), survive("stage1b.txt"))
want = {}
surv["$7^7$"] = (len(lines_in("order77", "data", "after_stage1a.txt")), len([l for l in lines_in("order77", "data", "survivors.txt") if l[0] != "#"]))
theorem_counts.update({("7_7", "2393"): 89, ("7_7", "111015"): 130})      # compared with the theorem in part E
for o, k in (("$3^8$", "3_8"), ("$5^7$", "5_7"), ("$7^6$", "7_6"), ("$7^7$", "7_7")):
    c = [v for (x, g), v in theorem_counts.items() if x == k]
    want[o] = [{"3_8": 1396077, "5_7": 34297, "7_6": 860, "7_7": 113147}[k], surv[o][0], surv[o][1], len(c), sum(c)]
report(st3 == want, "t:stagesthree: the numbers are those of the lists of survivors and of the theorems " + ("" if st3 == want else str((st3, want))))
# ---------------- the order 3^9
st = body("t:stages")
rs, al = st[:-1], cells(re.sub(r"\\multicolumn\{2\}\{\|c\|\}\{all\}", "all & ", [l for l in table("t:stages") if "multicolumn" in l][0]))
report([sum(num(r[k]) for r in rs) for k in range(2, 8)] == [num(al[k]) for k in range(2, 8)] == [5937876645, 21885686, 260336, 40679, 52, 734], "t:stages: the sums")
pt = body("t:parts")
rp, al = pt[:-1], cells(re.sub(r"\\multicolumn\{2\}\{\|c\|\}\{all\}", "all & ", [l for l in table("t:parts") if "multicolumn" in l][0]))
report([sum(num(r[k]) for r in rp) for k in range(4, 10)] == [num(al[k]) for k in range(4, 10)] == [933880326, 2060567, 156160, 19639, 34, 374], "t:parts: the sums")
txt = s[s.index(r"\label{s:122}"):s.index(r"\label{s:zmovers}")]
v = [int(x.replace(r"\,", "")) for x in re.findall(r"\$(\d+(?:\\,\d+)+)\$", txt)]
report(v == [88957516, 87994384, 724379, 359848, 3780, 2848, 359848] and v[2] + v[4] + v[5] + v[0] - v[1] - v[3] == num(rs[[plain(r[0]) + plain(r[1]) for r in rs].index("33")][3]), "the descendants of SmallGroup(3^6,122): the numbers add up to the number of groups treated for d(S) = 3 and 3-class 3")
fam_ = {(plain(r[0]), plain(r[1])): [num(r[k]) for k in range(2, 8)] for r in rs}
report(all(fam_[(d, "3")] == [sum(num(r[k]) for r in rp if plain(r[1]) == d) for k in range(4, 10)] for d in "45"), "the two tables agree for d(S) = 4, 5 and 3-class 3")
prog = {}
for l in open(os.path.join(comp, "order39", "PROGRESS_LOG.md")):
    m = re.match(r"\| r(\d)c(\d) \(rank \d, p-class \d\) \| (\d+) \|(.*)$", l)
    if m and "finished" in l:
        c = [x.strip() for x in m.group(4).split("|")]
        prog[(m.group(1), m.group(2))] = [int(m.group(3))] + [int(c[k]) for k in range(3)] + [int(c[4].split()[0])]
for l in open(os.path.join(comp, "order39", "README.md")):   # the small families, table with other columns
    m = re.match(r"\| r(\d)c(\d) \(rank \d, p-class \d\) \| (\d+) \| (\d+) \| (\d+) \| (\d+) of (\d+) \| (\d+) \|", l)
    if m and m.group(5) == m.group(6) == m.group(7):
        g = int(m.group(3))
        prog[(m.group(1), m.group(2))] = [g, g, int(m.group(4)), int(m.group(5)), int(m.group(8))]
chk = [k for k in prog if k in fam_ and k not in (("3", "3"), ("4", "3"), ("5", "3"), ("6", "3"))]
bad = [(k, prog[k], fam_[k]) for k in chk if prog[k] != fam_[k][:4] + fam_[k][5:]]
report(not bad and len(chk) == 21, "t:stages agrees with the progress table of computations/order39 for %d families %s" % (len(chk), bad or ""))

# ===================================================================================== D. the families
# ---------------- the groups of order 3^10
r310 = body("t:310")
g = [num(r[2]) for r in r310[:-1]]
n = [num(r[3]) for r in r310[:-1]]
found = {}
for l in open(os.path.join(comp, "families", "order3_10", "results.txt")):
    m = re.match(r"T_(\w+)_(\w+)_(\w+)\b(.*)", l.strip())
    if m:
        found[m.group(1, 2, 3)] = sorted(map(int, re.findall(r"Out_F\(S\)\| = (\d+)", m.group(4))))
report(sum(g) == num(r310[-1][2]) == len(found) == 54 and sum(a * b for a, b in zip(g, n)) == num(r310[-1][3]) == sum(map(len, found.values())) == 44,
       "t:310: 54 groups of order 3^10 with 44 fusion systems")
want = sorted(x for r in r310[:-1] for x in [sorted(map(int, re.findall(r"\d+", r[4])))] * num(r[2]))
report(want == sorted(found.values()), "t:310: the orders of Out_F(S) are those of the stored fusion systems")
for name, v in found.items():
    if v:
        theorem_counts["3_10", "T_%s_%s_%s" % name] = len(v)
# ================================================================================ E. the orders 5^8 and 7^7
def descs(o, g):
    """the descriptions of the fusion systems stored in results/"""
    return re.findall(r'desc\s*:=\s*"([^"]*)"', open(os.path.join(root, "results", o, g + ".g")).read().replace("\\\n", ""))


def stored_orders(d):
    """|Out_F(S)|, the orders of the automizers and the number of S-classes of essential subgroups in a description"""
    c = [(int(x), int(y)) for x, y in re.findall(r"\[(\d+) S-class\(es\)[^\]]*? of order (\d+)\]", d)]
    return int(re.search(r"\|Out_F\(S\)\| = (\d+)", d).group(1)), sorted(y for x, y in c), sum(x for x, y in c)


def closure(gens, mul, one):
    G, new = {one}, [one]
    while new:
        new = [z for z in {mul(x, g) for x in new for g in gens} if z not in G]
        G |= set(new)
    return len(G)


GROUPS = {r"\SL_2(5)": 120, r"\GL_2(5)": 480, r"\Sym(5)": 120, r"\Sym(3)": 6, r"\Dih(8)": 8, r"\SL_2(25)": 15600, r"\PSL_2(25)": 7800, r"\GL_2(25)": 374400,
          r"\Gamma\mathrm L_2(25)": 748800, r"G(4,4,7)": 4**6 * 5040, r"G(4,2,7)": 4**7 * 2520, r"G(4,1,7)^+": 4**7 * 2520, r"G(4,1,7)": 4**7 * 5040, r"W(D_7)": 2**6 * 5040, r"W(B_7)": 2**7 * 5040,
          r"W(A_7)": 40320, r"ZW(E_7)": 2 * 2903040, r"W(E_7)": 2903040, r"Z\times W(D_7)": 2**8 * 5040, r"Z\times W(A_7)": 4 * 40320}


def order(x):
    """the order of a group in the notation of these tables"""
    x = x.strip()
    if x.startswith("index"):
        return order(re.sub(r"^index \$?2\$? in ", "", x)) // 2
    x = x.strip("$").strip()
    if x in GROUPS:
        return GROUPS[x]
    if x == r"\GL_2(5)/\{\pm I\}":
        return 240
    m = re.fullmatch(r"(\\P?SL_2\(25\))\.\\langle(.*)\\rangle", x)
    if m:           # the subgroup of <delta,phi> = 24:2 or of ( <omega> x <delta> ).<phi> that is generated by these elements
        gens = []
        for g in m.group(2).split(","):
            e = {k: 0 for k in "wdf"}
            for y, k in re.findall(r"\\(omega|delta|varphi)(?:\^\{?(\d+)\}?)?", g):
                e[{"omega": "w", "delta": "d", "varphi": "f"}[y]] += int(k or 1)
            gens.append((e["w"], e["d"], e["f"]))
        big = m.group(1) == r"\SL_2(25)"        # delta has order 24 modulo SL_2(25), and order 2 modulo Omega_3(25)
        mul = lambda a, b: ((a[0] + 5 ** a[2] * b[0]) % 24, (a[1] + (5 ** a[2] if big else 1) * b[1]) % (24 if big else 2), (a[2] + b[2]) % 2)
        return GROUPS[m.group(1)] * closure([mul((0, 0, 0), g) for g in gens], mul, (0, 0, 0))
    # products and extensions: the operands at the top level
    parts, depth, cur = [], 0, ""
    y = x.replace(r"\times", "*").replace("{:}", "*").replace(r"\rtimes", "*").replace(" ", "")
    y = re.sub(r"(?<=[)\d])\.(?=[(\d\\])", "*", y)
    for c in y:
        depth += (c == "(") - (c == ")")
        if c == "*" and depth == 0:
            parts.append(cur)
            cur = ""
        else:
            cur += c
    parts.append(cur)
    if len(parts) > 1:
        n = 1
        for p in parts:
            n *= order(p)
        return n
    if y.startswith("(") and y.endswith(")"):
        return order(y[1:-1])
    m = re.fullmatch(r"(\d+)(?:\^\{?(\d+)\}?)?", y)
    if m:
        return int(m.group(1)) ** int(m.group(2) or 1)
    if y == r"4\wr2":
        return 32
    raise ValueError("no order known for " + x)


exotic58 = {}
for lab, g, first in (("t:Sb0", "S_0", 1), ("t:B0000", "7.1287.10020", 1), ("t:B0100", "7.1287.10120", 1), ("t:Alt35", "C5wrC5_x_C5_x_C5", 1), ("t:Sb25", "S_1", 2), ("t:Sb25", "S_w", 2)):
    rs = body(lab)
    if lab == "t:Sb25":
        i = [k for k, r in enumerate(rs) if r[0]]
        rs = rs[i[0]:i[1]] if g == "S_1" else rs[i[1]:]
    D, bad = descs("5_8", g), []
    for r, d in zip(rs, D):
        ess = [c for c in r[first:-2] if plain(c) not in ("-", "")]
        got = (order(r[-2]), sorted(order(c) for c in ess if r"\sim_\F" not in c), len(ess))
        if got != stored_orders(d):
            bad.append((r[first - 1], got, stored_orders(d)))
    exotic58[g] = sum(plain(r[-1]) == "-" for r in rs)
    theorem_counts["5_8", g] = len(rs)
    report(not bad and len(rs) == len(D), "%s: %d rows agree with results/5_8/%s.g: the orders of Out_F(S) and of the automizers, the numbers of S-classes %s" % (lab, len(rs), g, bad or ""))

# ---------------- the two tables for SmallGroup(7^7,2393)
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(comp, "order77", "scripts"))
try:
    import table_2393
    want = table_2393.table_rows()
    got = [cells(l) for lab in ("7^7.2393t1", "7^7.2393t2") for l in table(lab) if ROW.match(l)]
    report(got == want, "7^7.2393t1, 7^7.2393t2: the 89 rows agree with results/7_7/2393.g")
except AssertionError as err:
    report(False, "computations/order77/scripts/table_2393.py: %s" % err)

# ---------------- the three direct products
FAM, WREATH_X = FAM_A, WREATH_A
sum58 = [0] * 7
for o, g, fams, sec in (("5_8", "125_3_x_3125_30", ("L", "Q"), "5^8.3x5"), ("5_8", "625_7_x_625_7", ("P", "P"), "5^8.4x4"), ("7_7", "111015", ("E7", "P7"), "7^7.3x4")):
    cons, got = constructions(*fams), collections.Counter()
    for d in descs(o, g):
        x = d.split(":")[0]
        m = re.fullmatch(r"\(?(?:[LE]_(\d+)|F\(\d\^\d,\d+,(\d+)\)) x F\(\d\^\d,\d+,(\d+)\)(?:\)_diag(.*))?", x)
        if m:
            k = m.group(4)
            got["product" if k is None else "diagonal", None if k is None else {"": 2, "3": 3, "4": 4}.get(k, k), (int(m.group(1) or m.group(2)), int(m.group(3)))] += 1
        else:
            m = re.fullmatch(r"\(?F\(5\^4,7,(\d+)\) wr 2(?:\)_(.*))?", x)
            got["wreath", {None: None, "2x2": "2\\times 2", "4x2": "4\\times2", "Dih(8)": "\\Dih(8)", "Q_8": "\\mathrm Q_8"}.get(m.group(2), m.group(2)), (int(m.group(1)),) * 2] += 1
    n, e = len(cons), sum(not v for v in cons.values())
    theorem_counts[o, g] = n
    exotic58[g] = e
    kind = lambda t, k=0: len([x for x in cons if x[0] == t and (k == 0 or x[1] == k)])
    t = section(sec)
    F1, F2 = FAM[fams[0]], FAM[fams[1]]
    if o == "5_8":
        want = [kind("product"), kind("diagonal", 2), kind("diagonal", 4) + kind("diagonal", "4'"), kind("wreath"), n, n - e, e]
        row = [r for r in body("t:products58") if plain(r[0]) == "\\times ".join(SYMBOL[f] for f in fams)]
        report(len(row) == 1 and [num0(c) for c in row[0][1:]] == want, "t:products58: the row for results/5_8/%s.g %s" % (g, want))
        sum58 = [x + y for x, y in zip(sum58, want)]
    if sec == "5^8.3x5":
        need = ["$%d$ products" % kind("product"), "$%d$ diagonal fusion systems" % kind("diagonal"), "b\\in%s" % fmt(F2["sub"][2]), "The $%d$ fusion systems with $b\\in%s$ are realizable and the other $%d$ are exotic" % (n - e, fmt(F2["real"]), e),
                "those with $j\\in%s$ are realizable" % fmt(F2["real"]), "$1\\le j\\le %d$" % F2["n"]]
    elif sec == "5^8.4x4":
        rows4 = [(kind("product"), None), (kind("diagonal", 2), None), (kind("diagonal", 4) + kind("diagonal", "4'"), None), (kind("wreath", None), None),
                 (sum(kind("wreath", x) for x in WREATH_X[2]), None), (sum(kind("wreath", x) for x in WREATH_X[4]), None), (n, n - e)]
        keys = [[k for k in cons if k[0] == "product"], [k for k in cons if k[:2] == ("diagonal", 2)], [k for k in cons if k[0] == "diagonal" and k[1] != 2], [k for k in cons if k[:2] == ("wreath", None)],
                [k for k in cons if k[0] == "wreath" and k[1] in WREATH_X[2]], [k for k in cons if k[0] == "wreath" and k[1] in WREATH_X[4]], list(cons)]
        report([[num(r[2]), num(r[3])] for r in body("t:4x4")] == [[len(k), sum(cons[x] for x in k)] for k in keys], "t:4x4: the numbers of the fusion systems of each kind, and of the realizable ones")
        need = ["j\\in\\{11,\\dots,20\\}\\cup%s" % fmt(x for x in F2["sub"][2] if x > 20), "if $j\\in%s$, then it has a unique subsystem of index $4$" % fmt(F2["sub"][4]), "$1\\le j\\le %d$" % F2["n"], "The fusion systems $\\F_j$ with $j\\in%s$ are realizable" % fmt(F2["real"])]
    else:
        need = ["The $%d$ fusion systems on $S$ are the $%d$ products" % (n, kind("product")), "the $%d$ diagonal fusion systems" % kind("diagonal", 2), "$a\\in%s$ and $b\\in%s$" % (fmt(F1["sub"][2]), fmt(F2["sub"][2])),
                "the two diagonal fusion systems", "$b\\in%s$" % fmt(F2["sub"][3]), "the $%d$ products with $a\\notin%s$ and $b\\in%s$" % (sum(cons[k] for k in cons if k[0] == "product"), fmt(set(range(1, 14)) - F1["real"]), fmt(F2["real"])),
                "The other $%d$ are exotic" % e]
        assert sum(cons[k] for k in cons if k[0] == "diagonal") == 5
        m = re.search(r"are (.*?) of index \$2\$, and (.*?) of index \$3\$", t)
        assert [{int(x) for x in re.findall(r"<\\F_(\d)", y)} for y in m.groups()] == [F2["sub"][2], F2["sub"][3]]
    miss = [x for x in need if x not in t]
    report(got == collections.Counter(cons.keys()) and not miss, "%s: the %d fusion systems built from the factors are those of results/%s/%s.g, and the numbers in the text %s" % (sec, n, o, g, "" if not miss else "; not found: %s" % miss))

report(together("t:products58") == sum58, "t:products58: the last row %s" % sum58)

# ---------------- the table of the numbers of fusion systems on SmallGroup(7^7,2393)
count = collections.Counter()
for d in descs("7_7", "2393"):
    m = re.match(r"(.*?), Out_F\(S\) = (Delta(?:_\d)?),", d)
    count[m.group(1), m.group(2)] += 1
rs, bad = body("t:2393"), []
for r in rs[:-1]:
    l, a = r[0].replace("$", ""), plain(r[1])
    l = re.sub(r"\\(P?S[LU])_(\d)\((\d)\)", r"\1(\2,\3)", l).replace(r"\Alt(7)", "A7").replace(r"^{\;.}", ".").replace("6._1", "6_1").replace("6_1.", "6_1.")
    l = "A not essential" if "not essential" in r[0] else l + " on " + ("a simple module" if a == "simple" else a)
    v = [count.pop((l, x), 0) for x in ("Delta_1", "Delta_2", "Delta_3", "Delta_4", "Delta")]
    if v != [num(c) for c in r[2:7]] or sum(v) != num(r[7]):
        bad.append((l, v))
tot = [sum(num(r[k]) for r in rs[:-1]) for k in range(2, 9)]
report(not bad and not count and tot == [num(c) for c in rs[-1][2:]] and tot[-2:] == [89, 3], "t:2393: the numbers are those of the stored fusion systems %s" % (bad or dict(count) or ""))
exotic58["2393"] = 89 - 3

# ---------------- the theorems
NAMES58 = {"S_0(25)": "S_0", "S_1(25)": "S_1", r"S_\omega(25)": "S_w", "B(5,8;0,0,0,0)": "7.1287.10020", "B(5,8;0,1,0,0)": "7.1287.10120", r"(5\wr5)\times5^2": "C5wrC5_x_C5_x_C5",
           r"5^{1+2}_+\times\sg(5^5,30)": "125_3_x_3125_30", r"\sg(5^4,7)^2": "625_7_x_625_7", "2393": "2393", "111015": "111015"}
for thm, o, N, E in (("Thmp^8for5", "5_8", 1030, 954), ("Thmp^7for7", "7_7", 219, 191)):
    i = s.index(r"\begin{Thm}\label{%s}" % thm)
    t = s[i:s.index(r"\end{Thm}", i)]
    rs = [cells(l) for l in t.split("\n") if l.count("&") == 7 and "sec. rank" not in l]
    got = {NAMES58[plain(r[0]).replace(" ", "")]: (num(r[3]), num(r[4])) for r in rs}
    want = {g: (v, exotic58[g]) for (x, g), v in theorem_counts.items() if x == o}
    n, e = sum(v[0] for v in got.values()), sum(v[1] for v in got.values())
    report(got == want and (n, e) == (N, E) and "the $%d$ saturated fusion systems" % n in t and "$%d$ are fusion systems of finite groups and $%d$ are exotic" % (n - e, e) in t,
           "Theorem with label %s: %d fusion systems on %d groups, %d exotic %s" % (thm, n, len(got), e, "" if got == want else (got, want)))

# ---------------- the numbers of groups of order 5^8 in the section on the computation
L = [l.rstrip("\n").split(";") for l in lzma.open(os.path.join(comp, "order58", "data", "stage1n.txt.xz"), "rt")]
why = collections.Counter("none" if x[4] == "no candidate essential subgroup" else "char" if x[4].startswith("characteristic subgroup") else "rules" for x in L if x[1] == "reject")
left = [l.split(";") for l in lines_in("order58", "data", "survivors.txt") if l[0] != "#"]
t = s[s.index(r"\label{s:order58}"):s.index(r"\label{s:order77}")]
v = {int(x.replace(r"\,", "")) for x in re.findall(r"\$(\d+(?:\\,\d+)*)\$", t)}
nums = (len(L), why["none"], why["char"], why["rules"], len(left))
report(nums == (7010, 2189, 3921, 873, 27) and set(nums) <= v and sum(int(x[1]) > 0 for x in left) == 13, "the order 5^8: the numbers of groups in the computation are those of computations/order58/data %s" % (nums,))

# ---------------- the numbers of groups of order 7^7 in the section on the computation
A = [l.rstrip("\n").split(";") for l in lzma.open(os.path.join(comp, "order77", "data", "stage1a.txt.xz"), "rt")]
N = [l.rstrip("\n").split(";") for l in lzma.open(os.path.join(comp, "order77", "data", "stage1n.txt.xz"), "rt")]
why = collections.Counter("class" if x[3] == "class at most 2" else "(R8)" if "(R8)" in x[3] else "none" if x[3] == "no candidate essential subgroup" else "char" if x[3].startswith("characteristic subgroup") else x[3] for x in A if x[1] == "reject")
left = [x[0] for x in A if x[1] == "survive"]
open77 = [l.split(";", 2) for l in lines_in("order77", "data", "survivors.txt") if l[0] != "#"]
t = s[s.index(r"\label{s:order77}"):s.index(r"\label{s:checks}")]
v = {int(x.replace(r"\,", "")) for x in re.findall(r"\$(\d+(?:\\,\d+)*)\$", t)}
nums = (len(A), why["class"], why["(R8)"], why["none"], why["char"], len(left), len(open77), sum(x[2].startswith("Stage 2") for x in open77))
report([x[0] for x in A] == [str(i) for i in range(1, 113148)] and sum(why.values()) == sum(nums[1:5]) and [x[0] for x in N] == left and [x[0] for x in N if x[1] == "survive"] == [x[0] for x in open77]
       and set(nums[1:]) | {nums[3] + nums[4]} <= v, "the order 7^7: the numbers of groups in the computation are those of computations/order77/data %s" % (nums,))

# ============================================================================== F. the folder results/
bad, missing, n = [], [], 0
for (o, g), k in sorted(theorem_counts.items()):
    f = os.path.join(root, "results", o, g + ".g")
    if not os.path.exists(f):
        missing.append(o + "/" + g)
        continue
    m = len(re.findall(r"\bdesc\s*:=", open(f).read()))
    n += m
    if m != k:
        bad.append((o + "/" + g, m, k))
report(not bad and not missing, "results/: %d fusion systems on %d groups, as in the paper %s%s"
       % (n, len(theorem_counts) - len(missing), bad or "", "missing files: " + ", ".join(missing) if missing else ""))
report("Of the $%d$ groups" % len([1 for o, g in theorem_counts if o != "3_10"]) in s and "$%d$ are direct products" % (8 + 17 + 1 + 2 + 1 + 1) in s, "the numbers of groups and of direct products in the section on direct products")

# ---------------- the marks `realizable' and `exotic' and the names in results/index.tsv
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(root, "results", "build"))
try:
    import index as results_index
    rows, _ = results_index.index()
    with open(os.path.join(root, "results", "index.tsv")) as f:
        same_rows = [l.rstrip("\n").split("\t") for l in f][1:] == rows
    readme = open(os.path.join(root, "results", "README.md")).read()
    same_rows = same_rows and all("{:,}".format(k).replace(",", " ") in readme for k in (len(rows), sum(r[3] == "realizable" for r in rows), sum(r[3] == "exotic" for r in rows)))
    all_rows, index_rows = rows, [r for r in rows if r[0] in ("3_8", "3_9", "3_10", "5_7", "5_8", "7_6", "7_7")]            # without the smaller orders
    marks = [r[3] for r in index_rows if r[0] != "3_10"]
    report(same_rows, "results/index.tsv: %d fusion systems, %d realizable and %d exotic; the marks agree with the tables, the constituents and the theorems"
           % (len(marks), marks.count("realizable"), marks.count("exotic")))
except AssertionError as err:
    all_rows = index_rows = []
    report(False, "results/index.tsv: %s" % err)

# ---------------- the two tables of the introduction, and the lists at the beginning of the sections with the fusion systems
ORDERS = [("3_8", "3^8", "Thmp^8"), ("3_9", "3^9", "Thmp^9"), ("5_7", "5^7", "Thmp^7"), ("5_8", "5^8", "Thmp^8for5"), ("7_6", "7^6", "Thmp^6"), ("7_7", "7^7", "Thmp^7for7")]
TYPES = {
    "maximal class": "3_8/2221 3_8/2223 3_8/2224 3_8/2225 3_8/2226 3_9/17595 5_7/1287 5_7/1297 5_7/1321 5_7/1360 5_7/1363 5_7/1374 5_7/1384 "
                     "5_8/7.1287.10020 5_8/7.1287.10120 7_6/794 7_6/807 7_7/2393",
    "families": "3_8/704128 3_8/704148 3_8/704154 3_9/4035406692 3_9/4035406793 3_9/4035413992 3_9/4035414046 5_8/S_0 5_8/S_1 5_8/S_w",      # and the groups 3_9/S_a_1_c
    "fibre": "3_9/89091561 3_9/89099491 3_9/4034177366 3_9/4034177467 3_9/4034177555",
    "wreath": "3_9/91871892 5_7/23224 5_8/C5wrC5_x_C5_x_C5",
    "Lie": "3_9/91796221 3_9/91817415 3_9/UT3_27 7_6/302 7_6/773 7_6/780",
}
kind_of = {tuple(g.split("/")): t for t in TYPES for g in TYPES[t].split()}
count = collections.defaultdict(lambda: [set(), 0, 0])      # (order, type) -> the groups, the number of fusion systems and of exotic ones
simple_exotic = collections.defaultdict(set)                # (order, group) -> the numbers of the simple exotic fusion systems
one_class = 0
for r in index_rows:
    if r[0] != "3_10":
        t = kind_of.get((r[0], r[1]), "families" if r[0] == "3_9" and r[1].startswith("S_") else "product")
        c = count[r[0], t]
        c[0].add(r[1])
        c[1] += 1
        c[2] += r[3] == "exotic"
        if r[3:5] == ["exotic", "simple"]:
            simple_exotic[r[0], r[1]].add(int(r[2]))
        one_class += t == "families" and r[3] == "exotic" and r[9] == "1" and r[10].endswith("(1)")


def numbers(orders, types):
    """the number of groups, of fusion systems and of exotic ones"""
    c = [count[o, t] for o in orders for t in types if (o, t) in count]
    return [sum(len(x[0]) for x in c), sum(x[1] for x in c), sum(x[2] for x in c)]


def simple(orders, types):
    """the number of simple exotic fusion systems"""
    return sum(len(v) for (o, g), v in simple_exotic.items() if o in orders and any(g in count[o, t][0] for t in types if (o, t) in count))


ALL = [o for o, _, _ in ORDERS]
KINDS = ["maximal class", "families", "fibre", "wreath", "Lie", "product"]
library = dict((o, v[0]) for o, v in st3.items())
library["$3^9$"] = sum(num(r[2]) for r in body("t:stages")[:-1])
good = [r[0] for r in body("t:summary")] == ["$%s$" % x for _, x, _ in ORDERS] + ["together"]
for (o, x, thm), r in zip(ORDERS, body("t:summary")):
    g, n, e = numbers([o], KINDS)
    good = good and [num(c) for c in r[2:7]] == [g, n, n - e, e, simple([o], KINDS)] and r[7:] == [r"Theorem~\ref{%s}" % thm, r"Section~\ref{s:%s}" % x]
    good = good and (r[1] == "not known" if o == "5_8" else num(r[1]) == library["$%s$" % x])
g, n, e = numbers(ALL, KINDS)
nsim = simple(ALL, KINDS)
report(good and [num(c) for c in body("t:summary")[-1][2:7]] == [g, n, n - e, e, nsim], "t:summary: %d groups with %d fusion systems, %d of them realizable and %d exotic; %d of these are simple" % (g, n, n - e, e, nsim))

LABELS = ["maximal class", r"the two families of Section~\ref{s:families}", r"fibre products $\hat T\times_{C_3}\hat T$", r"$(5\wr5)\times5$, $(5\wr5)\times5^2$, $(9\wr3)\times9$",
          "others of Lie type", "direct products", "all"]
good = [r[0] for r in body("t:types")] == LABELS
entry = lambda v: "$-$" if v[0] == 0 else "$%d$ ($%d$)" % (v[1], v[2])
for r, ks in zip(body("t:types"), [[k] for k in KINDS] + [KINDS]):
    good = good and r[1:] == ["$%d$" % numbers(ALL, ks)[0]] + [entry(numbers([o], ks)) for o in ALL] + [entry(numbers(ALL, ks)), "$%d$" % simple(ALL, ks)]
report(good, "t:types: the numbers of fusion systems by the type of the group")

# ---------------- the simple exotic fusion systems
NAMED = {r"$S(\omega^2,1,-1)$": ("3^9.Sabc", ["S_w2_1_w4"]), "the other $20$ groups $S(a,1,c)$": ("3^9.Sabc", sorted(g for o, g in simple_exotic if o == "3_9" and g.startswith("S_") and g != "S_w2_1_w4")),
         r"$\mathcal M_0,\dots,\mathcal M_4$ and $(\mathcal M')$": ("5^7.1297", ["1297", "1321", "1360", "1363", "1374", "1384"]), r"$(5\wr5)\times5$": ("5^7.23224", ["23224"]),
         "$S_0(25)$": ("5^8.Sb", ["S_0"]), "$S_1(25)$": ("5^8.Sb", ["S_1"]), r"$S_\omega(25)$": ("5^8.Sb", ["S_w"]), "$B(5,8;0,0,0,0)$": ("5^8.B0000", ["7.1287.10020"]),
         "$B(5,8;0,1,0,0)$": ("5^8.B0100", ["7.1287.10120"]), r"$(5\wr5)\times5^2$": ("5^8.Alt35", ["C5wrC5_x_C5_x_C5"])}      # the section, and the names of the groups in results/
cited = lambda x: set(re.findall(r"\\cite\{([^}]*)\}", re.sub(r"\\blue\{(?:[^{}]|\{[^{}]*\})*\}", "", x)))
citations = {}                                              # (order, group) -> the papers cited for it in the theorems, without the suggestions in blue
for o, _, thm in ORDERS:
    i = s.index(r"\label{%s}" % thm)
    for r in [cells(x) for x in s[i:s.index(r"\end{tabular}", i)].split("\n") if x.startswith("$") and x.count("&") == 7]:
        name = r[0] if r[0] != "$-$" else r"$S(\omega^2,1,-1)$" if r[7].startswith("one group: ") else "the other $20$ groups $S(a,1,c)$" if r[6].startswith("$S(a,1,c)$") else r[6]
        citations[o, name.strip("$").replace(" ", "")] = cited(r[7])
lines_of, o, bad = [], None, [] if len(citations) == numbers(ALL, KINDS)[0] - 21 + 2 else ["citations"]      # the 21 groups S(a,1,c) are in two rows
for r in body("t:simpleexotic"):
    if r[1] == "":                                          # the list of the row before goes on
        lines_of[-1][2] += r[2]
    else:
        o = r[0].strip("$").replace("^", "_") or o
        lines_of.append([o] + r[1:])
got, new = {}, {o: sum(num(x[3]) for x in lines_of if x[0] == o and x[5] == r"\textit{new}") for o in ALL}      # new: the numbers of the new ones
for o, g, x, n, sec, papers in lines_of:
    g, star = g.replace("^*", ""), "^*" in g
    m = re.match(r"\$\\sg\((\d)\^(\d),(\d+|i)\)\$(?:, \$i\\in\\\{([\d,]*)\\\}\$)?", g)
    if m:
        gs = [m.group(3)] if m.group(3) != "i" else m.group(4).split(",")
        if "%s_%s" % m.group(1, 2) != o or sec not in [f % tuple(r"\ref{%s.%s}" % (o.replace("_", "^"), i) for i in (gs[0], gs[-1])) for f in ("%s--%s", "%s, %s")] + [r"\ref{%s.%s}" % (o.replace("_", "^"), i) for i in gs[:1] if len(gs) == 1]:
            bad.append(g)
    else:
        label, gs = NAMED[re.sub(r", type.*", "", g)]
        if sec != r"\ref{%s}" % label:
            bad.append(g)
    if x == "1 on each":
        js = {1}
    else:
        js = {j for y in x.split(",") for a, _, b in [y.strip().partition("--")] for j in range(int(a), int(b or a) + 1)}
    if num(n) != len(js) * len(gs) or star != all(kind_of.get((o, i)) == "maximal class" for i in gs):
        bad.append(g)
    want = [citations[o, i] for i in gs + [re.sub(r", type.*", "", g).strip("$").replace(" ", "")] if (o, i) in citations]
    if not want or cited(papers) != set().union(*want) or (papers == r"\textit{new}") != (not any(want)):
        bad.append(g + " " + papers)
    got.update({(o, i): js for i in gs})
report(not bad and got == dict(simple_exotic) and nsim == sum(map(len, got.values())) and "The $%d$ simple exotic fusion systems." % nsim in s,
       "t:simpleexotic: the %d simple exotic fusion systems on %d groups %s" % (nsim, len(got), bad or sorted(set(got) ^ set(simple_exotic)) or ""))
# ---------------- the smaller orders
LAST = {3: 9, 5: 8, 7: 7}
cell = lambda o: [sum(r[0] == o for r in all_rows), sum(r[0] == o and r[3] == "exotic" for r in all_rows), sum(r[0] == o and r[3:5] == ["exotic", "simple"] for r in all_rows)]
got = [[r[0]] + [[num(x) for x in c.split("/")] if c else [] for c in r[1:]] for r in body("t:allorders")]
want = [["$p=%d$" % p] + [cell("%d_%d" % (p, n)) if n <= LAST[p] else [] for n in range(3, 10)] for p in LAST]
nall = sum(c[2] for r in want for c in r[1:] if c)
small_simple, lines_of = collections.defaultdict(set), []
for r in body("t:simplesmall"):
    if r[1] == "":                                          # the list of the row before goes on
        lines_of[-1][2] += r[2]
    else:
        o = r[0].strip("$").replace("^", "_") or o
        lines_of.append([o] + r[1:])
bad = []
for o, g, x, n, where in lines_of:
    m = re.match(r"\$\\sg\(\d\^\d,(\d+|i)\)\$(?:, \$i\\in\\\{([\d,]*)\\\}\$)?", g)
    gs = ["3"] if m is None else [m.group(1)] if m.group(1) != "i" else m.group(2).split(",")
    js = {j for y in x.replace(" on each", "").split(",") for a, _, b in [y.strip().partition("--")] for j in range(int(a), int(b or a) + 1)}
    if num(n) != len(js) * len(gs):
        bad.append(g)
    small_simple.update({(o, i): js for i in gs})
data = collections.defaultdict(set)
for r in all_rows:
    if r[0] not in ALL + ["3_10"] and r[3:5] == ["exotic", "simple"]:
        data[r[0], r[1]].add(int(r[2]))
nsmall = sum(map(len, data.values()))
report(got == want and not bad and dict(data) == dict(small_simple) and nall == nsim + nsmall and "exactly $%d$ simple exotic fusion systems on groups of order at most" % nall in s and "and $%d$ on groups of smaller order" % nsmall in s
       and "The $%d$ simple exotic fusion systems of the smaller orders" % nsmall in s and "there are $%d$ simple exotic fusion systems on groups of order at most" % nall in s,
       "t:allorders, t:simplesmall: %d simple exotic fusion systems, %d of them of smaller order %s" % (nall, nsmall, bad or ""))
SMALL_FACTORS = {"E3": "3_3/3", "W": "3_4/7", "X": "3_4/8", "Y": "3_4/9", "B": "3_5/26", "C": "3_5/51", "L": "5_3/3", "P": "5_4/7", "Q": "5_5/30", "E7": "7_3/3", "P7": "7_4/7"}
bad = []
for f, (n, realizable, sub) in factor_of.items():
    rs = [r for r in all_rows if r[0] + "/" + r[1] == SMALL_FACTORS.get(f, "3_6/" + f)]
    if len(rs) != n or {int(r[2]) for r in rs if r[3] == "realizable"} != set(realizable) or {int(r[2]) for r in rs if r[7] != "="} != sub | {"E7": {7}, "P7": {5}}.get(f, set()):
        bad.append(f)
report(not bad and len(factor_of) == 21, "t:factors: the numbers of the realizable fusion systems and of those with O^{p'}(F) <> F are those in results/index.tsv, for %d groups of smaller order %s" % (len(factor_of), bad or ""))
six = [r for r in index_rows if r[0] != "3_10"]
exotic = [r for r in six if r[3] == "exotic"]
product = lambda r: r[1] in count[r[0], "product"][0]
full = [r for r in exotic if r[7] == "=" and r[4] != "simple"]
other = [r for r in exotic if not product(r)]
real = [r for r in six if r[3:5] == ["realizable", "simple"]]
need = ["Exactly $%d$ of the $%d$ exotic fusion systems are simple." % (nsim, len(exotic)), "The other $%d$ exotic fusion systems come from smaller ones: $%d$ of them are direct products" % (len(exotic) - nsim, len(full)),
        "the $%d$ fusion systems on $S_\\omega(25)$ and on $%d$ of the groups $S(a,1,c)$ are new. All but one of them have a single class of essential subgroups" % (sum(new.values()), new["3_9"]),
        "the remaining $%d$ have a proper normal subsystem" % (len(exotic) - nsim - len(full)), "against " + ", ".join("$%d$" % simple([o], KINDS) for o in ALL[:-1]) + " and $%d$ here" % simple(ALL[-1:], KINDS),
        "The $%d$ fusion systems in Table~\\ref{t:simpleexotic} are the reduced" % nsim, "Exactly $%d$ of the $%d$ exotic fusion systems in Sections" % (nsim, len(exotic)), "Exactly $%d$ of the others satisfy" % len(full),
        "for the $%d$ exotic fusion systems of this kind. For $%d$ of them" % (len(other), nsim), "For the other $%d$ fusion systems $H_0" % (len(other) - nsim), "Exactly $%d$ of the $%d$ realizable fusion systems are simple" % (len(real), len(six) - len(exotic)),
        "For the six orders this gives " + ", ".join("$%d$" % sum(r[0] == o for r in full) for o in ALL[:-1]) + " and $%d$, together $%d$" % (sum(r[0] == ALL[-1] for r in full), len(full))]
miss = [x for x in need if x not in s]
if [sum(r[4] == "simple" and r[9] != "1" for r in exotic if (r[0], r[1]) == ("5_8", "S_w") or r[0] == "3_9" and r[1].startswith("S_") and r[1] != "S_w2_1_w4")] != [1]:
    miss.append("All but one")
x = "this holds for %d of the exotic and %d of the realizable fusion systems" % tuple(sum(r[3:5] == [y, "simple"] for r in all_rows) for y in ("exotic", "realizable"))
if x not in open(os.path.join(root, "results", "README.md")).read():
    miss.append(x)
report(not miss and all(map(product, full)) and not any(product(r) for r in exotic if r[4] == "simple"), "the numbers of simple fusion systems in the text %s" % (miss or ""))
# the same number from the table of the factors: the simple fusion systems on the factors are those without a subsystem of index 2 or 3
simple_factor = {f: set(range(1, n + 1)) - sub - {"E7": {7}, "P7": {5}}.get(f, set()) for f, (n, _, sub) in factor_of.items()}
LETTER = {"E": "E3", "L": "L", "W": "W", "X": "X", "Y": "Y", "B": "B", "C": "C"}
bad, pairs = [], collections.defaultdict(set)
for r in exotic:
    if product(r):
        a, b, direct = results_index.constituents(r[5])
        key = [("E7" if r[0][0] == "7" and x[0] == "E" else LETTER[x[0]], int(x[2:])) if x[0] != "F" else ({"5^4,7": "P", "5^5,30": "Q", "7^4,7": "P7"}.get(x[2:x.rindex(",")]) or x.split(",")[1], int(x[x.rindex(",") + 1:-1])) for x in (a, b)]
        if (r[7] == "=") != (direct and all(j in simple_factor[f] for f, j in key)):
            bad.append((r[0], r[1], r[2]))
        pairs[r[0], r[1]].add((key[0][0], key[1][0]))
total = 0
for (o, g), v in pairs.items():
    (a, b), = v
    n, m = [[len(simple_factor[f]), len(simple_factor[f] & factor_of[f][1])] for f in (a, b)]
    k = n[0] * m[0] - n[1] * m[1] if a != b else (n[0] * (n[0] + 1) - n[1] * (n[1] + 1)) // 2
    total += k
    if k != sum(r[:2] == [o, g] for r in full):
        bad.append((o, g, k))
report(not bad and total == len(full), "the direct products with O^{p'}(F) = F are those of simple fusion systems on the factors: %d exotic ones %s" % (total, bad[:3] or ""))
with open(os.path.join(root, "results", "build", "normal.txt")) as f:
    h0 = {tuple(w[0].split("/")) + (w[1],): (w[3], w[4]) for w in (l.split() for l in f if l[0] != "#")}
report(all(h0[tuple(r[:3])][0] == h0[tuple(r[:3])][1] for r in other), "for the exotic fusion systems which are not on direct products, O^{p'}(F) is the subsystem F_0 of the proof")
v = {k: numbers(ALL, [k]) for k in KINDS}
need = ["The $%d$ groups of maximal class support $%d$ exotic fusion systems" % (v["maximal class"][0], v["maximal class"][2]), "On $%d$ of the groups" % v["families"][0],
        "there are $%d$ exotic fusion systems. In $%d$ of them the essential subgroups form a single $S$-conjugacy class" % (v["families"][2], one_class),
        "Of the $%d$ fusion systems on them $%d$ are exotic" % (v["fibre"][1], v["fibre"][2])]
miss = [x for x in need if x not in s]
g, n, e = numbers(ALL, KINDS)
report(not miss and v["Lie"][2] == 0 and all(0.79 < v["product"][k] / [g, n, e][k] < 0.83 for k in (1, 2)), "the numbers in the introduction %s" % (miss or ""))

# the numbers of fusion systems which satisfy the assumptions of the theorem that the two families are complete
with open(os.path.join(root, "computations", "families", "general", "completeness.out")) as f:
    text = f.read()
found = {m[0]: [int(x) for x in m[1:]] for m in re.findall(r"(?m)^(\d_\d+): (\d+) fusion systems; .*?in S: (\d+); .*? > p: (\d+); .*?p\^2: (\d+)$", text)}
a, b, c = [sum(v[i] for o, v in found.items() if o != "3_10") for i in (1, 2, 3)]
need = ["there are $%d$ saturated fusion systems $\\F$ with $O_p(\\F)=1$ and $O^p(\\F)=\\F$ in which all essential subgroups are abelian and not normal in $S$. The assumptions of Theorem~\\ref{t:D} hold for $%d$ of them, and in the other $%d$ the" % (a, b, c),
        "Our lists contain $%d$ fusion systems for the six orders and $%d$ for the order $3^{10}$ which satisfy the assumptions of Theorem~\\ref{t:D}" % (sum(found[o][2] for o in ALL), found["3_10"][2])]
miss = [x for x in need if x not in s]
report(not miss and "FAILURE" not in text and a == b + c and all(v[0] == sum(r[0] == o for r in all_rows) for o, v in found.items()) and set(found) == {r[0] for r in all_rows}, "the numbers in the text on the completeness of the two families %s" % (miss or ""))

LISTS = {"3_8": [["maximal class"], ["families"], ["product"]], "3_9": [["maximal class"], ["Lie", "wreath"], ["fibre"], ["families"], ["product"]], "5_7": [["maximal class"], ["wreath"], ["product"]],
         "5_8": [["families"], ["maximal class"], ["wreath"], ["product"]], "7_6": [["maximal class"], ["Lie"], ["product"]], "7_7": [["maximal class"], ["product"]]}
WORDS = {1: "one", 2: "two", 6: "six", 8: "eight", 9: "nine", 16: "sixteen", 52: "$52$"}
bad = []
for o, x, thm in ORDERS:
    a = s.index(r"\label{s:%s}" % x)
    t = s[a:s.index(r"\end{itemize}", a)]
    g, n, e = numbers([o], KINDS)
    if r"The %s groups of Theorem~\ref{%s} support $%d$ fusion systems, $%d$ of them exotic" % (WORDS[g], thm, n, e) not in t:
        bad.append(x)
    items = [re.search(r"with \$(\d+)\$ fusion systems, (all exotic|all realizable|one of them exotic|\$(\d+)\$ of them exotic)", i) for i in t.split(r"\item ")[1:]]
    got = [None if m is None else (int(m.group(1)), {"all exotic": int(m.group(1)), "all realizable": 0, "one of them exotic": 1}.get(m.group(2), int(m.group(3) or 0))) for m in items]
    if got != [tuple(numbers([o], ks)[1:]) for ks in LISTS[o]]:
        bad.append((x, got))
report(not bad, "the lists at the beginning of the six sections with the fusion systems %s" % (bad or ""))

# ============================================================================= G. the form of the file
two = [lab for lab, t in re.findall(r"\\label\{([^}]*)\}(.*?)\\end\{table\}", s, re.S) if "\\begin{tabular}{@{}" in t]
report(not two and "\\twolines" not in doc, "every row of every table is one line%s" % ("" if not two else "; not in " + ", ".join(two)))
bad, nsys = [], 0
for t in re.findall(r"\\begin\{table\}.*?\\end\{table\}", doc, re.S):
    x = re.search(r"\\label\{([^}]*)\}", t)
    x = x.group(1) if x else re.search(r"\d+", t).group(0)
    ls = t[t.index(r"\begin{tabular}"):t.index(r"\end{tabular}")].split("\n")[1:]
    ls = [l for l in ls if l.strip() and l.strip() != r"\hline"]
    if len({l.count("&") for l in ls if "multicolumn" not in l}) != 1:
        bad.append(x)
    h = [l for l in ls if "Example(s)" in l]
    if h:
        nsys += 1
        if not re.search(r"\$\\Out_\\F\(S\)\$ & Example\(s\) \\\\ \\hline$", h[0]) or any("?" in l for l in ls):
            bad.append(x)
report(not bad, "%d tables of fusion systems; their last two columns are Out_F(S) and Example(s), without question marks %s" % (nsys, sorted(set(bad)) or ""))
ntab = doc.count(r"\begin{table}")
report(ntab == len(re.findall(r"^% ---- Table: ", doc, re.M)), "every one of the %d tables starts with a comment line '% ---- Table: ...'" .replace("% ----", "%% ----") % ntab)

i = s.index(r"\begin{thebibliography}")
cited = {k.strip() for x in re.findall(r"\\cite(?:\[[^\]]*\])?\{([^}]*)\}", s[:i]) for k in x.split(",")}
items = re.findall(r"\\bibitem\[.*\]\{([^}]*)\}", s[i:])
report(cited == set(items) and len(items) == len(set(items)), "citations and bibliography: %d entries %s" % (len(items), sorted(cited ^ set(items)) or ""))
refs, labels = set(re.findall(r"\\(?:eq)?ref\{([^}]*)\}", s)), re.findall(r"\\label\{([^}]*)\}", s)
report(refs <= set(labels) and len(labels) == len(set(labels)), "%d references and labels %s" % (len(labels), sorted(refs - set(labels)) or ""))

pdf = os.path.join(here, "addendum.pdf")
try:
    out = subprocess.run(["pdftotext", "-layout", pdf, "-"], capture_output=True, text=True, check=True).stdout
    n = [int(x) for x in re.findall(r"^\s*Table (\d+)\. (?:Saturated|Summary|The |Groups )", out, re.M | re.I)]
    ncap = doc.count(r"\caption{")
    report(re.search(r"^\s*Table 3\. The %d simple exotic fusion systems" % nsim, out.split("\f")[2], re.M | re.I) is not None, "Table 3, on page 3, is the table of the simple exotic fusion systems")
    report(n == list(range(1, ncap + 1)), "the %d numbered tables of the PDF are printed in order %s" % (len(n), "" if n == list(range(1, ncap + 1)) else n))
except (OSError, subprocess.CalledProcessError):
    print("skipped  order of the tables in the PDF (no pdftotext or no PDF)")

# ---------------- the numbers of sections and statements that are quoted in other files ({label} stands for the number)
QUOTED = {
    "README.md": ["listed in Table 3 on page 3 of the"],
    "results/README.md": ["Section {s:simple} of the paper.", "as in Section {s:notation} of the paper", "(Section {s:constructions} of the paper)", "see Section {7^6.262} of the paper", "(Section {3^9.products} of the\npaper)"],
    "computations/README.md": ["described in Section {s:computation} of the paper"],
    "computations/order58/README.md": ["Sections {s:5^8}, {s:real58}, {s:criteria} and {s:order58} of the [paper]"],
    "computations/order77/README.md": ["Sections {s:7^7}, {s:real77}, {s:criteria} and {s:order77} of the [paper]", "The results are now Section {s:7^7} of the paper"],
    "results/3_10/README.md": ["all are exotic (Theorem {t:C} of the paper)"],
    "computations/families/README.md": ["**Theorem {t:A}.** For every p'-group", "**Theorem {t:B}.** All of these systems", "**Theorem {t:D}.** The two families are complete", "**Theorem {t:C}.** The complete lists",
                                        "in the proof of Theorem {t:D}", "compares Theorem {t:D} with"],
    "archive/README.md": ["Sections {s:5^8}, {s:7^7}, {s:proofs} and {s:computation} of [`../writing/addendum`]"],
    "writing/README.md": ["goes to Section {s:groupstables}, next to"],
    "writing/in_progress/README.md": ["Sections {s:5^8} and {s:7^7} of the paper"],
    "writing/addendum/README.md": [
        "a summary in Section {s:intro} (Table 3 lists the 191 simple exotic ones), the groups in Section {s:groupstables}, and the tables of the fusion systems in Sections {s:3^8} to {s:7^7}", "| {s:intro} | the summary", "| {s:groupstables} | the 93 groups",
        "| {s:prelim} | how to read the tables", "| {s:3^8}, {s:3^9} | the tables", "| {s:5^7}, {s:5^8} | the same", "| {s:7^6}, {s:7^7} | the same", "| {s:families} | the two infinite families", "| {s:proofs} | the proofs that",
        "in Sections {s:3^8} to {s:7^7} are realizable", "| {s:computation} | the computation", "the tables of Section {s:computation},", "The formulas of Section {s:families} are", "Sections {s:proofs} and {s:computation} leave out",
        "direct factor (Section {s:three})", "(end of Section {s:order39})", "3-class 2 (Theorem {t:pc2})", "SmallGroup(3^6,122) (Section {s:122})", "d(S) = 4, 5 (Section {s:zmovers})",
        "(Theorems {t:natural} and {t:blocks}, Section {s:criteria})", "on direct products (Theorem {t:prod})", "of order 5^8 (Proposition {p:auto58})", "at the end of Section {s:order58}", "of Alt(35) (Proposition {p:Alt35})"],
}
from paper import NUMBER  # noqa: E402  (results/build/paper.py)
bad = []
for f, phrases in QUOTED.items():
    txt = open(os.path.join(root, f)).read()
    for x in phrases:
        y = re.sub(r"\{([^}]*)\}", lambda m: NUMBER[m.group(1)], x)
        if y not in txt:
            bad.append((f, y))
report(not bad, "the numbers of sections and statements quoted in %d README files %s" % (len(QUOTED), bad or ""))
front = open(os.path.join(root, "README.md")).read()
space = lambda k: "{:,}".format(k).replace(",", " ")
want = ["| %s | %s | %s | %s | %s | **%s** | **%d** |" % (x, "not known" if o == "5_8" else space(library["$%s$" % x]), numbers([o], KINDS)[0], space(numbers([o], KINDS)[1]), space(numbers([o], KINDS)[1] - numbers([o], KINDS)[2]),
                                                 space(numbers([o], KINDS)[2]), simple([o], KINDS)) for o, x, _ in ORDERS]
for k, name in (("product", "direct products of smaller"), ("maximal class", "maximal class"), ("families", "members of the two"), ("fibre", "five fibre products"), ("wreath", "Sylow subgroups of Alt(30)"), ("Lie", "Sylow p-subgroups of six")):
    g, n, e = numbers(ALL, [k])
    bold = lambda k: "0" if k == 0 else r"\*\*%s\*\*" % space(k)
    want.append(r"\| %s[^|]*\| %d \| %s \| %s \| %s \|" % (re.escape(name), g, space(n), bold(e), bold(simple(ALL, [k]))))
g, n, e = numbers(ALL, KINDS)
want.append("| together | %d | %s | **%s** | **%d** |" % (g, space(n), space(e), nsim))
want.append("Only %d of the %s exotic fusion systems are simple." % (nsim, space(e)))
for p in LAST:
    want.append("| p = %d |" % p + "|".join(" [%s](results/%d_%d/README.md) / %s / **%d** " % (space(c[0]), p, n, space(c[1]), c[2]) for n in range(3, LAST[p] + 1) for c in [cell("%d_%d" % (p, n))]))
want.append("As far as we know, %d of them are new: one on each of %d groups of order 3^9, and two on a group of order 5^8." % (sum(new.values()), new["3_9"]))
want.append("All but one of the %d new simple fusion systems belong to two infinite families" % sum(new.values()))
want.append("Of the other exotic fusion systems, %d are direct products of two smaller simple fusion systems" % len(full))
want.append("the remaining %s have a proper normal subsystem" % space(len(exotic) - nsim - len(full)))
bad = [x for x in want if x not in " ".join(front.split()) and not re.search(x, front)]
report(not bad, "the two tables on the front page of the repository %s" % (bad or ""))

t = "\n".join(l for l in doc.split("\n") if not l.startswith("%"))
print()
print("left to do in the file: %d optional passages (blue), of which %d queries, %d [check] marks and %d places for your words"
      % (t.count(r"\blue{"), t.count("[Query"), t.count("[check"), t.count("[Your words")))
print("ALL CHECKS PASSED" if ok else "SOME CHECKS FAILED")
sys.exit(0 if ok else 1)
