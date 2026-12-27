#!/usr/bin/env python3
"""The progress table of the second campaign (PROGRESS_LOG.md, between <!-- progress:begin --> and
<!-- progress:end -->), from the logs and data files.

For each family of scripts/campaign3_queue.txt: the number of groups (GRPS39 metadata), the number
treated by Stage 1a so far (finished units, partial units, or the part files of a small family), the
survivors of Stage 1a and Stage 1b, the groups finished by Stage 2 and the systems found, and the
state.  Also the groups of the earlier campaign whose Stage 2 is still open.

usage: progress.py [--update-readme] [DIR]
"""
import os, re, sys, glob, gzip, json, time

def class_matrix(d):
    text = open(os.path.join(d, 'data', 'grps39_class_matrix.g')).read()
    text = re.sub(r'#.*', '', text)
    m = re.search(r'GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);', text, re.S)
    return eval(m.group(1).replace('\n', ' '))

def c3p3_helper(d):
    """(13 December 2026) the T records of the helper sessions for the c3p3 filter (data/helpers/c3p3.txt, written by
    scripts/ingest_c3p3.py): PID -> (number of descendants, residual count); a parent with residual > 0 is rerun here,
    and then the files here count"""
    f = os.path.join(d, 'data', 'helpers', 'c3p3.txt')
    h = {}
    if os.path.exists(f):
        for l in open(f):
            w = l.split()
            if len(w) == 5 and w[0] == 'T': h[int(w[1])] = (int(w[2]), int(w[3]))
    return h

def nlines(path):
    try:
        with open(path, 'rb') as f:
            return sum(1 for _ in f)
    except OSError:
        return 0

def helper_records(d, fam):
    """the records of the helper sessions for the family (HELPERS.md), by type"""
    recs = {'A': [], 'B': [], 'S': [], 'D': [], 'I': []}
    f = os.path.join(d, 'data', 'helpers', fam + '.txt')
    if os.path.exists(f):
        for line in open(f):
            w = line.split()
            if w and w[0] in recs: recs[w[0]].append(w)
    return recs

def stage1a_counts(d, fam):
    """(treated, survive, errors) for the family so far"""
    treated = surv = err = 0
    udir = os.path.join(d, 'data', 'stage1a', fam)
    # the units reported by the helper sessions which have no file here
    for w in helper_records(d, fam)['A']:
        if not os.path.exists(os.path.join(udir, 'u%s.txt.gz' % w[1])):
            treated += int(w[2]); surv += int(w[3]); err += int(w[4])
    if os.path.isdir(udir):
        # the finished units (computed here or imported from the helper sessions), counted
        # from the files themselves; the counts are cached by file name and size
        cachef = os.path.join(d, 'work', 'progress_cache.json')
        try:
            cache = json.load(open(cachef))
        except (OSError, ValueError):
            cache = {}
        for f in glob.glob(os.path.join(udir, 'u*.txt.gz')):
            key = '%s:%d' % (f, os.path.getsize(f))
            if key not in cache:
                n = sv = er = 0
                with gzip.open(f, 'rt') as g:
                    for line in g:
                        w = line.split(';')
                        n += 1
                        if len(w) > 1 and w[1] == 'survive': sv += 1
                        if len(w) > 1 and w[1] == 'error': er += 1
                cache[key] = [n, sv, er]
            treated += cache[key][0]; surv += cache[key][1]; err += cache[key][2]
        os.makedirs(os.path.dirname(cachef), exist_ok=True)
        json.dump(cache, open(cachef, 'w'))
        for f in glob.glob(os.path.join(d, 'work', fam, 'u*.txt')):
            if re.search(r'u\d+\.txt$', f):
                for line in open(f):
                    w = line.split(';')
                    treated += 1
                    if len(w) > 1 and w[1] == 'survive': surv += 1
                    if len(w) > 1 and w[1] == 'error': err += 1
        # the error groups decided by a rerun (scripts/rerun_errors.sh): their lines in
        # data/stage1a/<family>_reruns.txt replace the error lines of the units
        rf = os.path.join(d, 'data', 'stage1a', fam + '_reruns.txt')
        if os.path.exists(rf):
            for line in open(rf):
                w = line.split(';')
                if len(w) > 1 and w[1] in ('reject', 'survive'):
                    err -= 1
                    if w[1] == 'survive': surv += 1
        return treated, surv, err
    files = glob.glob(os.path.join(d, 'data', 'stage1a', fam + '_part*of*.txt'))
    full = os.path.join(d, 'data', 'stage1a', fam + '.txt')
    # the assembled family file, once it exists, supersedes the part files (which may be stale:
    # r7c3_part1of1.txt has 42 lines, r7c3.txt the final 47)
    if os.path.exists(full) and nlines(full) >= sum(nlines(f) for f in files):
        files = [full]
    for f in files:
        for line in open(f):
            w = line.split(';')
            treated += 1
            if len(w) > 1 and w[1] == 'survive': surv += 1
            if len(w) > 1 and w[1] == 'error': err += 1
    return treated, surv, err

