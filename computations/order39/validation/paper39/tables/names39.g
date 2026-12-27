# The IdGroups of the groups named in the tables of addendum_39.tex.
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
C := n -> CyclicGroup( IsPermGroup, n ); D := DirectProduct; W := WreathProduct; Sy := SymmetricGroup;
id := G -> Concatenation( String( Size( G ) ), "#", String( IdGroup( G )[2] ) );
P := function( name, G ) Print( "NAME ", name, " | ", id( G ), "\n" ); end;
D8 := DihedralGroup( IsPermGroup, 8 ); V4 := D( C( 2 ), C( 2 ) );
P( "2^2", V4 ); P( "2^3", D( C( 2 ), V4 ) ); P( "8", C( 8 ) );
P( "\\Dih(8)", D8 ); P( "2\\times\\Dih(8)", D( C( 2 ), D8 ) ); P( "2^2\\times\\Dih(8)", D( V4, D8 ) );
P( "2^2\\wr 2", W( V4, Sy( 2 ) ) ); P( "2\\times(2^2\\wr 2)", D( C( 2 ), W( V4, Sy( 2 ) ) ) );
P( "4\\times 8", D( C( 4 ), C( 8 ) ) );
gl3 := Image( IsomorphismPermGroup( GL( 2, 3 ) ) ); sl3 := Image( IsomorphismPermGroup( SL( 2, 3 ) ) );
P( "\\GL_2(3)", gl3 ); P( "\\SL_2(3)", sl3 );
P( "2\\times\\GL_2(3)", D( C( 2 ), gl3 ) ); P( "2^2\\times\\GL_2(3)", D( V4, gl3 ) ); P( "2^3\\times\\GL_2(3)", D( C( 2 ), D( V4, gl3 ) ) );
P( "2\\times\\SL_2(3)", D( C( 2 ), sl3 ) ); P( "2^2\\times\\SL_2(3)", D( V4, sl3 ) );
P( "2\\times\\Sym(4)", D( C( 2 ), Sy( 4 ) ) ); P( "2^2\\times\\Sym(4)", D( V4, Sy( 4 ) ) );
P( "\\Sym(5)", Sy( 5 ) ); P( "2\\times\\Sym(5)", D( C( 2 ), Sy( 5 ) ) );
P( "2\\wr\\Sym(4)", W( C( 2 ), Sy( 4 ) ) );
# 2^3:Sym(4) as the Weyl group of type D_4: the signed permutation matrices with an even number of signs
m := Group( Concatenation( List( GeneratorsOfGroup( Sy( 4 ) ), g -> PermutationMat( g, 4 ) ), [ DiagonalMat( [ -1, -1, 1, 1 ] ) ] ) );
P( "2^3{:}\\Sym(4)", Image( IsomorphismPermGroup( m ) ) );
# 2^2:4 as defined in the text
P( "2^2{:}4", SmallGroup( 16, 3 ) ); P( "8{:}4", SmallGroup( 32, 13 ) ); P( "4{:}\\SDih(16)", SmallGroup( 64, 173 ) ); P( "8{:}\\mathrm Q_8", SmallGroup( 64, 179 ) );
# the subgroups of Gamma L_2(9) which contain SL_2(9), and the quotient N(T)/T for a Sylow 3-subgroup T
w := Z( 9 ); if w ^ 2 <> w + Z( 3 ) ^ 0 then w := First( [ 1 .. 8 ], i -> Order( Z( 9 ) ^ i ) = 8 and Z( 9 ) ^ ( 2 * i ) = Z( 9 ) ^ i + Z( 3 ) ^ 0 ); w := Z( 9 ) ^ w; fi;
o := Z( 3 ) ^ 0; B := Basis( GF( 9 ), [ o, w ] );
# F_9^2 with the F_3-basis (1,0),(w,0),(0,1),(0,w), row vectors
real := function( f ) return List( [ [ o, 0 * o ], [ w, 0 * o ], [ 0 * o, o ], [ 0 * o, w ] ], v -> Concatenation( List( f( v ), x -> Coefficients( B, x ) ) ) ); end;
mat := m -> real( v -> v * m );
sl := List( GeneratorsOfGroup( SL( 2, 9 ) ), g -> mat( g ) );
de := mat( [ [ w, 0 * o ], [ 0 * o, o ] ] ); ph := real( v -> List( v, x -> x ^ 3 ) );
G := Group( Concatenation( sl, [ de, ph ] ) ); iso := IsomorphismPermGroup( G );
for z in [ [ "\\SL_2(9)", [] ], [ "\\SL_2(9).\\langle\\varphi\\rangle", [ ph ] ], [ "\\SL_2(9).\\langle\\delta^4\\rangle", [ de ^ 4 ] ], [ "\\SL_2(9).\\langle\\delta^4,\\varphi\\rangle", [ de ^ 4, ph ] ],
           [ "\\SL_2(9).\\langle\\delta^2\\rangle", [ de ^ 2 ] ], [ "\\SL_2(9).\\langle\\delta\\varphi\\rangle", [ de * ph ] ], [ "\\SL_2(9).\\langle\\delta^2,\\varphi\\rangle", [ de ^ 2, ph ] ],
           [ "\\SL_2(9).\\langle\\delta^2,\\delta\\varphi\\rangle", [ de ^ 2, de * ph ] ], [ "\\GL_2(9)", [ de ] ], [ "\\Gamma\\mathrm L_2(9)", [ de, ph ] ] ] do
    H := Image( iso, Group( Concatenation( sl, z[2] ) ) ); T := SylowSubgroup( H, 3 ); N := Normalizer( H, T );
    Print( "SL29 ", z[1], " | order ", Size( H ), " | N(T)/T ", id( N / T ), "\n" );
od;
P( "\\SDih(16)", SmallGroup( 16, 8 ) ); P( "2\\times\\SDih(16)", D( C( 2 ), Image( IsomorphismPermGroup( SmallGroup( 16, 8 ) ) ) ) );
# 26 x 26 and (26 x 26):2 with the interchange composed with inversion of ... : the Borel quotients of PSL_3(27) and PSL_3(27).2
P( "26\\times 26", D( C( 26 ), C( 26 ) ) );
QUIT;
