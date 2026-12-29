#############################################################################
##  critz.g   the rank condition (Z) for the end of Stage 1 (REDUCTION.md, 11.5; by a helper session)
##
##  (Z)  F saturated on S, O_3(F) = 1, Z := Omega_1(Z(S)).  For E in E(F) let L_E := O^{3'}(Aut_F(E)).  Then rank Z is at most the sum of dim Z/C_Z(L_E) over
##       representatives E of the S-classes of E(F)   (the intersection of all C_Z(L_E) is normal in F).
##
##  CZ_Bound( S, P ) = an upper bound for dim Z/C_Z(L_P), P a candidate for an essential subgroup, |P| at most 3^9:   V = Omega_1(Z(P)), T = N_S(P)/P;
##       |T| = 3, m1, m2, m3 = number of blocks J_1, J_2, J_3 of T on V:  m2 if m3 = 0, otherwise m2 + m3 + min( m1, m3 + 1 );
##       |T| at least 9:  dim C_V(T).   In both cases at most rank Z.
##
CZ_Bound := function( S, P )
    local N, V, z, g, pc, m, a, r1, r2, m1, m2, m3;
    N := Normalizer( S, P ); V := Omega( Center( P ), 3 ); z := RankPGroup( Omega( Center( S ), 3 ) );
    if Index( N, P ) > 3 then return Minimum( z, LogInt( Size( Centralizer( V, N ) ), 3 ) ); fi;
    g := First( GeneratorsOfGroup( N ), u -> not u in P ); pc := Pcgs( V );
    m := List( pc, e -> ExponentsOfPcElement( pc, e^g ) ) * One( GF( 3 ) ); a := m - m^0; r1 := RankMat( a ); r2 := RankMat( a * a );
    m3 := r2; m2 := r1 - 2 * r2; m1 := Length( pc ) - 2 * m2 - 3 * m3;
    if m3 = 0 then return Minimum( z, m2 ); fi;
    return Minimum( z, m2 + m3 + Minimum( m1, m3 + 1 ) );
end;;
