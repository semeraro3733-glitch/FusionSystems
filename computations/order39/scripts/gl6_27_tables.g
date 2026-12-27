#############################################################################
##
##  gl6_27_tables.g   The look-up table for GL_6(3) and T of order 27
##                    (data/gl6_27_table.g).
##
##  For |S| = 3^9 an essential subgroup E with |Out_S(E)| = 27 is elementary
##  abelian of order 3^6 and normal in S (|E/Phi(E)| >= |T|^2), and
##  T = Out_S(E) is elementary abelian or 3^{1+2}_+ (a Sylow 3-subgroup of a
##  group with a strongly 3-embedded subgroup; 3^{1+2}_- = Syl_3(2G2(3)) is
##  excluded because L_2(8) has no faithful module of dimension 6 over
##  GF(3), C_27 because an element of order 27 of GL_n(3) needs n >= 10).
##  Neither case occurs for |S| = 3^8, so ../order38 has no table for them.
##
##  Let H <= GL_6(3) have the Sylow 3-subgroup T and a strongly 3-embedded
##  subgroup, and Y = H^(oo).  Then O^{3'}(H/O_{3'}(H)) is L_2(27) (T = 3^3)
##  or U_3(3) (T = 3^{1+2}_+), and Y/O_{3'}(Y) is this group.  The only
##  faithful modules of dimension <= 6 over GF(3) of a perfect central
##  extension of L_2(27) or U_3(3) are the natural modules of SL_2(27)
##  (GF(27)^2) and of SU_3(3) (GF(9)^3) (the next ones have dimension 9 and
##  7), and a non-central O_{3'}(Y) would have to be a 3'-subgroup of
##  GL_6(3) on which a 3-element of Y acts non-trivially with Y permuting
##  its homogeneous components or acting on an extraspecial section of
##  dimension dividing 6, which neither group can do (their smallest
##  permutation degrees are 28, and they do not embed in Sp_2(2) = S_3).
##  Hence Y = SL_2(27) or SU_3(3) in the natural action, and
##  Y <= H <= N_{GL_6(3)}(Y) = GammaL_2(27) resp. (GF(9)^* x SU_3(3)) : 2
##  with |H : Y| prime to 3:
##    T = 3^3:        H = SL_2(27).C_d, d | 26                    (4 groups),
##    T = 3^{1+2}_+:  H/Y a subgroup of N/Y = SD_16, up to conjugacy (10 groups).
##  (This is the argument of ../order38/report.tex for T = 3^2, where more
##  residua occur; it is not checked by a machine computation here.)
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/gl6_27_tables.g -c 'FS39_MakeTable27(); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );

# the matrix over GF(3) of a k x k matrix over GF(3^f) acting on GF(3^f)^k
# (row vectors) with respect to the basis e_i b_j, b the canonical basis
FS39_Realify := function( m, f )
    local q, B, b, k, res, i, j, l, row;
    q := 3^f; B := CanonicalBasis( GF( q ) ); b := BasisVectors( B ); k := Length( m );
    res := [];
    for i in [ 1 .. k ] do
        for j in [ 1 .. f ] do
            row := [];
            for l in [ 1 .. k ] do Append( row, Coefficients( B, b[j] * m[i][l] ) ); od;
            Add( res, row );
        od;
    od;
    return ImmutableMatrix( GF( 3 ), res );
end;
# the Frobenius map v -> v^3 on GF(3^f)^k
FS39_FrobeniusMatrix := function( k, f )
    local q, B, b, res, i, j, l, row;
    q := 3^f; B := CanonicalBasis( GF( q ) ); b := BasisVectors( B );
    res := [];
    for i in [ 1 .. k ] do
        for j in [ 1 .. f ] do
            row := [];
            for l in [ 1 .. k ] do
                if l = i then Append( row, Coefficients( B, b[j]^3 ) ); else Append( row, List( [ 1 .. f ], x -> 0 * Z( 3 ) ) ); fi;
            od;
            Add( res, row );
        od;
    od;
    return ImmutableMatrix( GF( 3 ), res );
end;

