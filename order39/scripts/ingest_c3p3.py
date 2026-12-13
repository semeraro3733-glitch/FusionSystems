#!/usr/bin/env python3
"""Check and record the c3p3 reports of a helper session (13 December 2026).

The helper runs the tier-1 filter of validation/c3p3 (run3lane.sh, tag x) on a chunk of the parent lists, given to it
as a file validation/c3p3/helper<H>_<list>_<k>.txt (the PIDs, in the order of the run); the same PIDs are locked here
(lock3x_6561_<PID>), so the lanes here leave them out.

A report block is written like an FS39-REPORT block:
  FS39-C3 v1 c3p3 seq=<k> since=<k-1> helper=<H> <time>
  T <PID> <expected orbits> <residual count> <sha16>   COUNT OK for 6561#PID; sha16 = the first 16 hex digits of the
                                                       sha256 of res3x_6561_<PID>.txt (e3b0c44298fc1c14: empty file)
  F <PID> <reason>                                     the run failed there
  P <remark>
  END c3p3 seq=<k> lines=<n> sha=<h>                   n = the number of lines before END, h = the first 16 hex digits
                                                       of the sha256 of these lines, each followed by a newline
Checks (a report that fails one of them is not recorded):
  - the line count and the hash of the END line, the numbering (since = the last report of this helper recorded here),
    the format of every record;
  - every PID is in a chunk list of the helper (validation/c3p3/helper<H>_*.txt), or is a control: a T record of a
    parent done here (COUNT OK), which must then agree with the files here;
  - the expected orbit count is the number of descendants of 6561#PID in its family: validation/c3p3/parents3_counts.txt
    for the r5c3 parents, the class matrix data/grps39_class_matrix.g (rank 4, p-class 3) for those of r4c3;
  - the residual count is 0 exactly when sha16 is that of the empty file;
  - a record already recorded must be identical, and where 6561#PID was also run here (COUNT OK in
    enum3x_6561_<PID>.log), the expected count, the residual count and sha16 must agree with the files here.
Recorded: data/helpers/c3p3.txt (the T and F records, sorted by PID), data/helpers/c3p3_reports.txt (one line per
report), data/helpers/reports/c3p3_<H>_seq<k>.txt (the report as received).
A parent with residual > 0 or an F record is run here again, since the Stage 1a of its residual (family p3) needs the
data file of cand3.g: its lock directory here is removed and its PID is added to validation/c3p3/helper_rerun.txt, the
list of a lane here (nohup sh validation/c3p3/run3lane.sh validation/c3p3/helper_rerun.txt x 3g 8 &).  For these
parents the files here are the result; --verify compares them with the records.
usage: ingest_c3p3.py FILE [--dry-run]
       ingest_c3p3.py --verify
"""
import glob
import hashlib
import os
import re
import sys

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
C3 = os.path.join(D, 'validation', 'c3p3')
REC = os.path.join(D, 'data', 'helpers', 'c3p3.txt')
REPS = os.path.join(D, 'data', 'helpers', 'c3p3_reports.txt')
RERUN = os.path.join(C3, 'helper_rerun.txt')
EMPTY16 = hashlib.sha256(b'').hexdigest()[:16]
PAT = {
    'T': re.compile(r'^T (\d+) (\d+) (\d+) ([0-9a-f]{16})$'),
    'F': re.compile(r'^F (\d+) (.+)$'),
}


def class_matrix():
    text = open(os.path.join(D, 'data', 'grps39_class_matrix.g')).read()
    text = re.sub(r'#.*', '', text)
    m = re.search(r'GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);', text, re.S)
    return eval(m.group(1).replace('\n', ' '))


def expected_counts():
    """PID -> number of descendants of 6561#PID in its family (r5c3 list or r4c3 units 448-670)"""
    e = {}
    for l in open(os.path.join(C3, 'parents3_counts.txt')):
        w = l.split()
        if len(w) >= 2: e[int(w[0])] = int(w[1])
    r4 = set(int(l) for l in open(os.path.join(C3, 'parents3_r4c3_C.txt')) if l.strip())
    for x in class_matrix()[3][2]:
        if x[0] == 6561 and x[1] in r4: e[x[1]] = x[2]
    return e


