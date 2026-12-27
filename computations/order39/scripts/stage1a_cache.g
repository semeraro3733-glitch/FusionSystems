#############################################################################
##
##  stage1a_cache.g   The candidates of FS38_Candidates from the proper
##                    quotients, cached by their presentation (29 November 2026).
##                    Read after stage1a_shortcuts.g (scripts/stage1a.g).
##
##  FS38_Candidates( S ) (../order38/scripts/reduce.g) runs through the refined lower central
##  series S = ser[1] > ser[2] > ... > ser[n] = 1.  For each i > Position( ser, S' ) it collects the
##  distinct centralizers C_Q(x), pulled back to S, where Q = S/ser[i] and x has order 3 with
##  C_Q(x) <> Q.  They come in the order of ConjugacyClasses( Q ).
##
##  The units (scripts/unit1a.g) treat the descendants of one parent of order 3^8 one after the
##  other.  In a profile of 40 descendants of 6561#290127 (r4c4, parent 1083), S/ser[i] had one and
##  the same presentation for every i < n.  These quotients took 134 of the 201 ms per group of the
##  class computations, and the normalizers of their candidates 63 of 76 ms per group, out of 777 ms
##  per group in all.
##
##  This file keeps, for each presentation of a quotient Q (key: |Q| and CodePcgs( Pcgs( Q ) )):
##    * the list of the distinct centralizers, computed as in FS38_Candidates;
##    * their normalizers in Q;
##  both as exponent vectors of generators.  For a new S with a quotient of the same presentation,
##  the candidates are built from this list: the same subgroups, in the same order.  (A
##  presentation determines the group with its pcgs, and the class computation is deterministic.)
##
##  The normalizer N_S(C) of a candidate C >= ser[i] is the preimage of N_Q(C/ser[i]). It is stored
##  with C (attribute NormalizerInParent; Parent( C ) = S), and FS38_Cheap then reads it through
##  Normalizer( S, C ).  The last term (Q = S) is computed as before.
##
##  The candidate list is the same, so the outcome of FS38_Cheap is the same.  At most FS39_CC_MAX
##  presentations are kept (the store is emptied when it is full).  FS39_CAND_CACHE := false (at
##  any time) switches it off.
##
##  On (both items) from 29 November 2026, about 09:55 UTC, for the units started from then on:
##  validation/stage1a_cache/ (unit test; 2124 decisions of item 2 computed again without the cache,
##  no difference; A/B tests on 580 groups each, 0 lines different; Stage 1a 22-59% faster on the
##  samples of r3c4 and r4c4).
##
if not IsBound( FS39_CAND_CACHE ) then FS39_CAND_CACHE := true; fi;
FS39_CC_MAX := 64;
FS39_CC_Store := rec( keys := [], vals := [] );
FS39_CC_Counts := rec( hits := 0, misses := 0 );
FS39_EC_CurrentS := fail;
# the function of reduce.g (the guard keeps it when this file is read twice)
if not IsBound( FS39_CandidatesPlain ) then FS39_CandidatesPlain := FS38_Candidates; fi;

# the distinct centralizers C_Q(x), for x of order p with C_Q(x) <> Q, in the order of the classes
# (the loop of FS38_Candidates)
FS39_CC_Centralizers := function( Q, p )
    local seenQ, c, x, C;
    seenQ := [];
    for c in ConjugacyClasses( Q ) do
        x := Representative( c );
        if Order( x ) <> p then continue; fi;
        C := Centralizer( c );                  # stored by the class computation
        if Size( C ) = Size( Q ) then continue; fi;
        if C in seenQ then continue; fi;
        Add( seenQ, C );
    od;
    return seenQ;
end;

