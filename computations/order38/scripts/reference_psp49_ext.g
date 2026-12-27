#############################################################################
##
##  reference_psp49_ext.g
##
##  The saturated fusion systems on S = Syl_3(PSp4(9)) (enumerated as in
##  Stage 2, the same S as in reference_known_ident.g, so the numbering of
##  the systems agrees with logs/reference_known_ident.log) and their
##  identification with the fusion systems of the five almost simple groups
##  with socle PSp4(9), built as permutation groups on the 820 points of the
##  projective space: PSp4(9), PGSp4(9) = PSp4(9).<delta>, PSp4(9).<phi>
##  (phi the field automorphism), PSp4(9).<delta phi> and PGammaSp4(9).
##  Also records the inclusions between the proto-essential subgroups
##  (N_S(E3) = E1).
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_PSp49Ext := function()
    local out, Say, K, S, r, L, i, t, G, J, pts, act, PG, frob, D, lambda, sim, A, groups, R, F, hit, names, prot, E1, E3, N;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_psp49_ext.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    K := FS_KnownGroups38();
    S := K[2].group;
    # the proto-essential subgroups and the inclusion N_S(E3) = E1
    prot := ProtoEssentialSubgroups( S ).sreps;   # S-class representatives
    E1 := Filtered( prot, E -> Size( E ) = 729 and not IsAbelian( E ) );
    E3 := Filtered( prot, E -> Size( E ) = 81 );
    Say( "proto-essential subgroups: ", List( prot, E -> [ Size( E ), IsElementaryAbelian( E ), Index( Normalizer( S, E ), E ) ] ), "\n" );
    for i in [ 1 .. Length( E3 ) ] do
        N := Normalizer( S, E3[i] );
        Say( "  N_S(E3) for E3 #", i, ": order ", Size( N ), ", = E1 (up to S-conjugacy): ",
             ForAny( E1, E -> IsConjugate( S, N, E ) ), ", E3 <= E2 (elementary abelian 3^6): ",
             ForAny( Filtered( prot, E -> Size( E ) = 729 and IsElementaryAbelian( E ) ), E -> IsSubset( E, E3[i] ) ), "\n" );
    od;
    # the systems on S
    t := Runtime();
    r := FS38_Stage2( S, K[2].name, FS_Repo( "order38/logs/stage2_psp49_ext.log" ), rec() );
    L := r.systems;
    Say( Length( L ), " fusion systems on S (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
    for i in [ 1 .. Length( L ) ] do Say( "  F", i, ": ", FS38_DescLine( r.descriptions[i] ), "\n" ); od;
    names := List( L, F -> [] );
    # Aut(PSp4(9)) on the 820 points
    G := SP( 4, 9 );
    J := InvariantBilinearForm( G ).matrix;
    pts := Set( Orbit( G, NormedRowVector( IdentityMat( 4, GF(9) )[1] ), OnLines ) );
    act := ActionHomomorphism( G, pts, OnLines );
    PG := Image( act );
    frob := PermList( List( pts, v -> Position( pts, NormedRowVector( List( v, x -> x^3 ) ) ) ) );
    lambda := Z(9);   # a non-square of GF(9)
    D := fail;
    for D in [ DiagonalMat( [ One(GF(9)), One(GF(9)), lambda, lambda ] ), DiagonalMat( [ One(GF(9)), lambda, One(GF(9)), lambda ] ),
               DiagonalMat( [ One(GF(9)), lambda, lambda, One(GF(9)) ] ), DiagonalMat( [ lambda, One(GF(9)), One(GF(9)), lambda ] ),
               DiagonalMat( [ lambda, One(GF(9)), lambda, One(GF(9)) ] ), DiagonalMat( [ lambda, lambda, One(GF(9)), One(GF(9)) ] ) ] do
        if D * J * TransposedMat( D ) = lambda * J then break; fi;
        D := fail;
    od;
    if D = fail then Say( "no diagonal similitude found\n" ); CloseStream( out ); return fail; fi;
    sim := Permutation( D, pts, OnLines );
    Say( "similitude normalises PSp4(9): ", ForAll( GeneratorsOfGroup( PG ), g -> g^sim in PG ),
         "; Frobenius normalises: ", ForAll( GeneratorsOfGroup( PG ), g -> g^frob in PG ), "\n" );
    A := ClosureGroup( PG, [ frob, sim ] );
    Say( "|PSp4(9)| = ", Size( PG ), ", |PGammaSp4(9)| = ", Size( A ), " (ratio ", Size( A ) / Size( PG ), ")\n" );
    groups := [ [ "PSp4(9)", PG ], [ "PGSp4(9) = PSp4(9).<delta>", ClosureGroup( PG, sim ) ],
                [ "PSp4(9).<phi>", ClosureGroup( PG, frob ) ], [ "PSp4(9).<delta phi>", ClosureGroup( PG, sim * frob ) ],
                [ "PGammaSp4(9) = Aut(PSp4(9))", A ] ];
    for R in groups do
        t := Runtime();
        F := GroupFusionSystem( R[2], 3 );
        hit := Filtered( [ 1 .. Length( L ) ], i -> IsIsomorphicFusionSystems( L[i], F ) );
        Say( "  F_S(", R[1], ") = ", List( hit, i -> Concatenation( "F", String( i ) ) ), " (", Runtime() - t, " ms); ",
             FS38_DescLine( FS38_Describe( F ) ), "\n" );
        for i in hit do Add( names[i], R[1] ); od;
    od;
    Say( "Summary:\n" );
    for i in [ 1 .. Length( L ) ] do
        Say( "F", i, " [", JoinStringsWithSeparator( names[i], "; " ), "]: ", FS38_DescLine( r.descriptions[i] ), "\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
