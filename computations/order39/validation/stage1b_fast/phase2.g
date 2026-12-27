# r4c3 cost estimate, phase 2 (7 December 2026): Stage 1b and Stage 2 on the Stage 1a survivors of phase 1, as in
# scripts/stage1b2_batch.g (the candidates of Stage 1a computed once with the reference FS38_Cheap of stage1b.g, the
# random sources reset as in a fresh process), with the logs of Stage 2 in a scratch directory.
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1b.g" ) );
Read( FS39_Path( "scripts/stage2_batch.g" ) );
FS39_S2Phase2 := function( infile, out, logdir )
    local st1, st2, inner, memo, lines, l, w, label, S, tc, ch, after1, after2, t, pre, res, line, t2, res2, old, s;
    st1 := State( GlobalMersenneTwister ); st2 := State( GlobalRandomSource );
    inner := FS38_Cheap; memo := fail;
    FS38_Cheap := function( X )
        if memo <> fail and IsIdenticalObj( memo[1], X ) then return memo[2]; fi;
        return inner( X );
    end;
    old := BreakOnError; BreakOnError := false;
    lines := Filtered( SplitString( StringFile( infile ), "\n" ), x -> Length( x ) > 0 );
    for l in lines do
        w := SplitString( l, ";" );
        label := Concatenation( "p", w[1], "_", w[2] );
        Reset( GlobalMersenneTwister, st1 ); Reset( GlobalRandomSource, st2 );
        S := PcGroupCode( Int( w[3] ), FS39_ORDER );
        tc := Runtime();
        ch := CALL_WITH_CATCH( inner, [ S ] );
        tc := Runtime() - tc;
        if ch[1] then memo := [ S, ch[2] ]; else memo := fail; fi;
        after1 := State( GlobalMersenneTwister ); after2 := State( GlobalRandomSource );
        t := Runtime();
        pre := CALL_WITH_CATCH( FS39_PreFilter1b, [ S ] );
        if pre[1] and pre[2] <> fail then
            FS39_AppendLine( out, Concatenation( label, ";1b reject (pre-filter);", ReplacedString( pre[2], ";", "," ), ";", String( Runtime() - t + tc ), " ms" ) );
            memo := fail; continue;
        fi;
        res := CALL_WITH_CATCH( FS38_Stage1b, [ S ] );
        if not res[1] then
            FS39_AppendLine( out, Concatenation( label, ";1b error;", ReplacedString( String( res[2] ), "\n", " " ) ) );
            memo := fail; continue;
        fi;
        res[2].time := res[2].time + tc;
        line := ReplacedString( FS38_Stage1bLine( 0, res[2] ), "\n", " " );
        if res[2].status <> "survive" then
            FS39_AppendLine( out, Concatenation( label, ";1b;", line ) );
            memo := fail; continue;
        fi;
        Reset( GlobalMersenneTwister, after1 ); Reset( GlobalRandomSource, after2 );
        t2 := Runtime();
        res2 := CALL_WITH_CATCH( FS39_Stage2, [ S, Concatenation( "the group ", label, " of r4c3" ),
                    Concatenation( logdir, "/", label, ".log" ), Concatenation( logdir, "/", label, "_ckpt.txt" ) ] );
        t2 := Runtime() - t2;
        if res2[1] then
            s := Concatenation( label, ";1b;", line, ";2;k=", String( Length( res2[2].descriptions ) ), ";", String( t2 ), " ms" );
            if res2[2].incomplete then s := Concatenation( s, ";INCOMPLETE" ); fi;
            if Length( res2[2].descriptions ) > 0 then s := Concatenation( s, ";", JoinStringsWithSeparator( res2[2].descriptions, " | " ) ); fi;
        else
            s := Concatenation( label, ";1b;", line, ";2;error;", ReplacedString( String( res2[2] ), "\n", " " ), ";", String( t2 ), " ms" );
        fi;
        FS39_AppendLine( out, s );
        memo := fail;
    od;
    BreakOnError := old;
    FS38_Cheap := inner;
end;
