#!/usr/bin/env python3
"""Which fusion systems in results/ are realizable, and what are the constituents of those on direct products?

    python3 results/build/index.py          writes ../index.tsv, one line for every fusion system
    python3 results/build/index.py test     the same, and prints a line for each group

The answers are in the paper (../../writing/addendum/addendum.tex); this program connects them with the numbers of the stored
fusion systems.  It uses for a group S

  * the theorem on the order of S, if all fusion systems on S are exotic or all are realizable;
  * the table for S in the paper, if there is one.  The row j must fit the stored fusion system j: the same order of Out_F(S), and
    the same essential subgroups E with the same orders of Out_F(E).  A fusion system is realizable if there is a group in the last column;
  * for the direct products S = S_1 x S_2 the constituents F_1 and F_2 (section "Direct products" of the paper).  All fusion systems that can be built
    from the factors are listed here, with the order of Out_F(S) and, for each F-class of essential subgroups, |E|, |Z(E)|, the number
    of S-classes and the order of Out_F(E).  The file sides.txt, written by sides.g, contains for each stored fusion system the classes that belong
    to the same factor, the type and the index k of the construction, and the orders of Out_{F_i}(S_i).  For every set of these
    invariants there must be as many stored fusion systems as constructions.  A fusion system is realizable if and only if F_1 and F_2 are.
    Twelve fusion systems are not built from the factors; they are compared with their tables in the paper;
  * for the smaller orders (small.py) the last columns of the tables of [PS21] in small.tsv.  If S is one of the factors above, the fusion system j on S must
    have the invariants of the fusion system j in the list for this factor, and the same mark `realizable' or `exotic'.

The columns `simple' and O^{p'}(F) are taken from normal.txt, which was computed with normal.g.  On the direct products they are compared
with the constituents: F is not simple, except for some of the twelve fusion systems, and O^{p'}(F) = O^{p'}(F_1) x O^{p'}(F_2).  This rule
also gives the entries that are ? in normal.txt.  The O^{p'}(F_i) are taken from factors.txt (see factors.g), and from the lines of
normal.txt for the other direct products with the same constituents; if there are both, they must agree.
"""
import collections
import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))
if here not in sys.path:
    sys.path.insert(0, here)
import small  # noqa: E402
from paper import NUMBER  # noqa: E402

root = os.path.join(here, "..", "..")
tex = open(os.path.join(root, "writing", "addendum", "addendum.tex")).read()
ORDERS = ("3_3", "3_4", "3_5", "3_6", "3_7", "3_8", "3_9", "3_10", "5_3", "5_4", "5_5", "5_6", "5_7", "5_8", "7_3", "7_4", "7_5", "7_6", "7_7")

# ============================================================ the stored fusion systems


def read_desc(path):
    return re.findall(r'\bdesc\s*:=\s*"([^"]*)"', open(path).read().replace("\\\n", ""))


def stored(order, group):
    return read_desc(os.path.join(root, "results", order, group + ".g"))


def invariants(desc):
    """|Out_F(S)| and, for each F-class of essential subgroups, log_p |E|, |Z(E)|, the number of S-classes, |Out_F(E)|"""
    out = int(re.search(r"\|Out_F\(S\)\| = (\d+)", desc).group(1))
    ess = []
    for x in desc.split("essentials: ")[1].split("; "):
        m = re.search(r"\[(\d+) S-class\(es\), N:E=\d+, Out_F\(E\) = .* of order (\d+)\]$", x)
        n, o = int(m.group(1)), int(m.group(2))
        t = x.split(" ")[0]
        z = re.search(r"\(\|Z\|=(\d+)", x[:x.index("[")])
        extra = re.fullmatch(r"(\d+)\^\{1\+(\d+)\}_\+", t)
        if extra:
            k, z = 1 + int(extra.group(2)), int(extra.group(1))
        else:                                       # 3^4, 81x81, 5x5x25x25
            size = 1
            for f in t.split("x"):
                q = f.split("^")
                size *= int(q[0]) ** int(q[1] if len(q) > 1 else 1)
            z = int(z.group(1)) if z else size
            p = next(p for p in (3, 5, 7) if size % p == 0)
            k = 0
            while size > 1:
                size, k = size // p, k + 1
        ess.append((k, z, n, o))
    return out, ess


# ============================================================ the tables of the paper
ORDER = {r"\Gamma\mathrm L_2(9)": 11520, r"\SDih(16)": 16, r"\mathrm Q_8": 8, r"\Dih(8)": 8, r"\Sym(3)": 6, r"\Sym(4)": 24, r"\Sym(5)": 120, r"\Sym(6)": 720, r"\Sym(7)": 5040, r"\Alt(6)": 360,
         r"W(A_6)": 5040, r"W(E_6)": 51840, r"W(B_6)": 46080, r"W(D_6)": 23040, r"W(D_6)\langle2r\rangle": 46080, r"ZW(B_6)": 92160, r"ZW(D_6)": 46080, "Z": 4, r"\Gamma": 480, r"2^5\Gamma": 7680,
         r"2^6\Gamma": 15360, r"G(4,1,6)": 4 ** 6 * 720, r"G(4,1,6)^+": 4 ** 6 * 360, r"G(4,2,6)": 4 ** 6 * 360, r"G(4,4,6)": 4 ** 5 * 720, r"2^{\;.}\PSL_3(4).2^2": 161280,
         r"2^{\;.}\PSL_3(4).2_3": 80640, r"2^{\;.}\Alt(7)": 5040, r"2^2\wr2": 32, r"2\wr\Sym(4)": 384}


