#############################################################################
##
##  r3a_check.g   Rule (R3a) for the groups of order 3^9: is the single
##                candidate characteristic in S?  (23 November 2026)
##
##  FS38_Cheap (../order38/scripts/reduce.g) rejects a group S whose only
##  candidate essential subgroup E is normal in S ("a single candidate
##  essential subgroup, normal in S", rule (R3a)), and the filters of
##  scripts/pattern32.g and scripts/pclass2_filter.g (used by the fibre
##  enumeration of pclass2/fibre.g, by Stage 1b for p-class 2 and at the start
##  of Stage 2) do the same when a single candidate is left ("a single
##  candidate is left, normal in S (R3a)").  Gautam's theorem gives a
##  candidate F-conjugate to each essential subgroup, not an S-conjugate one;
##  (R3a) needs every essential subgroup to be equal to E.  For the order 3^8
##  this was checked by the closure computation of ../order38/scripts/
##  closure_check.g (the closure of {E} under Aut(S) is {E} for all 1747
##  groups concerned).  For the order 3^9 it is checked here, directly:
##
##    if E is characteristic in S, then (R3) holds with W = E (a
##    characteristic subgroup of S which lies in every remaining candidate and
##    is characteristic in each), so E <= O_3(F) for every saturated F on S,
##    whatever the closure of the candidates is.  (The candidates removed by
##    the filters are essential in no saturated fusion system on S, so the
##    argument of (R3) applies to the remaining ones.)
##
##  (R3a) is only reached when E is not in FS38_CharListPlus( S ) (otherwise
##  (R3') rejects the group first), so Aut(S) is computed
##  (AutomorphismGroupPGroup; its glAutos and agAutos generate Aut(S)).  If E
##  is not characteristic, the rejection is not justified, and the group must
##  go to Stage 1b and Stage 2, where the package closes the candidates under
##  Aut(S) and the automorphism groups of the proto-essential overgroups
##  (FS_GautamClosure).
##
##  The outcome is recomputed first (FS39_R3aFinal: FS38_Cheap, then the two
##  filters if they are loaded, as in FB_Cheap of pclass2/fibre.g and in
##  Stage 2).  Output, one line per group:
##      label;R3a;characteristic|NOT characteristic;|E|;|S:E|;rule;ms
##      label;not R3a now;status;reason;ms      (another outcome now)
##      label;error;message
##  rule: "1a" (FS38_Cheap), "pattern32" or "pclass2" (the filters; "pattern32*", "pclass2*" when
##  an older version of the filter, without the field keep, was read and the remaining candidate
##  was found again with the exclusion tests of the filter).
##
##  FS39_R3aCheckFamily( r, c, idxs, outfile ): groups of a family generated
##      by anupq (index = position in the family; needs scripts/unit1a.g)
##  FS39_R3aCheckNamed( name, idxs, outfile ): groups of a family read by
##      FS39_ReadFamily (e.g. "q9302", "pc2fibre", or [ r, c ] for the
##      survivors of a family)
##  FS39_R3aCheckFibre( specs, outfile ): fibre products [ n, P, R, M, eps ]
##      of pclass2/fibre.g (needs pclass2/fibre.g)
##
##  usage: gap -q -b -o 4g -l ";<repo>/gap" scripts/unit1a.g scripts/r3a_check.g \
##             -c 'FS39_R3aCheckFamily( 3, 4, [ 2697518 ], "r3a.txt" ); QUIT;'
##
FS39_R3aReason := "a single candidate essential subgroup, normal in S";

# FS39_IsCharacteristicPGroup( S, E ) and FS39_R3A_CHECK: scripts/r3a_rule.g, but not a second time.
# scripts/stage1a.g reads it and then wraps FS38_Cheap again (scripts/stage1a_keep.g); a second read
# installed the wrapper of r3a_rule.g around that one, and the two then called each other until the
# recursion trap (found by helper B on 1 December 2026: every check after scripts/unit1a.g failed with
# "recursion depth trap" since stage1a_keep.g, while Stage 1a itself was not affected).
if not IsBound( FS39_CheapWrapper ) then
    Read( FS39_Path( "scripts/r3a_rule.g" ) );
