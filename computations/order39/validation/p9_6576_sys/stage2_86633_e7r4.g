# p9.86633 (helper B, u142; parent 2187#6576): Stage 2 (FS39_Stage2, current defaults) with the automizer candidates of the elementary abelian class
# E1 = 3^7 from scripts/e7r4.g (FS39_USE_E7R4; the argument in ../p9_89815/notes.md, whose hypotheses hold for 86633 by analyse_86633.out).  The candidates function of Stage 2 is
# wrapped: FS39_E7R4Candidates( S, P ) for a P of the e7r4 kind (it returns fail for every other P), the usual
# FS39_Stage2Candidates otherwise.  The GL_6(3) table includes the A6 correction of 14 December 2026
# (../gl_a6/README.md).
#   run: gap -q -b -o 6g -l ";<repo>/gap" -c 'SEED := 1; LOGFILE := "<abs path>";' validation/p9_6576_sys/stage2_86633_e7r4.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/e7r4.g" ) );
FS39_USE_E7R4 := true;
if IsBound( SEED ) then FS39_SEED := SEED; fi;
if not IsBound( FS38_A6ExtraRows ) or not IsBound( FS38_A6ExtraRows[6] ) then Error( "the GL_6(3) table without the A6 correction" ); fi;
FS39_Stage2CandidatesBase := FS39_Stage2Candidates;
FS39_Stage2Candidates := function( S, P )
    local r;
    r := FS39_E7R4Candidates( S, P );
    if r <> fail then return r; fi;
    return FS39_Stage2CandidatesBase( S, P );
end;
SetInfoLevel( InfoFusionSystems, 1 );
S := PcGroupCode( 351516655542247195672774854476554484362712458643437084499756110033108829932308316175110, 3^9 );
t := Runtime();
res := FS39_Stage2( S, "p9.86633", LOGFILE, Concatenation( LOGFILE, ".ckpt" ) );
Print( "#P p9.86633 seed ", FS39_SEED, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
if IsBound( FS39_E7R4Diag.candidates ) then
    Print( "#P e7r4: ", Length( FS39_E7R4Diag.candidates ), " candidates for E1, ", FS39_E7R4Diag.time, " ms; orbits ", FS39_E7R4Diag.orbits, "\n" );
fi;
Print( "#P DONE\n" );
QUIT;
