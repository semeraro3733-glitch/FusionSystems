# Checks the formulas of case A.2* (a2cases.py) in the groups themselves: Phi(E) = <z_h> Z, Z(E) = K_E, and the
# values of kappa(n_2), [n_2, y z_h'^p], [z_h', n_2], [y z_h'^p, h] for all p, v, x.  Prints the number of failures.
Read( "../param425.g" );
A2Check := function( cases )
    local bad, c, S, g, a, b, c3, y, z1, z2, Z, zv, el, hh, hpe, ap, zh, zhp, R, E, PhiE, ZE, KEsize, t, n2, ty, w, x, nca;
    bad := 0; nca := 0;
    for c in cases do
        nca := nca + 1;
        S := MakeS425( c.P ); g := Pcgs( S );
        a := g[1]; b := g[2]; c3 := g[3]; y := g[4]; z1 := g[5]; z2 := g[6];
        Z := Subgroup( S, g{[ 7 .. 9 ]} );
        zv := e -> List( ExponentsOfPcElement( g, e ){[ 7 .. 9 ]}, i -> i mod 3 );
        el := u -> b^u[1] * c3^u[2];
        hh := el( c.h ); hpe := el( c.hp ); ap := a * el( c.j * c.hp );
        zh := z1^c.h[1] * z2^c.h[2]; zhp := z1^c.hp[1] * z2^c.hp[2];
        R := Subgroup( S, Concatenation( [ y, z1, z2 ], g{[ 7 .. 9 ]} ) );
        E := ClosureGroup( R, [ ap, hh ] );
        PhiE := FrattiniSubgroup( E ); ZE := Centre( E );
        if Size( E ) <> 3^8 or PhiE <> ClosureGroup( Z, zh ) then bad := bad + 1; Print( "case ", nca, ": Phi(E)\n" ); fi;
        if Size( ZE ) <> 27 * 3^LogInt( Length( c.KE ) + 1, 3 ) or not IsSubgroup( R, ZE ) then
            bad := bad + 1; Print( "case ", nca, ": Z(E)\n" ); fi;
        for t in c.vals do
            n2 := ap * y^t[3] * hh^t[2]; ty := y * zhp^t[1];
            if zv( n2^3 ) <> t[4] or not n2^3 in Z then bad := bad + 1; Print( "case ", nca, " ", t{[1..3]}, ": cube\n" ); fi;
            if zv( Comm( n2, ty ) ) <> t[5] or not Comm( n2, ty ) in Z then bad := bad + 1; Print( "case ", nca, " ", t{[1..3]}, ": [n2, ty]\n" ); fi;
            if zv( Comm( zhp, n2 ) ) <> t[6] or not Comm( zhp, n2 ) in Z then bad := bad + 1; Print( "case ", nca, " ", t{[1..3]}, ": [zh', n2]\n" ); fi;
            if zv( Comm( ty, hh ) ) <> t[7] or not Comm( ty, hh ) in Z then bad := bad + 1; Print( "case ", nca, " ", t{[1..3]}, ": [ty, h]\n" ); fi;
        od;
    od;
    Print( nca, " cases, ", bad, " failures\n" );
end;
