# sc_s2.g (14 Dec 2026): for the 13 stored systems on S_2 = p9.119983 (= Syl_3((PSU_3(8) x PSU_3(8))<sigma,t>)), the
# strongly closed subgroups (normal subgroups X of S with a(X meet P) = X meet P for the stored generators a of
# Aut_F(S) and of Aut_F(E), E the stored essential representatives; by Alperin's theorem these generate F), and for
# each essential representative E: |E|, |E meet X| for the strongly closed X, and the number of S-classes.
# Output: validation/r5c3_psu8/sc_s2.out.
Read( "scripts/stage2.g" );
OUTF := "validation/r5c3_psu8/sc_s2.out";
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUTF ], arg ) ); end;
PrintTo( OUTF, "" );
S0 := PcGroupCode( 396404339464317693241067370986092901623816391433, 3^9 );
Read( "data/systems/p9.119983.g" );
pcgs := Pcgs( S0 );
el := v -> PcElementByExponentsNC( pcgs, v );
N := NormalSubgroups( S0 );
Out( "S: |Z(S)| = ", Size( Centre( S0 ) ), ", exponent ", Exponent( S0 ), ", |S'| = ", Size( DerivedSubgroup( S0 ) ),
     ", |Phi(S)| = ", Size( FrattiniSubgroup( S0 ) ), ", ", Length( N ), " normal subgroups\n" );
for k in [ 1 .. Length( FS39_SYSTEMS ) ] do
    d := FS39_SYSTEMS[k].data;
    autS := List( d.autS, imgs -> GroupHomomorphismByImagesNC( S0, S0, AsList( pcgs ), List( imgs, el ) ) );
    ess := []; essA := [];
    for e in d.ess do
        gens := List( e.gens, el ); Pe := SubgroupNC( S0, gens ); Add( ess, Pe );
        Add( essA, List( e.auts, imgs -> GroupHomomorphismByImagesNC( Pe, Pe, gens, List( imgs, el ) ) ) );
    od;
    sc := Filtered( N, X -> Size( X ) > 1 and Size( X ) < Size( S0 ) and ForAll( autS, a -> Image( a, X ) = X ) and
        ForAll( [ 1 .. Length( ess ) ], i -> ForAll( essA[i], a -> Image( a, Intersection( X, ess[i] ) ) = Intersection( X, ess[i] ) ) ) );
    Out( "system ", k, ": ", Length( ess ), " essential representatives of orders ", List( ess, Size ),
         " (S-classes ", List( ess, Pe -> Size( ConjugacyClassSubgroups( S0, Pe ) ) ), " conjugates)",
         "; proper non-trivial strongly closed subgroups: ", List( sc, Size ), "\n" );
    for Xs in sc do
        Out( "   X of order ", Size( Xs ), " (abelian invariants ", AbelianInvariants( Xs ), ", |Z(X)| = ", Size( Centre( Xs ) ),
             ", X = S'? ", Xs = DerivedSubgroup( S0 ), ", X >= Z(S)? ", IsSubset( Xs, Centre( S0 ) ),
             "); |E meet X| = ", List( ess, Pe -> Size( Intersection( Pe, Xs ) ) ), "\n" );
    od;
od;
Out( "DONE\n" );
QUIT;
