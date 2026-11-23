#!/usr/bin/env python3
"""The groups of a family rejected by rule (R3a) which have not been checked yet
by scripts/r3a_check.g (is the single candidate characteristic in S?).

usage: python3 -I scripts/r3a_scan.py <family> <r> <c> <job1a.g> <job2.g>

Sources (in the checkout):
  Stage 1a: the lines "<idx>;reject;a single candidate essential subgroup, normal in S;<ms>" of the
            finished units, data/stage1a/<family>/u*.txt.gz (and data/stage1a/<family>_part*.txt,
            data/stage1a/<family>.txt for families run in one piece);
  Stage 2:  the logs logs/stage2_<family>.<idx>.log of groups rejected at the start of Stage 2 by
            (R3a) after the filters ("... a single candidate is left, normal in S (R3a)") or by
            Stage 1a itself ("# Stage 1a rejects the group: a single candidate ...").
Results already present in validation/r3a_char/<family>_1a.txt and <family>_2.txt are skipped.
Writes the GAP jobs (FS39_R3aCheckFamily for Stage 1a, FS39_R3aCheckNamed for Stage 2) and prints
the numbers of groups.
"""
import glob, gzip, os, re, sys

fam, r, c, job1, job2 = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4], sys.argv[5]
R3A_1A = "a single candidate essential subgroup, normal in S"
R3A_F = "a single candidate is left, normal in S (R3a)"

def checked(path):
    s = set()
    if os.path.exists(path):
        for line in open(path):
            w = line.split(";")
            if len(w) > 2 and w[0].isdigit() and w[1] != "error":
                s.add(int(w[0]))
    return s

def lines_of(path):
    op = gzip.open if path.endswith(".gz") else open
    with op(path, "rt") as f:
        for line in f:
            yield line.rstrip("\n")

out1 = "validation/r3a_char/%s_1a.txt" % fam
out2 = "validation/r3a_char/%s_2.txt" % fam
files = sorted(glob.glob("data/stage1a/%s/u*.txt.gz" % fam)) + sorted(glob.glob("data/stage1a/%s_part*.txt" % fam))
if os.path.exists("data/stage1a/%s.txt" % fam):
    files.append("data/stage1a/%s.txt" % fam)
s1 = set()
for f in files:
    for line in lines_of(f):
        w = line.split(";")
        if len(w) > 2 and w[0].isdigit() and w[1] == "reject" and R3A_1A in line:
            s1.add(int(w[0]))
s2 = set()
for f in glob.glob("logs/stage2_%s.*.log" % fam):
    m = re.match(r"logs/stage2_%s\.(\d+)\.log$" % re.escape(fam), f)
    if not m:
        continue
    txt = open(f, errors="replace").read()
    if R3A_F in txt or "# Stage 1a rejects the group: a single candidate" in txt:
        s2.add(int(m.group(1)))
n1, n2 = len(s1), len(s2)
s1 -= checked(out1)
s2 -= checked(out2)
os.makedirs("validation/r3a_char", exist_ok=True)
with open(job1, "w") as f:
    if s1:
        f.write('FS39_R3aCheckFamily( %d, %d, [ %s ], "%s" );\n' % (r, c, ", ".join(map(str, sorted(s1))), out1))
    f.write("QUIT;\n")
with open(job2, "w") as f:
    if s2:
        f.write('FS39_R3aCheckNamed( [ %d, %d ], [ %s ], "%s" );\n' % (r, c, ", ".join(map(str, sorted(s2))), out2))
    f.write("QUIT;\n")
print("%s: (R3a) in Stage 1a %d groups (%d to check), at the start of Stage 2 %d groups (%d to check)" % (fam, n1, len(s1), n2, len(s2)))
