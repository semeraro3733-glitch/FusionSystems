# timer profile of Stage 1a (stage1b2_batch.g context, as run9s.sh) on lines PR_FIRST .. PR_LAST of the residual AB_R
SizeScreen( [ 4096, 24 ] );
PR_lines := SplitString( StringFile( AB_R ), "\n" );
for k in RecNames( FS38_Timers ) do FS38_Timers.( k ) := 0; od;
PR_T0 := Runtime(); PR_TC := 0; PR_TS := 0;
for PR_i in [ PR_FIRST .. PR_LAST ] do
    w := SplitString( PR_lines[PR_i], " " );
    P := List( [ 1 .. m ], i -> [ IntChar( w[2][2*i-1] ) - 48, IntChar( w[2][2*i] ) - 48 ] ) * one;
    S := PcGroupCode( CodePcGroup( MakeS9( P ) ), 3^9 );
    t := Runtime(); r := FS38_Cheap( S ); t := Runtime() - t;
    if r.status = "survive" then PR_TS := PR_TS + t; else PR_TC := PR_TC + t; fi;
od;
FS39_AppendLine( PR_OUT, Concatenation( "groups ", String( PR_LAST - PR_FIRST + 1 ), " total ", String( Runtime() - PR_T0 ),
    " ms; in FS38_Cheap: rejected ", String( PR_TC ), ", survivors ", String( PR_TS ) ) );
FS39_AppendLine( PR_OUT, Concatenation( "timers ", String( FS38_Timers ) ) );
FS39_AppendLine( PR_OUT, Concatenation( "counts ", String( FS38_Counts ) ) );
QUIT;
