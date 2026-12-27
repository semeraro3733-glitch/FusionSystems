# Direct check of the transvection lemma of test I.2-4 (notes.md, "Refinement of I.2-4, second step") on actual
# groups, with the automorphism groups computed by GAP.  Read after validation/r4c3_425/param425.g and
# validation/r4c3_425/i24/caseB.g.
#
# For an I.2-4 subgroup E kept by version 3 of the filter (B2(c), Phi(E) <> Z, (Rad)) on which r0 acts on
# E/Phi(E) as a transvection: every involution phi in Out(E) centralizing tbar = c_{r0} with [E/Phi(E), phi] of
# order 9 containing [E/Phi(E), r0] (the central involution of L = O^{3'}(Out_F(E)) = SL_2(3) has this shape) is
# lifted to Aut(E); all extensions phihat to Ahat of 2-power order are computed; then
#   Case A: phihat normalizes Aut_S(Ahat) and extends to an automorphism of S        (must not happen),
#   Case B: phihat does not normalize Aut_S(Ahat) and D = <c_a, c_a^phihat> Inn(Ahat)/Inn(Ahat) has |D|_3 = 3,
#           D <> C3                                                                  (must not happen).

LoadPackage( "autpgrp" );
LT_VERB := true;
LT_T := 0;
LT_Info := function( arg )
    if LT_VERB then CallFuncList( Print, Concatenation( [ "#LT " ], arg, [ " (", Runtime() - LT_T, " ms)\n" ] ) ); fi;
end;

