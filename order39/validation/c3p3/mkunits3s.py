#!/usr/bin/env python3
# Units of the family p3 (9 December 2026, as ../c3gen/mkunits9s.py for p9): the groups S of order 3^9, 3-class 3 and
# |P_2(S)| = 3 that the tier-1 filter of this directory leaves over (the residual U of enum3, res3x_6561_<PID>.txt, one
# U per isomorphism class), for Stage 1a (run3s.sh, stage3.g) and then Stage 1b/2 (scripts/helper_follow.sh p3).
# A parent is taken once its enum3 run is finished (COUNT OK, log unchanged for 5 minutes) and its data file has the
# header line "H3" of cand3.g.
# units3s_manifest.txt, append-only: "<unit>;<PID>;<first line>;<last line>;<offset>;<sha256 of the residual file>".
# The index of a group in the family is offset + its line number in res3x_6561_<PID>.txt, so the indices of all
# parents form one range 1, 2, ... in the order of the manifest.  Units have at most SIZE lines and one parent each.
#   usage: python3 validation/c3p3/mkunits3s.py [--dry]
import glob
import hashlib
import os
import sys
import time

C3 = os.path.dirname(os.path.abspath(__file__))
MAN = os.path.join(C3, 'units3s_manifest.txt')
SIZE = 3000
EXCL = set()


def hasheader(dat):
    with open(dat) as f:
        for line in f:
            if line.startswith('H3 '):
                return True
    return False


def main():
    dry = '--dry' in sys.argv
    man = []
    if os.path.exists(MAN):
        with open(MAN) as f:
            man = [l.rstrip('\n').split(';') for l in f if l.strip() and not l.startswith('#')]
    have = set(int(w[1]) for w in man)
    nextunit = max([int(w[0]) for w in man], default=0) + 1
    nextidx = max([int(w[4]) + int(w[3]) for w in man], default=0) + 1
    now = time.time()
    add = []
    for e in sorted(glob.glob(os.path.join(C3, 'enum3x_6561_*.log')), key=lambda s: int(s.split('_')[-1][:-4])):
        pid = int(e.split('_')[-1][:-4])
        if pid in have or pid in EXCL:
            continue
        with open(e) as f:
            if 'COUNT OK' not in f.read():
                continue
        if now - os.path.getmtime(e) < 300:
            continue
        r = os.path.join(C3, 'res3x_6561_%d.txt' % pid)
        d = os.path.join(C3, 'cand3x_6561_%d.dat' % pid)
        if not (os.path.exists(r) and os.path.exists(d)) or not hasheader(d):
            continue
        with open(r) as f:
            lines = [l for l in f if l.strip()]
        n = len(lines)
        if n == 0:
            continue
        if any(not l.startswith('R ') for l in lines):
            print('6561#%d: a line of the residual file does not start with "R ": left out' % pid)
            continue
        with open(r, 'rb') as f:
            sha = hashlib.sha256(f.read()).hexdigest()
        off = nextidx - 1
        for first in range(1, n + 1, SIZE):
            last = min(n, first + SIZE - 1)
            add.append('%d;%d;%d;%d;%d;%s' % (nextunit, pid, first, last, off, sha))
            nextunit += 1
        nextidx += n
    for a in add:
        print(a)
    if not dry and add:
        with open(MAN, 'a') as f:
            for a in add:
                f.write(a + '\n')
    print('%d new units, %d groups in the family so far' % (len(add), nextidx - 1))


if __name__ == '__main__':
    main()
