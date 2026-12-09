#############################################################################
##
##  flag_closures.g   t-closures of Out(P) for a non-abelian proto-essential
##                    subgroup P with |Out_S(P)| = 3, through the action of
##                    Out(P) on the layers of the fixed-point flag of
##                    R = O_3(Out(P)) on V = P/Phi(P).        (22 November 2026)
##
##  Lemma.  Let 0 = V_0 < V_1 < ... < V_m = V be an Out(P)-invariant flag
##  of V = P/Phi(P).  The kernel of the action of Out(P) on its layers
##  V_i/V_{i-1} is a 3-group.  (An automorphism acting trivially on every
##  layer acts unipotently on V, so some 3-power of it acts trivially on V,
##  and the automorphisms of P acting trivially on P/Phi(P) form a 3-group
##  (Burnside).)
##
##  The flag of fixed points of R (V_1 = C_V(R), V_i/V_{i-1} = C_{V/V_{i-1}}(R))
##  is Out(P)-invariant since R is normal in Out(P), and R acts trivially on
##  its layers.  So the kernel of the action psi on its layers is a normal
##  3-subgroup of Out(P) containing R, i.e. it is R, and psi maps Out(P)/R
##  isomorphically onto a group of block-diagonal matrices over GF(3).
##
##  FS38_LayerClosures (../order38/scripts/layer_closures.g) uses only the
##  two layers Z(P)Phi(P)/Phi(P) and V/(Z(P)Phi(P)/Phi(P)); it gives up when
##  R acts non-trivially on them, as for the candidates 3^8 of several groups
##  of r4c4 (unit 4688, e.g. r4c4.14062291: the image of Out(P) on the two
##  layers has order 1213056, |Out(P)/R| = 44928), and the package's
##  FS_CyclicClosures then works in the factor group Out(P)/R as given by
##  NaturalHomomorphismByNormalSubgroup, in which the descent did not finish
##  within two hours or 4 GB.  Here the t-closures of psi(t) are found by the
##  package's descent (FS_ClosuresDescent) in the matrix group psi(Out(P)),
##  and lifted through R by FS_LiftClosures with psi in place of the natural
##  homomorphism (it only needs a homomorphism with kernel R).
##
##  Lift by elements (23 November 2026, FS39_FLAG_CONJ, see FS39_FlagLift):
##  when |R : C_R(Dt)| is huge (r5c4.189: 3^15 cosets for each of two
##  conjugates of t) and C_R(Dt) small, the complements are found from the
##  elements of the coset n0 C_R(Dt) over psi(t) instead of the cosets
##  (validation/flag_closures/results.txt: the same closures on 17 candidates;
##  r5c4.189 in 53 s instead of 65 minutes).
##
##  Returns fail when the conditions do not hold (then the other methods are
##  used as before).
##
# switches: FS39_USE_FLAG (used by FS39_Stage2Candidates, scripts/tables27.g) and FS39_FLAG_DEBUG
# (switched on by default on 22 November 2026, after the checks of validation/flag_closures/results.txt:
# 26 of 26 candidates with the same t-closures as the package's FS_CyclicClosures)
if not IsBound( FS39_USE_FLAG ) then FS39_USE_FLAG := true; fi;
if not IsBound( FS39_FLAG_DEBUG ) then FS39_FLAG_DEBUG := false; fi;
# the lift by elements (FS39_FlagLift, 23 November 2026): used when the coset method would test more
# than FS39_FLAG_CONJ_MINCOSETS cosets and C = C_R(Dt) has at most FS39_FLAG_CONJ_MAXC elements
if not IsBound( FS39_FLAG_CONJ ) then FS39_FLAG_CONJ := true; fi;   # (on since 23 November 2026, about 23:45 UTC: validation/flag_closures/conj_run1.out)
if not IsBound( FS39_FLAG_CONJ_MINCOSETS ) then FS39_FLAG_CONJ_MINCOSETS := 20000; fi;
if not IsBound( FS39_FLAG_CONJ_MAXC ) then FS39_FLAG_CONJ_MAXC := 100000; fi;
if not IsBound( FS39_FLAG_CONJ_MAXORBIT ) then FS39_FLAG_CONJ_MAXORBIT := 2000000; fi;
# (29 November 2026) the breadth-first classes of the lift by elements are also bounded by memory: at most
# FS39_FLAG_CLASS_MAXBYTES bytes of elements.  For the class of order 3^8 of r6c3.83518, t lies in Out(P) of
# degree 26244 to 77760 (78 KB per element at degree 38880), its class under R (|R| = 3^16) has up to
# |R : C_R(t)| elements, and the search filled 6 GB.  When the one class of t (FS39_FLAG_ONECLASS) exceeds
# the bound, the R-conjugacy tests are made in the pc image of <R, t> instead (the route of FS39_FLAG_PCCONJ);
# both give the same complements.
# The default is a third of the memory limit of the process (-o; 1 GB for the 3 GB of a Stage 2 worker,
# 4 GB at -o 12g), or 1 GB if the limit cannot be read.
FS39_FlagMemoryLimit := function()
    local o, u, n;
    if not IsBound( GAPInfo.CommandLineOptions.o ) or not IsString( GAPInfo.CommandLineOptions.o ) then return fail; fi;
    o := LowercaseString( GAPInfo.CommandLineOptions.o );
    if Length( o ) = 0 then return fail; fi;
    u := o[ Length( o ) ];
    if u in "kmgt" then n := Int( o{[ 1 .. Length( o ) - 1 ]} ); else n := Int( o ); u := ' '; fi;
    if n = fail then return fail; fi;
    if u = 'k' then return n * 2^10; elif u = 'm' then return n * 2^20; elif u = 'g' then return n * 2^30; elif u = 't' then return n * 2^40; fi;
    return n;
end;
if not IsBound( FS39_FLAG_CLASS_MAXBYTES ) then
    FS39_FLAG_CLASS_MAXBYTES := FS39_FlagMemoryLimit();
    if FS39_FLAG_CLASS_MAXBYTES = fail then FS39_FLAG_CLASS_MAXBYTES := 10^9; else FS39_FLAG_CLASS_MAXBYTES := Int( FS39_FLAG_CLASS_MAXBYTES / 3 ); fi;
