# The stability kernel of FS38_Cheap with the natural homomorphisms taken on N (reused for pairs
# with the same lower term D, by the pool of N) instead of on <C, D'>: same subgroup, time?
FS39_StabilityKernelN := function( N, pairs, E... )
    local C, pr, q, Q;
    C := N;
    for pr in pairs do
        if Length( E ) > 0 and IsSubset( E[1], C ) then break; fi;
        q := NaturalHomomorphismByNormalSubgroup( N, pr[1] );
        C := Intersection( C, PreImage( q, Centralizer( Image( q, C ), Image( q, pr[2] ) ) ) );
        if Size( C ) = 1 then break; fi;
    od;
    return C;
end;
FS39_KernelRun := function( S, acc )
    local seenkeys, pcgsS, Ec, N, idx, type, Phi, key, g, charsE, pairs, C1, C2, t, N1, N2, E1, E2, q;
    if Index( S, Centre( S ) ) <= 9 then return; fi;
    seenkeys := []; pcgsS := Pcgs( S );
    for Ec in FS38_Candidates( S ) do
        if Size( Ec ) <= 3 or IsCyclic( Ec ) or IsElementaryAbelian( Ec ) then continue; fi;
        N := Normalizer( S, Ec ); if N = Ec then continue; fi;
        idx := Index( N, Ec );
        if idx = 3 then type := "C3"; else type := FS38_SylowType( Image( NaturalHomomorphismByNormalSubgroup( N, Ec ) ) ); fi;
        if type = fail then continue; fi;
        Phi := FrattiniSubgroup( Ec );
        if Index( Ec, Phi ) < idx^2 then continue; fi;
        if not FS38_FaithfulOnFrattiniQuotient( N, Ec, Phi ) then continue; fi;
        key := FS38_SubgroupKey( pcgsS, Ec );
        if key in seenkeys then continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( Ec, g ) ) ); od;
        if Size( Ec ) <= 729 then continue; fi;   # most of these are decided by the cache of |Aut(E)|
        charsE := FS38_CharList( Ec );
        pairs := FS38_CoveringPairs( Ec, charsE );
        if FS38_ExtraOrderTest( Ec, pairs, type ) then continue; fi;
        acc.n := acc.n + 1;
        # fresh copies of N and E (no stored homomorphisms), the subgroups of the pairs as they are
        N1 := Group( GeneratorsOfGroup( N ) ); E1 := Group( GeneratorsOfGroup( Ec ) );
        t := Runtime(); C1 := FS38_StabilityKernel( N1, pairs, E1 ); acc.t_old := acc.t_old + Runtime() - t;
        N2 := Group( GeneratorsOfGroup( N ) ); E2 := Group( GeneratorsOfGroup( Ec ) );
        t := Runtime(); C2 := FS39_StabilityKernelN( N2, pairs, E2 ); acc.t_new := acc.t_new + Runtime() - t;
        if IsSubset( Ec, C1 ) <> IsSubset( Ec, C2 ) then acc.differ := acc.differ + 1; fi;
        if not IsSubset( Ec, C1 ) then acc.rej := acc.rej + 1; fi;
        acc.npairs := acc.npairs + Length( pairs );
    od;
end;
out := FS39_PROF_OUT; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    acc := rec( n := 0, rej := 0, differ := 0, npairs := 0, t_old := 0, t_new := 0 );
    for i in rng do FS39_KernelRun( desc[i], acc ); od;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " descendants ", rng[1], "-", rng[Length(rng)], ": ", acc, "\n" );
od;
QUIT;
