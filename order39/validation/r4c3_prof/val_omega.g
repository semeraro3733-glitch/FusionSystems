# Validation of scripts/stage1a_omega.g (7 December 2026): Stage 1a lines with FS39_OMEGA_BY_CLASSES
# true and false for the same groups (descendants of parents of r4c3, r3c3 and r4c4, generated as
# in the units by FS39_ParentDescendants), and Omega( S, 3 ) = FS39_Omega1( S ) for each group.
# usage: gap ... scripts/unit1a.g scripts/stage1a_omega.g validation/r4c3_prof/val_omega.g \
#            -c 'FS39_ValOmega( true, "<out>" ); QUIT;'
FS39_ValParents := function()
    local rs, L, r, c, cand, k, sel;
    rs := RandomSource( IsMersenneTwister, 20261207 );
    L := [];
    # r4c3: the 11 parents of the profile (prof.g) and 20 random parents of order 3^8 with at most 3000 descendants
    for k in [ 306, 2121, 3623, 3757, 4448, 4891, 7256, 10663, 14530, 15151, 17087 ] do Add( L, [ 4, 3, k ] ); od;
    cand := Filtered( [ 1 .. Length( GRPS39_CLASS_MATRIX[4][3] ) ], k -> GRPS39_CLASS_MATRIX[4][3][k][1] = 6561 and GRPS39_CLASS_MATRIX[4][3][k][3] <= 3000 );
    for k in [ 1 .. 20 ] do Add( L, [ 4, 3, Random( rs, cand ) ] ); od;
    # r3c3 and r4c4: 5 random parents each with at most 3000 descendants (r3c3 without 729#122)
    for r in [ [ 3, 3 ], [ 4, 4 ] ] do
        cand := Filtered( [ 1 .. Length( GRPS39_CLASS_MATRIX[r[1]][r[2]] ) ], k -> GRPS39_CLASS_MATRIX[r[1]][r[2]][k][3] <= 3000
                    and GRPS39_CLASS_MATRIX[r[1]][r[2]][k]{[1,2]} <> [ 729, 122 ] );
        for k in [ 1 .. 5 ] do Add( L, [ r[1], r[2], Random( rs, cand ) ] ); od;
    od;
    return L;
end;
FS39_ValOmega := function( flag, out )
    local P, e, x, desc, n, i, S, t, res, om1, om2, bad;
    FS39_OMEGA_BY_CLASSES := flag;
    P := FS39_ValParents();
    bad := 0;
    for e in P do
        x := GRPS39_CLASS_MATRIX[ e[1] ][ e[2] ][ e[3] ];
        desc := FS39_ParentDescendants( x );
        n := Minimum( 15, Length( desc ) );
        for i in [ 1 .. n ] do
            S := PcGroupCode( FS39_DescCode( desc[i] ), FS39_ORDER );
            t := Runtime();
            res := FS38_Cheap( S );
            t := Runtime() - t;
            AppendTo( out, "r", e[1], "c", e[2], " p", e[3], " ", FS38_Line( i, res ), ";", t, "\n" );
            if flag then
                # the two Omegas on a fresh copy of the group (the classes are computed by FS39_Omega1)
                S := PcGroupCode( FS39_DescCode( desc[i] ), FS39_ORDER );
                om1 := FS39_Omega1( S ); om2 := Omega( S, 3 );
                if om1 <> om2 then bad := bad + 1; AppendTo( out, "# OMEGA DIFFERENT r", e[1], "c", e[2], " p", e[3], " ", i, "\n" ); fi;
            fi;
        od;
    od;
    AppendTo( out, "# done, ", bad, " groups with different Omegas\n" );
end;
