out := "/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/prof/r4c4_sample.txt";
PrintTo( out, "" );
for p in FS39_SamplePicks do
    x := GRPS39_CLASS_MATRIX[4][4][ p[2] ];
    desc := PqDescendants( SmallGroup( x[1], x[2] ) : StepSize := 9 - LogInt( x[1], 3 ) );
    n := Minimum( 10, Length( desc ) );
    FS38_ResetTimers();
    t := Runtime();
    for i in [ 1 .. n ] do FS39_CheapPlain( Image( IsomorphismPcGroup( desc[i] ) ) ); od;
    t := Runtime() - t;
    AppendTo( out, "u", p[1], " parent ", p[2], " (", x[1], "#", x[2], ", ", Length( desc ), " descendants): ", Int( t / n ), " ms per group; aut ",
              Int( FS38_Timers.aut / n ), ", chain ", Int( FS38_Timers.chain / n ), ", frattini ", Int( FS38_Timers.frattini / n ), "\n" );
od;
QUIT;
