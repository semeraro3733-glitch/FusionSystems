# Stage 2 of q425.IDX with the hyperfocal bound for every Borel subgroup (hypbound2.g, notes.md), 13 December 2026.
# The group is built from its parameter line in work/q425/all.txt (the Stage 1a codes of helper C's unit 68 are not here).
Read( "/home/user/fusionsystems/order39/scripts/stage2.g" );
Read( "/home/user/fusionsystems/order39/validation/q425_trivial_borel/hypbound.g" );
Read( "/home/user/fusionsystems/order39/validation/q425_trivial_borel/hypbound2.g" );
Read( "/home/user/fusionsystems/order39/validation/r4c3_425/param425.g" );
SetInfoLevel( InfoFusionSystems, 1 );
w := First( SplitString( StringFile( "/home/user/fusionsystems/order39/work/q425/all.txt" ), "\n" ), l -> Int( SplitString( l, " " )[1] ) = IDX );
w := SplitString( w, " " );
dd := List( w[2], c -> IntChar( c ) - 48 );
S := PcGroupCode( CodePcGroup( MakeS425( List( [ 0 .. 12 ], i -> dd{[ 3 * i + 1 .. 3 * i + 3 ]} ) ) ), 3^9 );
Print( "# q425.", IDX, ": parameters ", w[2], ", code ", CodePcGroup( S ), "\n" );
HBDIR := "/home/user/fusionsystems/order39/validation/q425_trivial_borel/";
FS39_HB_LOGFILE := Concatenation( HBDIR, "stage2_", String( IDX ), ".log" );
res := FS39_Stage2( S, Concatenation( "q425.", String( IDX ) ), FS39_HB_LOGFILE, Concatenation( HBDIR, "stage2_", String( IDX ), ".ck" ) );
Print( "# result q425.", IDX, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", res.time, " ms, ", res.nborel, " Borel subgroups\n" );
QUIT;
