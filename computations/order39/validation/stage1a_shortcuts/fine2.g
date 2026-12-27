# (1) does the centric test ever reject a non-elementary-abelian candidate that passes the faithful test?
# (2) the divisor test through the factors of characteristic series, before the stability kernel:
#     how many candidates it rejects, its time, and consistency with the exact order test.
FS39_MultOrd3 := function( r ) local k, x; k := 1; x := 3 mod r; while x <> 1 do x := ( x * 3 ) mod r; k := k + 1; od; return k; end;
# is there a chain 1 = L[1] < ... < L[n] = E through the covering pairs of the poset whose
# factors all have Frattini rank < d0?  (then no element of prime order r with ord_r(3) = d0 in Aut(E))
FS39_SmallChain := function( E, chars, d0 )
    local L, n, i, j, k, between, ok, reach, rk, D, D2;
    L := Concatenation( [ TrivialSubgroup( E ) ], chars, [ E ] );
    L := DuplicateFreeList( L );
    SortBy( L, Size );
    n := Length( L );
    reach := List( [ 1 .. n ], i -> false ); reach[1] := true;
    for j in [ 2 .. n ] do
        for i in [ 1 .. j - 1 ] do
            if not reach[i] then continue; fi;
            if Size( L[j] ) = Size( L[i] ) or not IsSubset( L[j], L[i] ) then continue; fi;
            # covering pair?
            between := false;
            for k in [ i + 1 .. j - 1 ] do
                if Size( L[k] ) > Size( L[i] ) and Size( L[k] ) < Size( L[j] ) and IsSubset( L[k], L[i] ) and IsSubset( L[j], L[k] ) then between := true; break; fi;
            od;
            if between then continue; fi;
            # Frattini rank of L[j]/L[i]: log_3 |L[j] : Phi(L[j]) L[i]| (bounded by log_3 of the order)
            if Size( L[j] ) / Size( L[i] ) < 3^d0 then reach[j] := true; break; fi;
            rk := LogInt( Size( L[j] ) / Size( ClosureGroup( FrattiniSubgroup( L[j] ), L[i] ) ), 3 );
            if rk < d0 then reach[j] := true; break; fi;
        od;
    od;
    return reach[n];
end;
FS39_DivisorReject := function( E, chars, type )
    local m, r;
    m := FS38_RequiredDivisor( type );
    if m = 1 then return false; fi;
    for r in Set( Factors( m ) ) do
        if FS39_SmallChain( E, chars, FS39_MultOrd3( r ) ) then return true; fi;
    od;
    return false;
end;
FS39_Fine2Acc := function()
    return rec( n := 0, n_centricfail_faithpass := 0, n_centricfail := 0, n_chain := 0, types := [],
                n_div_applicable := 0, n_div_reject := 0, t_div := 0, n_div_reject_then_chainrej := 0, n_div_reject_then_extrarej := 0,
                n_div_reject_then_autrej := 0, n_div_reject_then_kept := 0, n_div_reject_cached := 0,
                n_chainrej := 0, n_extrarej := 0, n_autcomp := 0, n_autrej := 0, n_kept := 0, t_kernel := 0, t_extra := 0, t_aut := 0 );