fi;
# the R-conjugacy test of the lift by elements in a pc image of <R, t> (a 3-group) instead of the
# breadth-first class of t_j in R or RepresentativeAction in R (24 November 2026; r3c5.115604:
# |R| = 3^20, 36 conjugates t_j, the classes too large for the breadth-first search)
if not IsBound( FS39_FLAG_PCCONJ ) then FS39_FLAG_PCCONJ := false; fi;
# (29 November 2026) In the pc image, R-conjugacy of t and m (t outside R, Q = R<t>, R normal in Q) is decided as
# Q-conjugacy: t^Q = t^R, since t^(t^k r) = t^r.  RepresentativeAction( Q, t, m ) uses the method for solvable groups
# (both elements lie in Q), and for t^v = m with v in t^k R the element t^-k v of R conjugates t to m as well.
# RepresentativeAction( R, t, m ) with t outside R falls back to the orbit of t under R, up to |R : C_R(t)| elements
# for every pair: r6c3.83518 (|R| = 3^16, a class of up to 531441 elements, 8 x 81 pairs) spent hours there.
if not IsBound( FS39_FLAG_PC_QCONJ ) then FS39_FLAG_PC_QCONJ := true; fi;
FS39_RConjInQ := function( Qpc, Rpc, tpc, mpc )
    local v, k;
    v := RepresentativeAction( Qpc, tpc, mpc, OnPoints );
    if v = fail then return fail; fi;
    for k in [ 0 .. Order( tpc ) - 1 ] do
        if tpc^-k * v in Rpc then return tpc^-k * v; fi;
    od;
    Error( "FS39_RConjInQ: no element of R in the coset" );
end;
# one breadth-first class of t under R for the whole lift (all Kbar and all t_j): the class of
# t_j = t^(a_j) under R is the class of t conjugated by a_j, as R is normal (24 November 2026)
# (on since 24 November 2026, about 09:00 UTC: the same closures as one class per t_j for all 17
# candidates of validation/flag_closures/oneclass_run1.out, and r3c5.115604 in 260 s instead of 6323 s)
if not IsBound( FS39_FLAG_ONECLASS ) then FS39_FLAG_ONECLASS := true; fi;
# FS38_LayerClosures (../order38/scripts/layer_closures.g) lifts the closures of the layers with
# FS39_FlagLift instead of the package's FS_LiftClosures (24 November 2026; r4c4.141158 from helper
# B: 1092 s in FS_LiftClosures, |O_3(Out(P))| = 3^19, 38 s with FS39_FlagLift).  On by default since
# about 13:15 UTC on 24 November 2026: the same closures for all 21 candidates of
# validation/flag_closures/layer_run1.out (20 groups).
if not IsBound( FS39_LAYER_FLAGLIFT ) then FS39_LAYER_FLAGLIFT := true; fi;
# The closures of psi(t) in the image from the tables of ../order38/scripts/cyclic_closures.g
# (CC_ClosuresGL) instead of the descent, when t acts non-trivially on one layer only, of dimension
# d in [2..4], the image projects onto GL(d,3) on that layer and contains SL(d,3) on it (29 November
# 2026; r6c3.52932: 97 s of descent in the image GL(4,3) x GL(1,3)^2 for one candidate).  Then every
# conjugate of psi(t) lies in that block, the closures are those of its block in GL(d,3), and
# C_image(psi(t)) acts on them through C_GL(d,3)(t_block).  FS39_FLAG_TABLES_CHECK computes both and
# compares them up to conjugation under the centraliser (the closures of the descent are used, and a
# difference stops the group with an error).  The check is on by default from 29 November 2026, about
# 02:25 UTC, for the Stage 2 runs of this session (the same closures so far for r6c3.52932 (twice),
# r3c5.115605 and r3c5.104660: validation/flag_closures/tables_*.txt); FS39_FLAG_TABLES stays off
# until enough cases agree.
# From 29 November 2026, about 04:05 UTC, the table route is on (FS39_FLAG_TABLES), and the check
# compares it with the descent only for images of order at most FS39_FLAG_TABLES_CHECK_MAX (larger ones,
# such as GL(5,3) x GL(1,3)^2 for r6c3.50980, kept the descent busy for more than 45 minutes).
if not IsBound( FS39_FLAG_TABLES ) then FS39_FLAG_TABLES := true; fi;
if not IsBound( FS39_FLAG_TABLES_CHECK ) then FS39_FLAG_TABLES_CHECK := true; fi;
if not IsBound( FS39_FLAG_TABLES_CHECK_MAX ) then FS39_FLAG_TABLES_CHECK_MAX := 10^8; fi;
if not IsBound( FS39_FlagTableLog ) then FS39_FlagTableLog := []; fi;
# (9 December 2026) The check once per signature: with FS39_FLAG_CHECK_ONCE (on by default from about
# 07:30 UTC on 9 December 2026) the comparison with the descent is made only for the first closures of
# each signature (the dimensions of the layers, |image|, the order of psi(t) and the orders of the
# table or product closures) in a GAP process; later closures with the same signature use the table or
# product closures without the descent.  The check had passed 353 times (logs/, no difference since
# the fixes of 29 November 2026), and for the q425 groups of r4c3 it took about 137 of the 143 s of the
# closures of their class of order 3^8 (validation/flag_check_once/README.md).  FS39_FLAG_CHECK_ONCE :=
# false before reading this file restores the check for every closure.
if not IsBound( FS39_FLAG_CHECK_ONCE ) then FS39_FLAG_CHECK_ONCE := true; fi;
if not IsBound( FS39_FlagCheckedSignatures ) then FS39_FlagCheckedSignatures := []; fi;
FS39_FlagCheckSignature := function( dims, Gm, x, Kbars )
    return Concatenation( String( dims ), ";", String( Size( Gm ) ), ";", String( Order( x ) ), ";",
                          String( SortedList( List( Kbars, Size ) ) ) );
