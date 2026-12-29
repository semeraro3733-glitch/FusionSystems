#############################################################################
##  gl78_table.g   the groups K = O^{3'}(A) for the elementary abelian subgroups P that are normal in S, |P| = 3^7, |S/P| = 27 or |P| = 3^8, |S/P| = 9
##
##  A = Aut_F(P) has a strongly 3-embedded subgroup and the Sylow 3-subgroup T = S/P.  The possible K and their chief factors in P are those of
##  REDUCTION.md, Section 9 (table a - l; it does not use that P belongs to E*).  For each of them all GF(3)K-modules of dimension 7 or 8 with these chief
##  factors are computed here, up to isomorphism and automorphisms of K:
##    * K perfect: a module with a trivial chief factor has a trivial submodule or a trivial factor module; so all modules come from those with one trivial
##      chief factor less by  EXT( M, 1 )  or  EXT( 1, M );  EXT( Q, W ) = the modules with submodule W and factor module Q, from Z^1/B^1 (linear algebra
##      with a presentation of K);
##    * K = O_2(K):9:  P = [P,O_2(K)] + C_P(O_2(K)).
##  The type {8} with T = 3^2 (4.PSL_3(4), (4 o 2^{1+4}).A_6, 2^{1+6}.A_6) is not contained in the table: there K has a central involution -1, so S splits over
##  P and S is the group j of Section 9; this group is rejected in Stage 1a.
##  Output: GL78_OUT with  GL78 := [ rec( n, Ttype, name, size, gens, Tgens ), ... ],  matrices as lists of integers.
##  to be set before: GL78_OUT;  run in this directory
Read( "prim2.g" );; F3 := GF( 3 );;
G8_Ext := function( rels, Q, W )     # rels: words in the generators as lists of +-i; Q, W: lists of matrices
    local a, b, r, qi, wi, eq, w, blk, L, Rs, R, j, x, l, ZZ, BB, D, i, k, co, res, v, N, m, n;
    a := Length( Q[1] ); b := Length( W[1] ); r := Length( Q ); qi := List( Q, Inverse ); wi := List( W, Inverse );
    eq := List( [ 1 .. r * a * b ], x -> [] );
    for w in rels do
        blk := List( [ 1 .. r ], i -> NullMat( a * b, a * b, F3 ) );
        # suffix products of W
        Rs := [ IdentityMat( b, F3 ) ]; for j in Reversed( [ 2 .. Length( w ) ] ) do if w[j] > 0 then Add( Rs, W[ w[j] ] * Rs[ Length( Rs ) ] ); else Add( Rs, wi[ -w[j] ] * Rs[ Length( Rs ) ] ); fi; od; Rs := Reversed( Rs );
        L := IdentityMat( a, F3 );
        for j in [ 1 .. Length( w ) ] do
            if w[j] > 0 then blk[ w[j] ] := blk[ w[j] ] + KroneckerProduct( TransposedMat( L ), Rs[j] ); L := L * Q[ w[j] ];
            else L := L * qi[ -w[j] ]; blk[ -w[j] ] := blk[ -w[j] ] - KroneckerProduct( TransposedMat( L ), wi[ -w[j] ] * Rs[j] ); fi;
        od;
        for i in [ 1 .. r ] do for k in [ 1 .. a * b ] do Append( eq[ (i-1)*a*b + k ], blk[i][k] ); od; od;
    od;
    ZZ := NullspaceMat( eq ); BB := [];
    for i in [ 1 .. a ] do for j in [ 1 .. b ] do
        D := NullMat( a, b, F3 ); D[i][j] := Z(3)^0; Add( BB, Concatenation( List( [ 1 .. r ], k -> Concatenation( Q[k] * D - D * W[k] ) ) ) );
    od; od;
    BB := BaseMat( BB ); if Length( BB ) = 0 then co := ZZ; elif Length( ZZ ) = 0 then co := []; else co := BaseSteinitzVectors( ZZ, BB ).factorspace; fi;
    res := [];
    for v in Tuples( [ 0, 1, 2 ], Length( co ) ) do
        k := PositionProperty( v, x -> x <> 0 ); if k <> fail and v[k] <> 1 then continue; fi;
        if k = fail then x := List( [ 1 .. r * a * b ], i -> 0 * Z(3) ); else x := ( v * Z(3)^0 ) * co; fi;
        N := [];
        for k in [ 1 .. r ] do
            m := NullMat( a + b, a + b, F3 );
            for i in [ 1 .. a ] do m[i]{[ 1 .. a ]} := Q[k][i]; m[i]{[ a + 1 .. a + b ]} := x{[ (k-1)*a*b + (i-1)*b + 1 .. (k-1)*a*b + i*b ]}; od;
            for i in [ 1 .. b ] do m[a+i]{[ a + 1 .. a + b ]} := W[k][i]; od;
            Add( N, ImmutableMatrix( F3, m ) );
        od;
        Add( res, N );
    od;
    return rec( dim := Length( co ), mods := res );
