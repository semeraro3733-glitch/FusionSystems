# Stage 1a for one unit of the family q425: the descendants of 729#425 of order 3^9 that survive the filter of
# ladder/filt425.h (notes.md), without those whose only flag is II.0 (Lemma II.0 of notes.md: R is never essential).
# A unit is 3000 consecutive lines of work/q425/all.txt (the survivors of ladder/enum425 in the order of the ladder
# nodes, numbered 1, 2, ...); the input lines are "<idx> <39 digits of P> <mask> <node> <orbit size mod T>".
# Run with:  gap scripts/stage1a.g validation/r4c3_425/unit425.g -c 'FS39_Run425Unit( infile, outfile, codesfile ); QUIT;'
# outfile lines:  <idx>;<Stage 1a line as in the units of the families>;ms   (FS38_Line);
# codesfile lines (Stage 1a survivors):  <idx>;729;425;<node>;<code>   (PcGroupCode( code, 3^9 ) is the group), the
# format of the code files of the units, so that FS39_ReadFamily( "q425", 0 ) reads the survivors.
Read( FS39_Path( "validation/r4c3_425/param425.g" ) );
FS39_Run425Unit := function( infile, outfile, codesfile )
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
        P := List( [ 0 .. 12 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
        S0 := MakeS425( P );
        code := CodePcGroup( S0 );
        S := PcGroupCode( code, 3^9 );
        t := Runtime();
        if Size( S ) <> 3^9 or RankPGroup( S ) <> 4 or PClassPGroup( S ) <> 3 then
            line := Concatenation( String( idx ), ";error;rank or p-class not as expected" );
        else
            res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
            if res[1] then
                line := FS38_Line( idx, res[2] );
                if res[2].status = "survive" then
                    FS39_AppendLine( codesfile, Concatenation( String( idx ), ";729;425;", w[4], ";", String( code ) ) );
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
