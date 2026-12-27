LoadPackage( "autpgrp", false );
# Rule T122 (r3c3_122/notes.md, Lemmas 3-6; 1 December 2026), applied after Stage 1a to a descendant S of 3^6#122:
# a saturated F on S with O_3(F) = 1 needs an F-essential E (S-conjugate to a Stage 1a candidate) that does not leave
# Phi = Phi(S) invariant, and such an E contains Phi and is either
#   (A1') E = <x> Phi with x^3 = 1, |[Phi, x]| <= 3 and [[x, s], x] = 1 for all s in S, or
#   (A2)  E maximal in S, containing some x with x^3 = 1 and |[Phi, x]| <= 3;
# a candidate not containing Phi (kind B) is kept as well (conservative: Lemma 4' needs the FF-module theorem).
# FS39_T122Movers( S, cands ) returns the candidates of these two kinds (an empty list: reject).
FS39_T122Lines := [ [ 1, 0, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ], [ 1, 1, 0 ], [ 1, 2, 0 ], [ 1, 0, 1 ], [ 1, 0, 2 ], [ 0, 1, 1 ],
                    [ 0, 1, 2 ], [ 1, 1, 1 ], [ 1, 1, 2 ], [ 1, 2, 1 ], [ 1, 2, 2 ] ];
FS39_T122Good := function( S )
    local FrS, g, good, v, x, X;
    FrS := FrattiniSubgroup( S );
    # three generators of S modulo Phi(S), chosen greedily from the pcgs (MinimalGeneratingSet can be slow)
    g := []; X := FrS;
    for x in Pcgs( S ) do
        if not x in X then Add( g, x ); X := ClosureGroup( X, x ); fi;
        if Length( g ) = 3 then break; fi;
    od;
    if Length( g ) <> 3 or Size( X ) <> Size( S ) then Error( "FS39_T122Good: d(S) <> 3" ); fi;
    good := [];
    for v in FS39_T122Lines do
        x := Product( [ 1 .. 3 ], i -> g[i]^v[i] );
        if x^3 = One( S ) and Index( FrS, Centralizer( FrS, x ) ) <= 3 then Add( good, x ); fi;
    od;
    return rec( FrS := FrS, gens := g, good := good );
end;
# Q9 (r3c3_122/notes.md, Lemma 7): if E = <x> Phi moves Phi, then O^{3'}(Out_F(E)) is SL_2(9) on Z(E)/E' = C_Phi(x)/[Phi, x]
# (natural module; A_6 has no quadratic elements of order 3 on its 4-dimensional module, and S/E acts quadratically),
# so every s outside E induces an isomorphism C_Phi(x)/Z -> Z/[Phi, x], c -> [c, s] (Z = [Phi, S] = P_2(S)).
# With [Phi, x] = 1 (E elementary abelian) the lemma does not apply: Q9 is then taken as true.
FS39_T122Q9 := function( S, d, x )
    local Z, CPx, z0, cosets, s;
    z0 := CommutatorSubgroup( d.FrS, Group( x ) );
    if Size( z0 ) = 1 then return true; fi;
    Z := CommutatorSubgroup( d.FrS, S );
    CPx := Centralizer( d.FrS, x );
    for s in [ d.gens[1], d.gens[2], d.gens[3], d.gens[1] * d.gens[2], d.gens[1] * d.gens[2]^2, d.gens[1] * d.gens[3],
               d.gens[1] * d.gens[3]^2, d.gens[2] * d.gens[3], d.gens[2] * d.gens[3]^2, d.gens[1] * d.gens[2] * d.gens[3],
               d.gens[1] * d.gens[2] * d.gens[3]^2, d.gens[1] * d.gens[2]^2 * d.gens[3], d.gens[1] * d.gens[2]^2 * d.gens[3]^2 ] do
        if s in ClosureGroup( d.FrS, x ) then continue; fi;     # only s outside E = <x> Phi
        if Size( ClosureGroup( CommutatorSubgroup( CPx, Group( s ) ), z0 ) ) <> Size( Z ) then return false; fi;
    od;
    return true;
