"""Write a helper's raw Stage 2 result lines of a family into logs/ (14 December 2026).

usage (from order39/): python3 -I scripts/ingest_raw_results.py FAM BLOCK SHA [--write]

BLOCK holds result lines exactly as in a helper's logs/stage2_FAM.N_result.log ("FAM.N;k;ms;descriptions", possibly
ending in ";INCOMPLETE"), one per group, sorted by N.  SHA is the prefix of the sha256 of the block text (the lines
joined by newline, with a final newline) that the helper sent.  The script checks:
  - the checksum, the form of each line, ascending N without repeats;
  - that each N is a Stage 1b survivor here (data/stage1b/FAM.txt and its part files, or the B records of the helper
    sessions in data/helpers/FAM.txt);
  - for an N that already has a result log here, that k and the INCOMPLETE mark agree (an Error otherwise).
It prints the counts by unit (validation/c3gen/units9s_manifest.txt for p9), the groups with systems and the
INCOMPLETE lines.  With --write, and only when every check passes, it writes the result logs of the new groups
(the line and a newline, the same form as a local result log).  An existing result log is never changed.
"""
import sys, os, re, glob, hashlib, bisect, collections, importlib.util

def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    write = '--write' in sys.argv
    if len(args) != 3:
        sys.exit(__doc__)
    fam, block, shap = args
    d = os.getcwd()
    lines = open(block).read().splitlines()
    while lines and not lines[-1].strip():
        lines.pop()
    h = hashlib.sha256(('\n'.join(lines) + '\n').encode()).hexdigest()
    if not h.startswith(shap.lower()):
        sys.exit('checksum: the block has sha256 %s, expected prefix %s' % (h[:16], shap))
    print('block: %d lines, sha256 %s (matches %s)' % (len(lines), h[:16], shap))
    pat = re.compile(r'^%s\.(\d+);(\d+);(\d+);(.*)$' % re.escape(fam))
    errors = []
    recs = []
    for l in lines:
        m = pat.match(l)
        if not m:
            errors.append('bad line: ' + l[:120]); continue
        recs.append((int(m.group(1)), int(m.group(2)), l.endswith(';INCOMPLETE'), l))
    nums = [r[0] for r in recs]
    if nums != sorted(nums):
        errors.append('the lines are not sorted by N')
    if len(set(nums)) != len(nums):
        errors.append('repeated N: %s' % sorted(n for n, c in collections.Counter(nums).items() if c > 1)[:20])
    # Stage 1b survivors here
    surv = set()
    for g in [os.path.join(d, 'data', 'stage1b', fam + '.txt')] + glob.glob(os.path.join(d, 'data', 'stage1b', fam + '_part*of*.txt')):
        if os.path.exists(g):
            for line in open(g):
                w = line.split(';')
                if w[0].isdigit() and len(w) > 1 and w[1] == 'survive':
                    surv.add(int(w[0]))
    hf = os.path.join(d, 'data', 'helpers', fam + '.txt')
    if os.path.exists(hf):
        for line in open(hf):
            w = line.split()
            if w and w[0] == 'B' and len(w) > 4 and w[4] != '-':
                surv.update(int(x) for x in w[4].split(','))
    notsurv = [n for n in nums if n not in surv]
    if notsurv:
        errors.append('%d groups are not Stage 1b survivors here: %s' % (len(notsurv), notsurv[:20]))
    new, same, diff = [], [], []
    for n, k, inc, l in recs:
        r = os.path.join(d, 'logs', 'stage2_%s.%d_result.log' % (fam, n))
        if os.path.exists(r) and os.path.getsize(r) > 0:
            x = open(r).read().strip()
            w = x.split(';')
            if len(w) > 1 and w[1] == str(k) and x.endswith(';INCOMPLETE') == inc:
                same.append(n)
            else:
                diff.append(n); errors.append('p%s: here %s / helper %s' % (n, x[:100], l[:100]))
        else:
            new.append((n, l))
    # counts by unit
    man = os.path.join(d, 'validation', 'c3gen', 'units9s_manifest.txt')
    if fam == 'p9' and os.path.exists(man):
        rows = [x.rstrip('\n').split(';') for x in open(man) if x.strip() and not x.startswith('#')]
        iv = sorted((int(w[4]) + int(w[2]), int(w[4]) + int(w[3]), w[0], w[1]) for w in rows)
        starts = [r[0] for r in iv]
        byu = collections.Counter()
        for n in nums:
            i = bisect.bisect_right(starts, n) - 1
            byu['u%s (%s)' % (iv[i][2], iv[i][3]) if i >= 0 and iv[i][0] <= n <= iv[i][1] else '?'] += 1
        print('by unit: ' + ', '.join('%s %d' % (u, c) for u, c in sorted(byu.items())))
    print('new %d, already here with the same result %d, different %d' % (len(new), len(same), len(diff)))
    ks = [(n, k) for n, k, inc, l in recs if k > 0]
    print('with systems: %s' % (', '.join('%s.%d k %d' % (fam, n, k) for n, k in ks) or 'none'))
    incs = [n for n, k, inc, l in recs if inc]
    print('INCOMPLETE: %s' % (incs or 'none'))
    if errors:
        print('ERRORS:')
        for e in errors[:40]:
            print('  ' + e)
        sys.exit(1)
    if write:
        for n, l in new:
            r = os.path.join(d, 'logs', 'stage2_%s.%d_result.log' % (fam, n))
            assert not os.path.exists(r) or os.path.getsize(r) == 0
            with open(r + '.new', 'w') as f:
                f.write(l + '\n')
            os.replace(r + '.new', r)
        print('wrote %d result logs' % len(new))
    else:
        print('dry run: nothing written (add --write)')

if __name__ == '__main__':
    main()
