# Stage 1a (tests58.g) for the 41 groups of extra58.g; usage: gap -q -b -o 4g -l ";../../../gap" -c 'OUTFI := "extra.1a"; WORKER := 0; NWORKERS := 1;' run_extra58.g < /dev/null
# Stage 1b (stage1b58.g, with the rules (N1)-(N10) of natural.g) for the groups with the names in the list EXTRA:  -c 'STAGE := "1b"; EXTRA := [ "A1.3", "A1.7" ]; OUTFI := "extra.1b"; WORKER := 0; NWORKERS := 1;'
if not IsBound( STAGE ) then STAGE := "1a"; fi; if STAGE = "1b" then Read( "stage1b58.g" ); else Read( "stage1a58.g" ); Read( "tests58.g" ); fi; Read( "extra58.g" );
FS58_RunExtra := function() local L, x, r, t, s, put, done, i;
  put := function( s ) local o; o := OutputTextFile( OUTFI, true ); SetPrintFormattingStatus( o, false ); AppendTo( o, s, "\n" ); CloseStream( o ); end; done := [];
  if IsExistingFile( OUTFI ) then done := Set( List( Filtered( SplitString( StringFile( OUTFI ), "\n" ), l -> l <> "" ), l -> SplitString( l, ";" )[1] ) ); fi;
  L := FS58_ExtraGroups(); for i in [ 1 .. Length( L ) ] do x := L[i]; if i mod NWORKERS <> WORKER or x.name in done or ( IsBound( EXTRA ) and not x.name in EXTRA ) then continue; fi; if STAGE = "1b" then put( ValueGlobal( "FS76_Stage1bLine" )( x.name, ValueGlobal( "FS76_Stage1b" )( x.S ) ) ); continue; fi; t := Runtime(); r := FS58_Cheap( x.S ); s := Concatenation( x.name, ";", r.status, ";", String( r.pass ), ";", String( Runtime()-t ), ";" );
    if r.status = "survive" then Append( s, String( r.inv ) ); Append( s, ";" ); Append( s, String( List( r.cands, c -> [ LogInt( c.order, 5 ), c.index, c.elab, c.rank ] ) ) ); else Append( s, r.reason ); fi; put( s ); od; put( "END" ); end;;
FS58_RunExtra(); QUIT;
