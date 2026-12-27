#!/usr/bin/env python3
"""Spot check of the units reported by the helper sessions (HELPERS.md), which have no files here.
For one random reported unit per family (not checked before), Stage 1a of K random groups of the
unit and of K of its survivors is computed again here (scripts/unit1a.g, FS39_RunUnit), and a
group must survive if and only if the A record of the unit lists it.  (The hash h1a of the A
record covers the whole unit and would need all of its groups.)  Writes logs/verify_reported.txt.

usage: verify_reported.py [K] [FAMILY ...]      (default K = 3, all families with helper records)
"""
import os, re, sys, glob, random, subprocess, tempfile, time

d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
args = sys.argv[1:]
K = int(args[0]) if args and args[0].isdigit() else 3
fams = [a for a in args if not a.isdigit()]
if not fams:
    fams = sorted(os.path.basename(f)[:-4] for f in glob.glob(os.path.join(d, 'data', 'helpers', 'r*c*.txt'))
                  if re.match(r'r\d+c\d+\.txt$', os.path.basename(f)))
vf = os.path.join(d, 'logs', 'verify_reported.txt')
checked = set()
if os.path.exists(vf):
    for line in open(vf):
        m = re.match(r'(r\d+c\d+) u(\d+):', line)
        if m: checked.add((m.group(1), int(m.group(2))))
rng = random.Random(int(time.time()))
for fam in fams:
    r, c = map(int, re.match(r'r(\d+)c(\d+)$', fam).groups())
    arec = {}
    for line in open(os.path.join(d, 'data', 'helpers', fam + '.txt')):
        w = line.split()
        if w and w[0] == 'A':
            arec[int(w[1])] = w
    todo = [j for j in arec if (fam, j) not in checked
            and not os.path.exists(os.path.join(d, 'data', 'stage1a', fam, 'u%d.txt.gz' % j))]
    if not todo:
        print(fam, 'no reported unit left to check'); continue
    j = rng.choice(sorted(todo))
    w = arec[j]
    surv = set() if w[6] == '-' else set(int(x) for x in w[6].split(','))
    # the groups of unit j: index -> (parent k, age)
    unit = None
    for line in open(os.path.join(d, 'data', 'stage1a', fam + '_units.txt')):
        x = line.rstrip('\n').split(';')
        if int(x[0].split(':')[0]) == j:
            unit = x; break
    if unit is None:
        print(fam, 'u%d' % j, 'not in the unit list'); continue
    first = int(unit[1]); groups = []
    for seg in unit[3].split(','):
        k, ab = seg.split(':'); a, b = map(int, ab.split('-'))
        groups += [(int(k), age) for age in range(a, b + 1)]
    if len(groups) != int(unit[2]) or len(groups) != int(w[2]):
        print(fam, 'u%d' % j, 'size mismatch', len(groups), unit[2], w[2]); continue
    sample = rng.sample(range(first, first + len(groups)), min(K, len(groups)))
    others = sorted(surv - set(sample))
    sample += rng.sample(others, min(K, len(others)))
    sample.sort()
    segs = '[ ' + ', '.join('[ %d, %d, %d ]' % (groups[i - first][0], groups[i - first][1], groups[i - first][1]) for i in sample) + ' ]'
    tmp = tempfile.mkdtemp()
    out = os.path.join(tmp, 'out.txt'); codes = os.path.join(tmp, 'codes.txt')
    cmd = ['nice', '-n', '10', 'gap', '-q', '-b', '-o', '3g', '-l', ';' + os.path.join(d, '..', 'gap'), os.path.join(d, 'scripts', 'unit1a.g'),
           '-c', 'FS39_RunUnit( %d, %d, %s, "%s", "%s" ); QUIT;' % (r, c, segs, out, codes)]
    t = time.time()
    subprocess.run(cmd, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=14400)
    new = {}
    if os.path.exists(out):
        for l in open(out):
            x = l.rstrip('\n').split(';')
            if len(x) > 1: new[int(x[0])] = x[1]
    bad = [i for i in sample if new.get(i) not in ('survive', 'reject') or (new[i] == 'survive') != (i in surv)]
    res = '%s u%d: %d groups recomputed (%s; %d of them reported as survivors), %s (%.0f s)' % (
        fam, j, len(sample), ','.join(map(str, sample)), len([i for i in sample if i in surv]),
        'as reported' if not bad else 'DIFFERENT for ' + ', '.join('%d (here %s, reported %s)' % (i, new.get(i), 'survive' if i in surv else 'reject') for i in bad),
        time.time() - t)
    with open(vf, 'a') as f:
        f.write(res + '\n')
    print(res)
