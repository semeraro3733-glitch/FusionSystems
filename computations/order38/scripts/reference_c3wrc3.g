#############################################################################
##
##  reference_c3wrc3.g
##
##  The saturated fusion systems W1, ..., W6 on C3 wr C3 = SmallGroup(81,7)
##  with O_3 = 1 = O^3 (the factors of the product systems on
##  Syl_3(Alt(18)) = (C3 wr C3)^2) and their identification with the groups
##  having this Sylow 3-subgroup: Alt(9), Alt(10), Alt(11), the symmetric
##  groups, PSU4(2) = PSp4(3) and its extension, PSp6(2), POmega8-(2),
##  PSL4(4), PSU4(5)? (3 || 5+1: yes), PSp6(4), ...
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_C3wrC3 := function()
    local out, Say, W, M, j, refs, R, F, hit, t, G, names, i;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_c3wrc3.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    W := SmallGroup( 81, 7 );
    t := Runtime();
    M := AllFusionSystems( W );
    Say( Length( M ), " fusion systems on C3 wr C3 = SmallGroup(81,7) (", Runtime() - t, " ms)\n" );
    for j in [ 1 .. Length( M ) ] do Say( "  W", j, ": ", FS38_DescLine( FS38_Describe( M[j] ) ), "\n" ); od;
    names := List( M, F -> [] );
    refs := [ [ "Alt(9)", AlternatingGroup( 9 ) ], [ "Sym(9)", SymmetricGroup( 9 ) ], [ "Alt(10)", AlternatingGroup( 10 ) ],
              [ "Sym(10)", SymmetricGroup( 10 ) ], [ "Alt(11)", AlternatingGroup( 11 ) ], [ "Sym(11)", SymmetricGroup( 11 ) ],
              [ "PSU4(2)", PSU( 4, 2 ) ], [ "PSU4(2).2 = PGU4(2)", PGU( 4, 2 ) ], [ "PSp6(2)", PSp( 6, 2 ) ],
              [ "POmega8-(2)", DerivedSubgroup( GO( -1, 8, 2 ) ) ], [ "PGO8-(2)", GO( -1, 8, 2 ) ],
              [ "PSL4(4)", PSL( 4, 4 ) ], [ "PGL4(4)", PGL( 4, 4 ) ],
              [ "PSU4(5)", PSU( 4, 5 ) ], [ "PSp6(4)", PSp( 6, 4 ) ], [ "PSp6(5)", PSp( 6, 5 ) ], [ "PSL4(7)", PSL( 4, 7 ) ],
              [ "PSL6(2)", PSL( 6, 2 ) ], [ "PSL7(2)", PSL( 7, 2 ) ], [ "PSU6(4)", PSU( 6, 4 ) ] ];
    for R in refs do
        t := Runtime();
        G := R[2];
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
