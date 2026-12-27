#############################################################################
##
##  closures32.g   The closures O^{3'}(A) of the automizer candidates A of a
##                 proto-essential subgroup P which is not abelian, with
##                 Out_S(P) elementary abelian of order 9 and Out(P) beyond
##                 the lattice bound (20 November 2026; used in Stage 2 when
##                 FS39_USE_CLOSURES32 is true, the default since 22 November
##                 2026, after the check on known.5: the same 32 systems as
##                 with the candidates of pclass2_a2.g,
##                 validation/closures32/results.txt).
##
##  The package enumerates the candidates A themselves (FS_RadicalCandidates:
##  the candidates of Gbar = Out(P)/O_3(Out(P)) lifted through O_3(Out(P))).
##  For P = 3^{1+2}_+ x 3^4, where Gbar = GL_2(3) x GL_4(3), there are 311
##  of them for a single class (2.A6 extended by 2-groups, r5c4.374659), and
##  the q9302 family has many such classes.  Every candidate is A = K Q with
##  K = O^{3'}(A) = <T^A> (T = Out_S(P) a Sylow 3-subgroup of A) and Q a
##  3'-subgroup of N(T) normalizing K (Frattini argument), and the Borel
##  method of the package forms the groups K Q from the closures K
##  (FS_CandidatesFromClosures, FS_MaxenoughClosureCandidates), as for the
##  t-closures of cyclic Out_S(P).  So it suffices to list the possible K up
##  to N_{Out(P)}(T)-conjugacy:
##   - the candidates Abar of Gbar (FS_CandidatesInGroup, complete),
##   - their closures Kbar = <Tbar^Abar> (the normal closure of Tbar in Abar),
##     up to N_Gbar(Tbar)-conjugacy,
##   - the complements K of R = O_3(Out(P)) in the preimage of Kbar which
##     contain T (O_3(K) = 1 forces K meet R = 1, and K R / R = Kbar), up to
##     N_{Out(P)}(T)-conjugacy, as in FS_RadicalCandidates (FusionSystems
##     1.2.9: the Sylow subgroup of the complement over Tbar).
##  K is a closure in the sense of FS_CandidatesFromClosures: K = <T^K> and T
##  is a Sylow 3-subgroup of K.  (If Abar has a strongly 3-embedded subgroup,
##  so has Kbar = O^{3'}(Abar), and conversely the groups K Q with a strongly
##  3-embedded subgroup are tested by the package.)
##
if not IsBound( FS39_USE_CLOSURES32 ) then FS39_USE_CLOSURES32 := true; fi;
##
##  The R-conjugacy test (1 December 2026).  The lift of a closure Kbar runs
##  over the complement classes Kc of R in OK = preimage of Kbar (729 for
##  P = 3^{1+2}_+ x 3^4 with Kbar = A_6, H^1 = 3^6) and asks whether the
##  Sylow subgroup TK = Kc meet Q (Q = R Tbar, the preimage of Tb) is
##  R-conjugate to one of the conjugates reps[j] = Tbar^(a_j) of Tbar under
##  the preimage A of N_Gbar(Tb), up to R-conjugacy.  The first version did
##  this by RepresentativeAction( R, TK, reps[j] ) for every pair (30-60 s for
##  each complement class there, so 6-12 hours for one class P of
##  r4c4.6326339).  Now:
##   - FS39_C32_LINEAR (default true): if R is elementary abelian (as for
##     P = 3^{1+2}_+ x 3^4: R = Hom(E/Z(E), A) + Hom(A, Z(E)) = 3^12), every
##     complement C of R in Q is the graph of a 1-cocycle d_C : Tbar -> R,
##     d_C(t) = t^-1 c(t) with c(t) the element of C in the coset t R, and
##     C^r has the cocycle d_C + d_r with the coboundary d_r(t) = [t, r].  So
##     C and C' are R-conjugate if and only if d_C - d_C' lies in the space B
##     of coboundaries, and r is found by solving a linear system.  The class
##     of each complement is the vector (d_C(t_1), d_C(t_2)) (t_1, t_2
##     generators of Tbar) reduced modulo a semi-echelon basis of B.
##   - otherwise the loop over the reps stops at the first R-conjugate rep:
##     the reps are pairwise not R-conjugate (they come from a right
##     transversal of N_A(Tbar) R in A), and a second match would give a
##     closure conjugate to the first under N_Out(P)(Tbar) anyway.
if not IsBound( FS39_C32_LINEAR ) then FS39_C32_LINEAR := true; fi;

