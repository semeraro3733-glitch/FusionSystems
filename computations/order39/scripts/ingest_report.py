#!/usr/bin/env python3
"""Check and record the reports of the helper sessions (protocol: HELPERS.md; the reports are made by
scripts/helper_report.py in the helper's checkout and copied here from the helper's transcript).

For each report block in FILE (the text between a line "FS39-REPORT v1 ..." and its "END ..." line):
  - the line count and the hash of the END line, the format of every record, the numbering
    (since = the last report recorded here, seq = since + 1) and the consistency of the records
    (B j with the survivors of A j, S j with the Stage 1b survivors of B j, D with S) are checked;
    a report which fails one of these checks is not recorded;
  - records already recorded must be identical (a difference is reported and stops the report);
  - the records are compared with the files of this checkout where these exist (the units
    imported from the helper branches before 18 November 2026, the groups recomputed here);
  - the new records are added to data/helpers/<family>.txt, the report to
    data/helpers/<family>_reports.txt, and its text to data/helpers/reports/<family>_<helper>_seq<k>.txt.
The family is r<rank>c<class> or a named family with the same file layout (q425, q453, q469, q440, p9; from
9 December 2026).
Survivor lists of A and B records may use ranges "a-b" (helper_report.py from 9 December 2026); they are
recorded with all numbers written out.
usage: ingest_report.py FILE [--dry-run]
"""
import os, re, sys, glob, gzip, hashlib, time

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

def h16(lines):
    key = lambda l: int(l.split(';', 1)[0])
    s = ''.join(l.rsplit(';', 1)[0] + '\n' for l in sorted(lines, key=key))
    return hashlib.sha256(s.encode()).hexdigest()[:16]

NUMS = r'(-|\d+(?:,\d+)*)'
PAT = {
    'A': re.compile(r'^A (\d+) (\d+) (\d+) (\d+) ([0-9a-f]{16}) ' + NUMS + r'$'),
    'B': re.compile(r'^B (\d+) (\d+) ([0-9a-f]{16}) (all|-|\d+(?:,\d+)*)$'),
    'S': re.compile(r'^S (\d+) (all:0|\d+:\d+(?:,\d+:\d+)*)$'),
    'D': re.compile(r'^D (\d+) (.+)$'),
    'I': re.compile(r'^I (\d+) (1a|1b|2) (.+)$'),
}
ORDER = 'ABSDI'

def nums(s):
    return [] if s == '-' else [int(x) for x in s.split(',')]

RANGE = re.compile(r'^(\d+)-(\d+)$')

def expand(line):
    """a record with the survivors written with ranges "a-b" (helper_report.py from 9 December 2026) in the form
    with all numbers, as recorded here; other records unchanged"""
    w = line.split(' ')
    i = {'A': 6, 'B': 4}.get(w[0])
    if i is None or len(w) != i + 1 or w[i] in ('-', 'all') or '-' not in w[i]: return line
    out = []
    for t in w[i].split(','):
        m = RANGE.match(t)
        if m and int(m.group(1)) < int(m.group(2)):
            out.extend(str(x) for x in range(int(m.group(1)), int(m.group(2)) + 1))
        else:
            out.append(t)
    return ' '.join(w[:i] + [','.join(out)])

def key(line):
    w = line.split(' ')
    return ' '.join(w[:3]) if w[0] == 'I' else ' '.join(w[:2])

def sortkey(line):
    w = line.split(' ')
    return (ORDER.index(w[0]), int(w[1]), w[2] if w[0] == 'I' else '')

def blocks(text):
    lines = [l.strip().strip('`').strip() for l in text.splitlines()]
    out = []; cur = None
    for l in lines:
        if l.startswith('FS39-REPORT '):
            cur = [l]
        elif cur is not None:
            if l.startswith('END '):
                out.append((cur, l)); cur = None
            elif l:
                cur.append(l)
    return out

def load(fam):
    recs = {}
    f = os.path.join(D, 'data', 'helpers', fam + '.txt')
    if os.path.exists(f):
        for l in open(f):
            l = l.rstrip('\n')
            if l and l[0] in ORDER: recs[key(l)] = l
    last = 0
    rf = os.path.join(D, 'data', 'helpers', fam + '_reports.txt')
    if os.path.exists(rf):
        for l in open(rf):
            m = re.match(r'seq=(\d+) ', l)
            if m: last = max(last, int(m.group(1)))
    return recs, last

