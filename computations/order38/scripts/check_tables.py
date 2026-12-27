#!/usr/bin/env python3
"""Independent check of the system tables of the paper (paper/tables/sys_*.tex).

The generated LaTeX is parsed back (the S-classes of one F-class repeat the
automiser with a common superscript letter; no cell may span columns), and
every row is checked:

 1. against the Stage 2 data (data/stage2.txt): for every group the multiset
    of rows (|Out_F(S)|, multiset of (type of the essential subgroup,
    number of S-classes in its F-class, |Out_F(E)|)) read off the table
    equals the one computed by Stage 2 (for the products the column of a
    class determines its type; the orders are evaluated from the printed
    group names);
 2. for the direct products, against the factor tables: a row labelled
    F_a x F_b, (F_a x F_b)_triangle, F_a wr C_2 or (F_j wr C_2)_k has its
    entries exactly in the columns of the essential classes of the
    constituents (grouped into F-classes as the construction says), and in
    the product rows each entry is Out_{F_a}(E) x Out_{F_b}(S_2) (resp.
    Out_{F_a}(S_1) x Out_{F_b}(E)) and Out_F(S) = Out_{F_a}(S_1) x Out_{F_b}(S_2);
 3. the totals of systems, realised and exotic per table against Table 1.

    python3 -I scripts/check_tables.py [--addendum]
"""
import os, re, sys, collections, importlib.util
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
spec = importlib.util.spec_from_file_location("pt", os.path.join(HERE, "paper_tables.py"))
pt = importlib.util.module_from_spec(spec); spec.loader.exec_module(pt)
# the tables of the paper, or with --addendum those of the addendum
TAB = pt.OUT

# ------------------------------------------------------------ group orders
ATOMS = {"D_8": 8, "\\mathrm{SD}_{16}": 16, "S_4": 24, "S_5": 120, "S_6": 720, "A_5": 60, "A_6": 360, "Q_8": 8,
         "\\GL_2(3)": 48, "\\SL_2(3)": 24, "\\SL_2(9)": 720, "\\Alt(6)": 360, "\\GL_2(9)": 5760,
         "\\Gamma\\mathrmL_2(9)": 11520, "\\PSL_3(4)": 20160}


# the quotients <delta, phi> = GammaL_2(9)/SL_2(9) = SD_16 and
# <w, delta, phi> = N_{GL_6(3)}(Omega_3(9))/Omega_3(9) = 2 x SD_16 (Section
# "The Sylow 3-subgroup of PSp4(9)"), as concrete groups: elements
# (a, b, c) = w^a delta^b phi^c, phi w phi = w^3, delta central (dim 6), and
# delta^i phi^j with phi delta phi = delta^3 (dim 4)
def _mul4(x, y):
    return ((x[0] + (3 ** x[1]) * y[0]) % 8, (x[1] + y[1]) % 2)


def _mul6(x, y):
    return ((x[0] + (3 ** x[2]) * y[0]) % 8, (x[1] + y[1]) % 2, (x[2] + y[2]) % 2)


def _closure(gens, mul, one):
    elts = {one}
    frontier = [one]
    while frontier:
        new = []
        for x in frontier:
            for g in gens:
                y = mul(x, g)
                if y not in elts:
                    elts.add(y); new.append(y)
        frontier = new
    return len(elts)


def gen_order(words, dim):
    """order of the subgroup <words> of the quotient for dim 4 (letters
    \\delta, \\varphi) or dim 6 (\\omega, \\delta, \\varphi)"""
    gens = []
    for w in words:
        x = (0, 0) if dim == 4 else (0, 0, 0)
        for m in re.finditer(r"\\(omega|delta|varphi)(\^(\d+))?", w):
            e = int(m.group(3)) if m.group(3) else 1
            if dim == 4:
                g = {"delta": (1, 0), "varphi": (0, 1)}[m.group(1)]
                for _ in range(e):
                    x = _mul4(x, g)
            else:
                g = {"omega": (1, 0, 0), "delta": (0, 1, 0), "varphi": (0, 0, 1)}[m.group(1)]
                for _ in range(e):
                    x = _mul6(x, g)
        assert re.fullmatch(r"(\\(omega|delta|varphi)(\^\d+)?)+", w), w
        gens.append(x)
    if dim == 4:
        return _closure(gens, _mul4, (0, 0))
    return _closure(gens, _mul6, (0, 0, 0))


