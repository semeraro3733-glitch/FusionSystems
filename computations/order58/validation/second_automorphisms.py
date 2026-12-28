#!/usr/bin/env python3
"""Second enumeration of the groups S of order 5^8, second way: for every class of groups T = <al> in Aut(P) the orbits of its normalizer on the T-invariant allowable subgroups.

    python3 second_automorphisms.py numbers [-j 4] [-n 20] OUT [k.i ...]      the numbers of pairs, without use of the lists; then the comparison with the lists
    python3 second_automorphisms.py entries [-j 4] [-n 20] OUT [k.i ...]      every entry of the lists: the automorphisms al are pairwise not conjugate, and the entries for every al lie in different orbits;
                                                                              the number of these orbits is the number of entries.  Together with `numbers' this proves that the lists are complete and without repetitions.
OUT      directory for the results; an earlier run in the same directory is continued.  OUT/result.txt: one line for every parent P = SmallGroup( 5^k, i ):  k.i;A;C   or   k.i;entries;different orbits
k.i ...  the parents; default: all parents of second_enumeration.txt (numbers) or of the lists (entries)
-j, -n   number of processes, number of parents for one GAP process

Files: second_automorphisms.g, second_orbits.c (compiled with gcc into OUT), the lists ../data/lists/k5, k6, k7a, k7b (.txt.xz and .al.xz).  Each of the two runs needs about 2 to 3 hours of CPU time and up to 1.4 GB of memory for a process.
Needed: GAP with the packages ANUPQ and AutPGrp (environment variable GAP, default: gap), gcc.
"""
import argparse, collections, concurrent.futures, glob, lzma, os, re, subprocess

HERE = os.path.dirname(os.path.abspath(__file__)); LISTS = os.path.join(HERE, '..', 'data', 'lists'); LARGE = ('6.38', '6.92', '6.220', '7.34289')


def lists():
    """{ 'k.i': [ [ order, index, images, [ ( size, rows ), ... ] ], ... ] }"""
    Y = collections.defaultdict(list); L = collections.defaultdict(list)
    for f in ('k5', 'k6', 'k7a', 'k7b'):
        for l in lzma.open(os.path.join(LISTS, f+'.txt.xz'), 'rt'): q = l.rstrip('\n').split(';'); Y[(q[0]+'.'+q[1], q[3], q[4])].append((q[6], q[7]))
        for l in lzma.open(os.path.join(LISTS, f+'.al.xz'), 'rt'): q = l.rstrip('\n').split(';'); L[q[0]+'.'+q[1]].append((q[2], q[3], q[4], Y.pop((q[0]+'.'+q[1], q[2], q[3]))))
    if Y: raise SystemExit('entries without automorphism: %s' % list(Y)[:3])
    return L


def gap_input(p, classes):
    k, i = p.split('.')
    return '[ %s, %s, %s ]' % (k, i, 'fail' if classes is None else '[ '+',\n'.join('[ %s, %s, "%s", [ %s ] ]' % (a[0], a[1], a[2], ', '.join('[ %s, "%s" ]' % y for y in a[3])) for a in classes)+' ]')


def run(name, ps, L):
    """Runs both programs for the parents ps: name.log (lines P;...) and name.res (lines R ...).  Returns False after an error."""
    with open(name+'.in', 'w') as f: f.write('LIST := [ '+',\n'.join(gap_input(p, L and L[p]) for p in ps)+' ];;\n')
    with open(name+'.err', 'w') as f:
        subprocess.run([os.environ.get('GAP', 'gap'), '-q', '-b', '-o', '2500m', '-c', 'INPUT := "%s.in"; OUTPUT := "%s.job";' % (name, name), os.path.join(HERE, 'second_automorphisms.g')], stdin=subprocess.DEVNULL, stdout=f, stderr=subprocess.STDOUT)
    t = open(name+'.err', errors='replace').read().split('\n'); lines = [l for l in t if l.startswith('P;')]
    if 'END' not in t or len(lines) != len(ps): return False
    with open(name+'.job') as fi, open(name+'.new', 'w') as fo: r = subprocess.run([os.path.join(os.path.dirname(name), 'second_orbits'), '2000000000'], stdin=fi, stdout=fo)
    if r.returncode or len([l for l in open(name+'.new') if l.startswith('R ')]) != sum(int(l.split(';')[7]) for l in lines): return False
    open(name+'.log', 'w').write('\n'.join(lines)+'\n'); os.rename(name+'.new', name+'.res'); [os.remove(name+x) for x in ('.in', '.err', '.job')]; return True


