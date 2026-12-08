#!/usr/bin/env python3
# Reduced pipeline units for the families q469, q453, q440 (notes.md, section "Aut(S) a 3-group"; 8 December 2026).
# For each line "<idx> <36 digits of P> <mask> <node> <orbit size mod T>" of units<PID>/u<i>.txt.gz the ladder
# predicts |Aut(S)|_{3'} = (|Stab(node)|)_{3'} / (orbit size mod T)_{3'} (aut/nodeorders<PID>.txt; checked against
# autpgrp for every group by aut39.g, aut/<PID>_u<i>.txt).  A group stays when the prediction is > 1 (Aut(S) not a
# 3-group), or, for #453, when its mask has the M1 bit 4 (not covered by the lemmas).  The lines that stay, unchanged
# (original idx), go to units<PID>p/u<j>.txt.gz, N per unit, with manifest.txt "j;first idx;last idx;lines;sha256 of
# the uncompressed unit" (first/last: the smallest and largest idx in the unit).
#   usage: python3 pred39.py PID [N]        (writes units<PID>p/ and prints the counts)
import gzip, hashlib, os, sys
from fractions import Fraction
PID = int(sys.argv[1]); N = int(sys.argv[2]) if len(sys.argv) > 2 else 500
here = os.path.dirname(os.path.abspath(__file__))
def p3(n):
    while n % 3 == 0:
        n //= 3
    return n
ordS = {}
for l in open(os.path.join(here, 'aut', 'nodeorders%d.txt' % PID)):
    w = l.split()
    if len(w) >= 2:
        ordS[int(w[0])] = int(w[1])
units = [l.split(';')[0] for l in open(os.path.join(here, 'units%d' % PID, 'manifest.txt')) if l.strip()]
keep = []; tot = 0; n3 = 0; nbit4 = 0
for u in units:
    for l in gzip.open(os.path.join(here, 'units%d' % PID, 'u%s.txt.gz' % u), 'rt'):
        w = l.split()
        if len(w) < 5:
            continue
        tot += 1
        pred = Fraction(p3(ordS[int(w[3])]), p3(int(w[4])))
        if pred.denominator != 1:
            sys.exit('non-integral prediction: ' + l)
        if pred > 1:
            keep.append(l if l.endswith('\n') else l + '\n')
        elif PID == 453 and int(w[2]) & 4:
            keep.append(l if l.endswith('\n') else l + '\n'); nbit4 += 1
        else:
            n3 += 1
out = os.path.join(here, 'units%dp' % PID)
os.makedirs(out, exist_ok=True)
man = []
for j in range(0, len(keep), N):
    part = keep[j:j + N]; k = j // N + 1
    data = ''.join(part).encode()
    with gzip.GzipFile(os.path.join(out, 'u%d.txt.gz' % k), 'wb', compresslevel=9, mtime=0) as f:
        f.write(data)
    ids = [int(x.split()[0]) for x in part]
    man.append('%d;%d;%d;%d;%s\n' % (k, min(ids), max(ids), len(part), hashlib.sha256(data).hexdigest()))
open(os.path.join(out, 'manifest.txt'), 'w').write(''.join(man))
print('%d: %d groups, %d excluded (Aut(S) a 3-group), %d stay (%d with prediction > 1, %d by the M1 bit 4), %d units'
      % (PID, tot, n3, len(keep), len(keep) - nbit4, nbit4, len(man)))