end;
# Two extensions (29 November 2026), off until validated:
# FS39_FLAG_TRANSVECTION: in FS39_FlagTableClosures, a block of t which is a transvection, of any
#   dimension d >= 2, has the two closures <t> and SL(2,3) + 1^(d-2) up to C_GL(d,3)(t) (the lemma of
#   scripts/transvection.g, which does not use that V is a whole elementary abelian group; the tables
#   of GL(d,3), d = 2 .. 5, agree: data/cc_cache_gl234.g and validation/flag_closures/tables_run1.txt);
# FS39_FLAG_ABELIAN: FS39_FlagClosures also for abelian P which are not elementary abelian (the lemma
#   on the layers holds for every p-group; for P = C9 x 3^6 of r6c3.49862 the package's descent in
#   Out(P)/O_3 = GL(1,3) x GL(6,3) is beyond its bound).
# (FS39_FLAG_TRANSVECTION on from 29 November 2026, about 04:05 UTC: the tables of GL(d,3), d = 2 .. 6,
# give the same two closures for a transvection, validation/flag_closures/tables_run1.txt)
if not IsBound( FS39_FLAG_TRANSVECTION ) then FS39_FLAG_TRANSVECTION := true; fi;
# (FS39_FLAG_ABELIAN on from 29 November 2026, about 04:05 UTC: the same closures of Out(P) as the
# package's method for the 5 abelian, not elementary abelian candidates of index 3 of r3c5.27537 (2),
# r4c5.74 and r3c5.17668 (2), validation/flag_closures/abelian_run1.txt)
if not IsBound( FS39_FLAG_ABELIAN ) then FS39_FLAG_ABELIAN := true; fi;
# (29 November 2026) The table route also for a block of dimension 5, when the closures of GL(5,3) for the Jordan type
# of the block are in the cache (data/cc_cache_gl5.g, the four Jordan types of order 3, made for r6c3.52310), so that
# CC_ClosuresGL needs no computation.  The lemma of the table route does not depend on d.  r6c3.52915: a class of
# order 3^8 with the flag [5,1,1] and image GL(5,3) x GL(1,3)^2 of order 951132948480, where the table route stopped
# at d > 4 and the descent in the image took more than 45 minutes (as for r6c3.50980).
if not IsBound( FS39_FLAG_TABLES5 ) then FS39_FLAG_TABLES5 := true; fi;
# (29 November 2026) After the flag lift the conjugates under C_Out(P)(t) are removed only among the lifts of the same
# closure of the image (FS39_FlagLiftOrigin, set by FS39_FlagLift): r6c3.52915 had two closures of order 39 from two
# non-conjugate closures of the image, and FS_DedupConjugates spent a long time proving them not conjugate.
if not IsBound( FS39_FLAG_DEDUP_ORIGIN ) then FS39_FLAG_DEDUP_ORIGIN := true; fi;
FS39_FlagLiftOrigin := fail;
FS39_HaveCacheGL5 := function( xk )
    return IsBound( CC ) and IsRecord( CC ) and IsBound( CC.cache )
           and IsBound( CC.cache.( Concatenation( "c5_3_", String( CC_JordanType( ImmutableMatrix( GF( 3 ), xk ) ) ), "_false" ) ) );
end;

# the closures of the block-diagonal x in Gm from the GL(d,3) tables, or fail when the conditions do
# not hold (dims, starts: the layers; n = Sum( dims ))
FS39_FlagTableClosures := function( Gm, x, dims, starts, n )
    local F, nontriv, k, s, e, d, blk, proj, emb, SLgens, res, Kgens, K, xk, istr, A, w, vv, Cb, B, a, b;
    if not IsBound( CC_ClosuresGL ) then return fail; fi;
    F := GF( 3 );
    blk := function( m, k ) return m{[ starts[k] .. starts[k] + dims[k] - 1 ]}{[ starts[k] .. starts[k] + dims[k] - 1 ]}; end;
    nontriv := Filtered( [ 1 .. Length( dims ) ], k -> not IsOne( blk( x, k ) ) );
    if Length( nontriv ) <> 1 then return fail; fi;
    k := nontriv[1]; d := dims[k]; s := starts[k]; e := s + d - 1;
    xk := blk( x, k );
    istr := RankMat( xk - IdentityMat( d, F ) ) = 1;
    if d < 2 or ( d > 4 and not ( FS39_FLAG_TRANSVECTION and istr ) and not ( d = 5 and FS39_FLAG_TABLES5 and FS39_HaveCacheGL5( xk ) ) ) then return fail; fi;
    proj := Group( List( GeneratorsOfGroup( Gm ), m -> blk( m, k ) ), IdentityMat( d, F ) );
    if Size( proj ) <> Size( GL( d, 3 ) ) then return fail; fi;
    emb := function( m ) local r; r := MutableCopyMat( IdentityMat( n, F ) ); r{[ s .. e ]}{[ s .. e ]} := m; return ImmutableMatrix( F, r ); end;
    SLgens := List( GeneratorsOfGroup( SL( d, 3 ) ), emb );
    if not ForAll( SLgens, m -> m in Gm ) then return fail; fi;
    if FS39_FLAG_TRANSVECTION and istr then
        # the lemma of scripts/transvection.g: <t> and SL(2,3) on <w, w(t-1)> + 1 on a complement in
        # C(t) (row convention, as there)
        A := xk - IdentityMat( d, F );
        w := First( IdentityMat( d, F ), v -> not IsZero( v * A ) );
        vv := w * A;
        Cb := BaseSteinitzVectors( NullspaceMat( A ), [ vv ] ).factorspace;
        B := ImmutableMatrix( F, Concatenation( [ w, vv ], Cb ) );
        a := MutableCopyMat( IdentityMat( d, F ) ); a[1][2] := One( F );
        b := MutableCopyMat( IdentityMat( d, F ) ); b[2][1] := One( F );
        a := B^-1 * a * B; b := B^-1 * b * B;
        if a <> xk then Error( "FS39_FlagTableClosures: wrong basis for the transvection" ); fi;
        res := [ Group( [ emb( xk ) ], IdentityMat( n, F ) ), Group( [ emb( a ), emb( b ) ], IdentityMat( n, F ) ) ];
        if Size( res[2] ) <> 24 then Error( "FS39_FlagTableClosures: the transvection closure is not SL(2,3)" ); fi;
        return res;
    fi;
    res := [];
    for Kgens in CC_ClosuresGL( d, 3, xk ) do
        K := Group( List( Kgens, emb ), IdentityMat( n, F ) );
        if not x in K then Error( "FS39_FlagTableClosures: x is not in a closure" ); fi;
        Add( res, K );
    od;
    return res;
