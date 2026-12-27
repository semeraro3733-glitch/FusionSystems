#!/usr/bin/env python3
"""Recompute a random sample of the groups of the imported units (logs/imported_units.txt)
here, k random groups and k random survivors of each unit, and compare the Stage 1a lines
(all fields except the time).  Writes logs/verify_units.txt.

usage: verify_units.py [SAMPLES_PER_UNIT]      (default 2)
"""
import os, re, sys, gzip, random, subprocess, tempfile

d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
k = int(sys.argv[1]) if len(sys.argv) > 1 else 2
text = re.sub(r'#.*', '', open(os.path.join(d, 'data', 'grps39_class_matrix.g')).read())
cm = eval(re.search(r'GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);', text, re.S).group(1).replace('\n', ' '))
done = set()
vf = os.path.join(d, 'logs', 'verify_units.txt')
if os.path.exists(vf):
    for line in open(vf):
        m = re.match(r'(r\d+c\d+) (u\d+):', line)
        if m: done.add((m.group(1), m.group(2)))
todo = []
for line in open(os.path.join(d, 'logs', 'imported_units.txt')):
    m = re.match(r'(r\d+c\d+) (u\d+) imported', line)
    if m and (m.group(1), m.group(2)) not in done:
        todo.append((m.group(1), m.group(2)))
random.seed(12345)
for fam, u in todo:
    r, c = map(int, re.match(r'r(\d+)c(\d+)', fam).groups())
    plist = cm[r - 1][c - 1]
    offsets = [0]
    for x in plist: offsets.append(offsets[-1] + x[2])
    lines = gzip.open(os.path.join(d, 'data', 'stage1a', fam, u + '.txt.gz'), 'rt').read().split('\n')
    lines = [l for l in lines if l]
    # k random groups and k random survivors (groups wrongly kept by Stage 1a, e.g. when the
    # look-up tables were not read, show up among the survivors)
    sample = random.sample(lines, min(k, len(lines)))
    surv = [l for l in lines if l.split(';')[1] == 'survive' and l not in sample]
    sample += random.sample(surv, min(k, len(surv)))
    segs = []
    for l in sample:
        idx = int(l.split(';')[0])
        p = max(i for i in range(len(plist)) if offsets[i] < idx)      # 0-based parent
        segs.append((p + 1, idx - offsets[p]))
    tmp = tempfile.mkdtemp()
    out = os.path.join(tmp, 'out.txt'); codes = os.path.join(tmp, 'codes.txt')
    gsegs = '[ ' + ', '.join('[ %d, %d, %d ]' % (p, a, a) for p, a in segs) + ' ]'
    cmd = ['gap', '-q', '-b', '-o', '3g', '-l', ';' + os.path.join(d, '..', 'gap'), os.path.join(d, 'scripts', 'unit1a.g'),
           '-c', 'FS39_RunUnit( %d, %d, %s, "%s", "%s" ); QUIT;' % (r, c, gsegs, out, codes)]
    subprocess.run(cmd, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=7200)
    # all fields except the last (the time)
    new = {}
    if os.path.exists(out):
        for l in open(out):
            w = l.rstrip('\n').split(';'); new[w[0]] = ';'.join(w[1:-1])
    ok = all(new.get(l.split(';')[0]) == ';'.join(l.split(';')[1:-1]) for l in sample)
    with open(vf, 'a') as f:
        f.write('%s %s: %d groups recomputed, %s\n' % (fam, u, len(sample), 'identical' if ok else 'DIFFERENT: ' + repr((sample, new))))
    print(fam, u, 'identical' if ok else 'DIFFERENT')
