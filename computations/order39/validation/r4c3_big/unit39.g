# Stage 1a for one unit of the families q469 (later q453, q440): the descendants of 729#PID of order 3^9 with
# |P_2(S)| = 27 that survive the filter of filt39.h (notes.md).  Input lines "<idx> <36 digits of P> <mask> <node>
# <orbit size mod T>" (the survivors of enum39, numbered in the order of the ladder nodes).  8 December 2026.
# Run with:  gap scripts/stage1a.g validation/r4c3_big/unit39.g -c 'FS39_Run39Unit( pid, infile, outfile, codesfile ); QUIT;'
# outfile lines:  <idx>;<Stage 1a line as in the units of the families>;ms   (FS38_Line);
# codesfile lines (Stage 1a survivors):  <idx>;729;<pid>;<node>;<code>   (PcGroupCode( code, 3^9 ) is the group).
Read( FS39_Path( "validation/r4c3_big/par39.g" ) );
FS39_Run39Unit := function( pid, infile, outfile, codesfile )
    local done, l, w, idx, d, P, S0, code, S, t, res, line, old, n;
    done := [];
    if IsReadableFile( outfile ) then
        for l in SplitString( StringFile( outfile ), "\n" ) do
            w := SplitString( l, ";" );
            if Length( w ) > 1 and Int( w[1] ) <> fail then AddSet( done, Int( w[1] ) ); fi;
        od;
    fi;
    old := BreakOnError; BreakOnError := false;
    n := 0;
    for l in SplitString( StringFile( infile ), "\n" ) do
        w := SplitString( l, " " );
        if Length( w ) < 4 then continue; fi;
        idx := Int( w[1] );
        if idx in done then continue; fi;
        d := List( w[2], c -> IntChar( c ) - 48 );
        if Length( d ) <> 36 then Error( "FS39_Run39Unit: bad line ", l ); fi;
        P := List( [ 0 .. 11 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
        S0 := MakeS39( pid, P );
        code := CodePcGroup( S0 );
        S := PcGroupCode( code, 3^9 );
        t := Runtime();
        if Size( S ) <> 3^9 or RankPGroup( S ) <> 4 or PClassPGroup( S ) <> 3 or Size( PCentralSeries( S, 3 )[3] ) <> 27 then
            line := Concatenation( String( idx ), ";error;rank, p-class or |P_2(S)| not as expected" );
        else
            res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
            if res[1] then
                line := FS38_Line( idx, res[2] );
                if res[2].status = "survive" then
                    FS39_AppendLine( codesfile, Concatenation( String( idx ), ";729;", String( pid ), ";", w[4], ";", String( code ) ) );
                fi;
            else
                line := Concatenation( String( idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
            fi;
        fi;
        FS39_AppendLine( outfile, Concatenation( line, ";", String( Runtime() - t ) ) );
        n := n + 1;
    od;
    BreakOnError := old;
    return n;
end;
