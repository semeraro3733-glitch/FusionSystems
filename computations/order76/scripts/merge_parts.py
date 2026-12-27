#!/usr/bin/env python3
"""Join the checkpoints of the parts of a Stage 2 run (FS76_Part, PART="r m" of
run_stage2.sh): logs/stage2_<id>_part<r>of<m>_ckpt.txt, r = 0, ..., m-1, into
logs/stage2_<id>_ckpt.txt.  All parts must have the same header (the same
list of Borel subgroups) and must be finished (PARTDONE in their logs), and
together they must contain every Borel subgroup exactly once.  A run of
Stage 2 without parts (with PERSIST=true, so that it reads the same list)
then writes the results from the joined checkpoint.

usage: merge_parts.py <id> <m> [DIR]
"""
import os, sys

def main():
    gid, m = sys.argv[1], int(sys.argv[2])
    d = sys.argv[3] if len(sys.argv) > 3 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    header = None; blocks = {}
    for r in range(m):
        base = os.path.join(d, 'logs', 'stage2_%s_part%dof%d' % (gid, r, m))
        log = open(base + '.log').read()
        if 'PARTDONE' not in log:
            sys.exit('part %d of %d is not finished' % (r, m))
        lines = open(base + '_ckpt.txt').read().split('\n')
        if header is None:
            header = lines[0]
        elif lines[0] != header:
            sys.exit('the parts have different lists of Borel subgroups: %s / %s' % (header, lines[0]))
        k = 1
        while k < len(lines):
            w = lines[k].split(' ')
            if len(w) != 7 or w[0] != 'B':
                break
            i, n = int(w[1]), int(w[4])
            if lines[k + 2 * n + 1] != 'E %d' % i:
                sys.exit('incomplete entry for the Borel subgroup %d in part %d' % (i, r))
            if (i - 1) % m != r or i in blocks:
                sys.exit('the Borel subgroup %d does not belong to part %d or occurs twice' % (i, r))
            blocks[i] = lines[k:k + 2 * n + 2]
            k += 2 * n + 2
    nb = int(header.split(' ')[1])
    missing = [i for i in range(1, nb + 1) if i not in blocks]
    if missing:
        sys.exit('%d Borel subgroups are missing, e.g. %s' % (len(missing), missing[:10]))
    with open(os.path.join(d, 'logs', 'stage2_%s_ckpt.txt' % gid), 'w') as f:
        f.write(header + '\n')
        for i in range(1, nb + 1):
            f.write('\n'.join(blocks[i]) + '\n')
    print('joined %d parts: %d Borel subgroups, %d systems' % (m, nb, sum(int(b[0].split(' ')[4]) for b in blocks.values())))

main()
