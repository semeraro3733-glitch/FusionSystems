#!/bin/sh
# validation/known4_rev/merge.sh: merge the checkpoint of the reverse worker (logs/stage2_known.4_ckpt_rev.txt) into
# that of the forward run (logs/stage2_known.4_ckpt.txt), after the reverse worker has written "MET i" and the forward
# run has been stopped (9 December 2026).  It checks that both files have the same header, keeps the forward file as
# it was (logs/stage2_known.4_ckpt_fwd.txt), drops an unfinished last block of the forward file, and checks that the
# merged file has all Borel subgroups.  Then the forward run is started again (final.sh): it finds every Borel
# subgroup in the checkpoint and writes the log, the result and the systems file.
DIR=$(cd "$(dirname "$0")/../.." && pwd); cd "$DIR" || exit 1
F=logs/stage2_known.4_ckpt.txt; R=logs/stage2_known.4_ckpt_rev.txt
grep -q '^MET' logs/stage2_known.4_rev.log || { echo "merge.sh: the reverse worker has not met the forward run"; exit 1; }
pgrep -f 'FS39_RunStage1b2Batch[(] "known", 0, \[ 4 \]' > /dev/null && { echo "merge.sh: a Stage 2 process of known.4 is still running"; exit 1; }
[ "$(head -1 "$F")" = "$(head -1 "$R")" ] || { echo "merge.sh: the headers differ"; exit 1; }
[ -f logs/stage2_known.4_ckpt_fwd.txt ] || cp "$F" logs/stage2_known.4_ckpt_fwd.txt
python3 -I - "$F" "$R" <<'PY'
import sys
f, r = sys.argv[1], sys.argv[2]
def blocks(path):
    lines = open(path).read().split('\n')
    if lines and lines[-1] == '':
        lines.pop()
    hdr, out, k = lines[0], [], 1
    while k < len(lines):
        w = lines[k].split(' ')
        if len(w) != 7 or w[0] != 'B':
            break
        n = int(w[4])
        if k + 2 * n + 1 >= len(lines) or lines[k + 2 * n + 1] != 'E ' + w[1]:
            break
        out.append((int(w[1]), lines[k:k + 2 * n + 2]))
        k += 2 * n + 2
    return hdr, out, len(lines) - k
hf, bf, restf = blocks(f)
hr, br, restr = blocks(r)
assert hf == hr
nb = int(hf.split(' ')[1])
have = {}
for i, b in bf + br:
    have[i] = b
missing = [i for i in range(1, nb + 1) if i not in have]
print('forward blocks', len(bf), '(unfinished lines dropped:', restf, ') reverse blocks', len(br), '(unfinished lines:', restr, ')')
print('Borel subgroups in the merged checkpoint:', len(have), 'of', nb, '; missing:', missing[:20])
with open(f + '.new', 'w') as out:
    out.write(hf + '\n')
    for i in sorted(have):
        out.write('\n'.join(have[i]) + '\n')
PY
[ -s "$F.new" ] && mv "$F.new" "$F" && echo "merged into $F"
