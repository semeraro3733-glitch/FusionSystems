#############################################################################
##
##  stage1a_keep.g   Item 3 of the Stage 1a caches (29 November 2026): a candidate whose decision
##                   "kept" is known is not tested again.  Read by scripts/stage1a.g after
##                   stage1a_cache.g.
##
##  FS38_Cheap (../order38/scripts/reduce.g) calls FS38_ExtraEarlyOrderTest( E, type ) first; the
##  wrapper of stage1a_cache.g (FS39_EC_Rejects) answers from its stores or computes the order tests,
##  the stability kernel, the further radical test, Aut(E) and the radical test itself.  When it
##  returns false (E is kept), FS38_Cheap goes on with the same tests, which then all pass:
##    pairs := FS38_CoveringPairs( E, charsE ); FS38_ExtraOrderTest( E, pairs, type );
##    C := FS38_StabilityKernel( N, pairs, E ) (inside E); FS38_ExtraRadicalTest( N, E, charsE );
##    a := AutomorphismGroupPGroup( E ); asize := a.size (not a power of 3, divisible by the
##    required divisor); rt := FS38_RadicalTestGL( E, N, Phi, a ) (rt[1] true, rt[2] insoluble
##    unless the type is cyclic).
##  It then keeps E with chars := charsE (FS38_CharList( E )), autorder := asize and aut := a.  Of
##  these, (R3) uses chars, (R3') uses the generators of aut (FS38_IsCharUnderAut), and the line of a
##  surviving group shows autorder.
##
##  With FS39_KEEP_CACHE, the wrapper records the kept candidate E (the same object), and while it is
##  the current one:
##    * FS38_CoveringPairs returns [], FS38_ExtraOrderTest and FS38_ExtraRadicalTest false,
##      FS38_StabilityKernel the trivial subgroup of E, FS38_RadicalTestGL [ true, A5 ]: the answers
##      of the tests themselves for a kept candidate (A5 is insoluble, and only the solubility of
##      rt[2] is used);
##    * AutomorphismGroupPGroup( E ) returns the record computed by the wrapper if there is one,
##      otherwise a record with the component size = |Aut(E)| (kept by the wrapper for the
##      presentation of E: |Aut(E)| depends only on the isomorphism type) and lazyE = E;
##    * FS38_IsCharUnderAut completes such a record by AutomorphismGroupPGroup( E ) the first time
##      it needs the generators.
##  So the candidate list and the records are the same, except that Aut(E) of a kept candidate with
##  a known presentation is computed only if (R3') needs it.  The outcome is the same.
##
##  A/B test (validation/stage1a_cache/, ab3_*): 430 groups (61 survivors, the groups of `known` and
##  the r4c5 groups with systems), 0 lines different, 10% faster.  FS39_KEEP_CACHE := false switches
##  it off.  (The hooks marked (4) use Aut(E) from an earlier candidate of the same presentation when
##  FS39_AT_Aut is bound, which it is not in production.)
##
if not IsBound( FS39_KEEP_CACHE ) then FS39_KEEP_CACHE := true; fi;
FS39_KC3_Kept := fail;            # rec( E, asize, a ) of the current kept candidate, or fail
FS39_KC3_StoreA := rec();         # hash of key1 -> list of [ key1, |Aut(E)| ]
FS39_KC3_Counts := rec( kept := 0, lazy := 0, completed := 0 );
FS39_KC3_A5 := AlternatingGroup( 5 );

FS39_KC3_IsKept := E -> FS39_KEEP_CACHE and FS39_KC3_Kept <> fail and IsIdenticalObj( FS39_KC3_Kept.E, E );

# the functions as they are when this file is read (the guards keep them when it is read twice)
if not IsBound( FS39_KC3_PairsOrig ) then FS39_KC3_PairsOrig := FS38_CoveringPairs; fi;
if not IsBound( FS39_KC3_OrderOrig ) then FS39_KC3_OrderOrig := FS38_ExtraOrderTest; fi;
if not IsBound( FS39_KC3_KernelOrig ) then FS39_KC3_KernelOrig := FS38_StabilityKernel; fi;
if not IsBound( FS39_KC3_RadicalOrig ) then FS39_KC3_RadicalOrig := FS38_ExtraRadicalTest; fi;
if not IsBound( FS39_KC3_RadGLOrig ) then FS39_KC3_RadGLOrig := FS38_RadicalTestGL; fi;
if not IsBound( FS39_KC3_CharAutOrig ) then FS39_KC3_CharAutOrig := FS38_IsCharUnderAut; fi;

