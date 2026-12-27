#############################################################################
##
##  check_product.g   Checks of the table data/e34_gl2xgl4_table.g
##                    (scripts/e34_product_table.g) and of the rule of
##                    scripts/e34.g for candidates on which Out_S(P) acts
##                    non-trivially on P/Z(P).  G = GL_2(3) x GL_4(3) with
##                    the projections pi1, pi2; a row of the table is a class
##                    of subgroups Tb of order 9 of G.
##   1. Every class size |G|/|N_G(Tb)| of the table (|N_G(Tb)| computed by
##      the builder in a permutation representation of G) is recomputed from
##      normalisers in GL_4(3) alone, by Goursat's description of the
##      subgroups of a direct product:
##       - pi1(Tb) = 1: Tb = 1 x T2, size |GL_4(3) : N(T2)|;
##       - |pi1(Tb)| = 3, |pi2(Tb)| = 9: Tb is the graph of a homomorphism
##         f : T2 -> GL_2(3) with image C of order 3 and kernel K, a subgroup
##         of order 3 of T2; given T2 and K there are 4 choices of C and 2 of
##         f, all conjugate under N_{GL_2(3)}(C), so the size is
##         |GL_4(3) : N(T2)| * |K^N(T2)| * 8;
##       - |pi1(Tb)| = |pi2(Tb)| = 3: Tb = C x D, size 4 |GL_4(3) : N(D)|;
##       - Tb = <(a, b)> cyclic: |pi1| = 1: |GL_4(3) : N(<b>)|; |pi1| = 3:
##         8 e9 / 6 with e9 the number of elements of order 9 of GL_4(3)
##         (one class of elements of order 9 in each factor, see below).
##      The sizes add up to the number of subgroups of order 9 of G, counted
##      independently (33 s + 4 n3 elementary abelian, s = 188500 the
##      number of subgroups 3^2 of GL_4(3) (check_table.txt), n3 the number
##      of subgroups of order 3 of GL_4(3); 9 e9 / 6 cyclic).  So the 31
##      rows are all the classes, each once.
##   2. The classes with pi1(Tb) = 1 are the classes 1 x T2 for the ten
##      rows of type 3^2 and the row C9 of the GL_4(3) table, each once.
##   3. The rows with automizer candidates are exactly those not excluded by
##      the rule of FS39_E34Test (excluded: pi1(Tb) <> 1; or pi1(Tb) = 1 and
##      T2 cyclic or in a row of the GL_4(3) table without candidates).  The
##      package's search is incomplete for the two cyclic classes; the
##      argument in the header of scripts/e34.g excludes them.
##
##  usage (from order39): gap -q -b -o 4g -l ";<repo>/gap" validation/e34/check_product.g > validation/e34/check_product.txt
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );
Read( FS39_Path( "scripts/e34.g" ) );
Read( FS39_Path( "data/e34_gl2xgl4_table.g" ) );
SizeScreen( [ 4096, 100 ] );
F3 := GF( 3 );
G2 := GL( 4, 3 ); G1 := GL( 2, 3 );
nG := Size( G1 ) * Size( G2 );
Print( "# |G| = ", nG, ", ", Length( E34_PRODUCT_TABLE ), " rows\n" );

# elements of 3-power order of GL_4(3) and GL_2(3) by conjugacy classes
cl2 := ConjugacyClasses( G2 );
e3 := Sum( Filtered( cl2, c -> Order( Representative( c ) ) = 3 ), Size );
e9 := Sum( Filtered( cl2, c -> Order( Representative( c ) ) = 9 ), Size );
n9cl := Number( cl2, c -> Order( Representative( c ) ) = 9 );
cl1 := ConjugacyClasses( G1 );
a3 := Sum( Filtered( cl1, c -> Order( Representative( c ) ) = 3 ), Size );
a3cl := Number( cl1, c -> Order( Representative( c ) ) = 3 );
n3 := e3 / 2;
s := 188500;
Print( "# GL_4(3): ", e3, " elements of order 3 (", n3, " subgroups), ", e9, " of order 9 in ", n9cl, " class(es); ",
       "GL_2(3): ", a3, " elements of order 3 in ", a3cl, " class(es)\n" );
expected := s * ( 1 + ( a3 / 2 ) * 8 ) + ( a3 / 2 ) * n3 + ( 1 + a3 ) * e9 / 6;
Print( "# subgroups of order 9 of G, counted from the factors: ", expected, "\n" );

