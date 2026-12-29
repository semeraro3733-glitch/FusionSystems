#############################################################################
##  count_items.g   the numbers of items of the main list:  one line  <type>;<D>;<number>  for every type T and every group D of order 3^(NN-u)
##  To be set before:  GENDIR, NN, OUT, TYPES (list of types), and for a part of the groups D: MODD, RESD (only D with D mod MODD = RESD)
##
Read( Concatenation( GENDIR, "/direct.g" ) );;
if not IsBound( MODD ) then MODD := 1; RESD := 0; fi;
CI_Line := function( file, line ) local o; o := OutputTextFile( file, true ); SetPrintFormattingStatus( o, false ); PrintTo( o, line, "\n" ); CloseStream( o ); end;;
CI_Run := function()
    local tot, t, T, i, l;
    tot := 0;
    for t in TYPES do
        T := GEN_Types.( t ); if NN - T.u < 1 then continue; fi;
        for i in [ 1 .. NumberSmallGroups( 3^( NN - T.u ) ) ] do
            if i mod MODD <> RESD then continue; fi;
            l := Length( GEN_Data( T, GEN_AutData( SmallGroup( 3^( NN - T.u ), i ) ) ) ); tot := tot + l;
            CI_Line( OUT, Concatenation( t, ";", String( i ), ";", String( l ) ) );
        od;
    od;
    return tot;
end;;
Print( "TOTAL ", CI_Run(), "\nCHUNKEND\n" );
QUIT;
