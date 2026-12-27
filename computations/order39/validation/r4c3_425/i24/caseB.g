# Brute-force check of the Case B computation behind version 4 of test I.2-4 (notes.md, "Refinement of I.2-4,
# second step").  Read after validation/r4c3_425/param425.g.
#
# For an I.2-4 subgroup E = <T, x_h, x_h'> Z, x_h = h + lam r0, x_h' = h' + mu r0 (B2(c): rank N_h = 1,
# sigma(., h) <> 0, some x_h + t central in E) with Phi(E) <> Z that passes the (Rad) condition of the filter and
# on which r0 acts as a transvection modulo Phi(E) (case T1: N_h(r0) not in Phi(E), N_h'(r0) = c N_h(r0) modulo
# Phi(E)), the possible involutions phi of Ahat are enumerated in three families, by their action alpha on
# A = Ahat/Z (basis b, c, y, z1, z2) and beta on Z:
#   strict: alpha a reflection v -> v + f(v) n with n in Omega_1(Z(E))Z/Z outside R/Z, f(T) = 0, f(n) = 1, and
#           beta a reflection of Z fixing Phi(E) elementwise and moving N_h(r0) (the shape forced in notes.md);
#   narrow: alpha as in strict, beta any element with beta^2 = 1;
#   broad:  alpha any reflection with -1-vector n in E/Z, beta any element with beta^2 = 1;
# in each case (alpha, beta) must preserve the commutator and cube maps of Ahat (then phi exists).
# D = < abar, alpha abar alpha > <= GL(A) (abar: the action of a on A).  Case B needs |D|_3 = 3 and D <> <abar>
# ("bad").  The claim: bad (strict) implies sigma(h, h) <> 0 and sigma(h, h' - c h) = 0 (conditions B1, B2).

CB_LINES := [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ], [ 1, 2 ] ];
CB_COMP := [ [ 0, 1 ], [ 1, 0 ], [ 0, 1 ], [ 0, 1 ] ];
CB_BETAS := Filtered( List( Elements( GL( 3, 3 ) ), x -> List( x, ShallowCopy ) ), x -> IsOne( x^2 ) );

CB_Data := function( P )
    local S, g, one, zvec, C, K, M, X, rk, ind, Xinv, i, j, k, sub;
    S := MakeS425( P );
    g := Pcgs( S );
    one := One( GF( 3 ) );
    zvec := function( x )
        local ex;
        ex := ExponentsOfPcElement( g, x );
        if not IsZero( ex{[ 1 .. 6 ]} ) then Error( "CB_Data: not in Z" ); fi;
        return ex{[ 7 .. 9 ]} * one;
    end;
    C := List( [ 1 .. 5 ], i -> List( [ 1 .. 5 ], j -> zvec( Comm( g[ i + 1 ], g[ j + 1 ] ) ) ) );
    K := List( [ 1 .. 5 ], i -> zvec( g[ i + 1 ]^3 ) );
    M := List( [ 1 .. 3 ], k -> List( [ 1 .. 5 ], i -> List( [ 1 .. 5 ], j -> C[i][j][k] ) ) );
    X := Concatenation( Concatenation( List( [ 1 .. 5 ], i -> List( [ i + 1 .. 5 ], j -> C[i][j] ) ) ), K );
    rk := RankMat( X );
    ind := fail; Xinv := fail;
    if rk = 3 then
        ind := First( Combinations( [ 1 .. 15 ], 3 ), c -> RankMat( X{c} ) = 3 );
        Xinv := X{ind}^-1;
    fi;
    return rec( S := S, g := g, one := one, zvec := zvec, C := C, K := K, M := M, X := X, rk := rk, ind := ind,
                Xinv := Xinv );
end;

CB_Comm := function( d, v, w )
    return List( d.M, m -> ( v * m ) * w );
end;
CB_Kappa := function( d, v )
    return v * d.K;
end;

# the elements beta (beta^2 = 1) with (alpha, beta) compatible
CB_Betas := function( d, al )
    local alt, Ms, Y, i, j, be;
    alt := TransposedMat( al );
    Ms := List( d.M, m -> al * m * alt );
    Y := [];
    for i in [ 1 .. 5 ] do for j in [ i + 1 .. 5 ] do Add( Y, List( Ms, m -> m[i][j] ) ); od; od;
    Append( Y, al * d.K );
    if d.rk = 3 then
        be := d.Xinv * Y{ d.ind };
        if d.X * be = Y and IsOne( be^2 ) then return [ be ]; fi;
        return [];
    fi;
    return Filtered( CB_BETAS, b -> d.X * b = Y );
end;

