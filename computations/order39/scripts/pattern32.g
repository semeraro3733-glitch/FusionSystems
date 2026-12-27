#############################################################################
##
##  pattern32.g   A necessary condition for an automizer with an elementary
##                abelian Sylow 3-subgroup of order 9: the fusion pattern of
##                its four subgroups of order 3.
##
##  Let X be a finite group with a strongly 3-embedded subgroup whose Sylow
##  3-subgroup T is elementary abelian of order 9.  By the classification of
##  the groups with a strongly p-embedded subgroup (p-rank 2), X/O_{3'}(X) is
##  almost simple with socle A6, L3(4) or M11 (and |X/O_{3'}(X)|_3 = 9).  In
##  all these groups N(T) has orbits of lengths [2,2] or [4] on the four
##  subgroups of order 3 of T (scripts/pattern32_check.g, output in
##  validation/pattern32_check.txt: [2,2] for A6 and S6, [4] for M10,
##  PGL_2(9), PGammaL_2(9) and the groups with socle L3(4) or M11; the
##  extensions of L3(4) of order divisible by 27 do not occur, as
##  |X/O_{3'}(X)|_3 = 9).  The action of N_X(T) on T
##  is that of N_{X/O_{3'}(X)}(T O_{3'}(X)/O_{3'}(X)) (Frattini argument),
##  and the X-fusion of subgroups of T is controlled by N_X(T) (Burnside, T
##  abelian).  X-conjugate elements have the same Jordan type on every
##  X-module.
##
##  Hence: if X acts on a GF(3)-module M with a kernel of order prime to 3,
##  the Jordan types on M of the four subgroups of order 3 of T are all equal,
##  or equal in two pairs.  (Checked against the look-up tables of
##  ../order38/data for GL_4(3), GL_5(3), GL_6(3) and T = 3^2: every class of
##  T with candidates satisfies it, see pattern32_check.g.)
##
##  It is applied to an abelian candidate P with Out_S(P) = N_S(P)/P = 3^2:
##   - P elementary abelian, M = P (Aut_F(P) <= GL(P));
##   - P = C9 x 3^k, M = Omega_1(P)/Phi(P) of dimension k: Aut(P) acts on
##     the series 1 < Phi(P) < Omega_1(P) < P, with O_3(Aut(P)) the kernel
##     of the action on Phi(P) (order 3) and on M, so Aut(P)/O_3(Aut(P)) =
##     C2 x GL(M); an automizer X has O_3(X) = 1 and meets O_3(Aut(P))
##     trivially, so its kernel on M has order at most 2.
##  If the condition fails, P has no automizer candidate.  This settles the
##  candidates 3^7 and C9 x 3^5 with Out_S(P) = 3^2 of some groups of rank 3
##  and p-class 4, for which the enumeration of the package does not finish
##  (|GL_7(3)| and |C2 x GL_5(3)| are beyond its bounds).
##
# rule (R3a) with the characteristic check (scripts/r3a_rule.g, from 23 November 2026)
Read( FS39_Path( "scripts/r3a_rule.g" ) );

# the numbers of Jordan blocks of size 1, 2, 3 of a matrix t of order 3 over GF(3)
FS39_JordanType := function( t )
    local n, a, r1, r2;
    n := Length( t ); a := t - t^0;
    r1 := RankMat( a ); r2 := RankMat( a * a );
    return [ n - 2 * r1 + r2, r1 - 2 * r2, r2 ];
end;

# the Jordan types of the four subgroups of order 3 of the matrix group T = 3^2
FS39_Pattern32Types := function( T )
    local gens, x, y;
    gens := MinimalGeneratingSet( T );
    x := gens[1]; y := gens[2];
    return List( [ x, y, x * y, x * y^2 ], FS39_JordanType );
end;

# true if the Jordan types are all equal or equal in two pairs
FS39_Pattern32Allowed := function( T )
    local c;
    c := SortedList( List( Collected( FS39_Pattern32Types( T ) ), x -> x[2] ) );
    return c = [ 4 ] or c = [ 2, 2 ];
end;

# For a candidate P of S with N_S(P)/P = 3^2: [] if the condition fails on
# one of the sections M of P on which Out(P) acts with a kernel which is a
# 3-group (so that an automizer X, with O_3(X) = 1, acts faithfully): M =
# P/Phi(P) (the automorphisms acting trivially on the Frattini quotient form
# a 3-group), and for P = C9 x 3^k also Omega_1(P)/Phi(P); fail otherwise
# (the other methods apply).
#
# From 9 December 2026: two optional arguments N and FP, the subgroups N_S(P)
# and Phi(P) when the caller already has them (Stage 1a, scripts/stage1a_lazy.g);
# fail or no argument: computed here, as before.  And the image T of N_S(P) in
# GL(M) is no longer formed as a matrix group: P acts trivially on M (inner
# automorphisms are trivial on P/Phi(P), and P is abelian in the second case),
# so T is a quotient of N_S(P)/P = 3^2.  Hence T = <x, y> with x the first image
# of a generator of N_S(P) that is not 1 and y the first not in <x>; |T| = 9 if
# and only if y exists, and then <x>, <y>, <xy>, <xy^2> are the four subgroups
# of order 3 of T.  FS39_Pattern32Allowed depends only on their Jordan types, so
# the answers are those of Size( T ) and MinimalGeneratingSet( T ) before
# (validation/pattern32_fast: old and new function on all candidates of sample
# groups).
FS39_Pattern32TypesXY := function( x, y )
    return List( [ x, y, x * y, x * y^2 ], FS39_JordanType );
