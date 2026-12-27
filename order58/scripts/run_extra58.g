# Stage 1a (tests58.g) for the 41 groups of extra58.g; usage: gap -q -b -o 4g -l ";../../gap" -c 'OUTFI := "extra.1a"; WORKER := 0; NWORKERS := 1;' run_extra58.g < /dev/null
Read( "stage1a58.g" ); Read( "tests58.g" ); Read( "extra58.g" );
FS58_RunExtra := function() local L, x, r, t, s, put, done, i;
  put := function( s ) local o; o := OutputTextFile( OUTFI, true ); SetPrintFormattingStatus( o, false ); AppendTo( o, s, "\n" ); CloseStream( o ); end; done := [];
  if IsExistingFile( OUTFI ) then done := Set( List( Filtered( SplitString( StringFile( OUTFI ), "\n" ), l -> l <> "" ), l -> SplitString( l, ";" )[1] ) ); fi;
  L := FS58_ExtraGroups(); for i in [ 1 .. Length( L ) ] do x := L[i]; if i mod NWORKERS <> WORKER or x.name in done then continue; fi; t := Runtime(); r := FS58_Cheap( x.S ); s := Concatenation( x.name, ";", r.status, ";", String( r.pass ), ";", String( Runtime()-t ), ";" );
    if r.status = "survive" then Append( s, String( r.inv ) ); Append( s, ";" ); Append( s, String( List( r.cands, c -> [ LogInt( c.order, 5 ), c.index, c.elab, c.rank ] ) ) ); else Append( s, r.reason ); fi; put( s ); od; put( "END" ); end;;
FS58_RunExtra(); QUIT;
