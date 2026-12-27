#############################################################################
##
##  small_orders.g   AllFusionSystems (O_p(F) = 1, O^p(F) = F) on all groups
##                   of a small order p^n, as a regression test of the
##                   package:  one line  id;number of systems;ms;number of
##                   systems rejected only by the complete saturation test;
##                   incomplete;orders of essentials  per group.
##
##  usage:  gap -q -b -l ";<repo>/gap" -c 'ORDER := 3^5; K := 0; M := 1; OUT := "file";' small_orders.g
##          (optionally EXTRA := function() FS_Options.normalizerDegreeBound := 0; end; to set options)
##
LoadPackage( "FusionSystems", false );;
if not IsBound( MODE ) then MODE := "complete"; fi;
FS_Options.saturationTest := MODE;
# (EXTRA: an optional function without arguments which sets further options)
if IsBound( EXTRA ) then EXTRA(); fi;
FS76_SmallOrders := function( order, k, m, file )
    local id, S, t, r, out, line, L;
    for id in [ 1 .. NrSmallGroups( order ) ] do
        if id mod m <> k then continue; fi;
        S := SmallGroup( order, id );
        t := Runtime();
        FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
        FS_Diagnostics.rejectedByCompleteTest := 0;
        r := CALL_WITH_CATCH( AllFusionSystems, [ S ] );
        if r[1] then
            L := r[2];
            line := Concatenation( String( id ), ";", String( Length( L ) ), ";", String( Runtime() - t ), ";",
                        String( FS_Diagnostics.rejectedByCompleteTest ), ";", String( FS_Diagnostics.incomplete ), ";",
                        String( List( L, F -> [ OutFSOrder( F ), SortedList( List( EssentialSubgroups( F ), Size ) ) ] ) ) );
        else
            line := Concatenation( String( id ), ";error;", String( r[2] ) );
        fi;
        out := OutputTextFile( file, true ); SetPrintFormattingStatus( out, false );
        AppendTo( out, line, "\n" ); CloseStream( out );
    od;
end;
FS76_SmallOrders( ORDER, K, M, OUT );
QUIT;
