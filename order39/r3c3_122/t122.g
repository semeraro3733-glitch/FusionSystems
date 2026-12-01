# Rule T122 (r3c3_122/notes.md, Lemmas 3-6; 1 December 2026), applied after Stage 1a to a descendant S of 3^6#122:
# a saturated F on S with O_3(F) = 1 needs an F-essential E (S-conjugate to a Stage 1a candidate) that does not leave
# Phi = Phi(S) invariant, and such an E contains Phi and is either
#   (A1') E = <x> Phi with x^3 = 1, |[Phi, x]| <= 3 and [[x, s], x] = 1 for all s in S, or
#   (A2)  E maximal in S, containing some x with x^3 = 1 and |[Phi, x]| <= 3.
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
FS39_T122Movers := function( S, cands )
    local d, movers, c, E;
    d := FS39_T122Good( S );
    movers := [];
    for c in cands do
        E := c.E;
        if not IsSubset( E, d.FrS ) or E = d.FrS then continue; fi;
        if Index( S, E ) = 9 then
            if ForAny( d.good, x -> x in E and ForAll( d.gens, s -> IsOne( Comm( Comm( x, s ), x ) ) ) ) then Add( movers, [ "A1'", Size( E ) ] ); fi;
        elif Index( S, E ) = 3 then
            if ForAny( d.good, x -> x in E ) then Add( movers, [ "A2", Size( E ) ] ); fi;
        fi;
    od;
    return movers;
end;