CB_Check := function( P )
    local d, one, Abar, out, ih, hv, hpv, Rb, Nh, T, r0, zh, lam, mu, xh, xhp, Ebasis, E, PhiE, zph, rad, coeffs, e,
          nhr0, nhpr0, cc, typ, B1, B2, ZE, ns, nb, nv, x, fs, f, al, bes, be, k, D, res, Z, fam, strictbeta, ok,
          isnarrow, tt;
    d := CB_Data( P );
    one := d.one;
    Z := SubgroupNC( d.S, d.g{[ 7 .. 9 ]} );
    Abar := IdentityMat( 5, GF( 3 ) );
    Abar[1][4] := one; Abar[2][5] := one;            # b -> b z1, c -> c z2
    out := [];
    for ih in [ 1 .. 4 ] do
        hv := [ CB_LINES[ih][1], CB_LINES[ih][2], 0, 0, 0 ] * one;
        hpv := [ CB_COMP[ih][1], CB_COMP[ih][2], 0, 0, 0 ] * one;
        Rb := IdentityMat( 5, GF( 3 ) ){[ 3 .. 5 ]};    # y, z1, z2
        Nh := List( Rb, r -> CB_Comm( d, r, hv ) );
        if RankMat( Nh ) <> 1 or ( IsZero( Nh[2] ) and IsZero( Nh[3] ) ) then continue; fi;
        T := List( NullspaceMat( Nh ), x -> x * Rb );    # ker N_h in R/Z, as vectors of A
        r0 := First( List( [ 1 .. 26 ], r -> [ 0, 0, r mod 3, QuoInt( r, 3 ) mod 3, QuoInt( r, 9 ) ] * one ),
                     v -> not IsZero( CB_Comm( d, v, hv ) ) );
        zh := [ 0, 0, 0, hv[1], hv[2] ];                 # z_h = [h, a] modulo Z
        for lam in [ 0 .. 2 ] do for mu in [ 0 .. 2 ] do
            xh := hv + lam * r0; xhp := hpv + mu * r0;
            # B2(c): some x_h + t (t in T) central in E
            if ForAll( Tuples( [ 0 .. 2 ], 2 ), c -> not IsZero( CB_Comm( d, xh + ( c * one ) * T, xhp ) ) ) then
                continue;
            fi;
            Ebasis := Concatenation( T, [ xh, xhp ] );
            E := SubgroupNC( d.S, Concatenation( List( Ebasis,
                      v -> Product( [ 1 .. 5 ], i -> d.g[ i + 1 ]^IntFFE( v[i] ) ) ), d.g{[ 7 .. 9 ]} ) );
            if Size( E ) <> 3^7 then Error( "CB_Check: |E|" ); fi;
            PhiE := FrattiniSubgroup( E );
            if not IsSubset( Z, PhiE ) then Error( "CB_Check: Phi(E) not in Z" ); fi;
            if Size( PhiE ) = 27 then continue; fi;
            zph := VectorSpace( GF( 3 ), List( GeneratorsOfGroup( PhiE ), d.zvec ), [ 0, 0, 0 ] * one );
            # (Rad): some e in Omega_1(Z(E)) with [e, r0] not in Phi(E)
            rad := false;
            for coeffs in Tuples( [ 0 .. 2 ], 4 ) do
                if IsZero( coeffs ) then continue; fi;
                e := ( coeffs * one ) * Ebasis;
                if not IsZero( CB_Kappa( d, e ) ) then continue; fi;
                if ForAny( Ebasis, x -> not IsZero( CB_Comm( d, e, x ) ) ) then continue; fi;
                if not CB_Comm( d, e, r0 ) in zph then rad := true; break; fi;
            od;
            if not rad then continue; fi;
            nhr0 := CB_Comm( d, hv, r0 ); nhpr0 := CB_Comm( d, hpv, r0 );
            cc := fail;
            if nhr0 in zph then typ := "T2";
            else
                cc := First( [ 0 .. 2 ], c -> nhpr0 - c * nhr0 in zph );
                if cc = fail then typ := "T3"; else typ := "T1"; fi;
            fi;
            res := rec( ih := ih, lam := lam, mu := mu, phiE := Size( PhiE ), typ := typ, rk := d.rk );
            Add( out, res );
            if typ <> "T1" then continue; fi;
            B1 := not IsZero( CB_Comm( d, zh * one, hv ) );
            B2 := IsZero( CB_Comm( d, zh * one, hpv - cc * hv ) );
            res.B1 := B1; res.B2 := B2;
            # -1-vectors: narrow from Omega_1(Z(E)) outside R, broad from E/Z
            ZE := Centre( E );
            ns := [];
            for e in Elements( ZE ) do
                if not IsOne( e^3 ) then continue; fi;
                nv := ExponentsOfPcElement( d.g, e ){[ 2 .. 6 ]} * one;
                if IsZero( nv{[ 1, 2 ]} ) then continue; fi;
                if ForAll( ns, x -> x <> nv and x <> -nv ) then Add( ns, nv ); fi;
            od;
            nb := [];
            for coeffs in Tuples( [ 0 .. 2 ], 4 ) do
                if IsZero( coeffs ) then continue; fi;
                nv := ( coeffs * one ) * Ebasis;
                if ForAll( nb, x -> x <> nv and x <> -nv ) then Add( nb, nv ); fi;
            od;
            res.nNarrow := Length( ns );
            for fam in [ "strict", "narrow", "broad" ] do res.( Concatenation( "bad_", fam ) ) := false; od;
            res.sizes := [];
            res.compat := [ 0, 0, 0 ];      # compatible alpha: broad, narrow, narrow with a strict beta
            for nv in nb do
                isnarrow := nv in ns or -nv in ns;
                fs := Filtered( List( Tuples( [ 0 .. 2 ], 5 ), x -> x * one ), x -> x * nv = one );
                for f in fs do
                    al := IdentityMat( 5, GF( 3 ) ) + List( f, x -> x * nv );
                    bes := CB_Betas( d, al );
                    if bes = [] then continue; fi;
                    res.compat[1] := res.compat[1] + 1;
                    if isnarrow and ForAll( T, t -> IsZero( t * f ) ) then
                        res.compat[2] := res.compat[2] + 1;
                        if ForAny( bes, be -> RankMat( be - be^0 ) = 1 and ForAll( Basis( zph ), z -> z * be = z )
                                   and nhr0 * be <> nhr0 ) then
                            res.compat[3] := res.compat[3] + 1;
                        fi;
                    fi;
                    D := Group( Abar, al * Abar * al );
                    k := Size( D );
                    AddSet( res.sizes, k );
                    ok := k mod 3 = 0 and k mod 9 <> 0 and k <> 3;
                    if not ok then continue; fi;
                    res.bad_broad := true;
                    if isnarrow and ForAll( T, t -> IsZero( t * f ) ) then
                        res.bad_narrow := true;
                        # strict beta: a reflection fixing Phi(E) elementwise and moving N_h(r0)
                        strictbeta := ForAny( bes, be -> RankMat( be - be^0 ) = 1
                                          and ForAll( Basis( zph ), z -> z * be = z ) and nhr0 * be <> nhr0 );
                        if strictbeta then res.bad_strict := true; fi;
                    fi;
                od;
            od;
        od; od;
    od;
    return out;