def local_checks(fam, recs):
    """compare the records with the files of this checkout; returns (checked, differences)"""
    checked = 0; diffs = []
    s1b = {}
    f = os.path.join(D, 'data', 'stage1b', fam + '.txt')
    if os.path.exists(f):
        for l in open(f):
            l = l.rstrip('\n')
            if l and l.split(';', 1)[0].isdigit(): s1b[int(l.split(';', 1)[0])] = l
    for k, l in recs.items():
        w = l.split(' ')
        if w[0] == 'A':
            u = os.path.join(D, 'data', 'stage1a', fam, 'u%s.txt.gz' % w[1])
            if not os.path.exists(u): continue
            with gzip.open(u, 'rt') as g:
                lines = [x.rstrip('\n') for x in g if x.strip()]
            surv = sorted(int(x.split(';', 1)[0]) for x in lines if x.split(';')[1:2] == ['survive'])
            nerr = sum(1 for x in lines if x.split(';')[1:2] == ['error'])
            mine = 'A %s %d %d %d %s %s' % (w[1], len(lines), len(surv), nerr, h16(lines), ','.join(map(str, surv)) or '-')
            checked += 1
            if mine != l: diffs.append('%s: here %s' % (l, mine))
        elif w[0] == 'B':
            a = recs.get('A ' + w[1])
            if a is None: continue
            surv = nums(a.split(' ')[6])
            if not all(n in s1b for n in surv): continue
            bl = [s1b[n] for n in surv]
            s = [n for n in surv if s1b[n].split(';')[1:2] == ['survive']]
            mine = 'B %s %d %s %s' % (w[1], len(bl), h16(bl), ','.join(map(str, s)) or '-')
            checked += 1
            if mine != l: diffs.append('%s: here %s' % (l, mine))
        elif w[0] == 'S':
            for p in w[2].split(','):
                n, kk = p.split(':')
                r = os.path.join(D, 'logs', 'stage2_%s.%s_result.log' % (fam, n))
                if not os.path.exists(r) or os.path.getsize(r) == 0: continue
                x = open(r).read().strip()
                checked += 1
                if x.endswith(';INCOMPLETE') or x.split(';')[1] != kk:
                    diffs.append('%s (group %s): here %s' % (l, n, x[:120]))
    return checked, diffs

def local_a(fam, j):
    """(13 December 2026) the A record of unit j built from the Stage 1a unit file of this checkout, or None:
    for reports with B/S records of units whose Stage 1a was computed here (helper C, q453 u13-u21); such an
    A record is used for the checks only and is not recorded as a helper record"""
    u = os.path.join(D, 'data', 'stage1a', fam, 'u%s.txt.gz' % j)
    if not os.path.exists(u): return None
    with gzip.open(u, 'rt') as g:
        lines = [x.rstrip('\n') for x in g if x.strip()]
    surv = sorted(int(x.split(';', 1)[0]) for x in lines if x.split(';')[1:2] == ['survive'])
    nerr = sum(1 for x in lines if x.split(';')[1:2] == ['error'])
    return 'A %s %d %d %d %s %s' % (j, len(lines), len(surv), nerr, h16(lines), ','.join(map(str, surv)) or '-')

def check_block(head, body, endl, recs, last):
    """the records of a block, or an error message"""
    m = re.match(r'^FS39-REPORT v1 (r\d+c\d+|[pq]\d+) seq=(\d+) since=(\d+) helper=(\w+) (\S+)$', head)
    if not m: return None, 'bad header: ' + head
    fam, seq, since, helper, t = m.group(1), int(m.group(2)), int(m.group(3)), m.group(4), m.group(5)
    me = re.match(r'^END (r\d+c\d+|[pq]\d+) seq=(\d+) lines=(\d+) sha=([0-9a-f]{16})$', endl)
    if not me: return None, 'bad END line: ' + endl
    lines = [head] + body
    if me.group(1) != fam or int(me.group(2)) != seq: return None, 'END line of another report: ' + endl
    if int(me.group(3)) != len(lines): return None, 'line count %d, END line says %s' % (len(lines), me.group(3))
    h = hashlib.sha256(''.join(l + '\n' for l in lines).encode()).hexdigest()[:16]
    if h != me.group(4): return None, 'hash %s, END line says %s (copying error?)' % (h, me.group(4))
    if seq != since + 1: return None, 'seq %d is not since + 1 = %d' % (seq, since + 1)
    if since > last: return None, 'since = %d, but the last report recorded here is %d: ask for since=%d' % (since, last, last)
    body = [expand(l) for l in body]
    new = {}; remarks = []
    for l in body:
        if l.startswith('P '):
            remarks.append(l); continue
        t0 = l[:1]
        if t0 not in PAT or not PAT[t0].match(l): return None, 'bad record: ' + l
        # the abbreviations "B ... all" and "S j all:0" are recorded in full
        w = l.split(' ')
        if t0 == 'B' and w[4] == 'all':
            a = new.get('A ' + w[1]) or recs.get('A ' + w[1]) or local_a(fam, w[1])
            if a is None: return None, 'B ... all without A: ' + l
            l = ' '.join(w[:4] + [a.split(' ')[6]])
        if t0 == 'S' and w[2] == 'all:0':
            b = new.get('B ' + w[1]) or recs.get('B ' + w[1])
            if b is None or b.split(' ')[4] == '-': return None, 'S j all:0 without Stage 1b survivors: ' + l
            l = 'S %s %s' % (w[1], ','.join(x + ':0' for x in b.split(' ')[4].split(',')))
        k = key(l)
        if k in new and new[k] != l: return None, 'two different records %s / %s' % (new[k], l)
        new[k] = l
    allr = dict(recs); allr.update({k: l for k, l in new.items() if k not in recs})
    for k, l in new.items():
        if k in recs and recs[k] != l:
            return None, 'differs from the recorded record: %s / recorded %s' % (l, recs[k])
        w = l.split(' ')
        if w[0] == 'A':
            if int(w[3]) != len(nums(w[6])): return None, 'survivor count: ' + l
            if int(w[3]) > int(w[2]) or int(w[4]) > int(w[2]): return None, 'counts: ' + l
        elif w[0] == 'B':
            a = allr.get('A ' + w[1]) or local_a(fam, w[1])
            if a is None: return None, 'B without A (no A record and no unit file here): ' + l
            sa = nums(a.split(' ')[6])
            if int(w[2]) != len(sa): return None, 'B count is not the survivor count of %s: %s' % (a[:40], l)
            if not set(nums(w[4])) <= set(sa): return None, 'B survivors not survivors of A: ' + l
        elif w[0] == 'S':
            b = allr.get('B ' + w[1])
            if b is None: return None, 'S without B: ' + l
            sb = nums(b.split(' ')[4])
            if sorted(int(p.split(':')[0]) for p in w[2].split(',')) != sb: return None, 'S groups are not the Stage 1b survivors: ' + l
        elif w[0] == 'D':
            n = int(w[1])
            if not any(x.startswith('S ') and any(p.split(':')[0] == w[1] and int(p.split(':')[1]) > 0 for p in x.split(' ')[2].split(','))
                       for x in allr.values()):
                return None, 'D without a group with systems in S: ' + l
    return (fam, seq, since, helper, t, len(lines), me.group(4), new, remarks), None

