#!/usr/bin/env python3
"""The tables of the groups of order 7^6 in addendum_v2 (the addendum to
Parker--Semeraro, "Algorithms for fusion systems with applications to
p-groups of small order"): order38/addendum_v2/tables76/*.tex, typeset as the
tables of the groups of order 3^8 there (order38/scripts/addendum_v2_tables.py):

    \\begin{table}[H]
    \\caption{...}
    \\label{...}
    \\renewcommand{\\arraystretch}{1.4}
    \\begin{tabular}{|c|...|c|}
    \\hline
    $\\F$ & ... & $\\Out_\\F(S)$ & Example(s) \\\\ \\hline
    ...
    \\end{tabular}
    \\end{table}

(wide tables in a smaller font, on landscape pages if necessary, and large
ones as floats, so that no table breaks across pages and no page is
stretched in front of a table: the class uses \\flushbottom).  The S-classes
of an F-class after the first are recorded as "P\\sim_\\F Q", and an exotic
system has "$-$" in the Example(s) column.  (Until 20 December 2026 a "$?$"
marked the systems whose realizability had not been determined; none remain,
see below.)

Sources:
  * data/stage2.txt          the systems: Out_F(S) and the automizers of the
                             essential subgroups (GAP's structure descriptions),
  * data/addendum_data.txt   the S-classes of the essential subgroups with
                             respect to fixed names, and for SmallGroup(7^6,262)
                             the constructions from the factors
                             (scripts/addendum_data.g; it also contains the
                             names of the groups realizing the systems on
                             SmallGroup(7^6,773) and 780),
  * validation/7_3/data/stage2.txt   the 13 systems on 7^{1+2}_+,
  * validation/7_6/identify_302.txt  the groups realizing the systems on
                             SmallGroup(7^6,302),
  * logs/check_tables.txt, data/gl4_7x7_table.g   the look-up tables.
The realizing groups of the systems on 7^{1+2}_+ are those of Ruiz and Viruel
(Math. Z. 248 (2004)), matched with the 13 systems by
|Out_F(S)| and the numbers and automizers of the classes of essential
subgroups, which are pairwise different.  A system on SmallGroup(7^6,262)
built from constituents E_a, E_b is realizable if and only if both
constituents are (the proposition on direct products of the addendum): the
products by the direct products of the groups, the diagonal systems and the
systems of wreath type by the corresponding subgroups of G_a x G_b and of
G_a wr 2 containing G_a' x G_b', where G' < G realizes the normal subsystem
of index k used in the construction (PSL_3(7) < PSL_3(7).2, He < He:2,
O'N < O'N:2, Fi_24' < Fi_24, PGL_3(7) < PGL_3(7).2, PSL_3(7) < PGL_3(7),
PSL_3(7) < PGL_3(7).2); this gives 95 realizable and 47 exotic systems.  On
SmallGroup(7^6,794) exactly the systems nos. 2, 29, 50 and 69 are realizable,
by PSL_7(8).k for k = 1, 2, 3, 6 (order76/README.md, scripts/psl78_sylow.g,
scripts/strongly_closed_794.g).

    gap -q -b -o 1g scripts/addendum_data.g -c 'FS76_AddendumData(); QUIT;'   (in order76)
    python3 -I scripts/addendum_tables.py
"""
import ast, collections, os, re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)                                   # order76
OUT = os.path.join(os.path.dirname(ROOT), "order38", "addendum_v2", "tables76")
F7 = "\\fontsize{7}{8.5}\\selectfont"
F68 = "\\fontsize{6.8}{8.1}\\selectfont"


# ---------------------------------------------------------------- GAP structure descriptions -> TeX
def tokens(s):
    return re.findall(r"\(|\)|=|\.|:| x |[A-Za-z0-9]+(?:\([0-9,]+\))?", s)


def parse(s):
    """StructureDescription -> tree: ('x', [..]) direct product, (':', a, b),
    ('.', a, b), ('atom', name); 'A = B' (two descriptions of one group)
    keeps the shorter one"""
    toks = [t.strip() or t for t in tokens(s)]
    toks = [t if t != " x " else "x" for t in toks]
    pos = [0]

    def peek():
        return toks[pos[0]] if pos[0] < len(toks) else None

    def eat(t=None):
        tok = toks[pos[0]]
        if t is not None and tok != t:
            raise ValueError("expected %s, got %s in %s" % (t, tok, s))
        pos[0] += 1
        return tok

    def alt():
        a = prod()
        while peek() == "=":
            eat("=")
            b = prod()
            a = a if len(str(a)) <= len(str(b)) else b
        return a

    def prod():
        fs = [ext()]
        while peek() == "x":
            eat("x")
            fs.append(ext())
        # a direct product of direct products is one direct product
        flat = []
        for f in fs:
            flat.extend(f[1] if f[0] == "x" else [f])
        return flat[0] if len(flat) == 1 else ("x", flat)

    def ext():
        a = factor()
        while peek() in (":", "."):
            op = eat()
            b = factor()
            a = (op, a, b)
        return a

    def factor():
        if peek() == "(":
            eat("(")
            a = alt()
            eat(")")
            return a
        return ("atom", eat())

    t = alt()
    if pos[0] != len(toks):
        raise ValueError("trailing tokens in %s" % s)
    return t


ATOMS = {"SL(2,7)": "\\SL_2(7)", "GL(2,7)": "\\GL_2(7)", "PSL(3,2)": "\\PSL_2(7)", "L2(7)": "\\PSL_2(7)",
         "PSL(2,49)": "\\PSL_2(49)", "L2(49)": "\\PSL_2(49)", "SL(2,49)": "\\SL_2(49)"}


