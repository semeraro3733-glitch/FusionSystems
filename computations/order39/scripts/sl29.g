#############################################################################
##
##  scripts/sl29.g   (13 December 2026)
##
##  The SL_2(9) centre test (validation/p9_6576/notes.md).  Let E be a candidate essential subgroup of S
##  with E' <= Z(E), E' elementary abelian of order 9, Phi(E) <= Z(E), |E : Z(E)| = 3^4, |Z(E)| = 27, an
##  anisotropic commutator pencil on V = E/Z(E) (every non-zero form x, y -> lambda([x, y]), lambda a
##  non-zero linear form on E', is non-degenerate) and |N_S(E) : E| = 9.  If E is F-essential, then
##  O^{3'}(Out_F(E)) = SL_2(9) (Out_F(E) embeds into Out(E)/O_3(Out(E)) = GammaL_2(9) x 2, and Out_S(E) =
##  N_S(E)/E is a Sylow 3-subgroup of it); so N_S(E)/E is elementary abelian, and as SL_2(9) acts trivially
##  on the group Z(E) of order 27 (5 divides |SL_2(9)| and |Alt(6)| but not |GL_3(3)|), N_S(E) centralizes
##  Z(E).  A candidate with these properties for which N_S(E)/E is cyclic or [Z(E), N_S(E)] <> 1 is not
##  essential.
##
##  FS39_SL29Test( S, E ) returns rec( excluded, reason ), with hyp = true if E satisfies the hypotheses.  FS39_SL29Filter( S, cheap ) removes the
##  excluded candidates of the Stage 1a record cheap and applies (R3a), (R3), (R3') to the others, as
##  FS39_E34Filter does (scripts/e34.g); it returns fail if it excludes nothing.  FS39_USE_SL29 (true by default
##  from 13 December 2026; false before this file is read: as before) switches it on in FS39_Stage2
##  (scripts/stage2.g) and FS39_PreFilter1b (scripts/stage1b.g).
##
# on from 13 December 2026, 16:25 UTC (validation/p9_6576/notes.md: positive control Sp_4(9) x C_3, regression on the 21
# groups with stored systems, the 48-group sample of 2187#6576, Stage 2 with and without the filter)
if not IsBound( FS39_USE_SL29 ) then FS39_USE_SL29 := true; fi;

# the anisotropy of the commutator pencil of E on V = E/Z, with values in D = E' (elementary abelian of
# order 9): the Gram matrices B1, B2 of the two coordinate forms; anisotropic iff a*B1 + b*B2 is
# non-singular for the four points (a : b) of the projective line
FS39_SL29Anisotropic := function( E, Z, D )
    local hom, V, pv, pd, xs, B;
    hom := NaturalHomomorphismByNormalSubgroupNC( E, Z );
    V := Image( hom ); pv := Pcgs( V ); pd := Pcgs( D );
    xs := List( pv, v -> PreImagesRepresentative( hom, v ) );
    B := List( [ 1, 2 ], k -> List( xs, x -> List( xs, y -> ExponentsOfPcElement( pd, Comm( x, y ) )[k] ) ) * One( GF( 3 ) ) );
    return ForAll( [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ], [ 1, 2 ] ], ab -> not IsZero( DeterminantMat( ab[1] * B[1] + ab[2] * B[2] ) ) );
end;

FS39_SL29Test := function( S, E )
    local Z, D, N, gz;
    if Size( E ) <> 3^7 then return rec( excluded := false ); fi;
    Z := Centre( E );
    if Size( Z ) <> 27 then return rec( excluded := false ); fi;
    D := DerivedSubgroup( E );
    if Size( D ) <> 9 or not IsSubset( Z, D ) or not IsElementaryAbelian( D ) then return rec( excluded := false ); fi;
    if not IsSubset( Z, FrattiniSubgroup( E ) ) then return rec( excluded := false ); fi;
    N := Normalizer( S, E );
    if Index( N, E ) <> 9 then return rec( excluded := false ); fi;
    if not FS39_SL29Anisotropic( E, Z, D ) then return rec( excluded := false ); fi;
    if not IsElementaryAbelian( N / E ) then
        return rec( excluded := true, hyp := true, reason := "(E' <= Z(E) = 3^3, |E : Z(E)| = 3^4, anisotropic pencil, |N_S(E) : E| = 9) N_S(E)/E is cyclic, not a Sylow 3-subgroup of SL_2(9) (sl29.g)" );
    fi;
    gz := GeneratorsOfGroup( Z );
    if not ForAll( GeneratorsOfGroup( N ), n -> ForAll( gz, z -> z ^ n = z ) ) then
        return rec( excluded := true, hyp := true, reason := "(E' <= Z(E) = 3^3, |E : Z(E)| = 3^4, anisotropic pencil, |N_S(E) : E| = 9) N_S(E) does not centralize Z(E), on which O^{3'}(Out_F(E)) = SL_2(9) acts trivially (sl29.g)" );
    fi;
    # the hypotheses hold and the test does not exclude E (hyp: for the controls)
    return rec( excluded := false, hyp := true );
end;

FS39_SL29Filter := function( S, cheap )
    local tests, excl, keep, out, charS, W;
    tests := List( cheap.cands, c -> FS39_SL29Test( S, c.E ) );
    excl := Filtered( [ 1 .. Length( cheap.cands ) ], i -> tests[i].excluded );
    if Length( excl ) = 0 then return fail; fi;
    keep := cheap.cands{ Difference( [ 1 .. Length( cheap.cands ) ], excl ) };
    out := Concatenation( "sl29.g: the candidates of orders ", String( List( excl, i -> cheap.cands[i].order ) ),
                          " are excluded: ", JoinStringsWithSeparator( Set( List( excl, i -> tests[i].reason ) ), "; " ) );
    if Length( keep ) = 0 then
        return rec( status := "reject", log := Concatenation( out, "; no candidate is left" ) );
    fi;
    # (R3a) only if the candidate is characteristic in S, as in FS39_Pattern32Filter and FS39_E34Filter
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