def order(t):
    """order of a group written in the Atlas-style TeX of the tables:
    products \times, extensions {:}, ., {\cdot}, powers, wreath products
    A\wr k and A\wr S_n, the subgroups (A\times B)_{\triangle} of index 2,
    [n] (a group of order n), and SL_2(9).\gen{...}, Alt(6).\gen{...} with
    the generated subgroup of the quotient evaluated by gen_order"""
    import math
    t = t.replace(" ", "").replace("{:}", ":").replace("{\\cdot}", ".")
    pos = [0]
    last = [None]

    def peek():
        return t[pos[0]] if pos[0] < len(t) else ""

    def expr():
        v = term()
        while t.startswith("\\times", pos[0]):
            pos[0] += 6
            v *= term()
        return v

    def term():
        v = factor()
        while True:
            if peek() in (":", "."):
                pos[0] += 1
                v *= factor()
            elif t.startswith("\\wr", pos[0]):
                pos[0] += 3
                m = re.match(r"S_(\d+)", t[pos[0]:])
                if m:
                    n = int(m.group(1)); pos[0] += len(m.group(0))
                    v = v ** n * math.factorial(n)
                else:
                    m = re.match(r"\d+", t[pos[0]:])
                    k = int(m.group(0)); pos[0] += len(m.group(0))
                    v = v ** k * k
            else:
                return v

    def factor():
        v = base()
        if peek() == "^":
            pos[0] += 1
            if peek() == "{":
                j = t.index("}", pos[0]); e = int(t[pos[0] + 1:j]); pos[0] = j + 1
            else:
                e = int(peek()); pos[0] += 1
            v = v ** e
        if t.startswith("_{\\triangle}", pos[0]):
            pos[0] += len("_{\\triangle}")
            assert v % 2 == 0
            v //= 2
        return v

    def base():
        c = peek()
        if c == "(":
            pos[0] += 1
            v = expr()
            assert peek() == ")", t
            pos[0] += 1
            return v
        if c == "[":
            j = t.index("]", pos[0]); v = int(t[pos[0] + 1:j]); pos[0] = j + 1
            return v
        if t.startswith("\\gen{", pos[0]):
            depth, j = 0, pos[0] + 4
            while True:
                if t[j] == "{":
                    depth += 1
                elif t[j] == "}":
                    depth -= 1
                    if depth == 0:
                        break
                j += 1
            words = t[pos[0] + 5:j].split(",")
            pos[0] = j + 1
            dim = {"\\SL_2(9)": 4, "A_6": 6}[last[0]]
            return gen_order(words, dim)
        m = re.match(r"\d+(_\d)?", t[pos[0]:])
        if m:
            # an Atlas subscript (the extension PSL_3(4).2_3) does not change the order
            pos[0] += len(m.group(0))
            return int(m.group(0).split("_")[0])
        for a in sorted(ATOMS, key=len, reverse=True):
            if t.startswith(a.replace(" ", ""), pos[0]):
                pos[0] += len(a.replace(" ", ""))
                last[0] = a
                return ATOMS[a]
        raise ValueError("cannot parse %r at %d" % (t, pos[0]))

    v = expr()
    assert pos[0] == len(t), (t, pos[0])
    return v


# ------------------------------------------------------------ parsing
def split_cells(line):
    """split a table row at & outside braces"""
    cells, depth, cur = [], 0, ""
    for ch in line:
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
        if ch == "&" and depth == 0:
            cells.append(cur.strip()); cur = ""
        else:
            cur += ch
    cells.append(cur.strip())
    return cells


