# S_Lambda(9) (Grazian-Parker-Semeraro-van Beek, Notation 2.5): order, centre, and the abelian subgroups; compared with T(b1,b2,c)
Read( "model.g" );
q := 9;; p := 3;;
# V_p(q): basis x^p, x^{p-1}y, ..., y^p; matrix of u(l): x -> x, y -> l x + y (row vectors: images of the basis elements)
MatV := function( l ) local M, i, j, n; n := p; M := NullMat( n+1, n+1, GF(q) );
  # basis element number j+1 = x^{n-j} y^j -> x^{n-j} (l x + y)^j = Sum_k binom(j,k) l^{j-k} x^{n-k} y^k
  for j in [0..n] do for i in [0..j] do M[j+1][i+1] := Binomial( j, i )*One(GF(q))*l^(j-i); od; od; return M; end;
MatL := l -> TransposedMat( Inverse( MatV( l ) ) );
blow := M -> BlownUpMat( Basis( GF(q) ), M );
mk := function( rep ) local m1, m2, n, g, i, e; # split extension of the additive group GF(q) by the module
  g := List( Basis( GF(q) ), b -> blow( rep( b ) ) ); n := Length( g[1] );
  e := []; for i in [1,2] do m1 := IdentityMat( n+1, GF(p) ); m1{[1..n]}{[1..n]} := g[i]; Add( e, m1 ); od;
  for i in [1..n] do m2 := IdentityMat( n+1, GF(p) ); m2[n+1][i] := Z(p)^0; Add( e, m2 ); od; return Group( e ); end;
for r in [ [ "S_3(9)", MatV ], [ "S_Lambda(9)", MatL ] ] do G := mk( r[2] ); iso := IsomorphismPcGroup( G ); P := Image( iso );
  Print( r[1], ": order 3^", LogInt( Size( P ), 3 ), ", |Z| = ", Size( Centre( P ) ), ", class ", NilpotencyClassOfGroup( P ), ", |P'| = ", Size( DerivedSubgroup( P ) ), ", lower central factors ", List( LowerCentralSeriesOfGroup( P ), Size ), ", rank ", LogInt( Size( P )/Size( FrattiniSubgroup( P ) ), 3 ), "\n" ); od;
par := function( n ) if n = "0" then return 0*om; fi; return om^Int( n{[ 2 .. Length( n ) ]} ); end;
L := Filtered( List( SplitString( StringFile( "triples54.txt" ), "\n" ), l -> SplitString( l, " " ) ), l -> Length( l ) = 3 );
res := [];
for l in L do S := CallFuncList( Model10, List( l, par ) ); Add( res, [ Size( S ), Size( Centre( S ) ), NilpotencyClassOfGroup( S ), Exponent( S ), List( LowerCentralSeriesOfGroup( S ), Size ) ] ); od;
Print( Collected( res ), "\n" );
QUIT;