def chunks(helper):
    s = set()
    for f in glob.glob(os.path.join(C3, 'helper%s_*.txt' % helper)):
        s.update(int(l) for l in open(f) if l.strip())
    return s


def local(pid):
    """(expected, residual count, sha16) from the files here, or None"""
    e = os.path.join(C3, 'enum3x_6561_%d.log' % pid)
    if not os.path.exists(e): return None
    t = open(e).read()
    if not re.search(r'^COUNT OK', t, re.M): return None
    m = re.search(r'expected (\d+) orbits', t)
    r = os.path.join(C3, 'res3x_6561_%d.txt' % pid)
    if not m or not os.path.exists(r): return None
    b = open(r, 'rb').read()
    return int(m.group(1)), sum(1 for l in b.decode().split('\n') if l.strip()), hashlib.sha256(b).hexdigest()[:16]


def load():
    recs = {}
    if os.path.exists(REC):
        for l in open(REC):
            l = l.rstrip('\n')
            if l[:2] in ('T ', 'F '): recs[(l[0], int(l.split()[1]))] = l
    last = {}
    if os.path.exists(REPS):
        for l in open(REPS):
            m = re.match(r'seq=(\d+) .*helper=(\w+)', l)
            if m: last[m.group(2)] = max(last.get(m.group(2), 0), int(m.group(1)))
    return recs, last


def blocks(text):
    out = []; cur = None
    for l in text.split('\n'):
        l = l.rstrip('\r').strip()
        if l.startswith('FS39-C3 v1 '):
            cur = [l]
        elif cur is not None:
            if l.startswith('END '):
                out.append((cur, l)); cur = None
            else:
                cur.append(l)
    return out


def check(head, body, endl, recs, last, exp):
    m = re.match(r'^FS39-C3 v1 c3p3 seq=(\d+) since=(\d+) helper=(\w+) (\S+)$', head)
    if not m: return None, 'bad header: ' + head
    seq, since, helper, t = int(m.group(1)), int(m.group(2)), m.group(3), m.group(4)
    me = re.match(r'^END c3p3 seq=(\d+) lines=(\d+) sha=([0-9a-f]{16})$', endl)
    if not me: return None, 'bad END line: ' + endl
    lines = [head] + body
    if int(me.group(1)) != seq: return None, 'END line of another report: ' + endl
    if int(me.group(2)) != len(lines): return None, 'line count %d, END line says %s' % (len(lines), me.group(2))
    h = hashlib.sha256(''.join(l + '\n' for l in lines).encode()).hexdigest()[:16]
    if h != me.group(3): return None, 'hash %s, END line says %s (copying error?)' % (h, me.group(3))
    if seq != since + 1: return None, 'seq %d is not since + 1' % seq
    if since != last.get(helper, 0): return None, 'since = %d, but the last report of %s recorded here is %d' % (since, helper, last.get(helper, 0))
    mine = chunks(helper)
    new = {}; remarks = []
    for l in body:
        if l.startswith('P '):
            remarks.append(l); continue
        if l[:1] not in PAT or not PAT[l[:1]].match(l): return None, 'bad record: ' + l
        w = l.split(' ')
        pid = int(w[1])
        if pid not in mine and (w[0] != 'T' or local(pid) is None):
            return None, 'PID not in a chunk list of helper %s (and not a control done here): %s' % (helper, l)
        if w[0] == 'T':
            if exp.get(pid) != int(w[2]): return None, 'expected count %s, here %s: %s' % (w[2], exp.get(pid), l)
            if (int(w[3]) == 0) != (w[4] == EMPTY16): return None, 'residual count and sha16 disagree: ' + l
        k = (w[0], pid)
        if k in new and new[k] != l: return None, 'two different records: %s / %s' % (new[k], l)
        if k in recs and recs[k] != l: return None, 'differs from the recorded record: %s / %s' % (l, recs[k])
        new[k] = l
    diffs = []; compared = 0
    for (c, pid), l in new.items():
        if c != 'T': continue
        x = local(pid)
        if x is None: continue
        compared += 1
        w = l.split(' ')
        if (int(w[2]), int(w[3]), w[4]) != x: diffs.append('%s: here %s' % (l, x))
    return (seq, since, helper, t, len(lines), me.group(3), new, remarks, diffs, compared), None


