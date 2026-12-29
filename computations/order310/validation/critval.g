##  check of crit.g on the essential subgroups of all known systems:  WHICH, PART as in check.g
##  run in the directory results:  gap -q -b -o 3g -l ";../gap" -c 'WHICH := [ "3_9" ];; PART := [ 0, 1 ];;' ../computations/order310/validation/critval.g < /dev/null
LoadPackage( "FusionSystems", false );;
if not IsBound( CR_DIR ) then CR_DIR := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order310/scripts" ); fi;
S1_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/" );;
Read( Concatenation( S1_REPO, "order39/scripts/stage1b.g" ) );; Read( Concatenation( CR_DIR, "/crit.g" ) );;
Read( "load.g" );;
NN := 0;; TY := [];; BAD := [];;
for dir in WHICH do
  names := FusionResultsGroups( dir );
  for x in names{ Filtered( [ 1 .. Length( names ) ], i -> i mod PART[2] = PART[1] ) } do
    r := FusionResults( dir, x[1] ); seen := [];
    for j in [ 1 .. r.number ] do F := FusionResult( dir, x[1], j );
      for E0 in F!.ess do
        if ForAny( seen, U -> U = E0 ) then continue; fi; Add( seen, E0 );
        idx := Index( Normalizer( r.group, E0 ), E0 ); if idx < 9 then continue; fi;
        NN := NN + 1; c := CR_Excluded( r.group, E0 );
        N := Normalizer( r.group, E0 ); t := FS38_SylowType( N / E0 );
        Add( TY, [ t, RankPGroup( E0 ), c ] );
        if c <> "" then Add( BAD, [ dir, x[1], j, Size( E0 ), c ] ); fi;
      od;
    od;
    Unbind( FUSION_RESULTS_CACHE.( Concatenation( dir, "/", x[1] ) ) );
  od;
od;
Print( "CRITVAL ", WHICH, " part ", PART, ": essential subgroups with |N_S(E):E| at least 9: ", NN, ", types [ T, rank, failing condition ]: ", Collected( TY ), "\n   excluded wrongly: ", BAD, ", ", Runtime(), " ms\n" );
QUIT_GAP();
