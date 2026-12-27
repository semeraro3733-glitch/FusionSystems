# Condition C of r3c3_122/notes.md (some x in S \ Phi(S) with x^3 = 1 and |[Phi(S), x]| <= 3) for the random
# descendants of 3^6#122 of work/c3probe/s122/analyse2.g (the same random sequence for the same SEED), so that it can
# be compared with their Stage 1a results (1 December 2026).  Output: k;C;the good lines (exponent vectors of x mod Phi)
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 2000; fi;
if not IsBound( SEED ) then SEED := 2; fi;
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
LoadPackage( "anupq", false );
Q := SmallGroup( 729, 122 );
Qs := PqPCover( Q );
pc := Pcgs( Qs );
mg := pc{[ 7 .. Length( pc ) ]};
N := PCentralSeries( Qs, 3 )[3];
vec := g -> ExponentsOfPcElement( pc, g ){[ 7 .. Length( pc ) ]} * One( GF( 3 ) );
Nb := List( GeneratorsOfGroup( N ), vec );
lines := Filtered( Tuples( [ 0, 1, 2 ], 3 ), v -> v <> [ 0, 0, 0 ] and First( v, i -> i <> 0 ) = 1 );   # 13 lines of V
k := 0; nC := 0;
while k < NSAMPLE do
    U := RandomMat( 8, 11, GF( 3 ) );
    if RankMat( U ) <> 8 or RankMat( Concatenation( U, Nb ) ) <> 11 then continue; fi;
    k := k + 1;
    Ug := Subgroup( Qs, List( U, v -> Product( [ 1 .. Length( mg ) ], i -> mg[i]^IntFFE( v[i] ) ) ) );
    S := PcGroupCode( CodePcGroup( Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) ) ), 3^9 );
    FrS := FrattiniSubgroup( S );
    g := MinimalGeneratingSet( S );
    if Length( g ) <> 3 then Error( "d(S)" ); fi;
    good := [];
    for v in lines do
        x := Product( [ 1 .. 3 ], i -> g[i]^v[i] );
        if x^3 = One( S ) and Index( FrS, Centralizer( FrS, x ) ) <= 3 then Add( good, v ); fi;
    od;
    if Length( good ) > 0 then nC := nC + 1; fi;
    Print( k, ";", Length( good ) > 0, ";", good, "\n" );
od;
Print( "# ", NSAMPLE, " samples (seed ", SEED, "): condition C holds for ", nC, "\n" );
QUIT;
