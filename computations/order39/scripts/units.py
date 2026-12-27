#!/usr/bin/env python3
"""The units of a large family for Stage 1a (scripts/run_units.sh).

A family r<rank>c<pclass> is the list of the immediate descendants of order 3^9 of the parents
GRPS39_CLASS_MATRIX[rank][pclass] (data/grps39_class_matrix.g), in this order, each parent's
descendants in the order of PqDescendants; the index of a group is its position in this list
(as in the family files of the smaller families).  A unit is a list of segments (parent number k,
ages a..b) with about U groups; a parent with more than U descendants is split into several units.

usage: units.py RANK PCLASS [U]      writes work/r<rank>c<pclass>/units.txt with the lines
          j;first index;number of groups;k:a-b,k:a-b,...
The parents listed in scripts/excluded_parents.txt (lines "r<rank>c<pclass> order#id reason"),
whose descendants anupq cannot compute, are left out; their index ranges stay reserved, so
that the indices of the other groups do not change.
The parents listed in scripts/late_parents.txt (same format; parents excluded first and taken up
later, e.g. r4c3 729#416 and 729#419 on 8 December 2026) get units after all the others, one
parent after the other in the order of the family, so that the numbers of the units made before
do not change; the indices of their groups are their positions in the family as for any group.
"""
import os, re, sys

def class_matrix(d):
    text = open(os.path.join(d, 'data', 'grps39_class_matrix.g')).read()
    text = re.sub(r'#.*', '', text)
    m = re.search(r'GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);', text, re.S)
    return eval(m.group(1).replace('\n', ' '))

def units(plist, U, excluded=()):
    res = []                      # (first index, count, [(k, a, b)])
    cur = []; cur_n = 0; first = 1; idx = 1
    for k, (porder, pid, nd) in enumerate(plist, start=1):
        if (porder, pid) in excluded:
            if cur:
                res.append((first, cur_n, cur)); cur = []; cur_n = 0
            idx += nd; first = idx
            continue
        a = 1
        while a <= nd:
            take = min(nd - a + 1, U - cur_n)
            cur.append((k, a, a + take - 1)); cur_n += take; a += take; idx += take
            if cur_n >= U:
                res.append((first, cur_n, cur)); first = idx; cur = []; cur_n = 0
    if cur:
        res.append((first, cur_n, cur))
    return res

def main():
    d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    r, c = int(sys.argv[1]), int(sys.argv[2])
    U = int(sys.argv[3]) if len(sys.argv) > 3 else 3000
    plist = class_matrix(d)[r - 1][c - 1]
    excluded = set()
    ex = os.path.join(d, 'scripts', 'excluded_parents.txt')
    if os.path.exists(ex):
        for line in open(ex):
            w = line.split()
            if len(w) >= 2 and w[0] == 'r%dc%d' % (r, c):
                o, i = w[1].split('#'); excluded.add((int(o), int(i)))
    late = set()
    lf = os.path.join(d, 'scripts', 'late_parents.txt')
    if os.path.exists(lf):
        for line in open(lf):
            w = line.split()
            if len(w) >= 2 and w[0] == 'r%dc%d' % (r, c):
                o, i = w[1].split('#'); late.add((int(o), int(i)))
    assert not (late & excluded)
    allp = set((x[0], x[1]) for x in plist)
    us = units(plist, U, excluded | late)
    for x in plist:
        if (x[0], x[1]) in late:
            us += units(plist, U, allp - {(x[0], x[1])})
    total = sum(x[2] for x in plist)
    nex = sum(x[2] for x in plist if (x[0], x[1]) in excluded)
    assert sum(u[1] for u in us) == total - nex
    out = os.path.join(d, 'work', 'r%dc%d' % (r, c))
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, 'units.txt'), 'w') as f:
        for j, (first, n, segs) in enumerate(us, start=1):
            f.write('%d;%d;%d;%s\n' % (j, first, n, ','.join('%d:%d-%d' % s for s in segs)))
    print('r%dc%d: %d groups, %d parents, %d units of at most %d groups; %d groups of %d excluded parents left out;'
          ' %d late parents' % (r, c, total, len(plist), len(us), U, nex, len(excluded), len(late)))

main()