def parse_table(fname):
    """rows of a generated table: list of (number, out, entries, extra cells),
    entries a list over the class columns of (group TeX or None, class key)"""
    head, rows = None, []
    for line in open(os.path.join(TAB, fname)):
        line = line.rstrip("\n")
        # a row may end with \\* (no page break after it)
        if line.endswith("\\\\*"):
            line = line[:-1]
        if not line.endswith("\\\\"):
            continue
        body = line[:-2]
        cells = split_cells(body)
        if cells[0].startswith("$\\F$"):
            head = cells
            continue
        if head is None or not re.fullmatch(r"\d+", cells[0]):
            continue
        rows.append(cells)
    return head, rows


def expand(cells, ncols):
    """class columns of a row: list of length ncols with (text, key) or None;
    key identifies the F-class (the superscript letter, or the column)"""
    out = []
    for c in cells:
        if "\\multicolumn" in c:
            err("a cell spans columns: %s" % c)
            continue
        if c == "--":
            out.append(None)
            continue
        m = re.fullmatch(r"\$(.*)\\,\{\}\^\{\\mathrm\{([a-h])\}\}\$", c)
        if m:
            out.append((m.group(1), "mark" + m.group(2)))
            continue
        m = re.fullmatch(r"\$(.*)\$", c)
        assert m, c
        out.append((m.group(1), "col%d" % len(out)))
    assert len(out) == ncols, (cells, ncols, len(out))
    return out


def fclasses(entries):
    """F-classes of a row: key -> (list of column positions, text)"""
    cl = collections.OrderedDict()
    for i, e in enumerate(entries):
        if e is None:
            continue
        text, key = e
        if key not in cl:
            cl[key] = ([], text)
        cl[key][0].append(i)
        assert cl[key][1] == text, (entries, key)
    return cl


# two systems with the same entries in their table (they differ in
# Aut_F(S) as a subgroup of Aut(S); data/automisers/inspect_704148_pair.txt)
SAME_ROWS = {("sys_band704.tex", 704148): [("3", "4")]}


def check_duplicates(fname, rows, first, key=None):
    """no two rows agree in the cells from position first on"""
    seen = collections.defaultdict(list)
    for cells in rows:
        seen[tuple(cells[first:])].append(cells[first - 1] if first else "")
    dups = [tuple(v) for v in seen.values() if len(v) > 1]
    if sorted(dups) != sorted(SAME_ROWS.get((fname, key), [])):
        err("%s %s: rows with the same entries: %s" % (fname, key or "", dups))


# ------------------------------------------------------------ Stage 2
STAGE2 = pt.read_stage2()


def stage2_multiset(n):
    t, rows = STAGE2[n]
    return collections.Counter((oo, tuple(sorted((e[0], e[1], e[4]) for e in ess))) for oo, od, ess in rows)


errors = []


def err(msg):
    errors.append(msg)
    print("ERROR:", msg)


# ------------------------------------------------------------ products
def factor_lookup(L):
    return {F["name"]: F for F in L}


