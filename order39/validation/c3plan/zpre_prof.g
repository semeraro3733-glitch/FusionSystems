# Timer profile of Stage 1a (FS38_Timers, FS38_Counts) on the sample validation/c3plan/zpre_sample_r<R>.txt
SetPrintFormattingStatus( "*stdout*", false );
SAMPLE := FS39_Path( Concatenation( "validation/c3plan/zpre_sample_r", String( R ), ".txt" ) );
for f in RecNames( FS38_Timers ) do FS38_Timers.( f ) := 0; od;
for f in RecNames( FS38_Counts ) do FS38_Counts.( f ) := 0; od;
tt := 0; tc := 0; tz := 0; tp := 0;
for line in SplitString( StringFile( SAMPLE ), "\n" ) do
    w := SplitString( line, ";" );
    if Length( w ) < 3 then continue; fi;
    S := PcGroupCode( Int( w[3] ), 3^9 );
    t := Runtime(); ZS := Center( S ); tz := tz + Runtime() - t;
    t := Runtime(); r := FS38_Cheap( S ); tt := tt + Runtime() - t;
od;
Print( "total ", tt, " ms; centre ", tz, "\n" );
Print( "timers ", FS38_Timers, "\n" );
Print( "counts ", FS38_Counts, "\n" );
if IsBound( FS39_CC_Counts ) then Print( "CC ", FS39_CC_Counts, "\n" ); fi;
if IsBound( FS39_EC_Counts ) then Print( "EC ", FS39_EC_Counts, "\n" ); fi;
QUIT;
