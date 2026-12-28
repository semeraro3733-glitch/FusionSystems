#!/usr/bin/env python3
"""Writes the README.md and systems.md of the directories results/<order>.

    python3 results/build/make_readmes.py

The tables are taken from the theorems of the introduction of ../../writing/addendum/addendum.tex, the descriptions of the
fusion systems from the files ../<order>/<group>.g, and the marks `realizable' and `exotic' from ../index.tsv (run index.py
first).  The program stops if the numbers do not agree.
"""
import functools
import os
import re
import sys

sys.dont_write_bytecode = True
import index as results_index

here = os.path.dirname(os.path.abspath(__file__))
root = os.path.join(here, "..", "..")
res = os.path.join(root, "results")
tex = open(os.path.join(root, "writing", "addendum", "addendum.tex")).read()


def section_numbers():
    """label -> number of the section or subsection it stands in"""
    out, sec, sub, app = {}, 0, 0, tex[tex.index(r"\begin{document}"):]
    for l in app.split("\n"):
        if l.startswith(r"\section{"):
            sec, sub = sec + 1, 0
        elif l.startswith(r"\subsection{"):
            sub += 1
        for x in re.findall(r"\\label\{([^}]*)\}", l):
            out.setdefault(x, "%d.%d" % (sec, sub) if sub else "%d" % sec)
    return out


SECTION = section_numbers()


def plain(t):
    """TeX to plain text, enough for the column `type'"""
    t = re.sub(r"\\blue\{(.*)\}", r"\1", t)
    for a, b in ((r"\mathrm{UT}", "UT"), (r"\mathrm{", "{"), (r"\mathbb F", "F"), (r"\operatorname", ""), (r"\Gee", "G"), (r"\times_{C_3}", " x_{C_3} "), (r"\times", " x "), (r"\wr", " wr "),
                 (r"\pm", "+-"), (r"\mp", "-+"), (r"\in", " in "), (r"\{", "{"), (r"\}", "}"), (r"\omega", "w"), (r"\nu", "v"), (r"\hat ", "^"), (r"\,", ""), ("~", " "), ("$", ""),
                 (r"\mathcal ", ""), (r"{:}", ":"), (r"\sg", "SmallGroup")):
        t = t.replace(a, b)
    t = t.replace("\\", "").replace("{'}", "'")
    t = re.sub(r"\{(\w)\}", r"\1", t)
    t = re.sub(r"\s+", " ", t).strip()
    t = re.sub(r"\^([WXY])\b", r"\1^", t)
    return t.replace(" ,", ",")


def thm_rows(label):
    b = tex[tex.index(r"\begin{Thm}\label{%s}" % label):]
    b = b[:b.index(r"\end{Thm}")]
    out = []
    for l in b.split("\n"):
        if l.startswith("$") and l.count("&") == 7:
            c = [x.strip() for x in re.sub(r"\s*\\\\\s*(\\hline)?\s*$", "", l).split("&")]
            out.append(c)
    return out


def descriptions(order, name):
    t = open(os.path.join(res, order, name + ".g")).read()
    return re.search(r'^name := "([^"]*)"', t, re.M).group(1), re.findall(r'\bdesc := "([^"]*)"', t)


def num(x):
    return int(re.sub(r"\D", "", x))