def check_product(n):
    L1, P1, C1, L2, P2, C2, same, label, names = pt.PRODUCTS[n]
    cols = pt.header_cols(n)
    fname = "sys_%d.tex" % n
    head, rows = parse_table(fname)
    ncols = len(cols)
    assert len(head) == ncols + 4, (fname, head)
    f1, f2 = factor_lookup(L1), factor_lookup(L2)
    check_duplicates(fname, rows, 1)
    got = collections.Counter()
    nreal = 0
    for cells in rows:
        num, out = cells[0], cells[1].strip("$")
        entries = expand(cells[2:-2], ncols)
        cons, real = cells[-2], cells[-1]
        if real != "exotic":
            nreal += 1
        cl = fclasses(entries)
        # the Stage 2 signature of the row
        sig = []
        for key, (pos, text) in cl.items():
            side, c = cols[pos[0]]
            sig.append((pt.typeof(n, side, c), len(pos), order(text)))
        got[(order(out), tuple(sorted(sig)))] += 1
        # the construction
        m = re.fullmatch(r"\$(\\mathcal [A-Z]_\d)\\times (\\mathcal [A-Z]_\d)\$", cons)
        md = re.fullmatch(r"\$\((\\mathcal [A-Z]_\d)\\times (\\mathcal [A-Z]_\d)\)_\{\\triangle\}\$", cons)
        mw = re.fullmatch(r"\$(\\mathcal [A-Z]_\d)\\wr C_2\$", cons)
        mw2 = re.fullmatch(r"\$\((\\mathcal [A-Z]_\d)\\wr C_2\)_\{(4|2\^2)\}\$", cons)
        if m or md:
            a, b = (m or md).group(1), (m or md).group(2)
            Fa, Fb = f1[a], f2[b]
            expect = collections.OrderedDict()
            for ccols, g in Fa["classes"]:
                expect[tuple(cols.index((1, c)) for c in ccols)] = pt.mult(g, Fb["out"])
            for ccols, g in Fb["classes"]:
                expect[tuple(cols.index((2, c)) for c in ccols)] = pt.mult(Fa["out"], g)
            have = {tuple(pos): text for pos, text in cl.values()}
            if set(map(lambda x: tuple(sorted(x)), expect)) != set(map(lambda x: tuple(sorted(x)), have)):
                err("%s row %s (%s): columns %s, expected %s" % (fname, num, cons, sorted(have), sorted(expect)))
                continue
            oa, ob = order(Fa["out"]), order(Fb["out"])
            if m:
                for pos, g in expect.items():
                    if pt.canon_tex(have[tuple(pos)]) != pt.canon_tex(g):
                        err("%s row %s: entry %s, expected %s" % (fname, num, have[tuple(pos)], g))
                if pt.canon_tex(out) != pt.canon_tex(pt.mult(Fa["out"], Fb["out"])):
                    err("%s row %s: Out %s, expected %s" % (fname, num, out, pt.mult(Fa["out"], Fb["out"])))
                isreal = Fa["real"] is not None and Fb["real"] is not None
            else:
                for pos, g in expect.items():
                    if 2 * order(have[tuple(pos)]) != order(g):
                        err("%s row %s: diagonal entry %s not of index 2 in %s" % (fname, num, have[tuple(pos)], g))
                if 2 * order(out) != oa * ob:
                    err("%s row %s: diagonal Out %s" % (fname, num, out))
                isreal = None
            if isreal is not None and isreal != (real != "exotic"):
                err("%s row %s: realised %s but constituents %s, %s" % (fname, num, real, Fa["real"], Fb["real"]))
        elif mw or mw2:
            assert same
            a = (mw or mw2).group(1)
            Fa = f1[a]
            expect = set()
            for ccols, g in Fa["classes"]:
                expect.add(tuple(sorted([cols.index((1, c)) for c in ccols] + [cols.index((2, c)) for c in ccols])))
            have = set(tuple(sorted(pos)) for pos, text in cl.values())
            if have != expect:
                err("%s row %s (%s): columns %s, expected %s" % (fname, num, cons, sorted(have), sorted(expect)))
            o = order(Fa["out"])
            if mw and order(out) != 2 * o * o:
                err("%s row %s: wreath Out %s" % (fname, num, out))
        else:
            err("%s row %s: unknown construction %s" % (fname, num, cons))
    if got != stage2_multiset(n):
        err("%s: rows differ from Stage 2: table-only %s, Stage-2-only %s" % (fname, got - stage2_multiset(n), stage2_multiset(n) - got))
    return len(rows), nreal


