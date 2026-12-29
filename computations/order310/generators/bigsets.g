#############################################################################
##  bigsets.g   the groups S of order 3^n that have a normal large member E of E* with |S/E| >= 9  (REDUCTION.md, Section 9)
##
##  BIG_All( n ) computes them, BIG_Write( file ) writes lines <set>;...;<code of S>;  to be set before: WORK (directory for intermediate sets),
##  BIGN := n;  run in this directory.
Read( "prim2.g" );; Read( "xb2.g" );;
BIG_Rep := function( d, ord ) # one [ L, mats ] for each class (by orbit lengths) of irreducible L of order ord in GL_d(3), T of the wanted type
    local l, keys, res, y; l := PR_List( d, [ ord ] ); keys := []; res := [];
    for y in l do if not y[1]{[1..5]} in keys then Add( keys, y[1]{[1..5]} ); Add( res, y ); fi; od;
    return res;
end;;
BIG_Out := [];;
BIG_Add := function( name, S ) Add( BIG_Out, [ name, S ] ); end;;
# S = V : D, D pc group, act( g ) = matrix of g on V
BIG_Split := function( D, act ) return SplitExtension( D, GModuleByMats( List( Pcgs( D ), act ), F3 ) ); end;;
# types with T = 3^2 and D = K x 3^2 or K o 3^{1+2}_+
BIG_Direct9 := function( name, y, k )
    local L, T, t, KK, j, K, D, e1, e2, act, X, z, orb, A, z0, N, q, Dq, U, hom, dp;
    L := y[2]; T := SylowSubgroup( L, 3 ); t := GeneratorsOfGroup( Subgroup( T, MinimalGeneratingSet( T ) ) );
    KK := [ 1 .. NumberSmallGroups( 3^k ) ]; if k = 0 then KK := [ 1 ]; fi;
    for j in KK do
        K := SmallGroup( 3^k, j ); X := SmallGroup( 9, 2 );
        dp := DirectProduct( K, X );
        act := function( g ) local h, e; h := Image( Projection( dp, 2 ), g ); e := ExponentsOfPcElement( Pcgs( X ), h ); return y[3]( t[1]^e[1] * t[2]^e[2] ); end;
        BIG_Add( Concatenation( name, ";K", String( 3^k ), "#", String( j ), "x9" ), BIG_Split( dp, act ) );
        if k = 0 then continue; fi;
        X := SmallGroup( 27, 3 ); dp := DirectProduct( K, X ); A := AutomorphismGroup( K );
        z := Filtered( AsList( Center( K ) ), g -> Order( g ) = 3 );
        orb := Orbits( A, List( z, g -> Subgroup( K, [ g ] ) ), function( U, a ) return Image( a, U ); end ); 
        for U in orb do
            z0 := First( AsList( U[1] ), g -> not IsOne( g ) );
            N := Subgroup( dp, [ Image( Embedding( dp, 1 ), z0 ) * Image( Embedding( dp, 2 ), First( AsList( Center( X ) ), g -> not IsOne( g ) ) )^-1 ] );
            q := NaturalHomomorphismByNormalSubgroup( dp, N ); Dq := Image( q );
            act := function( g ) local h, e; h := Image( Projection( dp, 2 ), PreImagesRepresentative( q, g ) ); e := ExponentsOfPcElement( Pcgs( X ), h );
                return y[3]( t[1]^e[1] * t[2]^e[2] ); end;
            BIG_Add( Concatenation( name, ";K", String( 3^k ), "#", String( j ), "o27" ), BIG_Split( Dq, act ) );
        od;
    od;
end;;
# T = C_9: all pairs ( D, K ), K normal of order 3^k in D, D/K = C_9
BIG_Cyclic9 := function( name, y, k )
    local T, x, j, D, l, A, U, orb, q, c, act;
    T := SylowSubgroup( y[2], 3 ); x := First( AsList( T ), g -> Order( g ) = 9 );
    for j in [ 1 .. NumberSmallGroups( 3^(k+2) ) ] do
        D := SmallGroup( 3^(k+2), j ); l := Filtered( NormalSubgroups( D ), U -> Size( U ) = 3^k and IsCyclic( D/U ) ); if Length( l ) = 0 then continue; fi;
        A := AutomorphismGroup( D ); orb := Orbits( A, l, function( U, a ) return Image( a, U ); end );
        for U in orb do
            q := NaturalHomomorphismByNormalSubgroup( D, U[1] ); c := First( AsList( Image( q ) ), g -> Order( g ) = 9 );
            act := function( g ) local i; i := First( [ 0 .. 8 ], i -> c^i = Image( q, g ) ); return y[3]( x^i ); end;
            BIG_Add( Concatenation( name, ";D", String( Size( D ) ), "#", String( j ) ), BIG_Split( D, act ) );
        od;
    od;
end;;
BIG_XB := function( name, y, triv )     # y = [ [ key, L, mats, i ], ... ] modules of the same group are not needed here: one module, triv trivial factors
    local h, l, G, i;
    h := XB2_Setup( name, y[2], [ [ "X", List( GeneratorsOfGroup( y[2] ), y[3] ) ] ] );
    if not XB2_Check( h ) then Print( "#W ", name, ": check failed\n" ); fi;
    l := XB2_Get( h, [ triv, 1 ] );
    for i in [ 1 .. Length( l ) ] do BIG_Add( Concatenation( name, ";1^", String( triv ), ";", String( i ) ), SylowSubgroup( l[i], 3 ) ); od;