FS38_CoveringPairs := function( X, chars )
    if FS39_KC3_IsKept( X ) then return []; fi;
    return FS39_KC3_PairsOrig( X, chars );
end;
FS38_ExtraOrderTest := function( E, pairs, type )
    if FS39_KC3_IsKept( E ) then return false; fi;
    return FS39_KC3_OrderOrig <> false and FS39_KC3_OrderOrig( E, pairs, type );
end;
FS38_StabilityKernel := function( N, pairs, E... )
    if Length( E ) > 0 and FS39_KC3_IsKept( E[1] ) then return TrivialSubgroup( E[1] ); fi;
    return CallFuncList( FS39_KC3_KernelOrig, Concatenation( [ N, pairs ], E ) );
end;
FS38_ExtraRadicalTest := function( N, E, charsE )
    if FS39_KC3_IsKept( E ) then return false; fi;
    return FS39_KC3_RadicalOrig <> false and FS39_KC3_RadicalOrig( N, E, charsE );
end;
FS38_RadicalTestGL := function( E, N, Phi, a )
    if FS39_KC3_IsKept( E ) then return [ true, FS39_KC3_A5 ]; fi;
    return FS39_KC3_RadGLOrig( E, N, Phi, a );
end;
FS38_IsCharUnderAut := function( a, W )
    local b, nm;
    if IsBound( a.lazyE ) and not IsBound( a.glAutos ) then
        # (the memory of AutomorphismGroupPGroup holds this record for E: cleared first)
        if FS39_EC_AutMemo <> fail and IsIdenticalObj( FS39_EC_AutMemo[1], a.lazyE ) then FS39_EC_AutMemo := fail; fi;
        if IsBound( FS39_AT_Aut ) then b := FS39_AT_Aut( a.lazyE, a.lazyC, a.lazyKey, a.lazyH ); else b := AutomorphismGroupPGroup( a.lazyE ); fi;
        if IsBound( b.deferred ) or b.size <> a.size then Error( "keep_cache.g: Aut(E) of a kept candidate differs from the stored value" ); fi;
        for nm in RecNames( b ) do if not IsBound( a.( nm ) ) then a.( nm ) := b.( nm ); fi; od;
        FS39_KC3_Counts.completed := FS39_KC3_Counts.completed + 1;
    fi;
    return FS39_KC3_CharAutOrig( a, W );
end;

