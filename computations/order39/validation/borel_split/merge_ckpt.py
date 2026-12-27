#!/usr/bin/env python3
"""Join Stage 2 checkpoints of one group (validation/borel_split/notes.md).

    python3 -I merge_ckpt.py [--keys K ...] [--out OUT] MAIN PART [PART ...]

Each checkpoint is read exactly as FS39_ReadCheckpoint (scripts/stage2.g) reads it: the header line
'H <nb> <hash>', then blocks 'B <i> <key> <key> <k> <0|1> <ms>', k pairs of lines 'F: ...' and 'D: ...',
and 'E <i>'.  The reader stops at the first line that does not start a complete block (a block cut off by the
end of a run is not read), as GAP does; the lines after that point are reported and not used.

Checks: all checkpoints have the same header; a Borel subgroup in two checkpoints has the same key, the same
number of systems and the same F: and D: lines there (else nothing is written); with --keys, every key file
(logs/stage2_<label>_part<tag>_keys.txt of validation/borel_split/run_part.g) has the same header and the same
nb lines (key and, from version 2 of run_part.g on, fingerprint of each Borel subgroup), and every block has the
key of its number there.

With --out, the union is written to OUT (the blocks in the order of their numbers, each block as it is in the
first checkpoint that has it), through OUT.new and os.replace; an existing OUT is first copied to
OUT.bak.<UTC time>.  OUT may be MAIN.  Without --out nothing is written.  The summary lists the Borel subgroups
in none of the checkpoints, and those with systems.
"""
import os
import shutil
import sys
import time


def parse(path):
    lines = open(path).read().split("\n")
    if not lines or not lines[0].startswith("H "):
        sys.exit("%s: no header line" % path)
    hdr = lines[0]
    blocks = {}
    order = []
    k = 1
    stop = None
    while k < len(lines):
        w = lines[k].split(" ")
        if len(w) != 7 or w[0] != "B" or not w[1].isdigit() or not w[4].isdigit():
            stop = k
            break
        i, n = int(w[1]), int(w[4])
        if k + 2 * n + 1 >= len(lines) or lines[k + 2 * n + 1] != "E " + w[1]:
            stop = k
            break
        body = lines[k + 1:k + 2 * n + 1]
        ok = all(body[2 * j].startswith("F: ") and body[2 * j + 1].startswith("D: ") for j in range(n))
        if not ok:
            stop = k
            break
        if i in blocks:
            print("  %s: Borel %d twice (GAP keeps the later block)" % (path, i))
        else:
            order.append(i)
        blocks[i] = dict(key=w[2] + " " + w[3], n=n, inc=w[5], ms=int(w[6]), body=body,
                         raw=lines[k:k + 2 * n + 2])
        k += 2 * n + 2
    rest = [x for x in lines[stop:]] if stop is not None else []
    rest = [x for x in rest if x != ""]
    return hdr, blocks, rest


def ranges(xs):
    xs = sorted(xs)
    out = []
    for x in xs:
        if out and x == out[-1][1] + 1:
            out[-1][1] = x
        else:
            out.append([x, x])
    return ", ".join(str(a) if a == b else "%d-%d" % (a, b) for a, b in out) or "none"


def main(argv):
    keyfiles, out, files = [], None, []
    it = iter(argv)
    for a in it:
        if a == "--keys":
            keyfiles.append(next(it))
        elif a == "--out":
            out = next(it)
        else:
            files.append(a)
    if len(files) < 1:
        sys.exit(__doc__)
    parsed = [(f,) + parse(f) for f in files]
    hdr = parsed[0][1]
    nb = int(hdr.split(" ")[1])
    bad = False
    for f, h, blocks, rest in parsed:
        print("%s: %s, %d blocks (%s), %d systems%s" % (
            f, h, len(blocks), ranges(blocks), sum(b["n"] for b in blocks.values()),
            "; %d lines after the last complete block are not read" % len(rest) if rest else ""))
        if h != hdr:
            print("  ERROR: header %s differs from %s" % (h, hdr))
            bad = True
        for i in blocks:
            if i < 1 or i > nb:
                print("  ERROR: Borel %d outside 1..%d" % (i, nb))
                bad = True
    keys = None
    for kf in keyfiles:
        kl = [x for x in open(kf).read().split("\n") if x != ""]
        if kl[0] != hdr:
            print("ERROR: %s has the header %s" % (kf, kl[0]))
            bad = True
        kk = {}
        for x in kl[1:]:
            # "<i> <key: two words> [<fingerprint>]" (run_part.g; the fingerprint from its version 2 on)
            w = x.split(" ")
            kk[int(w[0])] = (w[1] + " " + w[2], " ".join(w[3:]))
        if sorted(kk) != list(range(1, nb + 1)):
            print("ERROR: %s does not have the keys 1..%d" % (kf, nb))
            bad = True
        if keys is None:
            keys = kk
        elif kk != keys:
            print("ERROR: %s differs from %s" % (kf, keyfiles[0]))
            bad = True
        else:
            print("%s: the same %d keys as %s" % (kf, nb, keyfiles[0]))
    union = {}
    src = {}
    for f, h, blocks, rest in parsed:
        for i, b in blocks.items():
            if keys is not None and b["key"] != keys.get(i, ("?", ""))[0]:
                print("ERROR: %s Borel %d has the key %s, the key files %s" % (f, i, b["key"], keys.get(i)))
                bad = True
            if i in union:
                a = union[i]
                if (a["key"], a["n"], a["body"]) != (b["key"], b["n"], b["body"]):
                    print("ERROR: Borel %d differs between %s and %s" % (i, src[i], f))
                    bad = True
                elif a["inc"] != b["inc"]:
                    print("ERROR: Borel %d: incomplete %s in %s, %s in %s" % (i, a["inc"], src[i], b["inc"], f))
                    bad = True
                else:
                    print("  Borel %d is in %s and %s with the same result" % (i, src[i], f))
            else:
                union[i] = b
                src[i] = f
    missing = [i for i in range(1, nb + 1) if i not in union]
    withsys = [(i, union[i]["n"]) for i in sorted(union) if union[i]["n"] > 0]
    inc = [i for i in sorted(union) if union[i]["inc"] != "0"]
    print("union: %d of %d Borel subgroups, %d systems; with systems: %s; incomplete: %s" % (
        len(union), nb, sum(b["n"] for b in union.values()),
        ", ".join("%d (%d)" % x for x in withsys) or "none", ranges(inc)))
    print("missing: %s" % ranges(missing))
    print("time in the union: %.1f h" % (sum(b["ms"] for b in union.values()) / 3.6e6))
    if bad:
        sys.exit("not written: errors above")
    if out is None:
        return
    text = hdr + "\n" + "".join("\n".join(union[i]["raw"]) + "\n" for i in sorted(union))
    if os.path.exists(out):
        bak = out + ".bak." + time.strftime("%Y%m%dT%H%M%SZ", time.gmtime())
        shutil.copy2(out, bak)
        print("copied %s to %s" % (out, bak))
    with open(out + ".new", "w") as fh:
        fh.write(text)
    os.replace(out + ".new", out)
    h2, b2, r2 = parse(out)
    assert h2 == hdr and sorted(b2) == sorted(union) and not r2
    print("wrote %s: %d blocks, %d bytes" % (out, len(b2), len(text)))


if __name__ == "__main__":
    main(sys.argv[1:])