def stage1b_counts(d, fam):
    f = os.path.join(d, 'data', 'stage1b', fam + '.txt')
    n = s = 0; here = {}
    for g in [f] + glob.glob(os.path.join(d, 'data', 'stage1b', fam + '_part*of*.txt')):
        if os.path.exists(g):
            for line in open(g):
                w = line.split(';')
                n += 1
                if w[0].isdigit(): here[int(w[0])] = len(w) > 1 and w[1] == 'survive'
                if len(w) > 1 and w[1] == 'survive': s += 1
    # (25 December 2026) the lines lost in the stop of 15-25 December 2026, inferred by scripts/lost15dec.py from the
    # Stage 2 results and the counts published at 03:33 UTC on 15 December: counted only for the groups that have no
    # real line here (a recomputed line replaces the inferred one)
    lf = os.path.join(d, 'data', 'stage1b', fam + '_lost15dec.txt')
    if os.path.exists(lf):
        for line in open(lf):
            w = line.split(';')
            if not w[0].isdigit() or int(w[0]) in here: continue
            n += 1; here[int(w[0])] = len(w) > 1 and w[1] == 'survive'
            if here[int(w[0])]: s += 1
    # the Stage 1b records of the helper sessions, less the lines of the same groups here (13 December 2026: a
    # helper's B record can cover a unit whose Stage 1a was computed here, and whose Stage 1b lines are here in part;
    # the survivors of such a unit, which has no helper A record, are read from its unit file here).  A unit whose
    # lines are all here adds nothing, as before.
    hr = helper_records(d, fam)
    surv = {w[1]: ([] if w[6] == '-' else [int(x) for x in w[6].split(',')]) for w in hr['A']}
    for w in hr['B']:
        su = surv.get(w[1])
        if su is None:
            u = os.path.join(d, 'data', 'stage1a', fam, 'u%s.txt.gz' % w[1])
            su = []
            if os.path.exists(u):
                with gzip.open(u, 'rt') as g:
                    su = [int(x.split(';', 1)[0]) for x in g if x.split(';')[1:2] == ['survive']]
        nh = sum(1 for x in su if x in here); sh = sum(1 for x in su if here.get(x))
        n += int(w[2]) - nh; s += (0 if w[4] == '-' else len(w[4].split(','))) - sh
    return n, s

def stage2_counts(d, fam):
    done = 0; systems = 0; withsys = []; inc = 0
    for f in glob.glob(os.path.join(d, 'logs', 'stage2_%s.*_result.log' % fam)):
        line = open(f).read().strip()
        if not line: continue
        w = line.split(';', 3)
        done += 1; systems += int(w[1])
        if int(w[1]) > 0: withsys.append(w[0])
        if line.endswith(';INCOMPLETE'): inc += 1
    # the Stage 2 results of the helper sessions which are not here
    hr = helper_records(d, fam); covered = set()
    for w in hr['S']:
        for p in w[2].split(','):
            num, k = p.split(':'); covered.add(num)
            if not os.path.exists(os.path.join(d, 'logs', 'stage2_%s.%s_result.log' % (fam, num))):
                done += 1; systems += int(k)
                if int(k) > 0: withsys.append('%s.%s' % (fam, num))
    for w in hr['I']:
        if w[2] == '2' and w[1] not in covered and not os.path.exists(os.path.join(d, 'logs', 'stage2_%s.%s_result.log' % (fam, w[1]))):
            inc += 1
    return done, systems, sorted(withsys), inc

