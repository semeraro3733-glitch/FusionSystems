#############################################################################
##  elab.g   the computer statement in the proof of Theorem 6 (REDUCTION.md, 7.0); needs the library of primitive groups (package primgrp)
##
##  For d = 3, ..., 7: the irreducible subgroups H of GL_d(3), up to conjugacy, with |H|_3 = 3, such that an element x of order 3 has exactly one non-trivial
##  Jordan block, of size 3.  The point stabilisers of the affine primitive groups of degree 3^d are the irreducible subgroups of GL_d(3).
##  Result: such groups exist for d = 3, 4, 5, and none for d = 6, 7.
##
SetPrintFormattingStatus( "*stdout*", false );; SetInfoLevel( InfoWarning, 0 );; LoadPackage( "primgrp", false );;
EL_v3 := function( n ) local k; k := 0; while n mod 3 = 0 do n := n / 3; k := k + 1; od; return k; end;;
EL_Test := function( d )
    local q, i, G, H, V, x, pc, one, m, r1, r2, total, hits;
    q := 3^d; total := 0; hits := [];
    for i in [ 1 .. NrPrimitiveGroups( q ) ] do
        G := PrimitiveGroup( q, i );
        if EL_v3( Size( G ) ) <> d + 1 then continue; fi;
        V := Socle( G ); if Size( V ) <> q then continue; fi;
        total := total + 1; H := Stabilizer( G, 1 ); x := First( GeneratorsOfGroup( SylowSubgroup( H, 3 ) ), y -> Order( y ) = 3 );
        # ranks of x - 1 and (x - 1)^2 on V
        r1 := d - EL_v3( Size( Centralizer( V, x ) ) );
        r2 := EL_v3( Size( Subgroup( V, List( GeneratorsOfGroup( V ), v -> Comm( Comm( v, x ), x ) ) ) ) );
        if r1 = 2 and r2 = 1 then Add( hits, [ i, Size( H ), Size( NormalClosure( H, Group( x ) ) ) ] ); fi;
    od;
    Print( "ELAB d = ", d, ": ", total, " irreducible groups with |H|_3 = 3; x with blocks [ 1^", d - 3, ", 3 ]: ", Length( hits ), " groups; [ |O^{3'}(H)|, number ]: ", Collected( List( hits, h -> h[3] ) ), "\n" );
end;;
for d in [ 3 .. 7 ] do EL_Test( d ); od; Print( "END\n" );
QUIT;
