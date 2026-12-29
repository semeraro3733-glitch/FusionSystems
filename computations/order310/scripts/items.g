#############################################################################
##  items.g   runs through the items ( S, W ) of the main list and calls a handler for each of them
##
##  The file that reads this one defines
##    RI_New()                    a new record of counters (component n: number of items),
##    RI_One( c, name, i, S, W )  the handler; name = "<type>;<D>", i = number of the item,
##    RI_End( c, name )           at the end of a job; name = "<type>;<D>;<from>-<to>".
##  Global: GENDIR (directory of these scripts), NN ( |S| = 3^NN ), OUT (output file),
##    JOBS = list of [ type, D, from, to ]  (type M, A, B, C, D, NM, ME;  D = number of the group of order 3^(NN-u);  to = 0: up to the last item)
##         or [ "ext", name, from, to, file ]  (groups G of an extension set, one code in each line of the file)
##
Read( Concatenation( GENDIR, "/direct.g" ) );; Read( Concatenation( GENDIR, "/v5.g" ) );; Read( Concatenation( GENDIR, "/v5b.g" ) );; Read( Concatenation( GENDIR, "/next.g" ) );;
Read( Concatenation( GEN_REPO, "order39/scripts/stage1b.g" ) );;
RI_Line := function( file, line )
    local o; o := OutputTextFile( file, true ); SetPrintFormattingStatus( o, false ); PrintTo( o, line, "\n" ); CloseStream( o );
end;;
RI_Str := x -> ReplacedString( String( x ), " ", "" );;
RI_Direct := function( type, id, from, to )
    local T, D, d, l, i, x, S, W, c;
    T := GEN_Types.( type ); D := SmallGroup( 3^( NN - T.u ), id ); d := GEN_AutData( D ); l := GEN_Data( T, d ); c := RI_New();
    if to = 0 or to > Length( l ) then to := Length( l ); fi;
    for i in [ from .. to ] do
        x := l[i]; S := GEN_BuildS( T, D, d.pc, x[1], x[2], x[3] ); W := GEN_V0Last( T, S, x[1], x[2] );
        RI_One( c, Concatenation( type, ";", String( id ) ), i, S, W );
    od;
    RI_End( c, Concatenation( type, ";", String( id ), ";", String( from ), "-", String( to ) ) );
    return c.n;
end;;
# the item ( S, W ) of a group G with G/O_3( G ) = SL_2(3), A_4 (r = 2), 7:3 (r = 7) or 13:3 (r = 13); fail if W = 1
RI_FromG := function( G )
    local E, Q, O, W, P, pc, S, r;
    r := First( [ 13, 7, 2 ], p -> Size( G ) mod p = 0 );
    E := PCore( G, 3 ); Q := SylowSubgroup( G, r ); O := Omega( Center( E ), 3 ); W := CommutatorSubgroup( O, Q );
    if Size( W ) = 1 then return fail; fi;
    P := SylowSubgroup( G, 3 ); pc := Pcgs( P ); S := PcGroupWithPcgs( pc );
    return [ S, Subgroup( S, List( GeneratorsOfGroup( W ), w -> PcElementByExponentsNC( Pcgs( S ), ExponentsOfPcElement( pc, w ) ) ) ) ];
end;;
RI_Ext := function( name, from, to, file )
    local s, l, i, y, c, r, n0, h;
    s := InputTextFile( file ); l := Filtered( SplitString( ReadAll( s ), "\n" ), x -> Length( x ) > 0 ); CloseStream( s );
    if to = 0 or to > Length( l ) then to := Length( l ); fi;
    h := First( [ [ "SL23", 24 ], [ "A4", 12 ], [ "13", 39 ], [ "7", 21 ] ], x -> name{[ 1 .. Length( x[1] ) ]} = x[1] )[2]; c := RI_New(); n0 := 0;
    for i in [ from .. to ] do
        y := RI_FromG( PcGroupCode( Int( l[i] ), h * 3^( NN - 1 ) ) );
        if y = fail then n0 := n0 + 1; else RI_One( c, Concatenation( name, ";-" ), i, y[1], y[2] ); fi;
    od;
    RI_End( c, Concatenation( name, ";-;", String( from ), "-", String( to ) ) );
    Print( "#I ", name, " ", n0, " groups with W = 1\n" );
    return c.n;
end;;
RI_Run := function()
    local t0, j, n;
    t0 := Runtime(); PrintTo( OUT, "" );      # an interrupted chunk starts again with an empty file
    for j in JOBS do
        if j[1] = "ext" then n := RI_Ext( j[2], j[3], j[4], j[5] ); else n := RI_Direct( j[1], j[2], j[3], j[4] ); fi;
        Print( "JOB ", j, ": ", n, " items, ", Runtime() - t0, "\n" );
    od;
end;;
