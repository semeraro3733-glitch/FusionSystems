#!/usr/bin/env python3
"""Checks of order38/addendum_v3/addendum_v3.tex, to be run after editing it:

    python3 -I order38/addendum_v3/check_addendum_v3.py

1. the rows of the tables in the file are the rows of the generated tables in
   order38/addendum_v2/tables and tables76 and of the tables of the groups of
   maximal class and of SmallGroup(5^7,23224) in order38/addendum_v2/addendum_v2.tex
   (in four tables with the columns in another order, see PERM below);
2. the direct products.  The file does not list the fusion systems on the ten
   direct products individually; it describes them by their constituents.  The
   description is encoded in SPEC below, and the check is that
     (a) SPEC gives exactly the fusion systems of the generated tables
         order38/addendum_v2/tables*/prod_*.tex, with the same realizable ones,
     (b) the numbers and index sets in the text of the file are those of SPEC,
     (c) the table of the fusion systems on the factors and the lists of pairs
         F' < F agree with SPEC;
3. the numbers of fusion systems and of exotic fusion systems in Theorems 1.1, 1.2
   and 1.3 agree with the tables and with SPEC, group by group and in total;
4. every row of every table is one line, and in the tables of fusion systems the
   last two columns are Out_F(S) and Example(s), with no question mark;
5. every citation has an entry in the bibliography and conversely;
6. if addendum_v3.pdf and pdftotext are there: the tables are printed in the order of
   their numbers.

It also reports how many optional passages (blue), queries and places for the
authors' own words are left in the file.
"""
import itertools
import os
import re
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
v2 = os.path.join(here, "..", "addendum_v2")
s = open(os.path.join(here, "addendum_v3.tex")).read()

ROW = re.compile(r"^\$ ?\d+\$ &")
ok = True


def report(cond, msg):
    global ok
    print(("ok    " if cond else "FAILED") + "  " + msg)
    ok = ok and bool(cond)


def cells(l):
    """the cells of a table row"""
    l = re.sub(r"\s*\\\\\s*(\\hline)?\s*$", "", l.rstrip())
    return [c.strip() for c in l.split(" & ")]


def rows(txt):
    return [cells(l) for l in txt.split("\n") if ROW.match(l)]


def read(*path):
    return open(os.path.join(v2, *path)).read()


# the tables of the file, by label
tables, heads = {}, {}
for t in re.findall(r"\\begin\{table\}.*?\\end\{table\}", s, re.S):
    m = re.search(r"\\label\{([^}]*)\}", t)
    if m:
        tables[m.group(1)] = rows(t)
        h = [l for l in t.split("\n") if l.startswith("$\\F$ &")]
        if h:
            heads[m.group(1)] = cells(h[0])

# ---------------------------------------------------------------- 1. the rows of the tables
v2tex = read("addendum_v2.tex")


def v2table(label):
    i = v2tex.index("\\label{%s}" % label)
    return rows(v2tex[i:v2tex.index("\\end{table}", i)])


def number(r):
    return int(r[0].strip("$ "))


def renumber(rs):
    return [["$%d$" % k] + r[1:] for k, r in enumerate(rs, 1)]


GENERATED = {
    "704128.t": rows(read("tables", "sys_704128.tex")),
    "704148.t": rows(read("tables", "sys_704148.tex")),
    "704154.t": rows(read("tables", "sys_704154.tex")),
    # the six fusion systems on W x W which are not built from the factors
    "528387.t": renumber([r for r in rows(read("tables", "prod_528387.tex")) if r[1] == "$-$"]),
    "7^6.262t0": rows(read("tables76", "sys_262_factors.tex")),
    "7^6.302t": rows(read("tables76", "sys_302.tex")),
    # the unipotent radicals called E_1, E_2, E_3 in the generated table are Q_1, Q_2, Q_3 here, as in [PS21, A.5.7]
    "7^6.773t": [[c.replace("$E_1\\sim_\\F E_3$", "$Q_1\\sim_\\F Q_3$") for c in r]
                 for r in rows(read("tables76", "sys_773.tex"))],
    "7^6.780t": rows(read("tables76", "sys_780.tex")),
    "7^6.794t1": rows(read("tables76", "sys_794_1.tex")),
    "7^6.794t2": rows(read("tables76", "sys_794_2.tex")),
    "7^6.807t": rows(read("tables76", "sys_807.tex")),
}
for lab in ("3^8.2221t", "3^8.2223t", "3^8.2224t", "3^8.2225t", "3^8.2226t", "5^7.1287t", "5^7.23224t"):
    # the exotic fusion systems of [DRV07] are called F_DRV(3^8,i) here, as in the original paper
    GENERATED[lab] = [[c.replace("$\\F(3^8,", "$\\FDRV(3^8,") for c in r] for r in v2table(lab)]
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

