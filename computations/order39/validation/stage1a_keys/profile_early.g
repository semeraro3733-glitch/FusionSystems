# Profile of the cheap order test FS38_ExtraEarlyOrderTest and of FS38_ExtraRadicalTest of the lazy Stage 1a
# (9 December 2026, README.md): times (KP_T, ms), calls, rejections and distinct keys (KP_N; the early test under
# [ key1, m ], m = FS38_RequiredDivisor( type ); the radical test, where it acts, under key1 and key2), with the
# number of keys whose answers differ (earlyincons, radincons; 0 in both profiles).  Read after the Stage 1a files.
KP_T := rec( early := 0, earlykey := 0, radical := 0, radicalkey := 0, rlists := 0 );
KP_N := rec( early := 0, earlyrej := 0, earlykeys := 0, earlyincons := 0,
             radical := 0, radicalrej := 0, radicalact := 0, key1 := 0, key2 := 0, radincons := 0 );
KP_Early := rec(); KP_Rad1 := rec(); KP_Rad2 := rec();
KP_Hash := function( key ) local h, x; h := 0; for x in Flat( key ) do h := ( 3 * h + x ) mod 1152921504606846883; od; return h; end;
KP_Key1 := function( E ) local c; c := CanonicalPcgs( InducedPcgsWrtFamilyPcgs( E ) ); return [ c, [ Size( E ), CodePcgs( c ) ] ]; end;
KP_Key2 := function( N, E, c, key1 ) local cn, ns, act;
    cn := CanonicalPcgs( InducedPcgsWrtFamilyPcgs( N ) );
    ns := Filtered( cn, x -> not x in E );
    act := List( ns, n -> List( c, ci -> ExponentsOfPcElement( c, ci^n ) ) );
    return Concatenation( key1, [ act ] );
end;
KP_EarlyOrig := FS38_ExtraEarlyOrderTest;
FS38_ExtraEarlyOrderTest := function( E, type ) local t, r, k, h, m;
    t := Runtime(); r := KP_EarlyOrig <> false and KP_EarlyOrig( E, type ); KP_T.early := KP_T.early + Runtime() - t;
    KP_N.early := KP_N.early + 1; if r then KP_N.earlyrej := KP_N.earlyrej + 1; fi;
    t := Runtime(); k := KP_Key1( E ); m := FS38_RequiredDivisor( type ); KP_T.earlykey := KP_T.earlykey + Runtime() - t;
    h := String( KP_Hash( Concatenation( k[2], [ m ] ) ) );
    if IsBound( KP_Early.( h ) ) then
        if KP_Early.( h ) <> r then KP_N.earlyincons := KP_N.earlyincons + 1; fi;
    else
        KP_Early.( h ) := r; KP_N.earlykeys := KP_N.earlykeys + 1;
    fi;
    return r; end;
KP_RadOrig := FS38_ExtraRadicalTest;
FS38_ExtraRadicalTest := function( N, E, charsE ) local t, r, k, k2, h1, h2;
    t := Runtime(); r := KP_RadOrig <> false and KP_RadOrig( N, E, charsE ); KP_T.radical := KP_T.radical + Runtime() - t;
    KP_N.radical := KP_N.radical + 1; if r then KP_N.radicalrej := KP_N.radicalrej + 1; fi;
    if Size( E ) <= 729 or Index( N, E ) <> 3 then return r; fi;
    KP_N.radicalact := KP_N.radicalact + 1;
    t := Runtime(); k := KP_Key1( E ); k2 := KP_Key2( N, E, k[1], k[2] ); KP_T.radicalkey := KP_T.radicalkey + Runtime() - t;
    h1 := String( KP_Hash( k[2] ) ); h2 := String( KP_Hash( k2 ) );
    if not IsBound( KP_Rad1.( h1 ) ) then KP_Rad1.( h1 ) := true; KP_N.key1 := KP_N.key1 + 1; fi;
    if IsBound( KP_Rad2.( h2 ) ) then
        if KP_Rad2.( h2 ) <> r then KP_N.radincons := KP_N.radincons + 1; fi;
    else
        KP_Rad2.( h2 ) := r; KP_N.key2 := KP_N.key2 + 1;
    fi;
    return r; end;
