#############################################################################
##
##  reference_a18_classical.g
##
##  The classical groups in cross characteristic whose Sylow 3-subgroup is
##  (C3 wr C3) x (C3 wr C3) = Syl_3(Alt(18)): PSU7(2) (3 || q+1), PSL7(4)
##  (3 || q-1), PSp12(2), POmega12+(2), POmega14+(2), PSL12(2) (3 || q+1),
##  ..., built as permutation groups on points of the natural module.  For
##  each one, the fusion system at p = 3 is computed and described (so that
##  it can be matched with the 47 systems of logs/reference_known_ident.log
##  by its description), and then the 47 systems are re-enumerated on the
##  reference group and compared by IsIsomorphicFusionSystems.
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_PermOnLines := function( G, v )
    local pts;
    pts := Set( Orbit( G, NormedRowVector( v ), OnLines ) );
    return Image( ActionHomomorphism( G, pts, OnLines ) );
end;

FS38_IsotropicVector := function( G, d, q, sesqui )
    # a non-zero isotropic/singular vector for the invariant form of G
    local M, v, f, Qf;
    if sesqui then
        M := InvariantSesquilinearForm( G ).matrix;
        f := v -> v * M * List( v, x -> x^RootInt( q ) );
    elif IsBound( InvariantQuadraticForm( G ).matrix ) then
        Qf := InvariantQuadraticForm( G ).matrix;
        f := v -> v * Qf * v;
    else
        M := InvariantBilinearForm( G ).matrix;
        f := v -> v * M * v;
    fi;
    for v in GF( q )^d do
        if not IsZero( v ) and IsZero( f( v ) ) then return v; fi;
    od;
    return fail;
end;

FS38_A18Classical := function( arg )
    local out, Say, K, S0, groups, R, G, PG, F, t, Fs, i, r, L, hit, names, d, which;
    which := fail;
    if Length( arg ) > 0 then which := arg[1]; fi;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_a18_classical.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    K := FS_KnownGroups38();
    S0 := K[1].group;
    groups := [
        [ "PSU7(2)", function() local G; G := SU( 7, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 7, 4, true ) ); end ],
        [ "PSp12(2)", function() local G; G := Sp( 12, 2 ); return FS38_PermOnLines( G, IdentityMat( 12, GF(2) )[1] ); end ],
        [ "POmega12+(2)", function() local G; G := Omega( 1, 12, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 12, 2, false ) ); end ],
        [ "PSL7(4)", function() local G; G := SL( 7, 4 ); return FS38_PermOnLines( G, IdentityMat( 7, GF(4) )[1] ); end ],
        [ "POmega14+(2)", function() local G; G := Omega( 1, 14, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 14, 2, false ) ); end ],
        [ "PSL12(2)", function() local G; G := SL( 12, 2 ); return FS38_PermOnLines( G, IdentityMat( 12, GF(2) )[1] ); end ],
    ];
    if which <> fail then groups := Filtered( groups, R -> R[1] in which ); fi;
    Fs := [];
    for R in groups do
        t := Runtime();
        PG := R[2]();
        Say( R[1], ": permutation group of degree ", NrMovedPoints( PG ), ", order ", Size( PG ), ", |G|_3 = 3^", Length( Filtered( Factors( Size( PG ) ), x -> x = 3 ) ),
             " (", Runtime() - t, " ms)\n" );
        if Size( PG ) mod 6561 <> 0 or Size( PG ) mod 19683 = 0 then Say( "  Sylow 3-subgroup not of order 3^8, skipped\n" ); continue; fi;
        t := Runtime();
        F := GroupFusionSystem( PG, 3 );
        d := FS38_Describe( F );
        Say( "  Sylow 3-subgroup = Syl_3(A18): ", IsomorphismGroups( F!.S, S0 ) <> fail, "; O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ),
             " (", Runtime() - t, " ms)\n" );
        Say( "  F_S(", R[1], "): ", FS38_DescLine( d ), "\n" );
        Add( Fs, [ R[1], F ] );
    od;
    # the 47 systems and the identification
    t := Runtime();
    r := FS38_Stage2( S0, K[1].name, FS_Repo( "order38/logs/stage2_a18_classical.log" ), rec() );
    L := r.systems;
    Say( Length( L ), " fusion systems on Syl_3(A18) (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
    names := List( L, F -> [] );
    for R in Fs do
        t := Runtime();
        hit := Filtered( [ 1 .. Length( L ) ], i -> IsIsomorphicFusionSystems( L[i], R[2] ) );
        Say( "  F_S(", R[1], ") = ", List( hit, i -> Concatenation( "F", String( i ) ) ), " (", Runtime() - t, " ms)\n" );
        for i in hit do Add( names[i], R[1] ); od;
    od;
    Say( "Summary:\n" );
    for i in [ 1 .. Length( L ) ] do
        Say( "F", i, " [", JoinStringsWithSeparator( names[i], "; " ), "]: ", FS38_DescLine( r.descriptions[i] ), "\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
