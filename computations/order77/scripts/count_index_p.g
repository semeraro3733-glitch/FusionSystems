#############################################################################
##
##  count_index_p.g     The number of saturated fusion systems F with O_p(F) = 1 and O^p(F) = F on the groups S = A<x> of maximal class, where A is elementary abelian of order p^m,
##                      3 <= m <= p-1, |x| = p, and x acts on A with one Jordan block.  The theory is in index_p.g.  Used for the group number 2393 of order 7^7 (p = 7, m = 6);
##                      the known numbers for the orders 5^4, 7^4, 5^5 and 7^6 are tests.  An independent second count is in ../validation/index_p_second.g.
##
##  usage (in this directory):  gap -q -b count_index_p.g < /dev/null
##
Read( "index_p.g" );
##  tests: SmallGroup(5^4,7): 30 (Parker, Semeraro, Table 4), SmallGroup(7^4,7): 8 (Table 5), SmallGroup(5^5,30): 58 (Table 8), SmallGroup(7^6,794): 79 (the paper in writing/addendum)
CI_Total( 5, 3, [ S2( 5, 2, fail ) ], 30 );
CI_Total( 7, 3, [ S2( 7, 2, fail ) ], 8 );
##  p = 5, m = 4: also 2.A_6 (with N(U)/U = <(-1,2)>), 2^{1+4}_-:5 (<(1,-1)>), 2^{1+4}_-.A_5 (<(-1,2)>), (4 o 2^{1+4}).A_5 with A_5 = SL_2(4) and (4 o 2^{1+4}).A_6 (all (+-1,s));  exponents of the primitive root 2: -1 = 2^2
CI_Total( 5, 4, [ S2( 5, 3, fail ), S2( 5, 0, 2 ), S2( 5, 1, 1 ), S2( 5, 2, 0 ), irr( "2.A_6", [ [ 2, 1 ] ] ), irr( "2^{1+4}:5", [ [ 0, 2 ] ] ), irr( "2^{1+4}.A_5", [ [ 2, 1 ] ] ),
  irr( "(4o2^{1+4}).A_5", [ [ 2, 0 ], [ 0, 1 ] ] ), irr( "(4o2^{1+4}).A_6", [ [ 2, 0 ], [ 0, 1 ] ] ) ], 58 );
CI_Total( 7, 5, [ S2( 7, 4, fail ), irr( "A_7", [ [ 2, -4 ] ] ) ], 79 );
##  the group number 2393 of order 7^7
CI_Total( 7, 6, CI_Mods2393, fail );
QUIT;
