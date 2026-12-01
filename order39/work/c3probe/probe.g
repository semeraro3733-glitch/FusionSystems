# Probe for the families of 3-class 3 (1 December 2026): generation of the descendants of one moderate parent of
# r3c3 with anupq, and Stage 1a (FS38_Cheap of scripts/unit1a.g, the code of the r4c4 units) on a sample.
SetPrintFormattingStatus( "*stdout*", false );
x := FS39_PROBE_PARENT;
t := Runtime();
desc := FS39_ParentDescendants( x );
Print( "parent ", x[1], "#", x[2], ": ", Length( desc ), " descendants (expected ", x[3], ") in ", Runtime() - t, " ms\n" );
n := Minimum( FS39_PROBE_N, Length( desc ) );
idxs := List( [ 1 .. n ], i -> 1 + Int( ( i - 1 ) * Length( desc ) / n ) );
reasons := [];
t := Runtime(); surv := 0; errs := 0; bad := 0;
for age in idxs do
    S := PcGroupCode( FS39_DescCode( desc[age] ), 3^9 );
    if RankPGroup( S ) <> 3 or PClassPGroup( S ) <> 3 then bad := bad + 1; fi;
    res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
    if not res[1] then errs := errs + 1;
    elif res[2].status = "survive" then surv := surv + 1;
    else Add( reasons, res[2].reason ); fi;
od;
Print( n, " groups: ", surv, " survive, ", errs, " errors, ", bad, " with wrong rank/class, ", Int( ( Runtime() - t ) / n ), " ms per group\n" );
Print( "reasons: ", Collected( reasons ), "\n" );
QUIT;
