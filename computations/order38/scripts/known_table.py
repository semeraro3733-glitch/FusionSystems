#!/usr/bin/env python3
"""Tables of the saturated fusion systems on Syl_3(Alt(18)) and on
Syl_3(PSp4(9)) for report.tex.

Reads logs/reference_known_ident.log (the systems, with the identifications
of F_S(Alt(18)), ... recorded there), logs/reference_a18_products.log (the
products/wreath identifications) and logs/reference_psp49_ext.log (the five
almost simple groups with socle PSp4(9)) if present, and writes
tables/a18_systems.tex and tables/psp49_systems.tex."""
import os, re, collections
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KEYS = {"Syl_3(A18)": "a18", "Syl_3(PSp4(9))": "psp49"}
# names of the proto-essential subgroups, by group
ENAMES = {
    "a18": {"3^7 (|Z|=9, cl 3, exp 9)": "E_1", "3^7 (|Z|=81, cl 3, exp 9)": "E_2", "3^6": "E_3", "3^6 (|Z|=27, cl 3, exp 9) #479": "E_4"},
    "psp49": {"3^6 (|Z|=9, cl 2, exp 3) #469": "E_1", "3^6": "E_2", "3^4": "E_3"},
}
GROUPNAMES = {"A6": r"\Alt(6)", "S4": "S_4", "S6": "S_6", "GL(2,3)": r"\GL_2(3)", "SL(2,3)": r"\SL_2(3)",
              "SL(2,9)": r"\SL_2(9)", "C2": "C_2", "C4": "C_4", "C8": "C_8", "D8": "D_8", "Q8": "Q_8", "QD16": r"\mathrm{SD}_{16}"}


def texgroup(s):
    """StructureDescription -> TeX (C2 x C2 x C2 x S4 -> C_2^3\\times S_4)."""
    s = s.strip()
    # split at " x " outside parentheses only
    parts, depth, cur = [], 0, ""
    i = 0
    while i < len(s):
        ch = s[i]
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        if depth == 0 and s.startswith(" x ", i):
            parts.append(cur.strip()); cur = ""; i += 3
            continue
        cur += ch; i += 1
    parts.append(cur.strip())
    cnt = collections.OrderedDict()
    for p in parts:
        cnt[p] = cnt.get(p, 0) + 1
    out = []
    for p, c in cnt.items():
        p = re.sub(r"\(([^()]*)\)", lambda m: "(" + m.group(1) + ")", p)
        for k, v in GROUPNAMES.items():
            p = re.sub(r"(?<![\w\\])" + re.escape(k) + r"(?!\w)", lambda m, v=v: v, p)
        p = p.replace(" : ", "{:}").replace(" . ", ".")
        if c > 1:
            if re.fullmatch(r"C_\d+", p):
                p = p + "^%d" % c
            else:
                p = "(%s)^%d" % (p, c)
        out.append(p)
    return r"\times ".join(out)


def parse_desc(desc):
    desc = re.sub(r" \{generators also stored for: .*\}$", "", desc)
    m = re.match(r"\|Out_F\(S\)\| = (\d+) \((.*)\); essentials: (.*)", desc)
    out, outdesc, rest = int(m.group(1)), m.group(2), m.group(3)
    ess = []
    for part in rest.split("; "):
        mm = re.match(r"(.*?) \[(\d+) S-class\(es\), N:E=(\d+), Out_F\(E\) = (.*?) of order (\d+)\]", part)
        if mm:
            ess.append((mm.group(1).strip(), int(mm.group(2)), int(mm.group(3)), mm.group(4), int(mm.group(5))))
    return out, outdesc, ess


def texess(key, e, mult=1):
    name, ns, idx, od, oo = e
    name = ENAMES[key].get(name, name)
    if od.startswith("order"):
        od = "[%d]" % oo
    else:
        od = texgroup(od)
    names = ",".join(name + "'" * j for j in range(mult))
    return "$%s%s{:}\\ %s$" % (names, "" if ns == 1 else "^{(%d)}" % ns, od)


def texesslist(key, ess):
    """identical consecutive entries (same subgroup type, number of S-classes
    and automiser, i.e. several F-classes of the same kind) are merged."""
    groups = []
    for e in ess:
        k = (e[0], e[1], e[3], e[4])
        if groups and groups[-1][0] == k:
            groups[-1][1] += 1
        else:
            groups.append([k, 1, e])
    return "; ".join(texess(key, e, m) for k, m, e in groups)


