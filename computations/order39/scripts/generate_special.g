#############################################################################
##
##  generate_special.g   The families of groups of order 3^9 which are
##                       written down directly: rank 1 (cyclic), rank 9
##                       (elementary abelian) and rank 8.
##
##  A group G of order 3^9 and rank 8 has |Phi(G)| = 3 and G' <= Phi(G): it
##  is C_9 x 3^7, or E x 3^(8-2k) with E extraspecial of order 3^(1+2k)
##  (two types, k = 1, ..., 4), or (C_9 o 3^(1+2k)) x 3^(7-2k) with a central
##  product (k = 1, 2, 3): 12 groups, the number given by GRPS39 (immediate
##  descendants of the elementary abelian group of order 3^8).  GRPS39 does
##  not provide these groups; the numbering in data/groups/r8c2.txt is ours
##  (age 0 in the file).
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/generate_special.g -c 'FS39_GenerateSpecial(); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );

FS39_WriteFamilyFile := function( r, c, groups, parent )
    local file, out, k, G;
    file := FS39_Path( "data/groups/", FS39_FamilyName( r, c ), ".txt" );
    out := OutputTextFile( file, false ); SetPrintFormattingStatus( out, false );
    for k in [ 1 .. Length( groups ) ] do
        G := Image( IsomorphismPcGroup( groups[k] ) );
        if Size( G ) <> 3^9 or RankPGroup( G ) <> r or PClassPGroup( G ) <> c then Error( "wrong group in the family ", r, " ", c ); fi;
        AppendTo( out, k, ";", parent[1], ";", parent[2], ";0;", CodePcGroup( G ), "\n" );
    od;
    CloseStream( out );
end;

FS39_GenerateSpecial := function()
    local L, k, t, E, C, D, e1, e2, z, N, Q, inv;
    FS39_WriteFamilyFile( 1, 9, [ CyclicGroup( 3^9 ) ], [ 6561, 1 ] );
    FS39_WriteFamilyFile( 9, 1, [ ElementaryAbelianGroup( 3^9 ) ], [ 0, 0 ] );
    L := [ AbelianGroup( Concatenation( [ 9 ], List( [ 1 .. 7 ], i -> 3 ) ) ) ];
    for k in [ 1 .. 4 ] do
        for t in [ '+', '-' ] do
            E := ExtraspecialGroup( 3^( 2 * k + 1 ), t );
            if k < 4 then E := DirectProduct( E, ElementaryAbelianGroup( 3^( 8 - 2 * k ) ) ); fi;
            Add( L, E );
        od;
    od;
    for k in [ 1 .. 3 ] do
        E := ExtraspecialGroup( 3^( 2 * k + 1 ), '+' ); C := CyclicGroup( 9 );
        D := DirectProduct( C, E );
        e1 := Embedding( D, 1 ); e2 := Embedding( D, 2 );
        z := Image( e2, First( GeneratorsOfGroup( Center( E ) ), x -> not IsOne( x ) ) );
        N := Subgroup( D, [ Image( e1, C.1^3 ) * z^-1 ] );
        if Size( N ) <> 3 or not IsCentral( D, N ) then Error( "central product" ); fi;
        Q := D / N;
        Q := DirectProduct( Q, ElementaryAbelianGroup( 3^( 7 - 2 * k ) ) );
        Add( L, Q );
    od;
    # pairwise non-isomorphic: [ abelian, |Z|, exponent, number of elements of order 3 ]
    inv := List( L, G -> [ IsAbelian( G ), Size( Center( G ) ), Exponent( G ), Number( ConjugacyClasses( G ), c -> Order( Representative( c ) ) = 3 ),
                           Sum( Filtered( ConjugacyClasses( G ), c -> Order( Representative( c ) ) = 3 ), Size ) ] );
    if Length( Set( inv ) ) <> Length( L ) or Length( L ) <> 12 then Error( "the 12 groups of rank 8" ); fi;
    FS39_WriteFamilyFile( 8, 2, L, [ 6561, 1396077 ] );
    Print( "rank 1: 1 group, rank 9: 1 group, rank 8: ", Length( L ), " groups (pairwise different invariants)\n" );
end;
