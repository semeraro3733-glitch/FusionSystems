#!/usr/bin/env python3
# compare2.py: compares test2_off.out and test2_on.out (validation/outdata_smaller2/test2.g): per group the result line
# and the Info lines that do not depend on the representation of Out(P), without their times.
#   run (in order39): python3 -I validation/outdata_smaller2/compare2.py
import re, sys
KEYS = ('B-classes of proto-essential', 'classes of automizer candidates', 'automizer assignments',
        'candidate systems tested', 'isomorphism classes', 'focal subgroup', 'Aut(S)-classes')
def parse(path):
    groups, cur = {}, None
    for line in open(path, errors='replace'):
        line = line.rstrip('\n')
        m = re.match(r'#G (\S+) start', line)
        if m:
            cur = m.group(1); groups[cur] = {'lines': [], 'P': None, 'moved': 0, 'Q': None}; continue
        if cur is None: continue
        if line.startswith('#P '): groups[cur]['P'] = re.sub(r', \d+ ms$', '', line)
        elif line.startswith('#Q '): groups[cur]['Q'] = line
        elif 'moved from degree' in line: groups[cur]['moved'] += 1
        elif line.startswith('#I') and any(k in line for k in KEYS):
            groups[cur]['lines'].append(re.sub(r'\s*\(\d+ ms\)', '', line).strip())
    return groups
d = 'validation/outdata_smaller2/'
off, on = parse(d + 'test2_off.out'), parse(d + 'test2_on.out')
allsame = True
for g in off:
    a, b = off[g], on.get(g)
    if b is None: print(g, ': missing in the on run'); allsame = False; continue
    same = a['P'] == b['P'] and a['lines'] == b['lines']
    allsame &= same
    print(f"{g}: result same {a['P'] == b['P']}; {len(a['lines'])} invariant lines, same {a['lines'] == b['lines']}; "
          f"Out(P) moved in the on run {b['moved']} times\n  off {a['Q']}\n  on  {b['Q']}")
print('ALL SAME' if allsame else 'DIFFERENCES')
