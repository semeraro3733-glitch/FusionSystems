#!/usr/bin/env python3
"""The report of a helper session to the main session (protocol: HELPERS.md).

The helper sessions do not push to GitHub: only the main session does.  The main session asks a
helper for a report with a message "FS39 REPORT REQUEST <family> since=<k>"; the helper runs

    python3 scripts/helper_report.py <family> <helper letter> <k>

in its checkout and puts the output, unchanged, into the final message of that turn, as one fenced
code block (nothing else in the block).  The main session reads it from the helper's transcript,
checks and records it (scripts/ingest_report.py, data/helpers/<family>.txt) and pushes.

A report holds the records of the finished work of the family (from the files of this checkout)
which were not in a report numbered <= k (the main session passes the number of the last report it
has recorded, so a lost report is sent again), at most MAXBYTES bytes (environment, default 30000;
the report stops at the first record that does not fit, the rest follows in the next report):

  A <j> <n> <nsurv> <nerr> <h1a> <survivors>  unit j (scripts/units.py) finished in Stage 1a:
                                              n groups, nsurv lines "survive", nerr lines "error",
                                              the survivors (group numbers, ascending) or "-"
  B <j> <nb> <h1b> <survivors1b>              Stage 1b finished for all survivors of unit j:
                                              nb lines, the groups which survive Stage 1b, "all"
                                              (all survivors of A j) or "-"
  S <j> <num>:<k>,...                         Stage 2 finished, with a complete result, for all
                                              Stage 1b survivors of unit j: k fusion systems
                                              ("S <j> all:0": k = 0 for all of them)
  D <num> <descriptions>                      the descriptions of the systems of a group with k > 0
  I <num> <stage> <reason>                    an error line of Stage 1a or 1b (stage 1a, 1b), or an
                                              INCOMPLETE result of Stage 2 (stage 2)

Survivor lists write runs of at least 3 consecutive numbers as "a-b" (from 9 December 2026; RANGES=0: all
numbers, as before).
h1a, h1b: the first 16 hex digits of the SHA-256 of the lines of the unit (data/stage1a/<family>/
u<j>.txt.gz; the Stage 1b lines of its survivors, data/stage1b/<family>.txt), sorted by group
number, each without its last field (the time) and followed by a newline.  A unit without
survivors has no B line, a unit without Stage 1b survivors no S line.  The report starts with the
line "FS39-REPORT v1 <family> seq=<k+1> since=<k> helper=<letter> <UTC time>" and ends with the line
"END <family> seq=<k+1> lines=<l> sha=<h>", l the number of lines before it (header included) and
h the first 16 hex digits of the SHA-256 of these lines, each followed by a newline.

The report is also written to work/<family>/report_<seq>.txt; work/<family>/reported.txt holds the
records sent so far ("<seq> <key>").  "FS39 REPORT RESEND <family> <seq>": print that file again.
"""
import os, sys, glob, gzip, hashlib, re, time

def h16(lines):
    """the hash of a list of lines (without newlines) of one unit"""
    key = lambda l: int(l.split(';', 1)[0])
    s = ''.join(l.rsplit(';', 1)[0] + '\n' for l in sorted(lines, key=key))
    return hashlib.sha256(s.encode()).hexdigest()[:16]

RANGES = os.environ.get('RANGES', '1') == '1'

def numlist(ns):
    """the group numbers (ascending) as in the records: comma-separated, runs of at least 3 consecutive numbers as
    "a-b" (from 9 December 2026; RANGES=0 writes all numbers, as before), "-" for none"""
    if not ns: return '-'
    if not RANGES: return ','.join(map(str, ns))
    out = []; i = 0
    while i < len(ns):
        j = i
        while j + 1 < len(ns) and ns[j + 1] == ns[j] + 1: j += 1
        if j - i >= 2: out.append('%d-%d' % (ns[i], ns[j]))
        else: out.extend(str(x) for x in ns[i:j + 1])
        i = j + 1
    return ','.join(out)

