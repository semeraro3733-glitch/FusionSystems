# S_33 = 3^{1+2} x 729#321 and S_34 = 3^{1+2} x 729#307 among the descendants of SmallGroup(6561,1379028) in the library
Read( "<scratch>/libcmp/d1379028.g" );  # DL := [ codes ]
inv := G -> [ RankPGroup( G ), Size( Centre( G ) ), Size( DerivedSubgroup( G ) ), Exponent( G ), AbelianInvariants( Centre( G ) ), Length( ConjugacyClasses( G ) ),
              Collected( List( ConjugacyClasses( G ), c -> [ Size( c ), Order( Representative( c ) ) ] ) ) ];
e27x := SmallGroup( 27, 3 );
T := [ [ "S_33", 321 ], [ "S_34", 307 ] ];
for t in T do t[3] := inv( DirectProduct( e27x, SmallGroup( 729, t[2] ) ) ); Print( "#T ", t[1], " ", t[3]{[ 1 .. 6 ]}, "\n" ); od;
for i in [ K, K + 4 .. Length( DL ) - ( ( Length( DL ) - K ) mod 4 ) ] do
    G := PcGroupCode( DL[i], 3^9 );
    v := inv( G );
    for t in T do if v = t[3] then
        f := DirectFactorsOfGroup( G );
        Print( "#HIT ", t[1], " position ", i, " direct factors ", List( f, function( x ) if Size( x ) <= 729 then return IdGroup( x ); else return Size( x ); fi; end ), "\n" );
    fi; od;
od;
Print( "#DONE\n" );
QUIT;
