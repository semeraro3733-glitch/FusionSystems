# DoubleCosetRepsAndSizes( G, U, V ) lists the double cosets U g V (not V g U): a check on S5 (30 November 2026)
G := SymmetricGroup( 5 ); U := Group( (1,2,3) ); V := Group( (1,2), (4,5) );
d := DoubleCosetRepsAndSizes( G, U, V );
Print( "number ", Length( d ), "\n" );
# check: the sets U*r*V partition G
sets := List( d, p -> Set( Concatenation( List( Elements( U ), u -> List( Elements( V ), v -> u * p[1] * v ) ) ) ) );
Print( "U r V partition: ", Sum( List( sets, Length ) ) = Size( G ) and Length( Set( Concatenation( sets ) ) ) = Size( G ), ", sizes ", List( d, p -> p[2] ) = List( sets, Length ), "\n" );
sets2 := List( d, p -> Set( Concatenation( List( Elements( V ), v -> List( Elements( U ), u -> v * p[1] * u ) ) ) ) );
Print( "V r U partition: ", Length( Set( Concatenation( sets2 ) ) ) = Size( G ), "\n" );
QUIT;
