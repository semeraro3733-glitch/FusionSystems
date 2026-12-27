# Speed and selectivity of the Z-mover pre-test (validation/c3plan/zpre.g) on random groups of 3-class 3 with
# |P_2(S)| = 3 (2 December 2026).
#   MODE "gen":  NPAR random parents of order 3^8 of r<R>c3 (seed SEED), up to NPER random descendants each;
#                writes "parent;age;code" lines to validation/c3plan/zpre_sample_r<R>.txt
#   MODE "full": Stage 1a (FS38_Cheap) on each group of the sample, with the time
#   MODE "pre":  FS39_ZMoverPre, then FS38_Cheap only if the pre-test keeps the group, with the times
#   MODE "known": the pre-test on r6c3.52310 (20 systems; it must be kept) and the Stage 1b survivors of r6c3
#                with |P_2(S)| = 3
# run as: gap -q -b -o 3g -l ";/home/user/fusionsystems/gap" scripts/unit1a.g -c 'MODE := "gen"; R := 5; ...' \
#           validation/c3plan/zpre_speed.g < /dev/null
SetPrintFormattingStatus( "*stdout*", false );
Read( FS39_Path( "validation/c3plan/zpre.g" ) );
if not IsBound( SEED ) then SEED := 1; fi;
if IsBound( R ) then SAMPLE := FS39_Path( Concatenation( "validation/c3plan/zpre_sample_r", String( R ), ".txt" ) ); fi;
if MODE = "gen" then
    # parents chosen with probability proportional to their number of descendants, so that the sample is uniform
    # over the groups; the descendants of a parent are streamed to a file (scripts/gen_descendants_stream.g)
    Read( FS39_Path( "scripts/gen_descendants_stream.g" ) );
    Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
    OUTS := OutputTextFile( SAMPLE, false ); SetPrintFormattingStatus( OUTS, false );
    pl := Filtered( GRPS39_CLASS_MATRIX[R][3], x -> x[1] = 6561 );
    cum := []; tot := 0;
    for x in pl do tot := tot + x[3]; Add( cum, tot ); od;
    TMP := FS39_Path( Concatenation( "work/c3plan/zpre_stream_r", String( R ), ".txt" ) );
    for j in [ 1 .. NPAR ] do
        k := Random( [ 1 .. tot ] );
        x := pl[ PositionProperty( cum, c -> c >= k ) ];
        FS39_StreamDescendants( x[1], x[2], x[3], TMP );
        lines := Filtered( SplitString( StringFile( TMP ), "\n" ), l -> Length( l ) > 0 and l[1] <> 'D' );
        if Length( lines ) <> x[3] then Error( "count" ); fi;
        for i in Set( List( [ 1 .. Minimum( NPER, x[3] ) ], k -> Random( [ 1 .. x[3] ] ) ) ) do
            w := SplitString( lines[i], ";" );
            AppendTo( OUTS, x[1], "#", x[2], ";", w[1], ";", w[2], "\n" );
        od;
    od;
    CloseStream( OUTS );
elif MODE = "full" or MODE = "pre" then
    OUT := FS39_Path( Concatenation( "work/c3plan/zpre_", MODE, "_r", String( R ), ".out" ) );
    PrintTo( OUT, "" );
    tt := 0; ng := 0; npre := 0; nsurv := 0;
    for line in SplitString( StringFile( SAMPLE ), "\n" ) do
        w := SplitString( line, ";" );
        if Length( w ) < 3 then continue; fi;
        S := PcGroupCode( Int( w[3] ), 3^9 );
        ng := ng + 1;
        if MODE = "pre" then
            t := Runtime(); p := FS39_ZMoverPre( S ); t1 := Runtime() - t; tt := tt + t1;
            if p = "reject" then
                npre := npre + 1;
                AppendTo( OUT, w[1], ";", w[2], ";pre:reject;", t1, "\n" );
                continue;
            fi;
        else
            p := "-"; t1 := 0;
        fi;
        t := Runtime();
        res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
        t2 := Runtime() - t; tt := tt + t2;
        if res[1] then l := FS38_Line( 0, res[2] ); else l := "0;error;"; fi;
        if res[1] and res[2].status = "survive" then nsurv := nsurv + 1; fi;
        AppendTo( OUT, w[1], ";", w[2], ";pre:", p, ";", t1, ";", l{[ 3 .. Minimum( Length( l ), 200 ) ]}, ";", t2, "\n" );
    od;
    AppendTo( OUT, "# ", MODE, ": ", ng, " groups, ", tt, " ms, ", npre, " rejected by the pre-test, ", nsurv,
              " survive Stage 1a; counts ", FS39_ZP_Counts, "\n" );
elif MODE = "known" then
    OUT := FS39_Path( "work/c3plan/zpre_known.out" );
    PrintTo( OUT, "" );
    s1b := [];
    for line in SplitString( StringFile( FS39_Path( "data/stage1b/r6c3.txt" ) ), "\n" ) do
        w := SplitString( line, ";" );
        if Length( w ) > 1 and Int( w[1] ) <> fail and w[2] = "survive" then AddSet( s1b, Int( w[1] ) ); fi;
    od;
    n3 := 0; nrej := 0;
    for line in SplitString( StringFile( FS39_Path( "data/groups/r6c3.txt" ) ), "\n" ) do
        w := SplitString( line, ";" );
        if Length( w ) < 5 then continue; fi;
        idx := Int( w[1] );
        if not idx in s1b and idx <> 52310 then continue; fi;
        S := PcGroupCode( Int( w[5] ), 3^9 );
        t := Runtime(); p := FS39_ZMoverPre( S ); t := Runtime() - t;
        if p = fail then continue; fi;
        n3 := n3 + 1;
        if p = "reject" then nrej := nrej + 1; fi;
        if idx = 52310 then
            if p = "keep" then AppendTo( OUT, "r6c3.52310 kept by the pre-test (as it must be)\n" );
            else AppendTo( OUT, "ERROR: r6c3.52310 rejected by the pre-test\n" ); fi;
        fi;
        AppendTo( OUT, idx, ";", p, ";", t, "\n" );
    od;
    AppendTo( OUT, "# r6c3 Stage 1b survivors (and 52310) with |P_2(S)| = 3: ", n3, ", rejected by the pre-test: ", nrej,
              "; counts ", FS39_ZP_Counts, "\n" );
fi;
QUIT;