end;;
# the sets of Section 9 for order 3^n
BIG_All := function( n )
    local y, k, r, u, T, m, D, act, l, i, h, x, e1, e2;
    if n >= 6 then for y in BIG_Rep( 4, 720 ) do BIG_Direct9( "a", y, n-6 ); od; fi;
    if n >= 8 then for y in BIG_Rep( 6, 11520 ) do BIG_Direct9( "g", y, n-8 ); od; for y in BIG_Rep( 6, 40320 ) do BIG_Direct9( "h", y, n-8 ); od; fi;
    if n >= 8 then for y in Filtered( BIG_Rep( 6, 4608 ), y -> y[1][5] = [ 9, 1 ] ) do BIG_Cyclic9( "k1", y, n-8 ); od; fi;
    if n >= 7 then r := 1; for y in BIG_Rep( 5, 7920 ) do BIG_XB( Concatenation( "i", String( r ) ), y, n-7 ); r := r+1; od; fi;
    if n >= 6 then for y in BIG_Rep( 4, 360 ) do BIG_XB( "d", y, n-6 ); od; fi;
    if n >= 8 then for y in BIG_Rep( 6, 360 ) do BIG_XB( "f", y, n-8 ); od; fi;
    if n >= 9 then for y in BIG_Rep( 7, 504 ) do BIG_XB( "k3", y, n-9 ); od; for y in BIG_Rep( 6, 19656 ) do BIG_XB( "l1", y, n-9 ); od; for y in BIG_Rep( 6, 6048 ) do BIG_XB( "l2", y, n-9 ); od; fi;
    if n >= 10 then
        for y in BIG_Rep( 7, 6048 ) do BIG_XB( "l3", y, n-10 ); od; for y in BIG_Rep( 7, 1512 ) do BIG_XB( "l4", y, n-10 ); od;
    fi;
    if n = 10 then
        # b, c, e: two non-trivial factors
        Read( "types_a.g" );
        l := XB2_Get( ValueGlobal( "hS" ), [ 0, 1, 1 ] ); for i in [ 1 .. Length( l ) ] do BIG_Add( Concatenation( "b;", String( i ) ), SylowSubgroup( l[i], 3 ) ); od;
        l := XB2_Get( ValueGlobal( "hS" ), [ 0, 2, 0 ] ); for i in [ 1 .. Length( l ) ] do BIG_Add( Concatenation( "c;", String( i ) ), SylowSubgroup( l[i], 3 ) ); od;
        l := XB2_Get( ValueGlobal( "hA" ), [ 0, 2, 0 ] ); for i in [ 1 .. Length( l ) ] do BIG_Add( Concatenation( "e;", String( i ) ), SylowSubgroup( l[i], 3 ) ); od;
        # j: ( N x N )^2 : 3^2
        u := [ [ 1, 1 ], [ 0, 1 ] ] * Z(3)^0; e1 := IdentityMat( 2, F3 );
        D := SmallGroup( 9, 2 );
        BIG_Add( "j", SplitExtension( D, GModuleByMats( [ KroneckerProduct( KroneckerProduct( u, e1 ), e1 ), KroneckerProduct( KroneckerProduct( e1, u ), e1 ) ], F3 ) ) );
        # k2: 2^{1+6}_-:9: tensor induced; x = ( u, 1, 1 ) sigma on N x N x N
        D := SmallGroup( 9, 1 ); x := KroneckerProduct( KroneckerProduct( u, e1 ), e1 );
        m := NullMat( 8, 8, F3 ); for i in [ 0 .. 7 ] do h := [ QuoInt( i, 4 ), QuoInt( i, 2 ) mod 2, i mod 2 ]; m[ i+1 ][ 4*h[3] + 2*h[1] + h[2] + 1 ] := Z(3)^0; od;
        x := x * m; if Order( x ) <> 9 then Error( "k2" ); fi;
        BIG_Add( "k2", SplitExtension( D, GModuleByMats( [ x, x^3 ], F3 ) ) );
        # k4: ( Q_8^3 x Q_8 ):9 on 3^6 + 3^2
        for y in Filtered( BIG_Rep( 6, 4608 ), y -> y[1][5] = [ 9, 1 ] ) do
            x := First( AsList( SylowSubgroup( y[2], 3 ) ), g -> Order( g ) = 9 ); x := DirectSumMat( y[3]( x ), u ); x := ImmutableMatrix( F3, x );
            BIG_Add( "k4", SplitExtension( D, GModuleByMats( [ x, x^3 ], F3 ) ) );
        od;
    fi;
end;;
XB2_Line := function( f, s ) local n; n := OutputTextFile( f, true ); SetPrintFormattingStatus( n, false ); PrintTo( n, s, "\n" ); CloseStream( n ); end;;
BIG_Write := function( file ) local x; for x in BIG_Out do if Size( x[2] ) <> 3^BIGN then Error( "order ", x[1], Size( x[2] ) ); fi; 
    x := Concatenation( x[1], ";", String( CodePcGroup( x[2] ) ) ); XB2_Line( file, x ); od; end;;
