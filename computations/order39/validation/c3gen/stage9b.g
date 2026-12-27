# Stage 1a and the prefilter of Stage 1b for the U left over by the tier-1 filter (family p9), in one GAP process
# (9 December 2026; the same scheme as validation/r4c3_425/unit425b.g for the family q425).  The input and the two
# outputs are those of FS39_Run9Unit (stage9.g); in addition, for each survivor of Stage 1a the prefilter of Stage 1b
# (FS39_PreFilter1b of scripts/stage1b.g: the filters pattern32.g and e34.g with (R3a), (R3), (R3'), then the
# characteristic-subgroup test of the package) is run on the same group object with the candidates of Stage 1a just
# computed, and a rejection is written to prefile as the line of Stage 1b that scripts/stage1b2_batch.g writes for it
# (idx;reject;|Aut(S)|=not computed;reason;;ms, here with the time of the prefilter alone).  Survivors of Stage 1a that
# the prefilter keeps get no such line; Stage 1b and Stage 2 of these are left to scripts/helper_follow.sh p9, as
# before.  So for a survivor the candidates of Stage 1a are computed once instead of twice.
# It runs in the context of scripts/stage1b2_batch.g, whose Stage 1a (FS38_Cheap with the shortcuts with the same
# outcome) gives the lines of scripts/stage1a.g without its caches; for p9 this was checked on whole units
# (validation/c3gen/stage9b_check/README.md).
# Run with:
#   gap -q -b -o 2g -l ";<repo>/gap" scripts/stage1b2_batch.g -c 'PORD := 2187; PID := 6010;' validation/c3gen/stage9.g \
#       validation/c3gen/stage9b.g -c 'FS39_Run9UnitB( infile, first, last, outfile, codesfile, prefile, offset ); QUIT;'
# (9 December 2026, from 10:40 UTC) Stage 1a in two passes (scripts/stage1a_lazy.g: rule (R3) before the
# automorphism step, and |Aut(E)| kept under the presentation of E), with the candidate cache of scripts/stage1a_cache.g
# (its chain cache off), as for the family q425.  The same decisions, the same lines for the survivors and the same
# lines of the prefilter; a rejection by (R3) may carry the note "[(R3) before the automorphism step; ...]"
# (validation/stage1a_lazy/README.md: 7-15% faster on 80 groups of 2187#6010 and #9134).  FS39_P9_LAZY := false before
# this file is read: as before.
if not IsBound( FS39_P9_LAZY ) then FS39_P9_LAZY := true; fi;
if FS39_P9_LAZY = true then
    FS39_CHAIN_CACHE := false;
    Read( FS39_Path( "scripts/stage1a_cache.g" ) );
    Read( FS39_Path( "scripts/stage1a_lazy.g" ) );
fi;
FS39_Run9UnitB := function( infile, first, last, outfile, codesfile, prefile, off )
    local done, l, w, idx, P, S0, code, S, t, res, line, old, cnt, lines, inner, memo, pre, t1;
    done := [];
    if IsReadableFile( outfile ) then
        for l in SplitString( StringFile( outfile ), "\n" ) do
            w := SplitString( l, ";" );
            if Length( w ) > 1 and Int( w[1] ) <> fail then AddSet( done, Int( w[1] ) ); fi;
        od;
    fi;
    # during the prefilter FS38_Cheap returns the record of Stage 1a of the group just computed (as in
    # FS39_RunStage1b2Batch)
    inner := FS38_Cheap; memo := fail;
    FS38_Cheap := function( X )
        if memo <> fail and IsIdenticalObj( memo[1], X ) then return memo[2]; fi;
        return inner( X );
    end;
    old := BreakOnError; BreakOnError := false;
    lines := SplitString( StringFile( infile ), "\n" ); cnt := 0;
    for idx in [ first .. Minimum( last, Length( lines ) ) ] do
        if off + idx in done then continue; fi;
        w := SplitString( lines[idx], " " );
        if w[1] <> "R" or Length( w[2] ) <> 2 * m then BreakOnError := old; FS38_Cheap := inner; Error( "FS39_Run9UnitB: bad line ", idx ); fi;
        P := List( [ 1 .. m ], i -> [ IntChar( w[2][2*i-1] ) - 48, IntChar( w[2][2*i] ) - 48 ] ) * one;
        S0 := MakeS9( P );
        code := CodePcGroup( S0 );
        S := PcGroupCode( code, 3^9 );
        t := Runtime();
        if Size( S ) <> 3^9 or RankPGroup( S ) <> d or PClassPGroup( S ) <> 3 or Size( PCentralSeries( S, 3 )[3] ) <> 9 then
            line := Concatenation( String( off + idx ), ";error;rank, p-class or |P_2(S)| not as expected" );
            t1 := Runtime() - t;
        else
            res := CALL_WITH_CATCH( inner, [ S ] );
            t1 := Runtime() - t;
            if res[1] then
                line := FS38_Line( off + idx, res[2] );
                if res[2].status = "survive" then
                    FS39_AppendLine( codesfile, Concatenation( String( off + idx ), ";", String( PORD ), ";", String( PID ), ";", w[3], ";", String( code ) ) );
                    memo := [ S, res[2] ];
                    t := Runtime();
                    pre := CALL_WITH_CATCH( FS39_PreFilter1b, [ S ] );
                    memo := fail;
                    if pre[1] and pre[2] <> fail then
                        FS39_AppendLine( prefile, Concatenation( String( off + idx ), ";reject;|Aut(S)|=not computed;",
                                         ReplacedString( pre[2], ";", "," ), ";;", String( Runtime() - t ) ) );
                    fi;
                fi;
            else
                line := Concatenation( String( off + idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
            fi;
        fi;
        FS39_AppendLine( outfile, Concatenation( line, ";", String( t1 ) ) );
        cnt := cnt + 1;
    od;
    BreakOnError := old;
    FS38_Cheap := inner;
    return cnt;
end;