# the linear algebra for the R-classes of complements of R in Q = R Tbar (R elementary abelian, normal in Q)
FS39_C32_LinearData := function( R, Tbar )
    local pcgs, n, gens, mats, I, B;
    if not IsElementaryAbelian( R ) then return fail; fi;
    pcgs := Pcgs( R );
    n := Length( pcgs );
    if ForAny( RelativeOrders( pcgs ), q -> q <> 3 ) then return fail; fi;
    gens := MinimalGeneratingSet( Tbar );
    # the matrices of the conjugation action r -> r^t on R = GF(3)^n (row vectors, v(r^t) = v(r) M_t)
    mats := List( gens, t -> List( pcgs, x -> ExponentsOfPcElement( pcgs, x^t ) * One( GF( 3 ) ) ) );
    I := IdentityMat( n, GF( 3 ) );
    # row i: the coboundary of the i-th basis element r_i, (v([t_1, r_i]), v([t_2, r_i])) = (e_i (I - M_1), e_i (I - M_2))
    B := List( [ 1 .. n ], i -> Concatenation( List( mats, M -> I[i] - M[i] ) ) );
    return rec( pcgs := pcgs, gens := gens, B := B, sem := SemiEchelonMat( B ), R := R );
end;

# the cocycle vector of a complement C of R in Q
FS39_C32_Vector := function( ld, C )
    local v, t, c;
    v := [];
    for t in ld.gens do
        c := First( AsList( C ), x -> t^-1 * x in ld.R );
        if c = fail then Error( "closures32.g: no element of the complement in the coset t R" ); fi;
        Append( v, ExponentsOfPcElement( ld.pcgs, t^-1 * c ) * One( GF( 3 ) ) );
    od;
    return v;
end;

# the vector reduced modulo the coboundaries (zero in the pivot columns of the semi-echelon basis)
FS39_C32_Sift := function( ld, v )
    local w, j, k;
    w := ShallowCopy( v );
    for j in [ 1 .. Length( w ) ] do
        k := ld.sem.heads[j];
        if k > 0 and not IsZero( w[j] ) then w := w - w[j] * ld.sem.vectors[k]; fi;
    od;
    return Immutable( w );
end;

