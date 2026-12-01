# Condition C (r3c3_122/notes.md) for the groups listed in a file of lines  k;key;code  (1 December 2026).
SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
lines := [ [ 1, 0, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ], [ 1, 1, 0 ], [ 1, 2, 0 ], [ 1, 0, 1 ], [ 1, 0, 2 ], [ 0, 1, 1 ], [ 0, 1, 2 ],
           [ 1, 1, 1 ], [ 1, 1, 2 ], [ 1, 2, 1 ], [ 1, 2, 2 ] ];
CondC := function( S )
    local FrS, g, good, v, x;
    FrS := FrattiniSubgroup( S );
    g := MinimalGeneratingSet( S );
    good := [];
    for v in lines do
        x := Product( [ 1 .. 3 ], i -> g[i]^v[i] );
        Add( good, [ v, x^3 = One( S ), Index( FrS, Centralizer( FrS, x ) ) ] );
    od;
    return good;
end;
for l in SplitString( StringFile( INFILE ), "\n" ) do
    w := SplitString( l, ";" );
    S := PcGroupCode( Int( w[3] ), 3^9 );
    c := CondC( S );
    Print( w[1], ";", w[2]{[ 1 .. Minimum( 60, Length( w[2] ) ) ]}, ";C=", ForAny( c, t -> t[2] and t[3] <= 3 ),
           ";lines with |[Phi,x]|<=3: ", List( Filtered( c, t -> t[3] <= 3 ), t -> [ t[1], t[2], t[3] ] ), "\n" );
od;
QUIT;