# ---------------------------------------------------------------- 2. the direct products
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
              sub={2: set(range(11, 21)) | {23, 24, 25, 26, 28, 29, 30}}),
    "E7": dict(n=13, real=set(range(1, 14)) - {8, 10, 13},                  # 7^{1+2}_+
               sub={2: {4, 6, 9, 11, 12, 13}, 3: {7}, 6: {11}}),
}
# the groups X of order 2k of the fusion systems (F wr 2)_X
WREATH_X = {2: ["4", "2\\times 2"], 3: ["6", "\\Sym(3)"], 6: ["\\Dih(12)"]}
# group -> (p, n, the families of the two factors, number of fusion systems not built from the factors,
#           generated tables)
SPEC = {
    528387: (3, 8, ("W", "W"), 6, [("tables", "prod_528387.tex")]),
    528389: (3, 8, ("W", "X"), 0, [("tables", "prod_528389.tex")]),
    528391: (3, 8, ("W", "Y"), 0, [("tables", "prod_528391.tex")]),
    528436: (3, 8, ("X", "X"), 0, [("tables", "prod_528436.tex")]),
    528438: (3, 8, ("X", "Y"), 0, [("tables", "prod_528438.tex")]),
    528472: (3, 8, ("Y", "Y"), 0, [("tables", "prod_528472.tex")]),
    798624: (3, 8, ("E3", "B"), 0, [("tables", "prod_798624.tex")]),
    1387745: (3, 8, ("E3", "C"), 0, [("tables", "prod_1387745.tex")]),
    32953: (5, 7, ("L", "P"), 0, [("tables57", "prod_32953.tex")]),
    262: (7, 6, ("E7", "E7"), 0, [("tables76", "prod_262_%d.tex" % k) for k in (1, 2, 3)]),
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


def section(p, n, g):
    """the text of the subsection on SmallGroup(p^n,g)"""
    a = s.index("\\subsection{\\sgsec{%d}{%d}{%d}}" % (p, n, g))
    b = min(x for x in (s.find("\\subsection{", a + 1), s.find("\\section{", a + 1)) if x > 0)
    return s[a:b]


spec_counts = {}
bad_data, bad_text = [], []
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
    # ---- (b) the numbers and index sets in the text
    F1, F2 = FAM[fams[0]], FAM[fams[1]]
    t = section(p, n, g)
    need = ["$%d$ products" % P]
    if g == 528387:
        need += ["$%d$ diagonal fusion systems" % D, "in $%s$" % fmt(F1["sub"][2]), "$%d$ fusion systems of wreath type" % Wr,
                 "$1\\le a\\le %d$" % F1["n"], "$a\\in%s$" % fmt(F1["sub"][2]),
                 "Of these $%d$ fusion systems, the $%d$ whose constituents are among" % (len(cons), sum(cons.values())),
                 " and ".join([", ".join("$\\mathcal W_%d$" % a for a in sorted(F1["real"])[:-1]), "$\\mathcal W_%d$" % max(F1["real"])]),
                 "$%d$ of the $%d$ fusion systems on $S$ are" % (R, N), "There are six further fusion systems"]
    elif g == 528389:
        need += ["$%d$ diagonal fusion systems $(\\mathcal W_a\\times\\mathcal X_2)_\\triangle$ with $a\\in%s$" % (D, fmt(F1["sub"][2])),
                 "all $%d$ are exotic" % N]
    elif g == 528391:
        need += ["$%d$ diagonal fusion systems" % D, "$a\\in%s$ and $b\\in%s$" % (fmt(F1["sub"][2]), fmt(F2["sub"][2])),
                 "The $%d$ of them with $a\\in%s$ and $b\\in%s$ are realizable" % (R, fmt(F1["real"]), fmt(F2["real"]))]
    elif g == 528436:
        assert D == 1 and Wr == 4
        need += ["the diagonal fusion system $(\\mathcal X_2\\times\\mathcal X_2)_\\triangle$", "$%d$ fusion systems of wreath type" % Wr,
                 "All $%d$ are exotic" % N]
    elif g == 528438:
        need += ["$%d$ diagonal fusion systems $(\\mathcal X_2\\times\\mathcal Y_b)_\\triangle$ with $b\\in%s$" % (D, fmt(F2["sub"][2])),
                 "All $%d$ are exotic" % N]
    elif g == 528472:
        need += ["$%d$ diagonal fusion systems" % D, "in $%s$" % fmt(F1["sub"][2]), "$%d$ fusion systems of wreath type" % Wr,
                 "$1\\le a\\le %d$" % F1["n"], "$a\\in%s$" % fmt(F1["sub"][2]),
                 "The $%d$ of them whose constituents are among $\\mathcal Y_1$, $\\mathcal Y_4$ and $\\mathcal Y_5$ are realizable" % R]
        assert F1["real"] == {1, 4, 5}
    elif g == 798624:
        assert D == 2 and F1["sub"][2] == {3, 4} and F2["sub"][2] == {7} and F1["real"] == {1, 2, 3, 4}
        need += ["the two diagonal fusion systems $(\\mathcal E_3\\times\\mathcal B_7)_\\triangle$ and $(\\mathcal E_4\\times\\mathcal B_7)_\\triangle$",
                 "The $%d$ of them with $b\\in%s$ are realizable" % (R, fmt(F2["real"]))]
    elif g == 1387745:
        assert F1["real"] == {1, 2, 3, 4}
        need += ["$%d$ diagonal fusion systems" % D, "$a\\in%s$ and $b\\in%s$" % (fmt(F1["sub"][2]), fmt(F2["sub"][2])),
                 "The $%d$ of them with $b\\notin%s$ are realizable" % (R, fmt(set(range(1, F2["n"] + 1)) - F2["real"]))]
    elif g == 32953:
        assert F1["sub"][2] == {2} and F1["real"] == {1, 2, 3}
        need += ["$%d$ diagonal fusion systems $(\\mathcal L_2\\times\\F(5^4,7,b))_\\triangle$" % D,
                 "$b\\in\\{11,\\dots,20\\}\\cup%s$" % fmt(x for x in F2["sub"][2] if x > 20),
                 "all $%d$ fusion systems" % N, "the $%d$ of them with $b\\in%s$ are realizable and the other $%d$ are exotic" % (R, fmt(F2["real"]), N - R),
                 "those with $j\\in%s$ are realizable" % fmt(F2["real"]), "$1\\le j\\le %d$" % F2["n"]]
    elif g == 262:
        d2 = len([k for k in cons if k[0] == "diagonal" and k[1] == 2])
        w2 = len([k for k in cons if k[0] == "wreath" and k[1] in WREATH_X[2]])
        assert D == d2 + 2 and Wr == F1["n"] + w2 + 3 and F1["sub"][3] == {7} and F1["sub"][6] == {11}
        need = ["The $%d$ fusion systems on $S$ are the $%d$ products" % (N, P), "the $%d$ diagonal fusion systems" % d2,
                "in $%s$" % fmt(F1["sub"][2]), "$(\\mathcal E_7\\times\\mathcal E_7)_{\\triangle 3}$",
                "$(\\mathcal E_{11}\\times\\mathcal E_{11})_{\\triangle 6}$", "the $%d$ fusion systems $\\mathcal E_a\\wr 2$" % F1["n"],
                "the $%d$ fusion systems $(\\mathcal E_a\\wr 2)_4$ and $(\\mathcal E_a\\wr 2)_{2\\times2}$ with $a\\in%s$" % (w2, fmt(F1["sub"][2])),
                "$(\\mathcal E_7\\wr 2)_{\\Sym(3)}$, $(\\mathcal E_7\\wr 2)_6$ and $(\\mathcal E_{11}\\wr 2)_{\\Dih(12)}$",
                "the $%d$ fusion systems whose constituents are among the %s realizable" % (R, {10: "ten"}[len(F1["real"])]),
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
report(not bad_data, "direct products: the description by constituents gives exactly the %d fusion systems of the generated tables%s"
       % (sum(v[0] for v in spec_counts.values()), "" if not bad_data else "; " + "; ".join(bad_data)))
report(not bad_text, "direct products: numbers and index sets in the text%s" % ("" if not bad_text else "; " + "; ".join(bad_text)))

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

# ---------------------------------------------------------------- 3. the theorems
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
    body = s[a:s.index("\\end{Thm}", a)]
    n = e = 0
    good = True
    for g, sfs, exo in re.findall(r"^\$(\d+)\$ & \$\d+\$ & \w+ & \$(\d+)\$ & \$(\d+)\$ &", body, re.M):
        g, sfs, exo = int(g), int(sfs), int(exo)
        n += sfs
        e += exo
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
    good = good and "the $%d$ saturated fusion systems" % n in body and "$%d$ are exotic" % e in body
    good = good and "$%d$ are fusion systems of finite groups" % (n - e) in body
    report(good, "Theorem with label %s: %d fusion systems, %d exotic" % (thm, n, e))
report(counts.get("5^7.1297t") == (1, 1) and len(re.findall(r"^\$1\d\d\d\$ & \$4\$ & no & \$1\$ & \$1\$ & \\ref\{5\^7\.1297\}", s, re.M)) == 6,
       "the six groups M' and M_f")

# ---------------------------------------------------------------- 4. the form of the tables
two = [lab for lab, t in re.findall(r"\\label\{([^}]*)\}(.*?)\\end\{table\}", s, re.S) if "\\begin{tabular}{@{}" in t]
two += ["a theorem"] if "\\twolines" in s.split("\\begin{document}")[1] else []
report(not two, "every row of every table is one line%s" % ("" if not two else "; not in " + ", ".join(two)))
badcols = [lab for lab, h in heads.items() if h[-2:] != ["$\\Out_\\F(S)$", "Example(s)"]]
report(not badcols and len(heads) == 19, "the last two columns of the %d tables of fusion systems are Out_F(S) and Example(s)%s"
       % (len(heads), "" if not badcols else "; not in " + ", ".join(badcols)))
q = [lab for lab, r in tables.items() if any("?" in last(l) for l in r)]
report(not q, "no question mark in an Example column")

# ---------------------------------------------------------------- 5. citations
keys = set()
for m in re.finditer(r"\\cite(?:\[[^\]]*\])?\{([^}]*)\}", s):
    keys.update(k.strip() for k in m.group(1).split(","))
bib = set(re.findall(r"\\bibitem\[[^\]]*\]\{([^}]*)\}", s))
report(keys == bib, "citations and bibliography: %d entries%s" % (len(bib), "" if keys == bib else
       "; not in the bibliography: %s; not cited: %s" % (sorted(keys - bib), sorted(bib - keys))))

# ---------------------------------------------------------------- 6. order of the tables in the PDF
pdf = os.path.join(here, "addendum_v3.pdf")
try:
    t = subprocess.run(["pdftotext", "-layout", pdf, "-"], capture_output=True, text=True, check=True).stdout
    nums = [int(m.group(1)) for m in re.finditer(r"^\s*Table (\d+)\. (?:Saturated|The |Groups )", t, re.M)]
    ncap = len(re.findall(r"\\caption\{", s.split("\\begin{document}")[1]))
    report(nums == list(range(1, ncap + 1)), "the %d tables of the PDF are printed in order" % len(nums))
except (OSError, subprocess.CalledProcessError):
    print("skipped  order of the tables in the PDF (no pdftotext or no PDF)")

body = "\n".join(l for l in s.split("\n") if not l.startswith("%"))
print()
print("left to do in the file: %d passages in blue, of which %d queries, %d [check] marks and %d places for your words"
      % (body.count("\\blue{\\textbf{"), body.count("[Query"), body.count("[check"), body.count("[Your words")))
sys.exit(0 if ok else 1)
