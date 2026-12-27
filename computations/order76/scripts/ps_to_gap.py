#!/usr/bin/env python3
"""Convert a data file of Parker's repository (AllFusionSystemsFound/*, MAGMA
input) into a GAP-readable list of records

  rec( code := [ compact presentation of S ],
       autos := [ rec( gens := [ words in the generators of S ],
                       homs := [ [ words in the pc generators of E ] ] ) ] )

(the first entry of autos is Aut_F(S), the others the automizers of the
essential subgroups).  A word is a list [ [ i, e ], ... ] for the product of
the powers X.i^e.

usage: ps_to_gap.py NAME infile outfile
"""
import re, sys

def word(s):
    s = s.strip()
    if s.startswith('Id(') or s == '':
        return []
    res = []
    for f in s.split('*'):
        f = f.strip()
        m = re.fullmatch(r'[A-Za-z]+\.(\d+)(?:\s*\^\s*(-?\d+))?', f)
        if not m:
            raise SystemExit('cannot parse the word %r' % s)
        res.append([int(m.group(1)), int(m.group(2) or 1)])
    return res

def main():
    name, infile, outfile = sys.argv[1:4]
    text = open(infile).read()
    tokens = re.finditer(r'S\s*:=\s*PCGroup\(\\\[([^\]]*)\]\)|Autos\s*:=\s*\[\s*\]\s*;|E\s*:=\s*sub<S\|\s*\{(.*?)\}\s*>\s*;|hom<E -> E \|\[(.*?)\]>|FS\s*:=\s*CreateFusionSystem', text, re.S)
    systems = []; cur = None; autos = None; last = None
    for m in tokens:
        s = m.group(0)
        if s.startswith('S'):
            cur = [int(x) for x in m.group(1).split(',')]
        elif s.startswith('Autos'):
            autos = []
        elif s.startswith('E'):
            last = {'gens': [word(w) for w in m.group(2).split(',')], 'homs': []}
            autos.append(last)
        elif s.startswith('hom'):
            pairs = re.findall(r'<\s*E\.(\d+)\s*,\s*(.*?)\s*>', m.group(3), re.S)
            imgs = {}
            for i, w in pairs:
                imgs[int(i)] = word(' '.join(w.split()))
            k = len(imgs)
            if sorted(imgs) != list(range(1, k + 1)):
                raise SystemExit('unexpected generators in a hom')
            last['homs'].append([imgs[i] for i in range(1, k + 1)])
        else:
            systems.append({'code': cur, 'autos': autos})
            autos = None
    def g(x):
        if isinstance(x, dict):
            return 'rec( ' + ', '.join('%s := %s' % (k, g(v)) for k, v in x.items()) + ' )'
        if isinstance(x, list):
            return '[ ' + ', '.join(g(v) for v in x) + ' ]'
        return str(x)
    with open(outfile, 'w') as f:
        f.write('%s := [\n' % name)
        for s in systems:
            f.write(g(s) + ',\n')
        f.write('];\n')
    print('%s: %d systems' % (infile.split('/')[-1], len(systems)))

main()