ok := true; tot := 0; seen := []; pi1rows := [];
for i in [ 1 .. Length( E34_PRODUCT_TABLE ) ] do
    r := E34_PRODUCT_TABLE[i];
    g1 := List( r.gens, g -> ImmutableMatrix( F3, g[1] * One( F3 ) ) );
    g2 := List( r.gens, g -> ImmutableMatrix( F3, g[2] * One( F3 ) ) );
    Tb := Group( List( r.gens, g -> ImmutableMatrix( F3, DirectSumMat( g[1], g[2] ) * One( F3 ) ) ) );
    T1 := Group( g1, IdentityMat( 2, F3 ) ); T2 := Group( g2, IdentityMat( 4, F3 ) );
    if Size( Tb ) <> 9 or IsCyclic( Tb ) <> r.cyclic or Size( T1 ) <> r.pi1 or Size( T2 ) <> r.pi2 then
        Print( "row ", i, ": MISMATCH of the stored invariants\n" ); ok := false;
    fi;
    size := nG / r.NT;
    tot := tot + size;
    N2 := Normalizer( G2, T2 );
    rows := fail;
    if Size( T1 ) = 1 then
        pred := Size( G2 ) / Size( N2 );
        if r.cyclic then rows := "C9"; else rows := FS39_E34RowsOf( T2 ); fi;
        Add( pi1rows, rows );
    elif Size( T2 ) = 9 and not r.cyclic then
        # the kernel of pi1 on Tb, as a subgroup of T2
        K := Group( List( Filtered( Elements( Tb ), x -> IsOne( x{[ 1, 2 ]}{[ 1, 2 ]} ) ), x -> x{[ 3 .. 6 ]}{[ 3 .. 6 ]} ), IdentityMat( 4, F3 ) );
        if Size( K ) <> 3 then Print( "row ", i, ": kernel of order ", Size( K ), "\n" ); ok := false; fi;
        pred := Size( G2 ) / Size( N2 ) * Length( Orbit( N2, K, OnPoints ) ) * 8;
        rows := FS39_E34RowsOf( T2 );
    elif Size( T2 ) = 3 then
        pred := ( a3 / 2 ) * Size( G2 ) / Size( N2 );
    else
        # cyclic with |pi1| = 3
        pred := a3 * e9 / 6;
    fi;
    excl := Size( T1 ) > 1 or Size( T2 ) < 9 or IsCyclic( T2 ) or
            not ForAny( FS39_E34Rows, x -> x.ncands > 0 and FS39_E34Conjugate( x.basis, T2 ) );
    Print( "row ", i, ": cyclic ", r.cyclic, ", |pi1| = ", r.pi1, ", |pi2| = ", r.pi2, ", GL_4(3) row of pi2 ", rows,
           ", class size ", size, " (recomputed ", pred, "), ", r.ncands, " candidates", ", incomplete ", r.incomplete,
           ", excluded by the rule ", excl );
    if pred <> size then Print( "  SIZE MISMATCH" ); ok := false; fi;
    if excl = ( r.ncands > 0 ) then
        if r.incomplete and r.cyclic and excl then
            Print( "  (cyclic: excluded by the argument of scripts/e34.g)" );
        else
            Print( "  RULE MISMATCH" ); ok := false;
        fi;
    elif r.incomplete and not r.cyclic then
        Print( "  INCOMPLETE" ); ok := false;
    fi;
    Print( "\n" );
od;
Print( "# total of the class sizes: ", tot, ", expected ", expected, "\n" );
if tot <> expected then ok := false; fi;
# check 2: the pi1 = 1 classes are the 11 classes of GL_4(3)
Print( "# GL_4(3) rows of the classes with pi1 = 1: ", pi1rows, "\n" );
if Set( pi1rows ) <> Set( Concatenation( List( [ 1 .. Length( FS39_E34Rows ) ], i -> [ i ] ), [ "C9" ] ) ) or Length( pi1rows ) <> Length( FS39_E34Rows ) + 1 then
    Print( "# the classes with pi1 = 1 are NOT the 11 classes of GL_4(3)\n" ); ok := false;
fi;
if ok then Print( "# all checks passed\n" ); else Print( "# SOME CHECK FAILED\n" ); fi;
QUIT;