def atom_tex(a):
    if a in ATOMS:
        return ATOMS[a]
    m = re.fullmatch(r"C(\d+)", a)
    if m:
        return m.group(1)
    m = re.fullmatch(r"(QD|D|Q|S|A)(\d+)", a)
    if m:
        return {"QD": "\\SDih(%s)", "D": "\\Dih(%s)", "Q": "\\mathrm Q_{%s}", "S": "\\Sym(%s)",
                "A": "\\Alt(%s)"}[m.group(1)] % m.group(2)
    raise ValueError("unknown group %s" % a)


def is_digit(a):
    return re.fullmatch(r"\d+", a) is not None


def is_composite(a):
    """an atom which is an extension or a wreath product at top level"""
    depth = 0
    i = 0
    while i < len(a):
        if depth == 0 and (a.startswith("{:}", i) or a.startswith("^{\\;.}", i) or a.startswith("\\wr", i)
                           or a.startswith("\\times", i) or a[i] == "."):
            return True
        if a[i] in "({":
            depth += 1
        elif a[i] in ")}":
            depth -= 1
        i += 1
    return False


def bracket(a):
    return "(%s)" % a if is_composite(a) else a


def product(atoms, compact):
    """a direct product in TeX: cyclic factors first, then the 2-groups
    Dih, SDih, Q, then the others; equal factors as powers; elementary
    abelian 2-groups as 2^k (compact) or 2\\times 2 (as in the tables of [PS])"""
    def key(a):
        if is_digit(a):
            return (0, int(a), "")
        if a.startswith(("\\Dih", "\\SDih", "\\mathrm Q")):
            return (1, 0, a)
        if re.fullmatch(r"\\(Sym|Alt)\(\d+\)", a):
            return (2, 0, a)
        if not re.search(r"\\(SL|GL|PSL|PGL)", a):
            return (3, 0, a)
        return (4, 0, a)
    cnt = collections.OrderedDict()
    for a in sorted(atoms, key=key):
        cnt[a] = cnt.get(a, 0) + 1
    out = []
    for a, c in cnt.items():
        if c == 1:
            out.append(a)
        elif a == "2" and not compact:
            out.extend(["2"] * c)
        elif is_digit(a) or re.fullmatch(r"\\[A-Za-z]+\([0-9]+\)", a):
            out.append("%s^%d" % (a, c))
        else:
            out.append("(%s)^%d" % (a, c))
    if len(out) > 1:
        out = [bracket(a) for a in out]
    return "\\times ".join(out)


def tex(t, compact):
    if t[0] == "atom":
        return atom_tex(t[1])
    if t[0] == "x":
        return product([tex(f, compact) for f in t[1]], compact)
    op, a, b = t
    # L_3(2):2 = PGL_2(7)
    if op == ":" and a == ("atom", "PSL(3,2)") and b == ("atom", "C2"):
        return "\\PGL_2(7)"
    ta, tb = bracket(tex(a, compact)), bracket(tex(b, compact))
    if tb == "2\\times 2":
        tb = "(2\\times 2)"
    return ("%s{:}%s" if op == ":" else "%s^{\\;.}%s") % (ta, tb)


def atoms_of(t, compact):
    """the direct factors of a description, as TeX"""
    if t[0] == "x":
        return [tex(f, compact) for f in t[1]]
    return [tex(t, compact)]


def gtex(desc, compact=False):
    return tex(parse(desc), compact)


def math(s):
    return "$%s$" % s


# ---------------------------------------------------------------- tables
def table(fname, caption, label, heads, rows, wide=False, placement="H", size=None, stretch="1.4", sep=None,
          comment=None):
    """the markup of the tables of the order 3^8 (addendum_v2_tables.py)"""
    spec = "|" + "|".join("c" * len(heads)) + "|"
    font = ""
    if size:
        font = ("\\%s\n" % size) if re.fullmatch(r"[a-z]+", size) else (size + "\n")
    if sep:
        font += "\\setlength{\\tabcolsep}{%s}\n" % sep
    with open(os.path.join(OUT, fname), "w") as f:
        f.write("%% generated by order76/scripts/addendum_tables.py\n")
        if comment:
            f.write("".join("%% %s\n" % c for c in comment))
        if wide:
            f.write("\\begin{landscape}\n\\begin{table}[%s]\n\\caption{%s}\n\\label{%s}\n%s\\renewcommand{\\arraystretch}{%s}\n"
                    "\\begin{tabular}{%s}\n\\hline\n" % ("p" if placement == "H" else placement, caption, label, font,
                                                        stretch, spec))
        else:
            f.write("\\begin{table}[%s]\n\\caption{%s}\n\\label{%s}\n%s\\renewcommand{\\arraystretch}{%s}\n"
                    "\\begin{tabular}{%s}\n\\hline\n" % (placement, caption, label, font, stretch, spec))
        f.write(" & ".join(heads) + " \\\\ \\hline\n")
        for k, r in enumerate(rows):
            end = " \\\\ \\hline\n" if k == len(rows) - 1 else " \\\\\n"
            f.write(" & ".join(r) + end)
        f.write("\\end{tabular}\n\\end{table}\n")
        if wide:
            f.write("\\end{landscape}\n")


def num(j):
    return "$ %d$" % j