FS39_Closures32 := function( S, P )
    local p, h, outd, Mbar, T, Tbar, R, nat, Gbar, Tb, Abars, Wb, Kbars, Abar, Kb, A, CA, tr, aj, reps,
          WM, lifted, OK, comps, Kc, TK, j, y, K, t0, ld, repvecs, vTK, x, ncomp, nmatch, how;
    if not ( IsBoundGlobal( "FS39_USE_CLOSURES32" ) and ValueGlobal( "FS39_USE_CLOSURES32" ) = true ) then return fail; fi;
    if IsAbelian( P ) then return fail; fi;
    t0 := Runtime();
    p := 3;
    h := FS_AutHandle( P );
    outd := FS_OutData( P );
    Mbar := outd.Mbar;
    T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
    Tbar := Image( outd.q, T );
    if Size( Tbar ) <> 9 or not IsElementaryAbelian( Tbar ) then return fail; fi;
    if Size( Mbar ) <= FS_Options.perfectBound or FS_LatticeFeasible( Mbar, p, 9 ) then return fail; fi;
    R := PCore( Mbar, p );
    if Size( R ) = 1 then return fail; fi;
    nat := NaturalHomomorphismByNormalSubgroup( Mbar, R );
    Gbar := Image( nat );
    Tb := Image( nat, Tbar );
    if Size( Tb ) < 9 then
        Info( InfoFusionSystems, 1, "closures32.g: Out_S(P) meets O_3(Out(P)): no automizer candidate" );
        return rec( kind := "closures", closures := [], extra := [] );
    fi;
    FS_Diagnostics.incomplete := FS_Diagnostics.incomplete;      # (FS_CandidatesInGroup sets it if incomplete)
    Abars := FS_CandidatesInGroup( Gbar, p, Tb, false, rec() );
    Wb := Normalizer( Gbar, Tb );
    Kbars := [];
    for Abar in Abars do
        Kb := NormalClosure( Abar, Tb );
        if not ForAny( Kbars, L -> Size( L ) = Size( Kb ) and RepresentativeAction( Wb, L, Kb ) <> fail ) then Add( Kbars, Kb ); fi;
    od;
    # the lifts of Tb up to R-conjugacy among the conjugates of Tbar under the preimage of N_Gbar(Tb)
    A := PreImage( nat, Wb );
    CA := Normalizer( A, Tbar );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    aj := List( tr, a -> a );
    reps := List( aj, a -> Tbar^a );
    WM := Normalizer( Mbar, Tbar );
    lifted := [];
    ld := fail;
    if Length( Kbars ) > 0 and IsBoundGlobal( "FS39_C32_LINEAR" ) and ValueGlobal( "FS39_C32_LINEAR" ) = true then
        ld := FS39_C32_LinearData( R, Tbar );
    fi;
    if ld <> fail then
        repvecs := List( reps, C -> FS39_C32_Sift( ld, FS39_C32_Vector( ld, C ) ) );
        if Length( Set( repvecs ) ) <> Length( reps ) then Error( "closures32.g: two reps in one R-class" ); fi;
    fi;
    ncomp := 0; nmatch := 0;
    if ld = fail then how := "by RepresentativeAction"; else how := "linear"; fi;
    for Kb in Kbars do
        OK := PreImage( nat, Kb );
        comps := ComplementClassesRepresentatives( OK, R );
        ncomp := ncomp + Length( comps );
        for Kc in comps do
            TK := Intersection( Kc, PreImage( nat, Tb ) );
            if Size( TK ) <> 9 then Error( "closures32.g: no Sylow subgroup of the complement over Tbar" ); fi;
            if ld <> fail then
                vTK := FS39_C32_Vector( ld, TK );
                j := Position( repvecs, FS39_C32_Sift( ld, vTK ) );
                if j = fail then continue; fi;
                # r with d_TK + d_r = d_reps[j], i.e. v(r) B = vector(reps[j]) - vector(TK)
                x := SolutionMat( ld.B, FS39_C32_Vector( ld, reps[j] ) - vTK );
                if x = fail then Error( "closures32.g: no solution for the conjugating element" ); fi;
                y := PcElementByExponents( ld.pcgs, List( x, IntFFE ) );
                if TK^y <> reps[j] then Error( "closures32.g: the linear conjugating element is wrong" ); fi;
            else
                y := fail;
                for j in [ 1 .. Length( reps ) ] do
                    y := RepresentativeAction( R, TK, reps[j] );
                    if y <> fail then break; fi;
                od;
                if y = fail then continue; fi;
            fi;
            nmatch := nmatch + 1;
            K := ( Kc^y )^( aj[j]^-1 );
            if not IsSubset( K, Tbar ) then Error( "closures32.g: Tbar not in the lifted closure" ); fi;
            if not ForAny( lifted, L -> Size( L ) = Size( K ) and RepresentativeAction( WM, L, K ) <> fail ) then Add( lifted, K ); fi;
        od;
    od;
    Info( InfoFusionSystems, 1, "closures32.g: |P| = ", Size( P ), ", Out_S(P) = 3^2, |Out(P)/O_3(Out(P))| = ", Size( Gbar ), ": ", Length( Abars ),
          " candidates there, ", Length( Kbars ), " closures O^{3'} of orders ", List( Kbars, Size ), ", ", Length( lifted ), " closures in Out(P) (",
          ncomp, " complement classes, ", nmatch, " over a conjugate of Tbar, R-test ", how, "; ", Runtime() - t0, " ms)" );
    return rec( kind := "closures", closures := List( lifted, K -> PreImage( outd.q, K ) ), extra := [] );
end;
