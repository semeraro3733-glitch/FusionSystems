#############################################################################
##
##  realizable_products.g   The number of the fusion systems of product type whose two constituents are fusion systems of finite groups;  by Proposition 2.1 of the paper these are the realizable ones.
##
##  The realizable systems on the factors, here as pairs [ number of F^0, |Gamma| ] of products58.g (C. Parker, J. Semeraro, Math. Comp. 90 (2021), Tables 4, 5 and 8;  A. Ruiz, A. Viruel for p^{1+2}_+):
##    5^{1+2}_+           all three
##    SmallGroup(5^4,7)   F(5^4,7,j) for j = 1, 11, 23 (PSU_5(4) and extensions), 21, 26 (PSp_4(5) and extension), 22 (Co_1)
##    SmallGroup(5^5,30)  F(5^5,30,j) for j = 12, 53 (PGU_5(4).2, PGU_5(4).4) and 20 (E_8(2))
##    7^{1+2}_+           all except for the three systems of Ruiz and Viruel with V-classes 4+4, 2+6 and 8
##    SmallGroup(7^4,7)   PSp_4(7) and PSp_4(7).2
##
##  usage (in this directory):  gap -q -b -o 3g -l ";../../../gap" -c 'PR_JOB := "5:3x5";' realizable_products.g < /dev/null        with PR_JOB = "5:3x3", "5:3x4", "5:3x5", "5:4x4", "7:3x3" or "7:3x4"
##
Read( "products58.g" );
REAL := rec( 125_3 := [ [ 1, 1 ], [ 1, 2 ], [ 2, 1 ] ], 625_7 := [ [ 1, 1 ], [ 1, 2 ], [ 1, 4 ], [ 11, 1 ], [ 11, 2 ], [ 12, 1 ] ], 3125_30 := [ [ 12, 2 ], [ 12, 4 ], [ 20, 1 ] ],
  343_3 := [ [ 1, 1 ], [ 1, 2 ], [ 1, 3 ], [ 1, 6 ], [ 2, 1 ], [ 2, 2 ], [ 3, 1 ], [ 3, 2 ], [ 4, 1 ], [ 4, 2 ] ], 2401_7 := [ [ 3, 1 ], [ 3, 2 ] ] );;
f := rec( 5_3x3 := [ "125_3", "125_3" ], 5_3x4 := [ "125_3", "625_7" ], 5_4x4 := [ "625_7", "625_7" ], 5_3x5 := [ "125_3", "3125_30" ], 7_3x3 := [ "343_3", "343_3" ], 7_3x4 := [ "343_3", "2401_7" ] ).( ReplacedString( PR_JOB, ":", "_" ) );;
if ForAny( f, x -> not IsSubset( PR_LABELS.( x ), REAL.( x ) ) ) then Print( "FAILURE a label does not occur: ", f, "\n" ); fi;
r := Filtered( PR_ALL, x -> PR_LABELS.( f[1] )[x[3]] in REAL.( f[1] ) and PR_LABELS.( f[2] )[x[4]] in REAL.( f[2] ) );;
Print( "RESULT realizable constituents: ", Length( r ), " of ", Length( PR_ALL ), "; by [ index, interchanged ] ", Collected( List( r, x -> x{[ 5, 6 ]} ) ), "\n" ); QUIT;
