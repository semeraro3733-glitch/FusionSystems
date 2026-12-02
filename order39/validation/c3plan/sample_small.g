# Random descendants of order 3^9 from the parents of order 3^8 of the family r<R>c3 (2 December 2026): NPAR random
# parents (seed SEED), up to NPER random descendants of each (PqDescendants, step size 1), Stage 1a (FS38_Cheap as in
# scripts/unit1a.g) on each, with the time.
#   run: gap scripts/unit1a.g -c 'R := 4; NPAR := 20; NPER := 5; SEED := 1;' work/c3plan/sample_small.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( SEED ) then SEED := 1; fi;
OUT := FS39_Path( Concatenation( "work/c3plan/sample_r", String( R ), "c3_6561.out" ) );
OUTS := OutputTextFile( OUT, true ); SetPrintFormattingStatus( OUTS, false );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
pl := Filtered( GRPS39_CLASS_MATRIX[R][3], x -> x[1] = 6561 );
AppendTo( OUTS, "# r", R, "c3, parents of order 6561: ", Length( pl ), " parents, ", Sum( pl, x -> x[3] ), " groups; seed ", SEED, "\n" );
stat := rec(); tt := 0; ng := 0;
for j in [ 1 .. NPAR ] do
    x := Random( pl );
    Q := SmallGroup( x[1], x[2] );
    desc := PqDescendants( Q : StepSize := 1 );
    desc := Filtered( desc, S -> RankPGroup( S ) = R and PClassPGroup( S ) = 3 );
    if Length( desc ) <> x[3] then Error( "count" ); fi;
    for i in Set( List( [ 1 .. Minimum( NPER, x[3] ) ], k -> Random( [ 1 .. x[3] ] ) ) ) do
        S := PcGroupCode( CodePcGroup( desc[i] ), 3^9 );
        t := Runtime();
        res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
        t := Runtime() - t; tt := tt + t; ng := ng + 1;
        if res[1] then line := FS38_Line( i, res[2] ); else line := Concatenation( String( i ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) ); fi;
        w := SplitString( line, ";" );
        key := w[2];
        if w[2] = "reject" then key := Concatenation( "reject;", w[3] ); fi;
        key := ReplacedString( ReplacedString( ReplacedString( ReplacedString( key, " ", "_" ), ";", "_" ), "(", "" ), ")", "" );
        if not IsBound( stat.( key ) ) then stat.( key ) := 0; fi;
        stat.( key ) := stat.( key ) + 1;
        AppendTo( OUTS, x[1], "#", x[2], " (", x[3], ") age ", i, ": ", line, ";", t, ";|Z|=", Size( Centre( S ) ), "\n" );
    od;
od;
AppendTo( OUTS, "# ", ng, " groups, ", tt, " ms (seed ", SEED, "): ", stat, "\n" );
QUIT;
