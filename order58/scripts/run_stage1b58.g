#############################################################################
##
##  run_stage1b58.g   Stage 1b (automorphism groups; rules R0, R3a, R4-R7 of ../../order57/scripts/stage1b.g) for the survivors of Stage 1a (output of run_stage1a58.g).
##  usage (in this directory):
##    gap -q -b -o 3g -l ";../../gap" -c 'FI := "list.1a"; OUTFI := "list.1b"; WORKER := 0; NWORKERS := 1;' run_stage1b58.g < /dev/null
##  The candidates are reduced with the rules (N1)-(N4) of natural.g first.  FI: lines "<id>;survive;..." with an id for S58_GroupOfId (stage1a58.g); all other lines are ignored.  Output: the lines of FS76_Stage1bLine.
##  Entries which have a line in OUTFI are skipped; an entry which stopped the process three times gets the line "<id>;error;gave up".
##
Read( "stage1a58.g" ); Read( "tests58.g" ); Read( "../../order57/scripts/stage1b.g" ); Read( "natural.g" ); LoadPackage( "autpgrp", false );;
# Stage 1a, then the rules (N1)-(N4) of natural.g; only the candidates which are left are used below
FS76_Cheap := function( S ) local c, r; c := FS58_Cheap( S ); if c.status <> "survive" then return c; fi; r := FSN_Reduce( S, List( c.cands, x -> x.E ) );
  if r.reason <> fail then return rec( status := "reject", pass := 3, reason := r.reason ); fi; c.cands := c.cands{ r.left }; return c; end;;
FS58_Run1b := function() local L, done, tried, put, w, S, r, i, ids;
  L := List( Filtered( SplitString( StringFile( FI ), "\n" ), l -> l <> "" ), l -> SplitString( l, ";" ) ); ids := List( Filtered( L, w -> Length( w ) > 2 and w[2] = "survive" ), w -> w[1] );
  done := []; tried := []; if IsExistingFile( OUTFI ) then done := Set( List( Filtered( SplitString( StringFile( OUTFI ), "\n" ), l -> l <> "" ), l -> SplitString( l, ";" )[1] ) ); fi;
  if IsExistingFile( Concatenation( OUTFI, ".tried" ) ) then tried := Filtered( SplitString( StringFile( Concatenation( OUTFI, ".tried" ) ), "\n" ), l -> l <> "" ); fi;
  put := function( f, s ) local o; o := OutputTextFile( f, true ); SetPrintFormattingStatus( o, false ); AppendTo( o, s, "\n" ); CloseStream( o ); end;
  for i in [ 1 .. Length( ids ) ] do if i mod NWORKERS <> WORKER or ids[i] in done then continue; fi;
    if Number( tried, x -> x = ids[i] ) >= 3 then put( OUTFI, Concatenation( ids[i], ";error;gave up" ) ); continue; fi; put( Concatenation( OUTFI, ".tried" ), ids[i] );
    S := S58_GroupOfId( ids[i] ); r := FS76_Stage1b( S ); put( OUTFI, FS76_Stage1bLine( ids[i], r ) ); od; put( OUTFI, "END" ); end;;
FS58_Run1b(); QUIT;