GENERATED = "<!-- written by results/build/make_readmes.py; do not edit by hand -->\n"
TEXT = {
    "3_8": dict(p=3, title="Groups of order 3^8 = 6561", groups="1 396 077", thm="1.1", label="Thmp^8", comp="order38",
                note="The number in the file name is the number of the group in the SmallGroups library."),
    "3_9": dict(p=3, title="Groups of order 3^9 = 19683", groups="5 937 876 645", thm="1.2", label="Thmp^9", comp="order39",
                note="The number in the file name is the number of the group in D. Burrell's library GRPS39.  This library does not contain the descendants of some parents;\n"
                     "the 24 groups without a number are the groups `S(a,1,c)` of Section 4.18 of the paper (in the file names and in the table `w` is a generator of the multiplicative group of GF(9) with\n"
                     "w^2 = w + 1, so w4 = -1) and three groups of nilpotency class two.  The last column is the name of the group in the programs and logs of the computation."),
    "5_7": dict(p=5, title="Groups of order 5^7 = 78125", groups="34 297", thm="1.3", label="Thmp^7", comp="order57",
                note="The number in the file name is the number of the group in the SmallGroups library."),
    "5_8": dict(p=5, title="Groups of order 5^8 = 390625", groups=None, thm="1.4", label="Thmp^8for5", comp="order58",
                note="The groups of order 5^8 are not in a library, and their number is not known.  `S_0`, `S_1` and `S_w` are the groups S_b(25) with b = 0, 1 and w, where w generates the multiplicative group\n"
                     "of GF(25).  `7.1287.10020` and `7.1287.10120` are the ids of two descendants of SmallGroup(5^7,1287) in the lists of the computation."),
    "7_6": dict(p=7, title="Groups of order 7^6 = 117649", groups="860", thm="1.5", label="Thmp^6", comp="order76",
                note="The number in the file name is the number of the group in the SmallGroups library."),
    "7_7": dict(p=7, title="Groups of order 7^7 = 823543", groups="113 147", thm="1.6", label="Thmp^7for7", comp="order77",
                note="The number in the file name is the number of the group in the SmallGroups library."),
}
# the files for the groups of order 5^8, by their names in the theorem
FILES58 = {"S_0(25)": "S_0", "S_1(25)": "S_1", "S_w(25)": "S_w", "B(5,8;0,0,0,0)": "7.1287.10020", "B(5,8;0,1,0,0)": "7.1287.10120", "(5 wr 5) x 5^2": "C5wrC5_x_C5_x_C5",
           "5^{1+2}_+ x SmallGroup(5^5,30)": "125_3_x_3125_30", "SmallGroup(5^4,7)^2": "625_7_x_625_7"}
# tables in the paper whose rows are not all systems, or in which the numbers are different
PRODUCTS = ("Their descriptions in `systems.md`\n  begin with the name of the fusion system, for example `F_1 x F_2`, `(F_1 x F_2)_diag` or `F_1 wr 2`; these names are explained in [`../README.md`](../README.md).")
EXTRA = "* Six fusion systems on the group `%s` are not built from the two factors.  The rows 1 to 6 of their table in the paper are the systems %s of the file."
SPECIAL = {
    ("5_8", "625_7_x_625_7"): PRODUCTS,
    ("7_7", "111015"): PRODUCTS,
    ("7_7", "2393"): "* In the file `2393` the fusion systems are in the order of Table 40 of the paper: the rows are the groups L = O^{7'}(Aut_F(A)) with the module A, where A is the abelian subgroup of index 7,\n"
                     "  then the columns, which are the groups Out_F(S), then the sets of the essential classes V_i and E_i.  The three realizable ones, on the module W_1/W_5 of Alt(7) with only V_0 and A essential,\n"
                     "  have the numbers @REAL2393@.",
    ("3_8", "528387"): EXTRA,
    ("3_9", "4034084638"): EXTRA,
}


def write(order, name, text):
    with open(os.path.join(res, order, name), "w") as f:
        f.write(text)


@functools.lru_cache
def marks():
    """(folder, group) -> list of (status, name, finite groups) for the fusion systems, from ../index.tsv (written by index.py)"""
    out = {}
    for l in open(os.path.join(res, "index.tsv")).read().split("\n")[1:]:
        if l:
            c = l.split("\t")
            out.setdefault((c[0], c[1]), []).append((c[3], c[4], c[5]))
    return out


