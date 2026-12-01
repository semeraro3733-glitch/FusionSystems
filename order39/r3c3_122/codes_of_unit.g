# The codes of the groups of a unit of the reduced descendants of 3^6#122, without Stage 1a (for checks; 1 December
# 2026): FS39_122UnitCodes( i ) returns the list of [ c, code ] for the orbit representatives c of unit i, built as
# in FS39_Run122Unit (r3c3_122/unit122.g).  Needs r3c3_122/setup.g (read by unit122.g).
FS39_122UnitCodes := function( i )
    local z, o, line, w, W, HW, Nfull, R, WR, WRinv, fcode, Uof, parent, find, g, c, c2, r1, r2, reps, l, U, Ug, res;
    z := Zero( F3 ); o := One( F3 );
    line := SplitString( StringFile( "r3c3_122/worbits.txt" ), "\n" )[i];
    w := SplitString( line, ";" );
    W := List( SplitString( w[5], "," ), s -> List( s, ch -> ( IntChar( ch ) - 48 ) * o ) );
    HW := Stabilizer( FS39_122_Hcg, W, OnSubspacesByCanonicalBasis );
    Nfull := List( IdentityMat( 8, F3 ), v -> Concatenation( v, [ z, z, z ] ) );
    R := [];
    for l in Nfull do if RankMat( Concatenation( W, R, [ l ] ) ) > Length( W ) + Length( R ) then Add( R, l ); fi; od;
    WR := Concatenation( W, R );
    WRinv := List( WR, v -> v{[ 1 .. 8 ]} )^-1;
    fcode := function( U )
        local res, j, sol, e, u, nco;
        res := [];
        for j in [ 2, 3 ] do
            e := List( [ 1 .. 3 ], k -> z ); e[j] := o;
            sol := SolutionMat( List( U, u -> u{[ 9 .. 11 ]} ), e );
            u := sol * U;
            nco := u{[ 1 .. 8 ]} * WRinv;
            Append( res, List( nco{[ 6 .. 8 ]}, IntFFE ) );
        od;
        return Sum( [ 1 .. 6 ], k -> res[k] * 3^( k - 1 ) );
    end;
    Uof := function( c )
        local d, f2, f3;
        d := CoefficientsQadic( c, 3 ); while Length( d ) < 6 do Add( d, 0 ); od;
        f2 := d{[ 1 .. 3 ]} * o * R; f3 := d{[ 4 .. 6 ]} * o * R;
        return Concatenation( W, [ Concatenation( List( [ 1 .. 8 ], k -> z ), [ o, z, z ] ),
                                   f2 + Concatenation( List( [ 1 .. 8 ], k -> z ), [ z, o, z ] ),
                                   f3 + Concatenation( List( [ 1 .. 8 ], k -> z ), [ z, z, o ] ) ] );
    end;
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
    res := [];
    for c in reps do
        U := Uof( c ) * FS39_122_Bm;
        Ug := Subgroup( Qs, List( U, Melt ) );
        Add( res, [ c, CodePcGroup( Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) ) ) ] );
    od;
    return res;
end;
