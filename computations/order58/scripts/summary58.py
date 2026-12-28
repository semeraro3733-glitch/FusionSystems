#!/usr/bin/env python3
"""The outcome of the final run for all groups of order 5^8 (class at least 3) that are left by the test with the automorphism.
usage (in this directory):   python3 summary58.py
Reads ../data/lists/after_al.txt.xz (the list of the groups), ../data/stage1n.txt.xz (the output of the stage 1n of run_list58.py for the whole list, in the same order; line:
"<id>;<status>;<pass>;<ms>;<reason, or invariants and candidates>") and ../data/survivors.txt ("<id>;<number of fusion systems>;<S, and how it was treated>").
Checks that the three files belong together, and prints the number of groups for every reason, the survivors, and for every third of the list (the parts of the three
computers) the line that run_list58.py prints at the end, with a hash of the lines without the times."""
import collections, hashlib, lzma, os, re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data'))
ids = [l.split(';')[0] for l in lzma.open('lists/after_al.txt.xz', 'rt')]
L = [l.rstrip('\n').split(';') for l in lzma.open('stage1n.txt.xz', 'rt')]
S = [l.rstrip('\n').split(';', 2) for l in open('survivors.txt') if l[0] != '#']
assert [x[0] for x in L] == ids and len(set(ids)) == len(ids), 'the lists of the groups are different'
assert {x[1] for x in L} == {'reject', 'survive'}, 'there are open groups'
assert [x[0] for x in L if x[1] == 'survive'] == [x[0] for x in S], 'the survivors are different'
C = collections.Counter(re.sub(r'subgroup of order \d+', 'subgroup', re.sub(r'the centre: \d+ < rank \d+', 'the centre', x[4])) for x in L if x[1] == 'reject')
print(f'{len(L)} groups, {sum(C.values())} rejected, {len(S)} left\n')
for r, n in C.most_common(): print(f'{n:5d}  {r}')
print('\nThe groups that are left, with the number of the fusion systems:\n')
for x in S: print(f'{x[1]:>5}  {x[0]:35s} {x[2]}')
print()
for i in range(3):
    P = [x for k, x in enumerate(L, 1) if k % 3 == i]; n = sum(x[1] == 'survive' for x in P)
    h = hashlib.sha256(''.join(';'.join(x[:3] + x[4:]) + '\n' for x in P).encode()).hexdigest()[:16]
    print(f'ORDER58 1n rep.{i} groups={len(P)} reject={len(P)-n} survive={n} missing=0 hash={h}')
