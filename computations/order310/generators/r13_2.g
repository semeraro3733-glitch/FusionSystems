# r13_2.g   to be set before: NN (9 or 10; |S| = 3^NN), WORK (directory for the output raw13_2_<NN-7>.txt, lines <V>;<case>;<code of G>); run in this directory
# R = 13, two constituents of dimension 3 in E: V = [E,R] = 3^6 or 9^3, V_0 = 3^3 (isomorphic to V/V_0), C = C_E(R) acts on V as a subgroup Cbar of
# Hom_R( V/V_0, V_0 ) = F_27 of order 9 or 27 (order 1 and 3 already occur for A_4).  D = N_S(R) = C<x>.   All groups G = V:(D R) of order 13*3^NN are written.
SetPrintFormattingStatus( "*stdout*", false );;
Read( "can.g" );;
F := GF( 3 );; K := GF( 27 );; z := Z( 27 );; B := Basis( AsVectorSpace( F, K ), [ z^0, z, z^2 ] );;
mat := f -> List( [ z^0, z, z^2 ], b -> Coefficients( B, f( b ) ) );;
I3 := IdentityMat( 3, F );; O3 := NullMat( 3, 3, F );;
blk := function( a, b, c, d ) return ImmutableMatrix( F, Concatenation( List( [ 1 .. 3 ], i -> Concatenation( a[i], b[i] ) ), List( [ 1 .. 3 ], i -> Concatenation( c[i], d[i] ) ) ) ); end;;
# rows: first three basis vectors = V_b, last three = V_0;  c_a: v_b -> v_b + a v_b (in V_0)
ca := a -> blk( I3, mat( b -> a*b ), O3, I3 );; ze := z^2;; mz := mat( b -> ze*b );; rz := blk( mz, O3, O3, mz );; mf := mat( b -> b^3 );; fr := blk( mf, O3, O3, mf );;
as := [ z^0, z, z^2 ];;
HM := Group( Concatenation( List( as, ca ), [ rz, fr ] ) );; Print( "|H| = ", Size( HM ), "\n" );
iso := IsomorphismPcGroup( HM );; H := Image( iso );; hg := List( GeneratorsOfGroup( HM ), g -> Image( iso, g ) );;
# V = 3^6
V1 := ElementaryAbelianGroup( 3^6 );; g1 := GeneratorsOfGroup( V1 );;
aut1 := List( GeneratorsOfGroup( HM ), m -> GroupHomomorphismByImages( V1, V1, g1, List( m, r -> Product( [ 1 .. 6 ], i -> g1[i]^IntFFE( r[i] ) ) ) ) );;
# V = 9^3 = O/9, O = Z_3[t]/( f ): f a lift of the minimal polynomial of z with t of order 26 modulo 9
R9 := Integers mod 9;; f0 := List( CoefficientsOfUnivariatePolynomial( MinimalPolynomial( F, z ) ), IntFFE );;
mulx := function( u, f ) local w; w := [ 0, u[1], u[2] ] - u[3] * f{[ 1 .. 3 ]}; return List( w, y -> y mod 9 ); end;;
mul := function( u, v, f ) local r, i, w; r := [ 0, 0, 0 ]; w := v; for i in [ 1 .. 3 ] do r := r + u[i] * w; w := mulx( w, f ); od; return List( r, y -> y mod 9 ); end;;
pow := function( u, n, f ) local r, i; r := [ 1, 0, 0 ]; for i in [ 1 .. n ] do r := mul( r, u, f ); od; return r; end;;
f := First( Cartesian( [ 0 .. 2 ], [ 0 .. 2 ], [ 0 .. 2 ] ), c -> pow( [ 0, 1, 0 ], 26, f0 + 3 * Concatenation( c, [ 0 ] ) ) = [ 1, 0, 0 ] );;
f := f0 + 3 * Concatenation( f, [ 0 ] );; Print( "f = ", f, "\n" );
t := [ 0, 1, 0 ];; t3 := pow( t, 3, f );; bas := [ [ 1, 0, 0 ], t, mul( t, t, f ) ];;
frob := function( u ) return List( u[1] * bas[1] + u[2] * t3 + u[3] * mul( t3, t3, f ), y -> y mod 9 ); end;;
V2 := AbelianGroup( IsPcGroup, [ 9, 9, 9 ] );; g2 := GeneratorsOfGroup( V2 );;
hom9 := fu -> GroupHomomorphismByImages( V2, V2, g2, List( bas, b -> Product( [ 1 .. 3 ], i -> g2[i]^( fu( b )[i] ) ) ) );;
tz := mul( t, t, f );;       # z^2 <-> t^2, of order 13
aut2 := Concatenation( List( [ 1 .. 3 ], i -> hom9( b -> List( b + 3 * mul( b, bas[i], f ), y -> y mod 9 ) ) ), [ hom9( b -> mul( b, tz, f ) ), hom9( frob ) ] );;
res := [];;
OUTF := OutputTextFile( Concatenation( WORK, "/raw13_2_", String( NN - 7 ), ".txt" ), false );; SetPrintFormattingStatus( OUTF, false );;
# rz in the matrices is multiplication by z^2, fr by b -> b^3
for vv in [ [ V1, aut1, "3^6" ], [ V2, aut2, "9^3" ] ] do
    A := Group( vv[2] );; hh := GroupHomomorphismByImages( H, A, hg, vv[2] );;
    if hh = fail then Error( "action" ); fi;
    G1 := SemidirectProduct( H, hh, vv[1] );; pr := Projection( G1 );; R13 := SylowSubgroup( H, 13 );;
    Cfull := Subgroup( H, hg{[ 1 .. 3 ]} );; tr0 := Subgroup( H, [ Image( iso, ca( z^3 - z ) ), Image( iso, ca( z^6 - z^2 ) ) ] );; Print( "ker tr ", Size( tr0 ), " normal ", IsNormal( H, tr0 ), "\n" );
    if NN = 10 then Add( res, [ vv[3], "full", G1 ] ); fi;
    tb := First( as, a -> a + a^3 + a^9 = z^0 );; if tb = fail then tb := First( Elements( K ), a -> a + a^3 + a^9 = z^0 ); fi;
    for j in [ 0, 1, 2 ] do
        Hj := ClosureGroup( ClosureGroup( tr0, R13 ), hg[5] * Image( iso, ca( j * tb ) ) );;
        # its own pc group; the kernel of G_j -> Dbar is V:R13
        Gj := PreImage( pr, Hj );; is := IsomorphismSpecialPcGroup( Gj );; NKer := Image( is, PreImage( pr, R13 ) );; Gj := Image( is );;
        q0 := NaturalHomomorphismByNormalSubgroup( Gj, NKer );; is := IsomorphismPcGroup( Image( q0 ) );; Db := PcGroupCode( CodePcGroup( Image( is ) ), Size( Image( is ) ) );;
        q := GroupHomomorphismByImages( Gj, Db, Pcgs( Gj ), List( Pcgs( Gj ), g -> PcElementByExponents( Pcgs( Db ), ExponentsOfPcElement( Pcgs( Image( is ) ), Image( is, Image( q0, g ) ) ) ) ) );;
        if q = fail or Kernel( q ) <> NKer then Error( "Dbar" ); fi; Print( vv[3], " j=", j, " |G_j| = ", Size( Gj ), " Dbar = ", IdGroup( Db ), "\n" );
        if NN = 9 then Add( res, [ vv[3], Concatenation( "j", String( j ) ), Gj ] );
        elif NN = 10 then
            AutD := AutomorphismGroup( Db );; reps := List( RightCosets( AutD, InnerAutomorphismsAutomorphismGroup( AutD ) ), Representative );;
            for i in [ 1 .. 15 ] do
                D := SmallGroup( 81, i );; AD := AutomorphismGroup( D );;
                Ks := Filtered( NormalSubgroups( D ), U -> Size( U ) = 3 );; Ks := List( Orbits( AD, Ks, function( U, a ) return Image( a, U ); end ), o -> o[1] );;
                for U in Ks do
                    e := NaturalHomomorphismByNormalSubgroup( D, U );; b := IsomorphismGroups( Image( e ), Db );; if b = fail then continue; fi;
                    n := 0;;
                    for al in reps do Add( res, [ vv[3], Concatenation( "j", String( j ), ":81/", String( i ) ), SubdirectProduct( Gj, D, q, e * b * al ) ] ); n := n + 1; od;
                    Print( "   D = 81/", i, ": ", n, "\n" );
                od;
            od;
        fi;
    od;
od;
Print( Length( res ), " groups, orders ", Collected( List( res, r -> Size( r[3] ) / 3^NN ) ), "\n" );
# one group for each fingerprint of S and isomorphism type of S (standard presentation)
fps := [];; keep := [];;
for r in res do
    P := Image( IsomorphismSpecialPcGroup( r[3] ) );; S := SylowSubgroup( P, 3 );; S := Image( IsomorphismPcGroup( S ) );;
    fp := GEN_Fp( S );; k := Position( fps, fp );;
    if k = fail then Add( fps, fp ); Add( keep, [ [ r, P, GEN_Label( S ) ] ] );
    else lab := GEN_Label( S );; if lab = fail or not ForAny( keep[k], y -> y[3] = lab ) then Add( keep[k], [ r, P, lab ] ); fi; fi;
od;
Print( "fingerprints ", Length( fps ), ", groups S ", Sum( List( keep, Length ) ), "\n" );
for l in keep do for y in l do PrintTo( OUTF, y[1][1], ";", y[1][2], ";", CodePcGroup( y[2] ), "\n" ); od; od; CloseStream( OUTF );
QUIT;
