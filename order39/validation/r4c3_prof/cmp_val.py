import sys, re
def load(p):
    s = open(p).read().replace('\\\n', '')
    s = '\n'.join(l for l in s.split('\n') if not l.startswith('#'))
    s = re.sub(r'\n\s*', ' ', s)                 # GAP breaks lines (with indentation) between objects
    out = []
    for chunk in re.split(r'(?=r\dc\d p)', s):
        chunk = re.sub(r'\s+', ' ', chunk).strip().replace('; ', ';').replace(' ;', ';')
        m = re.match(r'(r\dc\d) p ?(\d+) (\d+;.*);(\d+)$', chunk)
        if m: out.append(((m.group(1), int(m.group(2))), m.group(3), int(m.group(4))))
        elif chunk and not chunk.startswith('#'): print("unparsed:", chunk[:100])
    return out
a = load(sys.argv[1]); b = load(sys.argv[2])
n = min(len(a), len(b))
print("records:", len(a), len(b))
diff = [i for i in range(n) if a[i][:2] != b[i][:2]]
print("compared", n, "groups; different:", len(diff))
for i in diff[:10]: print(" ", a[i][:2], "|", b[i][:2])
fam = {}
for i in range(n):
    f = a[i][0][0]
    t = fam.setdefault(f, [0, 0, 0, 0])
    t[0] += 1; t[1] += a[i][2]; t[2] += b[i][2]; t[3] += (';survive;' in ';' + a[i][1])
for f, t in sorted(fam.items()):
    print(f, "groups", t[0], "survive", t[3], "new %.0f ms/group" % (t[1]/t[0]), "old %.0f ms/group" % (t[2]/t[0]))
