#############################################################################
##
##  tests5.g      Additions to Stage 1a (../order76/scripts/reduce.g) for
##                the groups of order 5^7: FS76_FullTest is replaced by a
##                version with two more tests, both made before Aut(E) is
##                computed (which takes about half of the time of Stage 1a).
##
##  (N1) Candidates E which are not elementary abelian, with T = Out_S(E)
##  of order 25.  For an essential subgroup E the group Out_F(E) acts
##  faithfully on V = E/Phi(E) (the kernel of Aut(E) -> GL(V) is a 5-group
##  and O_5(Out_F(E)) = 1), its image H has the image of T as a Sylow
##  5-subgroup and a strongly 5-embedded subgroup, and |V| >= |T|^2 = 5^4.
##  Suppose that |E| = 5^5 (in a group S of order 5^7 this is forced), so
##  dim V = 4 and |Phi(E)| = 5.  By the Proposition of noncyclic_tables.g
##  the image of T is conjugate to the subgroup T of a row of the table of
##  GL_4(5), and H contains a subgroup Y isomorphic to SL_2(25) or L_2(25)
##  which is irreducible on V.  Then E is extraspecial of exponent 5:
##   - E is not abelian: otherwise E = C_25 x C_5^3 and Omega_1(E)/Phi(E)
##     is an invariant subspace of dimension 3;
##   - so E' = Phi(E) has order 5, the commutator defines an alternating
##     form on V, invariant under the perfect group Y, whose radical
##     Z(E)/Phi(E) is a proper Y-invariant subspace: Z(E) = Phi(E), E is
##     extraspecial;
##   - if E had exponent 25 then Omega_1(E) would have index 5 in E.
##  Moreover the image M of Aut(E) in GL(V) is irreducible and its order is
##  divisible by |L_2(25)| = 7800.
##
##  (N2) A finer chain of characteristic subgroups.  If an element of
##  N_S(E) \ E centralises all factors of a chain of characteristic
##  subgroups of E then Aut_S(E) meets O_5(Aut(E)) outside Inn(E), which is
##  the condition tested exactly by FS76_RadicalTestGL after the
##  computation of Aut(E).  FS76_FullTest tests it before with the chain
##  from FS76_CharList; here it is tested once more with a larger family of
##  characteristic subgroups (FS57_CharListRich).  This does not change the
##  result of Stage 1a, only the time: in a sample it rejects four of five
##  subgroups which reach this point.
##
##  (N3) Automorphisms of N_S(E).  Let E be essential in a saturated fusion
##  system F on S, T = Out_S(E), A = Out_F(E), K = O^{5'}(A) = <T^A>, and
##  let x be a 5'-element of Aut_F(E) whose image in A normalizes T.  Then x
##  normalizes Aut_S(E), so N_x = N_S(E), and as E is fully normalized (hence
##  receptive) x extends to an F-automorphism phi of N_S(E) (phi(E) = E
##  gives phi(N_S(E)) = N_S(E)); the order of phi is a multiple of that of
##  x.  So |Aut(N_S(E))| is divisible by the order of every such x:
##   - T of order 25: K contains SL_2(25) or L_2(25), whose torus N_K(T)/T
##     is cyclic of order 24 or 12, so 12 divides |Aut(N_S(E))|;
##   - T of order 5 and V = E/Phi(E) of dimension r: K acts on V as a
##     t-closure of GL_r(5) different from T, t the image of a generator of
##     T; if |N_K(T)| is even for every such closure of the Jordan type of t
##     (read off the tables gl<r>_c5_table.g; it is for all types with
##     r <= 4), then |Aut(N_S(E))| is even.
##  For E normal in S this is a condition on Aut(S).  The test is applied
##  before Aut(E) is computed.
##
FS57_CharListRich := function( X )
    local p, L, add, U, round, n, i, j, q, cnt, Q, Zq;
    p := FS76_P; n := Size( X );
    L := [];
    add := function( Y ) if Size( Y ) > 1 and Size( Y ) < n and not Y in L then Add( L, Y ); fi; end;
    for U in FS76_CharList( X ) do add( U ); od;
    add( Omega( X, p ) ); add( Agemo( X, p ) );
    for U in LowerCentralSeriesOfGroup( X ) do add( U ); od;
    for U in UpperCentralSeriesOfGroup( X ) do add( U ); od;
    for round in [ 1 .. 2 ] do
        for U in ShallowCopy( L ) do
            add( Centralizer( X, U ) ); add( Omega( U, p ) ); add( Agemo( U, p ) ); add( Center( U ) ); add( CommutatorSubgroup( U, X ) );
            add( FrattiniSubgroup( U ) ); add( DerivedSubgroup( U ) );
            # the preimages of Z(X/U) and Omega_1(Z(X/U))
            q := NaturalHomomorphismByNormalSubgroup( X, U );
            Zq := Center( Image( q ) );
            add( PreImage( q, Zq ) );
            add( PreImage( q, Omega( Zq, p ) ) );
        od;
    od;
    cnt := Length( L );
    for i in [ 1 .. cnt ] do for j in [ i + 1 .. cnt ] do add( Intersection( L[i], L[j] ) ); add( ClosureGroup( L[i], L[j] ) ); od; od;
    return L;