FS39_CandidatesCached := function( S )
    local p, ser, k, cands, i, q, Q, C, pcgsQ, key, pos, val, e, N;
    # the group FS38_Cheap is working on (for the check in item 2 below)
    FS39_EC_CurrentS := S;
    if not FS39_CAND_CACHE then return FS39_CandidatesPlain( S ); fi;
    p := PrimePGroup( S );
    ser := RefinedLowerCentralSeries( S );
    k := Position( ser, DerivedSubgroup( S ) );
    cands := [];
    for i in [ k + 1 .. Length( ser ) ] do          # A = S' only gives C = S
        if i = Length( ser ) then
            for C in FS39_CC_Centralizers( S, p ) do
                if not C in cands then Add( cands, C ); fi;
            od;
            continue;
        fi;
        q := NaturalHomomorphismByNormalSubgroup( S, ser[i] );
        Q := Image( q );
        pcgsQ := Pcgs( Q );
        key := [ Size( Q ), CodePcgs( pcgsQ ) ];
        pos := Position( FS39_CC_Store.keys, key );
        if pos = fail then
            FS39_CC_Counts.misses := FS39_CC_Counts.misses + 1;
            val := List( FS39_CC_Centralizers( Q, p ), C ->
                       [ List( GeneratorsOfGroup( C ), g -> ExponentsOfPcElement( pcgsQ, g ) ),
                         List( GeneratorsOfGroup( Normalizer( Q, C ) ), g -> ExponentsOfPcElement( pcgsQ, g ) ) ] );
            if Length( FS39_CC_Store.keys ) >= FS39_CC_MAX then FS39_CC_Store := rec( keys := [], vals := [] ); fi;
            Add( FS39_CC_Store.keys, key ); Add( FS39_CC_Store.vals, val );
        else
            FS39_CC_Counts.hits := FS39_CC_Counts.hits + 1;
            val := FS39_CC_Store.vals[ pos ];
        fi;
        for e in val do
            C := PreImage( q, SubgroupNC( Q, List( e[1], v -> PcElementByExponentsNC( pcgsQ, v ) ) ) );
            if C in cands then continue; fi;
            Add( cands, C );
            if IsIdenticalObj( Parent( C ), S ) then
                N := PreImage( q, SubgroupNC( Q, List( e[2], v -> PcElementByExponentsNC( pcgsQ, v ) ) ) );
                SetNormalizerInParent( C, N );
            fi;
        od;
    od;
    return cands;
end;
FS38_Candidates := FS39_CandidatesCached;


##  2. The order tests, the stability kernel and the automorphism step of a candidate of order
##     > 3^6, cached by the presentation of the candidate and of the action of N_S(E) on it
##     (FS39_CHAIN_CACHE, 29 November 2026).
##
##     After the class step, FS38_Cheap treats a candidate E of order > 3^6 that is not
##     elementary abelian in two parts (N = N_S(E), type = the type of N/E):
##       (a) the order tests: FS38_ExtraEarlyOrderTest( E, type ), then FS38_CharList( E ), its
##           covering pairs and FS38_ExtraOrderTest.  They depend on E and the type only.
##       (b) the stability kernel (does an element of N outside E act trivially on every covering
##           pair?), FS38_ExtraRadicalTest, then Aut(E) (autpgrp).  E is rejected
##             * if |Aut(E)| is a power of 3, or not divisible by FS38_RequiredDivisor( type ),
##             * if the radical test FS38_RadicalTestGL fails,
##             * if the type is not cyclic and the image of Aut(E) in GL(E/Phi(E)) is soluble.
##           These depend on E, Aut_N(E) and the type: E is centric (it passed the faithful test),
##           so an element of N lies outside E if and only if its automorphism of E is not inner.
##     So the outcome of (a) depends only on the isomorphism type of E (and the type), and that of
##     (b) only on the isomorphism type of the pair (E, Aut_N(E)) (and the type).
##
##     Keys.  Let c be the canonical pcgs of E relative to the family pcgs of S, and n_1, ..., n_k
##     the elements of the canonical pcgs of N outside E (with E they generate N).
##       key1 = |E|, type, CodePcgs( c );
##       key2 = key1, and the exponents of c_i^(n_j) with respect to c.
##     Two candidates with the same key1 are isomorphic by the map c -> c' (the same presentation).
##     With the same key2, this map also carries the conjugation by n_j to the conjugation by n_j',
##     hence Aut_N(E) to Aut_N'(E').
##
##     The wrapper of FS38_ExtraEarlyOrderTest (the first test of (a)):
##       * for a new key, makes (a) and (b) as FS38_Cheap does, and records whether they reject E;
##       * for a known key, answers from the record.
##     If E is rejected, FS38_Cheap goes on with the next candidate, as it would after a rejection
##     in (a) or (b).  If not, FS38_Cheap makes (a) and (b) itself.  The list FS38_CharList( E ) and
##     the record of Aut(E) computed by the wrapper are then returned again for the same object E
##     (one-place memories), so they are not computed twice.  The outcome of FS38_Cheap is the same.
##
##     In samples of 80 descendants of one parent of r4c4, the candidates at the order tests had
##     these numbers of presentations:
##       * order 3^7: 78 in 720 (parent 1083) and 18 in 160 (parent 27277);
##       * order 3^8: 306 in 560 and 54 in 160.
##     A record of autpgrp marked "deferred" (scripts/cheap_defer.g) is not used for a decision.
##     The wrapper acts only for a candidate whose parent is the group of the current call of
##     FS38_Candidates (FS38_Cheap calls it first); otherwise it is the plain test.
##
##     Memory: the stores are emptied after FS39_EC_MAX records.  Each new key adds a record name of
##     about 40 characters, which GAP keeps until the process ends (about 5 per group; the units
##     are processes of their own).
if not IsBound( FS39_CHAIN_CACHE ) then FS39_CHAIN_CACHE := true; fi;
FS39_EC_MAX := 20000;
FS39_EC_Store1 := rec(); FS39_EC_Store2 := rec(); FS39_EC_N := 0;
FS39_EC_Counts := rec( calls := 0, hits1 := 0, hits2 := 0, rejected := 0 );
FS39_EC_CharMemo := fail; FS39_EC_AutMemo := fail;
# the functions of reduce.g and stage1a_shortcuts.g (the guards keep them when this file is read twice)
if not IsBound( FS39_EC_EarlyOrig ) then FS39_EC_EarlyOrig := FS38_ExtraEarlyOrderTest; fi;
if not IsBound( FS39_EC_CharListOrig ) then FS39_EC_CharListOrig := FS38_CharList; fi;