end;
# The closures of x in Gm when x is non-trivial on exactly two blocks and Gm is the direct product of
# its projections G1, G2 onto these blocks and of its projection onto the other blocks (29 November
# 2026; r6c3.51017: flag [3,4], Gm = GL(3,3) x GSp(4,3) of order 1164533760, the descent in Gm had
# not finished after 30 minutes).  All conjugates of x lie in G1 x G2 (x is trivial on the other
# blocks), and C_Gm(x) acts there as C_G1(x1) x C_G2(x2).  A t-closure K of x has projections K1, K2,
# t-closures of x1 in G1 and x2 in G2 (computed by the descent in the small groups G1, G2), and is
# the fibre product of K1 and K2 over an isomorphism K1/N1 -> K2/N2 mapping x1 N1 to x2 N2, with N1,
# N2 normal subgroups of order prime to 3 (since |K|_3 = 3); the isomorphisms are taken up to the
# automorphisms induced by N_{C_Gi(xi)}(Ki, Ni), as in CC_ProductClosures of cyclic_closures.g, and
# only fibre products generated by the conjugates of x are kept.  On from 29 November 2026, about
# 05:30 UTC (FS39_FLAG_PRODUCT): the same closures as the descent for r3c5.115629 and r3c5.115604 (5
# closures of orders 3, 24, 24, 24, 192 each; validation/flag_closures/product_run1.txt), and
# r6c3.51017 in 13 s; the check against the descent continues for images of order at most
# FS39_FLAG_TABLES_CHECK_MAX.
# (30 November 2026) Two corrections, after r3c4.1611815 (helper A: flag [2,4], image of order 221184, the direct
# product of its projections onto the two layers, 15 product closures against 12 of the descent; validation/flag_closures/product_fix/README.md):
# the normal subgroups N1, N2 are taken up to N_C1(K1)- and N_C2(K2)-conjugacy (the 15 contained conjugates:
# 384 three times, 192 twice), and the isomorphisms up to the double cosets A1 g A2 instead of A2 g A1.  The second
# never lost a closure: the two blocks have dimensions d1 + d2 <= 7 (P is not elementary abelian, |P| <= 3^8), so
# one has dimension at most 3, and for every closure of GL(2,3) and GL(3,3) and every quotient by a normal
# 3'-subgroup the stabiliser of the image of t in its automorphism group is abelian (stab_check.out there), so
# that the two kinds of double cosets coincide.  The earlier product closures were complete, with duplicates.
if not IsBound( FS39_FLAG_PRODUCT ) then FS39_FLAG_PRODUCT := true; fi;
FS39_FlagProductClosures := function( Gm, x, dims, starts, n )
    local F, idx, nontriv, i1, i2, irest, gens, G1, G2, Gr, sr, x1, x2, closuresIn, L1, L2, C1, C2, res, emb,
          K1, K2, N1s, N2s, N1, N2, nat1, nat2, Q1, Q2, th0, tb1, tb2, s, Aut1, al, St, induced, A1, A2, dcs, d,
          th, kg, g, img, lift, K, st, NC1, NC2, orbitReps;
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
    # one subgroup per orbit of NC (normalising K) on a list of normal subgroups of K
    orbitReps := function( NC, list )
        local reps, N;
        reps := [];
        for N in list do
            if not ForAny( reps, M -> Size( M ) = Size( N ) and RepresentativeAction( NC, M, N ) <> fail ) then Add( reps, N ); fi;
        od;
        return reps;
    end;
    res := [];
    for K1 in L1 do
        NC1 := Normalizer( C1, K1 );
        # (30 November 2026) one N1 per N_C1(K1)-orbit, one N2 per N_C2(K2)-orbit: conjugating by (c1, c2) in
        # N_C1(K1) x N_C2(K2) <= C_Gm(x) maps the fibre product for (N1, N2, th) to one for (N1^c1, N2^c2, .)
        N1s := orbitReps( NC1, Filtered( NormalSubgroups( K1 ), N -> Size( N ) mod 3 <> 0 ) );
        for K2 in L2 do
            NC2 := Normalizer( C2, K2 );
            N2s := orbitReps( NC2, Filtered( NormalSubgroups( K2 ), N -> Size( N ) mod 3 <> 0 ) );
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
                    A1 := Subgroup( Aut1, induced( Q1, nat1, GeneratorsOfGroup( K1 ), Normalizer( NC1, N1 ) ) );
                    A2 := induced( Q2, nat2, GeneratorsOfGroup( K2 ), Normalizer( NC2, N2 ) );
                    A2 := Subgroup( Aut1, List( A2, b -> th0 * b * InverseGeneralMapping( th0 ) ) );
                    # (30 November 2026) conjugation by (c1, c2) turns th = be * th0 (be in St, first be, then th0) into
                    # g1^-1 * th * g2 = (g1^-1 * be * (th0 * g2 * th0^-1)) * th0, with g1, g2 the automorphisms induced
                    # by c1, c2: so be runs over the double cosets A1 be A2, and DoubleCosetRepsAndSizes( G, U, V ) gives
                    # the double cosets U g V (before: ( St, A2, A1 ), the double cosets A2 g A1, which can give two
                    # conjugate fibre products and miss others)
                    dcs := DoubleCosetRepsAndSizes( St, A1, A2 );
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

# the closures of GL(n,3), n = 2, 3, 4, for every Jordan type of order 3, computed in advance by
# scripts/make_cc_cache.g (the records CC_ClosuresGL stores in CC.cache), instead of about 10 s per
# Stage 2 process for GL(4,3)
if IsBound( CC ) and IsRecord( CC ) and IsBound( CC.cache ) and IsExistingFile( FS39_Path( "data/cc_cache_gl234.g" ) ) then
    Read( FS39_Path( "data/cc_cache_gl234.g" ) );
fi;
# and of GL(5,3) (29 November 2026, scripts/make_cc_cache5.g, 2.5 minutes for the four types; for
# CC_ProductClosures in the class of r6c3.52310 with Out(P)/O_3 = GL(5,3) x GL(2,3))
if IsBound( CC ) and IsRecord( CC ) and IsBound( CC.cache ) and IsExistingFile( FS39_Path( "data/cc_cache_gl5.g" ) ) then
    Read( FS39_Path( "data/cc_cache_gl5.g" ) );
fi;

