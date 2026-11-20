#!/usr/bin/env python3
# For a helper session: the input of audit_helper.g, i.e. label;code for the Stage 1b survivors of a family with a
# non-elementary-abelian candidate of index >= 9 (Stage 1b lines in data/stage1b/<family>*.txt, codes in
# data/stage1a/<family>/u*_codes.txt).   usage: python3 validation/radical_lift/audit_input.py r4c4 > audit_in.txt
import sys, os, re, glob
fam = sys.argv[1]
pat = re.compile(r'\[(\d+),(\d+),(true|false),(true|false),(\d+),(\d+)\]')
idx = set()
for path in glob.glob('data/stage1b/%s*.txt' % fam):
    for line in open(path):
        w = line.strip().split(';')
        if len(w) > 1 and w[1] == 'survive' and any(c[2] == 'false' and int(c[1]) >= 9 for c in pat.findall(line)):
            idx.add(w[0])
codes = {}
for path in glob.glob('data/stage1a/%s/u*_codes.txt' % fam):
    for line in open(path):
        w = line.strip().split(';')
        if len(w) >= 5 and w[0] in idx: codes[w[0]] = w[-1]
for i in sorted(idx, key=int):
    if i in codes: print('%s.%s;%s' % (fam, i, codes[i]))
    else: sys.stderr.write('no code for %s.%s\n' % (fam, i))
