# Stage 2 on library groups: JOBS := [ [ name, code ], ... ]; prints the number of systems and the descriptions
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
for j in JOBS do
    S := PcGroupCode( j[2], 3^9 );
    FS39_SEED := 1; t := Runtime();
    f := Concatenation( "<scratch>/libcmp/st2_", j[1] );
    res := FS39_Stage2( S, j[1], Concatenation( f, ".log" ), Concatenation( f, "_ckpt.txt" ) );
    Print( "#P ", j[1], ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
    for x in res.descriptions do Print( "#D ", j[1], " ", x, "\n" ); od;
    sysfile := Concatenation( f, "_systems.g" );
    PrintTo( sysfile, "# Stage 2 on the library group ", j[1], "\nFS39_SYSTEMS := [\n" );
    o := OutputTextFile( sysfile, true ); SetPrintFormattingStatus( o, false );
    for i in [ 1 .. Length( res.data ) ] do AppendTo( o, "rec( desc := \"", res.descriptions[i], "\",\n data := ", res.data[i], " ),\n" ); od;
    AppendTo( o, "];\n" ); CloseStream( o );
od;
Print( "#P DONE\n" );
QUIT;
