#############################################################################
##
##  hypbound3.g  (14 December 2026)
##
##  The bound of hypbound2.g with a faster test of "N_{K0}(T) is W-conjugate into Aut_B(P)".
##
##  hypbound2.g tested, for each closure K0 with |N_{K0}(T)| <> |T|, whether N := N_{K0}(T) is W-conjugate to
##  one of the subgroups Z = T C0 of Aut_B(P) (C0 running over the subgroups of a complement of T in Aut_B(P))
##  by RepresentativeAction( W, N, Z ) in W = N_{Aut(P)}(T).  For p9.30641 (Borel subgroup 7, |W| = 688747536,
##  |N| = |Z| = 54) the first such call had not returned after 466 s of CPU time (validation/p9_30641/probe7.out),
##  where the whole bound of each of the Borel subgroups 2-6 took about 1 s.
##
##  Here the test is done in W/O_p(W), on Hall p'-subgroups.  T is a normal Sylow p-subgroup of N and of Z, so
##  N = T H_N and Z = T H_Z with p'-groups H_N, H_Z (Schur-Zassenhaus), and N, Z <= W.  Let Q = O_p(W) and
##  bar: W -> W/Q.  Then N^w = Z for some w in W if and only if |N| = |Z| and bar(H_N) is conjugate to bar(H_Z)
##  in W/Q:
##    if N^w = Z, then H_N^w is a Hall p'-subgroup of Z, so H_N^(w z) = H_Z for some z in Z <= W;
##    if bar(H_N)^bar(w) = bar(H_Z), then H_N^w <= H_Z Q, and H_N^w, H_Z are complements of the normal p-subgroup
##    Q in H_Z Q (Q meets both trivially, |H_N^w| = |H_Z|), so H_N^(w q) = H_Z for some q in Q (Schur-Zassenhaus);
##    then N^(w q) = T^(w q) H_N^(w q) = T H_Z = Z, since w q normalizes T.
##  W/O_p(W) is small (for p9.30641 of order dividing 2^4 3^a with a small), so the conjugacy test there is cheap.
##  The images bar(H_N) do not depend on the Borel subgroup and are kept with the class data.
##  If N or W is not soluble, or a Hall subgroup is not found, the test of hypbound2.g is used.
##
##  FS39_HB3_CHECK (validation): if it is a positive integer c, the first c calls of FS39_BorelHypBound also run
##  the test of hypbound2.g and compare (Error on a difference), and test the positive direction on N and a random
##  W-conjugate of N.  Counters in FS39_HB3_STATS.
##
##  Read after hypbound2.g (read here if it was not): FS39_BorelHypBound is replaced; the wrapper of
##  FS_FusionSystemsForBorel installed by hypbound2.g calls it by name.
##
#############################################################################

if not IsBound( FS39_HB2_ClassData ) then
    Read( FS39_Path( "validation/q425_trivial_borel/hypbound2.g" ) );
fi;
if not IsBound( FS39_HB3_CHECK ) then FS39_HB3_CHECK := 0; fi;
FS39_HB3_STATS := rec( calls := 0, tests := 0, quotient := 0, fallback := 0, checked := 0, positive := 0, ms := 0 );

# the quotient W -> W/O_p(W) of the class data d, kept in d.hb3 (fail if W is not soluble)
FS39_HB3_Quotient := function( d, p )
    local iso, Wpc, Q, hom;
    if IsBound( d.hb3 ) then return d.hb3; fi;
    if not IsSolvableGroup( d.W ) then
        d.hb3 := fail;
        return d.hb3;
    fi;
    iso := IsomorphismPcGroup( d.W );
    Wpc := Image( iso );
    Q := PCore( Wpc, p );
    hom := NaturalHomomorphismByNormalSubgroup( Wpc, Q );
    d.hb3 := rec( iso := iso, hom := hom, Wbar := Image( hom ), sizeQ := Size( Q ), imgs := [] );
    return d.hb3;
end;

# a Hall p'-subgroup of N (N has the normal Sylow p-subgroup T), or fail
FS39_HB3_Hall := function( N, T, p )
    local primes, H;
    if not IsSolvableGroup( N ) then return fail; fi;
    primes := Filtered( PrimeDivisors( Size( N ) ), q -> q <> p );
    if Length( primes ) = 0 then return TrivialSubgroup( N ); fi;
    H := HallSubgroup( N, primes );
    if H = fail or Size( H ) * Size( T ) <> Size( N ) then return fail; fi;
    return H;
end;

# the image of the Hall p'-subgroup of N in W/O_p(W), or fail
FS39_HB3_Image := function( q, N, T, p )
    local H;
    H := FS39_HB3_Hall( N, T, p );
    if H = fail then return fail; fi;
    return Image( q.hom, Image( q.iso, H ) );
end;

