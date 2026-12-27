# Timed copy of FS39_C9E5Candidates (scripts/c9e5.g) for one group (CODE, NAME), 13 December 2026: the test
# c9e5_test.g was silent for 2 hours after FS_OutData; this script prints the time of every step to find the slow one.
# It computes the same things in the same order and changes nothing.
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
if not IsBound( FS39_C9E5Candidates ) then Read( FS39_Path( "scripts/c9e5.g" ) ); fi;
FS39_USE_C9E5 := true;
SetInfoLevel( InfoFusionSystems, 1 );

FS39P_T := 0;
FS39P_Step := function( msg )
    Print( "#PROF ", NAME, " ", msg, " (", Runtime() - FS39P_T, " ms since the last step)\n" );
    FS39P_T := Runtime();
end;

FS39P_Run := function( S, P, opts )
    local F3, one, N, h, outd, Mbar, T, Tbar, L, W, l, mpcgs, matOf, gensM, mats, G6, rho, R, T6, W6, cands, mods, M0, T0,
          g, M, NM, c, CU, lines, v, G1, UT, comp, hyps, H, A, CA, tr, aj, reps, res, x, OK, comps, Kc, TK, j, y, K;
    F3 := GF( 3 ); one := One( F3 );
    FS39P_T := Runtime();
    N := Normalizer( S, P );
    FS39P_Step( Concatenation( "N_S(P), index ", String( Index( N, P ) ) ) );
    h := FS_AutHandle( P );
    FS39P_Step( "FS_AutHandle" );
    outd := FS_OutData( P );
    Mbar := outd.Mbar;
    FS39P_Step( Concatenation( "FS_OutData: |Mbar| = ", String( Size( Mbar ) ), ", degree ", String( NrMovedPoints( Mbar ) ),
                               ", ", String( Length( GeneratorsOfGroup( Mbar ) ) ), " generators" ) );
    T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
    Tbar := Image( outd.q, T );
    FS39P_Step( Concatenation( "T, Tbar: |Tbar| = ", String( Size( Tbar ) ) ) );
    L := Agemo( P, 3 ); W := Omega( P, 3 );
    l := First( AsList( L ), z -> not IsOne( z ) );
    mpcgs := ModuloPcgs( W, L );
    matOf := function( a )
        local e;
        if ImagesRepresentative( a, l ) = l then e := one; else e := -one; fi;
        return FS39_C9E5Block( e, List( mpcgs, w -> ExponentsOfPcElement( mpcgs, ImagesRepresentative( a, w ) ) * one ) );
    end;
    gensM := GeneratorsOfGroup( Mbar );
    mats := List( gensM, z -> matOf( h.from( PreImagesRepresentative( outd.q, z ) ) ) );
    FS39P_Step( "matrices of the generators of Mbar" );
    G6 := Group( mats, IdentityMat( 6, F3 ) );
    Print( "#PROF |G6| = ", Size( G6 ), " (2|GL_5(3)| = ", 2 * Size( GL( 5, 3 ) ), ")\n" );
    FS39P_Step( "Size( G6 )" );
    rho := GroupHomomorphismByImagesNC( Mbar, G6, gensM, mats );
    R := Kernel( rho );
    FS39P_Step( Concatenation( "Kernel( rho ): |R| = ", String( Size( R ) ) ) );
    T6 := Image( rho, Tbar );
    FS39P_Step( Concatenation( "T6, |T6| = ", String( Size( T6 ) ) ) );
    W6 := Normalizer( G6, T6 );
    FS39P_Step( Concatenation( "Normalizer( G6, T6 ): order ", String( Size( W6 ) ) ) );
    cands := [];
    for mods in FS39_M11Modules5() do
        M0 := Group( List( mods, m -> FS39_C9E5Block( one, m ) ) );
        T0 := SylowSubgroup( M0, 3 );
        FS39P_Step( Concatenation( "M11 module: |M0| = ", String( Size( M0 ) ), ", T0" ) );
        g := RepresentativeAction( G6, T0, T6 );
        FS39P_Step( Concatenation( "RepresentativeAction( G6, T0, T6 ) = fail: ", String( g = fail ) ) );
        if g = fail then continue; fi;
        M := M0^g;
        NM := Normalizer( G6, M );
        FS39P_Step( Concatenation( "Normalizer( G6, M ): order ", String( Size( NM ) ) ) );
        c := FS_CandidatesInGroup( NM, 3, T6, false, opts );
        FS39P_Step( Concatenation( "FS_CandidatesInGroup( N_G6(M11) ): ", String( Length( c ) ), " candidates, orders ",
                                   String( List( c, Size ) ) ) );
        Append( cands, c );
    od;
    CU := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( T6 ), t -> TransposedMat( t - t^0 ) ) ) ) );
    lines := Filtered( NormedRowVectors( VectorSpace( F3, CU, Zero( CU[1] ) ) ), z -> IsZero( z[1] ) );
    FS39P_Step( Concatenation( String( Length( lines ) ), " T6-invariant lines of U" ) );
    for v in lines do
        G1 := Stabilizer( G6, v, OnLines );
        FS39P_Step( Concatenation( "line stabilizer, order ", String( Size( G1 ) ) ) );
        c := FS_RadicalCandidates( G1, 3, T6, opts );
        FS39P_Step( Concatenation( "FS_RadicalCandidates( line stabilizer ): ", String( Length( c ) ), " candidates, orders ",
                                   String( List( c, Size ) ) ) );
        Append( cands, c );
    od;
    UT := Concatenation( List( GeneratorsOfGroup( T6 ), t -> List( [ 2 .. 6 ], i -> IdentityMat( 6, F3 )[i] * ( t - t^0 ) ) ) );
    UT := Filtered( UT, z -> not IsZero( z ) );
    if Length( UT ) > 0 then UT := BaseMat( UT ); fi;
    if Length( UT ) = 0 then comp := IdentityMat( 5, F3 ); else comp := NullspaceMat( TransposedMat( List( UT, z -> z{[ 2 .. 6 ]} ) ) ); fi;
    if Length( comp ) = 0 then comp := []; else comp := NormedRowVectors( VectorSpace( F3, comp ) ); fi;
    hyps := [];
    for v in comp do
        H := List( NullspaceMat( TransposedMat( [ v ] ) ), z -> Concatenation( [ Zero( F3 ) ], z ) );
        H := MutableCopyMat( H ); TriangulizeMat( H );
        Add( hyps, ImmutableMatrix( F3, H ) );
    od;
    FS39P_Step( Concatenation( String( Length( hyps ) ), " T6-invariant hyperplanes of U" ) );
    for H in hyps do
        G1 := Stabilizer( G6, H, OnSubspacesByCanonicalBasis );
        FS39P_Step( Concatenation( "hyperplane stabilizer, order ", String( Size( G1 ) ) ) );
        c := FS_RadicalCandidates( G1, 3, T6, opts );
        FS39P_Step( Concatenation( "FS_RadicalCandidates( hyperplane stabilizer ): ", String( Length( c ) ), " candidates, orders ",
                                   String( List( c, Size ) ) ) );
        Append( cands, c );
    od;
    Print( "#PROF ", NAME, " candidates in G6 before the W6-conjugacy test: ", Length( cands ), ", orders ", List( cands, Size ), "\n" );
    A := PreImage( rho, W6 );
    FS39P_Step( Concatenation( "A = PreImage( rho, W6 ), order ", String( Size( A ) ) ) );
    CA := Normalizer( A, Tbar );
    FS39P_Step( Concatenation( "Normalizer( A, Tbar ), order ", String( Size( CA ) ) ) );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    FS39P_Step( Concatenation( "transversal, length ", String( Length( tr ) ) ) );
    for x in cands do
        OK := PreImage( rho, x );
        comps := ComplementClassesRepresentatives( OK, R );
        FS39P_Step( Concatenation( "complements of R in the preimage of a candidate of order ", String( Size( x ) ), ": ",
                                   String( Length( comps ) ) ) );
    od;
    return cands;
end;

S := PcGroupCode( CODE, 3^9 );
FS39P_T := Runtime();
cheap := FS38_Cheap( S );
FS39P_Step( Concatenation( "FS38_Cheap: candidate orders ", String( List( cheap.cands, c -> Size( c.E ) ) ) ) );
for c in cheap.cands do
    P := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
    if Size( P ) <> 3^7 or not IsAbelian( P ) or AbelianInvariants( P ) <> [ 3, 3, 3, 3, 3, 9 ] then continue; fi;
    FS39P_Run( S, P, rec() );
od;
Print( "#PROF DONE\n" );
QUIT;
