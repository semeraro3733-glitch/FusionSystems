# Helper A's groups p9.89816, p9.90082, p9.90184 of unit 145 (validation/p9_u145_sys/systems_<ID9>_seed1.g), as
# validation/p9_6576_sys/ident.g (copied, with the path of the systems files changed): structure of S, the essential
# subgroup E = 3^5, Aut_F(E) on E (composition factors, O^{3'}, fixed points), Out_F(S), and the hyperfocal and focal
# subgroups.
#   run: gap -q -b -o 4g -c 'ID9 := 89816;' validation/p9_u145_sys/ident.g
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
Read( Concatenation( FS_Repo( "order39/validation/p9_u145_sys/systems_" ), String( ID9 ), "_seed1.g" ) );
S := PcGroupCode( P9_CODE, 3^9 );
pcgs := Pcgs( S );
el := v -> PcElementByExponents( pcgs, List( v, x -> x mod 3 ) );
Print( "#S |S| = ", Size( S ), ", |Z(S)| = ", Size( Centre( S ) ), ", |S'| = ", Size( DerivedSubgroup( S ) ),
       ", |Phi(S)| = ", Size( FrattiniSubgroup( S ) ), ", exponent ", Exponent( S ), ", class ", NilpotencyClassOfGroup( S ), "\n" );
Print( "#S lower central series ", List( LowerCentralSeries( S ), Size ), ", upper central series ", List( UpperCentralSeries( S ), Size ), "\n" );
Print( "#S Z(S) ", AbelianInvariants( Centre( S ) ), ", S' ", AbelianInvariants( DerivedSubgroup( S ) ), " abelian ", IsAbelian( DerivedSubgroup( S ) ),
       ", Omega_1(Z(S)) ", Size( Omega( Centre( S ), 3 ) ), ", agemo ", Size( Agemo( S, 3 ) ), "\n" );
df := DirectFactorsOfGroup( S );
Print( "#S direct factors: ", List( df, Size ), "\n" );
# maximal abelian normal subgroups (orders) and large abelian subgroups
mx := Filtered( NormalSubgroups( S ), N -> IsAbelian( N ) );
Print( "#S abelian normal subgroups: max order ", Maximum( List( mx, Size ) ), ", those of that order: ",
       List( Filtered( mx, N -> Size( N ) = Maximum( List( mx, Size ) ) ), AbelianInvariants ), "\n" );
