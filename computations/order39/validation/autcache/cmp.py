import sys, re
raw = open(sys.argv[1]).read().replace("\\\n", "")
raw = re.sub(r"# done[^\n]*\n?", "", raw)
recs = re.split(r"\n(?=(?:r\d+c\d+\.\d+|known\.\d+);)", "\n" + raw)
for rec in recs:
    rec = rec.strip()
    if not rec: continue
    label, k, rest = rec.split(";", 2)
    m = re.match(r"\s*(\d+)\s*;(.*)", rest, re.S)
    t, descs = m.group(1), m.group(2).replace("\n", "")
    off = open(f"logs/stage2_{label}_result.log").read().strip().replace("\\\n", "")
    ol = off.split(";", 3)
    od = ol[3].split(";INCOMPLETE")[0] if len(ol) > 3 else ""
    a = sorted(re.sub(r"\s+", " ", d).strip() for d in descs.split(" | ")) if descs.strip() else []
    b = sorted(re.sub(r"\s+", " ", d).strip() for d in od.split(" | ")) if od.strip() else []
    print(label, "new", k, "official", ol[1], "same descriptions" if a == b else "DIFFERENT", "time", t, "vs", ol[2])
    if a != b:
        for x in a:
            if x not in b: print("  only new:", x[:200])
        for x in b:
            if x not in a: print("  only official:", x[:200])
