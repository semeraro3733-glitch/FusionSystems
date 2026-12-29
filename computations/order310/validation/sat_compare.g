#############################################################################
##
##  sat_compare.g   the saturation test of ../scripts/saturation.g (REDUCTION.md, 11.6) against the complete test of the package:  the enumeration
##                  (Stage 2) is made for groups with known fusion systems, and every system that is tested there is tested in both ways
##
##  Start in this directory:   gap -q -b -o 4g -l ";../../../gap" sat_compare.g
##  Variables: DIRS (list of folders of results/, default 3_4 ... 3_7), MODD, RESD (every MODD-th group), SKIP (list of names), WORK (folder for the logs)
##  Output:  R <folder> <group> known <number of systems> found <number> ...; so far: number of tested systems, of saturated ones, of those that only the
##           complete test of the package rejects (its test "invariant" does not), of differences between the two tests, and the times
##           DIFF ...  for each difference;   END ...
##
SetPrintFormattingStatus( "*stdout*", false );; SetInfoLevel( InfoWarning, 0 );; LoadPackage( "FusionSystems", false );;
if not IsBound( DIRS ) then DIRS := [ "3_4", "3_5", "3_6", "3_7" ]; fi; if not IsBound( MODD ) then MODD := 1; RESD := 0; fi;
if not IsBound( SKIP ) then SKIP := []; fi; if not IsBound( WORK ) then WORK := "/tmp"; fi; if not IsBound( SCRIPTS ) then SCRIPTS := "../scripts/"; fi;
STAGES := [ ];; LINES := [ ];; INFILE := Filename( DirectoryCurrent(), "sat_compare.g" );; OUT := Concatenation( WORK, "/x.txt" );; NN := 10;;
i := StringFile( Concatenation( SCRIPTS, "stages.g" ) );; ChangeDirectoryCurrent( SCRIPTS );; Read( InputTextString( i{[ 1 .. PositionSublist( i, "if LINES = fail then" ) - 1 ]} ) );;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" ), "../../../results/load.g" ) );;
CMP_New := S1_SatClosed;;    # tree.g calls S1_SatClosed( F )
CMP := rec( tested := 0, yes := 0, inv := 0, diff := 0, tnew := 0, told := 0 );;
S1_SatClosed := function( F )
    local G, r, s, t, u;
    CMP.tested := CMP.tested + 1;
    # a second copy, so that the two tests do not share nodes
    G := FusionSystem( F!.S, F!.autSgens, F!.ess, F!.essauts ); if IsBound( F!.cpl ) then G!.cpl := F!.cpl; fi;
    t := Runtime(); s := CMP_New( G ); CMP.tnew := CMP.tnew + Runtime() - t;
    t := Runtime(); r := FS_IsSaturatedWithReason( F, "complete" ); CMP.told := CMP.told + Runtime() - t;
    if r[1] then CMP.yes := CMP.yes + 1; fi;
    if r[1] <> s[1] then CMP.diff := CMP.diff + 1; Print( "DIFF old ", r, " new ", s, "\n" ); fi;
    if not r[1] then
        u := FS_IsSaturatedWithReason( FusionSystem( F!.S, F!.autSgens, F!.ess, F!.essauts ), "invariant" ); if u[1] then CMP.inv := CMP.inv + 1; fi;
    fi;
    return r;
end;;
tot := 0;; bad := 0;; cnt := 0;;
for dir in DIRS do for x in FusionResultsGroups( dir ) do
    cnt := cnt + 1; if cnt mod MODD <> RESD or x[1] in SKIP then continue; fi;
    F := FusionResult( dir, x[1], 1 );; S := F!.S;; S := PcGroupCode( CodePcGroup( Image( IsomorphismSpecialPcGroup( S ) ) ), Size( S ) );;
    t := Runtime();; f := Concatenation( WORK, "/", dir, "_", x[1], ".log" );; for g in [ f, Concatenation( f, ".ck" ) ] do if IsExistingFile( g ) then RemoveFile( g ); fi; od;
    r := FS39_Stage2( S, x[1], f, Concatenation( f, ".ck" ) );;
    tot := tot + 1; ok := not r.incomplete and Length( r.descriptions ) = x[2]; if not ok then bad := bad + 1; fi;
    Print( "R ", dir, " ", x[1], " known ", x[2], " found ", Length( r.descriptions ), " ", ok, " ", Runtime() - t, " ms; so far: tested ", CMP.tested, ", saturated ", CMP.yes, ", rejected only by the complete test ", CMP.inv, ", differences ", CMP.diff, ", new test ", CMP.tnew, " ms, old test ", CMP.told, " ms\n" );
od; od;
Print( "END ", tot, " groups, ", bad, " wrong numbers, ", CMP, "\n" );
QUIT;