end;;
G8_Setup := function( K, reps )       # K permutation group with generators gens; reps: list of functions g -> matrix (simple modules)
    local gens, iso, fp, rels, A, out, h;
    gens := GeneratorsOfGroup( K ); iso := IsomorphismFpGroupByGenerators( K, gens ); fp := Image( iso );
    rels := List( RelatorsOfFpGroup( fp ), w -> LetterRepAssocWord( w ) );
    A := AutomorphismGroup( K );
    h := rec( K := K, gens := gens, rels := rels, outer := Filtered( GeneratorsOfGroup( A ), a -> not IsInnerAutomorphism( a ) ), T := SylowSubgroup( K, 3 ) );
    h.simple := List( reps, f -> List( gens, f ) );
    # check
    if not ForAll( h.simple, m -> ForAll( rels, w -> IsOne( Product( w, i -> m[ AbsInt( i ) ]^SignInt( i ) ) ) ) ) then Error( "G8_Setup" ); fi;
    return h;
end;;
G8_Hom := function( h, M ) return GroupHomomorphismByImagesNC( h.K, Group( M ), h.gens, M ); end;;
G8_Iso := function( M, N )
    if List( M, m -> RankMat( m - m^0 ) ) <> List( N, m -> RankMat( m - m^0 ) ) then return false; fi;
    return MTX.IsomorphismModules( GModuleByMats( M, F3 ), GModuleByMats( N, F3 ) ) <> fail;
end;;
# up to isomorphism and twists by automorphisms: the orbit of a module under the outer automorphisms
G8_Reduce := function( h, l )
    local res, seen, M, orb, i, a, hom, N;
    res := []; seen := [];
    for M in l do
        if ForAny( seen, N -> G8_Iso( M, N ) ) then continue; fi;
        Add( res, M ); orb := [ M ]; i := 1;
        while i <= Length( orb ) do
            hom := G8_Hom( h, orb[i] );
            for a in h.outer do
                N := List( h.gens, g -> ImmutableMatrix( F3, ImagesRepresentative( hom, ImagesRepresentative( a, g ) ) ) );
                if not ForAny( orb, O -> G8_Iso( O, N ) ) then Add( orb, N ); fi;
            od;
            i := i + 1;
        od;
        Append( seen, orb );
    od;
    return res;
end;;
G8_Triv := h -> List( h.gens, g -> IdentityMat( 1, F3 ) );;
G8_AddTrivial := function( h, l, k )   # all modules with k more trivial chief factors, K perfect (up to twists)
    local i, new, M, x, y;
    for i in [ 1 .. k ] do
        new := []; for M in l do x := G8_Ext( h.rels, M, G8_Triv( h ) ); y := G8_Ext( h.rels, G8_Triv( h ), M ); Append( new, x.mods ); Append( new, y.mods ); od;
        l := G8_Reduce( h, new );
    od;
    return l;
end;;
G8_Two := function( h, i, j ) return G8_Reduce( h, Concatenation( G8_Ext( h.rels, h.simple[i], h.simple[j] ).mods, G8_Ext( h.rels, h.simple[j], h.simple[i] ).mods ) ); end;;
GL78 := [];;
G8_Add := function( h, name, l )
    local M, hom, t, n, ty, T, r;
    T := h.T; if IsCyclic( T ) then t := [ First( AsList( T ), g -> Order( g ) = Size( T ) ) ]; else t := MinimalGeneratingSet( T ); fi;
    if IsCyclic( T ) then ty := Concatenation( "C", String( Size( T ) ) ); elif IsElementaryAbelian( T ) then ty := Concatenation( "3^", String( LogInt( Size( T ), 3 ) ) ); elif Exponent( T ) = 3 then ty := "3^{1+2}_+"; else ty := "3^{1+2}_-"; fi;
    for M in l do
        hom := G8_Hom( h, M ); n := Length( M[1] );
        if Size( Image( hom ) ) <> Size( h.K ) then Error( "not faithful" ); fi;
        Add( GL78, rec( n := n, Ttype := ty, name := name, size := Size( h.K ), gens := List( M, m -> List( m, r -> List( r, IntFFE ) ) ), Tgens := List( t, g -> List( ImagesRepresentative( hom, g ), r -> List( r, IntFFE ) ) ) ) );
    od;
    Print( "#I ", name, ": ", Length( l ), " modules\n" );
