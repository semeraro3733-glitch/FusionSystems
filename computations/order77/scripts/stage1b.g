#############################################################################
##
##  stage1b.g    Stage 1b (automorphism groups; rules R0, R3a, R4-R6 of ../../order76/scripts/stage1b.g) for the survivors of Stage 1a.
##  usage (in this directory):
##    gap -q -b -o 3g -l ";../../../gap" -c 'FI := "list.1a"; OUTFI := "list.1b"; WORKER := 0; NWORKERS := 1;' stage1b.g < /dev/null
##  FI: lines "<id>;survive;..." or lines with a number only.  Output: the lines of FS76_Stage1bLine.  Entries which have a line in OUTFI are skipped.
##
Read( "common.g" ); Read( Concatenation( FS76_REPO, "/order76/scripts/stage1b.g" ) ); Read( "tests77.g" ); Read( "../../order58/scripts/natural.g" ); LoadPackage( "autpgrp", false );; Read( "ut349.g" );
# Stage 1a, then the rules (N1)-(N10) of natural.g; only the candidates which are left are used below
FS76_Cheap := function( S ) local c, r; c := FS58_Cheap( S ); if c.status <> "survive" then return c; fi; r := FSN_Reduce( S, FSN_Cands( c.cands ) );
  if r.reason <> fail then return rec( status := "reject", pass := 3, reason := r.reason ); fi; c.cands := c.cands{ r.left }; return c; end;;
FS77_Run1b := function() local ids, l, w, done, i, r, put;
  ids := []; done := []; put := function( s ) local o; o := OutputTextFile( OUTFI, true ); SetPrintFormattingStatus( o, false ); AppendTo( o, s, "\n" ); CloseStream( o ); end;
  for l in SplitString( StringFile( FI ), "\n" ) do w := SplitString( l, ";" ); if Length( w ) > 0 and Int( w[1] ) <> fail and ( Length( w ) = 1 or w[2] = "survive" ) then Add( ids, Int( w[1] ) ); fi; od;
  if IsExistingFile( OUTFI ) then for l in SplitString( StringFile( OUTFI ), "\n" ) do w := SplitString( l, ";" ); if Length( w ) > 1 then Add( done, Int( w[1] ) ); fi; od; fi;
  for i in [ 1 .. Length( ids ) ] do if i mod NWORKERS <> WORKER or ids[i] in done then continue; fi; r := CALL_WITH_CATCH( FS76_Stage1b, [ SmallGroup( FS76_ORDER, ids[i] ) ] );
    if r[1] then put( FS76_Stage1bLine( ids[i], r[2] ) ); else put( Concatenation( String( ids[i] ), ";error;", String( r[2] ) ) ); fi; od; end;;
FS77_Run1b(); QUIT;
