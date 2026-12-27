# Stage 2 of r3c4.116444 and r3c4.124374 again with the random seed 2 (1 December 2026)
FS39_SEED := 2;
for label in [ "r3c4.116444", "r3c4.124374" ] do
    code := Int( SplitString( SplitString( StringFile( Concatenation( "/home/user/fusionsystems/order39/work/recompute/", label, "_codes.txt" ) ), "\n" )[1], ";" )[5] );
    S := PcGroupCode( code, 3^9 );
    res := FS39_Stage2( S, Concatenation( label, " (seed 2)" ), Concatenation( "/home/user/fusionsystems/order39/validation/r3c4_systems/seed2_", label, ".log" ),
                        Concatenation( "/home/user/fusionsystems/order39/validation/r3c4_systems/seed2_", label, "_ckpt.txt" ) );
    AppendTo( "/home/user/fusionsystems/order39/validation/r3c4_systems/seed2_result.txt", label, ";", Length( res.descriptions ), ";", res.time, ";",
              JoinStringsWithSeparator( res.descriptions, " | " ), "\n" );
od;
QUIT;
