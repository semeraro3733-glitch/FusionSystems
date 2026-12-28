#!/usr/bin/env python3
"""Writes the README.md and systems.md of the directories results/<order>.

    python3 results/build/make_readmes.py

The tables are taken from the theorems of the introduction of ../../writing/addendum/addendum.tex, the descriptions of the
fusion systems from the files ../<order>/<group>.g.  The program stops if the numbers do not agree.
"""
import os
import re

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
                 (r"\mathcal ", ""), (r"{:}", ":")):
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
    "7_6": dict(p=7, title="Groups of order 7^6 = 117649", groups="860", thm="1.4", label="Thmp^6", comp="order76",
                note="The number in the file name is the number of the group in the SmallGroups library."),
}
# tables in the paper whose rows are not all systems, or in which the numbers are different
SPECIAL = {
    ("3_9", "4034084638"): "The six fusion systems of the table in the paper which are not built from the two factors are the systems 54, 56, 57, 58, 71 and 72 of the file.",
}


def write(order, name, text):
    with open(os.path.join(res, order, name), "w") as f:
        f.write(text)


def systems_md(order, title, files):
    out = [GENERATED, "# %s: the fusion systems\n" % title,
           "One line for each fusion system F: the order and structure of Out_F(S), then for each F-class of essential subgroups E (up to F-conjugacy) the type of E, the number of S-classes in it, the index N:E of E in",
           "N_S(E), and Out_F(E).  `cl`, `exp`, `rank` and `#` are the class, exponent, rank and number of E in the SmallGroups library.  The numbers are those in the files; `../load.g` constructs the systems in GAP.\n"]
    for f in files:
        name, ds = descriptions(order, f)
        out += ["## [%s](%s.g)" % (name, f), "", "```"] + ["%3d: %s" % (j, d) for j, d in enumerate(ds, 1)] + ["```", ""]
    write(order, "systems.md", "\n".join(out))


