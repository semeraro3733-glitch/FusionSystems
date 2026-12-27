#############################################################################
##
##  pclass2_filter.g   Candidates which cannot be essential in a saturated
##                     fusion system F with O_3(F) = 1 on a group S of
##                     p-class 2 (pclass2/notes.md), and the rules (R3a),
##                     (R3), (R3') of Stage 1a applied to the others.
##
##  For S of p-class 2 and an F-essential subgroup E:
##   * Lemma 1: Phi(S) <= Z(S) <= E, so E is normal in S and S/E is
##     elementary abelian;
##   * Lemma 4: |S:E| <= 27;
##   * Lemma 9: |S:E| = 27 only if S = UT_3(27).
##  A candidate violating one of these is dropped.  For Lemma 9 it suffices
##  that S is not UT_3(27): this is the case if S does not have the 755
##  conjugacy classes (q^2 + q - 1 for UT_3(q), q = 27), exponent 3, |Z(S)| =
##  27 and rank 6 of UT_3(27).  Otherwise the candidates are kept.
##
##  The rules (R3a), (R3), (R3') of Stage 1a (../order38/scripts/reduce.g)
##  only need a list of candidates which contains every possible essential
##  subgroup up to S-conjugacy.  Dropping candidates which cannot be
##  essential keeps this property, so the rules are applied to the remaining
##  list (as in pattern32.g).
##
##  FS39_PClass2Filter( S, cheap ) returns fail if S does not have p-class 2
##  or nothing is dropped.  Otherwise it returns a record with the components
##  status ("reject" or "survive"), log (a line for the log file) and, for
##  "survive", cheap (the result of FS38_Cheap with the remaining candidates).
##
# rule (R3a) with the characteristic check (scripts/r3a_rule.g, from 23 November 2026)
Read( FS39_Path( "scripts/r3a_rule.g" ) );

# can S be UT_3(27)?  (necessary conditions)
FS39_MayBeUT327 := function( S )
    return Size( S ) = 3^9 and Exponent( S ) = 3 and Size( Centre( S ) ) = 27 and RankPGroup( S ) = 6
           and NrConjugacyClasses( S ) = 755;
end;

FS39_PClass2Filter := function( S, cheap )
    local ut, why, excl, keep, out, charS, W, i, c, P;
    if PClassPGroup( S ) <> 2 then return fail; fi;
    P := FrattiniSubgroup( S );
    ut := fail;
    why := [];
    for i in [ 1 .. Length( cheap.cands ) ] do
        c := cheap.cands[i];
        if not IsNormal( S, c.E ) or not IsSubset( c.E, P ) then
            why[i] := "Lemma 1";
        elif Index( S, c.E ) > 27 then
            why[i] := "Lemma 4";
        elif Index( S, c.E ) = 27 then
            if ut = fail then ut := FS39_MayBeUT327( S ); fi;
            if not ut then why[i] := "Lemma 9"; fi;
        fi;
    od;
    excl := Filtered( [ 1 .. Length( cheap.cands ) ], i -> IsBound( why[i] ) );
    if Length( excl ) = 0 then return fail; fi;
    keep := cheap.cands{ Difference( [ 1 .. Length( cheap.cands ) ], excl ) };
    out := Concatenation( "pclass2_filter.g: the candidates of orders ", String( List( excl, i -> cheap.cands[i].order ) ),
                          " cannot be essential (", JoinStringsWithSeparator( Set( List( excl, i -> why[i] ) ), ", " ), " of pclass2/notes.md)" );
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

# The same lemmas applied to the list of candidates of Stage 1a before its tests, which compute
# the automorphism groups of the candidates (this saves most of the time of Stage 1a on groups
# of p-class 2): FS38_Candidates (../order38/scripts/reduce.g, used only by FS38_Cheap) is
# wrapped; groups of other p-classes are not affected.  (From 18 November 2026, 11:40 UTC.)
if not IsBound( FS39_UnfilteredCandidates ) then
    FS39_UnfilteredCandidates := FS38_Candidates;
    FS38_Candidates := function( S )
        local c, P, ut;
        c := FS39_UnfilteredCandidates( S );
        if PClassPGroup( S ) <> 2 then return c; fi;
        P := FrattiniSubgroup( S ); ut := fail;
        return Filtered( c, function( E )
            local i;
            if not IsSubset( E, P ) or not IsNormal( S, E ) then return false; fi;
            i := Index( S, E );
            if i > 27 then return false; fi;
            if i = 27 then
                if ut = fail then ut := FS39_MayBeUT327( S ); fi;
                return ut;
            fi;
            return true;
        end );
    end;
fi;