# whether N (= N_{K0}(T) of closure j) and Z (T <= Z <= Aut_B(P), |Z| = |N|) are conjugate in d.W
FS39_HB3_Conj := function( d, j, N, Z, p )
    local q, a, b, t, r;
    t := Runtime();
    FS39_HB3_STATS.tests := FS39_HB3_STATS.tests + 1;
    if Size( N ) <> Size( Z ) then return false; fi;
    q := FS39_HB3_Quotient( d, p );
    a := fail; b := fail;
    if q <> fail then
        if not IsBound( q.imgs[j] ) then q.imgs[j] := FS39_HB3_Image( q, N, d.T, p ); fi;
        a := q.imgs[j];
        if a <> fail then b := FS39_HB3_Image( q, Z, d.T, p ); fi;
    fi;
    if a = fail or b = fail then
        FS39_HB3_STATS.fallback := FS39_HB3_STATS.fallback + 1;
        r := RepresentativeAction( d.W, N, Z ) <> fail;
    else
        FS39_HB3_STATS.quotient := FS39_HB3_STATS.quotient + 1;
        r := Size( a ) = Size( b ) and RepresentativeAction( q.Wbar, a, b ) <> fail;
    fi;
    FS39_HB3_STATS.ms := FS39_HB3_STATS.ms + Runtime() - t;
    return r;
end;

FS39_BorelHypBound := function( S, borel, proto, classcands )
    local p, F0, kgens, U, info, me, i, P, N, d, AB, Hc, subs, Y, nk, j, NK, ok, m, SK, H, Hold, check, old, w;
    p := PrimePGroup( S );
    FS39_HB3_STATS.calls := FS39_HB3_STATS.calls + 1;
    check := IsPosInt( FS39_HB3_CHECK ) and FS39_HB3_STATS.calls <= FS39_HB3_CHECK;
    FS_RealizeBorel( borel );
    F0 := FusionSystem( S, borel.gens, [], [] );
    F0!.cpl := FS_ComplementDataOfBorel( S, borel );
    kgens := borel.gens;
    U := []; info := []; me := [];
    for i in [ 1 .. Length( proto.sreps ) ] do
        P := proto.sreps[i];
        N := Normalizer( S, P );
        me[i] := not ForAny( proto.sreps, Q -> Size( Q ) >= Size( N ) and
                     ForAny( RightTransversal( S, Normalizer( S, Q ) ), g -> IsSubset( Q^g, N ) ) );
        if not me[i] then
            U[i] := P; Add( info, [ Size( P ), "not maxenough" ] ); continue;
        fi;
        d := FS39_HB2_ClassData( S, F0, proto, classcands, i );
        if not d.closures then
            U[i] := P; Add( info, [ Size( P ), "not closures" ] ); continue;
        fi;
        AB := FS_AutSubgroup( d.h, FS_AutBGenerators( F0, P ) );
        if not IsSubset( AB, d.T ) or Size( AB ) mod Size( d.T ) <> 0 then
            Error( "hypbound3.g: Aut_S(P) not in Aut_B(P)" );
        fi;
        subs := fail;
        Y := TrivialSubgroup( P ); nk := 0;
        for j in [ 1 .. Length( d.comms ) ] do
            NK := d.nts[j];
            if Size( NK ) = Size( d.T ) then
                ok := true;
            elif Size( AB ) mod Size( NK ) <> 0 then
                ok := false;
            else
                # is some W-conjugate of N_{K0}(T) contained in Aut_B(P)?  (T is a normal Sylow p-subgroup of
                # both; the candidates are T C0 for the subgroups C0 of a complement of T in Aut_B(P))
                if subs = fail then
                    Hc := ComplementClassesRepresentatives( AB, d.T );
                    if Length( Hc ) = 0 then Error( "hypbound3.g: no complement of T in Aut_B(P)" ); fi;
                    subs := List( AllSubgroups( Hc[1] ), C0 -> ClosureGroup( d.T, C0 ) );
                fi;
                m := Size( NK );
                ok := ForAny( subs, Z -> Size( Z ) = m and FS39_HB3_Conj( d, j, NK, Z, p ) );
                if check then
                    old := ForAny( subs, Z -> Size( Z ) = m and RepresentativeAction( d.W, NK, Z ) <> fail );
                    FS39_HB3_STATS.checked := FS39_HB3_STATS.checked + 1;
                    if old <> ok then Error( "hypbound3.g: the quotient test differs from RepresentativeAction in W" ); fi;
                    w := PseudoRandom( d.W );
                    if not FS39_HB3_Conj( d, j, NK, NK^w, p ) or not FS39_HB3_Conj( d, j, NK, NK, p ) then
                        Error( "hypbound3.g: the quotient test misses a W-conjugate of N_K(T)" );
                    fi;
                    FS39_HB3_STATS.positive := FS39_HB3_STATS.positive + 2;
                fi;
            fi;
            if ok then
                nk := nk + 1;
                Y := ClosureGroup( Y, d.comms[j] );
            fi;
        od;
        U[i] := FS39_HB2_Inv( P, Y, d.Wauts, [] );
        Add( info, [ Size( P ), Size( AB ) / Size( d.T ), Length( d.comms ), nk, Size( U[i] ) ] );
    od;
    # [S, K], normal in S and K-invariant
    SK := FS39_HB2_Comm( S, kgens );
    H := ClosureGroup( SK, Concatenation( [ One( S ) ], Concatenation( List( U, GeneratorsOfGroup ) ) ) );
    repeat
        Hold := Size( H );
        H := NormalClosure( S, H );
        H := FS39_HB2_Inv( S, H, kgens, [] );
    until Size( H ) = Hold;
    return rec( H := H, SK := SK, classes := info, maxenough := me, sizes := List( U, Size ) );
end;