end;;
G8_Lib := function( d, ord ) local l, keys, res, y; l := PR_List( d, [ ord ] ); keys := []; res := []; for y in l do if not y[1]{[1..5]} in keys then Add( keys, y[1]{[1..5]} ); Add( res, y ); fi; od; return res; end;;
XB_Blow := function( mats ) local B; B := Basis( GF( 9 ), [ Z(9)^0, Z(9) ] ); return List( mats, m -> BlownUpMat( B, m ) ); end;;
# n = 7, |T| = 27
for y in G8_Lib( 6, 19656 ) do h := G8_Setup( y[2], [ y[3] ] ); G8_Add( h, "SL2(27) {6,1}", G8_AddTrivial( h, [ h.simple[1] ], 1 ) ); od;
for y in G8_Lib( 6, 6048 ) do h := G8_Setup( y[2], [ y[3] ] ); G8_Add( h, "U3(3) {6,1}", G8_AddTrivial( h, [ h.simple[1] ], 1 ) ); od;
for y in G8_Lib( 7, 6048 ) do h := G8_Setup( y[2], [ y[3] ] ); G8_Add( h, "U3(3) {7}", [ h.simple[1] ] ); od;
for y in G8_Lib( 7, 1512 ) do h := G8_Setup( y[2], [ y[3] ] ); G8_Add( h, "L2(8):3 {7}", [ h.simple[1] ] ); od;
# n = 8, T = 3^2:  SL_2(9) and A_6 with their modules N, U4 and U4, U6
G8_Sym2 := function( m ) local a, b, c, d; a := m[1][1]; b := m[1][2]; c := m[2][1]; d := m[2][2]; return [ [ a^2, 2*a*b, b^2 ], [ a*c, a*d + b*c, b*d ], [ c^2, 2*c*d, d^2 ] ]; end;;
G := SL( 2, 9 );; ov := Orbit( G, [ Z(9)^0, 0*Z(9) ], OnRight );; act := ActionHomomorphism( G, ov, OnRight );;
gm := GeneratorsOfGroup( G );; gp := List( gm, g -> Image( act, g ) );; H := Group( gp );;
nat := GroupHomomorphismByImagesNC( H, Group( XB_Blow( gm ) ), gp, XB_Blow( gm ) );; sy := XB_Blow( List( gm, G8_Sym2 ) );; s2 := GroupHomomorphismByImagesNC( H, Group( sy ), gp, sy );;
A6 := AlternatingGroup( 6 );; u4 := First( MTX.CollectedFactors( PermutationGModule( A6, F3 ) ), x -> x[1].dimension = 4 )[1].generators;;
rho := GroupHomomorphismByImages( A6, Group( u4 ), GeneratorsOfGroup( A6 ), u4 );;
hom := NaturalHomomorphismByNormalSubgroup( H, Center( H ) );; iso := IsomorphismGroups( Image( hom ), A6 );;
hS := G8_Setup( H, [ g -> ImmutableMatrix( F3, Image( nat, g ) ), g -> ImmutableMatrix( F3, Image( rho, Image( iso, Image( hom, g ) ) ) ) ] );;
hA := G8_Setup( A6, [ g -> ImmutableMatrix( F3, Image( rho, g ) ), a -> ImmutableMatrix( F3, Image( s2, PreImagesRepresentative( hom, PreImagesRepresentative( iso, a ) ) ) ) ] );;
G8_Add( hS, "SL2(9) {4,1^4}", G8_AddTrivial( hS, [ hS.simple[1] ], 4 ) );
G8_Add( hS, "SL2(9) {4,4}", G8_Two( hS, 1, 1 ) ); G8_Add( hS, "SL2(9) {4,4'}", G8_Two( hS, 1, 2 ) );
G8_Add( hA, "A6 {4,1^4}", G8_AddTrivial( hA, [ hA.simple[1] ], 4 ) );
G8_Add( hA, "A6 {4,4}", G8_Two( hA, 1, 1 ) ); G8_Add( hA, "A6 {6,1^2}", G8_AddTrivial( hA, [ hA.simple[2] ], 2 ) );
for y in G8_Lib( 6, 11520 ) do h := G8_Setup( y[2], [ y[3] ] ); G8_Add( h, "2^5:A6 {6,1^2}", G8_AddTrivial( h, [ h.simple[1] ], 2 ) ); od;
for y in G8_Lib( 6, 40320 ) do h := G8_Setup( y[2], [ y[3] ] ); G8_Add( h, "2.L3(4) {6,1^2}", G8_AddTrivial( h, [ h.simple[1] ], 2 ) ); od;
for y in G8_Lib( 5, 7920 ) do h := G8_Setup( y[2], [ y[3] ] ); G8_Add( h, "M11 {5,1^3}", G8_AddTrivial( h, [ h.simple[1] ], 3 ) ); od;
# n = 8, T = C_9
for y in G8_Lib( 7, 504 ) do h := G8_Setup( y[2], [ y[3] ] ); G8_Add( h, "L2(8) {7,1}", G8_AddTrivial( h, [ h.simple[1] ], 1 ) ); od;
G8_Mat := function( name, gens, t )      # a soluble K, given by matrices
    local K; K := Group( gens ); if not t in K or Size( K ) / 9 mod 3 = 0 or Order( t ) <> 9 or Size( NormalClosure( K, Group( t ) ) ) <> Size( K ) then Error( name ); fi;
    Add( GL78, rec( n := Length( t ), Ttype := "C9", name := name, size := Size( K ), gens := List( gens, m -> List( m, r -> List( r, IntFFE ) ) ), Tgens := [ List( t, r -> List( r, IntFFE ) ) ] ) );
    Print( "#I ", name, ": order ", Size( K ), "\n" );