def texident(names):
    res = []
    for nm in names:
        nm = nm.strip()
        if not nm:
            continue
        nm = nm.replace("Alt(", r"\Alt(").replace("Sym(", r"\Sym(")
        nm = re.sub(r"\bA9\b", r"\\Alt(9)", nm)
        nm = re.sub(r"\bS9\b", r"\\Sym(9)", nm)
        nm = re.sub(r" = .*", "", nm)   # drop explanations such as "= <A9 x A9, (odd,odd), swap>"
        nm = nm.replace(" diagonal", "").replace("PSL4(4)", r"\PSL_4(4)")
        nm = nm.replace(".2 (graph.field)", r".2_{\gamma\varphi}").replace(".2 (graph)", r".2_{\gamma}").replace(".2 (field)", r".2_{\varphi}")
        nm = nm.replace(" wr C2", r"\wr C_2").replace(" x ", r"\times").replace("meet", r"\cap")
        nm = nm.replace("PSU7(2)", r"\PSU_7(2)").replace("PSp12(2)", r"\PSp_{12}(2)").replace("POmega12+(2)", r"\mathrm{P}\Omega_{12}^+(2)")
        nm = nm.replace("PSL7(4)", r"\PSL_7(4)").replace("POmega14+(2)", r"\mathrm{P}\Omega_{14}^+(2)").replace("PSL12(2)", r"\PSL_{12}(2)")
        nm = nm.replace("(A9\\times A9).2 diagonal", r"(\Alt(9)\times\Alt(9)).2").replace("(A9\\times A9).2^2", r"(\Alt(9)\times\Alt(9)).2^2").replace("(A9\\times A9).4", r"(\Alt(9)\times\Alt(9)).4")
        nm = nm.replace("(S9\\wr C_2)\\cap \\Alt(18)", r"(\Sym(9)\wr C_2)\cap\Alt(18)")
        nm = nm.replace("PSp4(9)", r"\PSp_4(9)").replace("PGSp4(9)", r"\mathrm{PGSp}_4(9)").replace("PGammaSp4(9)", r"\mathrm{P\Gamma Sp}_4(9)")
        nm = nm.replace("<delta phi>", r"\langle\delta\varphi\rangle").replace("<delta>", r"\langle\delta\rangle").replace("<phi>", r"\langle\varphi\rangle")
        nm = nm.replace(" = ", "=")
        if nm in ("product type", "wreath type (S1, S2 interchanged)", "not of product type"):
            continue
        nm = re.sub(r"W(\d+)", r"\\mathcal{W}_{\1}", nm)
        if nm.startswith("(") and nm.endswith(")") and "diagonal" in nm:
            nm = nm.replace(" (diagonal)", "")
        if "$" + nm + "$" not in res:
            res.append("$" + nm + "$")
    return ", ".join(res)


