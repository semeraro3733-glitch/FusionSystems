# Exhaustive check of the two linear-algebra facts behind the transvection lemma of test I.2-4 (notes.md,
# "Refinement of I.2-4, second step").  A = GF(3)^5 with basis b, c, y, z1, z2 (row vectors, right action),
# Rbar = <y, z1, z2>, P2 = <z1, z2>, x = abar: b -> b + z1, c -> c + z2, Rbar fixed; N = x - 1.
# For every reflection al: v -> v + f(v) n with n outside Rbar (f(n) = 1):
#   (A) al N <> eps N al for eps = 1, -1   (Case A: phi does not extend to an automorphism of S);
#   (B) D = < x, al x al > is a 3-group or |D|_3 >= 9   (Case B: D cannot be a non-3-group with |D|_3 = 3).
# Run: gap -q -b -o 2g validation/r4c3_425/i24/refl.g -c 'ReflCheck(); QUIT;'

ReflCheck := function()
    local one, x, N, ns, n, fs, f, al, D, k, cntA, cntB, sizes, nrefl, t;
    t := Runtime();
    one := One( GF( 3 ) );
    x := IdentityMat( 5, GF( 3 ) );
    x[1][4] := one; x[2][5] := one;
    N := x - x^0;
    ns := Filtered( NormedRowVectors( GF( 3 )^5 ), v -> not IsZero( v{[ 1, 2 ]} ) );
    fs := List( Tuples( [ 0 .. 2 ], 5 ), v -> v * one );
    cntA := 0; cntB := 0; sizes := []; nrefl := 0;
    for n in ns do
        for f in Filtered( fs, f -> f * n = one ) do
            nrefl := nrefl + 1;
            al := IdentityMat( 5, GF( 3 ) ) + List( f, c -> c * n );
            if al * N = N * al or al * N = - N * al then cntA := cntA + 1; fi;
            D := Group( x, al * x * al );
            k := Size( D );
            AddSet( sizes, k );
            if k mod 3 = 0 and k mod 9 <> 0 and k <> 3 then cntB := cntB + 1; fi;
        od;
    od;
    Print( "ReflCheck: ", nrefl, " reflections (n outside Rbar); al N = +-N al: ", cntA,
           "; |D|_3 = 3 with D <> <x>: ", cntB, "; orders of D: ", sizes, " (", Runtime() - t, " ms)\n" );
    return [ nrefl, cntA, cntB, sizes ];
end;
