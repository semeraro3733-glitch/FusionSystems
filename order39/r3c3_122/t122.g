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
    local FrS, g, good, v, x;
    FrS := FrattiniSubgroup( S );
    g := MinimalGeneratingSet( S );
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
        # a candidate not containing Phi (an abelian <y> C_Phi(y), Lemmas 3-4): kept, as Lemma 4' (that it cannot be
        # essential) uses the FF-module theorem; it occurs only next to an A1' candidate in the samples
        if not IsSubset( E, d.FrS ) then Add( movers, [ "B", Size( E ) ] ); continue; fi;
        if E = d.FrS then continue; fi;
        if Index( S, E ) = 9 then
            # kind A1' (<x> Phi = 3^{1+2}_+ x 3^4 moving Phi) cannot be essential by Lemma 8 of r3c3_122/notes.md; an
            # elementary abelian <x> Phi (|[Phi, x]| = 1, Lemma 8 does not apply) is kept
            if ForAny( d.good, x -> x in E and IsOne( CommutatorSubgroup( d.FrS, Group( x ) ) ) ) then
                Add( movers, [ "A1ab", Size( E ) ] );
            fi;
        elif Index( S, E ) = 3 then
            if ForAny( d.good, x -> x in E ) then Add( movers, [ "A2", Size( E ) ] ); fi;
        fi;
    od;
    return movers;
end;
