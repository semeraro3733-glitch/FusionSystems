#!/usr/bin/env python3
"""The two tables of the 89 fusion systems on SmallGroup(7^7,2393) in writing/addendum/addendum.tex (Section 9.1).

    python3 computations/order77/scripts/table_2393.py          writes ../tables/sys_2393.tex

The rows are read off from the descriptions in results/7_7/2393.g.  Such a description contains the group O^{7'}(Out_F(A)) and
its module A, the group Out_F(S) = Delta_i or Delta, the indices of the essential subgroups V_0 and E_i, and for each F-class of
essential subgroups E the number of S-classes and the order of Out_F(E).  For every row it is checked that the entries of the table
have these orders and that the classes of the E_i have these lengths, and the last column is compared with results/index.tsv.
"""
import collections
import os
import re

here = os.path.dirname(os.path.abspath(__file__))
root = os.path.join(here, "..", "..", "..")

SL2, SL2x2, SL3 = r"$\SL_2(7)$", r"$\SL_2(7){:}2$", r"$3\times\SL_2(7)$"
GL = r"$\GL_2(7)$"
# Out_F(S) as in [COS17]: its order, its name, the automizers of V_0 and E_0, and the F-classes of the E_i with i > 0
DELTA = {
    "Delta_1": (12, r"$2\times 6$", SL2x2, None, []),
    "Delta_2": (12, r"$2\times 6$", None, SL2x2, [(1, 6), (2, 5), (3, 4)]),
    "Delta_3": (18, r"$3\times 6$", SL3, None, []),
    "Delta_4": (18, r"$3\times 6$", None, SL3, [(1, 2, 4), (3, 5, 6)]),
    "Delta": (36, "$6^2$", GL, GL, [(1, 2, 3, 4, 5, 6)]),
}
ORDER = {SL2: 336, SL2x2: 672, SL3: 1008, GL: 2016}
# Out_F(A), by the group O^{7'}(Out_F(A)) and the order
AUT = {
    ("SL(2,7)", 672): SL2x2, ("SL(2,7)", 2016): GL,
    ("PSL(2,7)", 672): r"$2\times\PGL_2(7)$", ("PSL(2,7)", 1008): r"$3\times\PGL_2(7)$", ("PSL(2,7)", 2016): r"$6\times\PGL_2(7)$",
    ("A7", 10080): r"$2\times\Sym(7)$", ("A7", 15120): r"$3\times\Sym(7)$", ("A7", 30240): r"$6\times\Sym(7)$",
    ("PSU(3,3)", 36288): r"$3\times(\PSU_3(3){:}2)$", ("PSU(3,3)", 72576): r"$6\times(\PSU_3(3){:}2)$",
    ("6.PSL(3,4)", 241920): r"$6^{\;.}\PSL_3(4).2_1$", ("6_1.PSU(4,3)", 39191040): r"$6_1^{\;.}\PSU_4(3).2_2$",
}
HEAD = (r"$\F$ & $\Out_\F(A)$ & $A$ & $\Out_\F(V_0)$ & $\Out_\F(E_0)$ & $\F$-classes of $E_i$, $i\ne0$ & $\Out_\F(S)$ & Example(s)"
        r" \\ \hline")


def table_rows():
    """the 89 rows, each as a list of cells"""
    text = open(os.path.join(root, "results", "7_7", "2393.g")).read().replace("\\\n", "")
    descs = re.findall(r'\bdesc\s*:=\s*"([^"]*)"', text)
    index = [l.rstrip("\n").split("\t") for l in open(os.path.join(root, "results", "index.tsv"))]
    groups = {int(r[2]): r[5] for r in index if r[:2] == ["7_7", "2393"] and r[3] == "realizable"}
    assert len(descs) == 89 == sum(r[:2] == ["7_7", "2393"] for r in index)
    rows = []
    for j, d in enumerate(descs, 1):
        L, delta, ess, n = re.match(r"(.*?), Out_F\(S\) = (Delta(?:_\d)?), \{([^}]*)\}: \|Out_F\(S\)\| = (\d+) ", d).groups()
        order, name, autV, autE, classes = DELTA[delta]
        assert order == int(n), d
        # the essential subgroups in the description: isomorphism type, number of S-classes, |Out_F(E)|
        data = [(t, int(k), int(o)) for t, k, o in re.findall(r"(7\^6|7\^2|7\^\{1\+2\}_\+)[^\[;]*\[(\d+) S-class\(es\), N:E=7, Out_F\(E\) = [^\]]* of order (\d+)\]", d)]
        ess = set(ess.split(",")) - {""}
        expected = []
        if L == "A not essential":
            a = module = "$-$"
        else:
            L, module = L.split(" on ")
            order_a = [o for t, k, o in data if t == "7^6"][0]
            a = AUT[L, order_a]
            expected.append(("7^6", 1, order_a))
            module = "simple" if module == "a simple module" else "$%s$" % module
        v = e = "$-$"
        if "V_0" in ess:
            v = autV
            expected.append(("7^2", 1, ORDER[v]))
        if "E_0" in ess:
            e = autE
            expected.append(("7^{1+2}_+", 1, ORDER[e]))
        ess -= {"V_0", "E_0"}
        sets = [c for c in classes if "E_%d" % c[0] in ess]
        assert ess == {"E_%d" % i for c in sets for i in c}, d
        expected += [("7^{1+2}_+", len(c), ORDER[SL2]) for c in sets]
        assert sorted(expected) == sorted(data), (j, d, expected, data)
        rows.append(["$%d$" % j, a, module, v, e, ", ".join(r"$\{%s\}$" % ",".join(map(str, c)) for c in sets) or "$-$", name,
                     "$\\%s$" % groups[j] if j in groups else "$-$"])
    return rows


def table(rows, first, last, part, label):
    return "\n".join([
        "% ---- Table: SmallGroup(7^7,2393), " + part, r"\begin{table}[H]",
        r"\caption{Saturated fusion systems on the group $\sg(7^7,2393)$, $%d\le j\le%d$}" % (first, last), r"\label{%s}" % label,
        r"\fontsize{8.5}{10.5}\selectfont", r"\setlength{\tabcolsep}{4pt}", r"\renewcommand{\arraystretch}{1.12}",
        r"\begin{tabular}{|%s}" % ("c|" * 8), r"\hline", HEAD]
        + [" & ".join(r) + r" \\" for r in rows[first - 1:last - 1]] + [" & ".join(rows[last - 1]) + r" \\ \hline", r"\end{tabular}", r"\end{table}"])


if __name__ == "__main__":
    rows = table_rows()
    out = os.path.join(here, "..", "tables", "sys_2393.tex")
    with open(out, "w") as f:
        f.write(table(rows, 1, 44, "I", "7^7.2393t1") + "\n" + table(rows, 45, 89, "II", "7^7.2393t2") + "\n")
    print("89 rows,", sum(r[-1] != "$-$" for r in rows), "of them realizable ->", os.path.relpath(out, root))
