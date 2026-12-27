import sys, re
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../.."))  # the top directory of the repository
src = open(os.path.join(REPO, 'computations/order39/scripts/stage2.g')).read()
start = src.index('FS39_Stage2 := function( S, name, logfile, ckfile )\n')
end = src.index('\nend;\n', start) + len('\nend;\n')
f = src[start:end]
def rep(old, new, count=1):
    global f
    assert f.count(old) == count, (old, f.count(old))
    f = f.replace(old, new)
rep('    local log, t, cheap, opts, d, inc, msgs, descs, data, keys, hdr, done, ck, i, k, b, tb, res, di, ms, nb, rej, pf, pec, uold, ures, ur;\n',
    '    local log, t, cheap, opts, d, inc, msgs, descs, data, keys, hdr, done, ck, i, k, b, tb, res, di, ms, nb, rej, pf, pec, uold, ures, ur, fwdck, other;\n')
rep('    PrintTo( logfile, "" );\n',
    '    # (reverse worker) the log and the checkpoint of this worker; the checkpoint of the forward run is only read\n'
    '    fwdck := ckfile; logfile := FS39_REV_LOG; ckfile := FS39_REV_CKPT;\n'
    '    PrintTo( logfile, "" );\n')
rep('        log( "# ", nb, " Borel subgroups, ", Number( done ), " of them in the checkpoint (setup ", Runtime() - t, " ms)" );\n',
    '        log( "# ", nb, " Borel subgroups, ", Number( done ), " of them in the checkpoint (setup ", Runtime() - t, " ms)" );\n'
    '        other := FS39_ReadCheckpoint( fwdck, hdr, keys );\n'
    '        if other = fail then log( "# the forward checkpoint ", fwdck, " does not match these Borel subgroups: stop" ); log( "MISMATCH" ); QuitGap( 1 ); fi;\n'
    '        log( "# reverse worker: Borel subgroups from ", nb, " down; the forward checkpoint ", fwdck, " has ", Number( other ), " of them" );\n')
rep('        for i in [ 1 .. nb ] do\n', '        for i in Reversed( [ 1 .. nb ] ) do\n')
rep('                b := d.borels[i];\n                FS_Diagnostics.incomplete := false;\n',
    '                other := FS39_ReadCheckpoint( fwdck, hdr, keys );\n'
    '                if other <> fail and IsBound( other[i] ) then\n'
    '                    log( "# Borel ", i, " is in the forward checkpoint: the two workers have met (", Number( done ), " Borel subgroups from this worker in ", ckfile, ")" );\n'
    '                    log( "MET ", i );\n'
    '                    QuitGap( 0 );\n'
    '                fi;\n'
    '                b := d.borels[i];\n                FS_Diagnostics.incomplete := false;\n')
rep('        ms := ms + Sum( List( Filtered( [ 1 .. nb ], i -> IsBound( done[i] ) ), i -> done[i].ms ) );\n',
    '        log( "# all ", nb, " Borel subgroups done by this worker" ); log( "MET 0" ); QuitGap( 0 );\n'
    '        ms := ms + Sum( List( Filtered( [ 1 .. nb ], i -> IsBound( done[i] ) ), i -> done[i].ms ) );\n')
hdr = '''#############################################################################
##
##  rev.g   A second worker for the Borel loop of Stage 2 of known.4, from the last Borel subgroup down
##
##  9 December 2026.  The Stage 2 run of known.4 (Syl_3(Alt(21))), started at about 04:53 UTC, goes through
##  its 331 Borel subgroups in order, writing logs/stage2_known.4_ckpt.txt.  This file replaces FS39_Stage2 of
##  scripts/stage2.g by a copy (made by validation/known4_rev/mkrev.py) that differs in four places only:
##    * it writes its log to FS39_REV_LOG and its checkpoint to FS39_REV_CKPT, and only reads the checkpoint
##      of the forward run (the file name FS39_RunStage2 passes);
##    * it stops at once if the forward checkpoint has another header, i.e. if the setup found another list
##      of Borel subgroups (the header holds their number and a hash of their keys);
##    * it takes the Borel subgroups from the last one down, and before each one it reads the forward
##      checkpoint again: if that has the Borel subgroup, the two workers have met, and it stops ("MET i");
##    * it stops after the Borel loop.
##  The two checkpoints are then merged (validation/known4_rev/merge.sh) and the forward run is started again
##  from the merged checkpoint, which gives the log, the result and the systems file as usual.
##
#############################################################################
'''
open(os.path.join(REPO, 'computations/order39/validation/known4_rev/rev.g'), 'w').write(hdr + '\n' + f)
print(len(f.splitlines()), 'lines')
