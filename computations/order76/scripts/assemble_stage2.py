#!/usr/bin/env python3
"""Assemble data/stage2.txt from the result files logs/stage2_<id>_result.log
of the survivors of Stage 1b (data/stage1b.txt) and print a summary.

Result lines written by GAP with line wrapping (a backslash at the end of a
line) are unwrapped.  A group without a result file, with a result marked
INCOMPLETE, or whose log does not end with DONE is reported.

usage: assemble_stage2.py [DIR]      (DIR: the directory with data/ and logs/, default: the directory order76)
"""
import os, re, sys

def main():
    d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    ids = [int(l.split(';')[0]) for l in open(os.path.join(d, 'data', 'stage1b.txt')) if l.split(';')[1] == 'survive']
    lines = []; missing = []; incomplete = []; notdone = []; total = 0; withsys = []; rejected = 0; ms = 0
    for i in ids:
        f = os.path.join(d, 'logs', 'stage2_%d_result.log' % i)
        if not os.path.exists(f) or os.path.getsize(f) == 0:
            missing.append(i); continue
        line = open(f).read().replace('\\\n', '').strip()
        w = line.split(';')
        if int(w[0]) != i:
            raise SystemExit('unexpected result file %s' % f)
        n = int(w[1]); total += n; ms += int(w[2])
        if n > 0:
            withsys.append((i, n))
            if len(line.split(';', 3)[3].split(' | ')) != n and not line.endswith(';INCOMPLETE'):
                raise SystemExit('number of descriptions in %s' % f)
        if line.endswith(';INCOMPLETE'):
            incomplete.append(i)
        log = open(os.path.join(d, 'logs', 'stage2_%d.log' % i)).read()
        if not log.rstrip().endswith('DONE'):
            notdone.append(i)
        m = re.findall(r'rejected only by the complete saturation test in this run: (\d+)', log)
        if m:
            rejected += int(m[-1])
        lines.append(line)
    with open(os.path.join(d, 'data', 'stage2.txt'), 'w') as out:
        for l in lines:
            out.write(l + '\n')
    print('Stage 1b survivors: %d; Stage 2 results: %d; missing: %s' % (len(ids), len(lines), missing))
    print('incomplete: %s; log without DONE: %s' % (incomplete, notdone))
    print('groups with fusion systems: %d; fusion systems: %d' % (len(withsys), total))
    print('  ' + ', '.join('%d: %d' % x for x in withsys))
    print('systems rejected only by the complete saturation test (last runs): %d; total time %.1f h' % (rejected, ms / 3.6e6))

main()
