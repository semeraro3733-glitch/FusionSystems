# Stage 1a (FS38_Cheap) on filter survivors of the 729#425 ladder: INFILE has lines "<39 digits of P> <mask> ...";
# writes "<line>;<status>;<reason>;<number of candidates>;<candidate orders>;<ms>" to OUTFILE.
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1a.g" ) );
Read( FS39_Path( "validation/r4c3_425/param425.g" ) );
OUT := OutputTextFile( OUTFILE, false ); SetPrintFormattingStatus( OUT, false );
for l in SplitString( StringFile( INFILE ), "\n" ) do
    if Length( l ) < 39 then continue; fi;
    d := List( l{[ 1 .. 39 ]}, c -> IntChar( c ) - 48 );
    P := List( [ 0 .. 12 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
    S := MakeS425( P );
    t := Runtime();
    res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
    t := Runtime() - t;
    if not res[1] then
        AppendTo( OUT, l, ";error;", ReplacedString( String( res[2] ), "\n", " " ), ";;;", t, "\n" );
    else
        r := res[2];
        reason := ""; if IsBound( r.reason ) then reason := ReplacedString( String( r.reason ), "\n", " " ); fi;
        nc := 0; ords := ""; if IsBound( r.cands ) then nc := Length( r.cands ); ords := JoinStringsWithSeparator( List( r.cands, c -> String( c.order ) ), "," ); fi;
        AppendTo( OUT, l, ";", r.status, ";", reason, ";", nc, ";", ords, ";", t, "\n" );
    fi;
od;
CloseStream( OUT );
QUIT;