#############################################################################
##
##  FS39_FlagLift( <G>, <R>, <psi>, <Kbars>, <t> )
##
##  The closures K of t in G (K meets R = O_3(G) trivially, KR/R = Kbar for
##  some Kbar in Kbars, t in K), like FS_LiftClosures( G, R, psi, Kbars, t )
##  of the package (psi: G -> G/R with kernel R), up to conjugation under
##  C_G(t), for the closures Kbar = D <x> with D = O_3'(Kbar) <> 1 and
##  |Kbar| = 3 |D|; the other Kbar are passed to FS_LiftClosures.
##
##  As in FS_ClosuresOverKbarDirect (package, closures.gi): a complement K
##  containing the conjugate t_j = t^(a_j) of t (the a_j as in
##  FS_LiftClosures) meets the preimage OD of D in a complement of R in OD;
##  these are the conjugates Dt^r, r in a transversal of C = C_R(Dt) =
##  N_R(Dt) in R, of a Hall subgroup Dt (Schur-Zassenhaus), and K = Dt^r <t_j>
##  with t_j normalizing Dt^r, i.e. t_j^(r^-1) in N = N_OK(Dt).  The package
##  forms K for every such coset C r and dedups at the end; when there are
##  thousands of them (r4c4.14062291: |R : C| = 6561 and 8 conjugates t_j),
##  the subgroups of G, a permutation group of degree 78732, filled 7 GB.
##  Here C_R(t_j) acts on the cosets C r by right multiplication; it keeps
##  the condition (t_j^((rc)^-1) = t_j^(r^-1) for c in C_R(t_j)) and maps
##  Dt^r <t_j> to its conjugate under c.  So every coset is tested (|R : C|
##  membership tests, as in the package, with the same bound
##  FS_Options.liftDirectBound), but when one passes its whole orbit is
##  marked, and one complement is formed per orbit: up to C_R(t_j)-conjugacy
##  (inside C_G(t) after conjugating back) these are all of them.
##
FS39_FlagLift := function( G, R, psi, Kbars, t )
    local p, Gm, x, A, CA, tr, aj, reps, res, other, Kbar, Ds, D, OK, OD, primes, Dt, N, C, trRC, j, CRt, act, o, r, K, covered, i, n0, orbs, u, orb, conj, dict, rgens, big, g, y, k,
          Q, isoQ, Rpc, tpc, m, u0, cls, maxorb, usepc, Qpc, ki, origin;
    p := 3;
    Gm := Range( psi );
    x := ImageElm( psi, t );
    A := PreImage( psi, Centralizer( Gm, x ) );
    CA := Centralizer( A, t );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    aj := List( tr, a -> a );
    reps := List( aj, a -> t^a );
    # the largest class kept by the breadth-first searches (FS39_FLAG_CLASS_MAXBYTES)
    maxorb := Minimum( FS39_FLAG_CONJ_MAXORBIT, Int( FS39_FLAG_CLASS_MAXBYTES / ( MemoryUsage( t ) + 64 ) ) );
    usepc := FS39_FLAG_PCCONJ;
    if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
        Print( "#FLAG lift: |A| = ", Size( A ), ", |C_A(t)| = ", Size( CA ), ", ", Length( reps ), " conjugates t_j, |R| = ", Size( R ), "\n" );
    fi;
    res := []; other := []; origin := [];
    Q := fail; cls := fail;
    for ki in [ 1 .. Length( Kbars ) ] do
        Kbar := Kbars[ki];
        if Size( Kbar ) = p then continue; fi;
        Ds := Filtered( NormalSubgroups( Kbar ), X -> Size( X ) mod p <> 0 );
        D := Ds[ PositionMaximum( List( Ds, Size ) ) ];
        if Size( D ) = 1 or Size( Kbar ) <> Size( D ) * p then Add( other, [ Kbar, ki ] ); continue; fi;
        OK := PreImage( psi, Kbar );
        OD := PreImage( psi, D );
        primes := PrimeDivisors( Size( D ) );
        if Length( primes ) = 1 then Dt := SylowSubgroup( OD, primes[1] ); else Dt := HallSubgroup( OD, primes ); fi;
        if Dt = fail or Size( Dt ) <> Size( D ) then Error( "FS39_FlagLift: no complement of R over O_3'(Kbar)" ); fi;
        N := Normalizer( OK, Dt );
        C := Intersection( N, R );
        if Size( N ) / Size( C ) <> Size( Kbar ) then Error( "FS39_FlagLift: |N_OK(Dt) : C_R(Dt)| <> |Kbar|" ); fi;
        if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
            Print( "#FLAG lift: Kbar of order ", Size( Kbar ), ", |D| = ", Size( D ), ", |R : C_R(Dt)| = ", Index( R, C ), ", bound ", FS_Options.liftDirectBound, "\n" );
        fi;
        if FS39_FLAG_CONJ and Index( R, C ) * Length( reps ) > FS39_FLAG_CONJ_MINCOSETS and Size( C ) <= FS39_FLAG_CONJ_MAXC then
            # the same complements through the elements instead of the cosets: a coset C r passes iff
            # n = t_j^(r^-1) lies in N; such n lie in the coset n0 C of C in N mapping to psi(t_j) = x,
            # and two of them belong to the same C_R(t_j)-orbit of cosets iff they are conjugate under C.
            # So: the orbits of C on n0 C (conjugation), and for a representative n the test whether
            # n = t_j^u with u in R; then Dt^(u^-1) <t_j> = ( Dt <n> )^(u^-1) is the complement of that
            # orbit.  |C| elements instead of |R : C| cosets (r5c4.189: 3^6 against 3^15).
            n0 := First( RightTransversal( N, C ), y -> ImageElm( psi, y ) = x );
            if n0 = fail then Error( "FS39_FlagLift: no element of N_OK(Dt) over psi(t)" ); fi;
            orbs := Orbits( C, List( AsList( C ), c -> n0 * c ), OnPoints );
            if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                Print( "#FLAG lift by elements: |C| = ", Size( C ), ", ", Length( orbs ), " C-orbits on n0 C\n" );
            fi;
            if FS39_FLAG_PCCONJ and Q = fail then
                # <R, t> is a 3-group (R = O_3(G) is normal, t has order 3): its pc image, where
                # RepresentativeAction works down a pc series; the conjugates t_j = t^(a_j) are
                # treated through n^(a_j^-1), as R^(a_j) = R
                Q := ClosureGroup( R, t ); isoQ := IsomorphismPcGroup( Q ); Qpc := Image( isoQ );
                Rpc := Image( isoQ, R ); tpc := ImageElm( isoQ, t );
                if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                    Print( "#FLAG lift by elements: pc image of <R, t> of order ", Size( Q ), "\n" );
                fi;
            fi;
            if FS39_FLAG_ONECLASS and cls = fail then
                # the class of t under R (breadth first), once, with a Schreier vector (the parent
                # and the generator of each member) instead of a conjugating element per member
                rgens := GeneratorsOfGroup( R );
                cls := rec( orb := [ t ], parent := [ 0 ], gen := [ 0 ], dict := NewDictionary( t, true ), big := false );
                AddDictionary( cls.dict, t, 1 );
                i := 1;
                while i <= Length( cls.orb ) and not cls.big do
                    for k in [ 1 .. Length( rgens ) ] do
                        y := cls.orb[i]^rgens[k];
                        if LookupDictionary( cls.dict, y ) = fail then
                            Add( cls.orb, y ); Add( cls.parent, i ); Add( cls.gen, k ); AddDictionary( cls.dict, y, Length( cls.orb ) );
                        fi;
                    od;
                    if Length( cls.orb ) > maxorb then cls.big := true; fi;
                    i := i + 1;
                od;
                # the conjugating element of member k: t^(conj(k)) = orb[k]
                cls.conj := function( k )
                    local path, u, g;
                    path := [];
                    while k > 1 do Add( path, cls.gen[k] ); k := cls.parent[k]; od;
                    u := One( R );
                    for g in Reversed( path ) do u := u * rgens[g]; od;
                    return u;
                end;
                if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                    Print( "#FLAG lift by elements: class of t under R: ", Length( cls.orb ), " elements (too large: ", cls.big, ")\n" );
                fi;
                # a class above the bound: its elements are not kept, and the tests go to the pc image
                if cls.big then cls.orb := []; cls.parent := []; cls.gen := []; cls.dict := fail; fi;
            fi;
            if FS39_FLAG_ONECLASS and cls.big and not usepc then
                usepc := true;
                Info( InfoFusionSystems, 2, "FS39_FlagLift: the class of t under R has more than ", maxorb, " elements; R-conjugacy in the pc image of <R, t>" );
            fi;
            if usepc and Q = fail then
                Q := ClosureGroup( R, t ); isoQ := IsomorphismPcGroup( Q ); Qpc := Image( isoQ );
                Rpc := Image( isoQ, R ); tpc := ImageElm( isoQ, t );
                if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                    Print( "#FLAG lift by elements: pc image of <R, t> of order ", Size( Q ), " (after the class)\n" );
                fi;
            fi;
            for j in [ 1 .. Length( reps ) ] do
                if FS39_FLAG_ONECLASS and not cls.big then
                    # n = o[1] is R-conjugate to t_j = t^(a_j) iff m = n^(a_j^-1) is in the class of t;
                    # if t^c = m (c = cls.conj[k] in R), then t_j^(c^(a_j)) = n
                    for o in orbs do
                        m := o[1]^( aj[j]^-1 );
                        k := LookupDictionary( cls.dict, m );
                        if k = fail then continue; fi;
                        u := cls.conj( k )^aj[j];
                        if reps[j]^u <> o[1] then Error( "FS39_FlagLift: wrong conjugating element (one class)" ); fi;
                        K := ( ClosureGroup( Dt, o[1] )^( u^-1 ) )^( aj[j]^-1 );
                        if not t in K then Error( "FS39_FlagLift: t not in the lifted closure (elements, one class)" ); fi;
                        if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
                    od;
                    continue;
                fi;
                if usepc then
                    # n = o[1] is R-conjugate to t_j = t^(a_j) iff m = n^(a_j^-1) is R-conjugate to t
                    # (then m lies in Q); for t^(u0) = m, u = u0^(a_j) has t_j^u = n
                    for o in orbs do
                        m := o[1]^( aj[j]^-1 );
                        if not m in Q then continue; fi;
                        if FS39_FLAG_PC_QCONJ then
                            u0 := FS39_RConjInQ( Qpc, Rpc, tpc, ImageElm( isoQ, m ) );
                        else
                            u0 := RepresentativeAction( Rpc, tpc, ImageElm( isoQ, m ), OnPoints );
                        fi;
                        if u0 = fail then continue; fi;
                        u := PreImagesRepresentative( isoQ, u0 )^aj[j];
                        if reps[j]^u <> o[1] then Error( "FS39_FlagLift: wrong conjugating element (pc)" ); fi;
                        K := ( ClosureGroup( Dt, o[1] )^( u^-1 ) )^( aj[j]^-1 );
                        if not t in K then Error( "FS39_FlagLift: t not in the lifted closure (elements, pc)" ); fi;
                        if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
                    od;
                    continue;
                fi;
                # the class of t_j under R, with a conjugating element for each member (breadth first,
                # |R : C_R(t_j)| elements); then each test is a look-up.  If the class is larger than
                # FS39_FLAG_CONJ_MAXORBIT, RepresentativeAction is used instead.
                orb := [ reps[j] ]; conj := [ One( R ) ];
                dict := NewDictionary( reps[j], true ); AddDictionary( dict, reps[j], 1 );
                rgens := GeneratorsOfGroup( R ); i := 1; big := false;
                while i <= Length( orb ) and not big do
                    for g in rgens do
                        y := orb[i]^g;
                        if LookupDictionary( dict, y ) = fail then
                            Add( orb, y ); Add( conj, conj[i] * g ); AddDictionary( dict, y, Length( orb ) );
                        fi;
                    od;
                    if Length( orb ) > maxorb then big := true; fi;
                    i := i + 1;
                od;
                if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                    Print( "#FLAG lift by elements: class of t_", j, " under R: ", Length( orb ), " elements (too large: ", big, ")\n" );
                fi;
                for o in orbs do
                    if big then
                        u := RepresentativeAction( R, reps[j], o[1], OnPoints );
                    else
                        k := LookupDictionary( dict, o[1] );
                        if k = fail then u := fail; else u := conj[k]; fi;
                    fi;
                    if u = fail then continue; fi;
                    if reps[j]^u <> o[1] then Error( "FS39_FlagLift: wrong conjugating element" ); fi;
                    K := ( ClosureGroup( Dt, o[1] )^( u^-1 ) )^( aj[j]^-1 );
                    if not t in K then Error( "FS39_FlagLift: t not in the lifted closure (elements)" ); fi;
                    if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
                od;
            od;
            continue;
        fi;
        if Index( R, C ) * Length( reps ) > FS_Options.liftDirectBound then Add( other, [ Kbar, ki ] ); continue; fi;
        trRC := RightTransversal( R, C );
        act := function( i, c ) return PositionCanonical( trRC, trRC[i] * c ); end;
        for j in [ 1 .. Length( reps ) ] do
            # every coset C r is tested (as in the package), but when one passes, its whole
            # C_R(t_j)-orbit is marked, so that one complement is formed per orbit
            CRt := Centralizer( R, reps[j] );
            covered := BlistList( [ 1 .. Length( trRC ) ], [] );
            for i in [ 1 .. Length( trRC ) ] do
                if covered[i] then continue; fi;
                r := trRC[i];
                if not reps[j]^( r^-1 ) in N then continue; fi;
                for o in Orbit( CRt, i, act ) do covered[o] := true; od;
                K := ( ClosureGroup( Dt^r, reps[j] ) )^( aj[j]^-1 );
                if not t in K then Error( "FS39_FlagLift: t not in the lifted closure" ); fi;
                if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
            od;
        od;
    od;
    if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
        Print( "#FLAG lift: ", Length( res ), " complements by the coset method, ", Length( other ), " closures passed to FS_LiftClosures\n" );
    fi;
    # (the closures passed to the package one at a time, so that the origin of each lift is known)
    for o in other do
        K := FS_LiftClosures( G, R, psi, [ o[1] ], t );
        Append( res, K ); Append( origin, ListWithIdenticalEntries( Length( K ), o[2] ) );
    od;
    FS39_FlagLiftOrigin := origin;
    return res;
