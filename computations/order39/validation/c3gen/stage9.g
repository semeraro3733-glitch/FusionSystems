# Stage 1a for the U left over by the tier-1 filter (enum9 lines "R <2m digits of P> <ord3p> <node> <orbit size mod T>
# <candidate ids>"), the descendants S = Qs/U of order 3^9 with |P_2(S)| = 9 of SmallGroup(PORD, PID), 8 December 2026.
#   run: gap scripts/stage1a.g -c 'PORD := 2187; PID := 6577;' validation/c3gen/stage9.g \
#            -c 'FS39_Run9Unit( infile, first, last, outfile, codesfile ); QUIT;'
# infile lines first .. last (1-based line numbers; the index of a group is offset + its line number, offset 0 by
# default); outfile lines <idx>;<Stage 1a line>;ms (FS38_Line); codesfile lines (survivors):
# <idx>;<PORD>;<PID>;<ord3p>;<code> (ord3p = the 3'-part of |Aut(S)|, 1 iff Aut(S) is a 3-group; enum9 runs before
# 8 Dec 13:00 UTC wrote aut3 = 0/1 there instead).
# (The optional argument offset, from 8 December 2026 18:00 UTC, is used by run9s.sh for the family p9, whose indices
# run over all parents; see units9s_manifest.txt.)
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
FS39_Run9Unit := function( infile, first, last, outfile, codesfile, arg... )
    local done, l, w, idx, P, S0, code, S, t, res, line, old, cnt, lines, r, off;
    off := 0; if Length( arg ) > 0 then off := arg[1]; fi;
    done := [];
    if IsReadableFile( outfile ) then
        for l in SplitString( StringFile( outfile ), "\n" ) do
            w := SplitString( l, ";" );
            if Length( w ) > 1 and Int( w[1] ) <> fail then AddSet( done, Int( w[1] ) ); fi;
        od;
    fi;
    old := BreakOnError; BreakOnError := false;
    lines := SplitString( StringFile( infile ), "\n" ); cnt := 0;
    for idx in [ first .. Minimum( last, Length( lines ) ) ] do
        if off + idx in done then continue; fi;
        w := SplitString( lines[idx], " " );
        if w[1] <> "R" or Length( w[2] ) <> 2 * m then Error( "FS39_Run9Unit: bad line ", idx ); fi;
        P := List( [ 1 .. m ], i -> [ IntChar( w[2][2*i-1] ) - 48, IntChar( w[2][2*i] ) - 48 ] ) * one;
        S0 := MakeS9( P );
        code := CodePcGroup( S0 );
        S := PcGroupCode( code, 3^9 );
        t := Runtime();
        if Size( S ) <> 3^9 or RankPGroup( S ) <> d or PClassPGroup( S ) <> 3 or Size( PCentralSeries( S, 3 )[3] ) <> 9 then
            line := Concatenation( String( off + idx ), ";error;rank, p-class or |P_2(S)| not as expected" );
        else
            res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
            if res[1] then
                line := FS38_Line( off + idx, res[2] );
                if res[2].status = "survive" then
                    FS39_AppendLine( codesfile, Concatenation( String( off + idx ), ";", String( PORD ), ";", String( PID ), ";", w[3], ";", String( code ) ) );
                fi;
            else
                line := Concatenation( String( off + idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
            fi;
        fi;
        FS39_AppendLine( outfile, Concatenation( line, ";", String( Runtime() - t ) ) );
        cnt := cnt + 1;
    od;
    BreakOnError := old;
    return cnt;
end;
