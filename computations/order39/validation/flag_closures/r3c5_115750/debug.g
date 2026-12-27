# r3c5.115750 (decided at 08:47 UTC: 0 systems, 909 s, 892 s in FS39_FlagClosures): with the progress lines
# of the flag closures and the one-class lift (FS39_FLAG_ONECLASS, on by default since 08:55 UTC)
FS39_FLAG_DEBUG := true;
FS39_FLAG_ONECLASS := true;
SetInfoLevel( InfoFusionSystems, 1 );
fam := FS39_ReadFamily( 3, 5 );
S := PcGroupCode( fam[ 115750 ].code, 3^9 );
res := FS39_Stage2( S, "r3c5.115750 (one class, debug)", FS39_Path( "work/r3c5_115750/oneclass2.log" ), FS39_Path( "work/r3c5_115750/oneclass2_ckpt.txt" ) );
FS39_AppendLine( FS39_Path( "work/r3c5_115750/oneclass2_result.txt" ), Concatenation( "r3c5.115750;", String( Length( res.descriptions ) ), ";", String( res.time ) ) );
QUIT;
