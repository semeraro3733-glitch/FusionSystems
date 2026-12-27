# dim H^1(Y, M) over GF(3) for the residua Y of the GL_5(3)/GL_6(3) tables and their faithful modules M of
# dimension 4 or 5, by OneCocycles in the affine group M:Y (14 December 2026).  The table builders
# (order38/scripts/gl5direct.g, gl6direct.g) assume: H^1(A6, 4) = 1 (wrong: it is 2, see README.md),
# H^1(SL(2,9), 4) = 0, H^1(M11, 5) = 1 and H^1(M11, 5*) = 0 (or the other way round), and that the covers of
# L3(4) have no faithful module of dimension 4 or 5 over GF(3).
#   run: gap -q -b -o 2g -l ";/home/user/fusionsystems/order39/../gap" validation/gl_a6/h1_others.g
SetPrintFormattingStatus( "*stdout*", false );
H1Dim := function( mats )
    local F, n, aff, gens, tr, i, v, G, iso, oc;
    F := GF( 3 ); n := Length( mats[1] );
    aff := function( A, b )
        local m, i, j;
        m := NullMat( n + 1, n + 1, F );
        for i in [ 1 .. n ] do for j in [ 1 .. n ] do m[i][j] := A[i][j]; od; od;
        for j in [ 1 .. n ] do m[n+1][j] := b[j]; od;
        m[n+1][n+1] := One( F );
        return ImmutableMatrix( F, m );
    end;
    gens := List( mats, A -> aff( A, List( [ 1 .. n ], i -> Zero( F ) ) ) );
    tr := [];
    for i in [ 1 .. n ] do
        v := List( [ 1 .. n ], i -> Zero( F ) ); v[i] := One( F );
        Add( tr, aff( IdentityMat( n, F ), v ) );
    od;
    G := Group( Concatenation( gens, tr ) );
    iso := IsomorphismPermGroup( G );
    oc := OneCocycles( Image( iso ), Image( iso, Group( tr ) ) );
    return Dimension( oc.oneCocycles ) - Dimension( oc.oneCoboundaries );
end;
Report := function( name, Y, maxdim )
    local mods, m, t;
    t := Runtime();
    mods := IrreducibleModules( Y, GF( 3 ), maxdim )[2];
    for m in mods do
        if m.dimension >= 2 and Size( Group( m.generators ) ) = Size( Y ) then
            Print( "#H ", name, " faithful irreducible of dimension ", m.dimension, ": dim H^1 = ", H1Dim( m.generators ), "\n" );
        elif m.dimension >= 2 then
            Print( "#H ", name, " non-faithful irreducible of dimension ", m.dimension, " (image of order ", Size( Group( m.generators ) ), "): dim H^1 = ", H1Dim( m.generators ), "\n" );
        fi;
    od;
    Print( "#H ", name, ": irreducible dimensions <= ", maxdim, ": ", List( mods, m -> m.dimension ), " (", Runtime() - t, " ms)\n" );
end;
Report( "A6", AlternatingGroup( 6 ), 5 );
Report( "SL(2,9)", SL( 2, 9 ), 5 );
Report( "M11", MathieuGroup( 11 ), 5 );
for ord in [ 20160, 40320, 80640, 161280, 322560 ] do
    for j in [ 1 .. NumberPerfectGroups( ord ) ] do
        Y := PerfectGroup( IsPermGroup, ord, j );
        q := NaturalHomomorphismByNormalSubgroup( Y, Centre( Y ) );
        if Size( Image( q ) ) <> 20160 then continue; fi;
        Report( Concatenation( "perfect ", String( ord ), "#", String( j ) ), Y, 5 );
    od;
od;
Print( "#DONE\n" );
QUIT;
