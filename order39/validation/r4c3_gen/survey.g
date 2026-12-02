# survey of the generation (validation/r4c3_gen/survey.sh): for each parent of LISTF (lines k;order;id;nd) not yet in OUTF,
# with FS39_GenAttempt = ATT; writes k;order;id;nd;count;ms (UNIT1A = the unit1a.g to test)
SetPrintFormattingStatus( "*stdout*", false );
Read( UNIT1A );
FS39_GenAttempt := ATT;
done := [];
if IsReadableFile( OUTF ) then
    for line in SplitString( StringFile( OUTF ), "\n" ) do
        w := SplitString( line, ";" ); if Length( w ) > 1 then AddSet( done, Int( w[1] ) ); fi;
    od;
fi;
for line in SplitString( StringFile( LISTF ), "\n" ) do
    w := List( SplitString( line, ";" ), Int );
    if Length( w ) < 4 or w[1] in done then continue; fi;
    PrintTo( CURF, w[1], "\n" );
    t := Runtime();
    d := FS39_PqDescendantsSeeded( w{[ 2 .. 4 ]} );
    AppendTo( OUTF, w[1], ";", w[2], ";", w[3], ";", w[4], ";", Length( d ), ";", Runtime() - t, ";", FS39_GenStats.retries, ";", FS39_GenStats.maxcalls, "\n" );
od;
AppendTo( OUTF, "END\n" );
QUIT;