end;
FS39_T122Movers := function( S, cands )
    local d, movers, c, E;
    d := FS39_T122Good( S );
    movers := [];
    for c in cands do
        E := c.E;
        # a candidate not containing Phi is an abelian <y> C_Phi(y) (Lemma 3), never essential by Lemma 4' (Henke's
        # FF-module theorem); kept only if FS39_T122_KEEP_B is true
        if not IsSubset( E, d.FrS ) then
            if IsBound( FS39_T122_KEEP_B ) and FS39_T122_KEEP_B = true then Add( movers, [ "B", Size( E ) ] ); fi;
            continue;
        fi;
        if E = d.FrS then continue; fi;
        if Index( S, E ) = 9 then
            # kind A1' (<x> Phi = 3^{1+2}_+ x 3^4 moving Phi) cannot be essential by Lemma 8 of r3c3_122/notes.md; an
            # elementary abelian <x> Phi (|[Phi, x]| = 1, Lemma 8 does not apply) is kept
            if ForAny( d.good, x -> x in E and IsTrivial( CommutatorSubgroup( d.FrS, Group( x ) ) ) ) then
                Add( movers, [ "A1ab", Size( E ) ] );
            fi;
        elif Index( S, E ) = 3 then
            if ForAny( d.good, x -> x in E ) then Add( movers, [ "A2", Size( E ) ] ); fi;
        fi;
    od;
    return movers;
end;

# The Stage 1a candidates that can still be essential (r3c3_122/notes.md): not Phi (Lemma 9: some good x has |[Phi, x]| <= 3,
# while an essential Phi would be the natural SL_2(27)-module), not a candidate without Phi (Lemmas 3 and 4'), and not
# <x> Phi = 3^{1+2}_+ x 3^4 with x^3 = 1, |[Phi, x]| = 3 (Lemma 8).
FS39_T122Remaining := function( S, cands, d )
    local rem, c, E, x;
    rem := [];
    for c in cands do
        E := c.E;
        if E = d.FrS then continue; fi;
        if not IsSubset( E, d.FrS ) then continue; fi;
        if Index( S, E ) = 9 then
            x := First( d.gens, g -> g in E and not g in d.FrS );
            if x = fail then x := First( GeneratorsOfGroup( E ), g -> not g in d.FrS ); fi;
            if IsOne( x^3 ) and Index( d.FrS, Centralizer( d.FrS, x ) ) = 3 then continue; fi;
        fi;
        Add( rem, c );
    od;
    return rem;
end;
# Rule T122b: if no candidate remains, the group carries no saturated F with O_3(F) = 1 (S would be normal in F).  If
# only one remains, E, it contains Phi and is normal in S; every essential subgroup of F is F-conjugate to a Stage 1a
# candidate [Gautam], so to E, hence (E being normal in S, by the extension axiom) Aut_F(S)-conjugate to E.  So E is
# normal in F (Alperin) as soon as E is characteristic in S, which is tested with generators of Aut(S) (autpgrp; about
# 50 ms).  A non-characteristic E keeps the group (as for rule (R3a), validation/r3a_char/README.md).
# Returns fail (keep the group) or the reason of the rejection.
FS39_T122IsChar := function( S, E )
    local A;
    # the test of rule (R3a) (scripts/r3a_rule.g: invariants of the subgroups of the same order first, then the
    # original autpgrp, not the wrappers of the Stage 1a caches) when it is loaded
    if IsBound( FS39_IsCharacteristicPGroup ) then return FS39_IsCharacteristicPGroup( S, E ); fi;
    A := AutomorphismGroupPGroup( S );
    return ForAll( A.glAutos, a -> Image( a, E ) = E ) and ForAll( A.agAutos, a -> Image( a, E ) = E );
end;
FS39_T122b := function( S, cands )
    local d, rem;
    d := FS39_T122Good( S );
    if Length( d.good ) = 0 then return "no good element (T122)"; fi;
    rem := FS39_T122Remaining( S, cands, d );
    if Length( rem ) = 0 then return "no candidate left after Lemmas 4', 8, 9 (T122b)"; fi;
    if Length( rem ) = 1 and IsNormal( S, rem[1].E ) and FS39_T122IsChar( S, rem[1].E ) then
        return "a single candidate left after Lemmas 4', 8, 9, characteristic in S (T122b)";
    fi;
    return fail;
end;
