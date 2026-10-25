#!/usr/bin/env python3
"""Archive of the Stage 1a output in git (the part files themselves are not
tracked).  The library numbers 1..1396077 are cut into blocks of 50 000; a
block is written, once, to data/archive/stage1a_<first>_<last>.txt.gz as soon
as every id in it has a complete line in data/stage1a/part_*.txt.

    python3 -I scripts/archive_stage1a.py            # write the complete blocks
    python3 -I scripts/archive_stage1a.py --restore  # after a loss of the part files

--restore writes the archived lines back: ids up to MAIN_LAST into
data/stage1a/part_<r>.txt with r = (id - 1) mod 4 (the four processes of
run_stage1a.sh), the others into part_t<r>.txt (the tail processes), so that
the sweep resumes after the last archived block.  Existing part files are
left alone.
"""
import glob, gzip, os, sys

N = 1396077
BLOCK = 50000
MAIN_LAST = 1350000          # run_stage1a.sh 4 1350000; the tail 1350001.. runs separately
base = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
arch = os.path.join(base, "data", "archive")
os.makedirs(arch, exist_ok=True)

def blocks():
    a = 1
    while a <= N:
        yield a, min(a + BLOCK - 1, N)
        a += BLOCK

def archived():
    have = {}
    for fn in glob.glob(os.path.join(arch, "stage1a_*_*.txt.gz")):
        a, b = os.path.basename(fn)[len("stage1a_"):-len(".txt.gz")].split("_")
        have[(int(a), int(b))] = fn
    return have

def read_parts():
    lines = {}
    for fn in sorted(glob.glob(os.path.join(base, "data", "stage1a", "part_*.txt"))):
        cur = ""
        with open(fn) as f:
            for line in f:
                line = line.rstrip("\n")
                if line.endswith("\\"):
                    cur += line[:-1]
                    continue
                cur += line
                p = cur.split(";")
                if len(p) >= 3 and p[0].isdigit() and p[1] in ("reject", "survive", "error"):
                    lines[int(p[0])] = cur
                cur = ""
    return lines

if len(sys.argv) > 1 and sys.argv[1] == "--restore":
    out = {}
    for (a, b), fn in sorted(archived().items()):
        with gzip.open(fn, "rt") as f:
            for line in f:
                gid = int(line.split(";")[0])
                name = "part_%d.txt" % ((gid - 1) % 4) if gid <= MAIN_LAST else "part_t%d.txt" % ((gid - 1) % 4)
                out.setdefault(name, []).append((gid, line))
    for name, rows in sorted(out.items()):
        path = os.path.join(base, "data", "stage1a", name)
        if os.path.exists(path):
            print("exists, left alone:", name)
            continue
        rows.sort()
        with open(path, "w") as f:
            for gid, line in rows:
                f.write(line if line.endswith("\n") else line + "\n")
        print("restored", name, len(rows), "lines, last id", rows[-1][0])
    sys.exit(0)

have = archived()
lines = read_parts()
written = []
for a, b in blocks():
    if (a, b) in have:
        continue
    if all(g in lines for g in range(a, b + 1)):
        fn = os.path.join(arch, "stage1a_%07d_%07d.txt.gz" % (a, b))
        with gzip.open(fn, "wt") as f:
            for g in range(a, b + 1):
                f.write(lines[g] + "\n")
        written.append(os.path.basename(fn))
print("blocks archived now: %d %s; in the archive: %d of %d" % (len(written), written, len(have) + len(written), len(list(blocks()))))