end;

# run over a file of lines "idx digits ..." (digits: the 39 entries of P); print one summary line
CB_Run := function( file )
    local lines, l, w, dg, P, r, x, cnt, fails, key, t;
    lines := Filtered( SplitString( StringFile( file ), "\n" ), l -> l <> "" );
    cnt := rec( groups := 0, subgroups := 0, T1 := 0, T2 := 0, T3 := 0, phi9 := 0, phi3 := 0, B12 := 0,
                notB12 := 0, strict := 0, narrow := 0, broad := 0, strictB12 := 0, rk2 := 0 );
    fails := rec( strict := [], narrow := [], broad := [] );
    t := Runtime();
    for l in lines do
        w := SplitString( l, " " );
        dg := List( w[2], ch -> IntChar( ch ) - 48 );
        P := List( [ 0 .. 12 ], i -> dg{[ 3 * i + 1 .. 3 * i + 3 ]} );
        r := CB_Check( P );
        cnt.groups := cnt.groups + 1;
        for x in r do
            cnt.subgroups := cnt.subgroups + 1;
            cnt.( x.typ ) := cnt.( x.typ ) + 1;
            if x.rk < 3 then cnt.rk2 := cnt.rk2 + 1; fi;
            if x.typ <> "T1" then continue; fi;
            if x.phiE = 9 then cnt.phi9 := cnt.phi9 + 1; else cnt.phi3 := cnt.phi3 + 1; fi;
            if x.B1 and x.B2 then
                cnt.B12 := cnt.B12 + 1;
                if x.bad_strict then cnt.strictB12 := cnt.strictB12 + 1; fi;
            else
                cnt.notB12 := cnt.notB12 + 1;
                for key in [ "strict", "narrow", "broad" ] do
                    if x.( Concatenation( "bad_", key ) ) then
                        cnt.( key ) := cnt.( key ) + 1;
                        Add( fails.( key ), [ w[1], x.ih, x.lam, x.mu, x.sizes ] );
                    fi;
                od;
            fi;
        od;
    od;
    Print( "CaseB ", file, ": ", cnt, " (", Runtime() - t, " ms)\n" );
    Print( "  strict failures: ", fails.strict, "\n  narrow failures: ", fails.narrow{[ 1 .. Minimum( 10, Length( fails.narrow ) ) ]},
           "\n  broad failures: ", fails.broad{[ 1 .. Minimum( 10, Length( fails.broad ) ) ]}, "\n" );
    return fails;
end;
