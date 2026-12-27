#############################################################################
##
##  reference_a18_all.g
##
##  One consolidated run for S = Syl_3(Alt(18)) = S1 x S2, S1 = S2 = C3 wr C3:
##  the enumeration (descriptions with the full automizers, duplicates
##  removed with the genuine essential subgroups), then in the same process
##  the identification of the systems with
##    - the products W_i x W_j of the six systems on C3 wr C3,
##    - the wreath-type overgroups of A9 x A9 in S9 wr C2,
##    - Alt(18), Sym(18), Alt(20),
##    - the classical groups PSU7(2), PSp12(2), POmega12+(2), PSL7(4),
##      POmega14+(2), PSL12(2),
##  each result being logged as soon as it is obtained
##  (logs/reference_a18_all.log).  Systems with identical descriptions
##  cannot be matched across runs by their index, hence this single run.
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_a18_classical.g" ) );

FS38_A18All := function()
    local out, Say, P, iso, S, P1, P2, S1, S2, t, r, L, names, i, j, k, F, M, W, alpha, beta, trans, F1, F2, prod, name, hit,
          decomp, swap, prodtype, A9, S9, alt18, sym18, Wr, e1, e2, sw, a, b, A9A9, refs, R, PG, G, d;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_a18_all.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    sym18 := SymmetricGroup( 18 ); alt18 := AlternatingGroup( 18 );
    P := SylowSubgroup( sym18, 3 ); iso := IsomorphismPcGroup( P ); S := Image( iso );
    P1 := Intersection( P, SymmetricGroup( [ 1 .. 9 ] ) ); P2 := Intersection( P, SymmetricGroup( [ 10 .. 18 ] ) );
    S1 := Image( iso, P1 ); S2 := Image( iso, P2 );
    t := Runtime();
    r := FS38_Stage2( S, "Syl_3(A18) = S1 x S2", FS_Repo( "order38/logs/stage2_a18_all.log" ), rec() );
    L := r.systems;
    Say( "Syl_3(A18): ", Length( L ), " fusion systems (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
    names := List( L, F -> [] );
    for i in [ 1 .. Length( L ) ] do
        F := L[i];
        decomp := ForAll( F!.ess, E -> IsSubset( E, S1 ) or IsSubset( E, S2 ) );
        swap := ForAny( F!.autSgens, a -> ImagesSet( a, S1 ) = S2 );
        prodtype := decomp and ForAll( F!.autSgens, a -> ImagesSet( a, S1 ) in [ S1, S2 ] );
        if prodtype and not swap then Add( names[i], "product type" );
        elif prodtype then Add( names[i], "wreath type (S1, S2 interchanged)" );
        else Add( names[i], "not of product type" ); fi;
        Say( "  F", i, ": ", FS38_DescLine( r.descriptions[i] ), "  [", names[i][1], "]\n" );
    od;
    # the six systems on C3 wr C3 and their products
    W := SmallGroup( 81, 7 );
    M := AllFusionSystems( W );
    Say( Length( M ), " fusion systems on C3 wr C3\n" );
    for j in [ 1 .. Length( M ) ] do Say( "  W", j, ": ", FS38_DescLine( FS38_Describe( M[j] ) ), "\n" ); od;
    alpha := IsomorphismGroups( W, S1 ); beta := IsomorphismGroups( W, S2 );
    trans := function( F0, phi, other )
        local gens1, gens2, ext;
        gens1 := GeneratorsOfGroup( Image( phi ) ); gens2 := GeneratorsOfGroup( other );
        ext := function( a )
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
    # reference groups: wreath-type overgroups of A9 x A9, alternating/symmetric groups, classical groups
    A9 := AlternatingGroup( 9 ); S9 := SymmetricGroup( 9 );
    Wr := WreathProduct( S9, SymmetricGroup( 2 ) );
    e1 := Embedding( Wr, 1 ); e2 := Embedding( Wr, 2 );
    sw := GeneratorsOfGroup( Image( Embedding( Wr, 3 ) ) )[1];
    a := Image( e1, (1,2) ); b := Image( e2, (1,2) );
    A9A9 := Group( Concatenation( List( GeneratorsOfGroup( A9 ), x -> Image( e1, x ) ), List( GeneratorsOfGroup( A9 ), x -> Image( e2, x ) ) ) );
    refs := [ [ "A9 wr C2", x -> ClosureGroup( A9A9, sw ) ],
              [ "S9 wr C2", x -> Wr ],
              [ "(S9 wr C2) meet Alt(18) = (A9 x A9).C4", x -> ClosureGroup( A9A9, [ a * b, sw * a ] ) ],
              [ "(A9 x A9).2^2 = <A9 x A9, (odd,odd), swap>", x -> ClosureGroup( A9A9, [ a * b, sw ] ) ],
              [ "(A9 x A9).4 = <A9 x A9, swap.(odd,1)>", x -> ClosureGroup( A9A9, sw * a ) ],
              [ "(A9 x A9).2 diagonal = <A9 x A9, (odd,odd)>", x -> ClosureGroup( A9A9, a * b ) ],
              [ "Alt(18)", x -> alt18 ], [ "Sym(18)", x -> sym18 ], [ "Alt(20)", x -> AlternatingGroup( 20 ) ],
              [ "PSU7(2)", function( x ) local G; G := SU( 7, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 7, 4, true ) ); end ],
              [ "PSp12(2)", function( x ) return FS38_PermOnLines( Sp( 12, 2 ), IdentityMat( 12, GF(2) )[1] ); end ],
              [ "POmega12+(2)", function( x ) local G; G := Omega( 1, 12, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 12, 2, false ) ); end ],
              [ "PSL7(4)", function( x ) return FS38_PermOnLines( SL( 7, 4 ), IdentityMat( 7, GF(4) )[1] ); end ],
              [ "POmega14+(2)", function( x ) local G; G := Omega( 1, 14, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 14, 2, false ) ); end ],
              [ "PSL12(2)", function( x ) return FS38_PermOnLines( SL( 12, 2 ), IdentityMat( 12, GF(2) )[1] ); end ] ];
    for R in refs do
        t := Runtime();
        PG := R[2]( 0 );
        if Size( PG ) mod 6561 <> 0 or Size( PG ) mod 19683 = 0 then Say( "  ", R[1], ": |G|_3 <> 3^8, skipped\n" ); continue; fi;
        F := GroupFusionSystem( PG, 3 );
        if not IsOpFTrivial( F ) or not IsPPerfectFusionSystem( F ) then
            Say( "  F_S(", R[1], "): O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), " (not in the list)\n" );
            continue;
        fi;
        hit := Filtered( [ 1 .. Length( L ) ], i -> IsIsomorphicFusionSystems( L[i], F ) );
        Say( "  F_S(", R[1], ") = ", List( hit, i -> Concatenation( "F", String( i ) ) ), " (", Runtime() - t, " ms); ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
        for i in hit do Add( names[i], R[1] ); od;
    od;
    Say( "Summary:\n" );
    for i in [ 1 .. Length( L ) ] do
        Say( "F", i, " [", JoinStringsWithSeparator( names[i], "; " ), "]: ", FS38_DescLine( r.descriptions[i] ), "\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
