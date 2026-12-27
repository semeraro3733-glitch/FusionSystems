import sys, re
def parse(path):
    out = {}
    for l in open(path):
        l = l.rstrip('\n')
        if not l: continue
        f = l.split(';')
        lab = f[0]
        j = next((i for i, x in enumerate(f) if re.match(r'^k=', x)), None)
        t1b = t2 = 0
        if j is not None:
            t1b = int(f[j-2]); t2 = int(f[j+1].split()[0])
            key = f[1:j-2] + f[j-1:j+1] + f[j+2:]
        elif f[1] == '1b':
            t1b = int(f[-1]); key = f[1:-1]
        else:
            key = f[1:]
        out[lab] = (key, t1b, t2)
    return out
if __name__ == "__main__":
    a = parse(sys.argv[1]); b = parse(sys.argv[2])
    same = diff = 0; ta1 = tb1 = ta2 = tb2 = 0
    for lab in a:
        if lab not in b: print("missing in new:", lab); continue
        if a[lab][0] == b[lab][0]: same += 1
        else:
            diff += 1; print("DIFFERENT", lab); print("  ref:", ';'.join(a[lab][0])[:300]); print("  new:", ';'.join(b[lab][0])[:300])
        ta1 += a[lab][1]; tb1 += b[lab][1]; ta2 += a[lab][2]; tb2 += b[lab][2]
    print(f"{same} same, {diff} different, {len(b) - len([x for x in b if x in a])} extra; Stage 1b time {ta1/1000:.0f} s -> {tb1/1000:.0f} s; Stage 2 time {ta2/1000:.1f} s -> {tb2/1000:.1f} s")
