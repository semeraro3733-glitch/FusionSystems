#!/usr/bin/env python3
"""Are the fusion systems in a file results/<folder>/<group>.g pairwise not isomorphic?

    python3 results/build/pairwise/pairwise.py [-j 4] [folder or folder/group ...]     runs the GAP programs of this directory for these files (default: 5_8 7_7) and writes pairwise.txt
    python3 results/build/pairwise/pairwise.py table [folder or folder/group ...]      only evaluates the outputs of an earlier run (in the directory out)

Steps 1 and 2:  invariants.g for all systems of the file.     Step 3:  invariants.g with STEP3 for the systems which have the same invariants of step 2 as another system.
Step 4:  isomorphism.g for the pairs with the same invariants of step 3.     The invariants are described in invariants.g.  All systems of a file are treated by one GAP process in each step.
The program classes_10120.g is an independent proof for the only group which needs step 4.  5_8 and 7_7 need about 40 minutes of CPU time.
"""
import collections, concurrent.futures, itertools, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__)); RESULTS = os.path.join(HERE, '..', '..'); OUT = os.path.join(HERE, 'out')


def gap(program, commands, output):
    """Runs a GAP program and writes its output lines X;... to the file `output'."""
    r = subprocess.run([os.environ.get('GAP', 'gap'), '-q', '-b', '-o', '3g', '-l', ';../../../gap', '-c', commands, program], cwd=HERE, stdin=subprocess.DEVNULL, capture_output=True, text=True, errors='replace')
    lines = [l for l in r.stdout.splitlines() if l[:2] in ('H;', 'V;', 'I;', 'J;') or l.startswith('END;')]
    if not lines or not lines[-1].startswith('END;'):
        raise SystemExit('GAP stopped early: ' + program + ' ' + commands + '\n' + r.stdout[-1500:] + r.stderr[-1500:])
    with open(os.path.join(OUT, output), 'w') as f:
        f.write('\n'.join(lines) + '\n')


def read(output):
    path = os.path.join(OUT, output)
    return [l.rstrip('\n').split(';') for l in open(path)] if os.path.exists(path) else []


def same(values):
    """The lists of systems with the same value, for a dictionary system -> value (only lists with at least two systems)."""
    c = collections.defaultdict(list)
    for j in sorted(values):
        c[values[j]].append(j)
    return [l for l in c.values() if len(l) > 1]


def pairs(lists):
    return sorted(p for l in lists for p in itertools.combinations(l, 2))


def invariants(folder, name):
    """h1, h2 and (after step 3) h3 for the systems of a file, from the outputs."""
    a, b = read(f'{folder}_{name}.12.out'), read(f'{folder}_{name}.3.out')
    v = {int(x[3]): x for x in a if x[0] == 'V'}; w = {int(x[3]): x for x in b if x[0] == 'V'}
    head = [x for x in a + b if x[0] == 'H']
    if sorted(v) != list(range(1, int(head[0][3]) + 1)):
        raise SystemExit(f'{folder}/{name}: the output is not complete')
    if len({tuple(x[1:6]) for x in head}) != 1 or any(w[j][5:7] != v[j][5:7] for j in w):
        raise SystemExit(f'{folder}/{name}: the outputs of steps 1, 2 and of step 3 do not agree')
    bad = [j for x in (v, w) for j in x if x[j][8] != 'ok']
    if bad:
        raise SystemExit(f'{folder}/{name}: a check failed for the systems {bad}')
    h1 = {j: x[5] for j, x in v.items()}; h2 = {j: (x[5], x[6]) for j, x in v.items()}
    h3 = {j: h2[j] + ((w[j][7],) if j in w else ()) for j in v}
    return h1, h2, h3, sum(int(x[9]) for y in (v, w) for x in y.values()) // 1000


def work(folder, name):
    for step in ('12', '3', '4'):
        if os.path.exists(os.path.join(OUT, f'{folder}_{name}.{step}.out')):
            os.remove(os.path.join(OUT, f'{folder}_{name}.{step}.out'))
    where = f'DIR := "{folder}"; NAME := "{name}";'
    gap('invariants.g', where, f'{folder}_{name}.12.out')
    left = sorted(j for l in same(invariants(folder, name)[1]) for j in l)
    if left:
        gap('invariants.g', f'{where} STEP3 := true; LIST := {left};', f'{folder}_{name}.3.out')
        left = pairs(same(invariants(folder, name)[2]))
        if left:
            gap('isomorphism.g', f'{where} PAIRS := {[list(p) for p in left]};', f'{folder}_{name}.4.out')
    print('finished:', folder + '/' + name, flush=True)


def table(files):
    text = ['# Written by pairwise.py.  For each file results/<folder>/<group>.g: the number of fusion systems, the number of pairs, and the number of pairs which are not yet separated',
            '# by the invariants of step 1 (orders), of steps 1 and 2 (action of Out_F(S)), of steps 1 to 3 (modules, pairs of essential subgroups), and the number of isomorphic pairs (step 4: IsomorphismFusionSystems).',
            '%-24s %7s %8s %7s %7s %7s %11s %8s' % ('file', 'systems', 'pairs', 'step 1', 'step 2', 'step 3', 'isomorphic', 'seconds')]
    total = [0] * 7; last = []
    for folder, name in files:
        h1, h2, h3, sec = invariants(folder, name); open3 = pairs(same(h3)); d = read(f'{folder}_{name}.4.out')
        iso = {(int(x[3]), int(x[4])): x[5] for x in d if x[0] == 'I'}; last += [x for x in d if x[0] in 'IJ']
        if sorted(iso) != open3 or not set(iso.values()) <= {'true', 'false'} or any(x[4] != 'true' for x in d if x[0] == 'J'):
            raise SystemExit(f'{folder}/{name}: step 4 is not complete, or its control failed')
        row = [len(h1), len(h1) * (len(h1) - 1) // 2, len(pairs(same(h1))), len(pairs(same(h2))), len(open3), sum(v == 'true' for v in iso.values()), sec]
        total = [a + b for a, b in zip(total, row)]; text.append('%-24s %7d %8d %7d %7d %7d %11d %8d' % (folder + '/' + name, *row))
    text.append('%-24s %7d %8d %7d %7d %7d %11d %8d' % ('all', *total))
    if last:
        text += ['# step 4:  I;folder;group;i;j;are the systems i and j isomorphic?;ms       J;folder;group;i;is the system i isomorphic to its image under a random automorphism of S? (control);ms']
        text += [';'.join(x) for x in last]
    return '\n'.join(text) + '\n'


def main(args):
    jobs = 1; only_table = 'table' in args; args = [a for a in args if a != 'table']
    if '-j' in args:
        i = args.index('-j'); jobs = int(args[i + 1]); del args[i:i + 2]
    files = []
    for a in args or ['5_8', '7_7']:
        folder, _, name = a.partition('/')
        names = [name] if name else [f[:-2] for f in os.listdir(os.path.join(RESULTS, folder)) if f.endswith('.g')]
        files += [(folder, n) for n in sorted(names, key=lambda n: (len(n), n))]
    if not only_table:
        os.makedirs(OUT, exist_ok=True)
        size = lambda f: -os.path.getsize(os.path.join(RESULTS, f[0], f[1] + '.g'))      # the large files first
        with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
            list(pool.map(lambda f: work(*f), sorted(files, key=size)))
    text = table(files); print(text, end='')
    if not args:
        with open(os.path.join(HERE, 'pairwise.txt'), 'w') as f:
            f.write(text)


if __name__ == '__main__':
    main(sys.argv[1:])
