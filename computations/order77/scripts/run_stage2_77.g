#############################################################################
##
##  run_stage2_77.g   Stage 2 (enumeration of all saturated systems F with O_7(F) = 1 and O^7(F) = F, method of Parker and Semeraro) for the survivors of Stage 1b, order 7^7;
##                    one group per GAP process.
##  usage (in this directory):
##    gap -q -b -o 6g -l ";../../../gap" -c 'ID := 25468; DIR := "../data/stage2";' run_stage2_77.g < /dev/null
##  ID: the number of S in the library of the groups of order 7^FS76_N (default FS76_N = 7; FS76_N := 6 for the check on groups of order 7^6).
##  DIR: the directory for the results (DIR/logs and DIR/data/systems must exist): DIR/logs/stage2_<ID>.log, ..._ckpt.txt, ..._borels.g, ..._result.log and DIR/data/systems/<ID>.g
##  (FS76_RunStage2 of ../../order76/scripts/stage2.g, whose tables are those for p = 7).  A run that was interrupted continues from its checkpoint.
##  Stage 1a is FS76_Cheap of stage1b.g: FS58_Cheap (tests77.g), then the rules (N1)-(N10) of ../../order58/scripts/natural.g; only the candidates which are left are used.
##
FS76_P := 7; if not IsBound( FS76_N ) then FS76_N := 7; fi; if not IsBound( FS57_Seed ) then FS57_Seed := 1; fi;
FS76_DIR := DIR;; FS76_OutFSDivisor := 1; FS76_UseBorelFilter := true; FS76_LazyBorels := true; FS76_PersistBorels := true; FS76_Part := [ 0, 1 ];
LoadPackage( "FusionSystems", false );
Read( "common.g" ); Read( Concatenation( FS76_REPO, "/order76/scripts/stage2.g" ) ); Read( "tests77.g" ); Read( "../../order58/scripts/natural.g" ); LoadPackage( "autpgrp", false );; Read( "ut349.g" );
FS_Options.borelMethod := "auto"; SetInfoLevel( InfoFusionSystems, 2 );
# Stage 1a, then the rules (N1)-(N10) of natural.g; only the candidates which are left are used below (as in stage1b.g)
FS76_Cheap := function( S ) local c, r; c := FS58_Cheap( S ); if c.status <> "survive" then return c; fi; r := FSN_Reduce( S, FSN_Cands( c.cands ) );
  if r.reason <> fail then return rec( status := "reject", pass := 3, reason := r.reason ); fi; c.cands := c.cands{ r.left }; return c; end;;
# the random sources are fixed before Stage 1a (FS76_Stage2 resets them again before the setup), so that a rerun computes the same list of Borel subgroups
Reset( GlobalMersenneTwister, FS57_Seed ); Reset( GlobalRandomSource, FS57_Seed );
FS76_RunStage2( ID );;
QUIT;
