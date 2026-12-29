#############################################################################
##  thm5_table.g   the computer statements in the proof of Theorem 5 (REDUCTION.md, Section 10); needs the library of primitive groups (package primgrp)
##
##  Part 1 (Step 2):  the irreducible subgroups H of GL_d(3), d = 2, ..., 7, with |H|_3 = 3: each of them has a subgroup O_q(H), q = 2, 7, 13, that is not
##                    centralised by a Sylow 3-subgroup, or a composition factor Alt(5) (order 60), L_2(7) (168), L_2(11) (660), L_2(13) (1092).
##  Part 2 (Step 5):  the irreducible subgroups H of GL_d(3), d = 3, ..., 7, with non-abelian Sylow 3-subgroups of order at most 3^(10-d), and the 3-subgroups
##                    B <> 1 of H with |N_H(B)|_3 = 3|B| < |H|_3 and O_3( N_H(B) ) = B.
##  Part 3 (Step 8c): 2.M_12 on 3^6: the ranks of the elements of order 3, and the normal subgroups 3^2 of a Sylow 3-subgroup P.
##
SetPrintFormattingStatus( "*stdout*", false );; SetInfoLevel( InfoWarning, 0 );; LoadPackage( "primgrp", false );;
T5_v3 := function( n ) local k; k := 0; while n mod 3 = 0 do n := n / 3; k := k + 1; od; return k; end;;
# the point stabilisers of the affine primitive groups of degree 3^d are the irreducible subgroups of GL_d(3), up to conjugacy
T5_Irr := function( d, test )
    local q, i, G, res;
    q := 3^d; res := [];
    for i in [ 1 .. NrPrimitiveGroups( q ) ] do
        G := PrimitiveGroup( q, i );
        if not test( T5_v3( Size( G ) ) - d ) then continue; fi;
        if Size( Socle( G ) ) <> q then continue; fi;
        Add( res, [ i, G, Stabilizer( G, 1 ) ] );
    od;
    return res;
end;;
T5_Part1 := function()
    local d, l, x, H, P, q, f, kinds, bad;
    for d in [ 2 .. 7 ] do
        l := T5_Irr( d, k -> k = 1 ); kinds := []; bad := 0;
        for x in l do
            H := x[3]; P := SylowSubgroup( H, 3 );
            q := Filtered( Set( Factors( Size( H ) ) ), r -> r <> 3 and Size( CommutatorSubgroup( PCore( H, r ), P ) ) > 1 );
            if Length( q ) = 0 then
                f := List( CompositionSeries( H ), Size ); f := Filtered( List( [ 1 .. Length( f ) - 1 ], j -> f[j] / f[j+1] ), y -> not IsPrimeInt( y ) );
                Add( kinds, Concatenation( "simple factor of order ", String( f ) ) ); if Length( f ) = 0 then bad := bad + 1; fi;
            else Add( kinds, Concatenation( "O_q, q in ", String( q ) ) ); fi;
        od;
        Print( "PART 1, d = ", d, ": ", Length( l ), " groups: ", Collected( kinds ), "; without such a subgroup: ", bad, "\n" );
    od;
end;;
T5_Part2 := function()
    local d, l, x, H, P, iso, PP, found, c, BB, B, N, n, hit;
    for d in [ 3 .. 7 ] do
        l := T5_Irr( d, k -> k >= 3 and k <= 10 - d ); n := 0; hit := 0;
        for x in l do
            H := x[3]; P := SylowSubgroup( H, 3 ); if IsAbelian( P ) then continue; fi;
            n := n + 1; iso := IsomorphismPcGroup( P ); PP := Image( iso ); found := [];
            for c in ConjugacyClassesSubgroups( PP ) do
                BB := Representative( c ); if Size( BB ) = 1 or 9 * Size( BB ) > Size( P ) then continue; fi;
                B := PreImage( iso, BB ); N := Normalizer( H, B );
                if 3^T5_v3( Size( N ) ) <> 3 * Size( B ) or Size( PCore( N, 3 ) ) <> Size( B ) then continue; fi;
                AddSet( found, [ Size( B ), Size( N ) ] );
            od;
            if Length( found ) > 0 then
                hit := hit + 1; Print( "  d = ", d, ", PrimitiveGroup( ", 3^d, ", ", x[1], " ): |H| = ", Size( H ), ", Sylow 3-subgroup ", IdGroup( PP ), ", |O_2(H)| = ", Size( PCore( H, 2 ) ), ", [ |B|, |N_H(B)| ]: ", found, "\n" );
            fi;
        od;
        Print( "PART 2, d = ", d, ": ", n, " groups, with such a subgroup B: ", hit, "\n" );
    od;
end;;
T5_Part3 := function()
    local x, H, V, P, CV, Q, N, cl;
    for x in T5_Irr( 6, k -> k = 3 ) do
        H := x[3]; if Size( H ) <> 190080 or not IsPerfectGroup( H ) then continue; fi;
        V := Socle( x[2] ); P := SylowSubgroup( H, 3 ); CV := Centralizer( V, P ); cl := Filtered( ConjugacyClasses( H ), c -> Order( Representative( c ) ) = 3 );
        Print( "PART 3: 2.M_12, [ rank, number ] of the elements of order 3: ", List( cl, c -> [ 6 - T5_v3( Size( Centralizer( V, Representative( c ) ) ) ), Size( c ) ] ), "\n" );
        for Q in Filtered( NormalSubgroups( P ), y -> Size( y ) = 9 ) do
            N := Normalizer( H, Q );
            Print( "  Q = 3^2 normal in P: |N_H(Q)| = ", Size( N ), ", N_H(Q)/Q = ", StructureDescription( N / Q ), ", |C_V(Q)| = ", Size( Centralizer( V, Q ) ), ", N_H(Q) moves C_V(P): ", not IsNormal( ClosureGroup( N, V ), CV ), "\n" );
        od;
    od;
end;;
T5_Part1(); T5_Part2(); T5_Part3(); Print( "END\n" );
QUIT;
