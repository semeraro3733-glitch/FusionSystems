# compare_desc.py (14 December 2026): compare the systems of a Stage 2 run in this directory (the "F: " lines of
# stage2_<label>.log) with the recorded result (logs/stage2_<label>_result.log, descriptions joined by " | ").
# Prints the differing descriptions, and whether they agree after the direct factors of every structure
# description (top-level " x ", outside brackets) are sorted.
#   run (from order39/): python3 -I validation/wquot/compare_desc.py <label> [<directory of the log>]
import re, sys

def split_top(s, sep=' x '):
    out, depth, cur, i = [], 0, '', 0
    while i < len(s):
        c = s[i]
        if c in '([':
            depth += 1
        elif c in ')]':
            depth -= 1
        if depth == 0 and s.startswith(sep, i):
            out.append(cur); cur = ''; i += len(sep); continue
        cur += c; i += 1
    out.append(cur)
    return out

def norm_struct(t):
    return ' x '.join(sorted(split_top(t.strip())))

def normalize(d):
    # Out_F(S) in "(...)" after "|Out_F(S)| = n", and "Out_F(E) = ... of order"
    d = re.sub(r'(\|Out_F\(S\)\| = \d+ \()(.*?)(\); essentials)', lambda m: m.group(1) + norm_struct(m.group(2)) + m.group(3), d)
    d = re.sub(r'(Out_F\(E\) = )(.*?)( of order)', lambda m: m.group(1) + norm_struct(m.group(2)) + m.group(3), d)
    return d

label = sys.argv[1]
# optional second argument (15 December 2026): the directory of the run's log, default validation/wquot
logdir = sys.argv[2] if len(sys.argv) > 2 else 'validation/wquot'
new = [l[3:].rstrip('\n') for l in open(logdir + '/stage2_' + label + '.log') if l.startswith('F: ')]
rec = open('logs/stage2_' + label + '_result.log').read().rstrip('\n').split(';', 3)
old = rec[3].split(' | ') if rec[1] != '0' else []
print('#C', label, ': new run', len(new), 'systems, recorded', rec[1])
same = new == old
print('#C', label, ': same descriptions', same)
if not same:
    for i, (a, b) in enumerate(zip(new, old)):
        if a != b:
            ta = set(re.findall(r'Out_F\(E\) = (.*?) of order', a)) | set(re.findall(r'\|Out_F\(S\)\| = \d+ \((.*?)\); ', a))
            tb = set(re.findall(r'Out_F\(E\) = (.*?) of order', b)) | set(re.findall(r'\|Out_F\(S\)\| = \d+ \((.*?)\); ', b))
            print('#C', label, ': system', i + 1, 'differs: this run', sorted(ta - tb), 'recorded', sorted(tb - ta))
    print('#C', label, ': same after sorting the direct factors',
          len(new) == len(old) and all(normalize(a) == normalize(b) for a, b in zip(new, old)))
