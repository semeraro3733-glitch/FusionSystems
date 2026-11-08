#!/usr/bin/env python3
"""Rewrite the group names in the appendix tables tables/gl*.tex (written by
gltables.g and gl_c3_tables.g as GAP StructureDescription strings in
\\texttt) in the notation of the paper: C2 x SL(2,3) -> 2\\times\\SL_2(3),
SL(2,9) : QD16 -> \\SL_2(9){:}\\mathrm{SD}_{16}, C2 x C2 x S6 -> 2^2\\times S_6,
the Sylow types $C3$ -> $C_3$, and a cell "none" spanning a row -> dashes.
Idempotent.

    python3 -I scripts/gl_tables_tex.py
"""
import os, re
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FILES = ["gl2.tex", "gl3.tex", "gl4.tex", "gl5_c3_table.tex", "gl6_c3_table.tex", "gl5_3x3.tex", "gl6_3x3.tex"]


def atom(a):
    m = re.fullmatch(r"C(\d+)", a)
    if m:
        return m.group(1)
    m = re.fullmatch(r"(P?S?L|GL|PGL|PSL|SL|SU|PSU)\((\d+),(\d+)\)", a)
    if m:
        return "\\%s_%s(%s)" % (m.group(1), m.group(2), m.group(3))
    if a == "QD16":
        return "\\mathrm{SD}_{16}"
    m = re.fullmatch(r"([DQSAM])(\d+)", a)
    if m:
        return "%s_{%s}" % (m.group(1), m.group(2))
    if a == "1":
        return "1"
    raise ValueError(a)


def convert(s):
    """a GAP StructureDescription -> TeX (math mode); alternatives joined by
    " = " are kept"""
    tokens = re.findall(r"[A-Za-z]+\(\d+,\d+\)|\(|\)| x | : | \. | = |[^()\s]+", s)
    pos = [0]

    def expr():
        alts = [product()]
        while pos[0] < len(tokens) and tokens[pos[0]] == " = ":
            pos[0] += 1
            alts.append(product())
        return " = ".join(alts)

    def product():
        parts = [term()]
        while pos[0] < len(tokens) and tokens[pos[0]] == " x ":
            pos[0] += 1
            parts.append(term())
        # combine equal consecutive cyclic factors into powers
        out = []
        for p in parts:
            if out and re.fullmatch(r"\d+", p) and re.fullmatch(r"%s(\^\d+)?" % re.escape(p), out[-1]):
                base, _, e = out[-1].partition("^")
                out[-1] = "%s^%d" % (base, (int(e) if e else 1) + 1)
            else:
                out.append(p)
        return "\\times ".join(out)

    def term():
        t = factor()
        while pos[0] < len(tokens) and tokens[pos[0]] in (" : ", " . "):
            op = "{:}" if tokens[pos[0]] == " : " else "."
            pos[0] += 1
            t = t + op + factor()
        return t

    def factor():
        tok = tokens[pos[0]]
        if tok == "(":
            pos[0] += 1
            e = expr()
            assert tokens[pos[0]] == ")", s
            pos[0] += 1
            return "(" + e + ")"
        pos[0] += 1
        return atom(tok)

    e = expr()
    assert pos[0] == len(tokens), s
    return e


def main():
    for fn in FILES:
        path = os.path.join(ROOT, "tables", fn)
        if not os.path.exists(path):
            continue
        s = open(path).read()
        n = [0]

        def rep(m):
            if m.group(1) == "none":
                return "none"
            n[0] += 1
            return "$%s$" % convert(m.group(1))
        s = re.sub(r"\\texttt\{([^}]*)\}", rep, s)
        s = re.sub(r"\$C(\d+)\$", r"$C_{\1}$", s)
        # parentheses around a single power are not needed: (2^3){:}4 -> 2^3{:}4
        s = re.sub(r"\((\d+\^\d+)\)", r"\1", s)
        # a Sylow type without such a subgroup H: a dash in each column, not a
        # cell "none" spanning the row
        k = s.count("\\multicolumn{6}{l}{none}")
        s = s.replace("\\multicolumn{6}{l}{none}", " & ".join(["--"] * 6))
        if k or re.search(r"& -- & -- & -- & -- & --\\\\", s):
            note = "  A row of dashes: $T$ is the Sylow $3$-subgroup of no such $H$."
            s = re.sub(r"(the dimensions of the composition factors of the natural module\)\.)(\}\\label)",
                       lambda m: m.group(1) + (note if note not in s else "") + m.group(2), s, count=1)
        open(path, "w").write(s)
        print(fn, n[0], "names converted")


if __name__ == "__main__":
    main()
