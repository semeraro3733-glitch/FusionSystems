# Stage 1a and the prefilter of Stage 1b for one unit of the family q425, in one GAP process (from 8 December 2026,
# about 21:30 UTC; notes.md, section "State of the reduction").  The input and the two outputs of unit425.g are the
# same; in addition, for each survivor of Stage 1a the prefilter of Stage 1b (FS39_PreFilter1b of scripts/stage1b.g:
# the filters pattern32.g and e34.g with (R3a), (R3), (R3'), then the characteristic-subgroup test of the package) is
# run on the same group object with the candidates of Stage 1a just computed, and a rejection is written to prefile
# as the line of Stage 1b that scripts/stage1b2_batch.g writes for it (idx;reject;|Aut(S)|=not computed;reason;;ms,
# here with the time of the prefilter alone).  Survivors of Stage 1a that the prefilter keeps get no such line;
# Stage 1b and Stage 2 of these are left to scripts/helper_follow.sh q425, as before.  So for a survivor the
# candidates of Stage 1a are computed once instead of twice (about 3 s of 5 s of the batch per survivor).
# It runs in the context of scripts/stage1b2_batch.g, whose Stage 1a (FS38_Cheap with the shortcuts with the same
# outcome) gives the lines of scripts/stage1a.g without its caches (checked on whole units: validation/r4c3_425/
# prefilter_char/README.md).
# Run with:
#   gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g validation/r4c3_425/unit425b.g \
#       -c 'FS39_Run425UnitB( infile, outfile, codesfile, prefile ); QUIT;'
Read( FS39_Path( "validation/r4c3_425/param425.g" ) );
# (9 December 2026, from 10:40 UTC) Stage 1a in two passes (scripts/stage1a_lazy.g: rule (R3) before the
# automorphism step, and |Aut(E)| kept under the presentation of E), with the candidate cache of scripts/stage1a_cache.g
# (its chain cache off).  The same decisions as before and the same lines for the survivors; a rejection may name (R3)
# with the note "[(R3) before the automorphism step; ...]" instead of "no candidate essential subgroup" or another
# subgroup (validation/stage1a_lazy/README.md).  FS39_Q425_LAZY := false before this file is read: as before.
if not IsBound( FS39_Q425_LAZY ) then FS39_Q425_LAZY := true; fi;
if FS39_Q425_LAZY = true then
    FS39_CHAIN_CACHE := false;
    Read( FS39_Path( "scripts/stage1a_cache.g" ) );
    Read( FS39_Path( "scripts/stage1a_lazy.g" ) );
fi;
# (9 December 2026) the groups whose only flag disappears with the refinement of test I.2-4 (notes.md, "Refinement of
# I.2-4"; i24/new0_idx.txt): their Stage 1a line is a rejection with that reason, without computing them
FS39_Q425_I24 := [];
if IsReadableFile( FS39_Path( "validation/r4c3_425/i24/new0_idx.txt" ) ) then
    FS39_Q425_I24 := Set( List( Filtered( SplitString( StringFile( FS39_Path( "validation/r4c3_425/i24/new0_idx.txt" ) ), "\n" ),
                                          l -> l <> "" ), Int ) );
fi;
# (9 December 2026, second step) the groups whose only flag disappears with the transvection lemma of test I.2-4
# (notes.md, "Refinement of I.2-4, second step"; i24/new0b_idx.txt)
FS39_Q425_I24B := [];
if IsReadableFile( FS39_Path( "validation/r4c3_425/i24/new0b_idx.txt" ) ) then
    FS39_Q425_I24B := Set( List( Filtered( SplitString( StringFile( FS39_Path( "validation/r4c3_425/i24/new0b_idx.txt" ) ), "\n" ),
                                           l -> l <> "" ), Int ) );
fi;
FS39_Run425UnitB := function( infile, outfile, codesfile, prefile )
    local done, l, w, idx, d, P, S0, code, S, t, ta, res, line, old, n, inner, memo, pre, t1;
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
    n := 0;
    for l in SplitString( StringFile( infile ), "\n" ) do
        w := SplitString( l, " " );
        if Length( w ) < 4 then continue; fi;
        idx := Int( w[1] );
        if idx in done then continue; fi;
        if idx in FS39_Q425_I24 then
            FS39_AppendLine( outfile, Concatenation( String( idx ), ";reject;I.2-4 refinement: the only possible Z-mover ",
                "(B2(c), rk 1, a normalizing E) is excluded by pattern32 (validation/r4c3_425/notes.md);0" ) );
            n := n + 1;
            continue;
        fi;
        if idx in FS39_Q425_I24B then
            FS39_AppendLine( outfile, Concatenation( String( idx ), ";reject;I.2-4 transvection lemma: the only possible Z-mover ",
                "(B2(c), rk 1, r0 a transvection on E/Phi(E)) is not essential (validation/r4c3_425/notes.md);0" ) );
            n := n + 1;
            continue;
        fi;
        d := List( w[2], c -> IntChar( c ) - 48 );
        P := List( [ 0 .. 12 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
        S0 := MakeS425( P );
        code := CodePcGroup( S0 );
        S := PcGroupCode( code, 3^9 );
        t := Runtime();
        if Size( S ) <> 3^9 or RankPGroup( S ) <> 4 or PClassPGroup( S ) <> 3 then
            line := Concatenation( String( idx ), ";error;rank or p-class not as expected" );
            ta := Runtime() - t;
        else
            res := CALL_WITH_CATCH( inner, [ S ] );
            ta := Runtime() - t;
            if res[1] then
                line := FS38_Line( idx, res[2] );
                if res[2].status = "survive" then
                    FS39_AppendLine( codesfile, Concatenation( String( idx ), ";729;425;", w[4], ";", String( code ) ) );
                    memo := [ S, res[2] ];
                    t1 := Runtime();
                    pre := CALL_WITH_CATCH( FS39_PreFilter1b, [ S ] );
                    memo := fail;
                    if pre[1] and pre[2] <> fail then
                        FS39_AppendLine( prefile, Concatenation( String( idx ), ";reject;|Aut(S)|=not computed;",
                                         ReplacedString( pre[2], ";", "," ), ";;", String( Runtime() - t1 ) ) );
                    fi;
                fi;
            else
                line := Concatenation( String( idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
            fi;
        fi;
        FS39_AppendLine( outfile, Concatenation( line, ";", String( ta ) ) );
        n := n + 1;
    od;
    BreakOnError := old;
    FS38_Cheap := inner;
    return n;
end;
