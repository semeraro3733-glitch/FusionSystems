# Scan Stage 1a survivor lines for candidates E elementary abelian of rank 5 or 6 with Aut_S(E) of type 3^2
# (the cases where Stage 2 takes the automizer candidates from the GL_5(3)/GL_6(3) tables).
#   usage: python3 -I scan1a.py FILE...   (plain or .gz Stage 1a record files; prints one line per group)
import sys, gzip, re
GL = {5: 475566474240, 6: 84129611558952960}
pat = re.compile(r'\[(\d+),(\d+),([^,\]]+),(true|false),(true|false),(\d+),(\d+)\]')
for fn in sys.argv[1:]:
    op = gzip.open if fn.endswith('.gz') else open
    try:
        f = op(fn, 'rt', errors='replace')
        for line in f:
            p = line.rstrip('\n').split(';')
            if len(p) < 4 or p[1] != 'survive':
                continue
            hits = []
            for m in pat.finditer(line):
                order, idx, typ, ab, nor, d, aut = m.groups()
                order, idx, d, aut = int(order), int(idx), int(d), int(aut)
                for n in (5, 6):
                    if order == 3**n and aut == GL[n] and typ == '3^2':
                        hits.append('%d:%s:%s:%s' % (n, idx, ab, nor))
            if hits:
                print(fn, p[0], ' '.join(hits))
        f.close()
    except Exception as e:
        print('ERROR', fn, e, file=sys.stderr)
