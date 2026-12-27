# the stability kernel of FS38_StabilityKernel (reduce.g) computed another way, compared on every call
# of FS38_Cheap: (1) a pair is skipped when the current C already centralizes D'/D (commutators of the
# generators in D); (2) otherwise C meets CentralizerModulo( N, D, x ) for the generators x of D'
# (D is normal in N) instead of the quotient H/D, H = <C, D'>.
FS39_StabilityKernel2 := function( N, pairs, E... )
    local C, pr, D, D2, gC, x, fails;
    C := N;
    for pr in pairs do
        if Length( E ) > 0 and IsSubset( E[1], C ) then break; fi;
        D := pr[1]; D2 := pr[2];
        gC := GeneratorsOfGroup( C );
        fails := Filtered( GeneratorsOfGroup( D2 ), x -> ForAny( gC, c -> not Comm( x, c ) in D ) );
        if Length( fails ) = 0 then KS.skipped := KS.skipped + 1; continue; fi;
        KS.computed := KS.computed + 1;
        for x in fails do
            C := Intersection( C, CentralizerModulo( N, D, x ) );
        od;
        if Size( C ) = 1 then break; fi;
    od;
    return C;
end;
KS := rec( calls := 0, same := 0, different := 0, t_old := 0, t_new := 0, skipped := 0, computed := 0, npairs := 0 );
_SK0 := FS38_StabilityKernel;
FS38_StabilityKernel := function( N, pairs, E... )
    local t, c0, c1, args;
    args := Concatenation( [ N, pairs ], E );
    t := Runtime(); c0 := CallFuncList( _SK0, args ); KS.t_old := KS.t_old + Runtime() - t;
    t := Runtime(); c1 := CallFuncList( FS39_StabilityKernel2, args ); KS.t_new := KS.t_new + Runtime() - t;
    KS.calls := KS.calls + 1; KS.npairs := KS.npairs + Length( pairs );
    if c0 = c1 then KS.same := KS.same + 1; else KS.different := KS.different + 1; Print( "#K different kernels\n" ); fi;
    return c0;
end;
out := FS39_K2_OUT; PrintTo( out, "" );
for p in FS39_FINE3_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    KS := rec( calls := 0, same := 0, different := 0, t_old := 0, t_new := 0, skipped := 0, computed := 0, npairs := 0 );
    for i in rng do r := FS39_CheapPlain( desc[i] ); od;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " descendants ", rng[1], "-", rng[Length(rng)], ": ", KS, "\n" );
od;
QUIT;
