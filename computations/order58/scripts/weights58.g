#############################################################################
##
##  weights58.g    Eigenvalues of an automorphism y of P of order dividing 4 on S = P^*/U, and the numbers of invariant U with a given set of
##                 eigenvalues.  The eigenvalues are powers of 2 in GF(5); they are given by their exponents 0, 1, 2, 3.
##
# multiplicities [ m_0, m_1, m_2, m_3 ] of the eigenvalues 2^j of the matrix A
G58_Mult := function( A ) local n; n := Length( A ); if n = 0 then return [ 0, 0, 0, 0 ]; fi; return List( [ 0 .. 3 ], j -> n - RankMat( A - (2*o5)^j*A^0 ) ); end;;
# the multiplicities of the automorphism y (element of the model) on the layers of the lower exponent-5 central series of P
G58_WeightsP := function( R, y )
  local a, ser, res, i, pcg, A;
  a := R.h.from( y ); ser := PCentralSeries( R.P, 5 ); res := [];
  for i in [ 1 .. Length( ser )-1 ] do pcg := Pcgs( ser[i] ) mod Pcgs( ser[i+1] );
    A := List( pcg, g -> ExponentsOfPcElement( pcg, ImagesRepresentative( a, g ) )*o5 ); Add( res, G58_Mult( A ) ); od;
  return res;
end;;
# the types: for every component of M^* (eigenvalue mu of the dual action) the exponent of the eigenvalue mu^-1 on K = M/U, dim, dimN
G58_CompWeights := function( D )
  return List( D.comps, function( c ) local v, mu; v := c.basis[1]; mu := First( [ 0 .. 3 ], j -> v*D.A = (2*o5)^j*v ); if mu = fail then return fail; fi; return [ ( 4-mu ) mod 4, c.dim, c.dimN ]; end );
end;;
# all types [ i_1, .., i_r ] with the number of Y (Y cap N^0 = 0), as list of rec( type, wK, number )
G58_Types := function( cw, s )
  local res, rec1;
  res := [];
  rec1 := function( j, left, typ, num ) local i, k, w;
    if j > Length( cw ) then if left = 0 then w := [ 0, 0, 0, 0 ]; for k in [ 1 .. Length( cw ) ] do w[ cw[k][1]+1 ] := w[ cw[k][1]+1 ] + typ[k]; od; Add( res, rec( type := typ, wK := w, number := num ) ); fi; return; fi;
    for i in [ 0 .. Minimum( left, cw[j][3] ) ] do rec1( j+1, left-i, Concatenation( typ, [ i ] ), num*G58_Gbin( cw[j][3], i, 5 )*5^( i*( cw[j][2]-cw[j][3] ) ) ); od; end;
  rec1( 1, s, [], 1 ); return res;
end;;
