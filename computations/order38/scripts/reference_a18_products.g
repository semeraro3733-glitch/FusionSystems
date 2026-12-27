#############################################################################
##
##  reference_a18_products.g
##
##  The saturated fusion systems on S = Syl_3(Alt(18)) = S1 x S2 with
##  S1 = S2 = C3 wr C3: enumeration (as in Stage 2) on a copy of S with an
##  explicit decomposition, then identification with
##    - the products F1 x F2 of the saturated fusion systems F1, F2 on
##      C3 wr C3 with O_3 = 1 = O^3 (built explicitly on S1 x S2),
##    - the fusion systems of the groups Alt(18), Sym(18), Alt(20),
##      A9 wr C2, S9 wr C2, (S9 wr C2) meet Alt(18), A9 x A9, S9 x S9,
##      A9 x S9, (A9 x A9).2 (the three subgroups of index 2 in S9 x S9
##      containing A9 x A9 other than A9 x S9, S9 x A9),
##  and a structural test (which systems have every essential subgroup
##  containing S1 or S2, and whether Aut_F(S) interchanges S1 and S2).
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_A18Products := function()
    local out, Say, P, iso, S, P1, P2, S1, S2, t, r, L, d, i, M, SW, W, trans, j, k, Fs, F1, F2, alpha, beta, ess, auts, autS, E, a,
          F, prod, names, name, refs, R, G, hit, es, swap, prodtype, decomp, G1, G2, sym18, alt18, A9, S9, H, inv;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_a18_products.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    sym18 := SymmetricGroup( 18 ); alt18 := AlternatingGroup( 18 );
    P := SylowSubgroup( sym18, 3 );
    iso := IsomorphismPcGroup( P );
    S := Image( iso );
    P1 := Intersection( P, SymmetricGroup( [ 1 .. 9 ] ) ); P2 := Intersection( P, SymmetricGroup( [ 10 .. 18 ] ) );
    S1 := Image( iso, P1 ); S2 := Image( iso, P2 );
    Say( "S = S1 x S2: ", Size( S ), " = ", Size( S1 ), " x ", Size( S2 ), ", S1 = SmallGroup", IdGroup( S1 ), "\n" );
    # the systems on S
    t := Runtime();
    r := FS38_Stage2( S, "Syl_3(Sym(18)) = S1 x S2", FS_Repo( "order38/logs/stage2_a18_products.log" ), rec() );
    L := r.systems;
    Say( Length( L ), " fusion systems on S (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
    names := List( L, F -> [] );
    # structural test
    for i in [ 1 .. Length( L ) ] do
        F := L[i];
        decomp := ForAll( F!.ess, E -> IsSubset( E, S1 ) or IsSubset( E, S2 ) );
        swap := ForAny( F!.autSgens, a -> ImagesSet( a, S1 ) = S2 );
        prodtype := decomp and ForAll( F!.autSgens, a -> ImagesSet( a, S1 ) in [ S1, S2 ] );
        if prodtype and not swap then Add( names[i], "product type" );
        elif prodtype then Add( names[i], "wreath type (S1, S2 interchanged)" );
        else Add( names[i], "not of product type" ); fi;
    od;
    # the systems on C3 wr C3 and the products
    t := Runtime();
    W := SmallGroup( 81, 7 );
    M := AllFusionSystems( W );
    Say( Length( M ), " fusion systems on C3 wr C3 = SmallGroup(81,7) (", Runtime() - t, " ms):\n" );
    for j in [ 1 .. Length( M ) ] do Say( "  W", j, ": ", FS38_DescLine( FS38_Describe( M[j] ) ), "\n" ); od;
    A9 := AlternatingGroup( 9 ); S9 := SymmetricGroup( 9 );
    for G in [ [ "Alt(9)", A9 ], [ "Sym(9)", S9 ] ] do
        F := GroupFusionSystem( G[2], 3 );
        hit := Filtered( [ 1 .. Length( M ) ], j -> IsIsomorphicFusionSystems( M[j], F ) );
        Say( "  F_S(", G[1], ") = ", List( hit, j -> Concatenation( "W", String( j ) ) ), "\n" );
    od;
    # transport the systems on W to S1 and to S2 and form the products
    alpha := IsomorphismGroups( W, S1 ); beta := IsomorphismGroups( W, S2 );
    trans := function( F0, phi, other )
        # the automorphisms of S induced by F0 (on Image(phi)), acting trivially on the other factor
        local ext, gens1, gens2, img;
        gens1 := GeneratorsOfGroup( Image( phi ) ); gens2 := GeneratorsOfGroup( other );
        ext := function( a )   # a an automorphism of W
            return GroupHomomorphismByImagesNC( S, S, Concatenation( gens1, gens2 ),
                Concatenation( List( gens1, x -> ImagesRepresentative( phi, ImagesRepresentative( a, PreImagesRepresentative( phi, x ) ) ) ), gens2 ) );
        end;
        return rec( autS := List( F0!.autSgens, ext ),
                    ess := List( F0!.ess, E -> ClosureGroup( ImagesSet( phi, E ), other ) ),
                    auts := List( [ 1 .. Length( F0!.ess ) ], k -> List( F0!.essauts[k], function( a )
                        local E, Eg, g1, g2;
                        E := F0!.ess[k]; Eg := ClosureGroup( ImagesSet( phi, E ), other );
                        g1 := List( GeneratorsOfGroup( E ), x -> ImagesRepresentative( phi, x ) ); g2 := GeneratorsOfGroup( other );
                        return GroupHomomorphismByImagesNC( Eg, Eg, Concatenation( g1, g2 ),
                            Concatenation( List( GeneratorsOfGroup( E ), x -> ImagesRepresentative( phi, ImagesRepresentative( a, x ) ) ), g2 ) );
                    end ) ) );
    end;
    for j in [ 1 .. Length( M ) ] do
        for k in [ j .. Length( M ) ] do
            F1 := trans( M[j], alpha, S2 ); F2 := trans( M[k], beta, S1 );
            prod := FusionSystem( S, Concatenation( F1.autS, F2.autS ), Concatenation( F1.ess, F2.ess ), Concatenation( F1.auts, F2.auts ) );
            hit := Filtered( [ 1 .. Length( L ) ], i -> FS_IsomorphismFusionSystemsSameS( L[i], prod ) <> fail );
            name := Concatenation( "W", String( j ), " x W", String( k ) );
            Say( "  ", name, " = ", List( hit, i -> Concatenation( "F", String( i ) ) ), "; saturated: ", IsSaturated( prod ), "\n" );
            for i in hit do Add( names[i], name ); od;
        od;
    od;
    # reference groups
    H := Normalizer( sym18, SymmetricGroup( [ 1 .. 9 ] ) );   # S9 wr C2
    refs := [ [ "Alt(18)", alt18 ], [ "Sym(18)", sym18 ], [ "Alt(20)", AlternatingGroup( 20 ) ],
              [ "S9 wr C2", H ], [ "(S9 wr C2) meet Alt(18)", Intersection( H, alt18 ) ],
              [ "A9 wr C2", ClosureGroup( DirectProduct( A9, A9 ), First( GeneratorsOfGroup( H ), g -> not g in SymmetricGroup( [ 1 .. 9 ] ) and not g in DirectProduct( S9, S9 ) ) ) ],
              [ "A9 x A9", DirectProduct( A9, A9 ) ], [ "S9 x S9", DirectProduct( S9, S9 ) ], [ "A9 x S9", DirectProduct( A9, S9 ) ] ];
    # the subgroups of index 2 of S9 x S9 containing A9 x A9: A9 x S9, S9 x A9 and (A9 x A9).2 (the diagonal one)
    G1 := DirectProduct( S9, S9 ); G2 := DirectProduct( A9, A9 );
    for inv in IntermediateSubgroups( G1, G2 ).subgroups do
        if Index( G1, inv ) = 2 and not IsSubset( inv, Image( Embedding( G1, 1 ) ) ) and not IsSubset( inv, Image( Embedding( G1, 2 ) ) ) then
            Add( refs, [ "(A9 x A9).2 (diagonal)", inv ] );
        fi;
    od;
    for R in refs do
        t := Runtime();
        if Size( R[2] ) mod 6561 <> 0 or Size( R[2] ) mod 19683 = 0 then Say( "  ", R[1], ": Sylow 3-subgroup of order <> 3^8, skipped\n" ); continue; fi;
        F := GroupFusionSystem( R[2], 3 );
        if not IsOpFTrivial( F ) or not IsPPerfectFusionSystem( F ) then
            Say( "  F_S(", R[1], "): O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), " (not in the list)\n" );
            continue;
        fi;
        hit := Filtered( [ 1 .. Length( L ) ], i -> IsIsomorphicFusionSystems( L[i], F ) );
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
