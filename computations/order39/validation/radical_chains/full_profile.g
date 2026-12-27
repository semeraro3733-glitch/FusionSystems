# Full timer profile of FS38_Cheap (plain, without the R3a wrapper) on samples of r4c4 parents.
out := Concatenation( FS39_PROF_OUT, "" );
PrintTo( out, "" );
picks := FS39_PROF_PICKS;   # list of [ unit, parent number, number of descendants to take ]
for p in picks do
    x := GRPS39_CLASS_MATRIX[4][4][ p[2] ];
    t := Runtime();
    desc := FS39_ParentDescendants( x );
    tg := Runtime() - t;
    n := Minimum( p[3], Length( desc ) );
    FS38_ResetTimers();
    t := Runtime(); st := [];
    for i in [ 1 .. n ] do
        r := FS39_CheapPlain( desc[i] );
        Add( st, r.status );
    od;
    t := Runtime() - t;
    AppendTo( out, "u", p[1], " parent ", p[2], " (", x[1], "#", x[2], ", ", Length( desc ), " descendants, generation ", tg, " ms): ",
              Int( t / n ), " ms per group over ", n, "; survive ", Number( st, s -> s = "survive" ), "\n  timers per group:" );
    for nm in RecNames( FS38_Timers ) do AppendTo( out, " ", nm, "=", Int( FS38_Timers.( nm ) / n ) ); od;
    AppendTo( out, "\n  counts per group:" );
    for nm in RecNames( FS38_Counts ) do AppendTo( out, " ", nm, "=", Int( 10 * FS38_Counts.( nm ) / n ) / 10.0 ); od;
    AppendTo( out, "\n" );
od;
QUIT;
