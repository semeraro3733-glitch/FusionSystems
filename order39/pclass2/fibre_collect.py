#!/usr/bin/env python3
"""Collect the survivors of Stage 1a among the fibre products (pclass2/fibre/*_groups.txt, written
by pclass2/fibre.g) into the family file data/groups/pc2fibre.txt (lines index;0;0;0;code, the format
of the family files, so that scripts/stage1b.g and scripts/stage2.g treat them as the family
"pc2fibre"), and their origins into pclass2/fibre/pc2fibre_index.txt (index;origin).  Only finished
runs (the main output ends with "# done") are taken; a group already in the family keeps its index.

usage: fibre_collect.py
"""
import os, glob
d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
fam = os.path.join(d, 'data', 'groups', 'pc2fibre.txt')
idxf = os.path.join(d, 'pclass2', 'fibre', 'pc2fibre_index.txt')
known = {}
if os.path.exists(fam):
    for line in open(fam):
        w = line.rstrip('\n').split(';')
        known[w[4]] = int(w[0])
nxt = max(known.values()) + 1 if known else 1
new = []
for g in sorted(glob.glob(os.path.join(d, 'pclass2', 'fibre', '*_groups.txt'))):
    main = g[:-len('_groups.txt')] + '.txt'
    try:
        last = open(main).read().rstrip('\n').split('\n')[-1]
    except OSError:
        continue
    if not last.startswith('# done'):
        continue
    for line in open(g):
        w = line.rstrip('\n').split(';')
        code = w[-1]
        if code in known:
            continue
        known[code] = nxt
        new.append((nxt, os.path.basename(g)[:-len('_groups.txt')] + ':' + ';'.join(w[:-1]), code))
        nxt += 1
with open(fam, 'a') as f:
    for i, origin, code in new:
        f.write('%d;0;0;0;%s\n' % (i, code))
with open(idxf, 'a') as f:
    for i, origin, code in new:
        f.write('%d;%s\n' % (i, origin))
print('%d new groups, %d in the family pc2fibre (identical codes merged)' % (len(new), len(known)))
