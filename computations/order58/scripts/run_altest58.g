#############################################################################
##
##  run_altest58.g   The test altest58.g for all entries of a file made by enum58.g (modes A and C).
##  usage (in this directory):
##    gap -q -b -o 3g -l ";../../../gap" -c 'FI := "a7_0.txt"; OUTFI := "a7_0.sv0"; WORKER := 0; NWORKERS := 2;' run_altest58.g < /dev/null
##  Blocks of 50 consecutive lines are distributed to the workers.  Output: for every surviving entry a line "S;<line of FI>;<candidates>", where a candidate is
##  "log|E| |T| weight-of-al-on-T rank-of-E log|A_i|"; after every block a line "P;<block number>;<number of entries treated>;<number of survivors>".  A restart continues
##  after the last such line.  With the variables BFIRST and BLAST only the blocks BFIRST .. BLAST are treated (counted from 0).
##
Read( "stage1a58.g" ); Read( "tests58.g" ); Read( "altest58.g" );
BLOCK := 50;; if not IsBound( BFIRST ) then BFIRST := 0; fi; if not IsBound( BLAST ) then BLAST := 10^9; fi;
FS58_RunAl := function()
  local lines, als, l, w, out, done, nb, b, j, x, D, r, ns, nt, put, last;
  als := rec(); for l in SplitString( StringFile( Concatenation( FI, ".al" ) ), "\n" ) do if l <> "" then w := SplitString( l, ";" ); als.( JoinStringsWithSeparator( w{[ 1 .. 4 ]}, "_" ) ) := SplitString( w[5], "," ); fi; od;
  lines := Filtered( SplitString( StringFile( FI ), "\n" ), l -> l <> "" ); done := -1; ns := 0; nt := 0;
  if IsExistingFile( OUTFI ) then for l in SplitString( StringFile( OUTFI ), "\n" ) do if Length( l ) > 2 and l{[ 1, 2 ]} = "P;" then w := SplitString( l, ";" ); done := Int( w[2] ); nt := Int( w[3] ); ns := Int( w[4] ); fi; od; fi;
  put := function( s ) local o; o := OutputTextFile( OUTFI, true ); SetPrintFormattingStatus( o, false ); AppendTo( o, s, "\n" ); CloseStream( o ); end;
  nb := QuoInt( Length( lines )+BLOCK-1, BLOCK );
  for b in [ BFIRST .. Minimum( nb-1, BLAST ) ] do if b <= done or b mod NWORKERS <> WORKER then continue; fi; last := [];
    for j in [ BLOCK*b+1 .. Minimum( BLOCK*( b+1 ), Length( lines ) ) ] do w := SplitString( lines[j], ";" ); x := S58_Parse( lines[j] ); nt := nt+1;
      D := FS58_Adapted( x, als.( Concatenation( w[1], "_", w[2], "_", w[4], "_", w[5] ) ) ); r := FS58_AlTest( D, Int( w[4] ) );
      if r <> [] then ns := ns+1; Add( last, Concatenation( "S;", lines[j], ";", JoinStringsWithSeparator( Set( List( r, c -> Concatenation( String( LogInt( Size( c.E ), 5 ) ), " ", String( c.idx ), " ", String( c.wT ), " ", String( c.n ), " ", String( LogInt( Size( c.A ), 5 ) ) ) ) ), "," ) ) ); fi; od;
    put( JoinStringsWithSeparator( Concatenation( last, [ Concatenation( "P;", String( b ), ";", String( nt ), ";", String( ns ) ) ] ), "\n" ) ); od;
  put( Concatenation( "END;", String( Length( lines ) ), ";", String( nt ), ";", String( ns ), ";", String( Runtime() ), " ms" ) ); end;;
FS58_RunAl(); QUIT;