fi;

# the outcome of Stage 1a and the two filters (if loaded); r3a = true with the single candidate E
FS39_R3aFinal := function( S )
    local saved, res;
    # the plain outcome, without the characteristic check of scripts/r3a_rule.g
    saved := FS39_R3A_CHECK; FS39_R3A_CHECK := false;
    res := CALL_WITH_CATCH( FS39_R3aFinalPlain, [ S ] );
    FS39_R3A_CHECK := saved;
    if not res[1] then Error( "FS39_R3aFinal: ", res[2] ); fi;
    return res[2];
end;

FS39_R3aFinalPlain := function( S )
    local r, i, f, filts, names, keep, P;
    r := FS38_Cheap( S );
    if r.status = "reject" then
        if r.reason = FS39_R3aReason then return rec( status := "reject", reason := r.reason, r3a := true, rule := "1a", E := r.cands[1].E ); fi;
        return rec( status := "reject", reason := r.reason, r3a := false );
    fi;
    # each filter that is loaded (a helper checkout may have scripts/pattern32.g without
    # scripts/pclass2_filter.g; the families of the helpers have p-class 4, where the second one
    # does nothing)
    filts := []; names := [ "pattern32", "pclass2" ];
    if IsBound( FS39_Pattern32Filter ) then filts[1] := FS39_Pattern32Filter; fi;
    if IsBound( FS39_PClass2Filter ) then filts[2] := FS39_PClass2Filter; fi;
    if Length( filts ) > 0 then
        for i in Filtered( [ 1, 2 ], j -> IsBound( filts[j] ) ) do
            f := filts[i]( S, r );
            if f <> fail then
                if f.status = "reject" then
                    if IsBound( f.keep ) then return rec( status := "reject", reason := f.log, r3a := true, rule := names[i], E := f.keep[1].E ); fi;
                    # an older version of the filter (helper checkouts) does not return the remaining
                    # candidate: it is found again with the exclusion tests of the filter
                    if PositionSublist( f.log, "a single candidate is left, normal in S (R3a)" ) <> fail then
                        if i = 1 then
                            keep := Filtered( r.cands, c -> FS39_Pattern32Candidates( S, c.E ) <> [] );
                        else
                            P := FrattiniSubgroup( S );
                            keep := Filtered( r.cands, c -> IsNormal( S, c.E ) and IsSubset( c.E, P ) and
                                       ( Index( S, c.E ) < 27 or ( Index( S, c.E ) = 27 and FS39_MayBeUT327( S ) ) ) );
                        fi;
                        if Length( keep ) = 1 and IsNormal( S, keep[1].E ) then
                            return rec( status := "reject", reason := f.log, r3a := true, rule := Concatenation( names[i], "*" ), E := keep[1].E );
                        fi;
                        Error( "FS39_R3aFinal: the remaining candidate of the filter is not found again" );
                    fi;
                    return rec( status := "reject", reason := f.log, r3a := false );
                fi;
                r := f.cheap;
            fi;
        od;
    fi;
    return rec( status := "survive", reason := Concatenation( String( Length( r.cands ) ), " candidates, orders ", String( List( r.cands, c -> c.order ) ) ), r3a := false );
end;

FS39_R3aCheckS := function( label, S )
    local t, o, ch;
    t := Runtime();
    o := FS39_R3aFinal( S );
    if not o.r3a then
        return Concatenation( label, ";not R3a now;", o.status, ";", o.reason, ";", String( Runtime() - t ) );
    fi;
    ch := FS39_IsCharacteristicPGroup( S, o.E );
    return Concatenation( label, ";R3a;", function() if ch then return "characteristic"; else return "NOT characteristic"; fi; end(),
                          ";", String( Size( o.E ) ), ";", String( Index( S, o.E ) ), ";", o.rule, ";", String( Runtime() - t ) );
end;

FS39_R3aCheckOne := function( label, S, outfile )
    local res, line;
    res := CALL_WITH_CATCH( FS39_R3aCheckS, [ label, S ] );
    if res[1] then line := res[2]; else line := Concatenation( label, ";error;", ReplacedString( String( res[2] ), "\n", " " ) ); fi;
    FS39_AppendLine( outfile, line );
