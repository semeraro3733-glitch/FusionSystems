#############################################################################
##
##  tree_known.g   closures3.g and tree.g on the groups with known fusion systems: the numbers of systems must be those of results/
##
##  Start in this directory:   gap -q -b -o 4g -l ";../../../gap" tree_known.g
##  Variables: DIRS (list of folders of results/, default 3_5 ... 3_8), MODD, RESD (every MODD-th group), SKIP (list of names), WORK (folder for the logs)
##
SetPrintFormattingStatus( "*stdout*", false );; SetInfoLevel( InfoWarning, 0 );; LoadPackage( "FusionSystems", false );;
if not IsBound( DIRS ) then DIRS := [ "3_5", "3_6", "3_7", "3_8" ]; fi; if not IsBound( MODD ) then MODD := 1; RESD := 0; fi;
if not IsBound( SKIP ) then SKIP := []; fi; if not IsBound( ONLY ) then ONLY := fail; fi; if not IsBound( WORK ) then WORK := "/tmp"; fi;
if not IsBound( SCRIPTS ) then SCRIPTS := "../scripts/"; fi;
STAGES := [ ];; LINES := [ ];; INFILE := Filename( DirectoryCurrent(), "tree_known.g" );; OUT := Concatenation( WORK, "/x.txt" );; NN := 10;;
i := StringFile( Concatenation( SCRIPTS, "stages.g" ) );; ChangeDirectoryCurrent( SCRIPTS );; Read( InputTextString( i{[ 1 .. PositionSublist( i, "if LINES = fail then" ) - 1 ]} ) );;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" ), "../../../results/load.g" ) );;
tot := 0;; bad := 0;; cnt := 0;;
for dir in DIRS do for x in FusionResultsGroups( dir ) do
    cnt := cnt + 1; if cnt mod MODD <> RESD or x[1] in SKIP or ( ONLY <> fail and not x[1] in ONLY ) then continue; fi;
    F := FusionResult( dir, x[1], 1 );; S := F!.S;;
    # a copy without attributes, special pcgs
    S := PcGroupCode( CodePcGroup( Image( IsomorphismSpecialPcGroup( S ) ) ), Size( S ) );;
    t := Runtime();; f := Concatenation( WORK, "/", dir, "_", x[1], ".log" );; Exec( Concatenation( "rm -f ", f, " ", f, ".ck" ) );
    r := FS39_Stage2( S, x[1], f, Concatenation( f, ".ck" ) );;
    tot := tot + 1; ok := not r.incomplete and Length( r.descriptions ) = x[2]; if not ok then bad := bad + 1; fi;
    Print( "R ", dir, " ", x[1], " known ", x[2], " found ", Length( r.descriptions ), " incomplete ", r.incomplete, " Borel ", r.nborel, " ", ok, " ", Runtime() - t, " ms\n" );
od; od;
Print( "END ", tot, " groups, ", bad, " differences\n" );
Print( "STAT tree.g ", S1_TStat, "\nSTAT borels.g ", S1_BStat, "\n" );      # (pre: groups Aut_F(S) rejected by tree.g before the enumeration; borels.g has already removed them)
QUIT;
