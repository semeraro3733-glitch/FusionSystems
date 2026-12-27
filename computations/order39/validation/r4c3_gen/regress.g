# regenerate the parents of recorded Stage 1a survivors with FS39_PqDescendantsSeeded (scripts/unit1a.g.new, attempt
# ATT) and compare the code at the recorded age with the recorded code
SetPrintFormattingStatus( "*stdout*", false );
Read( UNIT1A );
FS39_GenAttempt := ATT;
nok := 0; nbad := 0;
for line in SplitString( StringFile( LISTF ), "\n" ) do
    w := SplitString( line, ";" );
    if Length( w ) < 7 then continue; fi;
    x := List( w{[ 2 .. 5 ]}, Int );
    t := Runtime();
    d := FS39_PqDescendantsSeeded( x{[ 1 .. 3 ]} );
    if Length( d ) = x[3] and CodePcGroup( d[ x[4] ] ) = Int( w[6] ) then nok := nok + 1; s := "ok";
    else nbad := nbad + 1; s := "MISMATCH"; fi;
    AppendTo( OUTF, w[1], ";", x[1], "#", x[2], ";", x[3], ";age ", x[4], ";", w[7], ";", s, ";", Runtime() - t, "\n" );
od;
AppendTo( OUTF, "# attempt ", ATT, ": ", nok, " ok, ", nbad, " mismatches\n" );
QUIT;
