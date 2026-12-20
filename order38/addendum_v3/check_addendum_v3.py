#!/usr/bin/env python3
"""Checks of order38/addendum_v3/addendum_v3.tex, to be run after editing it:

    python3 -I order38/addendum_v3/check_addendum_v3.py

1. the rows of the tables in the file are the rows of the generated tables in
   order38/addendum_v2/tables, tables57 and tables76 (and, for SmallGroup(5^7,23224),
   of the table in order38/addendum_v2/addendum_v2.tex);
2. the numbers of fusion systems and of exotic fusion systems in Theorems 1.1, 1.2
   and 1.3 agree with the tables, group by group and in total;
3. no entry of an Example column is a question mark;
4. every citation has an entry in the bibliography and conversely;
5. if addendum_v3.pdf and pdftotext are there: the tables are printed in the order of
   their numbers.

It also reports how many optional passages (blue), queries and places for the
authors' own words are left in the file.
"""
import os
import re
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
v2 = os.path.join(here, "..", "addendum_v2")
s = open(os.path.join(here, "addendum_v3.tex")).read()

ROW = re.compile(r"^\$ ?\d+\$ &")
FILES = {
    "528387.t": ["tables/prod_528387.tex"], "528389.t": ["tables/prod_528389.tex"],
    "528391.t": ["tables/prod_528391.tex"], "528436.t": ["tables/prod_528436.tex"],
    "528438.t": ["tables/prod_528438.tex"], "528472.t": ["tables/prod_528472.tex"],
    "704128.t": ["tables/sys_704128.tex"], "704148.t": ["tables/sys_704148.tex"],
    "704154.t": ["tables/sys_704154.tex"], "798624.t": ["tables/prod_798624.tex"],
    "1387745.t": ["tables/prod_1387745.tex"], "5^7.32953t": ["tables57/prod_32953.tex"],
    "7^6.262t0": ["tables76/sys_262_factors.tex"], "7^6.262t1": ["tables76/prod_262_1.tex"],
    "7^6.262t2": ["tables76/prod_262_2.tex"], "7^6.262t3": ["tables76/prod_262_3.tex"],
    "7^6.302t": ["tables76/sys_302.tex"], "7^6.773t": ["tables76/sys_773.tex"],
    "7^6.780t": ["tables76/sys_780.tex"], "7^6.794t1": ["tables76/sys_794_1.tex"],
    "7^6.794t2": ["tables76/sys_794_2.tex"], "7^6.807t": ["tables76/sys_807.tex"],
}


def norm(l):
    """a table row without the rule at the end of the table"""
    return re.sub(r"\s*\\hline\s*$", "", l.rstrip()).rstrip()


def rows(txt):
    return [norm(l) for l in txt.split("\n") if ROW.match(l)]


def last(l):
    return re.sub(r"\\\\$", "", l).rstrip().split("&")[-1].strip()


ok = True


def report(cond, msg):
    global ok
    print(("ok    " if cond else "FAILED") + "  " + msg)
    ok = ok and cond


# the tables of the file, by label
tables = {}
for t in re.findall(r"\\begin\{table\}.*?\\end\{table\}", s, re.S):
    m = re.search(r"\\label\{([^}]*)\}", t)
    if m and rows(t):
        tables[m.group(1)] = rows(t)

# 1. the rows are those of the generated tables
bad = []
for lab, files in FILES.items():
    ref = sum((rows(open(os.path.join(v2, f)).read()) for f in files), [])
    if tables.get(lab) != ref:
        bad.append(lab)
txt = open(os.path.join(v2, "addendum_v2.tex")).read()
i = txt.index("\\label{5^7.23224t}")
ref = rows(txt[i:txt.index("\\end{table}", i)])
if tables.get("5^7.23224t") != ref:
    bad.append("5^7.23224t")
report(not bad, "rows of %d tables agree with the generated tables%s"
       % (len(FILES) + 1, "" if not bad else "; different: " + ", ".join(bad)))

# 2. the theorems
counts = dict((lab, (len(r), sum(1 for l in r if last(l) == "$-$" or "FDRV" in last(l))))
              for lab, r in tables.items())
where = {"Thmp^8": {2221: ["3^8.2221t"], 2223: ["3^8.2223t"], 2224: ["3^8.2224t"], 2225: ["3^8.2225t"],
                    2226: ["3^8.2226t"], 528387: ["528387.t"], 528389: ["528389.t"], 528391: ["528391.t"],
                    528436: ["528436.t"], 528438: ["528438.t"], 528472: ["528472.t"], 704128: ["704128.t"],
                    704148: ["704148.t"], 704154: ["704154.t"], 798624: ["798624.t"], 1387745: ["1387745.t"]},
         "Thmp^7": {1287: ["5^7.1287t"], 23224: ["5^7.23224t"], 32953: ["5^7.32953t"]},
         "Thmp^6": {262: ["7^6.262t1", "7^6.262t2", "7^6.262t3"], 302: ["7^6.302t"], 773: ["7^6.773t"],
                    780: ["7^6.780t"], 794: ["7^6.794t1", "7^6.794t2"], 807: ["7^6.807t"]}}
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
            good = good and got == (sfs, exo)
        else:       # the six groups M' and M_f of order 5^7, one fusion system each
            good = good and thm == "Thmp^7" and (sfs, exo) == (1, 1)
    good = good and (n, e) == totals[thm]
    good = good and "the $%d$ saturated fusion systems" % n in body and "$%d$ are exotic" % e in body
    good = good and "$%d$ are fusion systems of finite groups" % (n - e) in body
    report(good, "Theorem with label %s: %d fusion systems, %d exotic" % (thm, n, e))
report(counts.get("5^7.1297t") == (6, 6), "the six groups M' and M_f")

# 3. no question marks
q = [lab for lab, r in tables.items() if any("?" in last(l) for l in r)]
report(not q, "no question mark in an Example column")

# 4. citations
keys = set()
for m in re.finditer(r"\\cite(?:\[[^\]]*\])?\{([^}]*)\}", s):
    keys.update(k.strip() for k in m.group(1).split(","))
bib = set(re.findall(r"\\bibitem\[[^\]]*\]\{([^}]*)\}", s))
report(keys == bib, "citations and bibliography: %d entries%s" % (len(bib), "" if keys == bib else
       "; not in the bibliography: %s; not cited: %s" % (sorted(keys - bib), sorted(bib - keys))))

# 5. order of the tables in the PDF
pdf = os.path.join(here, "addendum_v3.pdf")
try:
    t = subprocess.run(["pdftotext", "-layout", pdf, "-"], capture_output=True, text=True, check=True).stdout
    nums = [int(m.group(1)) for m in re.finditer(r"^\s*Table (\d+)\. (?:Saturated|The )", t, re.M)]
    report(nums == list(range(1, len(nums) + 1)), "the %d tables of the PDF are printed in order" % len(nums))
except (OSError, subprocess.CalledProcessError):
    print("skipped  order of the tables in the PDF (no pdftotext or no PDF)")

body = "\n".join(l for l in s.split("\n") if not l.startswith("%"))
print()
print("left to do in the file: %d passages in blue, of which %d queries, %d [check] marks and %d places for your words"
      % (body.count("\\blue{\\textbf{"), body.count("[Query"), body.count("[check"), body.count("[Your words")))
sys.exit(0 if ok else 1)