def order(x):
    """the order of the group in a cell of a table, or None if it is not read"""
    x = x.replace("$", "").replace(" ", "")
    if x in ORDER:
        return ORDER[x]
    if x.endswith(r"_\Sigma"):                      # a subgroup of index 6 of G(4,1,6) or of one of its subgroups
        n = order(x[:-len(r"_\Sigma")])
        return n and n // 6
    parts, depth, cur = [], 0, ""
    for c in x.replace(r"\times", "*").replace("{:}", "*"):
        depth += (c == "(") - (c == ")")
        if c == "*" and depth == 0:
            parts.append(cur)
            cur = ""
        else:
            cur += c
    parts.append(cur)
    if len(parts) > 1:
        r = [order(p) for p in parts]
        return None if None in r else r[0] * order_product(r[1:])
    if x.startswith("(") and x.endswith(")"):
        return order(x[1:-1])
    m = re.fullmatch(r"(\d+)(?:\^\{?(\d+)\}?)?", x)
    if m:
        return int(m.group(1)) ** int(m.group(2) or 1)
    m = re.fullmatch(r"\\(P?)([SG])L_2\((\d+)\)", x)
    if m:
        q = int(m.group(3))
        n = q * (q * q - 1)
        if m.group(2) == "S":
            return n // 2 if m.group(1) else n
        return n if m.group(1) else n * (q - 1)
    return None


def order_product(r):
    n = 1
    for a in r:
        n *= a
    return n


def table(label):
    i = tex.index(r"\label{%s}" % label)
    i = tex.index(r"\begin{tabular}", i)
    ls = [[c.strip() for c in re.sub(r"\\\\.*$", "", l).split("&")] for l in tex[i:tex.index(r"\end{tabular}", i)].split("\n") if "&" in l]
    return ls[0], [l for l in ls[1:] if re.fullmatch(r"\$ ?\d+\$", l[0])]


V3, E3 = (2, 9), (3, 3)
V5, V7 = (2, 25), (2, 49)
# group: labels of the tables, and for the columns with the groups Out_F(E) the numbers log_p |E| and |Z(E)|
# (the last number is the number of S-classes for each entry, if it is not 1)
TABLES = {
    ("3_8", "2221"): (["3^8.2221t"], {"V_0": V3, "V_1": V3, "V_2": V3, "E_0": E3}),
    ("3_8", "2223"): (["3^8.2223t"], {"V_0": V3}),
    ("3_8", "2224"): (["3^8.2224t"], {"V_0": V3}),
    ("3_8", "2226"): (["3^8.2226t"], {"V_0": V3, "V_2": V3}),
    ("3_8", "704128"): (["704128.t"], {"E_1": (6, 9), "E_2": (6, 729), "E_3": (4, 81)}),
    ("3_8", "704148"): (["704148.t"], {"E": (4, 81)}),
    ("3_8", "704154"): (["704154.t"], {"E": (4, 81)}),
    ("3_9", "17595"): (["17595.t"], {"A": (8, 6561), "V_0": V3, "E_0": E3, "E_1": E3, "E_2": E3}),
    ("3_9", "89091561"): (["89091561.t"], None),
    ("3_9", "91796221"): (["91796221.t"], None),
    ("3_9", "91817415"): (["91817415.t"], None),
    ("3_9", "91871892"): (["91871892.t"], None),
    ("3_9", "4034177555"): (["4034177555.t"], None),
    ("3_9", "UT3_27"): (["UT27.t"], None),
    ("5_7", "1287"): (["5^7.1287t"], {"A": (6, 5 ** 6), "V_0": V5, "E_0": (3, 5)}),
    ("5_7", "23224"): (["5^7.23224t"], {"A": (6, 5 ** 6), "V_0": (3, 125), "E_0": (4, 25)}),
    ("7_6", "302"): (["7^6.302t"], None),
    ("7_6", "773"): (["7^6.773t"], None),
    ("7_6", "780"): (["7^6.780t"], None),
    ("7_6", "794"): (["7^6.794t1", "7^6.794t2"], dict([("A", (5, 7 ** 5)), ("E_0", (3, 7))] + [("V_%d" % i, V7) for i in range(7)])),
    ("7_6", "807"): (["7^6.807t"], dict([("Q", (5, 7)), ("R", (5, 49))] + [("V_%d" % i, V7) for i in range(6)])),
}
# the tables of the order 5^8 (one row for each fusion system; they are compared with the stored ones by check_addendum.py)
TABLES58 = {"S_0": "t:Sb0", "7.1287.10020": "t:B0000", "C5wrC5_x_C5_x_C5": "t:Alt35"}


