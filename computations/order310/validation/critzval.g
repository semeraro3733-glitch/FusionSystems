##  check of the rank condition (Z) on all known systems
##  run in the directory results:  gap -q -b -o 3g -l ";../gap" -c 'WHICH := [ "3_9" ];; PART := [ 0, 1 ];;' ../computations/order310/validation/critzval.g < /dev/null
LoadPackage( "FusionSystems", false );;
if not IsBound( CR_DIR ) then CR_DIR := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order310/scripts" ); fi;
Read( Concatenation( CR_DIR, "/critz.g" ) );; Read( "load.g" );;
CR_IntBefore := function( s, t ) local i, j; i := PositionSublist( s, t ); if i = fail then return fail; fi; j := i - 1; while j >= 1 and s[j] = ' ' do j := j-1; od; i := j; while i >= 1 and IsDigitChar( s[i] ) do i := i-1; od; return Int( s{[ i+1 .. j ]} ); end;;
NN := 0;; TY := [];; BAD := [];;
for dir in WHICH do
  names := FusionResultsGroups( dir );
  for x in names{ Filtered( [ 1 .. Length( names ) ], i -> i mod PART[2] = PART[1] ) } do
    r := FusionResults( dir, x[1] ); S := r.group; z := RankPGroup( Omega( Center( S ), 3 ) );
    memo := [];
    for j in [ 1 .. r.number ] do F := FusionResult( dir, x[1], j ); d := r.descriptions[j]; i := PositionSublist( d, "essentials: " );
      w := List( SplitString( ReplacedString( d{[ i+12 .. Length( d ) ]}, "]; ", "]\n" ), "\n" ), t -> CR_IntBefore( t, "S-class" ) );
      if Length( w ) <> Length( F!.ess ) or fail in w then Error( "description" ); fi;
      b := List( F!.ess, function( E0 ) local p; p := PositionProperty( memo, y -> y[1] = E0 ); if p = fail then Add( memo, [ E0, CZ_Bound( S, E0 ) ] ); p := Length( memo ); fi; return memo[p][2]; end );
      NN := NN + 1; s := Sum( [ 1 .. Length( w ) ], k -> w[k] * b[k] ); AddSet( TY, [ z, Minimum( s - z, 5 ) ] );
      if s < z then Add( BAD, [ dir, x[1], j, z, b, w ] ); fi;
    od;
    Unbind( FUSION_RESULTS_CACHE.( Concatenation( dir, "/", x[1] ) ) );
  od;
od;
Print( "CRITZVAL ", WHICH, " part ", PART, ": systems ", NN, ", pairs [ z, sum - z (at most 5) ]: ", TY, "\n   violations: ", BAD, ", ", Runtime(), " ms\n" );
QUIT_GAP();
