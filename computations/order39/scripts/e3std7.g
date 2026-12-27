#############################################################################
##
##  e3std7.g   Automizer candidates for an elementary abelian P of order 3^7
##             with T = Aut_S(P) of order 9 acting on P as P1 + P2 + F
##             (validation/known4_a6/README.md; 9 December 2026).
##
##  P1, P2 are the permutation modules of T = <s1, s2> on T/<s2> and T/<s1>,
##  F is trivial: s1 = (1,2,3), s2 = (4,5,6) as permutation matrices on
##  GF(3)^7.  This is the class of E = 3^7 = B1 x B2 x C3 in
##  Syl_3(Alt(21)) = W x W x C3 (known.4), for which the enumeration of the
##  package is out of reach (|GL_7(3)| ~ 1.3 10^23).  By the README every
##  subgroup A of GL(P) with T as a Sylow 3-subgroup and a strongly
##  3-embedded subgroup is GL(P)-conjugate to one of the 32 groups of
##  validation/known4_a6/e3std7_cands.txt (validation/known4_a6/e3cands.g):
##  O^{3'}(A) = A6 on the permutation module of degree 6 plus a trivial
##  module (16 classes), or O^{3'}(A) = 2^5:A6 on the monomial module of
##  dimension 6 plus a trivial module (16 classes).
##
##  FS39_E3Std7Candidates( S, P ) returns these candidates as lists of
##  automorphisms of P, conjugated so that they contain Aut_S(P) as a Sylow
##  3-subgroup (one for each GL(P)-class, as ProtoEssentialAutomizerCandidates
##  expects), or fail if P is not of this kind.  To be read after
##  ../order38/scripts/reduce.g (FS38_AutSMatrices, FS38_ModuleConjugator).
##  FS39_USE_E3STD7 := false switches it off.
##
if not IsBound( FS39_USE_E3STD7 ) then FS39_USE_E3STD7 := true; fi;
FS39_E3Std7Data := fail;
FS39_E3Std7Load := function()
    local F3, lines, w, cands;
    if FS39_E3Std7Data <> fail then return FS39_E3Std7Data; fi;
    F3 := GF( 3 );
    lines := Filtered( SplitString( StringFile( FS39_Path( "validation/known4_a6/e3std7_cands.txt" ) ), "\n" ),
                       l -> l <> "" and l[1] <> '#' );
    cands := [];
    for w in List( lines, l -> SplitString( l, ";" ) ) do
        Add( cands, rec( num := Int( w[1] ), type := w[2], order := Int( w[3] ),
            gens := List( EvalString( w[4] ), m -> ImmutableMatrix( F3, m * One( F3 ) ) ) ) );
    od;
    if Length( cands ) <> 32 then Error( "e3std7_cands.txt: 32 candidates expected" ); fi;
    FS39_E3Std7Data := rec( cands := cands,
        T0mats := [ ImmutableMatrix( F3, PermutationMat( (1,2,3), 7, F3 ) ), ImmutableMatrix( F3, PermutationMat( (4,5,6), 7, F3 ) ) ] );
    return FS39_E3Std7Data;
end;

FS39_E3Std7Candidates := function( S, P )
    local N, Tmat, d, X, pcgs, res, H, mats;
    if not FS39_USE_E3STD7 then return fail; fi;
    if Size( P ) <> 3^7 or not IsElementaryAbelian( P ) then return fail; fi;
    N := Normalizer( S, P );
    if Index( N, P ) <> 9 then return fail; fi;
    Tmat := FS38_AutSMatrices( S, P, N );
    if Size( Tmat ) <> 9 then return fail; fi;
    d := FS39_E3Std7Load();
    # X^-1 T0 X = Aut_S(P) (as matrix groups on P with the basis Pcgs(P)), or fail
    X := FS38_ModuleConjugator( d.T0mats, GeneratorsOfGroup( Tmat ) );
    if X = fail then return fail; fi;
    pcgs := Pcgs( P ); res := [];
    for H in d.cands do
        mats := List( H.gens, m -> X^-1 * m * X );
        Add( res, List( mats, m -> GroupHomomorphismByImagesNC( P, P, pcgs,
            List( [ 1 .. 7 ], i -> PcElementByExponentsNC( pcgs, List( m[i], IntFFE ) ) ) ) ) );
    od;
    Info( InfoFusionSystems, 1, "E = 3^7 with Aut_S(E) = 3^2 acting as P1 + P2 + F: the 32 automizer candidates of validation/known4_a6 (e3std7.g)" );
    return res;
end;