def fits(head, row, types, inv, factor):
    out, ess = inv
    s = head.index(r"$\Out_\F(S)$")
    if order(row[s]) not in (None, out):
        return False
    want = []                                       # for each class: type, number of S-classes, order
    names = {}
    for c, h in zip(row[:s], head[:s]):
        m = re.fullmatch(r"\$\\Out_\\F\((.*)\)\$", h)
        if not m or c in ("$-$", ""):
            continue
        conj = re.fullmatch(r"\$(.*?)\s*\\sim_\\F\s*(.*?)\$", c)
        if conj:
            k = [n for n in conj.groups() if n in names][0]
            want[names[k]][1] += factor
        else:
            names[m.group(1)] = len(want)
            want.append([types and types[m.group(1)], factor, order(c)])
    if len(want) != len(ess):
        return False
    rest = list(ess)
    for t, n, o in sorted(want, key=lambda w: w[2] is None):
        i = [j for j, e in enumerate(rest) if (t is None or e[:2] == t) and e[2] == n and o in (None, e[3])]
        if not i:
            return False
        rest.pop(i[0])
    return True


def example(cell):
    return cell not in ("$-$", "") and "FDRV" not in cell


# groups for which the last column of the table uses names that are defined in the text
NAMES = {("3_9", "89091561"): "L = PSL_3(19); Section " + NUMBER["3^9.89091561"], ("3_9", "4034177555"): "L = PSU_3(8), M = ^3D_4(2); Section " + NUMBER["3^9.4034177555"]}


def text(cell):
    """the last column of a table as plain text"""
    if cell == "$-$":
        return ""
    for a, b in ((r"\FDRV", "F_DRV"), (r"\langle ", "<"), (r"\langle", "<"), (r"\rangle", ">"), (r"\mathrm{PGSp}", "PGSp"), (r"\mathrm{P\Gamma Sp}", "PGammaSp"), (r"\mathrm{PGU}", "PGU"), (r"\mathrm{P}", "P"), (r"\mathrm{Fi}", "Fi"),
                 (r"{}^", "^"), (r"\mathrm ", ""), (r"\varphi", "phi"), (r"\Gee", "G"), (r"\times ", " x "), (r"\Alt", "Alt"), (r"\Sym", "Sym"), ("$", ""), ("\\", "")):
        cell = cell.replace(a, b)
    return re.sub(r"\s+", " ", re.sub(r"\{(\w+)\}", r"\1", cell)).strip()


# ============================================================ the direct products
def F(out, *classes):
    return out, [(k, z, n, o) for (k, z), n, o in classes]


def factor(path, perm):
    """the fusion systems on a factor from a file of the computations; perm: their numbers in the paper"""
    d = [invariants(x) for x in read_desc(os.path.join(root, "computations", *path))]
    assert sorted(perm) == list(range(1, len(d) + 1)), path
    return [d[perm.index(j)] for j in range(1, len(d) + 1)]