def verify():
    recs, _ = load()
    n = ok = missing = 0; bad = []
    for (c, pid), l in sorted(recs.items(), key=lambda kv: kv[0][1]):
        w = l.split(' ')
        if c == 'T' and int(w[3]) == 0: continue
        n += 1
        x = local(pid)
        if x is None: missing += 1; continue
        if c == 'F' or (int(w[2]), int(w[3]), w[4]) == x: ok += 1
        else: bad.append('%s: here %s' % (l, x))
    print('c3p3 helper records to be rerun here: %d; done here and equal (or F records done here): %d; not yet done '
          'here: %d; different: %d' % (n, ok, missing, len(bad)))
    for b in bad: print('  DIFFERENT ' + b)
    return 1 if bad else 0


def main():
    if '--verify' in sys.argv: sys.exit(verify())
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    if not args: sys.exit(__doc__)
    dry = '--dry-run' in sys.argv
    exp = expected_counts()
    rc = 0
    bl = blocks(open(args[0]).read())
    if not bl: sys.exit('no report block found')
    for cur, endl in bl:
        recs, last = load()
        res, err = check(cur[0], cur[1:], endl, recs, last, exp)
        if err:
            print('c3p3: REPORT NOT RECORDED: ' + err); rc = 2; continue
        seq, since, helper, t, nl, sha, new, remarks, diffs, compared = res
        added = {k: l for k, l in new.items() if k not in recs}
        nT = sum(1 for k in added if k[0] == 'T'); nF = len(added) - nT
        rer = sorted(k[1] for k, l in added.items()
                     if (k[0] == 'F' or int(l.split(' ')[3]) > 0) and local(k[1]) is None)
        print('c3p3: report seq=%d since=%d helper=%s %s: %d records, %d new (T %d, F %d); %d with residual or failed and '
              'not done here, to be rerun here; %d compared with files here, %d differences'
              % (seq, since, helper, t, len(new), len(added), nT, nF, len(rer), compared, len(diffs)))
        for x in diffs[:20]: print('  DIFFERENCE ' + x)
        for x in remarks: print('  ' + x)
        if diffs:
            print('c3p3: REPORT NOT RECORDED (differences with the files here)'); rc = 2; continue
        if dry: continue
        allr = dict(recs); allr.update(added)
        with open(REC + '.tmp', 'w') as g:
            g.write('# c3p3 records of the helper sessions (scripts/ingest_c3p3.py): T PID expected residual sha16 / F PID reason\n')
            for k, l in sorted(allr.items(), key=lambda kv: (kv[0][1], kv[0][0])): g.write(l + '\n')
        os.replace(REC + '.tmp', REC)
        os.makedirs(os.path.join(D, 'data', 'helpers', 'reports'), exist_ok=True)
        with open(os.path.join(D, 'data', 'helpers', 'reports', 'c3p3_%s_seq%d.txt' % (helper, seq)), 'w') as g:
            g.write('\n'.join(cur) + '\n' + endl + '\n')
        with open(REPS, 'a') as g:
            g.write('seq=%d since=%d helper=%s time=%s lines=%d sha=%s records=%d new=%d rerun=%d compared=%d\n'
                    % (seq, since, helper, t, nl, sha, len(new), len(added), len(rer), compared))
        have = set(int(l) for l in open(RERUN) if l.strip()) if os.path.exists(RERUN) else set()
        with open(RERUN, 'a') as g:
            for pid in rer:
                if pid in have: continue
                g.write('%d\n' % pid)
                lk = os.path.join(C3, 'lock3x_6561_%d' % pid)
                if os.path.isdir(lk):
                    try: os.rmdir(lk)
                    except OSError: pass
        print('c3p3: recorded; %d parents added to %s' % (len([p for p in rer if p not in have]), os.path.relpath(RERUN, D)))
    sys.exit(rc)


if __name__ == '__main__':
    main()
