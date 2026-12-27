#############################################################################
##
##  cheap_defer.g   Stage 1a (FS38_Cheap) without the automorphism group of
##                  the large candidates of high rank, for the groups whose
##                  Stage 1a exceeds the memory limit in AutomorphismGroupPGroup.
##
##  For some groups of order 3^9 (r3c5, unit u22: descendants of 3^8 #239230
##  and #239231) FS38_Cheap needs more than 10 GB, in the computation of
##  Aut(E) by AutomorphismGroupPGroup (autpgrp, the stabiliser computation of
##  matrstab.gi) for a candidate E of order 3^8 and rank 6, |Phi(E)| = 9.
##
##  FS39_CheapDefer( S, rmax ) runs FS38_Cheap( S ) with Aut(E) replaced, for
##  the candidates E with |E| > 3^6 and rank >= rmax, by a record which passes
##  every later test on E: the order tests (R2e) (an order divisible by 2 and
##  by every FS38_RequiredDivisor), the radical test FS38_RadicalTestGL (it
##  passes, with an insoluble image), and which makes a subgroup W
##  characteristic in E for (R3') only if W is in FS38_CharList( E ).  Such a
##  candidate is kept ("deferred"), so the surviving candidates are a superset
##  of those of FS38_Cheap.  The rejection rules (R3), (R3'), (R3a) only get
##  harder to satisfy for a superset (every candidate must contain W and have
##  it characteristic; a single candidate normal in S), so a rejection is
##  valid as it stands; its reason gets the note "[Aut(E) not computed for
##  ...]".  A group which survives with deferred candidates is not decided:
##  FS39_CheapDefer then raises an error (so the line of the group stays an
##  error line).  The candidates with |E| <= 3^6 are never deferred (their
##  Aut(E) orders are cached by FS38_AutSizeCache).
##
##  FS39_RecomputeGroupDeferred( r, c, idx, rmax ) is FS39_RecomputeGroup
##  (scripts/recompute_group.g) with FS39_CheapDefer( ., rmax ) for FS38_Cheap.
##
##  usage: gap -q -b -o 4g -l ";<repo>/gap" scripts/stage2.g scripts/unit1a.g scripts/recompute_group.g \
##             scripts/cheap_defer.g -c 'FS39_RecomputeGroupDeferred( 3, 5, 65220, 6 ); QUIT;'
##
if not IsBound( FS39_CheapOriginal ) then FS39_CheapOriginal := FS38_Cheap; fi;
FS39_CheapDefer := function( S, rmax )
    local savedA, savedR, savedC, deferred, res, note, d;
    deferred := [];
    savedA := AutomorphismGroupPGroup; savedR := FS38_RadicalTestGL; savedC := FS38_IsCharUnderAut;
    MakeReadWriteGlobal( "AutomorphismGroupPGroup" );
    AutomorphismGroupPGroup := function( arg )
        local E;
        E := arg[1];
        if Size( E ) > 729 and RankPGroup( E ) >= rmax then
            Add( deferred, [ Size( E ), RankPGroup( E ) ] );
            # 2 * 3^40 * 5 * 7 * 11 * 13 * 41 * 61 * 73: divisible by every FS38_RequiredDivisor
            return rec( size := 2 * 3^40 * 5 * 7 * 11 * 13 * 41 * 61 * 73, glAutos := [], agAutos := [], deferred := true );
        fi;
        return CallFuncList( savedA, arg );
    end;
    FS38_RadicalTestGL := function( E, N, Phi, a )
        if IsBound( a.deferred ) then return [ true, AlternatingGroup( 5 ) ]; fi;
        return savedR( E, N, Phi, a );
    end;
    FS38_IsCharUnderAut := function( a, W )
        if IsBound( a.deferred ) then return false; fi;
        return savedC( a, W );
    end;
    res := CALL_WITH_CATCH( FS39_CheapOriginal, [ S ] );
    AutomorphismGroupPGroup := savedA;
    MakeReadOnlyGlobal( "AutomorphismGroupPGroup" );
    FS38_RadicalTestGL := savedR; FS38_IsCharUnderAut := savedC;
    if not res[1] then Error( "FS39_CheapDefer: FS38_Cheap failed: ", res[2] ); fi;
    res := res[2];
    if Length( deferred ) = 0 then return res; fi;
    if res.status <> "reject" then
        Error( "FS39_CheapDefer: survives with deferred candidates (Aut(E) not computed) ", deferred );
    fi;
    note := " [Aut(E) not computed for the candidate(s) of order and rank";
    for d in deferred do note := Concatenation( note, " ", String( d[1] ), "/", String( d[2] ) ); od;
    res.reason := Concatenation( res.reason, note, ", kept as candidates]" );
    return res;
end;

FS39_RecomputeGroupDeferred := function( r, c, idx, rmax )
    local saved;
    saved := FS38_Cheap;
    FS38_Cheap := S -> FS39_CheapDefer( S, rmax );
    FS39_RecomputeGroup( r, c, idx );
    FS38_Cheap := saved;
end;

# Stage 1a with FS39_CheapDefer( ., rmax ) for the groups idxs of a family given by its name (e.g.
# "q9302", whose groups are read from data/groups/<name>.txt), lines appended to file (index;result;...;ms;
# an error, e.g. a survivor with deferred candidates, gives an error line)
FS39_RerunNamedDeferred := function( name, idxs, rmax, file )
    local fam, idx, S, t, res, line, old;
    fam := FS39_ReadFamily( name, 0 );
    old := BreakOnError; BreakOnError := false;
    for idx in idxs do
        S := PcGroupCode( fam[ idx ].code, FS39_ORDER );
        t := Runtime();
        res := CALL_WITH_CATCH( FS39_CheapDefer, [ S, rmax ] );
        if res[1] then
            line := FS38_Line( idx, res[2] );
        else
            line := Concatenation( String( idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
        fi;
        FS39_AppendLine( file, Concatenation( line, ";", String( Runtime() - t ) ) );
    od;
    BreakOnError := old;
end;