A3, A4, G4, K4, Q5 = (3, 27), (4, 81), (4, 81), (4, 9), (5, 27)
SY = [F(2, (V3, 1, 24), (V3, 1, 24), (V3, 1, 24)), F(2, (V3, 1, 24), (V3, 1, 24)), F(2, (V3, 1, 24)), F(4, (E3, 1, 48), (V3, 2, 24)), F(4, (V3, 1, 48), (V3, 2, 24)), F(4, (V3, 2, 24)), F(4, (V3, 1, 48))]
SX = [F(2, (V3, 1, 24)), F(4, (V3, 1, 48))]
# name of the fusion systems on a factor: log_p |S|, |Z(S)|, the fusion systems, the realizable ones, and for each index k the
# fusion systems with a normal subsystem of index k (Tables 1-8 of [PS21], Section 2.2 and Sections 3-8 of the paper)
FACTOR = {
    "E": (3, 3, [F(4, (V3, 1, 48), (V3, 1, 48)), F(8, (V3, 2, 48), (V3, 2, 48)), F(8, (V3, 2, 48)), F(16, (V3, 4, 48))], {1, 2, 3, 4}, {2: {3, 4}}),
    "W": (4, 3, [F(2, (A3, 1, 24), (V3, 1, 24)), F(2, (V3, 1, 24)), F(2, (E3, 1, 24), (A3, 1, 24)), F(4, (E3, 1, 48), (A3, 1, 48)), F(4, (A3, 1, 48), (V3, 1, 48)), F(4, (V3, 1, 48))], {1, 3, 4, 5}, {2: {4, 5, 6}}),
    "X": (4, 3, SX, set(), {2: {2}}),
    "Y": (4, 3, SY, {1, 4, 5}, {2: {5, 6, 7}}),
    "B": (5, 3, [F(4, (G4, 1, 48), (E3, 1, 48), (E3, 2, 24)), F(4, (G4, 1, 48), (E3, 2, 24), (V3, 1, 48)), F(4, (E3, 2, 24), (V3, 1, 48)), F(4, (G4, 1, 48), (E3, 1, 48)), F(4, (G4, 1, 48), (E3, 2, 24)),
                 F(4, (G4, 1, 48), (V3, 1, 48)), F(4, (V3, 1, 48))], {1, 7}, {2: {7}}),
    "C": (5, 9, [F(4, (K4, 1, 48), (A4, 1, 192)), F(4, (K4, 1, 48), (A4, 1, 120)), F(4, (A4, 1, 48), (A3, 1, 48)), F(4, (A4, 1, 120), (A3, 1, 48)), F(4, (A4, 1, 192), (A3, 1, 48)),
                 F(8, (K4, 1, 96), (A4, 1, 384)), F(8, (K4, 1, 96), (A4, 1, 240)), F(8, (A4, 1, 384), (A3, 1, 96)), F(8, (A4, 1, 240), (A3, 1, 96))], {1, 2, 5, 6, 7, 8}, {2: {6, 7, 8, 9}}),
    "F(3^6,95,%d)": (6, 3, SY, {1, 4, 5}, {2: {5, 6, 7}}),
    "F(3^6,97,%d)": (6, 3, SX, set(), {2: {2}}),
    "F(3^6,98,%d)": (6, 3, SX, set(), {2: {2}}),
    "F(3^6,99,%d)": (6, 3, SX[:1], set(), {}),
    "F(3^6,100,%d)": (6, 3, [F(2, (V3, 1, 24), (V3, 1, 24)), F(2, (V3, 1, 24)), F(2, (V3, 1, 24))], set(), {}),
    "F(3^6,149,%d)": (6, 9, [F(4, (Q5, 1, 48), (Q5, 1, 48)), F(8, (Q5, 2, 48))], {1, 2}, {2: {2}}),
    "F(3^6,479,%d)": (6, 27, [F(16, ((5, 243), 1, 1920), (A4, 1, 192)), F(16, ((5, 243), 1, 1920), (Q5, 1, 192)), F(32, ((5, 243), 1, 3840), (Q5, 1, 384)), F(32, ((5, 243), 1, 3840), (A4, 1, 384))],
                      {1, 2, 3, 4}, {2: {3, 4}}),
    "L": (3, 5, factor(("order57", "validation", "5_3", "data", "systems", "3.g"), [1, 2, 3]), {1, 2, 3}, {2: {2}}),
    "F(5^4,7,%d)": (4, 5, factor(("order57", "validation", "5_4", "data", "systems", "7.g"),
                                 [1, 2, 3, 4, 5, 6, 7, 9, 8, 10, 11, 13, 14, 12, 16, 17, 15, 18, 20, 19, 21, 22, 23, 26, 27, 25, 28, 24, 30, 29]),
                    {1, 11, 21, 22, 23, 26}, {2: set(range(11, 21)) | {23, 24, 25, 26, 28, 29, 30}}),
    "E7": (3, 7, factor(("order76", "validation", "7_3", "data", "systems", "3.g"), list(range(1, 14))), set(range(1, 14)) - {8, 10, 13}, {2: {4, 6, 9, 11, 12, 13}, 3: {7}, 6: {11}}),
}
# group: the factors, and the number of fusion systems which are not built from them (all realizable)
PRODUCTS = {
    ("3_8", "528387"): ("W", "W", 6), ("3_8", "528389"): ("W", "X", 0), ("3_8", "528391"): ("W", "Y", 0), ("3_8", "528436"): ("X", "X", 0), ("3_8", "528438"): ("X", "Y", 0), ("3_8", "528472"): ("Y", "Y", 0),
    ("3_8", "798624"): ("E", "B", 0), ("3_8", "1387745"): ("E", "C", 0),
    ("3_9", "347923739"): ("W", "B", 0), ("3_9", "347925007"): ("X", "B", 0), ("3_9", "347927605"): ("Y", "B", 0), ("3_9", "355816130"): ("E", "F(3^6,95,%d)", 0), ("3_9", "355816132"): ("E", "F(3^6,97,%d)", 0),
    ("3_9", "355816134"): ("E", "F(3^6,98,%d)", 0), ("3_9", "355816150"): ("E", "F(3^6,99,%d)", 0),
    ("3_9", "355816152"): ("E", "F(3^6,100,%d)", 0), ("3_9", "4033258097"): ("E", "F(3^6,149,%d)", 0), ("3_9", "5937814051"): ("E", "F(3^6,479,%d)", 0),
    ("3_9", "4034084638"): ("C", "W", 6), ("3_9", "4034084640"): ("C", "X", 0), ("3_9", "4034084642"): ("C", "Y", 0),
    ("5_7", "32953"): ("L", "F(5^4,7,%d)", 0), ("7_6", "262"): ("E7", "E7", 0),
    ("3_6", "453"): ("E", "E", 0), ("3_7", "8705"): ("E", "W", 0), ("3_7", "8707"): ("E", "X", 0), ("3_7", "8709"): ("E", "Y", 0), ("5_6", "240"): ("L", "L", 0),
}
WREATH = {1: ("2",), 2: ("4", "2x2"), 3: ("6", "Sym(3)"), 6: ("Dih(12)",)}         # the groups X of the fusion systems (F_1 wr 2)_X of index k
GROUPS = {"C2": "2", "C4": "4", "C2xC2": "2x2", "C6": "6", "S3": "Sym(3)", "D12": "Dih(12)"}      # their names in sides.txt