# ------------------------------------------------------------ the Alt(18) table
def check_a18():
    n = 528387
    cols = [(1, "E"), (2, "E"), (1, "A"), (2, "A"), (1, "V"), (2, "V"), (3, "E3")]
    TYPE = dict(pt.TYPES[(n, 1)]); TYPE["E3"] = "3^6"
    head, rows = parse_table("sys_528387.tex")
    check_duplicates("sys_528387.tex", rows, 1)
    f = factor_lookup(pt.W)
    got = collections.Counter()
    nreal = 0
    for cells in rows:
        num, out = cells[0], cells[1].strip("$")
        entries = expand(cells[2:-2], 7)
        cons, real = cells[-2], cells[-1]
        if real != "exotic":
            nreal += 1
        cl = fclasses(entries)
        sig = tuple(sorted((TYPE[cols[pos[0]][1]], len(pos), order(text)) for pos, text in cl.values()))
        got[(order(out), sig)] += 1
        m = re.fullmatch(r"\$\(?(\\mathcal W_\d)\\times (\\mathcal W_\d)\)?(_\{\\triangle\})?\$", cons)
        mw = re.fullmatch(r"\$\(?(\\mathcal W_\d)\\wr C_2\)?(_\{(4|2\^2)\})?\$", cons)
        if m:
            Fa, Fb = f[m.group(1)], f[m.group(2)]
            expect = set(tuple(cols.index((1, c)) for c in cc) for cc, g in Fa["classes"]) | \
                     set(tuple(cols.index((2, c)) for c in cc) for cc, g in Fb["classes"])
            have = set(tuple(sorted(pos)) for pos, t in cl.values())
            if have != expect:
                err("sys_528387 row %s (%s): columns %s, expected %s" % (num, cons, sorted(have), sorted(expect)))
                continue
            if not m.group(3):
                for cc, g in Fa["classes"]:
                    t = [x for p, x in cl.values() if tuple(sorted(p)) == tuple(cols.index((1, c)) for c in cc)][0]
                    if pt.canon_tex(t) != pt.canon_tex(pt.mult(g, Fb["out"])):
                        err("sys_528387 row %s: entry %s expected %s" % (num, t, pt.mult(g, Fb["out"])))
                for cc, g in Fb["classes"]:
                    t = [x for p, x in cl.values() if tuple(sorted(p)) == tuple(cols.index((2, c)) for c in cc)][0]
                    if pt.canon_tex(t) != pt.canon_tex(pt.mult(Fa["out"], g)):
                        err("sys_528387 row %s: entry %s expected %s" % (num, t, pt.mult(Fa["out"], g)))
        elif mw:
            Fa = f[mw.group(1)]
            expect = set(tuple(sorted([cols.index((1, c)) for c in cc] + [cols.index((2, c)) for c in cc])) for cc, g in Fa["classes"])
            have = set(tuple(sorted(pos)) for pos, t in cl.values())
            if have != expect:
                err("sys_528387 row %s (%s): columns %s, expected %s" % (num, cons, sorted(have), sorted(expect)))
        elif cons != "--":
            err("sys_528387 row %s: unknown construction %s" % (num, cons))
    if got != stage2_multiset(n):
        err("sys_528387: rows differ from Stage 2: %s / %s" % (got - stage2_multiset(n), stage2_multiset(n) - got))
    return len(rows), nreal


# ------------------------------------------------------------ the indecomposable groups
def check_simple_table(fname, n, colnames, typemap, outcol=1, firstclass=2, lastextra=1, multi=False):
    """tables with one row per system: number, Out, class columns, realised"""
    head, rows = parse_table(fname)
    check_duplicates(fname, rows, 1)
    got = collections.Counter()
    nreal = 0
    for cells in rows:
        entries = expand(cells[firstclass:len(cells) - lastextra], len(colnames))
        out = cells[outcol].strip("$")
        if cells[-1] != "exotic" and not cells[-1].startswith("exotic"):
            nreal += 1
        cl = fclasses(entries)
        sig = tuple(sorted((typemap[colnames[pos[0]]], len(pos), order(text)) for pos, text in cl.values()))
        got[(order(out), sig)] += 1
    if got != stage2_multiset(n):
        err("%s: rows differ from Stage 2: table-only %s, Stage-2-only %s" % (fname, got - stage2_multiset(n), stage2_multiset(n) - got))
    return len(rows), nreal


