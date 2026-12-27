#############################################################################
##
##  reference_a18_wreath.g
##
##  Identification of the systems on S = Syl_3(Alt(18)) with the fusion
##  systems of the wreath-type groups A9 wr C2, S9 wr C2, (S9 wr C2) meet
##  Alt(18), (A9 x A9).2 (the diagonal index-2 subgroup of S9 x S9) and of
##  Alt(18), Sym(18) (control).  The products of the six systems on
##  C3 wr C3 were identified in reference_a18_products.g (F_S(G1 x G2) =
##  F(G1) x F(G2) covers A9 x A9, A9 x S9, S9 x S9).  Each result is logged
##  as soon as it is obtained.
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_A18Wreath := function()
    local out, Say, K, S0, r, L, t, sym18, alt18, A9, S9, W, e1, e2, sw, a, b, A9A9, refs, R, F, hit, i, names;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_a18_wreath.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    K := FS_KnownGroups38(); S0 := K[1].group;
    t := Runtime();
    r := FS38_Stage2( S0, K[1].name, FS_Repo( "order38/logs/stage2_a18_wreath.log" ), rec() );
    L := r.systems;
    Say( Length( L ), " fusion systems on Syl_3(A18) (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
    for i in [ 1 .. Length( L ) ] do Say( "  F", i, ": ", FS38_DescLine( r.descriptions[i] ), "\n" ); od;
    names := List( L, F -> [] );
    sym18 := SymmetricGroup( 18 ); alt18 := AlternatingGroup( 18 );
    A9 := AlternatingGroup( 9 ); S9 := SymmetricGroup( 9 );
    # W = S9 wr C2 on 18 points; a = (odd, 1), b = (1, odd), sw = the swap;
    # W/(A9 x A9) = D8 = < a, b, sw >.  The overgroups of A9 x A9 in W with
    # Aut_F(S) interchanging the two factors are those containing an
    # element of the coset sw.(A9 x A9).<a,b>.
    W := WreathProduct( S9, SymmetricGroup( 2 ) );
    e1 := Embedding( W, 1 ); e2 := Embedding( W, 2 );
    sw := GeneratorsOfGroup( Image( Embedding( W, 3 ) ) )[1];
    a := Image( e1, (1,2) ); b := Image( e2, (1,2) );
    A9A9 := Group( Concatenation( List( GeneratorsOfGroup( A9 ), x -> Image( e1, x ) ), List( GeneratorsOfGroup( A9 ), x -> Image( e2, x ) ) ) );
    refs := [ [ "S9 wr C2", W ],
              [ "(S9 wr C2) meet Alt(18) = (A9 x A9).C4", ClosureGroup( A9A9, [ a * b, sw * a ] ) ],
              [ "(A9 x A9).2^2 = <A9 x A9, (odd,odd), swap>", ClosureGroup( A9A9, [ a * b, sw ] ) ],
              [ "A9 wr C2", ClosureGroup( A9A9, sw ) ],
              [ "(A9 x A9).4 = <A9 x A9, swap.(odd,1)>", ClosureGroup( A9A9, sw * a ) ],
              [ "(A9 x A9).2 diagonal = <A9 x A9, (odd,odd)>", ClosureGroup( A9A9, a * b ) ],
              [ "Alt(18)", alt18 ], [ "Sym(18)", sym18 ] ];
    Say( "orders of the reference groups: ", List( refs, R -> Size( R[2] ) ), "; W meet Alt(18) has order ", Size( Intersection( W, alt18 ) ), "\n" );
    for R in refs do
        t := Runtime();
        if Size( R[2] ) mod 6561 <> 0 or Size( R[2] ) mod 19683 = 0 then Say( "  ", R[1], ": |G|_3 <> 3^8, skipped\n" ); continue; fi;
        F := GroupFusionSystem( R[2], 3 );
        if not IsOpFTrivial( F ) or not IsPPerfectFusionSystem( F ) then
            Say( "  F_S(", R[1], "): O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), " (not in the list)\n" );
            continue;
        fi;
        hit := Filtered( [ 1 .. Length( L ) ], i -> IsIsomorphicFusionSystems( L[i], F ) );
        Say( "  F_S(", R[1], ") = ", List( hit, i -> Concatenation( "F", String( i ) ) ), " (", Runtime() - t, " ms); ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
        for i in hit do Add( names[i], R[1] ); od;
    od;
    Say( "Summary:\n" );
    for i in [ 1 .. Length( L ) ] do Say( "F", i, " [", JoinStringsWithSeparator( names[i], "; " ), "]: ", FS38_DescLine( r.descriptions[i] ), "\n" ); od;
    Say( "DONE\n" );
    CloseStream( out );
end;
