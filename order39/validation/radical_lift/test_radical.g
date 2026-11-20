# Is the lifting step of FS_RadicalCandidates complete?  It takes TK := SylowSubgroup( Kc, p ) for a complement
# Kc of R = O_p(G) and keeps Kc only if TK is R-conjugate to a lift of Tbar; but TK may map to a Sylow subgroup
# of Abar other than Tbar.  Compare with the version taking TK := Kc meet PreImage( nat, Tbar ).
FS_RadicalCandidatesFixed := function( G, p, T, opts )
    local R, nat, Gbar, Tbar, Abars, A, CA, tr, aj, reps, res, Abar, OK, comps, Kc, TK, j, y, K;
    R := PCore( G, p );
    if Size( R ) = 1 then return fail; fi;
    nat := NaturalHomomorphismByNormalSubgroup( G, R );
    Gbar := Image( nat );
    Tbar := Image( nat, T );
    if Size( Tbar ) < Size( T ) then return []; fi;
    Abars := FS_CandidatesInGroup( Gbar, p, Tbar, false, opts );
    if Length( Abars ) = 0 then return []; fi;
    A := PreImage( nat, Normalizer( Gbar, Tbar ) );
    CA := Normalizer( A, T );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    aj := List( tr, a -> a );
    reps := List( aj, a -> T^a );
    res := [];
    for Abar in Abars do
        OK := PreImage( nat, Abar );
        comps := ComplementClassesRepresentatives( OK, R );
        for Kc in comps do
            TK := Intersection( Kc, PreImage( nat, Tbar ) );     # the Sylow subgroup of Kc over Tbar
            if Size( TK ) <> Size( T ) then Error( "TK" ); fi;
            for j in [ 1 .. Length( reps ) ] do
                y := RepresentativeAction( R, TK, reps[j] );
                if y = fail then continue; fi;
                K := ( Kc^y )^( aj[j]^-1 );
                if not IsSubset( K, T ) then Error( "T not in the lifted candidate" ); fi;
                if not ForAny( res, X -> Size( X ) = Size( K ) and X = K ) then Add( res, K ); fi;
            od;
        od;
    od;
    return res;
end;
FS39RadUpToConj := function( G, T, L )
    local W, out, H;
    W := Normalizer( G, T ); out := [];
    for H in L do if not ForAny( out, K -> Size( K ) = Size( H ) and RepresentativeAction( W, K, H ) <> fail ) then Add( out, H ); fi; od;
    return out;
end;
FS39RadLiftTest := function( name, G, p, T )
    local r1, r2, c1, c2;
    r1 := FS_RadicalCandidates( G, p, T, rec() );
    r2 := FS_RadicalCandidatesFixed( G, p, T, rec() );
    c1 := FS39RadUpToConj( G, T, r1 ); c2 := FS39RadUpToConj( G, T, r2 );
    Print( "#R ", name, ": |G| = ", Size( G ), ", |O_p| = ", Size( PCore( G, p ) ), ", |T| = ", Size( T ), ": installed ", Length( r1 ), " (", Length( c1 ), " up to N(T)), fixed ",
           Length( r2 ), " (", Length( c2 ), " up to N(T))\n" );
end;
FS39RadLiftTests := function()
    local perm, Xg, Yg, gens, Gm, Gp, Tg, k, iso;
    for Xg in [ SL( 2, 9 ), GL( 2, 9 ) ] do
        gens := List( GeneratorsOfGroup( Xg ), x -> BlownUpMat( Basis( GF(9) ), x ) );   # 4 x 4 over GF(3)
        Yg := Group( gens );
        Gm := SemidirectProduct( Yg, GF(3)^4 );
        iso := IsomorphismPermGroup( Gm );
        Gp := Image( iso );
        for k in [ 1 .. 5 ] do
            # a Sylow 3-subgroup of a complement: the image of a Sylow subgroup of Yg
            Tg := Image( iso, Image( Embedding( Gm, 1 ), SylowSubgroup( Yg, 3 ) ) );
            FS39RadLiftTest( Concatenation( "3^4 : ", String( Size( Yg ) ), " run ", String( k ) ), Gp, 3, Tg );
        od;
    od;
end;
FS39RadLiftTests();
QUIT;
