# r3c5.115604 (decided at 08:18 UTC: 0 systems, 6323 s, 6179 s of it in FS39_FlagClosures for the
# proto-essential subgroup of order 6561): the same Stage 2 with the progress lines of the flag
# closures (FS39_FLAG_DEBUG), written to work/r3c5_115604/oneclass2.log (not the logs of the result)
FS39_FLAG_DEBUG := true;
FS39_FLAG_ONECLASS := true;
SetInfoLevel( InfoFusionSystems, 1 );
fam := FS39_ReadFamily( 3, 5 );
S := PcGroupCode( fam[ 115604 ].code, 3^9 );
res := FS39_Stage2( S, "r3c5.115604 (one class, Schreier vector)", FS39_Path( "work/r3c5_115604/oneclass2.log" ), FS39_Path( "work/r3c5_115604/oneclass2_ckpt.txt" ) );
FS39_AppendLine( FS39_Path( "work/r3c5_115604/oneclass2_result.txt" ), Concatenation( "r3c5.115604;", String( Length( res.descriptions ) ), ";", String( res.time ) ) );
QUIT;