def systems_md(order, title, files):
    out = [GENERATED, "# %s: the fusion systems\n" % title,
           "One line for each fusion system F: `realizable` (F is the fusion system of a finite group) or `exotic`; finite groups with this fusion system, or the constituents of F if S is a direct product, as far as they are",
           "listed in the paper (the names are explained in [`../README.md`](../README.md)); the order and structure of Out_F(S); then for each F-class of essential subgroups E the type of E, the number of S-classes in the class,",
           "the index N:E of E in N_S(E), and Out_F(E).  `cl`, `exp`, `rank` and `#` are the class, exponent, rank and number of E in the SmallGroups library.  The numbers are those in the files; `../load.g` constructs the",
           "systems in GAP.\n"]
    for f in files:
        name, ds = descriptions(order, f)
        m = marks()[order, f]
        assert len(m) == len(ds), (order, f)
        out += ["## [%s](%s.g)" % (name, f), "", "```"]
        for j, d in enumerate(ds, 1):
            status, nm, groups = m[j - 1]
            label = groups if not nm or d.startswith(nm) else nm
            d = re.sub(r"Out_F\(E\) = (?:order )?(\d+) of order \1\b", r"|Out_F(E)| = \1", d)
            out.append("%3d: %-10s  %s%s" % (j, status, label and label + ":  ", d))
        out += ["```", ""]
    write(order, "systems.md", "\n".join(out))


def labels39():
    """the groups of order 3^9: name of the file -> number of the group in the library, label in the computation"""
    return {a: (b, c) for a, b, c in re.findall(r'^\[ "([^"]*)", "([^"]*)", "([^"]*)",', open(os.path.join(here, "groups39.g")).read(), re.M)}


def theorem_groups(order, full=False):
    """for each group in the theorem of the introduction: name of the file, numbers of fusion systems and of exotic ones (and the row of the theorem)"""
    out, lab39 = [], labels39()
    for c in thm_rows(TEXT[order]["label"]):
        if order == "5_8":
            fs, k, e = [FILES58[plain(c[0])]], num(c[3]), num(c[4])
        elif c[0] != "$-$":
            fs, k, e = [c[0].strip("$")], num(c[3]), num(c[4])
        elif "S(a,1,c)" in c[6]:
            fs = sorted(f for f in lab39 if f.startswith("S_"))
            two = [f for f in fs if re.fullmatch(r"S_(1|w2)_1_(0|1|w4)", f)]
            fs = two if "times 2" in c[3] else [f for f in fs if f not in two]
            k = e = 2 if "times 2" in c[3] else 1
        else:
            fs, k, e = [{"PSL_3(27)": "UT3_27", "PSL_3(3) x PSL_3(9)": "UT3_3_x_UT3_9", "PSL_3(3)^3": "UT3_3_x_UT3_3_x_UT3_3"}[plain(c[6])]], num(c[3]), num(c[4])
        out += [(f, k, e, c) if full else (f, k, e) for f in fs]
    return out


