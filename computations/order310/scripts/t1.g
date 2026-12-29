#############################################################################
##  t1.g   rule (T1): a candidate C with |N:C| = 3, N = N_S(C), such that some v in N - C satisfies |[C,v]| = 3, [C,v] <= Z(C).
##         Then every essential structure on C is small with V_C = 3^2, C = V_C x K; if C is not normal in S, then S is in list (3) or (5)
##         of the reduction (helper A, REPORT M3, [B] and [F]), where all systems on S are determined.
##
T1_Small32 := function( N, C )
    local Z, x, Q, q, Z2, reps, c, v, com, gC, y, C1, M1;
    Z := Center( C ); gC := GeneratorsOfGroup( C );
    x := First( GeneratorsOfGroup( N ), g -> not g in C );
    # elements v = x c with [ C, v ] <= Z( C ): c runs over a coset of Z_2( C ) (if there is one)
    if Size( Z ) = Size( C ) then
        return Size( SubgroupNC( C, List( gC, g -> Comm( g, x ) ) ) ) = 3;
    fi;
    q := NaturalHomomorphismByNormalSubgroup( N, Z ); Q := Image( q, C );
    # v Z centralises C/Z
    C1 := Centralizer( Image( q ), Q );
    if IsSubset( Q, C1 ) then return false; fi;
    y := First( GeneratorsOfGroup( C1 ), g -> not g in Q ); Z2 := Intersection( C1, Q );
    for c in Z2 do
        v := PreImagesRepresentative( q, y * c );
        com := SubgroupNC( C, List( gC, g -> Comm( g, v ) ) );       # g -> [ g, v ] is a homomorphism into Z( C )
        if Size( com ) = 3 then return true; fi;
    od;
    return false;
end;;
