#############################################################################
##
##  check_eab.g   Controls for FS39_EabTest (scripts/e34.g).  For groups
##                S = P : T with P = C9 x 3^4 (normal of index 9) and T a
##                group of automorphisms of P of order 9, FS39_EabTest and
##                the package's own search for the automizer candidates of P
##                (ProtoEssentialAutomizerCandidates, without the candidates
##                function of Stage 2) must agree: P is excluded iff the
##                package finds no candidate.
##   1. T trivial on C9 and acting on 3^4 as the group T of row i of the
##      GL_4(3) table, i = 1 .. 10 (the rows 8 and 10 have candidates);
##   2. T = C9 acting on 3^4 as the group of the row C9;
##   3. T = <s, t>, s : a -> a^4 on C9 (trivial on P/Omega_1(P) and on
##      Omega_1(P)/Agemo_1(P), so in the kernel K) and t a transvection on
##      3^4: the image T2 of T on Omega_1(P)/Agemo_1(P) has order 3.
##
##  usage (from order39): gap -q -b -o 4g -l ";<repo>/gap" validation/e34/check_eab.g > validation/e34/check_eab.txt
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SizeScreen( [ 4096, 100 ] );
F3 := GF( 3 );
C := CyclicGroup( IsPcGroup, 9 ); V := ElementaryAbelianGroup( IsPcGroup, 81 );
P0 := DirectProduct( C, V );
a := Image( Embedding( P0, 1 ), First( Pcgs( C ), x -> Order( x ) = 9 ) );
es := List( Pcgs( V ), x -> Image( Embedding( P0, 2 ), x ) );
gensP := Concatenation( [ a ], es );
# the automorphism of P0 trivial on C9 acting on 3^4 by the matrix M (row vectors: e_i -> sum_j M[i][j] e_j)
AutM := function( M )
    return GroupHomomorphismByImagesNC( P0, P0, gensP,
        Concatenation( [ a ], List( [ 1 .. 4 ], i -> Product( [ 1 .. 4 ], j -> es[j]^IntFFE( M[i][j] ) ) ) ) );
end;
ok := true;
Control := function( label, auts, expectExcluded )
    local T, SD, iso, S, P, N, r, t0, cands, n, t1;
    T := Group( auts );
    if Size( T ) <> 9 then Print( label, ": |T| = ", Size( T ), " (not 9), skipped\n" ); ok := false; return; fi;
    SD := SemidirectProduct( T, IdentityMapping( T ), P0 );
    iso := IsomorphismPcGroup( SD );
    S := Image( iso );
    P := Image( iso, Image( Embedding( SD, 2 ), P0 ) );
    N := Normalizer( S, P );
    t0 := Runtime();
    r := FS39_EabTest( S, P );
    t1 := Runtime() - t0;
    t0 := Runtime();
    cands := ProtoEssentialAutomizerCandidates( S, P, rec() );
    n := FS_CandCount( cands );
    Print( label, ": |S| = 3^", Length( Pcgs( S ) ), ", P abelian ", AbelianInvariants( P ), ", |N:P| = ", Index( N, P ),
           ", C_S(P) = P ", Centralizer( S, P ) = P, "; FS39_EabTest: excluded ", r.excluded );
    if IsBound( r.reason ) then Print( " (", r.reason, ")" ); fi;
    Print( " (", t1, " ms); the package: ", n, " classes of automizer candidates (", Runtime() - t0, " ms)" );
    if r.excluded = ( n > 0 ) then Print( "  DISAGREE" ); ok := false; fi;
    if expectExcluded <> fail and r.excluded <> expectExcluded then Print( "  UNEXPECTED" ); ok := false; fi;
    Print( "\n" );
end;
# 1. the ten rows of type 3^2
for i in [ 1 .. Length( FS39_E34Rows ) ] do
    Control( Concatenation( "row ", String( i ), " (", String( FS39_E34Rows[i].ncands ), " candidates in GL_4(3))" ),
             List( FS39_E34Rows[i].basis, AutM ), FS39_E34Rows[i].ncands = 0 );
od;
# 2. the row C9
r9 := First( GLTABLE_4, r -> r.Ttype = "C9" );
m9 := First( List( r9.Tmats, m -> ImmutableMatrix( F3, m * One( F3 ) ) ), m -> Order( m ) = 9 );
Control( "row C9", [ AutM( m9 ) ], true );
# 3. s in the kernel, t a transvection
s := GroupHomomorphismByImagesNC( P0, P0, gensP, Concatenation( [ a^4 ], es ) );
tr := MutableCopyMat( IdentityMat( 4, F3 ) ); tr[1][2] := One( F3 );
Control( "s (a -> a^4) and a transvection", [ s, AutM( tr ) ], true );
if ok then Print( "# all controls agree\n" ); else Print( "# SOME CONTROL FAILED\n" ); fi;
QUIT;
