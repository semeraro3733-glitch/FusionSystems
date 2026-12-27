# Validation and selectivity of validation/c3plan/c3pre.g.
#  MODE "r6c3": all Stage 1a survivors of r6c3 (data/groups/r6c3.txt), with the Stage 1b/2 outcome from the
#    stage files: the pre-test must not reject r6c3.52310 (20 systems); report every group it rejects that
#    survived Stage 1b.
#  MODE "sample": random descendants of PORD#PID (as validation/c3plan/sample_parent.g), pre-test and FS38_Cheap
#    with times.
SetPrintFormattingStatus( "*stdout*", false );
Read( FS39_Path( "validation/c3plan/c3pre.g" ) );
if MODE = "r6c3" then
    OUT := FS39_Path( "work/c3plan/c3pre_r6c3.out" );
    PrintTo( OUT, "" );
    s1b := [];
    if IsReadableFile( FS39_Path( "data/stage1b/r6c3.txt" ) ) then
        for line in SplitString( StringFile( FS39_Path( "data/stage1b/r6c3.txt" ) ), "\n" ) do
            w := SplitString( line, ";" );
            if Length( w ) > 1 and Int( w[1] ) <> fail and w[2] = "survive" then AddSet( s1b, Int( w[1] ) ); fi;
        od;
    fi;
    nrej := 0; nrej1b := 0; t := 0;
    for line in SplitString( StringFile( FS39_Path( "data/groups/r6c3.txt" ) ), "\n" ) do
        w := SplitString( line, ";" );
        if Length( w ) < 5 then continue; fi;
        idx := Int( w[1] );
        S := PcGroupCode( Int( w[5] ), 3^9 );
        t0 := Runtime(); r := FS39_C3Pre( S ); t := t + Runtime() - t0;
        if r <> fail then
            nrej := nrej + 1;
            if idx in s1b then nrej1b := nrej1b + 1; AppendTo( OUT, idx, ";rejected by the pre-test;", r, ";Stage 1b survivor\n" ); fi;
            if idx = 52310 then AppendTo( OUT, "ERROR: r6c3.52310 rejected: ", r, "\n" ); fi;
        elif idx = 52310 then AppendTo( OUT, "r6c3.52310 kept by the pre-test (as it must be)\n" );
        fi;
    od;
    AppendTo( OUT, "# r6c3 Stage 1a survivors: ", nrej, " rejected by the pre-test (", nrej1b, " of them Stage 1b survivors; ",
              Length( s1b ), " Stage 1b survivors known); ", t, " ms; counts ", FS39_C3PreCounts, "\n" );
else
    OUT := FS39_Path( Concatenation( "work/c3plan/c3pre_", String( PORD ), "_", String( PID ), ".out" ) );
    OUTS := OutputTextFile( OUT, true ); SetPrintFormattingStatus( OUTS, false );
    Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
    Q := SmallGroup( PORD, PID );
    n := Length( Factors( PORD ) ); s := 9 - n;
    Qs := PqPCover( Q );
    pc := Pcgs( Qs );
    mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
    N0 := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
    vec := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * One( GF( 3 ) );
    Nb := List( GeneratorsOfGroup( N0 ), vec );
    k := 0; tp := 0; tf := 0; bad := 0; stat := rec();
    while k < NSAMPLE do
        U := RandomMat( m - s, m, GF( 3 ) );
        if RankMat( U ) <> m - s or RankMat( Concatenation( U, Nb ) ) <> m then continue; fi;
        k := k + 1;
        Ug := Subgroup( Qs, List( U, v -> Product( [ 1 .. m ], i -> mg[i]^IntFFE( v[i] ) ) ) );
        S := Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) );
        S := PcGroupCode( CodePcGroup( S ), 3^9 );
        t0 := Runtime(); r := FS39_C3Pre( S ); t1 := Runtime() - t0; tp := tp + t1;
        t0 := Runtime(); res := FS38_Cheap( S ); t2 := Runtime() - t0; tf := tf + t2;
        if r <> fail and res.status <> "reject" then bad := bad + 1; fi;
        AppendTo( OUTS, k, ";pre:", r, ";", t1, ";Stage 1a:", res.status, ";", t2, "\n" );
    od;
    AppendTo( OUTS, "# ", NSAMPLE, " groups: pre-test ", tp, " ms, Stage 1a ", tf, " ms; pre-test rejects kept by Stage 1a: ", bad, "; counts ", FS39_C3PreCounts, "\n" );
fi;
QUIT;
