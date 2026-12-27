#!/usr/bin/env python3
# known.4 = Syl_3(Alt(21)) = W x C, W = C3 wr C3 = SmallGroup(81,7), C = C3 x W = SmallGroup(243,51) (13 December 2026).
# Reads run1.out (FSP_Identify3 of ident4.g: products and diagonal systems of the systems on W and on C, matched with
# the 72 stored systems of data/systems/known.4.g) and ref4.out (fusion systems of finite groups with Sylow 3-subgroup
# known.4, matched with the stored systems), and prints the table of the 72 systems with their realizability.
# The systems on W and C are those of order38/addendum/tables/sys_factors.tex (W_1..W_6, C_1..C_9 with their
# realizations); the numbering of AllFusionSystems in run1.out is mapped to these names by the automizers printed in
# run1.out (checked by hand, 13 December 2026, and by check_names below).  By Proposition p:products of the addendum a
# product or diagonal system is realizable if and only if its constituents are.
#   usage: python3 -I validation/known4_ident/summarize.py
import re, sys

import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../.."))  # the top directory of the repository
D = os.path.join(REPO, 'computations/order39/validation/known4_ident/')
W = {1: ('W_1', 'Alt(9)'), 2: ('W_2', None), 3: ('W_3', 'PSL_4(4)'), 4: ('W_4', 'PSL_4(4).2'), 5: ('W_5', 'Sym(9)'),
     6: ('W_6', None)}
C = {1: ('C_1', 'POmega_8^+(2)'), 2: ('C_2', None), 3: ('C_3', None), 4: ('C_4', 'Alt(12)'), 5: ('C_5', 'PSU_5(2)'),
     6: ('C_6', 'PSU_5(2):2'), 7: ('C_7', 'SO_8^+(2)'), 8: ('C_8', None), 9: ('C_9', 'Sym(12)')}
# index-2 pairs (sys_factors.tex): W_1 < W_5, W_3 < W_4, W_2 < W_6; C_1 < C_7, C_3 < C_8, C_4 < C_9, C_5 < C_6
SUB = {('W', 5): 1, ('W', 4): 3, ('W', 6): 2, ('C', 7): 1, ('C', 8): 3, ('C', 9): 4, ('C', 6): 5}
# the automizers which identify the names (substrings of the lines "[ 81, 7 ] #i: ..." and "[ 243, 51 ] #j: ...")
CHECK_W = {1: ['= 2 (C2)', 'S4 of order 24', '3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3)'],
           2: ['= 2 (C2)', 'essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]; |'],
           3: ['= 2 (C2)', 'S4 of order 24', '3^{1+2}_+ [1 S-class(es), N:E=3, Out_F(E) = SL(2,3)'],
           4: ['C2 x C2', 'C2 x S4', '3^{1+2}_+ [1 S-class(es), N:E=3, Out_F(E) = GL(2,3)'],
           5: ['C2 x C2', 'C2 x S4', '3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3)'],
           6: ['C2 x C2', 'essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; |']}
CHECK_C = {1: ['#12 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3)', 'of order 192]'],
           2: ['3^4 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3)', '3^3 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3)'],
           3: ['C2 x A5', '3^3 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3)'],
           4: ['of order 192]; 3^3', '3^3 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3)'],
           5: ['C2 x SL(2,3)', 'S5 of order 120'],
           6: ['C2 x GL(2,3) of order 96]; 3^4', 'C2 x S5 of order 240'],
           7: ['C2 x GL(2,3) of order 96]; 3^4', 'of order 384'],
           8: ['C2 x S5 of order 240', '3^3 [1 S-class(es), N:E=3, Out_F(E) = C2 x GL(2,3)'],
           9: ['of order 384]; 3^3', '3^3 [1 S-class(es), N:E=3, Out_F(E) = C2 x GL(2,3)']}


