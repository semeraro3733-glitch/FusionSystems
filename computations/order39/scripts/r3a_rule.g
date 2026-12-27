#############################################################################
##
##  r3a_rule.g   Rule (R3a) with the characteristic check (23 November 2026).
##
##  Rule (R3a) of FS38_Cheap (../order38/scripts/reduce.g: "a single candidate
##  essential subgroup, normal in S") and of the filters of scripts/
##  pattern32.g and scripts/pclass2_filter.g ("a single candidate is left,
##  normal in S") needs every essential subgroup to be S-conjugate to a
##  candidate; Gautam's theorem only gives an F-conjugate one.  For the order
##  3^8 the closure computation (../order38/scripts/closure_check.g) showed
##  this for all groups concerned.  For the order 3^9 the rejection is kept
##  only if the candidate E is characteristic in S: then it is rule (R3) with
##  W = E, valid whatever the closure of the candidates is.  Otherwise the group
##  goes on with this candidate (to Stage 1b and Stage 2, which close the
##  candidates under Aut(S)).  The line of a group is unchanged when E is
##  characteristic.  The rejections by (R3a) made before (from 23 November
##  2026, about 10:00 UTC on, this file is read) are checked by scripts/r3a_check.g.
##
##  This file is read after reduce.g by scripts/stage1a.g, scripts/stage2.g,
##  scripts/stage1b.g, and by scripts/pattern32.g and scripts/pclass2_filter.g.
##  Reading it again is harmless; if reduce.g was read again in between, the
##  wrapper of FS38_Cheap is installed again.  FS39_R3A_CHECK := false
##  switches the check off (used by scripts/r3a_check.g to see the plain
##  outcome).
##
if not IsBound( FS39_R3A_CHECK ) then FS39_R3A_CHECK := true; fi;
# the automorphism group of autpgrp, kept here so that a later replacement of the global
# (scripts/cheap_defer.g defers Aut(E) of large candidates) cannot reach this test
if not IsBound( FS39_AutPGroupOriginal ) then FS39_AutPGroupOriginal := AutomorphismGroupPGroup; fi;
# A cheap sufficient condition, tried first (AutomorphismGroupPGroup needs more than 4 GB for some
# groups of rank 6): if E contains Phi(S), with |S:E| <= 9, and no other subgroup M of S containing
# Phi(S) with |S:M| = |S:E| has the same values of the invariants below (all defined by S and M
# alone, so preserved by Aut(S)), then Aut(S) fixes E.  Returns true, or fail if it does not apply.
FS39_PairInvariants := [
    function( S, M ) return Size( Centre( M ) ); end,
    function( S, M ) return Size( DerivedSubgroup( M ) ); end,
    function( S, M ) return Size( Intersection( Centre( M ), Centre( S ) ) ); end,
    function( S, M ) return Size( FrattiniSubgroup( M ) ); end,
    function( S, M ) return Exponent( M ); end,
    function( S, M ) return NilpotencyClassOfGroup( M ); end,
    function( S, M ) return Size( Centralizer( S, M ) ); end,
    function( S, M ) return Size( Agemo( M, 3 ) ); end,
    function( S, M ) return Size( Omega( M, 3 ) ); end,
    function( S, M ) return Size( Centre( DerivedSubgroup( M ) ) ); end,
    function( S, M ) return Collected( List( ConjugacyClasses( M ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ); end ];
FS39_UniqueByInvariants := function( S, E )
    local P, hom, V, pcgs, d, k, F, vE, subs, inv, U, M, i, val, same, n;
    P := FrattiniSubgroup( S );
    if not IsSubset( E, P ) then return fail; fi;
    k := LogInt( Index( S, E ), 3 );
    if k < 1 or k > 2 then return fail; fi;
    hom := NaturalHomomorphismByNormalSubgroup( S, P );
    V := Image( hom ); pcgs := Pcgs( V ); d := Length( pcgs ); F := GF( 3 );
    # the subspaces of codimension k of V = GF(3)^d, as kernels of k-dimensional row spaces of functionals
    n := Size( Subspaces( F^d, k ) );
    if n > 15000 then return fail; fi;
    inv := [];
    for U in Subspaces( F^d, k ) do
        M := PreImage( hom, Subgroup( V, List( NullspaceMat( TransposedMat( BasisVectors( Basis( U ) ) ) ),
                                               v -> PcElementByExponents( pcgs, List( v, IntFFE ) ) ) ) );
        if M = E then continue; fi;
        same := true;
        for i in [ 1 .. Length( FS39_PairInvariants ) ] do
            if not IsBound( inv[i] ) then inv[i] := FS39_PairInvariants[i]( S, E ); fi;
            if FS39_PairInvariants[i]( S, M ) <> inv[i] then same := false; break; fi;
        od;
        if same then return fail; fi;
    od;
    return true;
end;
if not IsBound( FS39_IsCharacteristicPGroup ) then
    FS39_IsCharacteristicPGroup := function( S, E )
        local a, f;
        if FS39_UniqueByInvariants( S, E ) = true then return true; fi;
        a := FS39_AutPGroupOriginal( S );
        if IsBound( a.deferred ) then Error( "FS39_IsCharacteristicPGroup: no automorphism group" ); fi;
        for f in Concatenation( a.glAutos, a.agAutos ) do
            if ForAny( GeneratorsOfGroup( E ), e -> not ImagesRepresentative( f, e ) in E ) then return false; fi;
        od;
        return true;
    end;
fi;
if not IsBound( FS39_CheapWrapper ) then
    FS39_CheapWrapper := function( S )
        local r;
        r := FS39_CheapPlain( S );
        if FS39_R3A_CHECK and r.status = "reject" and r.reason = "a single candidate essential subgroup, normal in S"
           and not FS39_IsCharacteristicPGroup( S, r.cands[1].E ) then
            r := rec( status := "survive", cands := r.cands,
                      inv := [ Size( Centre( S ) ), NilpotencyClassOfGroup( S ), RankPGroup( S ), Exponent( S ),
                               Size( DerivedSubgroup( S ) ), Size( FrattiniSubgroup( S ) ) ] );
        fi;
        return r;
    end;
fi;
if IsBound( FS38_Cheap ) and not IsIdenticalObj( FS38_Cheap, FS39_CheapWrapper ) then
    FS39_CheapPlain := FS38_Cheap;
    FS38_Cheap := FS39_CheapWrapper;
fi;
