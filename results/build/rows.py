#!/usr/bin/env python3
"""Which row of a table in the paper is which stored fusion system?

    python3 results/build/rows.py          prints one line for each group with a table

For every group with its own table in ../../writing/addendum/addendum.tex the row j is compared with the system number j
in ../<order>/<group>.g: the order of Out_F(S), and for every F-class of essential subgroups the number of S-classes in it
and the order of Out_F(E).  If the numbers do not agree, the permutation is determined from these invariants.
make_readmes.py uses the function correspondence().
"""
import math
import os
import re

here = os.path.dirname(os.path.abspath(__file__))
root = os.path.join(here, "..", "..")
tex = open(os.path.join(root, "writing", "addendum", "addendum.tex")).read()

# (order, group) -> labels of the tables; the number of columns before the first automizer is found from the head of the table
TABLES = {("3_8", g): [l] for g, l in (("2221", "3^8.2221t"), ("2223", "3^8.2223t"), ("2224", "3^8.2224t"), ("2225", "3^8.2225t"), ("2226", "3^8.2226t"),
                                       ("704128", "704128.t"), ("704148", "704148.t"), ("704154", "704154.t"))}
TABLES.update({("3_9", g): [g + ".t"] for g in ("17595", "89091561", "91796221", "91817415", "91871892", "4034177555")})
TABLES.update({("3_9", "4034177366"): ["4034177366.t"], ("3_9", "4034177467"): ["4034177366.t"], ("3_9", "UT3_27"): ["UT27.t"]})
TABLES.update({("5_7", "1287"): ["5^7.1287t"], ("5_7", "23224"): ["5^7.23224t"]})
TABLES.update({("7_6", g): ["7^6.%st" % g] for g in ("302", "773", "780", "807")})
TABLES["7_6", "794"] = ["7^6.794t1", "7^6.794t2"]


def linear(name, q):
    """orders of the linear groups that occur as automizers"""
    gl2 = (q * q - 1) * (q * q - q)
    return {"SL_2": gl2 // (q - 1), "GL_2": gl2, "PGL_2": gl2 // (q - 1), "PSL_2": gl2 // (q - 1) // math.gcd(2, q - 1),
            "Gamma L_2": gl2 * {9: 2, 25: 2, 49: 2}.get(q, 1), "SL_3": (q ** 3 - 1) * (q ** 3 - q) * q * q,
            "GL_3": (q ** 3 - 1) * (q ** 3 - q) * (q ** 3 - q * q)}[name]


def order(cell):
    """the order of the group given by the TeX text cell, or None if the text is not understood"""
    t = cell.strip("$ ").replace("{", "").replace("}", "").replace("\\mathrm ", "").replace("\\mathrm", "").replace("\\,", "").replace("\\cdot", ".").replace("\\", "")
    t = t.replace("times", "*").replace(":", "*").replace(" ", "")
    t = re.sub(r"S?Dih\((\d+)\)", r"\1", t)
    t = re.sub(r"Q_(\d+)", r"\1", t)
    t = re.sub(r"Sym\((\d+)\)", lambda m: str(math.factorial(int(m.group(1)))), t)
    t = re.sub(r"Alt\((\d+)\)", lambda m: str(math.factorial(int(m.group(1))) // 2), t)
    t = re.sub(r"(P?[SG]L_[23])\((\d+)\)", lambda m: str(linear(m.group(1), int(m.group(2)))), t)
    t = t.replace(".", "*")
    if not re.fullmatch(r"[\d*^()]+", t):
        return None
    try:
        return eval(t.replace("^", "**"), {"__builtins__": {}})
    except SyntaxError:
        return None


def table_rows(label):
    i = tex.index(r"\label{%s}" % label)
    i = tex.index(r"\begin{tabular}", i)
    ls = [l for l in tex[i:tex.index(r"\end{tabular}", i)].split("\n")[1:] if "&" in l]
    ls = [[c.strip() for c in re.sub(r"\s*\\\\\s*(\\hline)?\s*$", "", l).split("&")] for l in ls]
    head = [l for l in ls if any("Example(s)" in c for c in l)][0]
    return head, [l for l in ls if re.fullmatch(r"\$ ?\d+\$", l[0])]


def signature_of_row(head, row):
    s = head.index("$\\Out_\\F(S)$")
    first = min(k for k, c in enumerate(head) if c.startswith("$\\Out_\\F("))
    classes, names = {}, {}
    for k in range(first, s):
        c = row[k]
        name = re.fullmatch(r"\$\\Out_\\F\((.*)\)\$", head[k]).group(1)
        m = re.fullmatch(r"\$(.*?)\s*\\sim_\\F\s*(.*?)\$", c)
        if m:
            key = [n for n in (m.group(1), m.group(2)) if n in classes][0]
            classes[key][0] += 1
        elif c not in ("$-$", ""):
            classes[name] = [1, order(c)]
    return order(row[s]), sorted((n, o) for n, o in classes.values() if o is not None), len(classes)


def signature_of_system(desc):
    out = int(re.search(r"\|Out_F\(S\)\| = (\d+)", desc).group(1))
    cl = [(int(n), int(o)) for n, o in re.findall(r"\[(\d+) S-class\(es\).*?of order (\d+)\]", desc)]
    return out, sorted(cl), len(cl)


def systems(order_, group):
    t = open(os.path.join(here, "..", order_, group + ".g")).read()
    return re.findall(r'\bdesc := "([^"]*)"', t)


def compatible(a, b):
    """row signature a, system signature b; the orders that are not understood are left out in a"""
    rest = list(b[1])
    for x in a[1]:
        if x not in rest:
            return False
        rest.remove(x)
    return a[0] in (None, b[0]) and a[2] == b[2]


def correspondence(order_, group):
    """{ row j : list of the systems with the same invariants }, and True if the row j can be the system j for all j"""
    sys_ = [signature_of_system(d) for d in systems(order_, group)]
    res = {}
    for lab in TABLES[order_, group]:
        head, rows = table_rows(lab)
        for r in rows:
            j = int(r[0].strip("$ "))
            res[j] = [k for k, b in enumerate(sys_, 1) if compatible(signature_of_row(head, r), b)]
    return res, sorted(res) == list(range(1, len(sys_) + 1)) and all(j in res[j] for j in res)


if __name__ == "__main__":
    for key in sorted(TABLES):
        if not os.path.exists(os.path.join(here, "..", key[0], key[1] + ".g")):
            print("%s/%s: no file" % key)
            continue
        c, same = correspondence(*key)
        many = sum(1 for v in c.values() if len(v) > 1)
        print("%s/%s: %d rows, %s, %d rows with more than one system with these invariants" % (key + (len(c), "row j = system j" if same else "different order: " + str(c), many)))