LT_Analyse := function( S, g, Ebasis, r0v, nfull )
    local el, E, PhiE, mp, mat, r0, cr0, AE, nice, AEp, Innp, hom, OutE, tbar, C, invs, res, ph, php, o, phi, M,
          Mr, im, x, psiE, e, w, Ahat, CA, z, hat, gensE, hats, ca, psi, nrm, s, u, ext, CS, z2, til, k, Z, shaped,
          al, n, AA, niceA, innA, caA, Dp, full, i;
    el := v -> Product( [ 1 .. 5 ], i -> g[ i + 1 ]^IntFFE( v[i] ) );
    E := Subgroup( S, Concatenation( List( Ebasis, el ), g{[ 7 .. 9 ]} ) );
    Ahat := Subgroup( S, g{[ 2 .. 9 ]} );
    Z := Subgroup( S, g{[ 7 .. 9 ]} );
    PhiE := FrattiniSubgroup( E );
    mp := ModuloPcgs( E, PhiE );
    mat := f -> List( mp, x -> ExponentsOfPcElement( mp, Image( f, x ) ) ) * One( GF( 3 ) );
    r0 := el( r0v );
    cr0 := ConjugatorAutomorphismNC( E, r0 );
    Mr := mat( cr0 ) - One( GF( 3 ) ) * IdentityMat( Length( mp ) );
    if RankMat( Mr ) <> 1 then return rec( error := "r0 not a transvection" ); fi;
    LT_T := Runtime();
    AE := AutomorphismGroup( E );
    nice := NiceMonomorphism( AE );
    AEp := Image( nice );
    Innp := Image( nice, InnerAutomorphismsAutomorphismGroup( AE ) );
    hom := NaturalHomomorphismByNormalSubgroup( AEp, Innp );
    OutE := Image( hom );
    tbar := Image( hom, ImagesRepresentative( nice, cr0 ) );
    C := Centralizer( OutE, tbar );
    invs := Concatenation( List( Filtered( ConjugacyClasses( C ), c -> Order( Representative( c ) ) = 2 ), AsList ) );
    LT_Info( "|Out(E)| = ", Size( OutE ), ", |C(tbar)| = ", Size( C ), ", involutions ", Length( invs ) );
    res := rec( outE := Size( OutE ), centr := Size( C ), invs := Length( invs ), shaped := 0, noext := 0, ext := 0,
                structViol := 0, full := 0, fullExt := 0, caseAnorm := 0, caseAext := 0, caseB := 0, caseBviol := 0,
                Dsizes := [] );
    gensE := GeneratorsOfGroup( E );
    ca := ConjugatorAutomorphismNC( Ahat, g[1] );
    CA := Centralizer( Ahat, E );
    CS := Centralizer( S, Ahat );
    shaped := [];
    for ph in invs do
        php := PreImagesRepresentative( hom, ph );
        o := Order( php );
        php := php^( o / 2 );
        phi := PreImagesRepresentative( nice, php );
        M := mat( phi );
        if not IsOne( M^2 ) then Error( "LT_Analyse: lift not an involution on E/Phi" ); fi;
        im := M - M^0;
        if RankMat( im ) <> 2 or RankMat( Concatenation( im, Mr ) ) <> 2 then continue; fi;
        Add( shaped, phi );
    od;
    res.shaped := Length( shaped );
    LT_Info( "shaped involutions ", Length( shaped ) );
    AA := AutomorphismGroup( Ahat );
    niceA := NiceMonomorphism( AA );
    innA := Image( niceA, InnerAutomorphismsAutomorphismGroup( AA ) );
    caA := ImagesRepresentative( niceA, ca );
    LT_Info( "|Aut(Ahat)| = ", Size( AA ) );
    full := ShallowCopy( [ 1 .. Length( shaped ) ] );
    if nfull < Length( full ) then full := Set( List( [ 1 .. nfull ], i -> Random( [ 1 .. Length( shaped ) ] ) ) ); fi;
    for i in [ 1 .. Length( shaped ) ] do
        phi := shaped[i];
        # extensions to Ahat = <E, r0>: phihat(r0) = w z with c_w = phi^-1 c_r0 phi on E and z in C_Ahat(E)
        psiE := phi^-1 * cr0 * phi;
        x := psiE * cr0^-1;
        if not IsInnerAutomorphism( x ) then Error( "LT_Analyse: phi does not centralize tbar" ); fi;
        e := ConjugatorOfConjugatorIsomorphism( x );
        w := r0 * e;
        if ForAny( gensE, y -> y^w <> Image( psiE, y ) ) then Error( "LT_Analyse: conjugator" ); fi;
        hats := [];
        for z in Elements( CA ) do
            hat := GroupHomomorphismByImages( Ahat, Ahat, Concatenation( gensE, [ r0 ] ),
                       Concatenation( List( gensE, y -> Image( phi, y ) ), [ w * z ] ) );
            if hat = fail or not IsBijective( hat ) then continue; fi;
            if Set( Factors( Order( hat ) ) ) <> [ 2 ] then continue; fi;
            Add( hats, hat );
        od;
        res.ext := res.ext + Length( hats );
        if hats = [] then res.noext := res.noext + 1; fi;
        for hat in hats do
            # structure: phihat normalizes Z and acts on A = Ahat/Z as a reflection with -1-vector outside R/Z
            al := List( [ 2 .. 6 ], j -> ExponentsOfPcElement( g, Image( hat, g[j] ) ){[ 2 .. 6 ]} ) * One( GF( 3 ) );
            n := First( al - al^0, v -> not IsZero( v ) );
            if Image( hat, Z ) <> Z or not IsOne( al^2 ) or RankMat( al - al^0 ) <> 1 or IsZero( n{[ 1, 2 ]} ) then
                res.structViol := res.structViol + 1;
            fi;
        od;
        if not i in full then continue; fi;
        res.full := res.full + 1;
        for hat in hats do
            res.fullExt := res.fullExt + 1;
            psi := hat^-1 * ca * hat;
            nrm := false;
            for k in [ 1, 2 ] do
                x := psi * ca^-k;
                if IsInnerAutomorphism( x ) then nrm := k; u := ConjugatorOfConjugatorIsomorphism( x ); fi;
            od;
            if nrm <> false then
                res.caseAnorm := res.caseAnorm + 1;
                s := g[1]^nrm * u;
                ext := false;
                for z2 in Elements( CS ) do
                    til := GroupHomomorphismByImages( S, S, Concatenation( GeneratorsOfGroup( Ahat ), [ g[1] ] ),
                               Concatenation( List( GeneratorsOfGroup( Ahat ), y -> Image( hat, y ) ), [ s * z2 ] ) );
                    if til <> fail and IsBijective( til ) then ext := true; break; fi;
                od;
                if ext then res.caseAext := res.caseAext + 1; fi;
            else
                res.caseB := res.caseB + 1;
                Dp := Group( Concatenation( [ caA, ImagesRepresentative( niceA, psi ) ], GeneratorsOfGroup( innA ) ) );
                k := Size( Dp ) / Size( innA );
                AddSet( res.Dsizes, k );
                if k mod 3 = 0 and k mod 9 <> 0 and k <> 3 then res.caseBviol := res.caseBviol + 1; fi;
            fi;
        od;
    od;
    LT_Info( "done" );
    return res;
end;