# FS38_CharList with a one-place memory (the same object X); the lists are copied
FS38_CharList := function( X )
    local L;
    if FS39_EC_CharMemo <> fail and IsIdenticalObj( FS39_EC_CharMemo[1], X ) then return ShallowCopy( FS39_EC_CharMemo[2] ); fi;
    L := FS39_EC_CharListOrig( X );
    FS39_EC_CharMemo := [ X, ShallowCopy( L ) ];
    return L;
end;

# AutomorphismGroupPGroup with a one-place memory, filled only by FS39_EC_Rejects
if not IsBound( FS39_EC_AutOrig ) then
    FS39_EC_AutOrig := AutomorphismGroupPGroup;
    MakeReadWriteGlobal( "AutomorphismGroupPGroup" );
    AutomorphismGroupPGroup := function( arg )
        if Length( arg ) = 1 and FS39_EC_AutMemo <> fail and IsIdenticalObj( FS39_EC_AutMemo[1], arg[1] ) then
            return FS39_EC_AutMemo[2];
        fi;
        return CallFuncList( FS39_EC_AutOrig, arg );
    end;
    MakeReadOnlyGlobal( "AutomorphismGroupPGroup" );
fi;

# verification (for the tests only): on every hit of the stores, the decision is computed again
# without them (FS39_EC_Fresh) and compared; FS39_EC_Counts.verified counts the comparisons
if not IsBound( FS39_EC_VERIFY ) then FS39_EC_VERIFY := false; fi;
FS39_EC_Counts.verified := 0;
FS39_EC_Fresh := function( N, E, type )
    local r, charsE, pairs, C, a, asize, rt;
    r := FS39_EC_EarlyOrig <> false and FS39_EC_EarlyOrig( E, type );
    if r then return true; fi;
    charsE := FS38_CharList( E );
    pairs := FS38_CoveringPairs( E, charsE );
    if FS38_ExtraOrderTest <> false and FS38_ExtraOrderTest( E, pairs, type ) then return true; fi;
    C := FS38_StabilityKernel( N, pairs, E );
    if not IsSubset( E, C ) then return true; fi;
    if FS38_ExtraRadicalTest <> false and FS38_ExtraRadicalTest( N, E, charsE ) then return true; fi;
    a := AutomorphismGroupPGroup( E );
    if IsBound( a.deferred ) then return fail; fi;
    asize := a.size;
    if asize = 3^LogInt( asize, 3 ) then return true; fi;
    if asize mod FS38_RequiredDivisor( type ) <> 0 then return true; fi;
    rt := FS38_RadicalTestGL( E, N, FrattiniSubgroup( E ), a );
    return not rt[1] or ( type <> "C3" and type[1] <> 'C' and IsSolvableGroup( rt[2] ) );