end;
FS39_Pattern32AllowedTypes := function( types )
    local c;
    c := SortedList( List( Collected( types ), z -> z[2] ) );
    return c = [ 4 ] or c = [ 2, 2 ];
end;
FS39_Pattern32Candidates := function( S, P, rest... )
    local N, FP, inv, sections, pcM, mats, x, y, types;
    if Length( rest ) >= 1 and rest[1] <> fail then N := rest[1]; else N := Normalizer( S, P ); fi;
    if Size( N ) / Size( P ) <> 9 or ForAny( GeneratorsOfGroup( N ), g -> not g^3 in P ) then return fail; fi;
    if Length( rest ) >= 2 and rest[2] <> fail then FP := rest[2]; else FP := FrattiniSubgroup( P ); fi;
    sections := [ [ "P/Phi(P)", InducedPcgs( Pcgs( S ), P ) mod InducedPcgs( Pcgs( S ), FP ) ] ];
    if IsAbelian( P ) then
        inv := AbelianInvariants( P );
        if Number( inv, a -> a = 9 ) = 1 and ForAll( inv, a -> a = 3 or a = 9 ) then
            Add( sections, [ "Omega_1(P)/Phi(P)", InducedPcgs( Pcgs( S ), Omega( P, 3 ) ) mod InducedPcgs( Pcgs( S ), FP ) ] );
        fi;
    fi;
    for pcM in sections do
        if Length( pcM[2] ) < 2 then continue; fi;
        mats := List( GeneratorsOfGroup( N ), s -> ImmutableMatrix( GF( 3 ),
                    List( pcM[2], e -> ExponentsOfPcElement( pcM[2], e^s ) ) * One( GF( 3 ) ) ) );
        x := First( mats, m -> not IsOne( m ) );
        if x = fail then continue; fi;
        y := First( mats, m -> not IsOne( m ) and m <> x and m <> x^2 );
        if y = fail then continue; fi;
        types := FS39_Pattern32TypesXY( x, y );
        if not FS39_Pattern32AllowedTypes( types ) then
            Info( InfoFusionSystems, 1, "candidate of order ", Size( P ), " with Out_S(P) = 3^2: the Jordan types ", types,
                  " on ", pcM[1], " of the subgroups of order 3 of Out_S(P) admit no group with a strongly 3-embedded subgroup (pattern32.g): no automizer candidate" );
            return [];
        fi;
    od;
    return fail;
end;

# Stage 2: the candidates of Stage 1a (the record cheap = FS38_Cheap( S ))
# without those excluded by FS39_Pattern32Candidates, which are essential in
# no saturated fusion system on S.  As in Stage 1a, the remaining candidates
# still contain every essential subgroup up to S-conjugacy, so the rules
# (R3a) (a single candidate, normal in S: it is normal in F) and (R3), (R3')
# (a characteristic subgroup of S in all candidates, characteristic in each)
# of ../order38/scripts/reduce.g apply to them.  Returns fail if nothing is
# excluded, otherwise rec( status := "reject" or "survive", log, cheap ).
FS39_Pattern32Filter := function( S, cheap )
    local excl, keep, out, charS, W;
    excl := Filtered( [ 1 .. Length( cheap.cands ) ], i -> FS39_Pattern32Candidates( S, cheap.cands[i].E ) = [] );
    if Length( excl ) = 0 then return fail; fi;
    keep := cheap.cands{ Difference( [ 1 .. Length( cheap.cands ) ], excl ) };
    out := Concatenation( "pattern32.g: the candidates of orders ", String( List( excl, i -> cheap.cands[i].order ) ),
                          " are excluded by the fusion-pattern test" );
    if Length( keep ) = 0 then
        return rec( status := "reject", log := Concatenation( out, "; no candidate is left" ) );
    fi;
    # (R3a) only if the candidate is characteristic in S (FS39_R3A_CHECK, scripts/stage1a.g; from
    # 23 November 2026, about 10:00 UTC): then it is (R3) with W = E; otherwise the group goes on with it
    if Length( keep ) = 1 and IsNormal( S, keep[1].E ) then
        if not FS39_R3A_CHECK then
            return rec( status := "reject", log := Concatenation( out, "; a single candidate is left, normal in S (R3a)" ), keep := keep );
        elif FS39_IsCharacteristicPGroup( S, keep[1].E ) then
            return rec( status := "reject", log := Concatenation( out, "; a single candidate is left, normal and characteristic in S (R3a)" ), keep := keep );
        fi;
    fi;
    charS := FS38_CharList( S );
    for W in charS do
        if ForAll( keep, r -> IsSubset( r.E, W ) and W in r.chars ) then
            return rec( status := "reject", log := Concatenation( out, "; characteristic subgroup of order ", String( Size( W ) ), " in all remaining candidates (R3)" ) );
        fi;
    od;
    for W in FS38_CharListPlus( S, charS ) do
        if ForAll( keep, r -> IsSubset( r.E, W ) and ( W in r.chars or ( not r.elab and FS38_IsCharUnderAut( r.aut, W ) ) ) ) then
            return rec( status := "reject", log := Concatenation( out, "; characteristic subgroup of order ", String( Size( W ) ), " in all remaining candidates (automorphisms, R3')" ) );
        fi;
    od;
    return rec( status := "survive", log := Concatenation( out, "; ", String( Length( keep ) ), " candidates are left" ),
                cheap := rec( status := "survive", cands := keep, inv := cheap.inv ) );
end;
