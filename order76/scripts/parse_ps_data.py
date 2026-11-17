#!/usr/bin/env python3
"""Summarise a data file of Parker's repository (AllFusionSystemsFound/*):
for each group (compact pc presentation) the number of fusion systems and,
for each system, the orders of the stored essential subgroups (the number
of pc generators of E is the number of images in each hom<E -> E|...>).

usage: parse_ps_data.py p file [file ...]
"""
import re, sys, collections

def parse(text, p):
    systems = []
    # split at the definitions of S; a block S:=PCGroup(...) may be followed
    # by several systems only if S is not redefined, so track the current S
    cur = None
    pos = 0
    tokens = re.finditer(r'S\s*:=\s*PCGroup\(\\\[([^\]]*)\]\)|Autos\s*:=\s*\[\s*\]\s*;|E\s*:=\s*sub<S\|(.*?)>\s*;|hom<E -> E \|\[(.*?)\]>|FS\s*:=\s*CreateFusionSystem', text, re.S)
    autos = None
    lastE = None
    for m in tokens:
        s = m.group(0)
        if s.startswith('S'):
            cur = ' '.join(m.group(1).split())
        elif s.startswith('Autos'):
            autos = []
        elif s.startswith('E'):
            lastE = {'gens': ' '.join(m.group(2).split()), 'rank': None}
            autos.append(lastE)
        elif s.startswith('hom'):
            k = len(re.findall(r'<\s*E\.\d+\s*,', m.group(3)))
            if lastE['rank'] is None:
                lastE['rank'] = k
            elif lastE['rank'] != k:
                raise SystemExit('inconsistent rank')
        else:
            systems.append((cur, autos))
            autos = None
    return systems

def main():
    p = int(sys.argv[1])
    for f in sys.argv[2:]:
        text = open(f).read()
        systems = parse(text, p)
        groups = collections.OrderedDict()
        for code, autos in systems:
            n = int(code.split(',')[0])
            ess = sorted(p ** a['rank'] for a in autos[1:])
            groups.setdefault(code, []).append(ess)
        print('%s: %d systems on %d groups' % (f.split('/')[-1], len(systems), len(groups)))
        for code, L in groups.items():
            n = int(code.split(',')[0])
            c = collections.Counter(tuple(e) for e in L)
            print('  %d^%d [%s]: %d systems; essential orders: %s' % (p, n, code, len(L),
                  '; '.join('%s x%d' % (list(k), v) for k, v in sorted(c.items()))))

main()