end;
FS39_EC_Check := function( N, E, type, r, part )
    local f;
    if not FS39_EC_VERIFY then return; fi;
    f := FS39_EC_Fresh( N, E, type );
    FS39_EC_Counts.verified := FS39_EC_Counts.verified + 1;
    # part 1 records only the order tests: a stored false there says nothing about (b)
    if f <> fail and ( ( part = 2 and f <> r ) or ( part = 1 and r and not f ) ) then
        Error( "FS39_EC_Check: the stored decision ", r, " (part ", part, ") differs from the computed one ", f );
    fi;
end;

# The stores are records whose component names are short hashes h of the keys (a record name has
# at most 1023 characters, and the keys of large candidates are longer); each component holds the
# list of the pairs [ key, decision ] with this hash, and a lookup compares the keys themselves.
FS39_EC_PRIME := 1152921504606846883;     # a prime below 2^60
FS39_EC_Hash := function( L )
    local h, x;
    h := 0;
    for x in Flat( L ) do h := ( 3 * h + x ) mod FS39_EC_PRIME; od;
    return h;
end;
FS39_EC_Get := function( store, h, key )
    local e;
    if not IsBound( store.( h ) ) then return fail; fi;
    for e in store.( h ) do
        if e[1] = key then return e[2]; fi;
    od;
    return fail;
end;
FS39_EC_Record := function( which, h, key, r )
    local store;
    if FS39_EC_N >= FS39_EC_MAX then FS39_EC_Store1 := rec(); FS39_EC_Store2 := rec(); FS39_EC_N := 0; fi;
    if which = 1 then store := FS39_EC_Store1; else store := FS39_EC_Store2; fi;
    if not IsBound( store.( h ) ) then store.( h ) := []; fi;
    Add( store.( h ), [ key, r ] );
    FS39_EC_N := FS39_EC_N + 1;
end;

# do (a) and (b) reject E?  (false also when no decision was made)
FS39_EC_Rejects := function( N, E, type )
    local fp, c, code, key1, h1, key2, h2, act, v, cN, gens, r, charsE, pairs, C, a, asize, rt;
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
            pairs := FS38_CoveringPairs( E, charsE );
            r := FS38_ExtraOrderTest <> false and FS38_ExtraOrderTest( E, pairs, type );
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
        return v;
    fi;
    # (b) the stability kernel, the further radical test and Aut(E), as in FS38_Cheap
    if charsE = fail then
        charsE := FS38_CharList( E );
        pairs := FS38_CoveringPairs( E, charsE );
    fi;
    C := FS38_StabilityKernel( N, pairs, E );
    if not IsSubset( E, C ) then
        r := true;
    elif FS38_ExtraRadicalTest <> false and FS38_ExtraRadicalTest( N, E, charsE ) then
        r := true;
    else
        a := AutomorphismGroupPGroup( E );
        if IsBound( a.deferred ) then return false; fi;
        FS39_EC_AutMemo := [ E, a ];
        asize := a.size;
        if asize = 3^LogInt( asize, 3 ) then
            r := true;
        elif asize mod FS38_RequiredDivisor( type ) <> 0 then
            r := true;
        else
            rt := FS38_RadicalTestGL( E, N, FrattiniSubgroup( E ), a );
            r := not rt[1] or ( type <> "C3" and type[1] <> 'C' and IsSolvableGroup( rt[2] ) );
        fi;
    fi;
    FS39_EC_Record( 2, h2, key2, r );
    return r;
end;

FS38_ExtraEarlyOrderTest := function( E, type )
    if not FS39_CHAIN_CACHE or Size( E ) <= 729 or FS39_EC_CurrentS = fail
       or not HasParent( E ) or not IsIdenticalObj( Parent( E ), FS39_EC_CurrentS ) then
        return FS39_EC_EarlyOrig <> false and FS39_EC_EarlyOrig( E, type );
    fi;
    FS39_EC_Counts.calls := FS39_EC_Counts.calls + 1;
    if FS39_EC_Rejects( Normalizer( FS39_EC_CurrentS, E ), E, type ) then
        FS39_EC_Counts.rejected := FS39_EC_Counts.rejected + 1;
        return true;
    fi;
    return false;
end;
