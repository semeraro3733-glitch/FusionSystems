# Supplement to check89815.g: the 32 candidates of the label lift of p9.89815 that are not equal to a candidate of
# e7r4.g must be conjugate to one under C_GL(V)(T) (the two methods choose different conjugating elements in U; two
# choices differ by an element of C_U(TK), which moves the lift by an element of C(T); notes.md).
#   run from order39: gap -q -b -o 4g -l ";$PWD/../../gap" validation/p9_131054_e7/check89815b.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/e7gen.g" ) );
S := PcGroupCode( 161085750692920207159391182270607384053940992, 3^9 );
cheap := FS38_Cheap( S );
Pc := First( List( cheap.cands, c -> SubgroupNC( S, GeneratorsOfGroup( c.E ) ) ), x -> IsElementaryAbelian( x ) and Size( x ) = 3^7 );
T := FS38_AutSMatrices( S, Pc, Normalizer( S, Pc ) );
tg := GeneratorsOfGroup( T );
dedup := function( L )
    local A, K, gens;
    A := [];
    for gens in L do
        K := Group( gens );
        if not ForAny( A, X -> Size( X ) = Size( K ) and X = K ) then Add( A, K ); fi;
    od;
    return A;
end;
FS39_E7GEN_LABELS := true;
new := dedup( FS39_E7GenHypMatrices( tg, rec() ) );
old := List( FS39_E7R4CandidateMatrices( tg ), Group );
G := GL( 7, 3 );
C := Centralizer( G, T );
Print( "#C |C_GL(V)(T)| = ", Size( C ), "\n" );
iso := IsomorphismPermGroup( G );
Cp := Image( iso, C );
ne := Filtered( new, K -> not ForAny( old, X -> X = K ) );
oe := Filtered( old, X -> not ForAny( new, K -> X = K ) );
Print( "#C not equal: ", Length( ne ), " of the label lift, ", Length( oe ), " of e7r4.g\n" );
matched := List( ne, K -> First( [ 1 .. Length( oe ) ], j -> Size( oe[j] ) = Size( K ) and IsConjugate( Cp, Image( iso, K ), Image( iso, oe[j] ) ) ) );
Print( "#C each conjugate under C(T) to one of e7r4.g: ", ForAll( matched, x -> x <> fail ), ", matches ", matched, ", distinct ", Length( Set( matched ) ) = Length( matched ), "\n" );
Print( "#DONE\n" );
QUIT;
