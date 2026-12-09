# details of the subgroups E of check.g for which FS39_Pattern32Candidates( S, E ) is not []: the order of the
# image of N_S(E) on E/Phi(E), |Phi(E)|, and the Jordan types of y, a, ay, ay^2 on E/Phi(E)
Read( FS39_Path( "validation/r4c3_425/i24/check.g" ) );
I24Debug := function( P, maxn )
    local S, g, a, b, c, y, z1, z2, zexp, Phi, ih, h, hp, Nh, lam, mu, E, pcM, mat, mats, T, n;
    S := MakeS425( P ); g := Pcgs( S );
    a := g[1]; b := g[2]; c := g[3]; y := g[4]; z1 := g[5]; z2 := g[6];
    zexp := x -> ExponentsOfPcElement( g, x ){[ 7 .. 9 ]} * One( GF( 3 ) );
    Phi := FrattiniSubgroup( S ); n := 0;
    for ih in [ 1 .. 4 ] do
        h := b^I24_LINES[ih][1] * c^I24_LINES[ih][2];
        hp := b^I24_COMP[ih][1] * c^I24_COMP[ih][2];
        Nh := List( [ y, z1, z2 ], r -> zexp( Comm( r, h ) ) );
        if RankMat( Nh ) <> 1 or not IsZero( Nh[2] ) or not IsZero( Nh[3] ) then continue; fi;
        for lam in [ 0 .. 2 ] do for mu in [ 0 .. 2 ] do
            E := Subgroup( S, Concatenation( [ h * y^lam, hp * y^mu ], GeneratorsOfGroup( Phi ) ) );
            if FS39_Pattern32Candidates( S, E ) = [] then continue; fi;
            n := n + 1; if n > maxn then return; fi;
            pcM := InducedPcgs( g, E ) mod InducedPcgs( g, FrattiniSubgroup( E ) );
            mat := s -> List( pcM, e -> ExponentsOfPcElement( pcM, e^s ) ) * One( GF( 3 ) );
            mats := List( [ y, a, a * y, a * y^2 ], mat );
            Print( "  h ", ih, " lam ", lam, " mu ", mu, ": |Phi(E)| = ", Size( FrattiniSubgroup( E ) ), ", dim W = ", Length( pcM ),
                   ", types y, a, ay, ay^2: ", List( mats, FS39_JordanType ),
                   ", tau(h), tau(h') in Phi(E): ", [ Comm( z1^0 * Comm( h, a ), a ) in FrattiniSubgroup( E ), Comm( Comm( hp, a ), a ) in FrattiniSubgroup( E ) ], "\n" );
        od; od;
    od;
end;
I24DebugRun := function()
    local lines, l, w, d, P, i;
    lines := Filtered( SplitString( StringFile( FS39_Path( "validation/r4c3_425/i24/sample_lines.txt" ) ), "\n" ), l -> l <> "" );
    for i in [ 1 .. 3 ] do
        w := SplitString( lines[i], " " );
        d := List( w[2], c -> IntChar( c ) - 48 );
        P := List( [ 0 .. 12 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
        Print( "group ", w[1], " P = ", P, "\n" );
        I24Debug( P, 4 );
    od;
end;
