import re, sys
def sigs(path):
    out = []
    for line in open(path):
        if not line.startswith('F:'): continue
        m = re.match(r'F: \|Out_F\(S\)\| = (\d+)', line)
        outfs = int(m.group(1))
        ess = re.findall(r'(5\^[^\[]*?|5x[^\[]*?)\s*\[(\d+) S-class\(es\), N:E=(\d+), Out_F\(E\) = .*? of order (\d+)\]', line)
        ess = sorted((e[0].strip().lstrip('; ').split(': ')[-1].strip(), int(e[1]), int(e[2]), int(e[3])) for e in ess)
        out.append((outfs, tuple(ess)))
    return sorted(out)
a, b = sigs(sys.argv[1]), sigs(sys.argv[2])
print(len(a), len(b), "same signatures" if a == b else "DIFFERENT signatures")
if a != b:
    for x in a:
        if x not in b: print("only old:", x)
    for x in b:
        if x not in a: print("only new:", x)
