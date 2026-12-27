#############################################################################
##
##  reference_c3wrc3_more.g
##
##  The fusion systems of the remaining families of simple groups with Sylow
##  3-subgroup C3 wr C3 (one representative for each 3-adic class of q, cf.
##  Broto-Moller-Oliver): Omega7(5) (3 || q+1), Omega7(7) (3 || q-1),
##  POmega8-(4) (3 || q-1), with their extensions SO7(q), GO8-(4), compared
##  with the systems W1, ..., W6 of reference_c3wrc3.g.  The groups are
##  built as permutation groups on their singular points.
##  Output: logs/reference_c3wrc3_more.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_SingularPointAction := function( G )
    local Q, F, n, v, i, lines, pt, V;
    Q := InvariantQuadraticForm( G ).matrix;
    F := FieldOfMatrixGroup( G ); n := Length( Q );
    v := fail;
    for i in [ 1 .. n ] do
        pt := IdentityMat( n, F )[i];
        if IsZero( pt * Q * pt ) then v := pt; break; fi;
    od;
    if v = fail then
        V := FullRowSpace( F, n );
        repeat pt := Random( V ); until not IsZero( pt ) and IsZero( pt * Q * pt );
        v := pt;
    fi;
    lines := Orbit( G, NormedRowVector( v ), OnLines );
    return Action( G, lines, OnLines );
end;

FS38_C3wrC3More := function()
    local out, Say, W, M, j, refs, R, F, hit, t, G, names, Gm;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_c3wrc3_more.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    W := SmallGroup( 81, 7 );
    t := Runtime();
    M := AllFusionSystems( W );
    Say( Length( M ), " fusion systems on C3 wr C3 = SmallGroup(81,7) (", Runtime() - t, " ms)\n" );
    for j in [ 1 .. Length( M ) ] do Say( "  W", j, ": ", FS38_DescLine( FS38_Describe( M[j] ) ), "\n" ); od;
    refs := [ [ "Omega7(5)", Omega( 7, 5 ) ], [ "SO7(5)", SO( 7, 5 ) ],
              [ "Omega7(7)", Omega( 7, 7 ) ], [ "SO7(7)", SO( 7, 7 ) ],
              [ "Omega8-(4)", Omega( -1, 8, 4 ) ], [ "GO8-(4)", GO( -1, 8, 4 ) ] ];
    names := List( M, F -> [] );
    for R in refs do
        t := Runtime();
        Gm := R[2];
        G := FS38_SingularPointAction( Gm );
        Say( "  ", R[1], ": permutation group of degree ", NrMovedPoints( G ), ", order ", Size( G ), " (", Runtime() - t, " ms)\n" );
        if Size( G ) mod 81 <> 0 or Size( G ) mod 243 = 0 then Say( "  ", R[1], ": |G|_3 <> 81, skipped\n" ); continue; fi;
        F := GroupFusionSystem( G, 3 );
        if IdGroup( F!.S ) <> [ 81, 7 ] then Say( "  ", R[1], ": Sylow 3-subgroup is SmallGroup", IdGroup( F!.S ), ", skipped\n" ); continue; fi;
        if not IsOpFTrivial( F ) or not IsPPerfectFusionSystem( F ) then
            Say( "  F_S(", R[1], "): O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), " (not in the list)\n" );
            continue;
        fi;
        hit := Filtered( [ 1 .. Length( M ) ], j -> IsIsomorphicFusionSystems( M[j], F ) );
        Say( "  F_S(", R[1], ") = ", List( hit, j -> Concatenation( "W", String( j ) ) ), " (", Runtime() - t, " ms); ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
        for j in hit do Add( names[j], R[1] ); od;
    od;
    Say( "Summary:\n" );
    for j in [ 1 .. Length( M ) ] do Say( "W", j, " [", JoinStringsWithSeparator( names[j], "; " ), "]: ", FS38_DescLine( FS38_Describe( M[j] ) ), "\n" ); od;
    Say( "DONE\n" );
    CloseStream( out );
end;