end;

FS39_R3aCheckFamily := function( r, c, idxs, outfile )
    local plist, offsets, k, idx, x, age, desc, S, old;
    plist := GRPS39_CLASS_MATRIX[r][c];
    offsets := [ 0 ];
    for k in [ 1 .. Length( plist ) ] do offsets[k + 1] := offsets[k] + plist[k][3]; od;
    old := BreakOnError; BreakOnError := false;
    for idx in idxs do
        k := First( [ 1 .. Length( plist ) ], j -> offsets[j] < idx and idx <= offsets[j + 1] );
        x := plist[k]; age := idx - offsets[k];
        desc := FS39_ParentDescendants( x );
        S := PcGroupCode( FS39_DescCode( desc[age] ), FS39_ORDER );
        FS39_R3aCheckOne( String( idx ), S, outfile );
    od;
    BreakOnError := old;
end;

# the codes of the Stage 1a survivors of a family run in units: the files
# data/stage1a/<family>/u*_codes.txt (index;order of the parent;number of the parent;age;code).
# (FS39_ReadFamily prefers data/groups/<family>.txt, which in a helper checkout is a working file of
# the Stage 1b/2 follow-up with the groups of its current step only.)
FS39_R3aUnitCodes := function( r, c )
    local name, dir, res, f, line, w;
    name := FS39_FamilyName( r, c );
    dir := FS39_Path( "data/stage1a/", name );
    res := [];
    if not IsDirectoryPath( dir ) then return res; fi;
    for f in Filtered( DirectoryContents( dir ), f -> Length( f ) > 10 and f{[ Length( f ) - 9 .. Length( f ) ]} = "_codes.txt" ) do
        for line in SplitString( StringFile( Concatenation( dir, "/", f ) ), "\n" ) do
            w := SplitString( line, ";" );
            if Length( w ) >= 5 and Int( w[1] ) <> fail then
                res[ Int( w[1] ) ] := rec( idx := Int( w[1] ), code := Int( w[5] ) );
            fi;
        od;
    od;
    return res;
end;

FS39_R3aCheckNamed := function( name, idxs, outfile )
    local fam, idx, S, old;
    if IsList( name ) and not IsString( name ) then
        fam := FS39_R3aUnitCodes( name[1], name[2] );
        # a family without unit files (run in one piece): its family file
        if Length( fam ) = 0 then fam := FS39_ReadFamily( name[1], name[2] ); fi;
    else
        fam := FS39_ReadFamily( name, 0 );
    fi;
    old := BreakOnError; BreakOnError := false;
    for idx in idxs do
        if not IsBound( fam[ idx ] ) then
            FS39_AppendLine( outfile, Concatenation( String( idx ), ";error;no code for this group" ) );
            continue;
        fi;
        S := PcGroupCode( fam[ idx ].code, FS39_ORDER );
        FS39_R3aCheckOne( String( idx ), S, outfile );
    od;
    BreakOnError := old;
end;

FS39_R3aCheckFibre := function( specs, outfile )
    local pairs, keyR, Ms, R, s, x, S, old;
    pairs := rec(); keyR := fail; Ms := fail; R := fail;
    old := BreakOnError; BreakOnError := false;
    for s in specs do
        if not IsBound( pairs.( String( s[1] ) ) ) then pairs.( String( s[1] ) ) := FB_PairsP( s[1] ); fi;
        x := First( pairs.( String( s[1] ) ), y -> y[1] = s[2] );
        if keyR <> [ s[1], s[3] ] then
            R := SmallGroup( 3^( 9 - s[1] ), s[3] );
            Ms := FB_MaximalClasses( R, U -> true );
            keyR := [ s[1], s[3] ];
        fi;
        S := FB_FibreProducts( x[2], x[3], R, Ms[ s[4] ] )[ s[5] ];
        FS39_R3aCheckOne( JoinStringsWithSeparator( List( s, String ), ":" ), S, outfile );
    od;
    BreakOnError := old;
end;
