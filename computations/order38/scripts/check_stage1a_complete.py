#!/usr/bin/env python3
"""Completeness check of the Stage 1a sweep (data/stage1a/part_*.txt):
every library number 1..1396077 must occur exactly once with a complete
line (status reject, survive or error).  Prints the number of ids found,
the duplicates, the missing ids (as ranges) and the error lines.
    python3 -I scripts/check_stage1a_complete.py
"""
import glob, os, collections

N = 1396077
base = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
count = collections.Counter()
errors = []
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
            cur = ""
            if len(p) >= 3 and p[0].isdigit() and p[1] in ("reject", "survive", "error"):
                gid = int(p[0])
                count[gid] += 1
                if p[1] == "error":
                    errors.append(gid)

dups = sorted(g for g, c in count.items() if c > 1)
missing = [g for g in range(1, N + 1) if g not in count]
ranges = []
for g in missing:
    if ranges and ranges[-1][1] == g - 1:
        ranges[-1][1] = g
    else:
        ranges.append([g, g])
print("ids with a result: %d of %d" % (len(count), N))
print("duplicates: %d %s" % (len(dups), dups[:20]))
print("missing: %d in %d ranges %s" % (len(missing), len(ranges), ranges[:20]))
print("errors: %d %s" % (len(errors), errors[:20]))
print("COMPLETE" if not missing and not errors else "INCOMPLETE")
