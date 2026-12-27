#!/usr/bin/env python3
"""Compare the re-run of Stage 2 for the order 3^8 with the complete
saturation test (validation/3_8_recheck or the directory OUT38 of the environment, scripts/recheck_38.sh) with the
published results ../order38/data/snapshot/stage2.txt: the number of systems
and the multiset of their descriptions for every group with systems (the
direct factors in the structure descriptions of GAP are sorted: their order
depends on the generators).
"""
import os, glob, re

def split_top(s, sep):
    """split s at the occurrences of sep outside parentheses"""
    parts = []; depth = 0; cur = ''; i = 0
    while i < len(s):
        if s[i] == '(':
            depth += 1
        elif s[i] == ')':
            depth -= 1
        if depth == 0 and s.startswith(sep, i):
            parts.append(cur); cur = ''; i += len(sep); continue
        cur += s[i]; i += 1
    parts.append(cur)
    return parts

def norm_group(desc):
    """StructureDescription lists the direct factors in an order which depends on the generators: sort them"""
    return ' x '.join(sorted(split_top(desc, ' x ')))

def norm(line):
    line = re.sub(r'\|Out_F\(S\)\| = (\d+) \((.*?)\); essentials',
                  lambda m: '|Out_F(S)| = %s (%s); essentials' % (m.group(1), norm_group(m.group(2))), line)
    line = re.sub(r'Out_F\(E\) = (.*?) of order (\d+)\]',
                  lambda m: 'Out_F(E) = %s of order %s]' % (norm_group(m.group(1)), m.group(2)), line)
    return line

def orders_only(line):
    """the description with the structure descriptions removed (StructureDescription is not canonical:
    a soluble group of order 1536 came out with two different descriptions)"""
    line = re.sub(r'\|Out_F\(S\)\| = (\d+) \((.*?)\); essentials', lambda m: '|Out_F(S)| = %s; essentials' % m.group(1), line)
    line = re.sub(r'Out_F\(E\) = (.*?) of order (\d+)\]', lambda m: 'Out_F(E) of order %s]' % m.group(2), line)
    return line

def main():
    d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    old = {}
    for line in open(os.path.join(d, '..', 'order38', 'data', 'snapshot', 'stage2.txt')):
        w = line.rstrip('\n').split(';', 3)
        if len(w) > 3 and int(w[1]) > 0:
            old[int(w[0])] = sorted(norm(x) for x in w[3].split(' | '))
    done = 0; systems = 0; ok = True; rej = 0
    out = os.environ.get('OUT38', os.path.join(d, 'validation', '3_8_recheck'))
    for f in sorted(glob.glob(os.path.join(out, 'stage2_*_result.log'))):
        w = open(f).read().rstrip('\n').split(';', 3)
        i = int(w[0]); rest, r = w[3].rsplit(';', 1)
        new = sorted(norm(x) for x in rest.split(' | ')) if int(w[1]) > 0 else []
        same = old.get(i, []) == new
        same2 = sorted(orders_only(x) for x in old.get(i, [])) == sorted(orders_only(x) for x in new)
        print('SmallGroup(3^8,%d): %d systems (published: %d), rejected only by the complete test: %s, descriptions equal: %s, equal up to the names of the groups Out_F: %s, %.1f min'
              % (i, len(new), len(old.get(i, [])), r, same, same2, int(w[2]) / 60000))
        done += 1; systems += len(new); rej += int(r); ok = ok and same2
    print('%d of %d groups re-run, %d of %d systems, %d rejected only by the complete test; all descriptions equal (up to the names of the groups Out_F): %s'
          % (done, len(old), systems, sum(len(v) for v in old.values()), rej, ok))

main()
