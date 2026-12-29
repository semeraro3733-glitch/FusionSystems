#############################################################################
##  blocks.g   maximal subgroups M of S such that S has at least two non-trivial Jordan blocks on Omega_1(Z(M))  (REDUCTION.md, 11.7);  read by stage1c.g
##
##  S1_Blocks( S )    a list with one record for each maximal subgroup M of S such that V = Omega_1(Z(M)) is not contained in Z(S):
##                    M, V, blocks (the number of non-trivial Jordan blocks of an element t of S - M on V), rank (the rank of t-1 on V), dim (|V| = 3^dim),
##                    index (|M:V|), full (true if V = Z(M))
##  S1_L8( S, P )     true if some V with at least two non-trivial blocks is not contained in P;  then P is not essential in any saturated fusion system on S (Lemma 8)
##  S1_T8( S )        true if V = Z(M), |M:V| = 9, |V| at least 3^5 for some V with at least two non-trivial blocks;  then O_3(F) is not 1 for every saturated F on S (Theorem 8)
##
S1_BlockMemo := fail;;
S1_Blocks := function( S )
    local F, Z, res, M, V, pc, t, m, r, r2;
    if S1_BlockMemo <> fail and IsIdenticalObj( S1_BlockMemo[1], S ) then return S1_BlockMemo[2]; fi;
    F := GF( 3 ); Z := Center( S ); res := [];
    for M in MaximalSubgroups( S ) do
        V := Center( M ); if not IsElementaryAbelian( V ) then V := Omega( V, 3 ); fi;
        if IsSubset( Z, V ) then continue; fi;
        t := First( GeneratorsOfGroup( S ), g -> not g in M ); pc := Pcgs( V );
        m := List( pc, v -> ExponentsOfPcElement( pc, v^t ) ) * One( F ); m := m - m^0; r := RankMat( m ); r2 := RankMat( m^2 );
        Add( res, rec( M := M, V := V, blocks := r - r2, rank := r, dim := Length( pc ), index := Index( M, V ), full := Size( V ) = Size( Center( M ) ) ) );
    od;
    S1_BlockMemo := [ S, res ]; return res;
end;;
S1_L8 := function( S, P ) return ForAny( S1_Blocks( S ), r -> r.blocks >= 2 and not IsSubset( P, r.V ) ); end;;
S1_T8 := function( S ) return ForAny( S1_Blocks( S ), r -> r.blocks >= 2 and r.full and r.index = 9 and r.dim >= 5 ); end;;
