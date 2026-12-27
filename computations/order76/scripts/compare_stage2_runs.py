#!/usr/bin/env python3
"""Compare the Stage 2 results of two runs (two directories with
logs/stage2_<id>_result.log, or data/stage2.txt in the first one) for the
given library numbers: the numbers of systems and the multisets of their
signatures ( |Out_F(S)|, and for every F-class of essential subgroups the
type of E, the number of S-classes and |Out_F(E)| ).  The structure
descriptions of the groups are not compared (they depend on the
generators).

usage: compare_stage2_runs.py DIR1 DIR2 id1 [id2 ...]
"""
import os, re, sys

def result_line(d, gid):
    f = os.path.join(d, 'logs', 'stage2_%s_result.log' % gid)
    if os.path.exists(f):
        return open(f).read().strip()
    for line in open(os.path.join(d, 'data', 'stage2.txt')):
        if line.startswith(gid + ';'):
            return line.strip()
    return None

def signatures(line):
    w = line.split(';', 3)
    if int(w[1]) == 0:
        return []
    sigs = []
    for desc in w[3].split(' | '):
        if desc.endswith(';INCOMPLETE'):
            desc = desc[:-len(';INCOMPLETE')]
        m = re.match(r'\|Out_F\(S\)\| = (\d+) \((.*?)\); essentials: (.*)$', desc)
        ess = []
        for e in re.sub(r' \{.*\}$', '', m.group(3)).split('; '):
            k = re.match(r'\s*(.*?) \[(\d+) S-class\(es\), N:E=(\d+), Out_F\(E\) = (.*) of order (\d+)\]\s*$', e)
            ess.append((k.group(1), int(k.group(2)), int(k.group(5))))
        sigs.append((int(m.group(1)), tuple(sorted(ess))))
    return sorted(sigs)

def main():
    d1, d2 = sys.argv[1], sys.argv[2]
    ok = True
    for gid in sys.argv[3:]:
        a, b = result_line(d1, gid), result_line(d2, gid)
        if a is None or b is None:
            print('%s: missing result' % gid); ok = False; continue
        sa, sb = signatures(a), signatures(b)
        same = sa == sb
        ok = ok and same
        print('SmallGroup(7^6,%s): %d and %d systems, signatures equal: %s' % (gid, len(sa), len(sb), same))
    print('all equal: %s' % ok)

main()
