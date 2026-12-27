# Stage 1a timers (FS38_Timers) on q425 survivors, in the context of stage1b2_batch.g (as unit425b.g)
FS38_ResetTimers();
n := 0; t := Runtime();
for l in SplitString( StringFile( "validation/r4c3_425/prefilter_char/canon_in.txt" ), "\n" ) do
    w := SplitString( l, ";" );
    if Length( w ) < 5 then continue; fi;
    S := PcGroupCode( Int( w[5] ), 3^9 );
    r := FS38_Cheap( S );
    n := n + 1;
od;
t := Runtime() - t;
Print( "groups ", n, ", ms per group ", Int( t / n ), "\n" );
Print( "timers (ms per group): ", List( Filtered( RecNames( FS38_Timers ), nm -> FS38_Timers.( nm ) > 0 ), nm -> [ nm, Int( FS38_Timers.( nm ) / n ) ] ), "\n" );
Print( "counts: ", List( Filtered( RecNames( FS38_Counts ), nm -> FS38_Counts.( nm ) > 0 ), nm -> [ nm, FS38_Counts.( nm ) ] ), "\n" );
QUIT;
