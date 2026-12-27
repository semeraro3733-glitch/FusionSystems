if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
Read( FS_Repo( "order39/validation/r4c3_425/inv425.g" ) );
Read( FS_Repo( "order39/validation/r4c3_425/sample_codes_1.g" ) );
OUT := FS_Repo( "order39/validation/r4c3_425/inv_sample_1.txt" );
PrintTo( OUT, "" );
for e in CODES425 do
    S := PcGroupCode( e[2], 3^9 );
    r := Inv425( S );
    AppendTo( OUT, e[1], ";", Inv425String( r ), "\n" );
od;
QUIT;
