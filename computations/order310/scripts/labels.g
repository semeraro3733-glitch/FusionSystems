#############################################################################
##  labels.g   labels (codes of the standard presentations, package anupq) for groups given by codes; equal labels = isomorphic groups
##
##  To be set before:  INFILE (lines <name>;...;<code of S>), OUT, NN ( |S| = 3^NN ), LIMIT (seconds for one group), MODD, RESD (only the lines with
##  number mod MODD = RESD).  Output lines  <line number>;<name>;<label>   or   <line number>;<name>;fail   (time limit, or anupq cannot do it).
##  Start every process in its own session (classes.py does this): after a time limit the program pq of this session has to be killed.
##
SetPrintFormattingStatus( "*stdout*", false );; SetInfoLevel( InfoWarning, 0 );; LoadPackage( "io", false );;
LB_Dir := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order310/" );;
Read( Concatenation( LB_Dir, "generators/can.g" ) );;
LB_Run := function()
    local s, l, o, i, x, S, r, done;
    s := InputTextFile( INFILE ); l := Filtered( SplitString( ReadAll( s ), "\n" ), y -> Length( y ) > 0 ); CloseStream( s ); done := [];
    if IsExistingFile( OUT ) then      # an interrupted run is continued
        s := InputTextFile( OUT ); x := Filtered( SplitString( ReadAll( s ), "\n" ), y -> Length( y ) > 0 ); CloseStream( s ); done := Set( x, y -> Int( SplitString( y, ";" )[1] ) );
    fi;
    for i in [ 1 .. Length( l ) ] do
        if i mod MODD <> RESD or i in done then continue; fi;
        x := SplitString( l[i], ";" ); S := PcGroupCode( Int( x[ Length( x ) ] ), 3^NN );
        r := IO_CallWithTimeoutList( rec( seconds := LIMIT ), GEN_Label, [ S ] );
        if r[1] = true and r[2] <> fail then r := String( r[2] ); else r := "fail"; Exec( "pkill -9 -s 0 '^pq$'" ); fi;
        o := OutputTextFile( OUT, true ); SetPrintFormattingStatus( o, false ); PrintTo( o, i, ";", x[1], ";", r, "\n" ); CloseStream( o );
    od;
end;;
LB_Run(); Print( "CHUNKEND\n" );
QUIT;