for i in [ 1 .. Length( P9_SYSTEMS ) ] do
    sys := P9_SYSTEMS[i];
    d := sys.data;
    Print( "#F system ", i, ": ", sys.desc, "\n" );
    e := d.ess[1];
    Ess := Subgroup( S, List( e.gens, el ) );
    pE := InducedPcgsByGenerators( pcgs, List( e.gens, el ) );
    N := Normalizer( S, Ess );
    Print( "#F   E: |E| = ", Size( Ess ), ", ", AbelianInvariants( Ess ), ", |N_S(E)| = ", Size( N ), ", core ", Size( Core( S, Ess ) ),
           ", normal closure ", Size( NormalClosure( S, Ess ) ), ", N_S(E) ", AbelianInvariants( N ), " |Z(N_S(E))| = ", Size( Centre( N ) ), "\n" );
    # Aut_F(E) as matrices on E
    tomat := imgs -> List( imgs, v -> ExponentsOfPcElement( pE, el( v ) ) * One( GF(3) ) );
    mats := List( e.auts, tomat );
    A := Group( mats );
    Tm := List( GeneratorsOfGroup( N ), g -> List( pE, x -> ExponentsOfPcElement( pE, x^g ) * One( GF(3) ) ) );
    T := Group( Tm );
    Print( "#F   Aut_F(E): order ", Size( A ), ", contains Aut_S(E) ", IsSubgroup( A, T ), " (|Aut_S(E)| = ", Size( T ), ")\n" );
    K := NormalClosure( A, SylowSubgroup( A, 3 ) );
    Print( "#F   O^{3'}(Aut_F(E)): order ", Size( K ), ", ", StructureDescription( K ), "; A/K: ", StructureDescription( A / K ), "; Z(A) ", Size( Centre( A ) ), "\n" );
    M := GModuleByMats( mats, GF(3) );
    Print( "#F   composition factors of E under Aut_F(E): ", List( MTX.CompositionFactors( M ), x -> x.dimension ),
           ", indecomposable summands ", List( MTX.Indecomposition( M ), x -> x[2].dimension ), "\n" );
    MK := GModuleByMats( GeneratorsOfGroup( K ), GF(3) );
    Print( "#F   under K: composition factors ", List( MTX.CompositionFactors( MK ), x -> [ x.dimension, MTX.IsAbsolutelyIrreducible( x ) ] ),
           ", dim C_E(K) = ", Length( NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( K ), k -> TransposedMat( k - One( k ) ) ) ) ) ) ),
           ", dim C_E(T) = ", Length( NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( T ), k -> TransposedMat( k - One( k ) ) ) ) ) ) ), "\n" );
    # A acting on the trivial part: image of A on E/[E,K] and on C_E(K)
    # Aut_F(S)
    auts := List( d.autS, m -> GroupHomomorphismByImagesNC( S, S, pcgs, List( m, el ) ) );
    AutF := Group( Concatenation( auts, List( GeneratorsOfGroup( S ), g -> ConjugatorAutomorphismNC( S, g ) ) ) );
    Print( "#F   |Aut_F(S)| = ", Size( AutF ), ", |Out_F(S)| = ", Size( AutF ) / Size( S / Centre( S ) ), "\n" );
    # hyperfocal subgroup: [S, O^3(Aut_F(S))] and [E, O^3(Aut_F(E))], closed under S and Aut_F(S)
    # (|Out_F(S)| is a power of 2, so a Sylow 2-subgroup of Aut_F(S) is a Hall 3'-subgroup)
    H2 := SylowSubgroup( AutF, 2 );
    O3S := NormalClosure( AutF, H2 );
    H1 := Subgroup( S, Concatenation( List( GeneratorsOfGroup( O3S ), a -> List( pcgs, x -> x^-1 * Image( a, x ) ) ) ) );
    O3A := Group( Filtered( AsList( A ), a -> Order( a ) mod 3 <> 0 ) );
    # [E, O^3(A)] as an O^3(A)-invariant subspace, then as a subgroup of S
    W := Concatenation( List( GeneratorsOfGroup( O3A ), a -> a - a^0 ) );
    W := MutableCopyMat( BaseMat( W ) );
    repeat
        n := Length( W );
        W := BaseMat( Concatenation( W, Concatenation( List( GeneratorsOfGroup( O3A ), a -> W * a ) ) ) );
    until Length( W ) = n;
    H3 := Subgroup( S, List( W, v -> PcElementByExponents( pE, List( v, IntFFE ) ) ) );
    hyp := ClosureGroup( H1, H3 );
    repeat
        n := Size( hyp );
        hyp := NormalClosure( S, hyp );
        hyp := Subgroup( S, Concatenation( GeneratorsOfGroup( hyp ), Concatenation( List( auts, a -> List( GeneratorsOfGroup( hyp ), x -> Image( a, x ) ) ) ) ) );
    until Size( hyp ) = n;
    foc := NormalClosure( S, ClosureGroup( hyp, DerivedSubgroup( S ) ) );
    Print( "#F   hyperfocal subgroup: order ", Size( hyp ), ", focal subgroup: order ", Size( foc ), ", |O^3(Aut_F(E))| = ", Size( O3A ),
           ", dim [E, O^3(Aut_F(E))] = ", Length( W ), ", |[S, O^3(Aut_F(S))]| = ", Size( NormalClosure( S, H1 ) ), "\n" );
od;
Print( "#DONE\n" );
QUIT;
