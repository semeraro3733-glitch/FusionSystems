#!/usr/bin/env python3
"""Collect the survivors of Stage 1a among the fibre products (pclass2/fibre/*_groups.txt, written
by pclass2/fibre.g) into the family file data/groups/pc2fibre.txt (lines index;0;0;0;code, the format
of the family files, so that scripts/stage1b.g and scripts/stage2.g treat them as the family
"pc2fibre"), and their origins into pclass2/fibre/pc2fibre_index.txt (index;origin).  Only finished
runs (the main output ends with "# done") are taken; a group already in the family keeps its index.

Lemma 10 of notes.md: for n = 2 only P = SmallGroup(27, 3) with eps = 1, and for a = 2 only
P = SmallGroup(729, 469), are needed.  Survivors of the other fibre products (computed before the
lemma) are not collected, and those already in the family are listed in
pclass2/fibre/pc2fibre_excluded.txt (index;origin), which run_pc2fibre.sh skips.

usage: fibre_collect.py
"""
import os, glob

def excluded(w):
    """the fibre products not needed by Lemma 10 (w: the fields of a line of a *_groups.txt file)"""
    if w[0] == '2':
        return w[1] != '3' or w[2].split(':')[2] != '1'
    if w[0] == 'a2':
        return w[1] != '469'
    return False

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
        if code in known or excluded(w):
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
# the groups of the family which are not needed by Lemma 10 (from their origins)
ex = []
for line in open(idxf):
    i, origin = line.rstrip('\n').split(';', 1)
    if excluded(origin.split(':', 1)[1].split(';')):
        ex.append('%s;%s' % (i, origin))
with open(os.path.join(d, 'pclass2', 'fibre', 'pc2fibre_excluded.txt'), 'w') as f:
    f.write(''.join(l + '\n' for l in ex))
print('%d new groups, %d in the family pc2fibre (identical codes merged), %d of them not needed (Lemma 10)' % (len(new), len(known), len(ex)))