FS39_MakeTable27 := function()
    local intmat, rows, Y, N, T0, ZT, a1, a2, q, cls, U, H, cands, z, d, x, out, r, c, sig, frob, Y9;
    intmat := m -> List( m, v -> List( v, IntFFE ) );
    rows := [];
    # --- T = 3^{1+2}_+: SU_3(3) on GF(9)^3
    Y9 := SU( 3, 3 );
    Y := Group( List( GeneratorsOfGroup( Y9 ), m -> FS39_Realify( m, 2 ) ) );
    if Size( Y ) <> 6048 then Error( "SU_3(3)" ); fi;
    frob := FS39_FrobeniusMatrix( 3, 2 );
    if not ForAll( GeneratorsOfGroup( Y ), g -> g^frob in Y ) then Error( "the Frobenius map must normalize SU_3(3)" ); fi;
    N := Group( Concatenation( GeneratorsOfGroup( Y ), [ FS39_Realify( Z( 9 ) * IdentityMat( 3, GF( 9 ) ), 2 ), frob ] ) );
    if Size( N ) <> 6048 * 16 then Error( "the normalizer of SU_3(3)" ); fi;
    T0 := SylowSubgroup( Y, 3 );
    ZT := Centre( T0 );
    a1 := First( Elements( T0 ), x -> not x in ZT );
    a2 := First( Elements( T0 ), x -> not x in ClosureGroup( ZT, a1 ) );
    q := NaturalHomomorphismByNormalSubgroup( N, Y );
    cls := List( ConjugacyClassesSubgroups( Image( q ) ), Representative );
    cands := [];
    for U in cls do
        H := PreImage( q, U );
        if Size( H ) mod 81 = 0 or not IsSubset( H, T0 ) then Error( "Sylow subgroup of a candidate" ); fi;
        Add( cands, rec( size := Size( H ), desc := Concatenation( "SU(3,3).", StructureDescription( U ) ),
                         gens := List( SmallGeneratingSet( H ), intmat ) ) );
    od;
    SortBy( cands, c -> c.size );
    Add( rows, rec( Ttype := "3^{1+2}_+", residuum := "SU(3,3)", Tmats := List( [ a1, a2 ], intmat ), cands := cands ) );
    # --- T = 3^3: SL_2(27) on GF(27)^2
    Y := Group( List( GeneratorsOfGroup( SL( 2, 27 ) ), m -> FS39_Realify( m, 3 ) ) );
    if Size( Y ) <> 19656 then Error( "SL_2(27)" ); fi;
    z := Z( 27 );
    T0 := List( [ z^0, z, z^2 ], x -> FS39_Realify( [ [ z^0, x ], [ 0 * z, z^0 ] ], 3 ) );
    if Size( Group( T0 ) ) <> 27 or not IsSubset( Y, T0 ) then Error( "Sylow subgroup of SL_2(27)" ); fi;
    cands := [];
    for d in [ 1, 2, 13, 26 ] do
        H := Group( Concatenation( GeneratorsOfGroup( Y ), [ FS39_Realify( [ [ z^( 26 / d ), 0 * z ], [ 0 * z, z^0 ] ], 3 ) ] ) );
        if Size( H ) <> 19656 * d then Error( "SL_2(27).C_d" ); fi;
        Add( cands, rec( size := Size( H ), desc := Concatenation( "SL(2,27).C", String( d ) ), gens := List( SmallGeneratingSet( H ), intmat ) ) );
    od;
    Add( rows, rec( Ttype := "3^3", residuum := "SL(2,27)", Tmats := List( T0, intmat ), cands := cands ) );
    # --- output
    out := OutputTextFile( FS39_Path( "data/gl6_27_table.g" ), false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, "# GL(6,3) look-up table for T of order 27 (scripts/gl6_27_tables.g): the subgroups H with Sylow 3-subgroup T and a strongly 3-embedded subgroup, up to conjugacy\n" );
    AppendTo( out, "GLTABLE39_27_6 := [\n" );
    for r in rows do
        AppendTo( out, "rec( Ttype := \"", r.Ttype, "\", residuum := \"", r.residuum, "\", Tmats := ", Filtered( String( r.Tmats ), ch -> ch <> ' ' and ch <> '\n' ), ",\n   cands := [\n" );
        for c in r.cands do
            AppendTo( out, "     rec( size := ", c.size, ", desc := \"", c.desc, "\", gens := ", Filtered( String( c.gens ), ch -> ch <> ' ' and ch <> '\n' ), " ),\n" );
        od;
        AppendTo( out, "   ] ),\n" );
    od;
    AppendTo( out, "];\n" );
    CloseStream( out );
    for r in rows do Print( r.Ttype, " (", r.residuum, "): ", Length( r.cands ), " candidates of orders ", List( r.cands, c -> c.size ), "\n" ); od;
end;
