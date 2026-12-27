# FS39_FlagProductClosures of scripts/flag_closures.g before the correction of 30 November 2026 (renamed), for the
# comparison in compare.g
FS39_FlagProductClosuresOld := function( Gm, x, dims, starts, n )
    local F, idx, nontriv, i1, i2, irest, gens, G1, G2, Gr, sr, x1, x2, closuresIn, L1, L2, C1, C2, res, emb,
          K1, K2, N1s, N2s, N1, N2, nat1, nat2, Q1, Q2, th0, tb1, tb2, s, Aut1, al, St, induced, A1, A2, dcs, d,
          th, kg, g, img, lift, K, st;
    F := GF( 3 );
    idx := k -> [ starts[k] .. starts[k] + dims[k] - 1 ];
    nontriv := Filtered( [ 1 .. Length( dims ) ], k -> not IsOne( x{ idx( k ) }{ idx( k ) } ) );
    if Length( nontriv ) <> 2 then return fail; fi;
    i1 := idx( nontriv[1] ); i2 := idx( nontriv[2] );
    irest := Difference( [ 1 .. n ], Union( i1, i2 ) );
    gens := GeneratorsOfGroup( Gm );
    G1 := Group( List( gens, m -> m{ i1 }{ i1 } ), IdentityMat( Length( i1 ), F ) );
    G2 := Group( List( gens, m -> m{ i2 }{ i2 } ), IdentityMat( Length( i2 ), F ) );
    if Length( irest ) > 0 then
        Gr := Group( List( gens, m -> m{ irest }{ irest } ), IdentityMat( Length( irest ), F ) ); sr := Size( Gr );
    else
        sr := 1;
    fi;
    if Size( G1 ) * Size( G2 ) * sr <> Size( Gm ) then return fail; fi;
    x1 := x{ i1 }{ i1 }; x2 := x{ i2 }{ i2 };
    closuresIn := function( G, y )
        local status, L;
        status := rec( ok := true );
        L := FS_ClosuresDescent( FS_SubnormalClosure( G, Group( y ) ), y, G, status );
        if not status.ok then return fail; fi;
        return FS_DedupConjugates( L, Centralizer( G, y ) );
    end;
    L1 := closuresIn( G1, x1 ); if L1 = fail then return fail; fi;
    L2 := closuresIn( G2, x2 ); if L2 = fail then return fail; fi;
    C1 := Centralizer( G1, x1 ); C2 := Centralizer( G2, x2 );
    emb := function( a, b )
        local r;
        r := MutableCopyMat( IdentityMat( n, F ) );
        r{ i1 }{ i1 } := a; r{ i2 }{ i2 } := b;
        return ImmutableMatrix( F, r );
    end;
    # the automorphisms of Q = K/N induced by the generators of NC (normalising K and N)
    induced := function( Q, nat, gensK, NC )
        return List( GeneratorsOfGroup( NC ), c -> GroupHomomorphismByImagesNC( Q, Q, List( gensK, g -> ImageElm( nat, g ) ), List( gensK, g -> ImageElm( nat, g^c ) ) ) );
    end;
    res := [];
    for K1 in L1 do
        N1s := Filtered( NormalSubgroups( K1 ), N -> Size( N ) mod 3 <> 0 );
        for K2 in L2 do
            N2s := Filtered( NormalSubgroups( K2 ), N -> Size( N ) mod 3 <> 0 );
            for N1 in N1s do
                for N2 in N2s do
                    if Size( K1 ) / Size( N1 ) <> Size( K2 ) / Size( N2 ) then continue; fi;
                    nat1 := NaturalHomomorphismByNormalSubgroup( K1, N1 ); Q1 := Image( nat1 );
                    nat2 := NaturalHomomorphismByNormalSubgroup( K2, N2 ); Q2 := Image( nat2 );
                    th0 := IsomorphismGroups( Q1, Q2 );
                    if th0 = fail then continue; fi;
                    tb1 := ImageElm( nat1, x1 ); tb2 := ImageElm( nat2, x2 );
                    s := PreImagesRepresentative( th0, tb2 );
                    Aut1 := AutomorphismGroup( Q1 );
                    al := RepresentativeAction( Aut1, tb1, s );
                    if al = fail then continue; fi;
                    th0 := al * th0;
                    St := Stabilizer( Aut1, tb1 );
                    A1 := Subgroup( Aut1, induced( Q1, nat1, GeneratorsOfGroup( K1 ), Normalizer( Normalizer( C1, K1 ), N1 ) ) );
                    A2 := induced( Q2, nat2, GeneratorsOfGroup( K2 ), Normalizer( Normalizer( C2, K2 ), N2 ) );
                    A2 := Subgroup( Aut1, List( A2, b -> th0 * b * InverseGeneralMapping( th0 ) ) );
                    dcs := DoubleCosetRepsAndSizes( St, A2, A1 );
                    for d in dcs do
                        th := d[1] * th0;
                        kg := [];
                        for g in GeneratorsOfGroup( N1 ) do Add( kg, emb( g, IdentityMat( Length( i2 ), F ) ) ); od;
                        for g in GeneratorsOfGroup( N2 ) do Add( kg, emb( IdentityMat( Length( i1 ), F ), g ) ); od;
                        for g in GeneratorsOfGroup( K1 ) do
                            img := ImageElm( th, ImageElm( nat1, g ) );
                            lift := PreImagesRepresentative( nat2, img );
                            Add( kg, emb( g, lift ) );
                        od;
                        K := Group( kg, IdentityMat( n, F ) );
                        if not x in K then Error( "FS39_FlagProductClosures: x is not in a fibre product" ); fi;
                        if Size( NormalClosure( K, Group( x ) ) ) = Size( K ) then Add( res, K ); fi;
                    od;
                od;
            od;
        od;
    od;
    return res;
end;
