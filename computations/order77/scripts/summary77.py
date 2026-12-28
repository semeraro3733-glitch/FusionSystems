#!/usr/bin/env python3
"""The outcome of the final run for all 113147 groups of order 7^7.
usage (in this directory):   python3 summary77.py
Reads
  ../data/stage1a.txt.xz   Stage 1a, one line per group: "<number>;<status>;<pass>;<reason, or invariants and candidates>"
  ../data/stage1a_reports.txt   the lines that run_stage1a.py printed for the ranges, with hashes
  ../data/stage1n.txt.xz   the rules (stage1n.g) for the groups that are left, one line per group: "<number>;<status>;<reason, or candidates>;<ms>"
  ../data/stage2.txt       the enumeration (run_stage2_77.g) for some of the groups that are left by the rules: "<number>;<number of fusion systems>;<number of Borel subgroups>;<ms>"
  ../data/survivors.txt    the groups that are left by the rules: "<number>;<number of fusion systems>;<how the group was treated>"
Checks that these files belong together and prints the number of groups for every step and every reason."""
import collections, hashlib, lzma, os, re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data'))
A = [l.rstrip('\n') for l in lzma.open('stage1a.txt.xz', 'rt')]
N = [l.rstrip('\n').split(';') for l in lzma.open('stage1n.txt.xz', 'rt')]
T = [l.rstrip('\n').split(';') for l in open('stage2.txt') if l[0] != '#']
S = [l.rstrip('\n').split(';', 2) for l in open('survivors.txt') if l[0] != '#']
R = [l.rstrip('\n') for l in open('stage1a_reports.txt') if l.startswith('ORDER77 1a ')]
short = lambda r: re.sub(r'order \d+', 'order p^k', re.sub(r'the centre: \d+ < rank \d+', 'the centre', r))

assert [l.split(';', 1)[0] for l in A] == [str(i) for i in range(1, 113148)], 'Stage 1a: a group is missing'
covered = 0
for r in R:         # the same line as in run_stage1a.py, computed again
    a, b = map(int, r.split()[2:4]); P = A[a - 1:b]; f = [l.split(';')[1:3] for l in P]
    c = [sum(x == ['reject', str(k)] for x in f) for k in range(3)]; s = sum(x[0] == 'survive' for x in f)
    assert a == covered + 1 and r == f"ORDER77 1a {a} {b} n={len(P)} rejected={c[0]}+{c[1]}+{c[2]} survive={s} problems={len(P) - sum(c) - s} hash={hashlib.sha256(''.join(l + chr(10) for l in P).encode()).hexdigest()[:16]}", r
    covered = b
assert covered == 113147, 'the ranges are not complete'
left = [l.split(';', 1)[0] for l in A if l.split(';')[1] == 'survive']
assert [x[0] for x in N] == left, 'Stage 1a and the rules are for different groups'
assert {x[1] for x in N} == {'reject', 'survive'}, 'there are open groups'
assert [x[0] for x in N if x[1] == 'survive'] == [x[0] for x in S], 'the survivors are different'
assert [x[:2] for x in T] == [x[:2] for x in S if x[2].startswith('Stage 2')], 'the lists for Stage 2 are different'

print(f'{len(A)} groups: {len(left)} are left by Stage 1a, {len(S)} by the rules (N1)-(N10), {sum(int(x[1]) > 0 for x in S)} have fusion systems, {sum(int(x[1]) for x in S)} fusion systems\n')
print('Stage 1a, reasons for the rejection:\n')
for r, n in collections.Counter(short(l.split(';')[3]) for l in A if l.split(';')[1] == 'reject').most_common(): print(f'{n:7d}  {r}')
print('\nThe rules, reasons for the rejection:\n')
for r, n in collections.Counter(short(x[2]) for x in N if x[1] == 'reject').most_common(): print(f'{n:7d}  {r}')
print('\nThe groups that are left, with the number of the fusion systems:\n')
for x in S: print(f'{x[1]:>5}  {x[0]:7s} {x[2]}')
print('\nThe ranges of Stage 1a (recomputed):\n')
for r in R: print(r)