def records(d, fam):
    """the records of the finished work of the family in the checkout d, as (key, line)"""
    out = []
    # Stage 1b lines and Stage 2 results, by group number
    s1b = {}
    for f in [os.path.join(d, 'data', 'stage1b', fam + '.txt')]:
        if os.path.exists(f):
            for line in open(f):
                line = line.rstrip('\n')
                if line and line.split(';', 1)[0].isdigit():
                    s1b[int(line.split(';', 1)[0])] = line
    s2 = {}
    for f in glob.glob(os.path.join(d, 'logs', 'stage2_%s.*_result.log' % fam)):
        m = re.search(r'stage2_%s\.(\d+)_result\.log$' % fam, f)
        if not m: continue
        line = open(f).read().strip()
        if line: s2[int(m.group(1))] = line
    units = []
    for f in glob.glob(os.path.join(d, 'data', 'stage1a', fam, 'u*.txt.gz')):
        m = re.search(r'/u(\d+)\.txt\.gz$', f)
        if m: units.append((int(m.group(1)), f))
    for j, f in sorted(units):
        with gzip.open(f, 'rt') as g:
            lines = [l.rstrip('\n') for l in g if l.strip()]
        surv = sorted(int(l.split(';', 1)[0]) for l in lines if l.split(';')[1:2] == ['survive'])
        errs = [l for l in lines if l.split(';')[1:2] == ['error']]
        out.append(('A %d' % j, 'A %d %d %d %d %s %s' % (j, len(lines), len(surv), len(errs), h16(lines),
                                                       numlist(surv))))
        for l in errs:
            w = l.split(';')
            out.append(('I %s 1a' % w[0], 'I %s 1a %s' % (w[0], ' '.join(';'.join(w[2:-1]).split())[:200] or 'error')))
        if not surv or not all(n in s1b for n in surv): continue
        bl = [s1b[n] for n in surv]
        surv1b = [n for n in surv if s1b[n].split(';')[1:2] == ['survive']]
        for n in surv:
            o = s1b[n].split(';')[1:2]
            if o not in (['survive'], ['reject']):
                w = s1b[n].split(';')
                out.append(('I %d 1b' % n, 'I %d 1b %s' % (n, ' '.join(';'.join(w[1:-1]).split())[:200] or 'error')))
        out.append(('B %d' % j, 'B %d %d %s %s' % (j, len(bl), h16(bl), 'all' if surv1b == surv else numlist(surv1b))))
        if not surv1b: continue
        ready = True; ks = []
        for n in surv1b:
            if n not in s2: ready = False; continue
            w = s2[n].split(';')
            if s2[n].endswith(';INCOMPLETE'):
                out.append(('I %d 2' % n, 'I %d 2 INCOMPLETE' % n)); ready = False; continue
            ks.append('%d:%s' % (n, w[1]))
            if int(w[1]) > 0:
                out.append(('D %d' % n, 'D %d %s' % (n, ' '.join(w[3].split()) if len(w) > 3 else '')))
        if ready:
            out.append(('S %d' % j, 'S %d %s' % (j, 'all:0' if all(x.endswith(':0') for x in ks) else ','.join(ks))))
    return out

def main():
    if len(sys.argv) == 4 and sys.argv[1] == 'resend':
        fam, seq = sys.argv[2], int(sys.argv[3])
        d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
        sys.stdout.write(open(os.path.join(d, 'work', fam, 'report_%d.txt' % seq)).read())
        return
    if len(sys.argv) < 4:
        sys.exit('usage: helper_report.py <family> <helper letter> <since>   |   helper_report.py resend <family> <seq>')
    fam, letter, since = sys.argv[1], sys.argv[2], int(sys.argv[3])
    d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    maxbytes = int(os.environ.get('MAXBYTES', '30000'))
    wd = os.path.join(d, 'work', fam)
    os.makedirs(wd, exist_ok=True)
    rf = os.path.join(wd, 'reported.txt')
    sent = []
    if os.path.exists(rf):
        for line in open(rf):
            w = line.split(' ', 1)
            if len(w) == 2 and w[0].isdigit(): sent.append((int(w[0]), w[1].rstrip('\n')))
    known = set(k for s, k in sent if s <= since)
    seq = since + 1
    head = 'FS39-REPORT v1 %s seq=%d since=%d helper=%s %s' % (fam, seq, since, letter, time.strftime('%Y-%m-%dT%H:%MZ', time.gmtime()))
    body = []; keys = []; size = len(head) + 80; pending = 0
    for k, l in records(d, fam):
        if k in known: continue
        # stop at the first record that does not fit: the records of a unit come in the order A, B,
        # S, and a B or S record must not be sent before the A record of its unit (23 November 2026)
        if pending or size + len(l) + 1 > maxbytes:
            pending += 1; continue
        body.append(l); keys.append(k); size += len(l) + 1
    if pending:
        body.append('P %d more records pending (next report)' % pending)
    lines = [head] + body
    h = hashlib.sha256(''.join(l + '\n' for l in lines).encode()).hexdigest()[:16]
    text = '\n'.join(lines) + '\nEND %s seq=%d lines=%d sha=%s\n' % (fam, seq, len(lines), h)
    open(os.path.join(wd, 'report_%d.txt' % seq), 'w').write(text)
    with open(rf + '.tmp', 'w') as g:
        for s, k in sent:
            if s <= since: g.write('%d %s\n' % (s, k))
        for k in keys: g.write('%d %s\n' % (seq, k))
    os.replace(rf + '.tmp', rf)
    sys.stdout.write(text)

main()
