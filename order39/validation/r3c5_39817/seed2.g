# r3c5.39817 again with the random seed 2 (the first run, seed 1, found 6 systems): the same systems must come out
FS39_SEED := 2;
fam := FS39_ReadFamily( 3, 5 );
S := PcGroupCode( fam[ 39817 ].code, 3^9 );
res := FS39_Stage2( S, "r3c5.39817 (seed 2)", FS39_Path( "work/r3c5_39817/seed2.log" ), FS39_Path( "work/r3c5_39817/seed2_ckpt.txt" ) );
FS39_AppendLine( FS39_Path( "work/r3c5_39817/seed2_result.txt" ), Concatenation( "r3c5.39817;", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ), function() if res.incomplete then return ";INCOMPLETE"; fi; return ""; end() ) );
QUIT;
