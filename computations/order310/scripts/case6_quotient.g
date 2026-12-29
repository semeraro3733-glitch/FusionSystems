#############################################################################
##  case6_quotient.g   case (6) of the reduction (REDUCTION.md, Section 10) for |T/E| >= 9: the groups T of order 3^n, n = 6, ..., 9, of Section 9
##            together with E; is E invariant under O^{3'}( Aut( T ) )?   Run in ../generators
##
##  To be set before:  WORK (directory for the intermediate sets), NN, OUT.
##  Output lines:  Q;<name>;<|E|>;<T/E>;<E abelian>;<number of images of E under Aut(T)>;<number under O^{3'}(Aut(T))>;<V in one of these images U, U <> E (0/1)>;<ms>
##    (V: the non-trivial chief factor for the split types, V = 1 for the others)
##
Read( "bigsets.g" );;
BIG_Out := [];;
# E is stored as well: for the split types E = C_S( V ), V the module; for the other types E = O_3( G )
BIG_Add := function( name, S )
    Error( "BIG_Add: E is not known" );
end;;
BIG_Split := function( D, act )
    local M, S, V;
    M := GModuleByMats( List( Pcgs( D ), act ), F3 ); S := SplitExtension( D, M );
    V := Subgroup( S, Pcgs( S ){[ Length( Pcgs( D ) ) + 1 .. Length( Pcgs( S ) ) ]} );
    if Size( V ) <> 3^( M.dimension ) or not IsNormal( S, V ) or not IsElementaryAbelian( V ) then Error( "BIG_Split" ); fi;
    BIG_LastE := Centralizer( S, V ); BIG_LastV := V; return S;
end;;
BIG_Add := function( name, S ) Add( BIG_Out, [ name, S, BIG_LastE, BIG_LastV ] ); end;;
BIG_XB := function( name, y, triv )
    local h, l, i, S;
    h := XB2_Setup( name, y[2], [ [ "X", List( GeneratorsOfGroup( y[2] ), y[3] ) ] ] );
    if not XB2_Check( h ) then Print( "#W ", name, ": check failed\n" ); fi;
    l := XB2_Get( h, [ triv, 1 ] );
    for i in [ 1 .. Length( l ) ] do
        S := SylowSubgroup( l[i], 3 ); BIG_LastE := XB_E( h, l[i] ); BIG_LastV := TrivialSubgroup( S ); if not IsSubset( S, BIG_LastE ) then Error( "BIG_XB" ); fi;
        BIG_Add( Concatenation( name, ";1^", String( triv ), ";", String( i ) ), S );
    od;
end;;
C6Q_Run := function()
    local x, T, E, t, A, gens, orb, P, O, o, ok;
    for x in BIG_Out do
        T := x[2]; E := x[3]; t := Runtime();
        if IsAbelian( E ) then XB2_Line( OUT, Concatenation( "Q;", x[1], ";", String( Size( E ) ), ";;1;;;;" ) ); continue; fi;
        A := AutomorphismGroup( T ); gens := GeneratorsOfGroup( A );
        orb := Orbit( A, E, gens, gens, function( U, a ) return Image( a, U ); end );
        P := Group( List( gens, a -> PermList( List( orb, U -> Position( orb, Image( a, U ) ) ) ) ), () );
        O := NormalClosure( P, SylowSubgroup( P, 3 ) ); o := Orbit( O, 1 );
        ok := 0; if ForAny( orb{o}, U -> U <> E and IsSubset( U, x[4] ) ) then ok := 1; fi;
        XB2_Line( OUT, Concatenation( "Q;", x[1], ";", String( Size( E ) ), ";", String( AbelianInvariants( T/E ) ), ";0;", String( Length( orb ) ), ";", String( Length( o ) ), ";", String( ok ), ";", String( Runtime() - t ) ) );
    od;
end;;
PrintTo( OUT, "" );
BIG_All( NN );; Print( "GROUPS ", Length( BIG_Out ), "\n" ); C6Q_Run(); Print( "CHUNKEND\n" );
QUIT;