def main_orders():
    lab39 = labels39()
    for order, T in TEXT.items():
        files, lines = [], []
        nsys = nex = 0
        for f, k, e, c in theorem_groups(order, True):
            sec = SECTION[re.search(r"\\ref\{([^}]*)\}", c[5]).group(1)]
            if not os.path.exists(os.path.join(res, order, f + ".g")):
                print("missing: %s/%s.g" % (order, f))
                continue
            name, ds = descriptions(order, f)
            assert len(ds) == k, (order, f, len(ds), k)
            typ = "" if c[6] == "$-$" else plain(c[6]) if "S(a,1,c)" not in c[6] else ""
            typ = {"S_w2_1_w4": "C_T(Z_2(T)), T Sylow in Th"}.get(f, typ)
            group = plain(c[0]) if order == "5_8" else f if f.isdigit() else name.split(",")[0] if not name.startswith("S(") else name
            files.append(f)
            nsys, nex = nsys + k, nex + e
            lines.append("| [%s](%s.g) | %s | %d | %d | %s |%s" % (group, f, typ, k, e, sec, " `%s` |" % lab39[f][1] if order == "3_9" else ""))
        head = "| group | Sylow subgroup of, or name | fusion systems | exotic | section |" + (" computation |" if order == "3_9" else "")
        out = [GENERATED, "# %s\n" % T["title"],
               "%s of this order have saturated fusion systems F with O_%d(F) = 1 and O^%d(F) = F.  There are **%d** such fusion systems up to isomorphism; **%d** are fusion systems of finite groups and"
               % ("%d of the %s groups S" % (len(files), T["groups"]) if T["groups"] else "%d groups S" % len(files), T["p"], T["p"], nsys, nsys - nex),
               "**%d** are exotic.  This is Theorem %s of the [paper](../../writing/addendum/addendum.pdf); the column `section` gives the section in which the fusion systems on the group are described.\n" % (nex, T["thm"]),
               T["note"], "", head, "|---|---|--:|--:|---|" + ("---|" if order == "3_9" else "")] + lines + ["| **%d groups** | | **%d** | **%d** | |%s" % (len(files), nsys, nex, " |" if order == "3_9" else ""), "",
               "* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).",
               "* [`systems.md`](systems.md): a description of every fusion system in one line."]
        sp = [v % (g, ", ".join(str(j) for j, _ in results_index.extra((o, g)))) if v == EXTRA else v for (o, g), v in SPECIAL.items() if o == order and g in files]
        if order == "7_7":
            real = [j for j, d in enumerate(descriptions(order, "2393")[1], 1) if d.startswith("A7 on W_1/W_5, ") and "{V_0}" in d]
            assert len(real) == 3
            sp = [x.replace("@REAL2393@", "%d, %d and %d" % tuple(real)) for x in sp]
        out += ["* If the paper has a table for a group, the number of a fusion system in the file is the number in this table.  On the direct products the fusion systems are described in the paper by their constituents",
                "  (Section 2.2), and the numbers in the files are those of the computation." + "".join(("\n" if x[0] == "*" else " ") + x for x in sorted(sp, key=lambda x: x[0] == "*")),
                "* The computation: [`computations/%s`](../../computations/%s/README.md).\n" % (T["comp"], T["comp"])]
        write(order, "README.md", "\n".join(out))
        systems_md(order, T["title"], files)
        print("%s: %d groups, %d fusion systems, %d exotic" % (order, len(files), nsys, nex))


def order310():
    d = os.path.join(res, "3_10")
    files = sorted((f[:-2] for f in os.listdir(d) if f.endswith(".g")), key=lambda f: [(-1 if x == "0" else int(x[1:])) for x in f.split("_")[1:]])
    lines, n = [], 0
    for f in files:
        name, ds = descriptions("3_10", f)
        n += len(ds)
        lines.append("| [%s](%s.g) | %d | %s |" % (name, f, len(ds), ", ".join(re.search(r"= (\d+)", x).group(1) for x in ds)))
    out = [GENERATED, "# A family of groups of order 3^10 = 59049\n",
           "This is not a classification for all groups of this order.  The 54 groups `T(b1,b2,c)`, with b1, b2, c in GF(9), are the groups T(Y;b,e,c) of the first infinite family in Section 9 of the",
           "[paper](../../writing/addendum/addendum.pdf) for q = 9 and Y = GF(9), with b = b1 and e = -b2; w is a generator of the multiplicative group of GF(9) with w^2 = w + 1.  %d of the 54 groups have saturated fusion" % len(files),
           "systems F with O_3(F) = 1 and O^3(F) = F.  There are **%d** of them up to isomorphism, and all are exotic (Theorem C of the paper).  In each of them the essential subgroups form one class, E is elementary" % n,
           "abelian of order 3^6, and O^{3'}(Aut_F(E)) = SL_2(9) acts on E as on the sum of a natural module and a trivial module.\n",
           "| group | fusion systems | orders of Out_F(S) |", "|---|--:|---|"] + lines + ["| **%d groups** | **%d** | |" % (len(files), n), "",
           "* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).",
           "* [`systems.md`](systems.md): a description of every fusion system in one line.",
           "* The computation: `computations/families/order3_10`, described in [`computations/families/README.md`](../../computations/families/README.md).\n"]
    write("3_10", "README.md", "\n".join(out))
    systems_md("3_10", "A family of groups of order 3^10", files)
    print("3_10: %d groups, %d fusion systems" % (len(files), n))


if __name__ == "__main__":
    main_orders()
    order310()