end;

# FS57_NKTEven[r]: the Jordan types (lists of block sizes) of GL_r(5) for
# which the table has a complete row and |N_K(T)| is even for all closures K
FS57_NKTEven := [];
FS57_ReadNKT := function()
    local n, f, name, r;
    for n in [ 2 .. 6 ] do
        FS57_NKTEven[n] := [];
        f := FS76_TablePath( Concatenation( "gl", String( n ), "_c5_table.g" ) );
        if not IsExistingFile( f ) then continue; fi;
        Read( f );
        name := Concatenation( "GLTABLE_C5_", String( n ) );
        for r in ValueGlobal( name ) do
            if Length( r.incomplete ) = 0 and ForAll( r.closures, c -> c.NKT mod 2 = 0 ) then
                Add( FS57_NKTEven[n], SortedList( r.jordan ) );
            fi;
        od;
    od;
end;
if FS76_P = 5 then FS57_ReadNKT(); fi;
if not IsBound( FS57_UseN3 ) then FS57_UseN3 := true; fi;
# the cache of |Aut(N)| for the subgroups N of the group S treated last
FS57_AutOrderCache := rec( S := fail, subs := [], orders := [] );
FS57_AutOrder := function( S, N )
    local c, i, a;
    c := FS57_AutOrderCache;
    if not IsIdenticalObj( c.S, S ) then c.S := S; c.subs := []; c.orders := []; fi;
    i := Position( c.subs, N );
    if i <> fail then return c.orders[i]; fi;
    if HasFSAutRec( N ) then a := FSAutRec( N ); else a := AutomorphismGroupPGroup( N, "Over" ); SetFSAutRec( N, a ); fi;
    Add( c.subs, N ); Add( c.orders, a.size );
    return a.size;
end;
# (N3) for the subgroup E with N = N_S(E), type the type of N/E and tmat the
# matrix of a non-trivial element of N/E on E/Phi(E) (for cyclic N/E):
# false if E is excluded
FS57_N3 := function( S, E, N, type, tmat )
    local r, jt;
    if not FS57_UseN3 then return true; fi;
    if type = "5^2" then
        return FS57_AutOrder( S, N ) mod 12 = 0;
    elif type = "C5" then
        r := Length( tmat );
        if r > 6 then return true; fi;
        jt := SortedList( FS76_JordanBlocks( tmat ) );
        if not jt in FS57_NKTEven[r] then return true; fi;
        return FS57_AutOrder( S, N ) mod 2 = 0;
    fi;
    return true;
end;