# FS39_EC_Rejects of stage1a_cache.g with the records of item 3 (marked (3))
FS39_EC_Rejects := function( N, E, type )
    local fp, c, code, key1, h1, key2, h2, act, v, cN, gens, r, charsE, pairs, C, a, asize, rt;
    FS39_KC3_Kept := fail;                                                          # (3)
    fp := FamilyPcgs( Parent( E ) );
    c := CanonicalPcgs( InducedPcgs( fp, E ) );
    code := CodePcgs( c );
    key1 := [ Size( E ), type, code ];
    h1 := Concatenation( "k", String( Size( E ) ), "_", type, "_", String( code mod FS39_EC_PRIME ) );
    charsE := fail;
    v := FS39_EC_Get( FS39_EC_Store1, h1, key1 );
    if v <> fail then
        FS39_EC_Counts.hits1 := FS39_EC_Counts.hits1 + 1;
        if v then FS39_EC_Check( N, E, type, true, 1 ); return true; fi;
    else
        # (a) the order tests, as in FS38_Cheap
        r := FS39_EC_EarlyOrig <> false and FS39_EC_EarlyOrig( E, type );
        if not r then
            charsE := FS38_CharList( E );
            pairs := FS39_KC3_PairsOrig( E, charsE );
            r := FS39_KC3_OrderOrig <> false and FS39_KC3_OrderOrig( E, pairs, type );
        fi;
        FS39_EC_Record( 1, h1, key1, r );
        if r then return true; fi;
    fi;
    cN := CanonicalPcgs( InducedPcgs( fp, N ) );
    gens := Filtered( cN, n -> not n in E );
    act := List( gens, n -> List( c, x -> ExponentsOfPcElement( c, x^n ) ) );
    key2 := [ key1, act ];
    h2 := Concatenation( h1, "_", String( Length( act ) ), "_", String( FS39_EC_Hash( act ) ) );
    v := FS39_EC_Get( FS39_EC_Store2, h2, key2 );
    if v <> fail then
        FS39_EC_Counts.hits2 := FS39_EC_Counts.hits2 + 1;
        FS39_EC_Check( N, E, type, v, 2 );
        if v = false and FS39_KEEP_CACHE then                                       # (3)
            asize := FS39_EC_Get( FS39_KC3_StoreA, h1, key1 );
            if asize <> fail then
                FS39_EC_AutMemo := [ E, rec( size := asize, lazyE := E, lazyC := c, lazyKey := key1, lazyH := h1 ) ];
                FS39_KC3_Kept := rec( E := E );
                FS39_KC3_Counts.lazy := FS39_KC3_Counts.lazy + 1;
            fi;
        fi;
        return v;
    fi;
    # (b) the stability kernel, the further radical test and Aut(E), as in FS38_Cheap
    if charsE = fail then
        charsE := FS38_CharList( E );
        pairs := FS39_KC3_PairsOrig( E, charsE );
    fi;
    C := FS39_KC3_KernelOrig( N, pairs, E );
    if not IsSubset( E, C ) then
        r := true;
    elif FS39_KC3_RadicalOrig <> false and FS39_KC3_RadicalOrig( N, E, charsE ) then
        r := true;
    else
        if IsBound( FS39_AT_Aut ) then a := FS39_AT_Aut( E, c, key1, h1 ); else a := AutomorphismGroupPGroup( E ); fi;   # (4)
        if IsBound( a.deferred ) then return false; fi;
        FS39_EC_AutMemo := [ E, a ];
        asize := a.size;
        if FS39_EC_Get( FS39_KC3_StoreA, h1, key1 ) = fail then                     # (3)
            if not IsBound( FS39_KC3_StoreA.( h1 ) ) then FS39_KC3_StoreA.( h1 ) := []; fi;
            Add( FS39_KC3_StoreA.( h1 ), [ key1, asize ] );
        fi;
        if asize = 3^LogInt( asize, 3 ) then
            r := true;
        elif asize mod FS38_RequiredDivisor( type ) <> 0 then
            r := true;
        else
            rt := FS39_KC3_RadGLOrig( E, N, FrattiniSubgroup( E ), a );
            r := not rt[1] or ( type <> "C3" and type[1] <> 'C' and IsSolvableGroup( rt[2] ) );
        fi;
    fi;
    FS39_EC_Record( 2, h2, key2, r );
    if not r and FS39_KEEP_CACHE then                                                  # (3)
        FS39_KC3_Kept := rec( E := E );
        FS39_KC3_Counts.kept := FS39_KC3_Counts.kept + 1;
    fi;
    return r;
end;

# the store of |Aut(E)| is emptied together with the others
if not IsBound( FS39_KC3_RecordOrig ) then FS39_KC3_RecordOrig := FS39_EC_Record; fi;
FS39_EC_Record := function( which, h, key, r )
    if FS39_EC_N >= FS39_EC_MAX then FS39_KC3_StoreA := rec(); fi;
    FS39_KC3_RecordOrig( which, h, key, r );
end;

# no kept candidate outside a call of FS38_Cheap
if not IsBound( FS39_KC3_CheapOrig ) then FS39_KC3_CheapOrig := FS38_Cheap; fi;
FS38_Cheap := function( S )
    local r;
    FS39_KC3_Kept := fail;
    r := FS39_KC3_CheapOrig( S );
    FS39_KC3_Kept := fail;
    return r;
end;
