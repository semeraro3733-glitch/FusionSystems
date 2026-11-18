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

# For an abelian candidate P of S with N_S(P)/P = 3^2: [] if the condition
# fails (no automizer candidate), fail otherwise (the other methods apply).
FS39_Pattern32Candidates := function( S, P )
    local N, inv, pcM, mats, T;
    if not IsAbelian( P ) then return fail; fi;
    N := Normalizer( S, P );
    if Size( N ) / Size( P ) <> 9 then return fail; fi;
    inv := AbelianInvariants( P );
    if ForAll( inv, x -> x = 3 ) then
        pcM := InducedPcgs( Pcgs( S ), P );
    elif Number( inv, x -> x = 9 ) = 1 and ForAll( inv, x -> x = 3 or x = 9 ) then
        pcM := InducedPcgs( Pcgs( S ), Omega( P, 3 ) ) mod InducedPcgs( Pcgs( S ), FrattiniSubgroup( P ) );
    else
        return fail;
    fi;
    if Length( pcM ) < 2 then return fail; fi;
    mats := List( GeneratorsOfGroup( N ), s -> ImmutableMatrix( GF( 3 ),
                List( pcM, e -> ExponentsOfPcElement( pcM, e^s ) ) * One( GF( 3 ) ) ) );
    T := Group( mats, IdentityMat( Length( pcM ), GF( 3 ) ) );
    if Size( T ) <> 9 or not IsElementaryAbelian( T ) then return fail; fi;
    if FS39_Pattern32Allowed( T ) then return fail; fi;
    Info( InfoFusionSystems, 1, "abelian candidate with invariants ", inv, " and Out_S(P) = 3^2: the Jordan types ",
          FS39_Pattern32Types( T ), " of the subgroups of order 3 of Out_S(P) admit no group with a strongly 3-embedded subgroup (pattern32.g): no automizer candidate" );
    return [];
end;
