#############################################################################
##  case6.g   case (6) of the reduction (REDUCTION.md, Section 10): the groups T = N_S( E ), |T/E| = 3, are the members of the lists for
##            |T| = 3^NN, NN <= 9, in which E = C_T( W ) is not abelian and not invariant under O^{3'}( Aut( T ) )
##
##  To be set before:  GENDIR, NN, OUT, JOBS (see items.g).  Output lines:
##    D;<type>;<D>;<from>-<to>;<items>;<E abelian>;<E visibly characteristic>;<E characteristic by the colour test>;<invariant under O^{3'}(Aut(T))>;<moved>;<Aut(T) not computed>;<ms>
##    6;<type>;<D>;<item>;<moved or deferred>;<number of images of E under O^{3'}(Aut(T))>;<those E' of them with W <= E' for all of them: 0/1>;<code of T>;<exponents of generators of W>
##
Read( Concatenation( GENDIR, "/items.g" ) );;
RI_Keys := [ "n", "abelian", "char", "colour", "inv", "moved", "deferred", "ms" ];;
RI_New := function() local c, k; c := rec(); for k in RI_Keys do c.( k ) := 0; od; return c; end;;
# the images of E under O^{3'}( Aut( T ) ) (E is a maximal subgroup of T)
C6_Orbit := function( T, E, a )
    local F, Phi, pc, r, mats, f, G, hom, P, O, gens, orb;
    F := GF( 3 ); Phi := FrattiniSubgroup( T ); pc := ModuloPcgs( T, Phi ); r := Length( pc );
    mats := Set( List( Concatenation( a.glAutos, a.agAutos ), f -> FS38_FrattiniMatrix( pc, g -> ImagesRepresentative( f, g ) ) ) );
    mats := Filtered( mats, m -> not IsOne( m ) );
    f := NullspaceMat( TransposedMat( List( GeneratorsOfGroup( E ), g -> ExponentsOfPcElement( pc, g ) * One( F ) ) ) )[1];
    if ForAll( mats, m -> RankMat( [ f, f * TransposedMat( m ) ] ) = 1 ) then return [ E ]; fi;
    G := Group( mats, IdentityMat( r, F ) );
    hom := ActionHomomorphism( G, Filtered( Elements( F^r ), x -> not IsZero( x ) ), OnRight ); P := Image( hom );
    O := NormalClosure( P, SylowSubgroup( P, 3 ) );
    gens := List( GeneratorsOfGroup( O ), x -> TransposedMat( PreImagesRepresentative( hom, x ) ) );
    f := NormedRowVector( f );
    if Length( gens ) = 0 then return [ E ]; fi;
    orb := Orbit( Group( gens ), f, OnLines );
    return List( orb, f -> ClosureGroup( Phi, List( NullspaceMat( TransposedMat( [ f ] ) ), v -> PcElementByExponentsNC( pc, List( v, IntFFE ) ) ) ) );
end;;
# used when Aut( T ) is not computed within the limits: is E the only maximal subgroup of T with its invariants?
C6_Unique := function( T, E )
    local inv, k;
    inv := U -> [ AbelianInvariants( U ), Size( DerivedSubgroup( U ) ), AbelianInvariants( Center( U ) ), Exponent( U ) ]; k := inv( E );
    return ForAll( MaximalSubgroups( T ), U -> U = E or inv( U ) <> k );
end;;
RI_One := function( c, name, i, S, W )
    local t, E, a, orb, ok, res;
    t := Runtime(); c.n := c.n + 1; E := Centralizer( S, W );
    res := function( k ) c.( k ) := c.( k ) + 1; c.ms := c.ms + Runtime() - t; end;
    if IsAbelian( E ) then res( "abelian" ); return; fi;
    if V0_CharSearch( S, E ) then res( "char" ); return; fi;
    if V5_HyperplaneByColour( S, E, FS38_CHARS( S ) ) then res( "colour" ); return; fi;
    a := V5_Aut( S );
    if IsBound( a.deferred ) then
        if C6_Unique( S, E ) then res( "inv" ); return; fi;
        orb := []; ok := 0; res( "deferred" );
    else
        orb := C6_Orbit( S, E, a );
        if not E in orb then Error( "case6: orbit" ); fi;
        if Length( orb ) = 1 then res( "inv" ); return; fi;
        ok := 0; if ForAll( orb, U -> IsSubset( U, W ) ) then ok := 1; fi;
        res( "moved" );
    fi;
    RI_Line( OUT, Concatenation( "6;", name, ";", String( i ), ";", [ "deferred", "moved" ][ SignInt( Length( orb ) ) + 1 ], ";", String( Length( orb ) ), ";", String( ok ), ";", String( CodePcGroup( S ) ), ";",
        RI_Str( List( GeneratorsOfGroup( W ), g -> ExponentsOfPcElement( Pcgs( S ), g ) ) ) ) );
end;;
RI_End := function( c, name ) RI_Line( OUT, Concatenation( "D;", name, ";", JoinStringsWithSeparator( List( RI_Keys, k -> String( c.( k ) ) ), ";" ) ) ); end;;
RI_Run();
Print( "CHUNKEND\n" );
QUIT;
