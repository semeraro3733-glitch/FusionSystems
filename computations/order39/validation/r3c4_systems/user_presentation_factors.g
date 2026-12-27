# T = Y1 x Y2 for the factors determined by the system: Y2 = C_{E1}(Q1) and Y1 = C_{E2}(Q2) (user_presentation_describe.out)
Read( "user_presentation_def.g" );
OUT := "user_presentation_factors.out"; PrintTo( OUT, "" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
el := List( GeneratorsOfGroup( S ), x -> x );
aa := el[1]; bb := el[2]; cc := el[3]; dd := el[4]; ee := el[5]; ff := el[6]; gg := el[7]; hh := el[8]; ii := el[9];
T := Subgroup( S, [ bb, cc, dd, ee ] );
Y1 := Subgroup( S, [ cc, ee ] ); Y2 := Subgroup( S, [ bb^2 * cc, dd^2 * ee * hh ] );
V1 := Subgroup( S, [ cc, hh ] ); V2 := Subgroup( S, [ bb^2 * cc, hh^2 * ii ] );
Out( "|T| = 3^", LogInt( Size( T ), 3 ), ", |Y1| = ", Size( Y1 ), ", |Y2| = ", Size( Y2 ), ", IdGroup ", IdGroup( Y1 ), IdGroup( Y2 ), "\n" );
Out( "Y1 meet Y2 = 1: ", Size( Intersection( Y1, Y2 ) ) = 1, ", [Y1,Y2] = 1: ", ForAll( GeneratorsOfGroup( Y1 ), x -> ForAll( GeneratorsOfGroup( Y2 ), y -> Comm( x, y ) = One( S ) ) ),
     ", Y1 Y2 = T: ", ClosureGroup( Y1, Y2 ) = T, "\n" );
Out( "V1 <= Y1: ", IsSubset( Y1, V1 ), ", V2 <= Y2: ", IsSubset( Y2, V2 ), ", V1 = Z(Y1)<c>: ", V1 = ClosureGroup( Centre( Y1 ), cc ), "\n" );
Out( "a normalizes Y1 and Y2: ", [ Y1^aa = Y1, Y2^aa = Y2 ], "; a^3 = f^2 g h i: ", aa^3 = ff^2 * gg * hh * ii, "\n" );
Out( "DONE\n" );