def main_orders():
    for order, T in TEXT.items():
        rows = thm_rows(T["label"])
        files, lines = [], []
        lab39 = {}
        if order == "3_9":
            g39 = re.findall(r'^\[ "([^"]*)", "([^"]*)", "([^"]*)",', open(os.path.join(here, "groups39.g")).read(), re.M)
            lab39 = {a: (b, c) for a, b, c in g39}
        nsys = nex = 0
        for c in rows:
            sec = SECTION[re.search(r"\\ref\{([^}]*)\}", c[5]).group(1)]
            if c[0] != "$-$":
                fs, k, e = [c[0].strip("$")], num(c[3]), num(c[4])
            elif "S(a,1,c)" in c[6]:
                fs = sorted(f for f in lab39 if f.startswith("S_"))
                two = [f for f in fs if re.fullmatch(r"S_(1|w2)_1_(0|1|w4)", f)]
                fs = two if "times 2" in c[3] else [f for f in fs if f not in two]
                k = e = 2 if "times 2" in c[3] else 1
            else:
                fs, k, e = [{"PSL_3(27)": "UT3_27", "PSL_3(3) x PSL_3(9)": "UT3_3_x_UT3_9", "PSL_3(3)^3": "UT3_3_x_UT3_3_x_UT3_3"}[plain(c[6])]], num(c[3]), num(c[4])
            for f in fs:
                if not os.path.exists(os.path.join(res, order, f + ".g")):
                    print("missing: %s/%s.g" % (order, f))
                    continue
                name, ds = descriptions(order, f)
                assert len(ds) == k, (order, f, len(ds), k)
                typ = "" if c[6] == "$-$" else plain(c[6]) if "S(a,1,c)" not in c[6] else ""
                typ = {"S_w2_1_w4": "C_T(Z_2(T)), T Sylow in Th"}.get(f, typ)
                group = f if f.isdigit() else name.split(",")[0] if not name.startswith("S(") else name
                files.append(f)
                nsys, nex = nsys + k, nex + e
                lines.append("| [%s](%s.g) | %s | %d | %d | %s |%s" % (group.replace("_+", "_+"), f, typ, k, e, sec, " `%s` |" % lab39[f][1] if order == "3_9" else ""))
        head = "| group | Sylow subgroup of, or name | fusion systems | exotic | section |" + (" computation |" if order == "3_9" else "")
        out = [GENERATED, "# %s\n" % T["title"],
               "%d of the %s groups S of this order have saturated fusion systems F with O_%d(F) = 1 and O^%d(F) = F.  There are **%d** such fusion systems up to isomorphism; **%d** are fusion systems of finite groups and"
               % (len(files), T["groups"], T["p"], T["p"], nsys, nsys - nex),
               "**%d** are exotic.  This is Theorem %s of the [paper](../../writing/addendum/addendum.pdf); the column `section` gives the section in which the fusion systems on the group are described.\n" % (nex, T["thm"]),
               T["note"], "", head, "|---|---|--:|--:|---|" + ("---|" if order == "3_9" else "")] + lines + ["| **%d groups** | | **%d** | **%d** | |%s" % (len(files), nsys, nex, " |" if order == "3_9" else ""), "",
               "* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).",
               "* [`systems.md`](systems.md): a description of every fusion system in one line."]
        sp = [v for (o, g), v in SPECIAL.items() if o == order and g in files]
        out += ["* If the paper has a table for a group, the number of a fusion system in the file is the number in this table.  On the direct products the fusion systems are described in the paper by their constituents",
                "  (Section 2.2), and the numbers in the files are those of the computation." + (" " + " ".join(sp) if sp else ""),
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
           "This is not a classification for all groups of this order.  The 54 groups `T(b1,b2,c)`, with b1, b2, c in GF(9), are the groups T(Y;b,e,c) of the first infinite family in Section 7 of the",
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


def in_progress(order, title, info, head, notes, comp, note_name):
    """the orders whose classification is not yet in the paper; info: (file, type, number of fusion systems, number of exotic ones)"""
    lines, n, ex = [], 0, 0
    for f, what, k, e in info:
        name, ds = descriptions(order, f)
        assert len(ds) == k, (order, f, len(ds), k)
        n, ex = n + k, ex + e
        lines.append("| [%s](%s.g) | %s | %d | %d |" % (f, f, what, k, e))
    out = [GENERATED, "# %s\n" % title] + head + ["", "| file | group S | fusion systems | exotic |", "|---|---|--:|--:|"] + lines + ["| **%d groups** | | **%d** | **%d** |" % (len(info), n, ex), "",
           "* `<file>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).",
           "* [`systems.md`](systems.md): a description of every fusion system in one line."] + notes + [
           "* The computation: [`computations/%s`](../../computations/%s/README.md); the theorems, tables and proofs are in the note [`%s.pdf`](../../writing/in_progress/%s.pdf).\n" % (comp, comp, note_name, note_name)]
    write(order, "README.md", "\n".join(out))
    systems_md(order, title, [x[0] for x in info])
    print("%s: %d groups, %d fusion systems, %d exotic" % (order, len(info), n, ex))


PRODUCTS = ["* On the direct products every description begins with the name of the fusion system: the constituents `L_i`, `E_i` and `F(p^n,k,j)`, and `F_1 x F_2`, `(F_1 x F_2)_diag`, `(F_1 x F_2)_diag3`, `F_1 wr 2`, ...  These names are",
            "  explained in [`../README.md`](../README.md)."]


def order58():
    info = [("S_0", "Sylow 5-subgroup of PSp_4(25); all systems were known (Grazian, Parker, Semeraro and van Beek)", 33, 28),
            ("S_1", "the centralizer of Z_2(P) in a Sylow 5-subgroup P of the Monster; the nine systems of van Beek", 9, 9),
            ("S_w", "the second twisted group of the family S_b(q) of the paper", 4, 4),
            ("7.1287.10020", "the group B(5,8;0,0,0,0) of maximal class, a Sylow 5-subgroup of PSL_5(q) where 25 divides q - 1 exactly", 30, 27),
            ("7.1287.10120", "the group B(5,8;0,1,0,0) of maximal class; all essential subgroups are pearls", 7, 7),
            ("C5wrC5_x_C5_x_C5", "(C_5 wr C_5) x C_5 x C_5, a Sylow 5-subgroup of Alt(35)", 13, 1),
            ("125_3_x_3125_30", "5^{1+2}_+ x SmallGroup(5^5,30)", 186, 175),
            ("625_7_x_625_7", "SmallGroup(5^4,7) x SmallGroup(5^4,7)", 748, 703)]
    head = ["The classification of the saturated fusion systems F with O_5(F) = 1 and O^5(F) = F on the groups of this order is complete.  8 of the groups have such fusion systems."]
    notes = ["* In the files `7.1287.10020`, `7.1287.10120` and `C5wrC5_x_C5_x_C5` the numbers of the fusion systems are those of the tables in the note.  `V_i` and `E_i` are the subgroups of the note, and A is the abelian subgroup",
             "  of index 5."] + PRODUCTS
    in_progress("5_8", "Groups of order 5^8 = 390625", info, head, notes, "order58", "order_5_8")


def order77():
    info = [("2393", "SmallGroup(7^7,2393), of maximal class, a Sylow 7-subgroup of PGL_7(q) where 7 divides q - 1 exactly", 89, 86), ("111015", "SmallGroup(7^7,111015) = 7^{1+2}_+ x SmallGroup(7^4,7)", 130, 105)]
    head = ["The classification of the saturated fusion systems F with O_7(F) = 1 and O^7(F) = F on the 113 147 groups of this order is finished except for the repetition with the final programs.  2 of the groups have such",
            "fusion systems."]
    real = [j for j, d in enumerate(descriptions("7_7", "2393")[1], 1) if d.startswith("A7 on W_1/W_5, ") and "{V_0}" in d]
    assert len(real) == 3
    notes = ["* In the file `2393` the fusion systems are in the order of the table in the note: the rows are the groups L = O^{7'}(Aut_F(A)) with the module A, where A is the abelian subgroup of index 7, then the columns, which are the groups",
             "  Out_F(S), then the sets of the essential classes V_i and E_i.  The three realizable ones, on the module W_1/W_5 of Alt(7) with only V_0 and A essential, have the numbers %d, %d and %d." % tuple(real)] + PRODUCTS
    in_progress("7_7", "Groups of order 7^7 = 823543 (preliminary)", info, head, notes, "order77", "order_7_7")


if __name__ == "__main__":
    main_orders()
    order310()
    order58()
    order77()
