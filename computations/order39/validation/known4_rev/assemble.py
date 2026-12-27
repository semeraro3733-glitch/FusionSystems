#!/usr/bin/env python3
"""validation/known4_rev/assemble.py (13 December 2026): the log, the result line and the systems file of known.4
(Syl_3(Alt(21))) from the merged checkpoint logs/stage2_known.4_ckpt.txt (merge.sh: the forward run, Borel subgroups
1-106, and the reverse worker, 331 down to 106), in the form that FS39_RunStage2 (scripts/stage2.g) writes.

The final run of final.sh was meant to read this checkpoint and write these files.  It could not: with the code of
13 December the setup enumerates the same 331 Borel subgroups (the same setup lines) in another order, so the header of
the checkpoint differs (H 331 17904629 instead of H 331 17852153; the header is a checksum of the Borel keys in their
order) and FS39_ReadCheckpoint rejects the file.  Both workers of 9 December had the same header, so their blocks
refer to one enumeration; together they cover it.  This script checks that (header, all 331 blocks, the block format of
FS39_ReadCheckpoint, no incomplete block) and writes:
  logs/stage2_known.4.log         the Borel lines of both workers in the order of the enumeration, the result, F lines
  logs/stage2_known.4_result.log  known.4;<k>;<ms>;<descriptions joined by " | ">
  data/systems/known.4.g          FS39_SYSTEMS as written by FS39_RunStage2
The time is the setup time of the reverse worker plus the times of the 331 Borel blocks.
usage: python3 -I validation/known4_rev/assemble.py [--dry-run]
"""
import os, sys

D = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
CK = os.path.join(D, 'logs/stage2_known.4_ckpt.txt')
FWD = os.path.join(D, 'logs/stage2_known.4_ckpt_fwd.txt')
REVLOG = os.path.join(D, 'logs/stage2_known.4_rev.log')
HDR = 'H 331 17852153'
dry = '--dry-run' in sys.argv

def blocks(path):
    lines = open(path).read().split('\n')
    if lines and lines[-1] == '':
        lines.pop()
    out, k = {}, 1
    while k < len(lines):
        w = lines[k].split(' ')
        if len(w) != 7 or w[0] != 'B':
            raise SystemExit('%s: line %d is not a block header: %r' % (path, k + 1, lines[k][:80]))
        i, n = int(w[1]), int(w[4])
        if k + 2 * n + 1 >= len(lines) or lines[k + 2 * n + 1] != 'E ' + w[1]:
            raise SystemExit('%s: block %d is not finished' % (path, i))
        descs, data = [], []
        for j in range(1, n + 1):
            f, d = lines[k + 2 * j - 1], lines[k + 2 * j]
            if not f.startswith('F: ') or not d.startswith('D: '):
                raise SystemExit('%s: block %d, system %d: no F/D line' % (path, i, j))
            descs.append(f[3:]); data.append(d[3:])
        if i in out:
            raise SystemExit('%s: block %d twice' % (path, i))
        out[i] = dict(size=int(w[2]), key=w[2] + ' ' + w[3], descs=descs, data=data, inc=w[5], ms=int(w[6]))
        k += 2 * n + 2
    return lines[0], out

hdr, bl = blocks(CK)
assert hdr == HDR, hdr
nb = int(HDR.split(' ')[1])
assert sorted(bl) == list(range(1, nb + 1)), 'missing blocks'
assert all(b['inc'] == '0' for b in bl.values()), 'an incomplete block'
_, fw = blocks(FWD)
src = {i: ('forward' if i in fw and i < 106 else 'reverse') for i in bl}
# Borel 106 was computed by both workers; merge.sh keeps the reverse block; they must agree
if 106 in fw:
    assert fw[106]['descs'] == bl[106]['descs'] and fw[106]['key'] == bl[106]['key'], 'Borel 106 differs'
rev = open(REVLOG).read().split('\n')
setup = [l for l in rev[:6] if l.startswith('# ') and ('candidate' in l or 'pattern32' in l or 'Aut(S)-classes' in l)]
st = [l for l in rev[:6] if 'Borel subgroups, 0 of them in the checkpoint (setup ' in l]
assert len(setup) == 3 and len(st) == 1, (setup, st)
setup_ms = int(st[0].split('(setup ')[1].split(' ')[0])
descs, data = [], []
for i in range(1, nb + 1):
    descs += bl[i]['descs']; data += bl[i]['data']
ms = setup_ms + sum(b['ms'] for b in bl.values())
for x in descs:
    assert '"' not in x and '\\' not in x and ' | ' not in x and ';' not in x.replace('; ', ''), x[:80]
print('known.4: %d Borel subgroups (forward %d, reverse %d), %d systems, %d ms (setup %d ms)'
      % (nb, sum(1 for i in src if src[i] == 'forward'), sum(1 for i in src if src[i] == 'reverse'), len(descs), ms, setup_ms))
print('Borel subgroups with systems:', ', '.join('%d (%d)' % (i, len(bl[i]['descs'])) for i in range(1, nb + 1) if bl[i]['descs']))
if dry:
    sys.exit(0)
log = ['# Stage 2 for the group known.4 of order 3^9'] + setup + [
    '# %d Borel subgroups, %d of them in the checkpoint (setup %d ms in the reverse worker)' % (nb, nb, setup_ms),
    '# assembled on 13 December 2026 by validation/known4_rev/assemble.py from the merged checkpoint (merge.sh) of the '
    'forward run (Borel subgroups 1-106, FusionSystems 1.2.11, started 04:51 UTC 9 December, commit a81e7ef8) and of the '
    'reverse worker (331 down to 106, from 08:52 UTC 9 December); both have the checkpoint header %s; with the code of '
    '13 December the setup enumerates the 331 Borel subgroups in another order (header H 331 17904629), so the run of '
    'final.sh could not read this checkpoint' % HDR]
for i in range(1, nb + 1):
    b = bl[i]
    log.append('# Borel %d/%d (|Out_F(S)| = %d): %d systems (%d ms) [%s worker]' % (i, nb, b['size'], len(b['descs']), b['ms'], src[i]))
log.append('# %d fusion systems (%d ms); systems rejected only by the complete saturation test: not recorded '
           '(the counts of the two workers are not in their checkpoints)' % (len(descs), ms))
log += ['F: ' + x for x in descs] + ['DONE']
open(os.path.join(D, 'logs/stage2_known.4.log'), 'w').write('\n'.join(log) + '\n')
open(os.path.join(D, 'logs/stage2_known.4_result.log'), 'w').write(
    'known.4;%d;%d;%s\n' % (len(descs), ms, ' | '.join(descs)))
with open(os.path.join(D, 'data/systems/known.4.g'), 'w') as out:
    out.write('# the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on the group known.4 of order 3^9 (data/groups): '
              'for each the description and the data of FS39_SystemData (scripts/stage2.g)\n')
    out.write('FS39_SYSTEMS := [\n')
    for x, d in zip(descs, data):
        out.write('rec( desc := "%s",\n     data := %s ),\n' % (x, d))
    out.write('];\n')
print('wrote logs/stage2_known.4.log, logs/stage2_known.4_result.log, data/systems/known.4.g')
