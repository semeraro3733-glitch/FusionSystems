#############################################################################
##  fps.g   invariants (GEN_Fp of ../generators/can.g) for groups given by codes;  groups with different invariants are not isomorphic
##
##  To be set before:  INFILE (lines <name>;...;<code of S>), OUT, NN ( |S| = 3^NN ), MODD, RESD (only the lines with number mod MODD = RESD).
##  Output lines  <line number>;<name>;<ms>;<invariants without blanks>.   A second start continues an interrupted run.
##
SetPrintFormattingStatus( "*stdout*", false );; SetInfoLevel( InfoWarning, 0 );;
LB_Dir := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order310/" );;
Read( Concatenation( LB_Dir, "generators/can.g" ) );;
FP_Run := function()
    local l, o, i, x, S, r, done, t;
    l := Filtered( SplitString( StringFile( INFILE ), "\n" ), y -> Length( y ) > 0 ); done := [];
    if IsExistingFile( OUT ) then done := Set( Filtered( SplitString( StringFile( OUT ), "\n" ), y -> Length( y ) > 0 ), y -> Int( SplitString( y, ";" )[1] ) ); fi;
    for i in [ 1 .. Length( l ) ] do
        if i mod MODD <> RESD or i in done then continue; fi;
        x := SplitString( l[i], ";" ); t := Runtime(); S := PcGroupCode( Int( x[ Length( x ) ] ), 3^NN );
        r := Filtered( String( GEN_Fp( S ) ), c -> c <> ' ' and c <> '\n' );
        o := OutputTextFile( OUT, true ); SetPrintFormattingStatus( o, false ); PrintTo( o, i, ";", x[1], ";", Runtime() - t, ";", r, "\n" ); CloseStream( o );
    od;
end;;
FP_Run(); Print( "CHUNKEND\n" );
QUIT;