end;

# (progress lines with time and resident memory when FS39_FLAG_DEBUG is true)
FS39_FlagStep := function( t0, s )
    local st, l;
    if not ( IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG ) then return; fi;
    st := InputTextFile( "/proc/self/status" ); l := ReadAll( st ); CloseStream( st );
    st := Filtered( SplitString( l, "\n" ), l -> StartsWith( l, "VmRSS" ) );
    Print( "#FLAG ", s, " (", Runtime() - t0, " ms, ", st, ")\n" );
end;

FS39_FlagClosures := function( S, P )
    local t0, F, h, outd, Mbar, T, Tbar, tb, R, Phi0, nphi, V, pcgsV, n, matOf, Rmats, cur, flag, Bfull, Binv, X, nxt,
          B, dims, starts, k, blockOf, gens, imgs, Gm, psi, x, status, Kbars, cls, res, i, m, j, s, e;
    t0 := Runtime();
    if IsAbelian( P ) and ( not FS39_FLAG_ABELIAN or IsElementaryAbelian( P ) ) then return fail; fi;
    if Size( Normalizer( S, P ) ) / Size( P ) <> 3 then return fail; fi;
    F := GF( 3 );
    h := FS_AutHandle( P );
    outd := FS_OutData( P );
    Mbar := outd.Mbar;
    if FS_LatticeFeasible( Mbar, 3, 3 ) then return fail; fi;
    T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
    Tbar := Image( outd.q, T );
    if Size( Tbar ) <> 3 then return fail; fi;
    tb := First( GeneratorsOfGroup( Tbar ), g -> not IsOne( g ) );
    R := PCore( Mbar, 3 );
    FS39_FlagStep( t0, Concatenation( "PCore, ", String( Length( GeneratorsOfGroup( R ) ) ), " generators" ) );
    if tb in R then return rec( kind := "closures", closures := [ T ], extra := [] ); fi;
    # V = P/Phi(P) and the matrix of an element of Out(P) on V (rows: images of the basis vectors;
    # inner automorphisms act trivially on V)
    Phi0 := FrattiniSubgroup( P );
    nphi := NaturalHomomorphismByNormalSubgroup( P, Phi0 );
    V := Image( nphi );
    pcgsV := Pcgs( V );
    n := Length( pcgsV );
    matOf := function( xx )
        local aut;
        aut := h.from( PreImagesRepresentative( outd.q, xx ) );
        return ImmutableMatrix( F, List( pcgsV, v -> ExponentsOfPcElement( pcgsV,
                   ImageElm( nphi, ImagesRepresentative( aut, PreImagesRepresentative( nphi, v ) ) ) ) * One( F ) ) );
    end;
    # the fixed-point flag of R: V_{i+1} = { v : v (r - 1) in V_i for all generators r of R }
    Rmats := List( GeneratorsOfGroup( R ), r -> matOf( r ) - IdentityMat( n, F ) );
    FS39_FlagStep( t0, "matrices of R" );
    cur := [];
    flag := [];
    while Length( cur ) < n do
        if Length( cur ) = 0 then
            Bfull := IdentityMat( n, F );
        else
            Bfull := Concatenation( cur, BaseSteinitzVectors( IdentityMat( n, F ), cur ).factorspace );
        fi;
        Binv := Bfull^-1;
        # v (r - 1) in V_i iff the coordinates of v (r - 1) outside V_i vanish
        X := List( Rmats, A -> List( A * Binv, row -> row{[ Length( cur ) + 1 .. n ]} ) );
        X := List( [ 1 .. n ], i -> Concatenation( List( X, A -> A[i] ) ) );
        if Length( X[1] ) = 0 then nxt := IdentityMat( n, F ); else nxt := NullspaceMat( X ); fi;
        nxt := List( nxt, ShallowCopy ); TriangulizeMat( nxt );
        if Length( nxt ) <= Length( cur ) then Error( "FS39_FlagClosures: the fixed-point flag does not grow" ); fi;
        Add( flag, nxt );
        cur := nxt;
    od;
    # a basis adapted to the flag: V_1 first, then a complement of V_1 in V_2, ...
    B := ShallowCopy( flag[1] );
    dims := [ Length( flag[1] ) ];
    for i in [ 2 .. Length( flag ) ] do
        Append( B, BaseSteinitzVectors( flag[i], flag[i - 1] ).factorspace );
        Add( dims, Length( flag[i] ) - Length( flag[i - 1] ) );
    od;
    B := ImmutableMatrix( F, B );
    Binv := B^-1;
    FS39_FlagStep( t0, Concatenation( "flag of dimensions ", String( dims ) ) );
    starts := List( [ 1 .. Length( dims ) ], i -> Sum( dims{[ 1 .. i - 1 ]} ) + 1 );
    # the block-diagonal matrix of the action on the layers
    blockOf := function( xx )
        local mm, r;
        mm := B * matOf( xx ) * Binv;
        r := NullMat( n, n, F );
        for k in [ 1 .. Length( dims ) ] do
            s := starts[k]; e := starts[k] + dims[k] - 1;
            if not IsZero( mm{[ s .. e ]}{[ e + 1 .. n ]} ) then Error( "FS39_FlagClosures: the flag is not invariant" ); fi;
            r{[ s .. e ]}{[ s .. e ]} := mm{[ s .. e ]}{[ s .. e ]};
        od;
        return ImmutableMatrix( F, r );
    end;
    gens := GeneratorsOfGroup( Mbar );
    imgs := List( gens, blockOf );
    Gm := Group( imgs, IdentityMat( n, F ) );
    FS39_FlagStep( t0, Concatenation( "image of order ", String( Size( Gm ) ) ) );
    # the lemma: |psi(Out(P))| = |Out(P) : R|
    if Size( Gm ) * Size( R ) <> Size( Mbar ) then
        Info( InfoFusionSystems, 1, "FS39_FlagClosures: the action on the layers of the fixed-point flag has kernel larger than O_3 (",
              Size( Mbar ) / Size( Gm ), " vs ", Size( R ), ")" );
        return fail;
    fi;
    psi := GroupHomomorphismByImagesNC( Mbar, Gm, gens, imgs );
    SetKernelOfMultiplicativeGeneralMapping( psi, R );
    FS39_FlagStep( t0, "psi" );
    x := blockOf( tb );
    if ImageElm( psi, tb ) <> x then Error( "FS39_FlagClosures: psi(t) is not the matrix of t" ); fi;
    FS39_FlagStep( t0, "ImageElm( psi, t )" );
    Kbars := fail;
    if FS39_FLAG_TABLES or FS39_FLAG_TABLES_CHECK then
        Kbars := FS39_FlagTableClosures( Gm, x, dims, starts, n );
        FS39_FlagStep( t0, Concatenation( "table closures: ", String( Kbars <> fail ) ) );
    fi;
    if Kbars = fail and ( FS39_FLAG_PRODUCT or FS39_FLAG_TABLES_CHECK ) then
        Kbars := FS39_FlagProductClosures( Gm, x, dims, starts, n );
        FS39_FlagStep( t0, Concatenation( "product closures: ", String( Kbars <> fail ) ) );
        if Kbars <> fail and not FS39_FLAG_PRODUCT and Size( Gm ) > FS39_FLAG_TABLES_CHECK_MAX then Kbars := fail; fi;
    fi;
    if Kbars <> fail and FS39_FLAG_TABLES_CHECK and Size( Gm ) <= FS39_FLAG_TABLES_CHECK_MAX and FS39_FLAG_CHECK_ONCE
       and FS39_FlagCheckSignature( dims, Gm, x, Kbars ) in FS39_FlagCheckedSignatures then
        Info( InfoFusionSystems, 2, "FS39_FlagClosures: signature ", FS39_FlagCheckSignature( dims, Gm, x, Kbars ),
              " checked before in this process: the ", Length( Kbars ), " table or product closures are used without the descent" );
    elif Kbars = fail or ( FS39_FLAG_TABLES_CHECK and Size( Gm ) <= FS39_FLAG_TABLES_CHECK_MAX ) then
        status := rec( ok := true );
        m := FS_ClosuresDescent( FS_SubnormalClosure( Gm, Group( x ) ), x, Gm, status );
        if not status.ok and Kbars <> fail and FS39_FLAG_TABLES then
            # (check mode with the table route on: the descent is beyond its bound, the table closures
            # are used without the comparison)
            Info( InfoFusionSystems, 1, "FS39_FlagClosures: the descent in the image of order ", Size( Gm ), " failed; the table closures of orders ", List( Kbars, Size ), " are used unchecked" );
            m := Kbars;
        elif not status.ok then
            Info( InfoFusionSystems, 1, "FS39_FlagClosures: the descent in the image of order ", Size( Gm ), " failed" );
            return fail;
        else
            m := FS_DedupConjugates( m, Centralizer( Gm, x ) );
        fi;
        if Kbars <> fail and not IsIdenticalObj( m, Kbars ) then
            # the check: the same closures up to conjugation under C_Gm(x)
            j := Centralizer( Gm, x );
            if Length( m ) <> Length( Kbars ) or not ForAll( Kbars, K -> Number( m, L -> Size( L ) = Size( K ) and IsConjugate( j, L, K ) ) = 1 ) then
                Error( "FS39_FlagClosures: the table closures differ from the descent (", List( Kbars, Size ), " vs ", List( m, Size ), ")" );
            fi;
            Add( FS39_FlagTableLog, rec( dims := dims, orders := List( Kbars, Size ), same := true ) );
            AddSet( FS39_FlagCheckedSignatures, FS39_FlagCheckSignature( dims, Gm, x, Kbars ) );
            Info( InfoFusionSystems, 1, "FS39_FlagClosures: table closures checked against the descent: the same ", Length( m ), " closures of orders ", List( m, Size ) );
        fi;
        Kbars := m;
    fi;
    FS39_FlagStep( t0, Concatenation( "closures of the image of orders ", String( List( Kbars, Size ) ) ) );
    cls := FS39_FlagLift( Mbar, R, psi, Kbars, tb );
    FS39_FlagStep( t0, Concatenation( "lifted: ", String( Length( cls ) ) ) );
    j := Centralizer( Mbar, tb );
    FS39_FlagStep( t0, "centralizer of t in Out(P)" );
    if FS39_FLAG_DEDUP_ORIGIN and IsList( FS39_FlagLiftOrigin ) and Length( FS39_FlagLiftOrigin ) = Length( cls ) then
        # lifts of different closures of the image are not conjugate under C_Out(P)(t) (their images are not
        # conjugate under C_image(psi(t))), and <t> is the only closure of order 3: so the conjugates are removed
        # among the lifts of each closure of the image only
        m := [ Group( tb ) ];
        for k in Set( FS39_FlagLiftOrigin ) do
            Append( m, FS_DedupConjugates( cls{ Filtered( [ 1 .. Length( cls ) ], i -> FS39_FlagLiftOrigin[i] = k ) }, j ) );
        od;
        cls := m;
    else
        cls := FS_DedupConjugates( Concatenation( [ Group( tb ) ], cls ), j );
    fi;
    FS39_FlagStep( t0, "conjugates removed" );
    Info( InfoFusionSystems, 1, "FS39_FlagClosures: |Out(P)| = ", Size( Mbar ), ", |O_3| = ", Size( R ), ", layers of dimensions ", dims,
          ", |Out(P)/O_3| = ", Size( Gm ), ": ", Length( Kbars ), " closures of Out(P)/O_3 of orders ", List( Kbars, Size ), ", ",
          Length( cls ), " closures of Out(P) (", Runtime() - t0, " ms)" );
    res := rec( kind := "closures", closures := List( cls, K -> PreImage( outd.q, K ) ), extra := [] );
    return res;
end;
