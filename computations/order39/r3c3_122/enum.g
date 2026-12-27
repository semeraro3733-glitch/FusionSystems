# Enumeration of the descendants S = Qs/U of 3^6#122 with condition C at the line <x1> (r3c3_122/notes.md):
# x1^3 in U and dim(D meet U) >= 2, up to the stabilizer H of <x1> in GL_3(3) (1 December 2026).
# Ladder: A = D meet U (a 2-dimensional subspace of D, or D), W = U meet N (5-dimensional, W meet D = A), then
# U = W + <c1, c2 + f2, c3 + f3> with f2, f3 in N/W (c_i = x_i^3).  Each level is reduced to orbit representatives
# under the stabilizer of the previous choices.  ENUM_MODE "count": counts only; "write": also the group codes
# (r3c3_122/groups_<A>.txt, lines  rep;A;W-index;f-index;code).
Read( "r3c3_122/setup.g" );
if not IsBound( ENUM_MODE ) then ENUM_MODE := "count"; fi;
Bm := Concatenation( Nbasis, cubes );
Binv := Bm^-1;
Hc := List( Hmats, Xm -> Bm * Xm * Binv );              # the action in the basis Nbasis, cubes (row vectors)
Hcg := Group( Hc );
z := Zero( F3 ); o := One( F3 );
DM := List( Dvecs, v -> v * Binv );                       # D in these coordinates (last three coordinates 0)
if ForAny( DM, v -> v{[ 9 .. 11 ]} <> [ z, z, z ] ) then Error( "D not in N" ); fi;
canon := V -> SemiEchelonMat( V ).vectors;               # (OnSubspacesByCanonicalBasis uses TriangulizedMat)
OnSub := OnSubspacesByCanonicalBasis;
padN := v -> Concatenation( v, [ z, z, z ] );
# level 1: the 2-dimensional subspaces of D, and D itself
Dsp := VectorSpace( F3, DM );
As := Concatenation( List( AsList( Subspaces( Dsp, 2 ) ), Sp -> TriangulizedMat( BasisVectors( Basis( Sp ) ) ) ), [ TriangulizedMat( DM ) ] );
Aorbs := Orbits( Hcg, As, OnSub );
Print( "#I  level 1: ", Length( As ), " subspaces A, ", Length( Aorbs ), " orbits of lengths ", List( Aorbs, Length ), "\n" );
total := 0; totalW := 0;
for orbA in Aorbs do
    A := orbA[1];
    HA := Stabilizer( Hcg, A, OnSub );
    # level 2: W of dimension 5 in N with W meet D = A; N = A + K with K a complement containing a complement l of A in D
    lD := Filtered( DM, v -> RankMat( Concatenation( A, [ v ] ) ) > Length( A ) );
    lD := Filtered( lD, v -> true ){[ 1 .. 3 - Length( A ) ]};
    Nfull := List( IdentityMat( 8, F3 ), padN );
    K := ShallowCopy( lD );
    for v in Nfull do if RankMat( Concatenation( A, K, [ v ] ) ) > Length( A ) + Length( K ) then Add( K, v ); fi; od;
    if Length( A ) + Length( K ) <> 8 then Error( "K" ); fi;
    Ksp := VectorSpace( F3, K );
    Ws := [];
    for Xs in AsList( Subspaces( Ksp, 5 - Length( A ) ) ) do
        Xb := BasisVectors( Basis( Xs ) );
        if Length( lD ) > 0 and RankMat( Concatenation( Xb, lD ) ) < Length( Xb ) + Length( lD ) then continue; fi;   # X meets l
        Add( Ws, TriangulizedMat( Concatenation( A, Xb ) ) );
    od;
    Worbs := Orbits( HA, Ws, OnSub );
    totalW := totalW + Length( Worbs );
    nA := 0;
    for orbW in Worbs do
        W := orbW[1];
        HW := Stabilizer( HA, W, OnSub );
        # level 3: f2, f3 in N/W, coordinates in a complement R of W in N
        R := [];
        for v in Nfull do if RankMat( Concatenation( W, R, [ v ] ) ) > Length( W ) + Length( R ) then Add( R, v ); fi; od;
        WR := Concatenation( W, R );                      # a basis of N (padded)
        WRinv := List( WR, v -> v{[ 1 .. 8 ]} )^-1;
        fcode := function( U )                            # (f2, f3) of U as a number 0..728
            local res, j, sol, e, u, nco;
            res := [];
            for j in [ 2, 3 ] do
                e := List( [ 1 .. 3 ], i -> z ); e[j] := o;
                sol := SolutionMat( List( U, u -> u{[ 9 .. 11 ]} ), e );
                if sol = fail then Error( "no element with C-part e_j" ); fi;
                u := sol * U;
                nco := u{[ 1 .. 8 ]} * WRinv;              # coordinates in W, R
                Append( res, List( nco{[ 6 .. 8 ]}, IntFFE ) );
            od;
            return Sum( [ 1 .. 6 ], i -> res[i] * 3^( i - 1 ) );
        end;
        Uof := function( c )                              # the subspace U for the number c
            local d, f2, f3, Rb;
            d := CoefficientsQadic( c, 3 ); while Length( d ) < 6 do Add( d, 0 ); od;
            f2 := d{[ 1 .. 3 ]} * o * R; f3 := d{[ 4 .. 6 ]} * o * R;
            return Concatenation( W, [ Concatenation( List( [ 1 .. 8 ], i -> z ), [ o, z, z ] ),
                                       f2 + Concatenation( List( [ 1 .. 8 ], i -> z ), [ z, o, z ] ),
                                       f3 + Concatenation( List( [ 1 .. 8 ], i -> z ), [ z, z, o ] ) ] );
        end;
        # orbits of HW on the 729 numbers (union-find over the generators)
        parent := [ 0 .. 728 ];
        find := function( a ) while parent[a + 1] <> a do a := parent[a + 1]; od; return a; end;
        for g in GeneratorsOfGroup( HW ) do
            for c in [ 0 .. 728 ] do
                c2 := fcode( Uof( c ) * g );
                r1 := find( c ); r2 := find( c2 );
                if r1 <> r2 then parent[ Maximum( r1, r2 ) + 1 ] := Minimum( r1, r2 ); fi;
            od;
        od;
        reps := Filtered( [ 0 .. 728 ], c -> find( c ) = c );
        nA := nA + Length( reps );
        if ENUM_MODE = "write" or ENUM_MODE = "sample" then
            for c in reps do
                if ENUM_MODE = "sample" and Random( [ 1 .. ENUM_ONEIN ] ) <> 1 then continue; fi;
                U := Uof( c ) * Bm;                       # back to the basis mg of M
                Ug := Subgroup( Qs, List( U, Melt ) );
                code := CodePcGroup( Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) ) );
                AppendTo( ENUM_OUT, Length( A ), ";", Position( Worbs, orbW ), ";", c, ";", code, "\n" );
            od;
        fi;
    od;
    total := total + nA;
    Print( "#I  A of dimension ", Length( A ), " (orbit length ", Length( orbA ), "): ", Length( Ws ), " subspaces W, ",
           Length( Worbs ), " orbits; ", nA, " groups (with repetitions across lines)\n" );
od;
Print( "#I  total: ", totalW, " orbits of W, ", total, " groups\n" );