# ---------------------------------------------------------------- data
def read_stage2(path):
    """{group: [(|Out_F(S)|, Out_F(S) description, [(type, S-classes, Out_F(E) description, |Out_F(E)|)])]}"""
    res = {}
    text = open(path).read().replace("\\\n", "")
    for line in text.split("\n"):
        if not line.strip() or line.startswith("#"):
            continue
        g, n, t, rest = line.split(";", 3)
        systems = []
        if int(n) > 0:
            for s in rest.split(" | "):
                s = re.sub(r" \{generators also stored for: .*\}$", "", s)
                m = re.match(r"\|Out_F\(S\)\| = (\d+) \((.*?)\); essentials: (.*)$", s)
                ess = []
                for e in m.group(3).split("; "):
                    mm = re.match(r"(.*) \[(\d+) S-class\(es\), N:E=(\d+), Out_F\(E\) = (.*) of order (\d+)\]$", e)
                    ess.append((mm.group(1), int(mm.group(2)), mm.group(4), int(mm.group(5))))
                systems.append((int(m.group(1)), m.group(2), ess))
            assert len(systems) == int(n)
        res[int(g)] = systems
    return res


def read_data():
    res = collections.defaultdict(dict)
    for line in open(os.path.join(ROOT, "data", "addendum_data.txt")):
        if line.startswith("#"):
            continue
        w = line.rstrip("\n").split(";")
        res[w[0]][int(w[1]) if w[1].isdigit() else w[1]] = w[2:]
    return res


def lit(s):
    return ast.literal_eval(s.replace("true", "True").replace("false", "False"))


# ---------------------------------------------------------------- the look-up tables
CLOSURE_NAMES = {"SL(2,7)": "\\SL_2(7)", "PSL(3,2)": "\\PSL_2(7)", "C2 . A7": "2^{\\;.}\\Alt(7)", "A7": "\\Alt(7)"}