FS57_Counts := rec( n1 := 0, n1aut := 0, rich := 0, reachaut := 0, n3 := 0 );
# (FS57_UseN1 := false switches (N1) off, for the comparison of the new function with the old one)
if not IsBound( FS57_UseN1 ) then FS57_UseN1 := true; fi;
FS57_FullTest0 := FS76_FullTest;
FS76_FullTest := function( S, E, pre )
    local p, t, n, glorder, row, charsE, pairs, C, a, asize, rt, N, idx, type, Q, Phi, n1, pcgsQ, Tm, F, mats, one, rich, c, tm;
    p := FS76_P;
    if p <> 5 then return FS57_FullTest0( S, E, pre ); fi;
    N := pre.N; idx := pre.idx; type := pre.type; Q := pre.Q; Phi := pre.Phi; F := FS76_F;
    if pre.elab then
        # the table test of FS76_FullTest, then (N3)
        c := FS57_FullTest0( S, E, pre );
        if c = fail then return fail; fi;
        t := Runtime();
        tm := First( FS76_AutSMatrices( S, E, N ), x -> not IsOne( x ) );
        if not FS57_N3( S, E, N, type, tm ) then
            FS57_Counts.n3 := FS57_Counts.n3 + 1; FS76_Counts.kept := FS76_Counts.kept - 1;
            FS76_Timers.aut := FS76_Timers.aut + Runtime() - t; return fail;
        fi;
        FS76_Timers.aut := FS76_Timers.aut + Runtime() - t;
        return c;
    fi;
    t := Runtime();
    FS76_Counts.frattini := FS76_Counts.frattini + 1;
    # (N1), the part which does not need Aut(E)
    n1 := FS57_UseN1 and type = "5^2" and Size( E ) = 5^5;
    if n1 then
        if Size( Phi ) <> 5 or Size( Center( E ) ) <> 5 or Exponent( E ) <> 5 then
            FS57_Counts.n1 := FS57_Counts.n1 + 1; FS76_Timers.chain := FS76_Timers.chain + Runtime() - t; return fail;
        fi;
        pcgsQ := ModuloPcgs( E, Phi );
        Tm := List( ModuloPcgs( N, E ), x -> FS76_FrattiniMatrix( pcgsQ, g -> g^x ) );
        row := FS76_TableRow( 4, "5^2", Tm );
        if row = false then
            FS57_Counts.n1 := FS57_Counts.n1 + 1; FS76_Timers.chain := FS76_Timers.chain + Runtime() - t; return fail;
        fi;
    fi;
    # the chain of characteristic subgroups of FS76_FullTest
    charsE := FS76_CharList( E );
    pairs := FS76_CoveringPairs( E, charsE );
    C := FS76_StabilityKernel( N, pairs, E );
    if not IsSubset( E, C ) then FS76_Timers.chain := FS76_Timers.chain + Runtime() - t; return fail; fi;
    # (N2) the finer chain
    rich := FS57_CharListRich( E );
    C := FS76_StabilityKernel( N, FS76_CoveringPairs( E, rich ), E );
    FS76_Timers.chain := FS76_Timers.chain + Runtime() - t; t := Runtime();
    if not IsSubset( E, C ) then FS57_Counts.rich := FS57_Counts.rich + 1; return fail; fi;
    # (N3)
    if type = "C5" then
        pcgsQ := ModuloPcgs( E, Phi );
        tm := FS76_FrattiniMatrix( pcgsQ, g -> g^( First( GeneratorsOfGroup( N ), x -> not x in E ) ) );
    else
        tm := fail;
    fi;
    if not FS57_N3( S, E, N, type, tm ) then
        FS57_Counts.n3 := FS57_Counts.n3 + 1; FS76_Timers.aut := FS76_Timers.aut + Runtime() - t; return fail;
    fi;
    FS76_Timers.aut := FS76_Timers.aut + Runtime() - t; t := Runtime();
    FS76_Counts.chain := FS76_Counts.chain + 1;
    FS57_Counts.reachaut := FS57_Counts.reachaut + 1;
    # Aut(E) is not a p-group (autpgrp), and the simple section forced by
    # a non-cyclic Out_S(E) must fit into Out(E)
    if HasFSAutRec( E ) then a := FSAutRec( E ); else a := AutomorphismGroupPGroup( E, "Over" ); SetFSAutRec( E, a ); fi;
    asize := a.size;
    FS76_Timers.aut := FS76_Timers.aut + Runtime() - t; t := Runtime();
    if asize = p^LogInt( asize, p ) then return fail; fi;     # Aut(E) is a p-group
    if asize mod FS76_RequiredDivisor( type ) <> 0 then return fail; fi;
    FS76_Counts.aut := FS76_Counts.aut + 1;
    # the exact radical test and the solubility of Aut(E), as in FS76_FullTest
    rt := FS76_RadicalTestGL( E, N, Phi, a );
    if not rt[1] then FS76_Timers.radical := FS76_Timers.radical + Runtime() - t; return fail; fi;
    if Q <> fail and not IsCyclic( Q ) and IsSolvableGroup( rt[2] ) then FS76_Timers.radical := FS76_Timers.radical + Runtime() - t; return fail; fi;
    # (N1), the part with the image M of Aut(E) in GL(E/Phi(E))
    if n1 then
        one := IdentityMat( 4, F );
        mats := Filtered( GeneratorsOfGroup( rt[2] ), m -> m <> one );
        if Length( mats ) = 0 or not MTX.IsIrreducible( GModuleByMats( mats, F ) ) or Size( rt[2] ) mod 7800 <> 0 then
            FS57_Counts.n1aut := FS57_Counts.n1aut + 1; FS76_Timers.radical := FS76_Timers.radical + Runtime() - t; return fail;
        fi;
    fi;
    FS76_Timers.radical := FS76_Timers.radical + Runtime() - t;
    FS76_Counts.kept := FS76_Counts.kept + 1;
    # (the component chars is used by the rule (R3) of FS76_Cheap: the list of FS76_CharList, as before)
    return rec( E := E, order := Size( E ), index := idx, type := type, autorder := asize,
                elab := false, abelian := IsAbelian( E ), rank := RankPGroup( E ), chars := charsE, aut := a );
end;