def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    if not args: sys.exit(__doc__)
    dry = '--dry-run' in sys.argv
    text = open(args[0]).read()
    bl = blocks(text)
    if not bl: sys.exit('no report block found')
    rc = 0
    for cur, endl in bl:
        m = re.match(r'^FS39-REPORT v1 (r\d+c\d+|[pq]\d+) ', cur[0])
        fam = m.group(1) if m else None
        if fam is None:
            print('bad header: ' + cur[0]); rc = 2; continue
        recs, last = load(fam)
        res, err = check_block(cur[0], cur[1:], endl, recs, last)
        if err:
            print('%s: REPORT NOT RECORDED: %s' % (fam, err)); rc = 2; continue
        fam, seq, since, helper, t, nl, sha, new, remarks = res
        added = {k: l for k, l in new.items() if k not in recs}
        allr = dict(recs); allr.update(added)
        checked, diffs = local_checks(fam, {k: l for k, l in new.items()})
        cnt = {c: sum(1 for l in added.values() if l[0] == c) for c in ORDER}
        print('%s: report seq=%d since=%d helper=%s %s: %d records, %d new (%s); %d compared with files here, %d differences'
              % (fam, seq, since, helper, t, len(new), len(added), ' '.join('%s %d' % (c, cnt[c]) for c in ORDER if cnt[c]), checked, len(diffs)))
        for x in diffs[:20]: print('  DIFFERENCE ' + x)
        for x in remarks: print('  ' + x)
        if diffs:
            print('%s: REPORT NOT RECORDED (differences with the files here)' % fam); rc = 2; continue
        if dry: continue
        os.makedirs(os.path.join(D, 'data', 'helpers'), exist_ok=True)
        f = os.path.join(D, 'data', 'helpers', fam + '.txt')
        with open(f + '.tmp', 'w') as g:
            g.write('# records of the helper sessions for the family %s (HELPERS.md; scripts/ingest_report.py)\n' % fam)
            for l in sorted(allr.values(), key=sortkey): g.write(l + '\n')
        os.replace(f + '.tmp', f)
        # the report itself, as received
        os.makedirs(os.path.join(D, 'data', 'helpers', 'reports'), exist_ok=True)
        # (13 December 2026) with the helper in the name: two helpers can send report k of the same family
        with open(os.path.join(D, 'data', 'helpers', 'reports', '%s_%s_seq%d.txt' % (fam, helper, seq)), 'w') as g:
            g.write('\n'.join(cur) + '\n' + endl + '\n')
        with open(os.path.join(D, 'data', 'helpers', fam + '_reports.txt'), 'a') as g:
            g.write('seq=%d since=%d helper=%s time=%s lines=%d sha=%s records=%d new=%d compared=%d recorded=%s\n'
                    % (seq, since, helper, t, nl, sha, len(new), len(added), checked, time.strftime('%Y-%m-%dT%H:%MZ', time.gmtime())))
            for x in remarks: g.write('  ' + x + '\n')
    sys.exit(rc)

main()
