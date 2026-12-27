# Driver for samples of the family p9 (FS39_Run9UnitB of validation/c3gen/stage9b.g on the lines AB_FIRST .. AB_LAST of
# the residual file AB_R) with the Stage 1a file AB_LZFILE read after scripts/stage1a_cache.g, and the counters of the
# stores of FS39_LZ_KEYS (README.md).  Run with
#   gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g -c 'PORD := 2187; PID := s;' validation/c3gen/stage9.g
#       validation/c3gen/stage9b.g [-c 'FS39_LZ_KEYS := "verify";']
#       -c 'AB_LZFILE := ...; AB_R := ...; AB_FIRST := ...; AB_LAST := ...; AB_OUT := ...; AB_OFF := 0;' validation/stage1a_keys/k9.g
FS39_CHAIN_CACHE := false; FS39_LZ_TRANSPORT := true;
Read( FS39_Path( "scripts/stage1a_cache.g" ) );
Read( AB_LZFILE );
SizeScreen( [ 4096, 24 ] );
AB_T0 := Runtime();
FS39_Run9UnitB( AB_R, AB_FIRST, AB_LAST, Concatenation( AB_OUT, ".txt" ), Concatenation( AB_OUT, "_codes.txt" ),
                Concatenation( AB_OUT, "_pre1b.txt" ), AB_OFF );
FS39_AppendLine( Concatenation( AB_OUT, ".txt" ), Concatenation( "# total ms ", String( Runtime() - AB_T0 ) ) );
if IsBound( FS39_LZ_Counts ) then FS39_AppendLine( Concatenation( AB_OUT, ".txt" ), Concatenation( "# LZ ", String( FS39_LZ_Counts ) ) ); fi;
if IsBound( FS39_FC_Counts ) then FS39_AppendLine( Concatenation( AB_OUT, ".txt" ), Concatenation( "# FC ", String( FS39_FC_Counts ) ) ); fi;
if IsBound( FS39_CL_Counts ) then FS39_AppendLine( Concatenation( AB_OUT, ".txt" ), Concatenation( "# CL ", String( FS39_CL_Counts ) ) ); fi;
if IsBound( FS39_LZK_Counts ) then FS39_AppendLine( Concatenation( AB_OUT, ".txt" ), Concatenation( "# LZK ", String( FS39_LZK_Counts ) ) ); fi;
FS39_AppendLine( Concatenation( AB_OUT, ".txt" ), Concatenation( "# timers ", String( FS38_Timers ) ) );
QUIT;
