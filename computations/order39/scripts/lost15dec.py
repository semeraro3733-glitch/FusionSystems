#!/usr/bin/env python3
# lost15dec.py (25 December 2026): the Stage 1b lines lost in the stop of 15-25 December 2026.
#
# All sessions stopped at about 02:36 UTC on 15 December (weekly usage limit) and every container was replaced
# before they resumed on 25 December.  The Stage 1b files data/stage1b/<fam>.txt of the families p9, p3, q425, q453,
# q469 and q440 were git-ignored (scripts/publish.sh adds them only for the families r<r>c<c> that it lists as done),
# so the lines computed on this machine are lost (and those of q9302, whose Stage 1a file is data/stage1a/q9302.txt).  What survives: the Stage 1a unit files and code files of the
# units computed here, the Stage 2 result logs of every group whose Stage 2 ended before the last automatic
# publication (03:33 UTC, 15 December), the records of the helper sessions (data/helpers/<fam>.txt), and the
# counts of the README at 03:33 UTC (Stage 1b done / survive: p9 35925 / 15261, p3 6403 / 388, q425 27190 / 2914,
# q453 7670 / 513, q469 1318 / 270, q440 493 / 0).
#
# Stage 1b had been run on every Stage 1a survivor of these families (in p9 on all but 203 groups of the IDs
# 128145-135430, see below), and every group that survived Stage 1b went to Stage 2.  So a Stage 1a survivor of a
# unit computed here, which no helper record covers, survived Stage 1b exactly if it has a Stage 2 result (or is one
# of the groups whose Stage 2 was still running: p3.21759, p3.21840).  This script writes these inferred lines to
# data/stage1b/<fam>_lost15dec.txt, as "<ID>;survive;..." or "<ID>;reject;...", with the reason of a rejection
# marked as lost; scripts/progress.py counts such a line only while the ID has no real line in data/stage1b.  The
# real lines can be recomputed (Stage 1b of the same group) when cores are free.
# p9: the 538 Stage 1a survivors with 128145 <= ID <= 135430 (units 188-190) are left out: 203 of them had no
# Stage 1b line at the stop (helper C's batch, also lost) and the lines of the other 335 are lost, but which 335 is
# not known; helper C reruns Stage 1b (and Stage 2) on all 538 from 25 December.
#   usage (in order39): python3 scripts/lost15dec.py [--write]
import glob, gzip, os, re, sys

D = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FAMS = ['p9', 'p3', 'q425', 'q453', 'q469', 'q440', 'q9302']
README = {'p9': (35925, 15261), 'p3': (6403, 388), 'q425': (27190, 2914), 'q453': (7670, 513), 'q469': (1318, 270),
          'q440': (493, 0), 'q9302': (971, 181)}
RUNNING = {'p3': {21759, 21840}}
SKIP = {'p9': range(128145, 135431)}


def unit_survivors(fam, u):
    f = os.path.join(D, 'data', 'stage1a', fam, 'u%s.txt.gz' % u)
    if not os.path.exists(f):
        return None
    with gzip.open(f, 'rt') as g:
        return [int(x.split(';', 1)[0]) for x in g if x.split(';')[1:2] == ['survive']]


def main():
    write = '--write' in sys.argv
    for fam in FAMS:
        # the IDs whose Stage 1b is in a helper record (as in progress.stage1b_counts)
        cov = set(); sres = set()
        hf = os.path.join(D, 'data', 'helpers', fam + '.txt')
        recs = [l.split() for l in open(hf)] if os.path.exists(hf) else []
        surv = {w[1]: ([] if w[6] == '-' else [int(x) for x in w[6].split(',')]) for w in recs if w and w[0] == 'A'}
        for w in recs:
            if w and w[0] == 'B':
                su = surv.get(w[1])
                if su is None:
                    su = unit_survivors(fam, w[1]) or []
                cov.update(su)
            if w and w[0] == 'S':
                for p in w[2].split(','):
                    sres.add(int(p.split(':')[0]))
        here = set()
        f1b = os.path.join(D, 'data', 'stage1b', fam + '.txt')
        if os.path.exists(f1b):
            here = {int(l.split(';', 1)[0]) for l in open(f1b) if l.split(';', 1)[0].isdigit()}
        lost = set()
        plain = os.path.join(D, 'data', 'stage1a', fam + '.txt')
        if not os.path.isdir(os.path.join(D, 'data', 'stage1a', fam)) and os.path.exists(plain):
            lost.update(int(x.split(';', 1)[0]) for x in open(plain) if x.split(';')[1:2] == ['survive'])
        for u in glob.glob(os.path.join(D, 'data', 'stage1a', fam, 'u*.txt.gz')):
            m = re.search(r'/u(\d+)\.txt\.gz$', u)
            if not m:
                continue
            lost.update(unit_survivors(fam, m.group(1)))
        lost -= cov; lost -= here
        if fam in SKIP:
            lost = {i for i in lost if i not in SKIP[fam]}
        res = {i for i in lost if os.path.exists(os.path.join(D, 'logs', 'stage2_%s.%d_result.log' % (fam, i)))}
        run = RUNNING.get(fam, set()) & lost
        ns = len(res | run | (sres & lost))
        lines = []
        for i in sorted(lost):
            if i in res:
                lines.append('%d;survive;(Stage 1b line lost in the stop of 15 December 2026; the group survived Stage 1b: '
                             'Stage 2 result logs/stage2_%s.%d_result.log)' % (i, fam, i))
            elif i in run or i in sres:
                lines.append('%d;survive;(Stage 1b line lost in the stop of 15 December 2026; the group survived Stage 1b: '
                             'its Stage 2 was running)' % i)
            else:
                lines.append('%d;reject;(Stage 1b line lost in the stop of 15 December 2026; the group was rejected by '
                             'Stage 1b, by the counts of 03:33 UTC; the reason is not known)' % i)
        print('%s: %d lost lines here (%d survive), %d IDs covered by helper records, %d real lines here; README at '
              '03:33 UTC 15 Dec: %d done, %d survive' % (fam, len(lost), ns, len(cov), len(here), *README[fam]))
        if write:
            out = os.path.join(D, 'data', 'stage1b', fam + '_lost15dec.txt')
            with open(out + '.new', 'w') as g:
                g.write(''.join(l + '\n' for l in lines))
            os.replace(out + '.new', out)


if __name__ == '__main__':
    main()