def block(args):
    name, ps, L = args
    if os.path.exists(name+'.res') or run(name, ps, L): return
    for p in ps if len(ps) > 1 else []:                 # an error: again, parent by parent
        q = name+'_'+p.replace('.', '_')
        if not os.path.exists(q+'.res'): run(q, [p], L)


if __name__ == '__main__':
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); a.add_argument('what', choices=('numbers', 'entries')); a.add_argument('-j', type=int, default=4); a.add_argument('-n', type=int, default=20)
    a.add_argument('out'); a.add_argument('parent', nargs='*'); a = a.parse_args(); out = os.path.abspath(a.out); os.makedirs(out, exist_ok=True); L = lists()
    subprocess.run(['gcc', '-O2', '-o', out+'/second_orbits', os.path.join(HERE, 'second_orbits.c')], check=True)
    ps = a.parent or ([l.split(';')[0] for l in open(os.path.join(HERE, 'second_enumeration.txt')) if re.match(r'\d\.\d+;', l)] if a.what == 'numbers' else sorted(L, key=lambda p: tuple(int(x) for x in p.split('.'))))
    single = [p for p in ps if p in LARGE or a.what == 'entries' and sum(len(c[3]) for c in L[p]) > 500]; rest = [p for p in ps if p not in single]
    todo = [(out+'/'+p.replace('.', '_'), [p]) for p in single]+[('%s/%d_%d_%d' % (out, len(rest), a.n, j), rest[j:j+a.n]) for j in range(0, len(rest), a.n)]
    with concurrent.futures.ThreadPoolExecutor(a.j) as ex: list(ex.map(block, [t+(L if a.what == 'entries' else None,) for t in todo]))
    P = {}; R = collections.defaultdict(lambda: [0]*8); wrong = []
    for f in glob.glob(out+'/*.log'):
        for l in open(f): q = l.rstrip('\n').split(';'); P[q[1]+'.'+q[2]] = [int(x) for x in q[3:]]
    for f in glob.glob(out+'/*.res'):
        for l in open(f):
            q = l.split(); p = '.'.join(q[1].split('.')[:2]); v = [int(x) for x in q[2:]]; r = R[p]; r[0 if q[1].split('.')[2] == 'A' else 1] += v[1]
            for j, x in enumerate(v[2:]+[v[0]]): r[2+j] += x                    # r = [ A, C, entries, different orbits, bad, wrong size, subspaces ]
            if a.what == 'entries' and (v[1] != v[2] or v[2] != v[3] or v[4] or v[5]): wrong.append(l.strip())
    print('parents done:', len([p for p in ps if p in P]), 'of', len(ps), '; not done:', [p for p in ps if p not in P][:10], '; subspaces:', sum(r[6] for r in R.values()))
    number = {p: [sum(len(c[3]) for c in L.get(p, []) if c[0] == o) for o in '42'] for p in P}
    print('pairs A and C:', sum(r[0] for r in R.values()), sum(r[1] for r in R.values()), '; parents with other numbers than in the lists:', [p for p in P if R[p][:2] != number[p]][:20])
    if a.what == 'entries': print('entries:', sum(r[2] for r in R.values()), '; different orbits:', sum(r[3] for r in R.values()), '; pairs of conjugate groups <al>:', sum(v[5] for v in P.values()), '; groups <al> with an error:', len(wrong), wrong[:5])
    with open(out+'/result.txt', 'w') as f:
        for p in sorted(P, key=lambda p: tuple(int(x) for x in p.split('.'))): f.write('%s;%d;%d\n' % ((p,)+tuple(R[p][:2] if a.what == 'numbers' else R[p][2:4])))