def main():
    out = open(D + 'run1.out').read().replace('\\\n', '')
    ok = True
    for tag, tab, chk in (('[ 81, 7 ]', W, CHECK_W), ('[ 243, 51 ]', C, CHECK_C)):
        for i, subs in chk.items():
            m = re.search(r'^\s+' + re.escape(tag) + ' #%d: (.*)$' % i, out, re.M)
            if not m or not all(s in m.group(1) for s in subs):
                print('name check failed for %s #%d' % (tag, i)); ok = False
    if not ok:
        sys.exit(1)
    rows = {}
    for m in re.finditer(r'^\s+product #(\d+) x #(\d+): stored \[ ?([\d, ]*)\]', out, re.M):
        i, j, ks = int(m.group(1)), int(m.group(2)), [int(x) for x in m.group(3).replace(' ', '').split(',') if x]
        if len(ks) != 1:
            print('product #%d x #%d: stored %s' % (i, j, ks)); sys.exit(1)
        real = W[i][1] is not None and C[j][1] is not None
        rows[ks[0]] = ('%s x %s' % (W[i][0], C[j][0]), real,
                       '%s x %s' % (W[i][1], C[j][1]) if real else 'exotic (%s)' % ', '.join(
                           n for n, g in (W[i], C[j]) if g is None))
    for m in re.finditer(r'^\s+diagonal \(#(\d+) x #(\d+)\)_diag: .*?stored \[ ?([\d, ]*)\]', out, re.M):
        i, j, ks = int(m.group(1)), int(m.group(2)), [int(x) for x in m.group(3).replace(' ', '').split(',') if x]
        if len(ks) != 1:
            print('diagonal #%d x #%d: stored %s' % (i, j, ks)); sys.exit(1)
        real = W[i][1] is not None and C[j][1] is not None
        rows[ks[0]] = ('(%s x %s)_diag' % (W[i][0], C[j][0]), real,
                       '(%s x %s).2 (the diagonal subgroup)' % (W[SUB[('W', i)]][1], C[SUB[('C', j)]][1]) if real
                       else 'exotic (%s)' % ', '.join(n for n, g in (W[i], C[j]) if g is None))
    m = re.search(r'not matched \(further\): \[ ?([\d, ]*)\]', out)
    if not m:
        print('run1.out is not complete'); sys.exit(1)
    further = [int(x) for x in m.group(1).replace(' ', '').split(',') if x]
    ref = {}
    cur = None
    for line in open(D + 'ref4.out'):
        mm = re.match(r'^(\S.*?): degree \d+', line)
        if mm:
            cur = mm.group(1)
        mm = re.match(r'^\s+= stored \[ ?([\d, ]*)\]', line)
        if mm and cur:
            for k in [int(x) for x in mm.group(1).replace(' ', '').split(',') if x]:
                ref.setdefault(k, []).append(cur)
    for k in further:
        rows[k] = ('further', k in ref, ', '.join(ref[k]) if k in ref else 'not identified')
    for k, gs in ref.items():
        if k not in further and k in rows:
            rows[k] = rows[k][:2] + (rows[k][2] + '; also ' + ', '.join(gs),)
    if sorted(rows) != list(range(1, 73)):
        print('not all 72 systems accounted for:', sorted(set(range(1, 73)) - set(rows))); sys.exit(1)
    nreal = sum(1 for r in rows.values() if r[1])
    print('known.4 = Syl_3(Alt(21)) = W x C (W = C3 wr C3, C = C3 x W): the 72 systems')
    print('%d products, %d diagonal systems, %d further; %d realizable, %d exotic' % (
        sum(1 for r in rows.values() if r[0].count(' x ') and not r[0].startswith('(')),
        sum(1 for r in rows.values() if r[0].startswith('(')), len(further), nreal, 72 - nreal))
    for k in range(1, 73):
        print('%2d  %-22s %-10s %s' % (k, rows[k][0], 'realizable' if rows[k][1] else 'exotic', rows[k][2]))


if __name__ == '__main__':
    main()