def main():
    systems = collections.OrderedDict()
    ident = collections.defaultdict(list)
    shape = {}
    # the systems: descriptions from logs/redescribe_known.log (full
    # automizers Aut_F(E)) where available, else from the original log;
    # the identifications from all logs
    for fn in ["reference_known_ident.log", "redescribe_known.log"]:
        fn = os.path.join(ROOT, "logs", fn)
        if not os.path.exists(fn):
            continue
        cur = None
        for line in open(fn):
            line = line.rstrip("\n")
            m = re.match(r"(Syl_3\(\w+\(?\d*\)?\)): (\d+) fusion systems", line)
            if m:
                cur = KEYS[m.group(1)]
                systems.setdefault(cur, {})
                continue
            m = re.match(r"  F(\d+): (.*)", line)
            if m and cur and "redescribe" in fn:
                systems[cur][int(m.group(1))] = m.group(2)
                continue
            if m and cur and int(m.group(1)) not in systems[cur]:
                systems[cur][int(m.group(1))] = m.group(2)
                continue
            m = re.match(r"  F_S\((.*?)\) = \[ (.*?) \]", line)
            if m:
                k = cur if cur else "a18"
                for f in re.findall(r"F(\d+)", m.group(2)):
                    if m.group(1) not in ident[(k, int(f))]:
                        ident[(k, int(f))].append(m.group(1))
    # the consolidated Alt(18) run supersedes all other Alt(18) logs (the
    # numbering of systems with identical descriptions is not stable
    # across runs)
    fn = os.path.join(ROOT, "logs", "reference_a18_all.log")
    consolidated = os.path.exists(fn) and "  F1: " in open(fn).read()
    if consolidated:
        systems["a18"] = {}
        for k in [k for k in ident if k[0] == "a18"]:
            del ident[k]
        for line in open(fn):
            line = line.rstrip("\n")
            m = re.match(r"  F(\d+): (.*)  \[(product type|wreath type \(S1, S2 interchanged\)|not of product type)\]$", line)
            if m:
                systems["a18"][int(m.group(1))] = m.group(2)
                shape[("a18", int(m.group(1)))] = m.group(3)
                continue
            m = re.match(r"F(\d+) \[(.*?)\]: ", line)
            if m:
                for nm in m.group(2).split("; "):
                    if nm and nm not in ("product type", "wreath type (S1, S2 interchanged)", "not of product type") and nm not in ident[("a18", int(m.group(1)))]:
                        ident[("a18", int(m.group(1)))].append(nm)
        # follow-up runs with the same enumeration (same numbering): their
        # Summary lines add identifications
        for extra in ["reference_a18_fix.log", "reference_a18_wreath2.log"]:
            fx = os.path.join(ROOT, "logs", extra)
            if not os.path.exists(fx) or "Summary:" not in open(fx).read():
                continue
            insummary = False
            for line in open(fx):
                if line.startswith("Summary:"):
                    insummary = True
                    continue
                m = re.match(r"F(\d+) \[(.*?)\]: ", line)
                if insummary and m:
                    for nm in m.group(2).split("; "):
                        if nm and nm not in ident[("a18", int(m.group(1)))]:
                            ident[("a18", int(m.group(1)))].append(nm)
    for key, fn in [("a18", "reference_a18_products.log"), ("psp49", "reference_psp49_ext.log")]:
        if key == "a18" and consolidated:
            continue
        fn = os.path.join(ROOT, "logs", fn)
        if not os.path.exists(fn) or key not in systems:
            continue
        for line in open(fn):
            m = re.match(r"F(\d+) \[(.*?)\]: ", line)
            if m:
                i = int(m.group(1))
                for nm in m.group(2).split("; "):
                    if nm in ("product type", "wreath type (S1, S2 interchanged)", "not of product type"):
                        shape[(key, i)] = nm
                    elif nm and nm not in ident[(key, i)]:
                        ident[(key, i)].append(nm)
    for key, fname, caption in [
            ("a18", "a18_systems.tex", r"The $47$ saturated fusion systems on $S=\Syl_3(\Alt(18))$ with $O_3(\F)=1=O^3(\F)$: $\Out_\F(S)$, the essential subgroups (superscript: number of $S$-classes) with $\Out_\F(E)$, and the identification ($\mathcal{W}_i$: the systems on $C_3\wr C_3$ of Section~\ref{sec:known}; a blank entry means no realising group is known)."),
            ("psp49", "psp49_systems.tex", r"The $25$ saturated fusion systems on $S=\Syl_3(\PSp_4(9))$ with $O_3(\F)=1=O^3(\F)$ (notation as in Table~\ref{tab:a18}; $[n]$: a group of order $n$, see the text).")]:
        if key not in systems:
            continue
        with open(os.path.join(ROOT, "tables", fname), "w") as f:
            f.write("%% generated by known_table.py\n{\\small\n\\begin{longtable}{clp{7.6cm}p{4.6cm}}\n")
            f.write("\\caption{%s}\\label{tab:%s}\\\\\n" % (caption, key))
            f.write("\\toprule\n$\\F$ & $\\Out_\\F(S)$ & essential subgroups${:}\\ \\Out_\\F(E)$ & realised by\\\\\n\\midrule\n\\endfirsthead\n")
            f.write("\\toprule\n$\\F$ & $\\Out_\\F(S)$ & essential subgroups${:}\\ \\Out_\\F(E)$ & realised by\\\\\n\\midrule\n\\endhead\n\\bottomrule\n\\endfoot\n")
            for i, desc in sorted(systems[key].items()):
                out, outdesc, ess = parse_desc(desc)
                mark = ""
                if shape.get((key, i)) == "wreath type (S1, S2 interchanged)":
                    mark = "$^{\\wr}$"
                elif shape.get((key, i)) == "not of product type":
                    mark = "$^{*}$"
                realised = texident(ident.get((key, i), []))
                if key == "psp49" and not realised:
                    # the twenty systems with E_3 essential are exotic (report, paragraph par:exoticpsp49)
                    realised = "exotic (par.~\\ref{par:exoticpsp49})"
                f.write("%d%s & $%s$ & %s & %s\\\\\n" % (i, mark, texgroup(outdesc), texesslist(key, ess), realised))
            f.write("\\end{longtable}}\n")
        print(fname, len(systems[key]), "systems;", sum(1 for i in systems[key] if ident.get((key, i))), "identified")


if __name__ == "__main__":
    main()
