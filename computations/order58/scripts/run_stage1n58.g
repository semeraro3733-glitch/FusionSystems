#############################################################################
##
##  run_stage1n58.g   Stage 1a (tests58.g) followed by the rules (N1)-(N10) of natural.g.
##  usage (in this directory):
##    gap -q -b -o 3g -l ";../../../gap" -c 'FI := "list.txt"; OUTFI := "list.1n"; WORKER := 0; NWORKERS := 1;' run_stage1n58.g < /dev/null
##  FI: entries as for run_stage1a58.g, or the output of Stage 1a (lines "<id>;survive;..", the other lines of this output are ignored).
##  Output: one line per group, "<id>;<status>;<pass>;<ms>;<reason, or invariants and remaining candidates [ log|E|, |N_S(E)/E|, elementary abelian, rank, blocks on E/Phi(E), natural type ]>".
##  Groups which have a line in OUTFI are skipped.  OUTFI.cur contains the group which is treated at the moment.
##
Read( "stage1a58.g" ); Read( "tests58.g" ); if not IsBound( FAST58 ) or FAST58 then Read( "fast58.g" ); fi; Read( "natural.g" ); LoadPackage( "autpgrp", false );;
FS58_Run1n := function() local L, done, put, x, S, r, t, i, s, w, ids, n;
  L := Filtered( SplitString( StringFile( FI ), "\n" ), l -> l <> "" ); done := []; ids := [];
  for x in L do w := SplitString( x, ";" ); if Length( w ) > 2 and w[2] in [ "survive", "reject", "timeout", "error" ] then if w[2] = "survive" then Add( ids, w[1] ); fi; elif x <> "END" then Add( ids, S58_Parse( x ).id ); fi; od;
  if IsExistingFile( OUTFI ) then done := Set( List( Filtered( SplitString( StringFile( OUTFI ), "\n" ), l -> l <> "" ), l -> SplitString( l, ";" )[1] ) ); fi;
  put := function( s ) local o; o := OutputTextFile( OUTFI, true ); SetPrintFormattingStatus( o, false ); AppendTo( o, s, "\n" ); CloseStream( o ); end;
  for i in [ 1 .. Length( ids ) ] do if i mod NWORKERS <> WORKER or ids[i] in done then continue; fi; PrintTo( Concatenation( OUTFI, ".cur" ), ids[i], "\n" ); t := Runtime();
    S := S58_GroupOfId( ids[i] ); r := FS58_Cheap( S ); if r.status = "survive" then n := FSN_Reduce( S, FSN_Cands( r.cands ) ); if n.reason <> fail then r := rec( status := "reject", pass := 3, reason := n.reason ); fi; fi;
    s := Concatenation( ids[i], ";", r.status, ";", String( r.pass ), ";", String( Runtime()-t ), ";" );
    if r.status = "survive" then Append( s, String( r.inv ) ); Append( s, ";" ); Append( s, String( List( n.left, j -> [ LogInt( r.cands[j].order, 5 ), r.cands[j].index, r.cands[j].elab, r.cands[j].rank, n.info[j].VT, n.info[j].natural ] ) ) ); else Append( s, r.reason ); fi;
    put( s ); od; put( "END" ); end;;
FS58_Run1n(); QUIT;
