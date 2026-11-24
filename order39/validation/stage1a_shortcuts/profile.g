# Timer profile of FS38_Cheap (plain, without the R3a wrapper) on samples of parents.
# FS39_PROF_PICKS: list of [ unit, rank, class, parent, first descendant, number ]
out := Concatenation( FS39_PROF_OUT, "" );
PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    t := Runtime();
    desc := FS39_ParentDescendants( x );
    tg := Runtime() - t;
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    FS38_ResetTimers();
    t := Runtime(); st := [];
    for i in rng do
        r := FS39_CheapPlain( desc[i] );
        Add( st, r.status );
    od;
    t := Runtime() - t;
    n := Length( rng );
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " (", x[1], "#", x[2], ", ", Length( desc ), " descendants, generation ", tg, " ms), descendants ", rng[1], "-", rng[n], ": ",
              Int( t / n ), " ms per group over ", n, "; survive ", Number( st, s -> s = "survive" ), "\n  timers per group:" );
    for nm in RecNames( FS38_Timers ) do AppendTo( out, " ", nm, "=", Int( FS38_Timers.( nm ) / n ) ); od;
    AppendTo( out, "\n  counts per group:" );
    for nm in RecNames( FS38_Counts ) do AppendTo( out, " ", nm, "=", Int( 10 * FS38_Counts.( nm ) / n ) / 10.0 ); od;
    AppendTo( out, "\n" );
od;
QUIT;
