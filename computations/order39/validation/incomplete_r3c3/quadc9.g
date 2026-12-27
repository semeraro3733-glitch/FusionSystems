# FS39_QuadraticC9Excluded( S, P ) (9 December 2026): validation copy of the rule for
# scripts/transvection.g (see README.md in this directory for the lemma and its proof).
# Uses FS39_SectionMatrices of scripts/transvection.g.
#
# P abelian with |P : Omega_1(P)| = 3, i.e. P = C_9 x 3^r, with r <= 5, centric in S,
# with Out_S(P) = N_S(P)/P elementary abelian of order 9.  L = Agemo_1(P) = Phi(P)
# has order 3, W = Omega_1(P).  If every element of Out_S(P) acts quadratically on
# W/L, but some element does not act quadratically on V = P/Phi(P), then P is not
# essential in any saturated fusion system on S (P taken fully normalized, as for
# the other rules of Stage 2).
FS39_QuadraticC9Excluded := function( S, P )
    local N, W, L, r, matsU, matsV, TU, TV;
    if not IsAbelian( P ) or IsElementaryAbelian( P ) then return false; fi;
    N := Normalizer( S, P );
    if Index( N, P ) <> 9 or not IsSubset( P, Centralizer( S, P ) ) then return false; fi;
    if not IsElementaryAbelian( N / P ) then return false; fi;
    W := Omega( P, 3, 1 );
    if Index( P, W ) <> 3 then return false; fi;
    L := Agemo( P, 3, 1 );
    r := LogInt( Size( W ), 3 ) - 1;
    if r < 1 or r > 5 or Size( L ) <> 3 then return false; fi;
    matsU := FS39_SectionMatrices( N, W, L );
    matsV := FS39_SectionMatrices( N, P, L );
    TU := Group( matsU, IdentityMat( r, GF( 3 ) ) );
    TV := Group( matsV, IdentityMat( r + 1, GF( 3 ) ) );
    if not ForAll( Elements( TU ), x -> IsZero( ( x - One( TU ) )^2 ) ) then return false; fi;
    if ForAll( Elements( TV ), x -> IsZero( ( x - One( TV ) )^2 ) ) then return false; fi;
    Info( InfoFusionSystems, 1, "transvection.g: P = C9 x 3^", r, ", Out_S(P) = 3^2 is quadratic on Omega_1(P)/Agemo_1(P) ",
          "but not on P/Phi(P): no automizer candidate" );
    return true;
end;
