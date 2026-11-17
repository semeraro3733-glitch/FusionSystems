#!/usr/bin/env python3
"""The groups with fusion systems and the numbers of systems by |Out_F(S)|,
from data/stage2.txt (for the table in README.md).

usage: result_table.py [DIR]
"""
import os, re, sys, collections

def main():
    d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    total = 0; groups = 0; zero = 0; n = 0
    for line in open(os.path.join(d, 'data', 'stage2.txt')):
        w = line.rstrip('\n').split(';', 3)
        n += 1
        k = int(w[1])
        if k == 0:
            zero += 1
            continue
        groups += 1; total += k
        c = collections.Counter(int(x) for x in re.findall(r'\|Out_F\(S\)\| = (\d+)', w[3]))
        print('%s: %d systems; |Out_F(S)|: %s' % (w[0], k, ', '.join('%d (x%d)' % (o, m) if m > 1 else str(o) for o, m in sorted(c.items()))))
    print('%d groups in data/stage2.txt, %d without systems, %d with systems, %d systems' % (n, zero, groups, total))

main()