def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    d = args[0] if args else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    cm = class_matrix(d)
    queue = []
    for line in open(os.path.join(d, 'scripts', 'campaign3_queue.txt')):
        w = line.split()
        if len(w) == 3 and w[0] in ('small', 'units'):
            queue.append((w[0], int(w[1]), int(w[2])))
    # families worked on only by the helper sessions (no line in the queue)
    cands = [f for f in glob.glob(os.path.join(d, 'data', 'stage1a', 'r*c*')) if os.path.isdir(f)]
    cands += [f[:-4] for f in glob.glob(os.path.join(d, 'data', 'helpers', 'r*c*.txt'))]
    for f in sorted(cands):
        m = re.match(r'r(\d+)c(\d+)$', os.path.basename(f))
        if m and not any(q[1:] == (int(m.group(1)), int(m.group(2))) for q in queue):
            queue.append(('helpers', int(m.group(1)), int(m.group(2))))
    # families with a group file written down directly and run by hand (e.g. r7c3,
    # scripts/generate_r7c3.g), which are neither in the queue nor of the first campaign
    first = {(1, 9), (2, 3), (2, 4), (2, 5), (2, 6), (2, 7), (2, 8), (3, 2), (3, 6), (3, 7), (4, 6), (5, 5), (6, 4), (8, 2), (9, 1)}
    for f in sorted(glob.glob(os.path.join(d, 'data', 'groups', 'r*c*.txt'))):
        m = re.match(r'r(\d+)c(\d+)\.txt$', os.path.basename(f))
        if m:
            rc = (int(m.group(1)), int(m.group(2)))
            if rc not in first and not any(q[1:] == rc for q in queue):
                queue.append(('direct',) + rc)
    excluded = {}
    ex = os.path.join(d, 'scripts', 'excluded_parents.txt')
    if os.path.exists(ex):
        for line in open(ex):
            w = line.split()
            if len(w) >= 2:
                excluded.setdefault(w[0], set()).add(tuple(int(x) for x in w[1].split('#')))
    donefile = os.path.join(d, 'logs', 'campaign3_done.txt')
    done = set(l.strip() for l in open(donefile)) if os.path.exists(donefile) else set()
    out = []
    out.append('Last update: %s UTC.' % time.strftime('%d %B %Y, %H:%M', time.gmtime()))
    out.append('')
    out.append('| family | groups | Stage 1a done | survive 1a | survive 1b | Stage 2 done | systems | state |')
    out.append('|---|---:|---:|---:|---:|---:|---:|---|')
    for kind, r, c in queue:
        fam = 'r%dc%d' % (r, c)
        n = sum(x[2] for x in cm[r - 1][c - 1])
        nex = sum(x[2] for x in cm[r - 1][c - 1] if (x[0], x[1]) in excluded.get(fam, ()))
        t1, s1, e1 = stage1a_counts(d, fam)
        n1b, s1b = stage1b_counts(d, fam)
        d2, sy, withsys, inc = stage2_counts(d, fam)
        # r3c3: the descendants of 2187#398 (units 203-308, locked) go through the U-level filter of validation/c3gen
        # instead of Stage 1a once its enum9 run is finished (8 December 2026), and from 9 December 2026 those of
        # 2187#399-408 (validation/c3gen/parents9_r3c3.txt, units 309-321 and part of 322); what it leaves over is in
        # the family p9
        n398 = r398 = k398 = 0
        pl398 = []
        if fam == 'r3c3':
            pl398 = [398]
            fl = os.path.join(d, 'validation', 'c3gen', 'parents9_r3c3.txt')
            if os.path.exists(fl):
                pl398 += [int(x) for x in open(fl).read().split()]
            for p7 in pl398:
                f398 = os.path.join(d, 'validation', 'c3gen', 'enum9x_2187_%d.log' % p7)
                if os.path.exists(f398) and 'COUNT OK' in open(f398).read():
                    n398 += sum(x[2] for x in cm[r - 1][c - 1] if (x[0], x[1]) == (2187, p7))
                    rf = os.path.join(d, 'validation', 'c3gen', 'res9x_2187_%d.txt' % p7)
                    r398 += nlines(rf) if os.path.exists(rf) else 0
                    k398 += 1
        nex += n398
        # r4c3: the units 448-670 (helper C's range until 9 December 2026: 666 055 groups, the descendants of 7220
        # parents of order 3^8) go through the U-level filter of validation/c3p3 instead of Stage 1a; a unit counts as
        # done once all its parents are (COUNT OK); what the filter leaves over is in the family p3
        nC3 = uC3 = rC3 = totC3 = npC3 = 0
        if fam == 'r4c3':
            lf = os.path.join(d, 'validation', 'c3p3', 'parents3_r4c3_C.txt')
            uf = os.path.join(d, 'data', 'stage1a', 'r4c3_units.txt')
            if os.path.exists(lf) and os.path.exists(uf):
                par = cm[r - 1][c - 1]
                okp = {}
                hC3 = c3p3_helper(d)
                for p3 in set(int(x) for x in open(lf) if x.strip()):
                    e3 = os.path.join(d, 'validation', 'c3p3', 'enum3x_6561_%d.log' % p3)
                    okp[p3] = os.path.exists(e3) and 'COUNT OK' in open(e3).read()
                    if okp[p3]:
                        rf3 = os.path.join(d, 'validation', 'c3p3', 'res3x_6561_%d.txt' % p3)
                        rC3 += nlines(rf3) if os.path.exists(rf3) else 0
                    elif p3 in hC3:
                        okp[p3] = True; rC3 += hC3[p3][1]
                npC3 = len(okp)
                for l in open(uf):
                    w = l.strip().split(';')
                    if len(w) < 4 or not 448 <= int(w[0]) <= 670:
                        continue
                    totC3 += int(w[2])
                    if all(okp.get(par[int(x.split(':')[0]) - 1][1], False) for x in w[3].split(',')):
                        nC3 += int(w[2]); uC3 += 1
        nsub = nex + nC3
        # r3c3 (9 December 2026): Stage 1a is complete once all units outside data/stage1a/r3c3_skip.txt are done; the
        # skipped units hold only descendants of 2187#398-408, but units 202 and 322 hold some of them too, so the
        # count by parents above would subtract those twice
        if fam == 'r3c3' and pl398 and k398 == len(pl398):
            sk = os.path.join(d, 'data', 'stage1a', 'r3c3_skip.txt')
            ufr = os.path.join(d, 'data', 'stage1a', 'r3c3_units.txt')
            if os.path.exists(sk) and os.path.exists(ufr):
                skip = set(int(x) for x in (l.strip() for l in open(sk)) if x.isdigit())
                nkeep = 0
                for l in open(ufr):
                    w = l.strip().split(';')
                    if len(w) >= 4 and w[0].isdigit() and int(w[0]) not in skip:
                        nkeep += int(w[2])
                nsub = n - nkeep
        if kind == 'direct':
            if t1 < n: state = 'Stage 1a running (%.1f%%)' % (100.0 * t1 / n)
            elif n1b < s1: state = 'Stage 1b running'
            elif d2 < s1b: state = 'Stage 2 running'
            else: state = 'finished'
            state += ' (groups written down directly)'
        elif '2 ' + fam in done: state = 'finished' if d2 >= s1b else 'Stage 2: %d of %d groups left' % (s1b - d2, s1b)
        elif '1a ' + fam in done: state = 'Stage 1b/2 running'
        elif t1 > 0 and t1 >= n - nsub: state = 'Stage 1a done (all units), Stage 1b/2 running'
        elif t1 > 0: state = 'Stage 1a running (%.1f%%)' % (100.0 * t1 / (n - nsub))
        else: state = 'queued'
        if nex and fam == 'r6c3' and os.path.exists(os.path.join(d, 'data', 'groups', 'q9302.txt')):
            state += '; the %d descendants of 2187#9302 (not generated by anupq) are the family `q9302` below' % nex
        elif nex and fam == 'r3c3' and os.path.exists(os.path.join(d, 'r3c3_122', 'notes.md')):
            state += '; the %d descendants of 729#122 (too many to generate) are covered by the family `q122` below' % (nex - n398)
            if n398:
                state += ('; the %d descendants of %s of the parents 2187#398-408 of order 3^7 (units 203-321) went through the '
                          'U-level filter of `validation/c3gen` (%d left over, in the family `p9`)'
                          % (n398, 'all %d' % k398 if k398 == len(pl398) else '%d of the %d' % (k398, len(pl398)), r398))
        elif nex and fam == 'r4c3':
            # the parents taken up later (scripts/late_parents.txt: 729#416 and #419, units 671-767 from 8 December 2026)
            late = []
            lf = os.path.join(d, 'scripts', 'late_parents.txt')
            if os.path.exists(lf):
                late = [l.split()[1] for l in open(lf) if l.startswith(fam + ' ')]
            # (26 December 2026) the fusion systems of this family are all on groups of the family p9 (descendants of 2187#6576)
            f6 = glob.glob(os.path.join(d, 'data', 'systems', 'p9.86*.g'))
            n6 = sum(open(x).read().count('desc :=') for x in f6)
            state += ('; the numbers in this row count only the groups treated in units, which have no systems; the family has '
                      '%d systems on %d groups, all descendants of 2187#6576, see the family `p9` below' % (n6, len(f6)))
            state += '; in units: the parents of order 3^8 (|P_2(S)| = 3)'
            if late:
                state += ' and %s (units 671-767)' % ', '.join(late)
            state += '; the %d descendants of the other %d parents of order 3^6 and 3^7 are not in units' % (nex, len(excluded[fam]))
            if os.path.exists(os.path.join(d, 'validation', 'r4c3_425', 'notes.md')):
                state += ': the 117 484 863 descendants of 729#425 are reduced to the family `q425` below'
            if os.path.exists(os.path.join(d, 'validation', 'r4c3_big', 'notes.md')):
                state += ', the 60 557 120 descendants of 729#469, #453, #440 to the families `q469`, `q453`, `q440`'
            n7 = sum(x[2] for x in cm[r - 1][c - 1] if (x[0], x[1]) in excluded.get(fam, ()) and x[0] == 2187)
            p7 = sum(1 for x in cm[r - 1][c - 1] if (x[0], x[1]) in excluded.get(fam, ()) and x[0] == 2187)
            state += ('; the %d descendants of the %d parents of order 3^7 (|P_2(S)| = 9) go through the U-level filter of '
                      '`validation/c3gen` (with the 25 such parents of r5c3), one group per isomorphism class, and what it leaves '
                      'to the family `p9` below' % (n7, p7))
            if totC3:
                state += ('; the units 448-670 (%d groups, the descendants of %d parents of order 3^8) go through the U-level '
                          'filter of `validation/c3p3` instead of Stage 1a: %d of 223 units done, %d groups left over%s, in '
                          'the family `p3` below' % (totC3, npC3, uC3, rC3, '' if uC3 == 223 else ' so far'))
        elif nex: state += '; %d groups (descendants of %s) cannot be generated' % (nex, ', '.join('%d#%d' % x for x in sorted(excluded[fam])))
        if e1: state += ', %d errors' % e1
        if inc: state += ', %d incomplete' % inc
        out.append('| %s (rank %d, p-class %d) | %d | %d | %d | %s | %s | %s | %s |'
                   % (fam, r, c, n, t1, s1, s1b if n1b else '', d2 if (n1b or d2) else '',
                      ('%d on %s' % (sy, ', '.join(withsys))) if sy else ('0' if d2 else ''), state))
    out.append('')
    # the group of the first campaign which was not decided
    r = os.path.join(d, 'logs', 'stage2_r6c4.8_result.log')
    ck = os.path.join(d, 'logs', 'stage2_r6c4.8_ckpt.txt')
    if os.path.exists(r) and os.path.getsize(r) > 0:
        w = open(r).read().strip().split(';', 3)
        out.append('`r6c4.8` (undecided in the first campaign): Stage 2 finished, %s systems.' % w[1])
    elif os.path.exists(ck):
        nb = sum(1 for l in open(ck) if l.startswith('E '))
        tot = re.match(r'H (\d+)', open(ck).readline())
        out.append('`r6c4.8` (undecided in the first campaign): Stage 2 running, %d of %s Borel subgroups done.' % (nb, tot.group(1) if tot else '?'))
    # the descendants of 2187#9302 in r6c3, which anupq cannot generate (r6c3_9302/generate_ladder.g)
    qf = os.path.join(d, 'data', 'groups', 'q9302.txt')
    if os.path.exists(qf):
        nq = nlines(qf)
        t1, s1, e1 = stage1a_counts(d, 'q9302')
        n1b, s1b = stage1b_counts(d, 'q9302')
        d2, sy, withsys, inc = stage2_counts(d, 'q9302')
        txt = ('Family `q9302` (the %d descendants of 2187#9302 in r6c3, generated by `r6c3_9302/generate_ladder.g`): '
               'Stage 1a %d of %d done, %d survive' % (nq, t1, nq, s1))
        if e1: txt += ' (%d errors)' % e1
        if n1b: txt += '; Stage 1b %d done, %d survive' % (n1b, s1b)
        if d2: txt += '; Stage 2 %d done, %s' % (d2, ('%d systems on %s' % (sy, ', '.join(withsys))) if sy else 'no systems')
        if inc: txt += ', %d incomplete' % inc
        out.append('')
        out.append(txt + '.')
    # the reduced descendants of 3^6#122 in r3c3 (r3c3_122/notes.md; r3c3_122/run122.sh, units = the 1216 lines of
    # r3c3_122/worbits.txt; Stage 1a lines in data/stage1a/q122/u<i>.txt.gz, survivors' codes u<i>_codes.txt, Stage 2
    # lines q122.<idx>;k;ms;... in data/stage2/q122/u<i>.txt)
    q1 = os.path.join(d, 'data', 'stage1a', 'q122')
    if os.path.isdir(q1):
        import gzip
        nunits = ngroups = nsurv = nerr = 0
        for f in glob.glob(os.path.join(q1, 'u*.txt.gz')):
            nunits += 1
            for l in gzip.open(f, 'rt'):
                w = l.rstrip('\n').split(';')
                if len(w) < 3: continue
                ngroups += 1
                if w[2] == 'survive': nsurv += 1
                elif w[2] == 'error': nerr += 1
        n2 = k2 = inc2 = 0; withsys2 = []
        for f in glob.glob(os.path.join(d, 'data', 'stage2', 'q122', 'u*.txt')):
            for l in open(f):
                w = l.rstrip('\n').split(';')
                if len(w) < 2: continue
                n2 += 1
                if w[1] != '0': k2 += int(w[1]); withsys2.append(w[0])
                if l.rstrip('\n').endswith(';INCOMPLETE'): inc2 += 1
        txt = ('Family `q122` (the 724 379 reduced descendants of 3^6#122 in r3c3, `r3c3_122/notes.md`): Stage 1a %d of 1216 units done '
               '(%d groups), %d survive' % (nunits, ngroups, nsurv))
        if nerr: txt += ' (%d errors)' % nerr
        if n2: txt += '; Stage 2 %d done, %s' % (n2, ('%d systems on %s' % (k2, ', '.join(withsys2))) if k2 else 'no systems')
        if inc2: txt += ', %d incomplete' % inc2
        out.append('')
        out.append(txt + '.')
    # the descendants of 729#425 in r4c3 left by the reduction of validation/r4c3_425/notes.md (run425.sh, 112 units in
    # validation/r4c3_425/units; Stage 1a lines in data/stage1a/q425/u<i>.txt.gz, Stage 1b lines in data/stage1b/q425.txt,
    # Stage 2 results in logs/stage2_q425.<idx>_result.log; helper units in data/helpers/q425.txt)
    if os.path.isdir(os.path.join(d, 'data', 'stage1a', 'q425')) or os.path.isdir(os.path.join(d, 'work', 'q425')):
        t1, s1, e1 = stage1a_counts(d, 'q425')
        n1b, s1b = stage1b_counts(d, 'q425')
        d2, sy, withsys, inc = stage2_counts(d, 'q425')
        units = set(re.search(r'u(\d+)\.txt\.gz$', f).group(1)
                    for f in glob.glob(os.path.join(d, 'data', 'stage1a', 'q425', 'u*.txt.gz')))
        units |= set(w[1] for w in helper_records(d, 'q425')['A'])
        txt = ('Family `q425` (the 333 157 descendants of 729#425 in r4c3 left by the reduction in `validation/r4c3_425/notes.md`; '
               'the reduction excludes all others, the last 91 890 by Lemma II.0; from 9 December 2026 the refinement of test I.2-4 '
               'excludes 28 743 more and its second step (the transvection lemma) 45 494 more, which the units mark as rejected '
               'without computing them): Stage 1a %d of 112 units done, '
               '%d of 333 157 groups treated, %d survive' % (len(units), t1, s1))
        if e1: txt += ' (%d errors)' % e1
        if n1b: txt += '; Stage 1b %d done, %d survive' % (n1b, s1b)
        if d2: txt += '; Stage 2 %d done, %s' % (d2, ('%d systems on %s' % (sy, ', '.join(withsys))) if sy else 'no systems')
        if inc: txt += ', %d incomplete' % inc
        out.append('')
        out.append(txt + '.')
    # the descendants of 729#469, #453, #440 in r4c3 left by the Z-mover filter and the Aut(S) lemmas of
    # validation/r4c3_big/notes.md (run39.sh, units in validation/r4c3_big/units<PID>p; the same layout of the results as
    # for q425)
    if os.path.exists(os.path.join(d, 'validation', 'r4c3_big', 'notes.md')):
        parts = []
        for pid, ng, nu in ((469, 1318, 3), (453, 11293, 23), (440, 3084, 7)):
            fam = 'q%d' % pid
            t1, s1, e1 = stage1a_counts(d, fam)
            n1b, s1b = stage1b_counts(d, fam)
            d2, sy, withsys, inc = stage2_counts(d, fam)
            units = set(re.search(r'u(\d+)\.txt\.gz$', f).group(1)
                        for f in glob.glob(os.path.join(d, 'data', 'stage1a', fam, 'u*.txt.gz')))
            units |= set(w[1] for w in helper_records(d, fam)['A'])
            txt = '`%s` (%d groups): Stage 1a %d of %d units done, %d groups treated, %d survive' % (fam, ng, len(units), nu, t1, s1)
            if e1: txt += ' (%d errors)' % e1
            if n1b: txt += '; Stage 1b %d done, %d survive' % (n1b, s1b)
            if d2: txt += '; Stage 2 %d done, %s' % (d2, ('%d systems on %s' % (sy, ', '.join(withsys))) if sy else 'no systems')
            if inc: txt += ', %d incomplete' % inc
            parts.append(txt)
        out.append('')
        out.append('Families `q469`, `q453`, `q440` (the 15 695 of the 60 557 120 descendants of 729#469, #453, #440 in r4c3 '
                   'left by the Z-mover filter and the Aut(S) lemmas of `validation/r4c3_big/notes.md`): ' + '; '.join(parts) + '.')
    # the family p9 (8 December 2026): the groups of 3-class 3 with |P_2(S)| = 9 left over by the tier-1 filter of
    # validation/c3gen (units in validation/c3gen/units9s_manifest.txt, Stage 1a by run9s.sh, Stage 1b/2 by
    # scripts/helper_follow.sh p9)
    man9 = os.path.join(d, 'validation', 'c3gen', 'units9s_manifest.txt')
    if os.path.exists(man9):
        mw = [l.rstrip('\n').split(';') for l in open(man9) if l.strip() and not l.startswith('#')]
        ng = sum(int(w[3]) - int(w[2]) + 1 for w in mw)
        npar = len(set(w[1] for w in mw))
        t1, s1, e1 = stage1a_counts(d, 'p9')
        n1b, s1b = stage1b_counts(d, 'p9')
        d2, sy, withsys, inc = stage2_counts(d, 'p9')
        units = set(re.search(r'u(\d+)\.txt\.gz$', f).group(1)
                    for f in glob.glob(os.path.join(d, 'data', 'stage1a', 'p9', 'u*.txt.gz')))
        # (13 December 2026) the units recorded from the helper sessions count as done too, as for q425
        units |= set(w[1] for w in helper_records(d, 'p9')['A'])
        txt = ('Family `p9` (the groups of 3-class 3 with |P_2(S)| = 9 left over by the tier-1 filter of `validation/c3gen/notes.md`, '
               'from the parents of order 3^7 finished so far: %d groups of %d parents): Stage 1a %d of %d units done, %d groups treated, '
               '%d survive' % (ng, npar, len(units), len(mw), t1, s1))
        if e1: txt += ' (%d errors)' % e1
        if n1b: txt += '; Stage 1b %d done, %d survive' % (n1b, s1b)
        if d2: txt += '; Stage 2 %d done, %s' % (d2, ('%d systems on %s' % (sy, ', '.join(withsys))) if sy else 'no systems')
        if inc: txt += ', %d incomplete' % inc
        # the U-level filter itself: parents of order 3^7 done (COUNT OK in the enum9 log of the production tag x)
        ndone = ngr9 = nres9 = 0
        # (13 December 2026) by family: the parents 2187#398-408 are of r3c3 (11), those from 2187#9000 on of r5c3
        # (25), the others of r4c3 (281)
        nfam = {'r3c3': 0, 'r4c3': 0, 'r5c3': 0}
        for f in glob.glob(os.path.join(d, 'validation', 'c3gen', 'enum9x_2187_*.log')):
            t = open(f).read()
            if 'COUNT OK' not in t: continue
            ndone += 1
            pid = int(re.search(r'enum9x_2187_(\d+)\.log$', f).group(1))
            nfam['r3c3' if pid < 500 else ('r5c3' if pid >= 9000 else 'r4c3')] += 1
            m = re.search(r'expected (\d+) orbits', t)
            if m: ngr9 += int(m.group(1))
            rf = f.replace('enum9x_', 'res9x_').replace('.log', '.txt')
            if os.path.exists(rf): nres9 += nlines(rf)
        txt += ('.  The U-level filter has done %d of the 317 parents (%d of the 281 of r4c3, %d of the 25 of r5c3, %d of the 11 '
                'of r3c3; %d groups, one per isomorphism class; %d left over, of which the parents redone with the current code '
                'are in `p9`)' % (ndone, nfam['r4c3'], nfam['r5c3'], nfam['r3c3'], ngr9, nres9))
        out.append('')
        out.append(txt + '.')
    # |P_2(S)| = 3 (9 December 2026): the U-level filter in codimension 1 of validation/c3p3 on the 4255 parents of
    # order 3^8 of r5c3 (parents3_all.txt, production tag x), and the family p3 of what it leaves over (units in
    # validation/c3p3/units3s_manifest.txt, Stage 1a by run3s.sh, Stage 1b/2 by scripts/helper_follow.sh p3)
    pl3 = os.path.join(d, 'validation', 'c3p3', 'parents3_all.txt')
    if os.path.exists(pl3):
        want3 = set(l.strip() for l in open(pl3) if l.strip())
        ndone = ngr3 = nres3 = 0; done3 = set()
        for f in glob.glob(os.path.join(d, 'validation', 'c3p3', 'enum3x_6561_*.log')):
            pid = re.search(r'_(\d+)\.log$', f).group(1)
            if pid not in want3: continue
            t = open(f).read()
            if 'COUNT OK' not in t: continue
            ndone += 1
            m = re.search(r'expected (\d+) orbits', t)
            if m: ngr3 += int(m.group(1))
            rf = f.replace('enum3x_', 'res3x_').replace('.log', '.txt')
            if os.path.exists(rf): nres3 += nlines(rf)
            want3.discard(pid); done3.add(pid)
        nhelp3 = 0
        for pid, (e3, r3) in c3p3_helper(d).items():
            if str(pid) in want3:
                ndone += 1; ngr3 += e3; nres3 += r3; nhelp3 += 1
        want3 |= done3
        txt = ('r5c3 with |P_2(S)| = 3 (the descendants of the 4255 parents of order 3^8, 100451014 groups; U-level filter of '
               '`validation/c3p3/notes.md`, one group per isomorphism class): %d of %d parents done (%d groups), %d left over '
               'for the family `p3`' % (ndone, len(want3), ngr3, nres3))
        if nhelp3: txt += ' (%d of these parents by helper C, `data/helpers/c3p3.txt`)' % nhelp3
        man3 = os.path.join(d, 'validation', 'c3p3', 'units3s_manifest.txt')
        if os.path.exists(man3):
            mw = [l.rstrip('\n').split(';') for l in open(man3) if l.strip() and not l.startswith('#')]
            t1, s1, e1 = stage1a_counts(d, 'p3')
            n1b, s1b = stage1b_counts(d, 'p3')
            d2, sy, withsys, inc = stage2_counts(d, 'p3')
            units = set(re.search(r'u(\d+)\.txt\.gz$', f).group(1)
                        for f in glob.glob(os.path.join(d, 'data', 'stage1a', 'p3', 'u*.txt.gz')))
            # (14 December 2026) the units of the helper sessions (A records) count as done too
            units |= set(w[1] for w in helper_records(d, 'p3')['A'])
            c3r4 = os.path.exists(os.path.join(d, 'validation', 'c3p3', 'parents3_r4c3_C.txt'))
            txt += ('.  Family `p3`%s: %d groups of %d parents in %d units; Stage 1a %d units done, %d groups treated, %d survive'
                    % (' (what the filter leaves over here and in the r4c3 units 448-670)' if c3r4 else '',
                       sum(int(w[3]) - int(w[2]) + 1 for w in mw), len(set(w[1] for w in mw)), len(mw), len(units), t1, s1))
            if e1: txt += ' (%d errors)' % e1
            if n1b: txt += '; Stage 1b %d done, %d survive' % (n1b, s1b)
            if d2: txt += '; Stage 2 %d done, %s' % (d2, ('%d systems on %s' % (sy, ', '.join(withsys))) if sy else 'no systems')
            if inc: txt += ', %d incomplete' % inc
        out.append('')
        out.append(txt + '.')
    # the fibre products of p-class 2 (pclass2/notes.md, Lemma 8)
    fd = os.path.join(d, 'pclass2', 'fibre')
    if os.path.isdir(fd):
        def chunk_stats(pattern):
            done = tot = nall = nsurv = 0; rs = set()
            for f in glob.glob(os.path.join(fd, pattern)):
                if f.endswith('_groups.txt'): continue
                tot += 1
                lines = open(f).read().rstrip('\n').split('\n')
                if lines and lines[-1].startswith('# done'): done += 1
                for l in lines:
                    if l and not l.startswith('#'):
                        w = l.split(';'); nall += 1
                        # (for |N~| = 9 only P = SmallGroup(27, 3) with eps = 1 is needed, Lemma 10)
                        if len(w) > 5 and w[5] == 'survive' and (w[0] != '2' or (w[1] == '3' and w[4] == '1')): nsurv += 1
                        if len(w) > 2: rs.add(w[2])
            return done, tot, nall, nsurv, len(rs)
        n2 = chunk_stats('n2_[0-9]*.txt'); n36 = [chunk_stats('n%d_[0-9]*.txt' % n) for n in (3, 4, 5, 6)]
        doneflags = open(os.path.join(fd, 'done.txt')).read() if os.path.exists(os.path.join(fd, 'done.txt')) else ''
        fam = os.path.join(d, 'data', 'groups', 'pc2fibre.txt')
        ngr = nlines(fam)
        nex = nlines(os.path.join(fd, 'pc2fibre_excluded.txt')); niso = nlines(os.path.join(fd, 'pc2fibre_isomorphic.txt'))
        s1b = [l.split(';') for l in open(os.path.join(fd, 'pc2fibre_stage1b.txt'))] if os.path.exists(os.path.join(fd, 'pc2fibre_stage1b.txt')) else []
        ns1b = sum(1 for w in s1b if len(w) > 1 and w[1] == 'survive')
        d2, sy, withsys, inc = stage2_counts(d, 'pc2fibre')
        out.append('')
        out.append('p-class 2 (`pclass2/notes.md`, fibre products of Lemma 8): |N~| = 9: %s of 1566 groups R treated (%d fibre products, %d needed survivors of Stage 1a)%s; '
                   '|N~| = 27 .. 729: %s.  Family `pc2fibre`: %d groups collected (%d not needed by Lemma 10, %d isomorphic to `known.5`/`known.6`), '
                   '%d survive Stage 1b, %d Stage 2 results, %s.'
                   % (n2[4], n2[2], n2[3], ', finished' if 'fibre n = 2 done' in doneflags else '',
                      ', '.join('n = %d %s' % (n, 'finished' if 'fibre n = %d done' % n in doneflags else ('running' if glob.glob(os.path.join(fd, 'n%d_[0-9]*.txt' % n)) else 'queued')) for n in (3, 4, 5, 6)),
                      ngr, nex, niso, ns1b, d2, ('systems on ' + ', '.join(withsys)) if sy else 'no systems'))
    text = '\n'.join(out)
    if '--update-readme' in sys.argv:
        p = os.path.join(d, 'PROGRESS_LOG.md')
        s = open(p).read()
        a = '<!-- progress:begin -->'; b = '<!-- progress:end -->'
        i = s.index(a) + len(a); j = s.index(b)
        s = s[:i] + '\n' + text + '\n' + s[j:]
        open(p, 'w').write(s)
    print(text)

main()
