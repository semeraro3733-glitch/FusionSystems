# Validation of the linear R-conjugacy test of scripts/closures32.g (1 December 2026): the old version
# (RepresentativeAction( R, TK, reps[j] ) for all pairs) and the new one (validation/closures32/closures32_linear_candidate.g,
# FS39_C32_LINEAR) on every class of order 3^7 of the r6c3 groups whose Stage 2 used closures32.g with candidates
# (logs/stage2_r6c3.*.run); the closures must agree up to conjugacy in N_Out(P)(Out_S(P)).
# Run: gap -q -b -o 6g scripts/stage2.g validation/closures32/linear_test.g   (output linear_test.out)
SetPrintFormattingStatus( "*stdout*", false );
FS39_Closures32_Old := FS39_Closures32;
Read( FS39_Path( "validation/closures32/closures32_linear_candidate.g" ) );
FS39_Closures32_New := FS39_Closures32;
OUT := FS39_Path( "validation/closures32/linear_test.out" );
PrintTo( OUT, "" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
SetInfoLevel( InfoFusionSystems, 1 );
tests := [ 58234, 58239, 58240, 58242, 58244, 58245, 58253, 58256, 58267, 58271, 78953 ];
ok := true;
for idx in tests do
    S := FS39_Group( 6, 3, idx );
    r := FS38_Cheap( S );
    for c in Filtered( r.cands, c -> Size( c.E ) = 2187 ) do
        P := c.E;
        t := Runtime(); r1 := FS39_Closures32_Old( S, P ); t1 := Runtime() - t;
        t := Runtime(); r2 := FS39_Closures32_New( S, P ); t2 := Runtime() - t;
        if r1 = fail or r2 = fail then
            Out( "r6c3.", idx, ": old ", r1 = fail, " new ", r2 = fail, " (fail)", "\n" );
            if ( r1 = fail ) <> ( r2 = fail ) then ok := false; fi;
            continue;
        fi;
        outd := FS_OutData( P );
        Tbar := Image( outd.q, FS_AutSubgroup( FS_AutHandle( P ), FS_AutomizerGenerators( S, P ) ) );
        WM := Normalizer( outd.Mbar, Tbar );
        K1 := List( r1.closures, K -> Image( outd.q, K ) );
        K2 := List( r2.closures, K -> Image( outd.q, K ) );
        same := Length( K1 ) = Length( K2 ) and ForAll( K2, K -> ForAny( K1, L -> Size( L ) = Size( K ) and RepresentativeAction( WM, L, K ) <> fail ) );
        if not same then ok := false; fi;
        Out( "r6c3.", idx, ": old ", Length( K1 ), " closures (", t1, " ms), new ", Length( K2 ), " closures (", t2, " ms), the same up to N(Out_S(P)): ", same, "\n" );
    od;
od;
Out( "all equal: ", ok, "\n" );
# r4c4.6326339, class of order 3^7 (P = 3^{1+2}_+ x 3^4, Kbar = A_6, 729 complement classes): the new version only;
# the old one with the orbit-key prefilter is work/r4c4_6326339/prof32c.out (dedups = complements over a conjugate of Tbar)
S := PcGroupCode( 907279851954808665498987318711764616555833127880668451233480056372774557859595, 3^9 );
r := FS38_Cheap( S );
P := First( r.cands, c -> Size( c.E ) = 2187 ).E;
t := Runtime(); r2 := FS39_Closures32_New( S, P ); t2 := Runtime() - t;
Out( "r4c4.6326339: new ", Length( r2.closures ), " closures of orders ", List( r2.closures, K -> Size( Image( FS_OutData( P ).q, K ) ) ), " (", t2, " ms)\n" );
Out( "DONE\n" );
QUIT;