end;
FS39_Fine2 := function( S, acc )
    local cands, seenkeys, pcgsS, E, N, idx, type, q, Q, Phi, key, g, t, charsE, pairs, C, asize, idE, a, rt, elab, cent, faith, div, akey;
    if Index( S, Centre( S ) ) <= 9 then return; fi;
    acc.n := acc.n + 1;
    cands := FS38_Candidates( S );
    seenkeys := []; pcgsS := Pcgs( S );
    for E in cands do
        if Size( E ) <= 3 or IsCyclic( E ) then continue; fi;
        elab := IsElementaryAbelian( E );
        N := Normalizer( S, E );
        if N = E then continue; fi;
        idx := Index( N, E );
        if idx = 3 then type := "C3"; Q := fail; else q := NaturalHomomorphismByNormalSubgroup( N, E ); Q := Image( q ); type := FS38_SylowType( Q ); fi;
        if type = fail then continue; fi;
        Phi := FrattiniSubgroup( E );
        if Index( E, Phi ) < idx^2 then continue; fi;
        cent := IsSubset( E, Centralizer( S, E ) );
        if not elab then
            faith := FS38_FaithfulOnFrattiniQuotient( N, E, Phi );
            if not cent then acc.n_centricfail := acc.n_centricfail + 1; if faith then acc.n_centricfail_faithpass := acc.n_centricfail_faithpass + 1; fi; fi;
            if not cent or not faith then continue; fi;
        else
            if not cent then continue; fi;
        fi;
        key := FS38_SubgroupKey( pcgsS, E );
        if key in seenkeys then continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( E, g ) ) ); od;
        if elab then continue; fi;
        asize := fail;
        if Size( E ) <= 729 then
            idE := IdGroup( E );
            akey := Concatenation( "g", String( idE[1] ), "_", String( idE[2] ) );
            if IsBound( FS38_AutSizeCache.( akey ) ) then
                asize := FS38_AutSizeCache.( akey );
                if asize = 3^LogInt( asize, 3 ) or asize mod FS38_RequiredDivisor( type ) <> 0 then continue; fi;
            fi;
        fi;
        acc.n_chain := acc.n_chain + 1; Add( acc.types, type );
        charsE := FS38_CharList( E );
        pairs := FS38_CoveringPairs( E, charsE );
        div := false;
        if FS38_RequiredDivisor( type ) > 1 then
            acc.n_div_applicable := acc.n_div_applicable + 1;
            t := Runtime(); div := FS39_DivisorReject( E, charsE, type ); acc.t_div := acc.t_div + Runtime() - t;
            if div then acc.n_div_reject := acc.n_div_reject + 1; if asize <> fail then acc.n_div_reject_cached := acc.n_div_reject_cached + 1; fi; fi;
        fi;
        t := Runtime(); C := FS38_StabilityKernel( N, pairs, E ); acc.t_kernel := acc.t_kernel + Runtime() - t;
        if not IsSubset( E, C ) then acc.n_chainrej := acc.n_chainrej + 1; if div then acc.n_div_reject_then_chainrej := acc.n_div_reject_then_chainrej + 1; fi; continue; fi;
        if FS38_ExtraRadicalTest <> false then
            t := Runtime(); C := FS38_ExtraRadicalTest( N, E, charsE ); acc.t_extra := acc.t_extra + Runtime() - t;
            if C then acc.n_extrarej := acc.n_extrarej + 1; if div then acc.n_div_reject_then_extrarej := acc.n_div_reject_then_extrarej + 1; fi; continue; fi;
        fi;
        t := Runtime();
        a := fail;
        if asize = fail then acc.n_autcomp := acc.n_autcomp + 1; a := AutomorphismGroupPGroup( E ); asize := a.size; if Size( E ) <= 729 then FS38_AutSizeCache.( akey ) := asize; fi; fi;
        acc.t_aut := acc.t_aut + Runtime() - t;
        if asize = 3^LogInt( asize, 3 ) or asize mod FS38_RequiredDivisor( type ) <> 0 then
            acc.n_autrej := acc.n_autrej + 1; if div then acc.n_div_reject_then_autrej := acc.n_div_reject_then_autrej + 1; fi; continue;
        fi;
        if div then Error( "divisor test rejected a candidate that passes the order test" ); fi;
        if a = fail then a := AutomorphismGroupPGroup( E ); fi;
        rt := FS38_RadicalTestGL( E, N, Phi, a );
        if not rt[1] then continue; fi;
        if type <> "C3" and not IsCyclic( Q ) and IsSolvableGroup( rt[2] ) then continue; fi;
        acc.n_kept := acc.n_kept + 1;
        if div then acc.n_div_reject_then_kept := acc.n_div_reject_then_kept + 1; fi;
    od;
end;
out := FS39_PROF_OUT; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    acc := FS39_Fine2Acc();
    for i in rng do FS39_Fine2( desc[i], acc ); od;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " descendants ", rng[1], "-", rng[Length(rng)], " (totals over the groups):\n" );
    for nm in RecNames( acc ) do
        if nm = "types" then AppendTo( out, "  types ", Collected( acc.types ), "\n" ); else AppendTo( out, "  ", nm, " ", acc.( nm ), "\n" ); fi;
    od;
od;
QUIT;