def check_tabular(fname, groups, ncls, typemap):
    """the small tables with a group column (maximal class, 704148/704154)"""
    rows = []
    for line in open(os.path.join(TAB, fname)):
        line = line.rstrip("\n")
        if line.endswith("\\\\") and not line.startswith("$S$"):
            cells = split_cells(line[:-2])
            if len(cells) >= 3 + ncls and re.fullmatch(r"\d+", cells[1]):
                rows.append(cells)
    by = collections.defaultdict(list)
    cur = None
    for cells in rows:
        m = re.search(r"\\lib\{(\d+)\}", cells[0])
        if m:
            cur = int(m.group(1))
        by[cur].append(cells)
    for n in groups:
        check_duplicates(fname, by[n], 2, n)
        got = collections.Counter()
        for cells in by[n]:
            entries = expand(cells[3:3 + ncls], ncls)
            cl = fclasses(entries)
            sig = tuple(sorted((typemap, len(pos), order(text)) for pos, text in cl.values()))
            got[(order(cells[2].strip("$")), sig)] += 1
        if got != stage2_multiset(n):
            err("%s, %d: rows differ from Stage 2: %s / %s" % (fname, n, got - stage2_multiset(n), stage2_multiset(n) - got))
    return {n: len(by[n]) for n in groups}


# ------------------------------------------------------------ the summary table
def summary():
    res = {}
    for line in open(os.path.join(TAB, "summary.tex")):
        if pt.ADDENDUM:
            m = re.match(r"\\lib\{(\d+)\} & .* & \$(\d+)\$ & \$(\d+)\$ & \$(\d+)\$ & \\ref", line)
        else:
            m = re.match(r"\\lib\{(\d+)\} & .* & \$(\d+)\$ & \$(\d+)\$ & \$(\d+)\$ & .* & \\ref", line)
        if m:
            res[int(m.group(1))] = (int(m.group(2)), int(m.group(3)), int(m.group(4)))
    return res


def main():
    S = summary()
    assert len(S) == 16, S
    counts = {}
    for n in pt.PRODUCTS:
        if n == 528387:
            continue
        counts[n] = check_product(n)
    counts[528387] = check_a18()
    counts[704128] = check_simple_table("sys_704128.tex", 704128, ["E_1", "E_2", "E_3"],
                                        {"E_1": "3^6 (|Z|=9, cl 2, exp 3) #469", "E_2": "3^6", "E_3": "3^4"})
    counts[2221] = check_simple_table("sys_2221.tex", 2221, ["V1", "V2", "V3", "E"],
                                      {"V1": "3^2", "V2": "3^2", "V3": "3^2", "E": "3^{1+2}_+"})
    mc = check_tabular("sys_maxclass.tex", [2223, 2224, 2225, 2226], 2, "3^2")
    for n, k in mc.items():
        counts[n] = (k, 0)
    bd = check_tabular("sys_band704.tex", [704148, 704154], 1, "3^4")
    for n, k in bd.items():
        counts[n] = (k, 0)
    for n, (nsys, nreal) in sorted(counts.items()):
        if (nsys, nreal, nsys - nreal) != S[n]:
            err("summary %d: table has %d systems, %d realised; Table 1 says %s" % (n, nsys, nreal, S[n]))
    tot = [sum(v[i] for v in S.values()) for i in range(3)]
    print("checked %d groups, %d systems (%d realised, %d exotic)" % (len(counts), *tot))
    print("errors:", len(errors))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
