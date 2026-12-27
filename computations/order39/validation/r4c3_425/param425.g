# Parametrised descendants of Q = SmallGroup(729, 425) of order 3^9 with |P_2(S)| = 27 (7 December 2026; notes.md).
# Pc generators g1..g9 = a, b, c, y, z1, z2, e1, e2, e3 with Z = <e1, e2, e3> = P_2(S) central and
#   [b, a] = z1, [c, a] = z2, [c, b] = w, [y, a] = gam_a, [y, b] = gam_b, [y, c] = gam_c,
#   [z1, a] = tau_b, [z2, a] = tau_c, [z1, b] = s_bb, [z1, c] = [z2, b] = s_bc, [z2, c] = s_cc,
#   a^3 = kap_a, b^3 = kap_b, c^3 = kap_c, y^3 = kap_y, z1^3 = z2^3 = 1, all other commutators trivial.
# P = [ tau_b, tau_c, s_bb, s_bc, s_cc, w, gam_a, gam_b, gam_c, kap_a, kap_b, kap_c, kap_y ], each a vector in
# GF(3)^3 (a list of 3 integers); the first five must span GF(3)^3 (then Z = [Phi, S] = P_2(S) has order 27).
# Every such S is a descendant of Q (S/Z = Q), and every descendant arises (S = Qs/U for the allowable U
# corresponding to P), so uniformly random P sample the descendants weighted by orbit length.

P425Names := [ "tau_b", "tau_c", "s_bb", "s_bc", "s_cc", "w", "gam_a", "gam_b", "gam_c", "kap_a", "kap_b", "kap_c", "kap_y" ];

MakeS425 := function( P )
    local F, g, coll, E, S;
    F := FreeGroup( 9 );
    g := GeneratorsOfGroup( F );
    coll := SingleCollector( F, List( [ 1 .. 9 ], i -> 3 ) );
    E := v -> g[7]^( v[1] mod 3 ) * g[8]^( v[2] mod 3 ) * g[9]^( v[3] mod 3 );
    # powers
    SetPower( coll, 1, E( P[10] ) );
    SetPower( coll, 2, E( P[11] ) );
    SetPower( coll, 3, E( P[12] ) );
    SetPower( coll, 4, E( P[13] ) );
    # conjugates g_j^g_i = g_j [g_j, g_i] for j > i
    SetConjugate( coll, 2, 1, g[2] * g[5] );          # b^a = b z1
    SetConjugate( coll, 3, 1, g[3] * g[6] );          # c^a = c z2
    SetConjugate( coll, 4, 1, g[4] * E( P[7] ) );     # y^a = y gam_a
    SetConjugate( coll, 5, 1, g[5] * E( P[1] ) );     # z1^a = z1 tau_b
    SetConjugate( coll, 6, 1, g[6] * E( P[2] ) );     # z2^a = z2 tau_c
    SetConjugate( coll, 3, 2, g[3] * E( P[6] ) );     # c^b = c w
    SetConjugate( coll, 4, 2, g[4] * E( P[8] ) );     # y^b = y gam_b
    SetConjugate( coll, 5, 2, g[5] * E( P[3] ) );     # z1^b = z1 s_bb
    SetConjugate( coll, 6, 2, g[6] * E( P[4] ) );     # z2^b = z2 s_bc
    SetConjugate( coll, 4, 3, g[4] * E( P[9] ) );     # y^c = y gam_c
    SetConjugate( coll, 5, 3, g[5] * E( P[4] ) );     # z1^c = z1 s_bc
    SetConjugate( coll, 6, 3, g[6] * E( P[5] ) );     # z2^c = z2 s_cc
    UpdatePolycyclicCollector( coll );
    if not IsConfluent( coll ) then Error( "MakeS425: presentation not consistent" ); fi;
    S := GroupByRwsNC( coll );
    return S;
end;

RandomP425 := function()
    local P;
    repeat
        P := List( [ 1 .. 13 ], i -> List( [ 1 .. 3 ], j -> Random( [ 0 .. 2 ] ) ) );
    until RankMat( P{[ 1 .. 5 ]} * One( GF( 3 ) ) ) = 3;
    return P;
end;