def closures():
    text = open(os.path.join(ROOT, "logs", "check_tables.txt")).read().replace("\\\n", "")
    text = re.sub(r"\s+", " ", text)
    rows = []
    for m in re.finditer(r"GL\((\d),7\) type \[ ([\d, ]+) \]: (\d+) closures \[ ([^\]]*) \], as expected", text):
        n, typ, k, names = int(m.group(1)), "(%s)" % m.group(2).replace(" ", ""), int(m.group(3)), m.group(4)
        names = [x.strip().strip('"') for x in names.split('", ')]
        assert len(names) == k
        rows.append((n, typ, ", ".join(math(CLOSURE_NAMES[x]) for x in names)))
    assert "16 closures checked; all checks passed: true" in text
    assert sum(r[2].count("$") // 2 for r in rows) == 16
    # one row for the Jordan types of one n with the same closures (types in
    # lexicographic order, rows in the order of their first type)
    tkey = lambda t: [int(x) for x in t[1:-1].split(",")]
    out = []
    for n in sorted(set(r[0] for r in rows)):
        groups = collections.OrderedDict()
        for r in sorted([r for r in rows if r[0] == n], key=lambda r: tkey(r[1])):
            groups.setdefault(r[2], []).append(r[1])
        for cl, types in groups.items():
            out.append([math(str(n)), ", ".join(math(t) for t in types), cl])
    # the table for T = 7^2 in GL_4(7)
    txt = open(os.path.join(ROOT, "data", "gl4_7x7_table.g")).read()
    counts = []
    for part in txt.split("rec( Ttype")[1:]:
        res = re.search(r'residuum := "([^"]*)"', part).group(1)
        counts.append((res, len(re.findall(r"size := \d+", part))))
    assert [c[0] for c in counts] == ["SL(2,49)", "Omega-(4,7) = L2(49)"], counts
    table("closures.tex",
          "The $t$-closures $K\\ne\\langle t\\rangle$ of $\\GL_n(7)$, $n\\le 5$, up to conjugacy under "
          "$C_{\\GL_n(7)}(t)$, for the Jordan types of $t$",
          "t:closures7", ["$n$", "type of $t$", "closures"], out, stretch="1.3")
    return counts


# ---------------------------------------------------------------- the 13 systems on 7^{1+2}_+ (factors of 262)
# the groups of Ruiz and Viruel, matched by |Out_F(S)| and the classes of
# essential subgroups (numbers and automizers), see the docstring
RV_GROUPS = {1: "\\PSL_3(7)", 2: "\\mathrm{He}", 3: "\\mathrm{O'N}", 4: "\\PSL_3(7).2", 5: "\\mathrm{Fi}_{24}'",
             6: "\\mathrm{He}{:}2", 7: "\\PGL_3(7)", 8: None, 9: "\\mathrm{O'N}{:}2", 10: None,
             11: "\\PGL_3(7).2", 12: "\\mathrm{Fi}_{24}", 13: None}
RV_SIGNATURES = {1: (12, [(1, 672), (1, 672)]), 2: (18, [(3, 336)]), 3: (24, [(2, 672), (2, 672)]),
                 4: (24, [(2, 672)]), 5: (36, [(3, 672), (3, 672)]), 6: (36, [(3, 672)]),
                 7: (36, [(1, 2016), (1, 2016)]), 8: (48, [(4, 672), (4, 672)]), 9: (48, [(4, 672)]),
                 10: (72, [(2, 2016), (6, 672)]), 11: (72, [(2, 2016)]), 12: (72, [(6, 672)]),
                 13: (96, [(8, 672)])}


def E(j):
    return "\\mathcal E_{%d}" % j if j > 9 else "\\mathcal E_%d" % j


def factor_systems(data):
    """the 13 systems on 7^{1+2}_+: for each j, Out_F(S) (TeX), the classes
    [(number of S-classes, |stabilizer|, Out_F(V) TeX, |Out_F(V)|)] ordered by
    (number, -|Out_F(V)|), Out^0 order and Gamma"""
    st = read_stage2(os.path.join(ROOT, "validation", "7_3", "data", "stage2.txt"))[3]
    assert len(st) == 13
    res = {}
    for j in range(1, 14):
        out, outdesc, ess = st[j - 1]
        w = data["RV"][j]
        assert int(w[0]) == out
        orbs = lit(w[3])
        cls = []
        for e in ess:
            assert e[0].strip() == "7^2"
            cls.append((e[1], e[3], gtex(e[2]), e[3]))
        # the orbits computed from the matrices agree with the description
        assert sorted((o[0], 56 * o[1]) for o in orbs) == sorted((c[0], c[1]) for c in cls), (j, orbs, cls)
        cls.sort(key=lambda c: (c[0], -c[1]))
        assert (out, [(c[0], c[1]) for c in cls]) == (RV_SIGNATURES[j][0], RV_SIGNATURES[j][1]), j
        res[j] = {"out": gtex(outdesc), "outc": gtex(outdesc, True), "outorder": out, "classes": cls,
                  "out0": int(w[1]), "gamma": w[2], "stabs": sorted((o[0], o[1]) for o in orbs)}
    rows = []
    for j in range(1, 14):
        r = res[j]
        cl = r["classes"] + [None]
        cells = [num(j), math(r["out"])]
        for c in cl[:2]:
            cells += ["$-$", "$-$"] if c is None else [math(str(c[0])), math(c[2])]
        cells.append(math(RV_GROUPS[j]) if RV_GROUPS[j] else "$-$")
        rows.append(cells)
    table("sys_262_factors.tex", "The saturated fusion systems $\\F$ on $7^{1+2}_+$ with $O_7(\\F)=1$ "
          "\\cite{RuizViruel2004}", "7^6.262t0",
          ["$\\F$", "$\\Out_\\F(S)$", "$|V^\\F|$", "$\\Out_\\F(V)$", "$|W^\\F|$", "$\\Out_\\F(W)$", "Example(s)"],
          rows, stretch="1.3")
    return res


# ---------------------------------------------------------------- SmallGroup(7^6,262)
def ident(sig, fs):
    """the system E_j with the signature [ |G|, [ [ orbit length, stabilizer order ] ] ] of
    addendum_data.g (a group of matrices on S_i/Z(S_i) with the essential lines)"""
    sig = lit(sig)
    key = (sig[0], sorted((o[0], o[1]) for o in sig[1]))
    m = [j for j in fs if fs[j]["outorder"] == key[0] and sorted(fs[j]["stabs"]) == key[1]]
    assert len(m) == 1, (sig, m)
    return m[0]


def slot_assignment(parts, fs, j):
    """the classes of E_j hit by the given pi-orbits [(length, stabilizer)]: indices into fs[j]['classes']"""
    free = list(range(len(fs[j]["classes"])))
    res = []
    for (ln, stab) in parts:
        k = next(i for i in free if fs[j]["classes"][i][0] == ln and fs[j]["classes"][i][1] == 56 * stab)
        free.remove(k)
        res.append(k)
    return res


def g262(st, data, fs):
    systems = st[262]
    D = data["G262"]
    assert len(systems) == len(D) == 142
    entries = []
    for k in range(1, 143):
        w = D[k]
        order, swap = int(w[0]), w[1] == "true"
        f = [ident(x, fs) for x in w[2:6]]          # pi_1, pi_2, B_1, B_2
        q, Q, X = int(w[6]), w[7], w[8]
        classes = lit(w[9])
        out, outdesc, ess = systems[k - 1]
        assert out == order and len(ess) == len(classes)
        # the classes on the two sides, with their automizer orders from the description
        cls = []
        for (parts, ns), e in zip(classes, ess):
            assert ns == e[1], (k, classes, ess)
            assert e[0].startswith("7^5 (|Z|=343")
            cls.append((parts, ns, e[3]))
        if not swap and q == 1:
            kind = "product"
        elif not swap:
            kind = "diagonal"
        elif q == 1:
            kind = "wreath"
        else:
            kind = "wreath" + X
        entries.append({"k": k, "kind": kind, "f": f, "q": q, "Q": Q, "X": X, "classes": cls, "order": order,
                        "outdesc": outdesc})
    return entries


QTEX = {"C2": "2", "C3": "3", "S3": "\\Sym(3)", "C4": "4", "C2 x C2": "2^2", "C6": "6", "D12": "\\Dih(12)"}


def description(e):
    f1, f2 = e["f"][0], e["f"][1]
    a, b = min(f1, f2), max(f1, f2)
    if e["kind"] == "product":
        return "%s\\times %s" % (E(a), E(b))
    if e["kind"] == "diagonal":
        sub = "\\triangle" if e["q"] == 2 else "\\triangle %d" % e["q"]
        return "(%s\\times %s)_{%s}" % (E(a), E(b), sub)
    if e["kind"] == "wreath":
        return "%s\\wr 2" % E(a)
    x = {"C4": "4", "C2 x C2": "2\\times 2", "S3": "\\Sym(3)", "C6": "6", "D12": "\\Dih(12)"}[e["X"]]
    return "(%s\\wr 2)_{%s}" % (E(a), x)


def out262(e, fs):
    f1, f2, b1, b2 = e["f"]
    if e["kind"] == "product":
        return product(atoms_of(parse(st_out[f1]), True) + atoms_of(parse(st_out[f2]), True), True)
    if e["kind"] == "wreath":
        o = fs[f1]["outc"]
        return "%s\\wr 2" % bracket(o) if not re.fullmatch(r"\d+\^\d+", o) else "%s\\wr 2" % o
    base = product(atoms_of(parse(st_out[b1]), True) + atoms_of(parse(st_out[b2]), True), True)
    top = QTEX[e["Q"] if e["kind"] == "diagonal" else e["X"]]
    return "(%s).%s" % (base, top)


# the normal subsystems of index k prime to 7 used in the constructions, as in
# tables262: (constituent, k) -> subsystem
SUBSYS = {(4, 2): 1, (6, 2): 2, (9, 2): 3, (12, 2): 5, (13, 2): 8, (11, 2): 7, (7, 3): 1, (11, 6): 1}
# the two systems realized by groups of shape (PSL_3(7) x PSL_3(7)).Sym(3): in
# (E_11 x E_11)_{triangle 6} the group Sym(3) normalizes the two factors
# (subscript a), in (E_7 wr 2)_{Sym(3)} its involutions interchange them (b)
QUOT = {"C2": "2", "C3": "3", "S3": "\\Sym(3)_a"}
XQUOT = {"C4": "4", "C2 x C2": "(2^2)", "C6": "6", "S3": "\\Sym(3)_b", "D12": "\\Dih(12)"}


def realization(e):
    """a finite group realizing the system, or $-$ if it is exotic: the system
    is realizable if and only if its constituents are"""
    f1, f2 = e["f"][0], e["f"][1]
    a, b = min(f1, f2), max(f1, f2)
    if not (RV_GROUPS[a] and RV_GROUPS[b]):
        return "$-$"
    if e["kind"] == "product":
        return math("%s\\times %s" % (RV_GROUPS[a], RV_GROUPS[b]))
    if e["kind"] == "wreath":
        g = RV_GROUPS[a]
        return math("%s\\wr 2" % (g if not is_composite(g) else "(%s)" % g))
    sa, sb = RV_GROUPS[SUBSYS[(a, e["q"])]], RV_GROUPS[SUBSYS[(b, e["q"])]]
    assert sa and sb, e["k"]
    top = QUOT[e["Q"]] if e["kind"] == "diagonal" else XQUOT[e["X"]]
    return math("(%s\\times %s).%s" % (sa, sb, top))


def automizer262(e, fs, side, c):
    """Out_F(P) for P = V x S_2 (side 1) or S_1 x V (side 2) with V in the class c
    of the constituent on that side"""
    f = e["f"][side - 1]
    other = e["f"][2 - side]
    g = fs[f]["classes"][c][2]
    p = product(atoms_of(parse(st_out[other]), True) + [g], True)
    if e["kind"] == "diagonal" or (e["kind"].startswith("wreath") and e["q"] > 1):
        return "(%s)_{\\triangle}" % p
    return p


def wrap_cell(cell, limit):
    """a cell "$A\\times B$" which is too wide: on two lines, broken at the
    top-level \\times nearest to the middle (as in addendum_v2_tables.py)"""
    def visible_len(c):
        s = re.sub(r"\\(mathcal|mathrm|operatorname)\s*", "", c)
        s = re.sub(r"\\[A-Za-z]+", "x", s)
        s = re.sub(r"[{}$\\^_ ]", "", s)
        return len(s)
    if cell in ("$-$", "$?$") or visible_len(cell) <= limit or not (cell.startswith("$") and cell.endswith("$")):
        return cell
    inner = cell[1:-1]
    suffix = ""
    m = re.fullmatch(r"\((.*)\)_\{\\triangle\}", inner)
    if m:
        inner, suffix = m.group(1), "_{\\triangle}"
    depth, cuts, i = 0, [], 0
    while i < len(inner):
        ch = inner[i]
        if ch in "({":
            depth += 1
        elif ch in ")}":
            depth -= 1
        elif depth == 0 and inner.startswith("\\times", i):
            cuts.append(i)
        i += 1
    if not cuts:
        return cell
    mid = len(inner) / 2
    c = min(cuts, key=lambda x: abs(x - mid))
    a, b = inner[:c].strip(), inner[c + len("\\times"):].strip()
    if suffix:
        return "\\begin{tabular}{@{}c@{}}$(%s\\times$\\\\ $%s)%s$\\end{tabular}" % (a, b, suffix)
    return "\\begin{tabular}{@{}c@{}}$%s\\times$\\\\ $%s$\\end{tabular}" % (a, b)


def tables262(st, data, fs):
    entries = g262(st, data, fs)
    # the order of the tables: products E_a x E_b (a <= b), diagonal subsystems,
    # systems of wreath type (as the constructions in the tables of the order 3^8)
    kindorder = {"product": 0, "diagonal": 1}
    def key(e):
        a, b = min(e["f"][:2]), max(e["f"][:2])
        ko = kindorder.get(e["kind"], 2)
        return (ko, a, b, e["q"], e["X"])
    entries.sort(key=key)
    # the normal subsystems F_i' of p'-index k of the constituents (Out_F(S) cap GL(S_iZ(S)/Z(S)))
    # are those named in the text (Section "Notation" of the compendium for 7^6)
    SUB = {(4, 2): 1, (6, 2): 2, (9, 2): 3, (12, 2): 5, (13, 2): 8, (11, 2): 7, (7, 3): 1, (11, 6): 1}
    for e in entries:
        if e["q"] == 1:
            assert e["f"][2:] == e["f"][:2], e["k"]
        else:
            assert (SUB[(e["f"][0], e["q"])], SUB[(e["f"][1], e["q"])]) == tuple(e["f"][2:]), (e["k"], e["f"], e["q"])
        # the quotient of Out_F(S) by B_1 x B_2 is the quotient of order k (diagonal)
        assert e["kind"] != "diagonal" or {2: "C2", 3: "C3", 6: "S3"}[e["q"]] == e["Q"], e["k"]
        # |Out_F(S)| from the construction
        o = [fs[x]["outorder"] for x in e["f"]]
        expect = {"product": o[0] * o[1], "diagonal": o[2] * o[3] * e["q"], "wreath": 2 * o[0] * o[1]}.get(
            e["kind"], 2 * e["q"] * o[2] * o[3])
        assert expect == e["order"], (e["k"], expect, e["order"])
    counts = collections.Counter(e["kind"] if not e["kind"].startswith("wreath") else "wreath" for e in entries)
    assert counts == {"product": 91, "diagonal": 23, "wreath": 28}, counts
    assert len(set(description(e) for e in entries)) == 142
    rows = []
    for j, e in enumerate(entries, 1):
        f1, f2 = e["f"][0], e["f"][1]
        # side 1 of the table carries the constituent with the smaller number
        sides = (1, 2) if f1 <= f2 else (2, 1)
        # the parts of the F-classes on the two sides are the classes of the
        # constituents E_f (orbits of pi_i(B^+)); their positions among the
        # classes of E_f (as in Table 7^6.262t0, equal classes in any order)
        cells = {}
        for side in (1, 2):
            f = e["f"][side - 1]
            ps = [(ln, stab, ns, order) for (parts, ns, order) in e["classes"] for (sd, ln, stab) in parts if sd == side]
            # each F-class meets a side in at most one class of the constituent
            assert all(sum(1 for p in parts if p[0] == side) <= 1 for (parts, ns, order) in e["classes"])
            for (ln, stab, ns, order), c in zip(ps, slot_assignment([(p[0], p[1]) for p in ps], fs, f)):
                cells.setdefault(side, {})[c] = (ns, order)
            assert len(cells.get(side, {})) == len(fs[f]["classes"]), (e["k"], side)
        # check the orders of the automizers against the descriptions, and
        # the numbers of S-classes against the constituents
        for side in (1, 2):
            f = e["f"][side - 1]
            other = e["f"][2 - side]
            for c, (ns, order) in cells.get(side, {}).items():
                expect = fs[f]["classes"][c][1] * fs[other]["outorder"]
                if e["kind"] == "diagonal" or (e["kind"].startswith("wreath") and e["q"] > 1):
                    expect //= e["q"]
                assert order == expect, (e["k"], side, c, order, expect)
                n0 = fs[f]["classes"][c][0]
                assert ns == (2 * n0 if e["kind"].startswith("wreath") else n0), (e["k"], ns, n0)
        row = [num(j), math(description(e))]
        for t, side in enumerate(sides):
            f = e["f"][side - 1]
            for c in range(2):
                if c >= len(fs[f]["classes"]):
                    row.append("$-$")
                elif t == 1 and e["kind"].startswith("wreath"):
                    row.append(math("%s^{(1)}\\sim_\\F %s^{(2)}" % ("VW"[c], "VW"[c])))
                else:
                    assert c in cells[side], (e["k"], side, c)
                    row.append(math(automizer262(e, fs, side, c)))
        row.append(math(out262(e, fs)))
        row.append(realization(e))
        e["row"] = row
        e["j"] = j
        rows.append(row)
    # 55 products, 17 diagonal systems and 23 systems of wreath type are realizable
    real = collections.Counter(("wreath" if e["kind"].startswith("wreath") else e["kind"])
                               for e in entries if e["row"][-1] != "$-$")
    assert real == {"product": 55, "diagonal": 17, "wreath": 23}, real
    assert not any("?" in r[-1] for r in rows)
    assert len(set(r[-1] for r in rows if r[-1] != "$-$")) == 95
    heads = ["$\\F$", "Description", "$\\Out_\\F(V^{(1)})$", "$\\Out_\\F(W^{(1)})$", "$\\Out_\\F(V^{(2)})$",
             "$\\Out_\\F(W^{(2)})$", "$\\Out_\\F(S)$", "Example(s)"]
    parts = [(0, 46, "products, I", F7, "1", "3pt", 30), (46, 91, "products, II", F7, "1", "3pt", 30),
             (91, 142, "the other systems", F68, "0.95", "2pt", 30)]
    for n, (a, b, what, size, stretch, sep, wrap) in enumerate(parts, 1):
        rs = [[wrap_cell(c, wrap) for c in r] for r in rows[a:b]]
        table("prod_262_%d.tex" % n, "Saturated fusion systems on $7^{1+2}_+\\times 7^{1+2}_+$, a Sylow $7$-subgroup "
              "of $\\PSL_3(7)\\times\\PSL_3(7)$: %s" % what, "7^6.262t%d" % n, heads, rs, wide=True, size=size,
              stretch=stretch, sep=sep)
    return entries


# ---------------------------------------------------------------- 302, 773, 780
# the automizers of the elementary abelian subgroups of order 7^4 of
# UT_3(49) = SmallGroup(7^6,302): O^{7'}(Out_F(E)) = SL_2(49) (README), so
# Out_F(E) lies in Gamma L_2(49) = N_{GL_4(7)}(SL_2(49)), and its image in
# Gamma L_2(49)/SL_2(49) = <delta> : <phi> (C_48 : C_2, delta = diag(omega,1),
# phi the Frobenius map) is determined by its isomorphism type: the cyclic
# subgroups of orders 16 and 48 are <delta^3> and <delta> (the elements
# outside <delta> have order at most 12), and the subgroups of order 32 are
# the Sylow 2-subgroups, conjugate to <delta^3, phi>
SL249 = {"SL(2,49) . C16": "\\SL_2(49).\\langle\\delta^3\\rangle",
         "SL(2,49) . QD32": "\\SL_2(49).\\langle\\delta^3,\\varphi\\rangle",
         "SL(2,49) . C48": "\\GL_2(49)",
         "SL(2,49) . C3 x QD32": "\\Gamma\\mathrm L_2(49)"}
# the extensions of PSL_2(49) by an automorphism of order 2 modulo inner
# automorphisms in the automizers of E_2 = 7^4 for 780 (addendum_data.g):
# PSL_2(49).2_1 = P Sigma L_2(49) (field automorphism), .2_2 = PGL_2(49), .2_3
# the non-split extension
def l249(desc, typ):
    if typ in ("2_1", "2_3"):
        assert desc in ("C3 x (PSL(2,49) : C2)", "C6 x (PSL(2,49) : C2)", "C3 x (PSL(2,49) . C2)",
                        "C6 x (PSL(2,49) . C2)"), desc
        assert (":" in desc.split("PSL")[1]) == (typ == "2_1")
        return "%s\\times\\PSL_2(49).%s" % (desc[1], typ)
    return gtex(desc)


def read_identify_302():
    text = open(os.path.join(ROOT, "validation", "7_6", "identify_302.txt")).read().replace("\\\n", "")
    text = re.sub(r"\s+", " ", text)
    names = {}
    for m in re.finditer(r"system (\d+): .*? elements: (PSL_3\(49\)(?:\.<([^>]*)>)?); essential subgroups fused: (true|false)",
                         text):
        names[int(m.group(1))] = (m.group(3), m.group(4) == "true")
    assert len(names) == 10 and "all ten systems are realised" in text and text.rstrip().endswith("true")
    return names


def name302(gens):
    """PSL_3(49).<...> in TeX: d diagonal, phi field, gamma graph automorphism"""
    if gens is None:
        return "\\PSL_3(49)"
    g = [x.strip() for x in gens.split(",")]
    tr = {"d": "d", "phi": "\\varphi", "gamma": "\\gamma", "gamma phi": "\\gamma\\varphi"}
    g = [x for x in g if not (x == "gamma phi" and "gamma" in g and "phi" in g)]
    if g == ["d"]:
        return "\\PGL_3(49)"
    if "d" in g:
        rest = [tr[x] for x in g if x != "d"]
        return "\\PGL_3(49).\\langle %s\\rangle" % ",".join(rest)
    return "\\PSL_3(49).\\langle %s\\rangle" % ",".join(tr[x] for x in g)


NAMES773 = {"1": "\\PSL_4(7)", "gamma": "\\PSL_4(7).\\langle\\gamma\\rangle",
            "gamma delta": "\\PSL_4(7).\\langle\\gamma\\delta\\rangle", "delta": "\\PGL_4(7)",
            "delta, gamma": "\\PGL_4(7).\\langle\\gamma\\rangle"}
NAMES780 = {"1": "\\PSU_4(7)", "phi": "\\PSU_4(7).\\langle\\varphi\\rangle",
            "phi delta": "\\PSU_4(7).\\langle\\varphi\\delta\\rangle",
            "delta^2": "\\PSU_4(7).\\langle\\delta^2\\rangle",
            "delta^2, phi": "\\PSU_4(7).\\langle\\delta^2,\\varphi\\rangle",
            "delta^2, phi delta": "\\PSU_4(7).\\langle\\delta^2,\\varphi\\delta\\rangle",
            "delta": "\\mathrm{PGU}_4(7)", "delta, phi": "\\mathrm{PGU}_4(7).\\langle\\varphi\\rangle"}


def normal_table(st, data, gid, names, caption, examples, autotex, outtex, size=None):
    systems = st[gid]
    rows = []
    for k in range(1, len(systems) + 1):
        out, outdesc, ess = systems[k - 1]
        w = data["G%d" % gid][k]
        assert int(w[0]) == out
        classes = lit(w[1])
        assert len(classes) == len(ess)
        cells = ["$-$"] * len(names)
        for (labels, ns), e in zip(classes, ess):
            assert ns == e[1] == len(labels)
            first = labels[0]
            cells[first - 1] = math(autotex(k, e))
            for l in labels[1:]:
                cells[l - 1] = math("%s\\sim_\\F %s" % (names[first - 1], names[l - 1]))
        rows.append([num(k)] + cells + [math(outtex(outdesc)), math(examples[k])])
    table("sys_%d.tex" % gid, caption, "7^6.%dt" % gid,
          ["$\\F$"] + ["$\\Out_\\F(%s)$" % n for n in names] + ["$\\Out_\\F(S)$", "Example(s)"], rows, size=size)
    return rows


def tables_normal(st, data):
    ident = read_identify_302()
    ex302 = {k: name302(g) for k, (g, fused) in ident.items()}
    rows = normal_table(st, data, 302, ["E_1", "E_2"], "Saturated fusion systems on a Sylow $7$-subgroup of $\\PSL_3(49)$",
                        ex302, lambda k, e: SL249[e[2]], gtex)
    # the fused systems are those of the groups with a graph automorphism
    for k, (g, fused) in ident.items():
        assert ("\\sim_\\F" in rows[k - 1][2]) == fused
    ex773 = {k: NAMES773[data["NAME773"][k][0]] for k in range(1, 6)}
    normal_table(st, data, 773, ["E_1", "E_2", "E_3"], "Saturated fusion systems on a Sylow $7$-subgroup of $\\PSL_4(7)$",
                 ex773, lambda k, e: gtex(e[2]), gtex, size="footnotesize")
    ex780 = {k: NAMES780[data["NAME780"][k][0]] for k in range(1, 9)}
    typ = {k: data["E2TYPE780"][k][0] for k in range(1, 9)}
    normal_table(st, data, 780, ["E_1", "E_2"], "Saturated fusion systems on a Sylow $7$-subgroup of $\\PSU_4(7)$",
                 ex780, lambda k, e: l249(e[2], typ[k]) if e[0].strip() == "7^4" else gtex(e[2]), gtex)


# ---------------------------------------------------------------- 794 and 807
def lines_table(st, data, gid, fixed, nlabels, labelname, fname, label, caption, a, b, examples, default,
                wide=False, size=F7, stretch="1", sep="2pt", placement="H"):
    systems = st[gid]
    rows = []
    for k in range(1, len(systems) + 1):
        out, outdesc, ess = systems[k - 1]
        w = data["G%d" % gid][k]
        assert int(w[0]) == out
        classes = lit(w[2])
        assert len(classes) == len(ess), (gid, k)
        cells = {}
        for (typ, labels), e in zip(classes, ess):
            if labels == []:
                assert e[1] == 1
                cells[typ] = math(gtex(e[2]))
                continue
            assert e[1] == len(labels), (gid, k, labels, e)
            assert e[0].strip() == {"V": "7^2", "E": "7^{1+2}_+"}[typ]
            first = labels[0]
            cells[(typ, first)] = math(gtex(e[2]))
            for l in labels[1:]:
                cells[(typ, l)] = math("%s\\sim_\\F %s" % (labelname(typ, first), labelname(typ, l)))
        row = [num(k)]
        for f in fixed:
            row.append(cells.pop(f, "$-$"))
        for typ, l in nlabels:
            row.append(cells.pop((typ, l), "$-$"))
        assert not cells, (gid, k, cells)
        row.append(math(gtex(outdesc)))
        row.append(examples.get(k, default))
        rows.append(row)
    heads = ["$\\F$"] + ["$\\Out_\\F(%s)$" % (f if f != "E1" and f != "E2" else "E_%s" % f[1]) for f in fixed] + \
            ["$\\Out_\\F(%s)$" % labelname(t, l) for t, l in nlabels] + ["$\\Out_\\F(S)$", "Example(s)"]
    table(fname, caption, label, heads, rows[a:b], wide=wide, size=size, stretch=stretch, sep=sep, placement=placement)
    return rows


def tables_lines(st, data):
    # 794: A, V_0, ..., V_6, E_0
    lab794 = lambda t, l: "%s_%d" % (t, l)
    used = set()
    for k, w in data["G794"].items():
        for typ, labels in lit(w[2]):
            for l in labels:
                used.add((typ, l))
    assert used <= set([("V", i) for i in range(7)] + [("E", 0)]), used
    cols = [("V", i) for i in range(7)] + [("E", 0)]
    cap = "Saturated fusion systems on $7^5{:}7$, a Sylow $7$-subgroup of $\\PSL_7(q)$, $7\\,\\|\\,q-1$"
    # the fusion systems of PSL_7(8).k, k = 1, 2, 3, 6: Out_F(A) = k x Sym(7) and all seven
    # S-classes of subgroups V_i essential (order76/README.md); the other 75 systems are exotic
    EX794 = {2: math("\\PSL_7(8)"), 29: math("\\PSL_7(8).2"), 50: math("\\PSL_7(8).3"), 69: math("\\PSL_7(8).6")}
    for k, expect in ((2, "S7"), (29, "C2 x S7"), (50, "C3 x S7"), (69, "C6 x S7")):
        out, outdesc, ess = st[794][k - 1]
        assert sum(e[1] for e in ess if e[0].strip() == "7^2") == 7, k
        assert [e[2] for e in ess if e[0].strip() not in ("7^2", "7^{1+2}_+")] == [expect], (k, ess)
    for n, (a, b) in enumerate([(0, 48), (48, 79)], 1):
        lines_table(st, data, 794, ["A"], cols, lab794, "sys_794_%d.tex" % n, "7^6.794t%d" % n,
                    cap + (", $|\\Out_\\F(S)|\\le 12$" if n == 1 else ", $|\\Out_\\F(S)|\\ge 18$"), a, b, EX794, "$-$",
                    placement="p")
    # 807: E_1, E_2, V_0, ..., V_5; the systems of G_2(7) and of the Monster (README)
    lab807 = lambda t, l: "V_%d" % l
    ex807 = {25: math("\\Gee_2(7)"), 22: math("\\mathrm M")}
    # the 27 other systems are exotic (Parker and Semeraro)
    lines_table(st, data, 807, ["E1", "E2"], [("V", i) for i in range(6)], lab807, "sys_807.tex", "7^6.807t",
                "Saturated fusion systems on a Sylow $7$-subgroup of $\\Gee_2(7)$", 0, 29, ex807, "$-$", placement="tp")


def main():
    global st_out
    os.makedirs(OUT, exist_ok=True)
    for fn in os.listdir(OUT):
        if fn.endswith(".tex"):
            os.remove(os.path.join(OUT, fn))
    st = read_stage2(os.path.join(ROOT, "data", "stage2.txt"))
    assert sum(len(v) for v in st.values()) == 273
    assert sorted(g for g, v in st.items() if v) == [262, 302, 773, 780, 794, 807]
    data = read_data()
    counts = closures()
    print("closure table; candidates for T = 7^2 in GL_4(7):", counts)
    fs = factor_systems(data)
    st3 = read_stage2(os.path.join(ROOT, "validation", "7_3", "data", "stage2.txt"))[3]
    st_out = {j: st3[j - 1][1] for j in range(1, 14)}
    tables262(st, data, fs)
    tables_normal(st, data)
    tables_lines(st, data)
    print("tables written to", OUT)


if __name__ == "__main__":
    main()