def name(f, j):
    return f % j if "%" in f else "%s_%d" % (f.rstrip("7"), j)


# the type of E = 3^2 x W, 3^2 x X and 3^2 x Y in the SmallGroups library
TYPE = {"3^6#479": "W", "3^6#480": "X", "3^6#481": "Y"}


def with_types(desc):
    """the invariants, and for each class of essential subgroups E = 3^2 x S_2 with S_2 = W, X or Y the name of S_2"""
    out, ess = invariants(desc)
    ids = [re.sub(r" \([^#]*\) ", "", e.split(" [")[0]) for e in desc.split("essentials: ")[1].split("; ")]
    return out, [e + (TYPE.get(i, ""),) for e, i in zip(ess, ids)]


# the fusion systems which are not determined by these invariants.  In the first group the essential subgroups P x S_2 have class 3 and S_1 x Q_i class 2 (see systems.md); in the second one the essential subgroup
# V_0 or V_2 of B(3,6;0,1,1,0) is found by v0v2.g
CHOICE = {("3_9", "4033258097"): {4: "E_3 x F(3^6,149,1)", 5: "E_1 x F(3^6,149,2)"},
          ("3_9", "355816152"): {j: "E_%d x F(3^6,100,%d)" % ((j + 2) // 3, (j - 1) % 3 + 1) for j in (2, 3, 5, 6, 8, 9, 11, 12)}}


def constructions(f1, f2):
    """name, realizable, invariants: type, k, |Out_F(S)|, all classes, |Out_{F_i}(S_i)| (with the classes on the side i for the type x)"""
    (n1, z1, s1, r1, u1), (n2, z2, s2, r2, u2) = FACTOR[f1], FACTOR[f2]
    same = f1 == f2

    out = []
    for k in sorted({1} | set(u1) & set(u2)):
        A = sorted(u1[k]) if k > 1 else range(1, len(s1) + 1)
        for a in A:
            for b in sorted(u2[k]) if k > 1 else range(1, len(s2) + 1):
                if same and b < a:
                    continue
                x, y = s1[a - 1], s2[b - 1]
                side1 = tuple(sorted((l + n2, z * z2, n, o * y[0] // k, f2 if f2 in TYPE.values() and l == 2 else "") for l, z, n, o in x[1]))
                side2 = tuple(sorted((l + n1, z * z1, n, o * x[0] // k, f1 if f1 in TYPE.values() and l == 2 else "") for l, z, n, o in y[1]))
                nm = "%s x %s" % (name(f1, a), name(f2, b))
                out.append((nm if k == 1 else "(%s)_diag%s" % (nm, "" if k == 2 else k), a in r1 and b in r2,
                            ("x", k, x[0] * y[0] // k, tuple(sorted(side1 + side2)), tuple(sorted([(x[0], side1), (y[0], side2)])))))
        for a in A if same else []:
            x = s1[a - 1]
            cl = tuple(sorted((l + n1, z * z1, 2 * n, o * x[0] // k, f1 if f1 in TYPE.values() and l == 2 else "") for l, z, n, o in x[1]))
            for X in WREATH[k]:
                nm = "%s wr 2" % name(f1, a)
                out.append((nm if k == 1 else "(%s)_%s" % (nm, X), a in r1, (X, k, 2 * x[0] ** 2 // k, cl, (x[0], x[0]))))
    return out


def read_sides():
    """(folder, group, number) -> None, or the numbers of the essential subgroups on each side, the type, k, the orders of the groups Out_{F_i}(S_i)"""
    res = {}
    with open(os.path.join(here, "sides.txt")) as f:
        for l in f:
            if l[0] != "#":
                g, j, *w = l.split()
                key = tuple(g.split("/")) + (int(j),)
                assert key not in res, key
                res[key] = None
                if w != ["other"]:
                    res[key] = [[int(i) for i in x.split(",") if x != "-"] for x in w[0].split("|")], GROUPS.get(w[1], w[1]), int(w[2]), [int(a.split(".")[0]) for a in w[3].split(",")]
    return res


def product(key, sides):
    """for each stored fusion system on a direct product: name, realizable"""
    f1, f2, more = PRODUCTS[key]
    cons = constructions(f1, f2)
    by = collections.defaultdict(list)
    for nm, real, inv in cons:
        by[inv].append((nm, real))
    D, inv = [with_types(d) for d in stored(*key)], []
    for j, (out, ess) in enumerate(D):
        if sides[key + (j + 1,)] is None:
            inv.append(None)
            continue
        part, typ, k, outs = sides[key + (j + 1,)]
        if typ == "x":
            last = tuple(sorted((o, tuple(sorted(ess[i - 1] for i in c))) for o, c in zip(outs, part)))
        else:
            last = tuple(outs)
        inv.append((typ, k, out, tuple(sorted(ess)), last))
    count = collections.Counter(inv)
    assert count.pop(None, 0) == more, (key, "fusion systems which are not built from the factors", [j + 1 for j, x in enumerate(inv) if x is None])
    assert set(count) == set(by) and all(len(by[x]) == n for x, n in count.items()), (key, "constructions and stored fusion systems do not agree",
                                                                                     [(j + 1, x) for j, x in enumerate(inv) if x and len(by.get(x, [])) != count[x]][:3])
    res = []
    for j, x in enumerate(inv):
        c = by[x] if x else [("", True)]
        if len(c) > 1:
            c = [y for y in c if y[0] == CHOICE[key][j + 1]]
        assert len(c) == 1, (key, j + 1, by[x])
        res.append(c[0])
    names = [nm for nm, _ in res if nm]
    assert len(set(names)) == len(names), key
    return res


# the tables of the fusion systems which are not built from the factors: log_p |E| and |Z(E)| for the essential subgroups in the columns.  The
# subgroup T of index 9 is essential in some fusion systems on the first group; on the second one it is never essential.
EXTRA = {("3_8", "528387"): ("528387.t", {"A^{(1)}": (7, 81), "V_0^{(1)}": (6, 27), "E_0^{(1)}": (7, 9), "T": (6, 729)}),
         ("3_9", "4034084638"): ("4034084638.t", {"A^{(1)}": (8, 243), "V_0^{(1)}": (7, 81), "E_0^{(1)}": (8, 27)})}


def extra(key):
    """the numbers of the fusion systems in the rows of this table, with the last column; every row must fit exactly one of them"""
    label, types = EXTRA[key]
    head, rs = table(label)
    head = [re.sub(r"^\$\\Out_\\F\((.*)\)\$$", r"\1", h) for h in head]
    D, sides, res = [invariants(d) for d in stored(*key)], read_sides(), []
    for r in rs:
        want = sorted(types[h] + (1 if h == "T" else 2,) for h, c in zip(head, r) if h in types and c != "$-$")
        cells = {types[h]: order(c) for h, c in zip(head, r) if h in types}
        good = [j for j, (out, ess) in enumerate(D, 1) if sides[key + (j,)] is None and order(r[head.index("S")]) in (None, out) and sorted(e[:3] for e in ess) == want
                and all(cells[e[:2]] in (None, e[3]) for e in ess)]
        assert len(good) == 1 and example(r[-1]), (key, r[0], good)
        res.append((good[0], text(r[-1])))
    assert len({j for j, _ in res}) == len(res) == PRODUCTS[key][2], key
    return res


def small_order(o, g):
    """for each fusion system on a group in small.tsv: realizable, name, finite groups"""
    cells, D = small.finite_groups()[o + "/" + g], [invariants(d) for d in stored(o, g)]
    assert len(cells) == len(D), (o, g)
    real = [c != "-" and not c.startswith("F_DRV") for c in cells]
    f = small.FACTORS.get(o + "/" + g)
    if f in FACTOR:                                 # the list of the fusion systems on this factor
        n, z, systems, r, _ = FACTOR[f]
        assert [(out, sorted(ess)) for out, ess in D] == [(out, sorted(ess)) for out, ess in systems] and {j for j, x in enumerate(real, 1) if x} == set(r), (o, g)
    elif f:
        assert {j for j, x in enumerate(real, 1) if x} == REAL58[f[:f.rindex(",")]], (o, g)
    return real, ["" if x or c == "-" else c for x, c in zip(real, cells)], [c if x else "" for x, c in zip(real, cells)]


REAL58 = {"L": {1, 2, 3}, "E": set(range(1, 14)) - {8, 10, 13}, "F(5^4,7": {1, 11, 21, 22, 23, 26}, "F(5^5,30": {12, 20, 53}, "F(7^4,7": {3, 6}}


def named(desc):
    """the name at the beginning of the description, for the direct products of order 5^8 and 7^7"""
    nm = desc[:desc.index(": |Out_F(S)|")]
    cons = re.findall(r"([LE])_(\d+)|(F\(\d\^\d,\d+),(\d+)\)", nm)
    assert len(cons) == (1 if " wr " in nm else 2), nm
    return nm, all(int(b or d) in REAL58[a or c] for a, b, c, d in cons)


# ============================================================ the theorems with the lists of groups
def theorem_counts():
    """(order, group) -> number of fusion systems, number of exotic ones"""
    sys.path.insert(0, here)
    from make_readmes import TEXT, theorem_groups
    counts = {(o, g): (k, e) for o in TEXT for g, k, e in theorem_groups(o)}
    counts.update({(o, g): (k, e) for o in small.GROUPS for g, _, k, e, _ in small.GROUPS[o]})
    return counts


def index():
    counts, sides, rows, notes = theorem_counts(), read_sides(), [], []
    for o in ORDERS:
        d = os.path.join(root, "results", o)
        for g in sorted((f[:-2] for f in os.listdir(d) if f.endswith(".g")), key=lambda x: (len(x), x)):
            key, D = (o, g), stored(o, g)
            k, e = counts.get(key, (len(D), len(D)))
            assert k == len(D), key
            names, groups, how = [""] * k, [""] * k, "all fusion systems are %s" % ("exotic" if e == k else "realizable")
            real = [e == 0] * k
            if key in TABLES:
                labels, types = TABLES[key]
                head, rs = table(labels[0])
                rs = [r for l in labels for r in table(l)[1]]
                inv = [invariants(x) for x in D]
                good = [j for j in range(k) if fits(head, rs[j], types, inv[j], 2 if g == "4034177555" else 1)]
                assert len(rs) == k == len(good), (key, len(rs), k, [j + 1 for j in range(k) if j not in good])
                assert [int(r[0].strip("$ ")) for r in rs] == list(range(1, k + 1)), key
                real, how = [example(r[-1]) for r in rs], "table %s, the rows fit" % ", ".join(labels)
                names, groups = [["" if x == real[j] else text(r[-1]) for j, r in enumerate(rs)] for x in (True, False)]
                if key in NAMES:
                    groups = [x and "%s (%s)" % (x, NAMES[key]) for x in groups]
            elif o == "5_8" and g in TABLES58:
                rs = table(TABLES58[g])[1]
                assert len(rs) == k, key
                real, how = [example(r[-1]) for r in rs], "table " + TABLES58[g]
                names, groups = [["" if x == real[j] else text(r[-1]) for j, r in enumerate(rs)] for x in (True, False)]
            elif key in PRODUCTS:
                res = product(key, sides)
                names, real, how = [x[0] for x in res], [x[1] for x in res], "constituents, %d names" % sum(1 for x in res if x[0])
                for j, t in extra(key) if key in EXTRA else ():
                    assert not names[j - 1], (key, j)
                    groups[j - 1] = t
            elif o in small.GROUPS:
                (real, names, groups), how = small_order(o, g), "the tables of [PS21]" if o[2] > "3" else "the tables of [RV04]"
            elif key == ("7_7", "2393"):
                names = [d[:d.index(": |Out_F(S)|")] for d in D]
                real, how = [n.startswith("A7 on W_1/W_5, ") and n.endswith("{V_0}") for n in names], "Section " + NUMBER["7^7.2393"]
                groups = [{12: "PGL_7(8).2", 18: "PGL_7(8).3", 36: "PGL_7(8).6"}[invariants(d)[0]] if r else "" for d, r in zip(D, real)]
            elif key == ("3_9", "89099491"):
                groups = ["(L x L)<sigma,t> (L = PSU_3(8) or PSL_3(64); Section %s)" % NUMBER["3^9.89099491"]]
            elif " x " in D[0].split("|Out_F(S)|")[0]:
                names, real = [list(x) for x in zip(*map(named, D))]
                how = "constituents"
            assert real.count(False) == e, (key, real.count(False), e)
            notes.append("%s/%s: %d fusion systems, %d exotic; %s" % (o, g, k, e, how))
            for j in range(k):
                out, ess = invariants(D[j])
                rows.append([o, g, str(j + 1), "realizable" if real[j] else "exotic", names[j], groups[j], str(out), str(len(ess)), " ".join("%s(%d)" % (t, n) for t, n in essential_types(D[j]))])
    return [r[:4] + [x] + r[4:6] + [y] + r[6:] for r, (x, y) in zip(rows, normal(rows))], notes


# the other direct products (see ../README.md); all their fusion systems are built from the factors and realizable, and they have no names in the index
UNNAMED = {("3_9", "4716031896"), ("3_9", "4716032182"), ("3_9", "UT3_3_x_UT3_9"), ("3_9", "UT3_3_x_UT3_3_x_UT3_3")}


# On these two groups of type PSL_3(q), with q = 27 and 49, every fusion system F is that of an extension G of L = PSL_3(q) by a group of order prime to p.  So F_S(L) has index prime to p in F, and
# O^{p'}(F) = O^{p'}(F_S(L)) = F_S(L), which is the fusion system number 1.  (The direct computation with normal.g needs too much memory here.)
PSL3 = {("3_9", "UT3_27"), ("7_6", "302")}


def constituents(name):
    """the constituents F_1, F_2 in the name of a fusion system on a direct product, and if it is F_1 x F_2"""
    c = re.findall(r"F\(\d\^\d,\d+,\d+\)|[A-Z]_\d+", re.sub(r"\)_[^()]*(\(8\))?$", ")", name))      # without _diag, _4, _2x2, _Q_8, _Dih(8), ...
    assert len(c) == (1 if " wr " in name else 2), name
    return c[0], c[-1], name == "%s x %s" % (c[0], c[-1])


def family(name):
    """W for W_4, and F(5^4,7 for F(5^4,7,11)"""
    return name[:name.rindex(",")] if "," in name else name[0]


def normal(rows):
    """for each row the entries of the columns `simple' and O^{p'}(F): "=" for F itself, the number of the fusion system O^{p'}(F) in the same file, or "-" if O^p(O^{p'}(F)) <> O^{p'}(F), so that it is not in the lists"""
    data = {}
    with open(os.path.join(here, "normal.txt")) as f:
        for l in f:
            if l[0] != "#":
                g, j, out, h0, sub, _, simple, o = l.split()
                data[g, j] = (out, sub, simple, o, h0)
    names = {(r[0] + "/" + r[1], r[4]): r[2] for r in rows if " x " in r[4] or " wr " in r[4]}
    label = {(r[0] + "/" + r[1], r[2]): r[4] for r in rows}
    prime = {}                                      # (p, constituent F_i) -> the constituent O^{p'}(F_i), or "-": from factors.txt, and from the direct products in normal.txt
    with open(os.path.join(here, "factors.txt")) as f:
        for l in f:
            if l[0] != "#":
                group, x, y = l.split()
                prime[group[0], x] = y
    for (g, j), (_, _, _, o, _) in data.items():
        nm, f = label[g, j], small.FACTORS.get(g)
        if f and o != "?":                          # S is one of the factors
            x = name(f, int(j))
            y = x if o == "=" else "-" if o == "-" else name(f, int(o))
            assert prime.setdefault((g[0], x), y) == y, (g, j, x, y)
        if (" x " in nm or " wr " in nm) and o not in "?-":
            a, b, direct = constituents(nm)
            c, d, _ = constituents(label[g, o]) if o != "=" else (a, b, 0)
            for x, y in {(a, c), (b, d)} if family(a) != family(b) else ():
                assert prime.setdefault((g[0], x), y) == y, (g, j, x, y)
    res = []
    for r in rows:
        g, nm = r[0] + "/" + r[1], r[4]
        out, sub, simple, o, h0 = data[g, r[2]]
        assert out == r[6] and (o == "=") == (sub == out) or o == "?", (g, r[2])
        if (r[0], r[1]) in PSL3 and r[2] != "1":
            assert re.match(r"P[SG]L_3\((27|49)\)", r[5]) and h0 == data[g, "1"][0] and data[g, "1"][2:4] == ("yes", "=") and o in "?1", (g, r[2])
            simple, o = "no", "1"
        if (r[0], r[1]) in UNNAMED:
            assert simple != "yes", (g, r[2])
            simple = "no"
        if " x " in nm or " wr " in nm:             # built from the factors
            a, b, direct = constituents(nm)
            assert simple != "yes" and (direct or o != "="), (g, r[2])
            simple = "no"
            x, y = prime.get((g[0], a)), prime.get((g[0], b))
            if x and y:
                want = "=" if direct and (x, y) == (a, b) else "-" if "-" in (x, y) else names.get((g, "%s x %s" % (x, y))) or names[g, "%s x %s" % (y, x)]
                assert o in ("?", want), (g, r[2], nm, o, want)
                o = want
        assert simple in ("yes", "no") and o != "?" and (simple == "no" or o == "="), (g, r[2], simple, o)
        res.append((simple == "yes" and "simple" or "", o))
    column = {(r[0] + "/" + r[1], r[2]): x[1] for r, x in zip(rows, res)}
    for (g, j), o in column.items():                # O^{p'}(F) = F_o has no subsystem of index prime to p, and |Out_{F_o}(S)| is the computed order of Out_{O^{p'}(F)}(S)
        if o not in "=-":
            assert column[g, o] == "=" and data[g, j][1] in ("?", data[g, o][0]), (g, j, o)
    return res


def essential_types(desc):
    """for each F-class of essential subgroups: the type of E, and the number of S-classes"""
    return [(re.split(r" [(\[#]", x)[0], int(re.search(r"\[(\d+) S-class", x).group(1))) for x in desc.split("essentials: ")[1].split("; ")]


HEAD = ["folder", "group", "number", "status", "simple", "name", "finite groups", "O^{p'}(F)", "|Out_F(S)|", "classes of essential subgroups", "essential subgroups (number of S-classes)"]

if __name__ == "__main__":
    rows, notes = index()
    with open(os.path.join(root, "results", "index.tsv"), "w") as f:
        f.write("".join("\t".join(r) + "\n" for r in [HEAD] + rows))
    if "test" in sys.argv:
        print("\n".join(notes))
    real = sum(r[3] == "realizable" for r in rows)
    print("index.tsv: %d fusion systems, %d realizable, %d exotic; %d of the exotic ones are simple"
          % (len(rows), real, len(rows) - real, sum(r[3:5] == ["exotic", "simple"] for r in rows)))
