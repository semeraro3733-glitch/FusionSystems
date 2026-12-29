#############################################################################
##  known_small.g   test of (T1'') (REDUCTION.md, 8.3) on the known systems: every small essential subgroup P with V_P = 3^2 that is not normal in S must
##                  pass the condition of rule (T1'') (function SM_IsPossible in ../scripts/small.g)
##  To be set before: DIRS (for example [ "3_5", "3_6", "3_7" ]);  run in ../scripts
##
SetPrintFormattingStatus( "*stdout*", false );; GENDIR := ".";;
Read( "direct.g" );; Read( "v5.g" );; Read( "v5b.g" );; Read( "t1.g" );; Read( "small.g" );;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" ), "../../../results/load.g" ) );;
cnt := rec( systems := 0, ess := 0, small := 0, normal := 0, nonnormal := 0, possible := 0, bad := 0 );;
for dir in DIRS do
    for pr in FusionResultsGroups( dir ) do
        done := [];;
        for j in [ 1 .. pr[2] ] do F := FusionResult( dir, pr[1], j );;
            cnt.systems := cnt.systems + 1; S := F!.S;; auts := EssentialAutomizers( F );;
            for i in [ 1 .. Length( F!.ess ) ] do
                P := F!.ess[i];; cnt.ess := cnt.ess + 1;
                N := Normalizer( S, P );; if Index( N, P ) <> 3 then continue; fi;
                A := auts[i];; inn := Subgroup( A, List( GeneratorsOfGroup( P ), g -> ConjugatorAutomorphism( P, g ) ) );;
                iso := IsomorphismPermGroup( A );; B := Image( iso );; O := NormalClosure( B, SylowSubgroup( B, 3 ) );; I := Image( iso, inn );;
                if Size( O ) / Size( I ) <> 24 then continue; fi;
                Q := SylowSubgroup( O, 2 );; if Size( Q ) <> 8 or IsAbelian( Q ) then continue; fi;
                V := SubgroupNC( P, Concatenation( List( GeneratorsOfGroup( Q ), q -> List( GeneratorsOfGroup( P ), g -> g^-1 * ImagesRepresentative( PreImagesRepresentative( iso, q ), g ) ) ) ) );;
                V := NormalClosure( P, V );;
                if Size( V ) <> 9 then continue; fi;
                cnt.small := cnt.small + 1;
                if N = S then cnt.normal := cnt.normal + 1; continue; fi;
                cnt.nonnormal := cnt.nonnormal + 1;
                if SM_IsPossible( S, N, P ) then cnt.possible := cnt.possible + 1; else cnt.bad := cnt.bad + 1; if not pr[1] in done then Add( done, pr[1] ); Print( "NOT POSSIBLE: ", dir, " ", pr[1], " |P| = ", Size( P ), "\n" ); fi; fi;
                if not T1_Small32( N, P ) then Print( "T1 fails: ", dir, " ", pr[1], "\n" ); fi;
            od;
        od;
    od;
    Print( dir, ": ", List( [ "systems", "ess", "small", "normal", "nonnormal", "possible", "bad" ], k -> [ k, cnt.(k) ] ), "\n" );
od;
QUIT;