# the subgroups of version 3 of the filter (as in CB_Check) on which r0 acts as a transvection; analyse at most
# maxsub of them
LT_Check := function( P, maxsub, nfull )
    local d, one, out, ih, hv, hpv, Rb, Nh, T, r0, lam, mu, xh, xhp, Ebasis, E, PhiE, zph, rad, coeffs, e, dimTV;
    d := CB_Data( P );
    one := d.one;
    out := [];
    for ih in [ 1 .. 4 ] do
        hv := [ CB_LINES[ih][1], CB_LINES[ih][2], 0, 0, 0 ] * one;
        hpv := [ CB_COMP[ih][1], CB_COMP[ih][2], 0, 0, 0 ] * one;
        Rb := IdentityMat( 5, GF( 3 ) ){[ 3 .. 5 ]};
        Nh := List( Rb, r -> CB_Comm( d, r, hv ) );
        if RankMat( Nh ) <> 1 or ( IsZero( Nh[2] ) and IsZero( Nh[3] ) ) then continue; fi;
        T := List( NullspaceMat( Nh ), x -> x * Rb );
        r0 := First( List( [ 1 .. 26 ], r -> [ 0, 0, r mod 3, QuoInt( r, 3 ) mod 3, QuoInt( r, 9 ) ] * one ),
                     v -> not IsZero( CB_Comm( d, v, hv ) ) );
        for lam in [ 0 .. 2 ] do for mu in [ 0 .. 2 ] do
            if Length( out ) >= maxsub then return out; fi;
            xh := hv + lam * r0; xhp := hpv + mu * r0;
            if ForAll( Tuples( [ 0 .. 2 ], 2 ), c -> not IsZero( CB_Comm( d, xh + ( c * one ) * T, xhp ) ) ) then continue; fi;
            Ebasis := Concatenation( T, [ xh, xhp ] );
            E := SubgroupNC( d.S, Concatenation( List( Ebasis,
                      v -> Product( [ 1 .. 5 ], i -> d.g[ i + 1 ]^IntFFE( v[i] ) ) ), d.g{[ 7 .. 9 ]} ) );
            PhiE := FrattiniSubgroup( E );
            if Size( PhiE ) = 27 then continue; fi;
            zph := VectorSpace( GF( 3 ), List( GeneratorsOfGroup( PhiE ), d.zvec ), [ 0, 0, 0 ] * one );
            rad := false;
            for coeffs in Tuples( [ 0 .. 2 ], 4 ) do
                if IsZero( coeffs ) then continue; fi;
                e := ( coeffs * one ) * Ebasis;
                if not IsZero( CB_Kappa( d, e ) ) then continue; fi;
                if ForAny( Ebasis, x -> not IsZero( CB_Comm( d, e, x ) ) ) then continue; fi;
                if not CB_Comm( d, e, r0 ) in zph then rad := true; break; fi;
            od;
            if not rad then continue; fi;
            dimTV := Dimension( VectorSpace( GF( 3 ), Concatenation( Basis( zph ), [ CB_Comm( d, hv, r0 ), CB_Comm( d, hpv, r0 ) ] ),
                         [ 0, 0, 0 ] * one ) ) - Dimension( zph );
            if dimTV > 1 then Add( out, rec( ih := ih, lam := lam, mu := mu, tv := false ) ); continue; fi;
            Add( out, rec( ih := ih, lam := lam, mu := mu, tv := true, phiE := Size( PhiE ),
                           res := LT_Analyse( d.S, d.g, Ebasis, r0, nfull ) ) );
        od; od;
    od;
    return out;
end;

LT_Run := function( file, maxsub, nfull )
    local lines, l, w, dg, P, r, x, t;
    lines := Filtered( SplitString( StringFile( file ), "\n" ), l -> l <> "" );
    for l in lines do
        w := SplitString( l, " " );
        dg := List( w[2], ch -> IntChar( ch ) - 48 );
        P := List( [ 0 .. 12 ], i -> dg{[ 3 * i + 1 .. 3 * i + 3 ]} );
        t := Runtime();
        r := LT_Check( P, maxsub, nfull );
        for x in r do
            if x.tv then
                Print( "LT ", w[1], " h", x.ih, " lam ", x.lam, " mu ", x.mu, " |Phi(E)| ", x.phiE, ": ", x.res, "\n" );
            else
                Print( "LT ", w[1], " h", x.ih, " lam ", x.lam, " mu ", x.mu, ": not a transvection\n" );
            fi;
        od;
        Print( "LT ", w[1], " done (", Runtime() - t, " ms)\n" );
    od;
end;
