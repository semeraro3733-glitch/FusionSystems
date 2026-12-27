#############################################################################
##
##  stage1a.g    Stage 1a (tests77.g) for the groups SmallGroup( 7^7, id ), id in [ FIRST .. LAST ] with id mod NW = W.
##
##  Variables: FIRST, LAST, W, NW, OUTFI.  One line per group is appended to OUTFI:
##      id;status;pass;reason;ms                                     status = reject
##      id;survive;pass;[ |Z|, class, rank, exponent, |S'|, |Phi| ];[ log|E|, |N_S(E):E|, elab, rank ]...;ms
##      id;error;0;message;ms
##  Groups which have a line in OUTFI are skipped.  The file OUTFI.cur contains the number of the group which is treated at the moment (used by run_stage1a.py).
##
Read( "common.g" ); Read( Concatenation( FS76_REPO, "/order76/scripts/reduce.g" ) ); Read( "tests77.g" ); Read( "ut349.g" );
FS77_Line := function( id, r, ms ) local s; s := Concatenation( String( id ), ";", r.status, ";", String( r.pass ), ";" );
  if r.status = "survive" then Append( s, String( r.inv ) ); Append( s, ";" ); Append( s, String( List( r.cands, c -> [ LogInt( c.order, FS76_P ), c.index, c.elab, c.rank ] ) ) ); else Append( s, r.reason ); fi;
  s := Filtered( s, c -> c <> '\n' ); return Concatenation( s, ";", String( ms ) ); end;;
FS77_Done := function( file ) local d, l, w; d := []; if IsExistingFile( file ) then for l in SplitString( StringFile( file ), "\n" ) do w := SplitString( l, ";" ); if Length( w ) > 3 and Int( w[1] ) <> fail then Add( d, Int( w[1] ) ); fi; od; fi; return Set( d ); end;;
FS77_Run := function() local done, id, t, S, r, o;
  done := FS77_Done( OUTFI );
  for id in [ FIRST .. LAST ] do if id mod NW <> W or id in done then continue; fi;
    PrintTo( Concatenation( OUTFI, ".cur" ), id, "\n" ); t := Runtime(); S := SmallGroup( FS76_ORDER, id ); IsPGroup( S ); r := CALL_WITH_CATCH( FS58_Cheap, [ S ] );
    if not r[1] then r := [ true, rec( status := "error", pass := 0, reason := String( r[2] ) ) ]; fi;
    o := OutputTextFile( OUTFI, true ); SetPrintFormattingStatus( o, false ); AppendTo( o, FS77_Line( id, r[2], Runtime()-t ), "\n" ); CloseStream( o ); od; end;;
FS77_Run(); QUIT;
