# The five groups as subdirect products: T = W, X, Y (81#7,8,9), an automorphism f of T with f: s -> s, s1 -> s1 s3, That = T<f>;
# S(That) = { (g,h) in That x That : gT = (hT)^-1 }.  Compare with the stored groups.
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "anupq", false );
Read( "<scratch>/fam2/codes5.g" );
sdp := function( H, T )     # subdirect products of H with itself over H/T: gT = hT and gT = hT^-1
    local d, i1, i2, x, gens, l, e;
    d := DirectProduct( H, H ); i1 := Embedding( d, 1 ); i2 := Embedding( d, 2 ); x := First( GeneratorsOfGroup( H ), g -> not g in T ); l := [];
    for e in [ 1, -1 ] do
        gens := Concatenation( List( GeneratorsOfGroup( T ), g -> Image( i1, g ) ), List( GeneratorsOfGroup( T ), g -> Image( i2, g ) ), [ Image( i1, x ) * Image( i2, x^e ) ] );
        Add( l, Subgroup( d, gens ) );
    od;
    return l;
end;
for j in JOBS do
    S := PcGroupCode( j[2], 3^9 );
    H := SmallGroup( 243, j[3] );
    Print( "#H ", j[1], " 243#", j[3], " class ", NilpotencyClassOfGroup( H ), " d ", RankPGroup( H ), " maximal subgroups ", SortedList( List( MaximalSubgroups( H ), M -> IdGroup( M )[2] ) ), " |Z| ", Size( Centre( H ) ), " exponent ", Exponent( H ), "\n" );
    for T in Filtered( MaximalSubgroups( H ), M -> IdGroup( M ) = [ 81, j[4] ] ) do
        l := sdp( H, T );
        Print( "#SDP ", j[1], " T = 81#", j[4], " characteristic ", IsCharacteristicSubgroup( H, T ), " orders ", List( l, Size ), " isomorphic to S (gT=hT, gT=hT^-1): ", List( l, U -> IsIsomorphicPGroup( S, Image( IsomorphismPcGroup( U ) ) ) ), "\n" );
    od;
od;
Print( "#DONE\n" ); QUIT;
