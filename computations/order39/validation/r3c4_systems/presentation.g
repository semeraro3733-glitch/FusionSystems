# A power-commutator presentation of r3c4.124374 (descendant 7940 of SmallGroup(3^7,1286)), and of r3c4.116444
# (descendant 10) for comparison (1 December 2026).  The group is PcGroupCode( code, 3^9 ) with the code of
# work/recompute/r3c4.124374_codes.txt; it is checked again against a fresh generation of the descendants of
# SmallGroup(2187,1286) with anupq.  Output: presentation.out (GAP and Magma syntax).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "anupq", false );
OUT := FS_Repo( "order39/validation/r3c4_systems/presentation.out" );
STREAM := OutputTextFile( OUT, false );
SetPrintFormattingStatus( STREAM, false );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ STREAM ], arg ) ); end;
codes := rec( 116444 := 26786983954486368319606936568217225296624744899284110052760252910017800918311780121,
              124374 := 26786984046675549817127557133730070943631723090530747057866296000047078268601253657 );
ages := rec( 116444 := 10, 124374 := 7940 );
desc := PqDescendants( SmallGroup( 2187, 1286 ) : StepSize := 2 );
Out( "SmallGroup(2187,1286) has ", Length( desc ), " immediate descendants of order 3^9 (anupq)\n\n" );
# the word of a pc element in the generators a1..a9, as a GAP / Magma product
Word := function( pcgs, x )
    local e, parts, i;
    e := ExponentsOfPcElement( pcgs, x );
    parts := [];
    for i in [ 1 .. Length( e ) ] do
        if e[i] = 1 then Add( parts, Concatenation( "a", String( i ) ) );
        elif e[i] > 1 then Add( parts, Concatenation( "a", String( i ), "^", String( e[i] ) ) ); fi;
    od;
    if Length( parts ) = 0 then return "1"; fi;
    return JoinStringsWithSeparator( parts, "*" );
end;
for label in [ 124374, 116444 ] do
    S := PcGroupCode( codes.( label ), 3^9 );
    pcgs := Pcgs( S );
    n := Length( pcgs );
    Out( "r3c4.", label, " = descendant ", ages.( label ), " of SmallGroup(2187,1286); code ", codes.( label ), "\n" );
    Out( "  same code as anupq's descendant ", ages.( label ), ": ", CodePcGroup( desc[ ages.( label ) ] ) = codes.( label ), "\n" );
    Out( "  order 3^", Length( Factors( Size( S ) ) ), ", d(S) = ", RankPGroup( S ), ", 3-class ", PClassPGroup( S ),
         ", nilpotency class ", NilpotencyClassOfGroup( S ), ", exponent ", Exponent( S ), ", |Z(S)| = ", Size( Centre( S ) ),
         ", |S'| = ", Size( DerivedSubgroup( S ) ), ", S/S' = ", AbelianInvariants( S ), "\n" );
    Out( "  relative orders ", RelativeOrders( pcgs ), "\n" );
    # GAP: relations a_i^3 = w and Comm(a_j, a_i) = w (j > i), trivial ones omitted
    rels := [];
    for i in [ 1 .. n ] do
        w := Word( pcgs, pcgs[i]^3 );
        Add( rels, Concatenation( "a", String( i ), "^3 = ", w ) );
    od;
    comms := [];
    for i in [ 1 .. n ] do
        for j in [ i + 1 .. n ] do
            c := Comm( pcgs[j], pcgs[i] );
            if c <> One( S ) then
                Add( comms, Concatenation( "[a", String( j ), ",a", String( i ), "] = ", Word( pcgs, c ) ) );
            fi;
        od;
    od;
    Out( "  power relations:\n" );
    for r in rels do Out( "    ", r, "\n" ); od;
    Out( "  non-trivial commutator relations ([x,y] = x^-1 y^-1 x y; all other pairs commute):\n" );
    for r in comms do Out( "    ", r, "\n" ); od;
    # Magma: PolycyclicGroup with conjugate relations a_j^a_i = a_j * [a_j, a_i]
    mrels := [];
    for i in [ 1 .. n ] do
        w := pcgs[i]^3;
        if w <> One( S ) then Add( mrels, Concatenation( "a", String( i ), "^3 = ", Word( pcgs, w ) ) ); fi;
    od;
    for i in [ 1 .. n ] do
        for j in [ i + 1 .. n ] do
            c := Comm( pcgs[j], pcgs[i] );
            if c <> One( S ) then
                Add( mrels, Concatenation( "a", String( j ), "^a", String( i ), " = ", Word( pcgs, pcgs[j]^pcgs[i] ) ) );
            fi;
        od;
    od;
    Out( "  Magma:\n    G<", JoinStringsWithSeparator( List( [ 1 .. n ], i -> Concatenation( "a", String( i ) ) ), "," ),
         "> := PolycyclicGroup< ", JoinStringsWithSeparator( List( [ 1 .. n ], i -> Concatenation( "a", String( i ) ) ), "," ), " |\n      ",
         JoinStringsWithSeparator( mrels, ",\n      " ), " >;\n" );
    Out( "  GAP:  S := PcGroupCode( ", codes.( label ), ", 3^9 );\n" );
    # check: the group defined by the printed relations (as a finitely presented group, made a pc group with the
    # same generators) is the group S, with the same pc presentation
    F := FreeGroup( n );
    gen := GeneratorsOfGroup( F );
    ev := function( str )
        local res, t, w, k, ex;
        if str = "1" then return One( F ); fi;
        res := One( F );
        for t in SplitString( str, "*" ) do
            w := SplitString( t, "^" );
            k := Int( w[1]{[ 2 .. Length( w[1] ) ]} );
            ex := 1;
            if Length( w ) = 2 then ex := Int( w[2] ); fi;
            res := res * gen[k]^ex;
        od;
        return res;
    end;
    frels := [];
    for r in rels do
        w := SplitString( r, " = " );
        w := Filtered( w, x -> x <> "" );
        Add( frels, ev( w[1] ) / ev( w[2] ) );
    od;
    for r in comms do
        w := Filtered( SplitString( r, " = " ), x -> x <> "" );
        k := List( SplitString( w[1]{[ 2 .. Length( w[1] ) - 1 ]}, "," ), x -> Int( x{[ 2 .. Length( x ) ]} ) );
        Add( frels, Comm( gen[ k[1] ], gen[ k[2] ] ) / ev( w[2] ) );
    od;
    for i in [ 1 .. n ] do
        for j in [ i + 1 .. n ] do
            if Comm( pcgs[j], pcgs[i] ) = One( S ) then Add( frels, Comm( gen[j], gen[i] ) ); fi;
        od;
    od;
    G := PcGroupFpGroup( F / frels );
    Out( "  check: the printed relations define a group of order ", Size( G ), " with the same code: ", CodePcGroup( G ) = codes.( label ), "\n\n" );
od;
Out( "DONE\n" );
CloseStream( STREAM );
QUIT;
