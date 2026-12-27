#############################################################################
##
##  run_stage1a58.g   The general tests of Stage 1a (tests58.g) for a list of entries "k;i;mode;..;..;..;..;rows" (survivors of altest58.g, one line per group).
##  usage (in this directory):
##    gap -q -b -o 3g -l ";../../../gap" -c 'FI := "list.txt"; OUTFI := "list.1a"; WORKER := 0; NWORKERS := 1;' run_stage1a58.g < /dev/null
##  Output: one line per entry, "<id>;<status>;<pass>;<ms>;<reason or invariants and candidates>".  Entries which have a line in OUTFI are skipped.  OUTFI.cur contains the entry which is treated at the moment.
##
Read( "stage1a58.g" ); Read( "tests58.g" ); if not IsBound( FAST58 ) or FAST58 then Read( "fast58.g" ); fi;
FS58_Run1a := function() local L, done, put, x, S, r, t, i, s;
  L := Filtered( SplitString( StringFile( FI ), "\n" ), l -> l <> "" ); done := [];
  if IsExistingFile( OUTFI ) then done := Set( List( Filtered( SplitString( StringFile( OUTFI ), "\n" ), l -> l <> "" ), l -> SplitString( l, ";" )[1] ) ); fi;
  put := function( s ) local o; o := OutputTextFile( OUTFI, true ); SetPrintFormattingStatus( o, false ); AppendTo( o, s, "\n" ); CloseStream( o ); end;
  for i in [ 1 .. Length( L ) ] do if i mod NWORKERS <> WORKER then continue; fi; x := S58_Parse( L[i] ); if x.id in done then continue; fi; PrintTo( Concatenation( OUTFI, ".cur" ), x.id, "\n" ); t := Runtime();
    S := S58_Group( x.k, x.i, x.rows ); r := FS58_Cheap( S ); s := Concatenation( x.id, ";", r.status, ";", String( r.pass ), ";", String( Runtime()-t ), ";" );
    if r.status = "survive" then Append( s, String( r.inv ) ); Append( s, ";" ); Append( s, String( List( r.cands, c -> [ LogInt( c.order, 5 ), c.index, c.elab, c.rank ] ) ) ); else Append( s, r.reason ); fi;
    put( s ); od; put( "END" ); end;;
FS58_Run1a(); QUIT;
