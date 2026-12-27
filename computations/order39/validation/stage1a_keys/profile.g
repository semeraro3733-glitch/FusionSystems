# Profile of the chain step and of the automorphism step of the lazy Stage 1a (9 December 2026, README.md): the
# times of FS38_CoveringPairs, FS38_ExtraOrderTest, FS38_StabilityKernel, FS38_ExtraRadicalTest (and of its chain
# search FS39_RC_ChainsReject) and FS38_RadicalTestGL (K2_T, ms), and the numbers of calls and of distinct keys
# (key1 = |E|, CodePcgs of the canonical pcgs of E; key2 = key1, |N| and the action of the elements of the canonical
# pcgs of N outside E), with the number of keys whose answers differ (K2_N, ...incons; 0 in both profiles).  Read
# after the Stage 1a files, then run a driver and print K2_T and K2_N.
K2_T := rec( pairs := 0, order := 0, kernel := 0, extrarad := 0, chains := 0, radgl := 0, radglsolv := 0, keys := 0 );
K2_N := rec( pairs := 0, order := 0, orderrej := 0, orderkeys := 0, orderincons := 0,
             kernel := 0, kernelrej := 0, kernelkeys := 0, kernelincons := 0,
             radgl := 0, radglkeys := 0, radglincons := 0, radglrej := 0 );
K2_Ord := rec(); K2_Ker := rec(); K2_Rad := rec();
K2_Hash := function( key ) local h, x; h := 0; for x in Flat( key ) do h := ( 3 * h + x ) mod 1152921504606846883; od; return h; end;
K2_Key1 := function( E ) local c; c := CanonicalPcgs( InducedPcgsWrtFamilyPcgs( E ) ); return [ c, [ Size( E ), CodePcgs( c ) ] ]; end;
K2_Key2 := function( N, E ) local k, c, cn, ns;
    k := K2_Key1( E ); c := k[1];
    cn := CanonicalPcgs( InducedPcgsWrtFamilyPcgs( N ) );
    ns := Filtered( cn, x -> not x in E );
    return Concatenation( k[2], [ Size( N ) ], [ List( ns, n -> List( c, ci -> ExponentsOfPcElement( c, ci^n ) ) ) ] );
end;
K2_Note := function( store, key, r, cname, iname ) local h;
    h := String( K2_Hash( key ) );
    if IsBound( store.( h ) ) then
        if store.( h ) <> r then K2_N.( iname ) := K2_N.( iname ) + 1; fi;
    else
        store.( h ) := r; K2_N.( cname ) := K2_N.( cname ) + 1;
    fi;
end;
K2_PairsOrig := FS38_CoveringPairs;
FS38_CoveringPairs := function( E, chars ) local t, r;
    t := Runtime(); r := K2_PairsOrig( E, chars ); K2_T.pairs := K2_T.pairs + Runtime() - t; K2_N.pairs := K2_N.pairs + 1; return r; end;
K2_OrderOrig := FS38_ExtraOrderTest;
FS38_ExtraOrderTest := function( E, pairs, type ) local t, r, k;
    t := Runtime(); r := K2_OrderOrig <> false and K2_OrderOrig( E, pairs, type ); K2_T.order := K2_T.order + Runtime() - t;
    K2_N.order := K2_N.order + 1; if r then K2_N.orderrej := K2_N.orderrej + 1; fi;
    t := Runtime(); k := Concatenation( K2_Key1( E )[2], [ FS38_RequiredDivisor( type ) ] ); K2_T.keys := K2_T.keys + Runtime() - t;
    K2_Note( K2_Ord, k, r, "orderkeys", "orderincons" );
    return r; end;
K2_KerOrig := FS38_StabilityKernel;
FS38_StabilityKernel := function( N, pairs, E ) local t, C, k;
    t := Runtime(); C := K2_KerOrig( N, pairs, E ); K2_T.kernel := K2_T.kernel + Runtime() - t;
    K2_N.kernel := K2_N.kernel + 1; if not IsSubset( E, C ) then K2_N.kernelrej := K2_N.kernelrej + 1; fi;
    t := Runtime(); k := K2_Key2( N, E ); K2_T.keys := K2_T.keys + Runtime() - t;
    K2_Note( K2_Ker, k, IsSubset( E, C ), "kernelkeys", "kernelincons" );
    return C; end;
K2_ExtraOrig := FS38_ExtraRadicalTest;
FS38_ExtraRadicalTest := function( N, E, charsE ) local t, r;
    t := Runtime(); r := K2_ExtraOrig <> false and K2_ExtraOrig( N, E, charsE ); K2_T.extrarad := K2_T.extrarad + Runtime() - t; return r; end;
K2_ChainsOrig := FS39_RC_ChainsReject;
FS39_RC_ChainsReject := function( N, E, L ) local t, r;
    t := Runtime(); r := K2_ChainsOrig( N, E, L ); K2_T.chains := K2_T.chains + Runtime() - t; return r; end;
K2_RadOrig := FS38_RadicalTestGL;
FS38_RadicalTestGL := function( E, N, Phi, a ) local t, rt, k, s;
    t := Runtime(); rt := K2_RadOrig( E, N, Phi, a ); K2_T.radgl := K2_T.radgl + Runtime() - t;
    K2_N.radgl := K2_N.radgl + 1; if not rt[1] then K2_N.radglrej := K2_N.radglrej + 1; fi;
    t := Runtime(); s := rt[1] and IsSolvableGroup( rt[2] ); K2_T.radglsolv := K2_T.radglsolv + Runtime() - t;
    t := Runtime(); k := K2_Key2( N, E ); K2_T.keys := K2_T.keys + Runtime() - t;
    K2_Note( K2_Rad, k, [ rt[1], s ], "radglkeys", "radglincons" );
    return rt; end;
