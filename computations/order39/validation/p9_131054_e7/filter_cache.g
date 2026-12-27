# p9.131054: filter of the e7gen.g candidates of E (cands_cache.g) by necessary conditions from the lemma of notes.md.
# Every Aut_F(E) with E essential satisfies, with K = O^{3'}(A) (the normal closure of a Sylow 3-subgroup):
#   (a) A/K is a 2-group;
#   (b) K is perfect;
#   (c) dim C_E(K) is 3 (A6, SL(2,9)) or 2 (M11 on M_a), and E/C_E(K) is an irreducible K-module (of dimension 4
#       or 5).
# The candidates failing (a), (b) or (c) cannot be Aut_F(E), so they are dropped; the others are written to
# cands_cache_f.g in the format of the cache of scripts/e7gen.g.
#   run from order39: gap -q -b -o 4g -l ";$PWD/../../gap" validation/p9_131054_e7/filter_cache.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/e7gen.g" ) );
F3 := GF( 3 );
Read( FS39_Path( "validation/p9_131054_e7/cands_cache.g" ) );
data := FS39_E7GenCacheData;
keep := []; why := [];
for gens in data.cands do
    A := Group( List( gens, m -> ImmutableMatrix( F3, m * One( F3 ) ) ) );
    K := NormalClosure( A, SylowSubgroup( A, 3 ) );
    i := Index( A, K );
    if i <> 2^PValuation( i, 2 ) then Add( why, [ Size( A ), "A/K not a 2-group" ] ); continue; fi;
    if not IsPerfectGroup( K ) then Add( why, [ Size( A ), "K not perfect" ] ); continue; fi;
    V0 := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( K ), k -> TransposedMat( k - k^0 ) ) ) ) );
    if not Length( V0 ) in [ 2, 3 ] then Add( why, [ Size( A ), Concatenation( "dim C_E(K) = ", String( Length( V0 ) ) ) ] ); continue; fi;
    # the action of K on E/C_E(K): basis V0 extended to a basis of E
    B := BaseSteinitzVectors( IdentityMat( 7, F3 ), V0 ).factorspace;
    Q := Concatenation( V0, B );
    Qi := Q^-1;
    d := Length( V0 );
    quo := List( GeneratorsOfGroup( K ), k -> ( Q * k * Qi ){[ d + 1 .. 7 ]}{[ d + 1 .. 7 ]} );
    if not MTX.IsIrreducible( GModuleByMats( quo, F3 ) ) then Add( why, [ Size( A ), "E/C_E(K) reducible" ] ); continue; fi;
    Add( keep, gens );
od;
Print( "#F ", Length( data.cands ), " candidates, ", Length( keep ), " kept; dropped: ", Collected( why ), "\n" );
out := OutputTextFile( FS39_Path( "validation/p9_131054_e7/cands_cache_f.g" ), false );
SetPrintFormattingStatus( out, false );
PrintTo( out, "# e7gen.g candidates of p9.131054 (cands_cache.g) after filter_cache.g, ", Length( keep ), " groups\n" );
AppendTo( out, "FS39_E7GenCacheData := rec( pexps := ", data.pexps, ",\n tmats := ", data.tmats, ",\n diag := \"",
          ReplacedString( data.diag, "\"", "'" ), "; filter_cache.g: ", Length( data.cands ), " -> ", Length( keep ), "\",\n cands := [\n" );
for gens in keep do AppendTo( out, gens, ",\n" ); od;
AppendTo( out, "] );\n" );
CloseStream( out );
Print( "#DONE\n" );
QUIT;
