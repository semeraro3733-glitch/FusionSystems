##  The groups S of order 3^9, rank 6, p-class 3 with S/P_2(S) = 3^(1+2)_+ x 3^4 (the descendants of
##  2187#9302 of step size 2, not produced by anupq).
##
##  Every such S has generators a, b, x1..x4 lifting standard generators of S/P_2(S) (a, b for the
##  factor 3^(1+2)_+), c = [b,a], and P_2(S) = <p1, p2> central of order 9 with p1 = [c,a],
##  p2 = [c,b]: P_2(S) = [Phi(S), S] Phi(S)^3 with Phi(S) = <c> P_2(S), [c, x_i] = 1 (Hall-Witt, as
##  [b, x_i] and [x_i, a] are central) and c^3 = [a, b]^3 = [a^3, b] = 1 (class 3, a^3 central).  All
##  other relations take values in P_2(S): a^3, b^3, x_i^3, [x_i, a], [x_i, b], [x_j, x_i].  Conversely
##  each consistent choice of these 20 values in P_2 = GF(3)^2 gives such a group.  So the family is
##  the image of a subset of GF(3)^40.
##
##  pc generators: a, b, x1, x2, x3, x4, c, p1, p2.

FS39_9302PcGroup := function( par )
    local F, g, coll, word, i, j, k, ok, G;
    F := FreeGroup( 9 );
    g := GeneratorsOfGroup( F );
    word := v -> g[8]^v[1] * g[9]^v[2];
    coll := SingleCollector( F, List( [ 1 .. 9 ], i -> 3 ) );
    # powers
    SetPower( coll, 1, word( par.alpha ) );
    SetPower( coll, 2, word( par.beta ) );
    for i in [ 1 .. 4 ] do SetPower( coll, 2 + i, word( par.xi[i] ) ); od;
    SetPower( coll, 7, word( par.gamma ) );
    # conjugates g_j^g_i = g_j [g_j, g_i], j > i
    SetConjugate( coll, 2, 1, g[2] * g[7] );                         # b^a = b c
    for i in [ 1 .. 4 ] do
        SetConjugate( coll, 2 + i, 1, g[2 + i] * word( par.nu[i] ) );  # [x_i, a]
        SetConjugate( coll, 2 + i, 2, g[2 + i] * word( par.rho[i] ) ); # [x_i, b]
    od;
    k := 0;
    for i in [ 1 .. 4 ] do for j in [ i + 1 .. 4 ] do
        k := k + 1; SetConjugate( coll, 2 + j, 2 + i, g[2 + j] * word( par.mu[k] ) );   # [x_j, x_i]
    od; od;
    SetConjugate( coll, 7, 1, g[7] * g[8] );                         # [c, a] = p1
    SetConjugate( coll, 7, 2, g[7] * g[9] );                         # [c, b] = p2
    for i in [ 1 .. 4 ] do SetConjugate( coll, 7, 2 + i, g[7] * word( par.kappa[i] ) ); od;   # [c, x_i]
    UpdatePolycyclicCollector( coll );
    ok := IsConfluent( coll );
    if not ok then return fail; fi;
    return GroupByRwsNC( coll );
end;

FS39_9302Random := function()
    local v;
    v := function() return [ Random( [ 0 .. 2 ] ), Random( [ 0 .. 2 ] ) ]; end;
    return rec( alpha := v(), beta := v(), gamma := [ 0, 0 ], xi := List( [ 1 .. 4 ], i -> v() ),
                mu := List( [ 1 .. 6 ], i -> v() ), nu := List( [ 1 .. 4 ], i -> v() ),
                rho := List( [ 1 .. 4 ], i -> v() ), kappa := List( [ 1 .. 4 ], i -> [ 0, 0 ] ) );
end;