end;;
one := Z(3)^0;; u := [ [ 1, 1 ], [ 0, 1 ] ] * one;; q1 := [ [ 0, 1 ], [ 2, 0 ] ] * one;; q2 := [ [ 1, 1 ], [ 1, 2 ] ] * one;; e2 := IdentityMat( 2, F3 );;
if Size( Group( q1, q2 ) ) <> 8 or Size( Group( q1, q2, u ) ) <> 24 then Error( "Q8" ); fi;
G8_DS := function( l ) return ImmutableMatrix( F3, DirectSumMat( l ) ); end;;
x6 := NullMat( 6, 6, F3 );; x6{[1,2]}{[3,4]} := u;; x6{[3,4]}{[5,6]} := e2;; x6{[5,6]}{[1,2]} := e2;;
G8_Mat( "Q8^3:9 {6} + 1 + 1", [ G8_DS( [ q1, e2, e2, e2 ] ), G8_DS( [ q2, e2, e2, e2 ] ), G8_DS( [ x6, e2 ] ) ], G8_DS( [ x6, e2 ] ) );
G8_Mat( "Q8^3:9 {6} + J2", [ G8_DS( [ q1, e2, e2, e2 ] ), G8_DS( [ q2, e2, e2, e2 ] ), G8_DS( [ x6, u ] ) ], G8_DS( [ x6, u ] ) );
G8_Mat( "(Q8^3xQ8):9 {6,2}", [ G8_DS( [ q1, e2, e2, e2 ] ), G8_DS( [ q2, e2, e2, e2 ] ), G8_DS( [ e2, e2, e2, q1 ] ), G8_DS( [ e2, e2, e2, q2 ] ), G8_DS( [ x6, u ] ) ], G8_DS( [ x6, u ] ) );
m := NullMat( 8, 8, F3 );; for i in [ 0 .. 7 ] do b := [ QuoInt( i, 4 ), QuoInt( i, 2 ) mod 2, i mod 2 ]; m[ i+1 ][ 4*b[3] + 2*b[1] + b[2] + 1 ] := one; od;
G8_T3 := function( a, b, c ) return ImmutableMatrix( F3, KroneckerProduct( KroneckerProduct( a, b ), c ) ); end;;
x8 := ImmutableMatrix( F3, G8_T3( u, e2, e2 ) * m );;
G8_Mat( "2^{1+6}_-:9 {8}", [ G8_T3( q1, e2, e2 ), G8_T3( q2, e2, e2 ), x8 ], x8 );
o := OutputTextFile( GL78_OUT, false );; SetPrintFormattingStatus( o, false );;
PrintTo( o, "# the possible groups K = O^{3'}(Aut_F(P)) for elementary abelian P normal in S, |P| = 3^7, |S/P| = 27 or |P| = 3^8, |S/P| = 9; made by generators/gl78_table.g\nGL78 := [\n" );;
for r in GL78 do PrintTo( o, "rec( n := ", r.n, ", Ttype := \"", r.Ttype, "\", name := \"", r.name, "\", size := ", r.size, ",\n  Tgens := ", r.Tgens, ",\n  gens := ", r.gens, " ),\n" ); od;
PrintTo( o, "];\n" );; CloseStream( o );;
Print( "GL78: ", Length( GL78 ), " groups, ", Collected( List( GL78, r -> [ r.n, r.Ttype ] ) ), "\nEND\n" );
QUIT;
