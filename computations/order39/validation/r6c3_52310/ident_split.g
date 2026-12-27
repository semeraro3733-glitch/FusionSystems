#############################################################################
##
##  ident_split.g   (30 November 2026)
##
##  FSP_IdentifySplit( label, code, id1 ): as FSP_Identify of ../r4c4_products/ident_products.g, for a group S with more
##  than two direct factors: S1 is the direct factor with IdGroup id1 and S2 the product of the other direct factors.
##  The stored systems of S are matched against the products F1 x F2 of the systems on S1 and S2 (AllFusionSystems, with
##  O_3 = 1 and O^3 = F) and the diagonal systems (F1 x F2)_diag for |Gamma_3'(F_i)| = 2.
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/r4c4_products/ident_products.g" ) );
FSP_IdentifySplit := function( label, code, id1 )
    local r2, S, stored, keys, df, S1, S2, g1, g2, iso1, iso2, Q1, Q2, sys1, sys2, Lift1, Lift2, Prod, Match, res, i, j,
          P, ks, d1, d2, x0, y0, autS, ess, auts, e, D, matched, built, ndiag, nprod, perm1, perm2;
    S := PcGroupCode( code, 3^9 );
    Read( Concatenation( FS_Repo( "order39/data/systems/" ), label, ".g" ) );
    stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S, r.data ) );
    Print( label, ": ", Length( stored ), " stored systems\n" );
    # the keys of the stored systems from their stored descriptions (FS38_DescLine( FS38_Describe( F ) ) of Stage 2)
    keys := List( FS39_SYSTEMS, r -> FSP_LineKey( r.desc ) );
    df := ShallowCopy( DirectFactorsOfGroup( S ) );
    SortBy( df, Size );
    Print( "  direct factors: ", List( df, IdGroup ), "\n" );
    # S1: the direct factor with IdGroup id1; S2: the product of the other direct factors (a direct complement)
    S1 := First( df, F -> IdGroup( F ) = id1 );
    S2 := Group( Concatenation( List( Filtered( df, F -> not IsIdenticalObj( F, S1 ) ), F -> GeneratorsOfGroup( F ) ) ) );
    S2 := Subgroup( S, GeneratorsOfGroup( S2 ) );
    if Size( S1 ) * Size( S2 ) <> Size( S ) or Size( Intersection( S1, S2 ) ) <> 1 then Error( "not a direct decomposition" ); fi;
    Print( "  S = S1 x S2 with S1 = ", IdGroup( S1 ), " and S2 = ", IdGroup( S2 ), " (", StructureDescription( S2 ), ")\n" );
    g1 := AsList( Pcgs( S1 ) ); g2 := AsList( Pcgs( S2 ) );
    iso1 := IsomorphismPcGroup( S1 ); Q1 := Image( iso1 );
    iso2 := IsomorphismPcGroup( S2 ); Q2 := Image( iso2 );
    sys1 := AllFusionSystems( Q1 );
    # (for S2 = SmallGroup(729,479) = Syl_3(Alt(15)) the bare AllFusionSystems has missed the two systems of Alt(15) and
    # Sym(15), order38/report.tex; the Stage 2 machinery of order38 with the GL(5,3) closure table finds all four)
    if IsBound( FSP_STAGE2_FOR_S2 ) and FSP_STAGE2_FOR_S2 = true then
        r2 := FS38_Stage2( Q2, "the factor S2", FSP_STAGE2_LOG, rec() );
        if r2.incomplete then Print( "  WARNING: the Stage 2 enumeration on S2 reports INCOMPLETE\n" ); fi;
        sys2 := r2.systems;
    else
        sys2 := AllFusionSystems( Q2 );
    fi;
    Print( "  systems on ", IdGroup( Q1 ), ": ", Length( sys1 ), ", on ", IdGroup( Q2 ), ": ", Length( sys2 ), "\n" );
    d1 := List( sys1, G -> FSP_FactorData( G, Q1 ) );
    d2 := List( sys2, G -> FSP_FactorData( G, Q2 ) );
    for i in [ 1 .. Length( sys1 ) ] do
        Print( "    ", IdGroup( Q1 ), " #", i, ": ", FS38_DescLine( FS38_Describe( sys1[i] ) ), "; |Gamma_3'| = ", d1[i].gamma, "\n" );
    od;
    for j in [ 1 .. Length( sys2 ) ] do
        Print( "    ", IdGroup( Q2 ), " #", j, ": ", FS38_DescLine( FS38_Describe( sys2[j] ) ), "; |Gamma_3'| = ", d2[j].gamma, "\n" );
    od;
    # an automorphism a of a subgroup Y of Q1 (Q2) on Y' x S2 (S1 x Y'), the identity on the other factor
    Lift1 := function( Y, a )
        local Yp, Z, gens, imgs;
        Yp := PreImagesSet( iso1, Y );
        if Size( Y ) = Size( Q1 ) then Z := S; else Z := ClosureGroup( Yp, S2 ); fi;
        gens := Concatenation( AsList( Pcgs( Yp ) ), g2 );
        imgs := Concatenation( List( Pcgs( Yp ), x -> PreImagesRepresentative( iso1, ImagesRepresentative( a, ImagesRepresentative( iso1, x ) ) ) ), g2 );
        return GroupHomomorphismByImagesNC( Z, Z, gens, imgs );
    end;
    Lift2 := function( Y, a )
        local Yp, Z, gens, imgs;
        Yp := PreImagesSet( iso2, Y );
        if Size( Y ) = Size( Q2 ) then Z := S; else Z := ClosureGroup( S1, Yp ); fi;
        gens := Concatenation( g1, AsList( Pcgs( Yp ) ) );
        imgs := Concatenation( g1, List( Pcgs( Yp ), x -> PreImagesRepresentative( iso2, ImagesRepresentative( a, ImagesRepresentative( iso2, x ) ) ) ) );
        return GroupHomomorphismByImagesNC( Z, Z, gens, imgs );
    end;
    Prod := function( G1, G2 )
        local autS, ess, auts, i;
        autS := Concatenation( List( G1!.autSgens, a -> Lift1( Q1, a ) ), List( G2!.autSgens, b -> Lift2( Q2, b ) ) );
        ess := []; auts := [];
        for i in [ 1 .. Length( G1!.ess ) ] do
            Add( ess, ClosureGroup( PreImagesSet( iso1, G1!.ess[i] ), S2 ) );
            Add( auts, List( G1!.essauts[i], a -> Lift1( G1!.ess[i], a ) ) );
        od;
        for i in [ 1 .. Length( G2!.ess ) ] do
            Add( ess, ClosureGroup( S1, PreImagesSet( iso2, G2!.ess[i] ) ) );
            Add( auts, List( G2!.essauts[i], b -> Lift2( G2!.ess[i], b ) ) );
        od;
        return FusionSystem( S, autS, ess, auts );
    end;
    # the stored systems isomorphic to F (the descriptions first, then IsomorphismFusionSystems)
    # (the descriptions use StructureDescription, which can name isomorphic groups differently, e.g. for Out_F(E)
    # of order 96 or 192 computed in different ways; so if no stored system with the same description is isomorphic
    # to F, all the others are tested, and a match found that way is reported with both descriptions)
    Match := function( F )
        local key, ks;
        key := FSP_DescKey( F );
        ks := Filtered( [ 1 .. Length( stored ) ], k -> keys[k] = key and IsomorphismFusionSystems( F, stored[k] ) <> fail );
        if ks = [] then
            ks := Filtered( [ 1 .. Length( stored ) ], k -> keys[k] <> key and IsomorphismFusionSystems( F, stored[k] ) <> fail );
            if ks <> [] then
                Print( "    (matched only with a different description: constructed ", key, "; stored ", List( ks, k -> keys[k] ), ")\n" );
            fi;
        fi;
        return ks;
    end;
    matched := []; nprod := 0; ndiag := 0;
    for i in [ 1 .. Length( sys1 ) ] do
        for j in [ 1 .. Length( sys2 ) ] do
            P := Prod( sys1[i], sys2[j] );
            ks := Match( P );
            Print( "  product #", i, " x #", j, ": stored ", ks, "\n" );
            Append( matched, ks );
            if Length( ks ) > 0 then nprod := nprod + 1; fi;
        od;
    od;
    # the diagonal systems for Gamma_3' of order 2 on both sides
    for i in Filtered( [ 1 .. Length( sys1 ) ], i -> d1[i].gamma > 2 ) do Print( "  #", i, " on ", IdGroup( Q1 ), ": |Gamma_3'| = ", d1[i].gamma, " > 2, diagonals not formed\n" ); od;
    for j in Filtered( [ 1 .. Length( sys2 ) ], j -> d2[j].gamma > 2 ) do Print( "  #", j, " on ", IdGroup( Q2 ), ": |Gamma_3'| = ", d2[j].gamma, " > 2, diagonals not formed\n" ); od;
    for i in Filtered( [ 1 .. Length( sys1 ) ], i -> d1[i].gamma = 2 ) do
        for j in Filtered( [ 1 .. Length( sys2 ) ], j -> d2[j].gamma = 2 ) do
            # generators of Aut_D(S) modulo Inn(S): Aut^0 on both sides, and the pair (x0, y0) of elements outside Aut^0
            x0 := First( GeneratorsOfGroup( d1[i].autQ ), x -> not x in d1[i].Aut0 );
            y0 := First( GeneratorsOfGroup( d2[j].autQ ), y -> not y in d2[j].Aut0 );
            autS := Concatenation( List( GeneratorsOfGroup( d1[i].Aut0 ), x -> Lift1( Q1, d1[i].prQ.toaut( x ) ) ),
                                   List( GeneratorsOfGroup( d2[j].Aut0 ), y -> Lift2( Q2, d2[j].prQ.toaut( y ) ) ),
                                   [ Lift1( Q1, d1[i].prQ.toaut( x0 ) ) * Lift2( Q2, d2[j].prQ.toaut( y0 ) ) ] );
            autS := Filtered( autS, a -> not IsOne( a ) );
            ess := []; auts := [];
            for e in d1[i].ess do
                Add( ess, ClosureGroup( PreImagesSet( iso1, e.E ), S2 ) );
                Add( auts, List( GeneratorsOfGroup( e.O ), p -> Lift1( e.E, e.pr.toaut( p ) ) ) );
            od;
            for e in d2[j].ess do
                Add( ess, ClosureGroup( S1, PreImagesSet( iso2, e.E ) ) );
                Add( auts, List( GeneratorsOfGroup( e.O ), p -> Lift2( e.E, e.pr.toaut( p ) ) ) );
            od;
            D := FusionSystem( S, autS, ess, auts );
            ks := Match( D );
            Print( "  diagonal (#", i, " x #", j, ")_diag: |Out_D(S)| = ", OutFSOrder( D ), ", contained in the product: ",
                   FS_IsContainedIn( D, Prod( sys1[i], sys2[j] ), IdentityMapping( S ) ), "; stored ", ks, "\n" );
            Append( matched, ks );
            if Length( ks ) > 0 then ndiag := ndiag + 1; fi;
        od;
    od;
    Print( "  ", label, ": ", nprod, " products and ", ndiag, " diagonal systems among the stored ones; each stored system matched at most once: ",
           Length( matched ) = Length( Set( matched ) ), "; not matched (further): ", Difference( [ 1 .. Length( stored ) ], matched ), "\n" );
    return rec( nprod := nprod, ndiag := ndiag, further := Difference( [ 1 .. Length( stored ) ], matched ) );
end;
