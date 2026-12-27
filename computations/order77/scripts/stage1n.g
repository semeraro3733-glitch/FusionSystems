#############################################################################
##
##  stage1n.g    The rules (N1)-(N10) of ../../order58/scripts/natural.g for the survivors of Stage 1a, order 7^7.
##  usage (in this directory):
##    gap -q -b -o 3g -l ";../../../gap" -c 'FI := "list.1a"; OUTFI := "list.1n"; WORKER := 0; NWORKERS := 1;' stage1n.g < /dev/null
##  FI: lines "<number>;survive;..".  Output: "<number>;reject;<reason>;<ms>" or "<number>;survive;<remaining candidates [ order, |N_S(E)/E|, blocks on E/Phi(E), natural ]>;<ms>".
##
Read( "common.g" ); Read( Concatenation( FS76_REPO, "/order76/scripts/reduce.g" ) ); Read( "tests77.g" ); Read( "../../order58/scripts/natural.g" ); LoadPackage( "autpgrp", false );; Read( "ut349.g" );
FS77_Run1n := function() local ids, done, l, w, put, i, S, t, r, c, s;
  put := function( s ) local o; o := OutputTextFile( OUTFI, true ); SetPrintFormattingStatus( o, false ); AppendTo( o, s, "\n" ); CloseStream( o ); end; ids := []; done := [];
  for l in SplitString( StringFile( FI ), "\n" ) do w := SplitString( l, ";" ); if Length( w ) > 0 and Int( w[1] ) <> fail and ( Length( w ) = 1 or w[2] = "survive" ) then Add( ids, Int( w[1] ) ); fi; od;
  if IsExistingFile( OUTFI ) then for l in SplitString( StringFile( OUTFI ), "\n" ) do w := SplitString( l, ";" ); if Length( w ) > 1 then Add( done, Int( w[1] ) ); fi; od; fi;
  for i in [ 1 .. Length( ids ) ] do if i mod NWORKERS <> WORKER or ids[i] in done then continue; fi; t := Runtime(); S := SmallGroup( FS76_ORDER, ids[i] ); c := FS58_Cheap( S );
    if c.status <> "survive" then put( Concatenation( String( ids[i] ), ";reject;Stage 1a: ", c.reason, ";", String( Runtime()-t ) ) ); continue; fi; r := FSN_Reduce( S, FSN_Cands( c.cands ) );
    if r.reason <> fail then put( Concatenation( String( ids[i] ), ";reject;", r.reason, ";", String( Runtime()-t ) ) );
    else s := String( List( r.left, j -> [ Size( r.info[j].E ), r.info[j].idx, r.info[j].VT, r.info[j].natural ] ) ); put( Concatenation( String( ids[i] ), ";survive;", s, ";", String( Runtime()-t ) ) ); fi; od; end;;
FS77_Run1n(); QUIT;
