# Stage 1a for one unit of the reduced descendants of 3^6#122 (r3c3_122/notes.md; 1 December 2026).  A unit is one
# representative W of r3c3_122/worbits.txt: the groups S = Qs/U with U meet N = W, x1^3 in U, U = W + <c1, c2 + f2,
# c3 + f3>, one for each orbit of the stabilizer of W (in the stabilizer of <x1> in GL_3(3)) on the 729 pairs
# (f2, f3); the representative of an orbit is its smallest number (canonical, independent of the generators).
# Run with:  gap scripts/unit1a.g r3c3_122/unit122.g -c 'FS39_Run122Unit( i, outfile, codesfile ); QUIT;'
# outfile lines:  i;c;<Stage 1a line as in the units of the families>;ms   (c = 0..728 the number of (f2, f3));
# codesfile lines (Stage 1a survivors):  i;c;code   (PcGroupCode( code, 3^9 ) is the group).
Read( "r3c3_122/setup.g" );
Read( "r3c3_122/t122.g" );
Read( "r3c3_122/direct122.g" );
FS39_122_Bm := Concatenation( Nbasis, cubes ); FS39_122_Binv := FS39_122_Bm^-1;
FS39_122_Hcg := Group( List( Hmats, Xm -> FS39_122_Bm * Xm * FS39_122_Binv ) );
FS39_Run122Unit := function( i, outfile, codesfile )
    local z, o, line, w, W, HW, Nfull, R, WR, WRinv, fcode, Uof, parent, find, g, c, c2, r1, r2, reps, done, U, Ug,
          code, S, t, res, l, old, movers, t122b;
    z := Zero( F3 ); o := One( F3 );
    line := SplitString( StringFile( "r3c3_122/worbits.txt" ), "\n" )[i];
    w := SplitString( line, ";" );
    if Int( w[1] ) <> i then Error( "worbits.txt line ", i ); fi;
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
    done := [];
    if IsReadableFile( outfile ) then
        for l in SplitString( StringFile( outfile ), "\n" ) do
            w := SplitString( l, ";" );
            if Length( w ) > 2 then AddSet( done, Int( w[2] ) ); fi;
        od;
    fi;
    old := BreakOnError; BreakOnError := false;
    for c in reps do
        if c in done then continue; fi;
        U := Uof( c ) * FS39_122_Bm;
        Ug := Subgroup( Qs, List( U, Melt ) );
        code := CodePcGroup( Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) ) );
        S := PcGroupCode( code, 3^9 );
        t := Runtime();
        if RankPGroup( S ) <> 3 or PClassPGroup( S ) <> 3 then
            l := "error;rank or p-class";
        else
            # Stage 1a from the subgroups between Phi(S) and S (r3c3_122/direct122.g, from 1 December 2026, 20:05 UTC)
            res := CALL_WITH_CATCH( FS39_Cheap122, [ S ] );
            if res[1] then
                l := FS38_Line( c, res[2] );
                l := l{[ Position( l, ';' ) + 1 .. Length( l ) ]};
                if res[2].status = "survive" then
                    # rule T122 (r3c3_122/t122.g): only candidates of kind A1' or A2 can move Phi(S)
                    movers := CALL_WITH_CATCH( FS39_T122Movers, [ S, res[2].cands ] );
                    if movers[1] then movers := movers[2]; else movers := [ [ "T122 error (kept)", 0 ] ]; fi;
                    t122b := CALL_WITH_CATCH( FS39_T122b, [ S, res[2].cands ] );
                    if t122b[1] then t122b := t122b[2]; else t122b := fail; fi;
                    if t122b <> fail then
                        l := Concatenation( "reject;", t122b );
                    elif Length( movers ) = 0 then
                        l := "reject;no Stage 1a candidate can move Phi(S) (T122)";
                    else
                        FS39_AppendLine( codesfile, Concatenation( String( i ), ";", String( c ), ";", String( code ), ";",
                                                                   ReplacedString( String( movers ), " ", "" ) ) );
                    fi;
                fi;
            else
                l := Concatenation( "error;", ReplacedString( String( res[2] ), "\n", " " ) );
            fi;
        fi;
        FS39_AppendLine( outfile, Concatenation( String( i ), ";", String( c ), ";", l, ";", String( Runtime() - t ) ) );
    od;
    BreakOnError := old;
    return Length( reps );
end;
