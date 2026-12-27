#############################################################################
##
##  debug_798624.g
##
##  Stage 2 found 14 systems on SmallGroup(6561,798624) = 3^{1+2}_+ x
##  SmallGroup(243,26), the construction from the factors 30, among them
##  the products A_a x B_b with B_b in {B2, B3, B5, B7} (the systems with
##  an essential subgroup V = 3^2).  For the product P = A_a x B_b this
##  script checks, step by step, whether the Stage 2 pipeline can find it:
##  (1) the essential subgroups of P among the Stage 1a candidates and the
##  proto-essential S-classes, (2) Aut_P(E) among the automizer candidates
##  of its Aut(S)-class representative (transported), (3) the Borel
##  subgroup Aut_P(S) among the Borel subgroups.
##  Output: logs/debug_798624.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_products.g" ) );

FS38_DebugProduct := function( a, b )
    local out, Say, S, D, A, B, MA, MB, isoA, isoB, trans, F1, F2, P, ess, cheap, cands, proto, E, j, g, i, R, alpha, s, phi,
          AE, AR, h, cl, imgs, H, found, borels, autSP, k, x, okc, Pc, inv;
    out := OutputTextFile( Concatenation( FS_Repo( "order38/logs/debug_798624_" ), String( a ), "_", String( b ), ".log" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    S := SmallGroup( 6561, 798624 );
    D := DirectFactorsOfGroup( S );
    A := SmallGroup( IdGroup( D[1] ) ); B := SmallGroup( IdGroup( D[2] ) );
    Say( "factors ", IdGroup( D[1] ), " ", IdGroup( D[2] ), "\n" );
    MA := AllFusionSystems( A ); MB := AllFusionSystems( B );
    isoA := IsomorphismGroups( A, D[1] ); isoB := IsomorphismGroups( B, D[2] );
    trans := function( F0, phi, other )
        local ext, gens1, gens2;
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
    F1 := trans( MA[a], isoA, D[2] ); F2 := trans( MB[b], isoB, D[1] );
    P := FusionSystem( S, Concatenation( F1.autS, F2.autS ), Concatenation( F1.ess, F2.ess ), Concatenation( F1.auts, F2.auts ) );
    Say( "P = A", a, " x B", b, ": saturated ", IsSaturated( P ), ", O_3 = 1 ", IsOpFTrivial( P ), ", O^3 = F ", IsPPerfectFusionSystem( P ), "\n" );
    Say( "  ", FS38_DescLine( FS38_Describe( P ) ), "\n" );
    ess := List( FS_GenuineEssentialClasses( P ), c -> P!.nodes[ c[1] ].rep );
    cheap := FS38_Cheap( S );
    cands := List( cheap.cands, c -> c.E );
    Say( "Stage 1a: ", cheap.status, ", ", Length( cands ), " candidates of orders ", List( cands, Size ), "\n" );
    proto := ProtoEssentialSubgroups( S, rec( candidates := cands, exhaustive := false ) );
    Say( "proto-essentials: ", Length( proto.sreps ), " S-classes, ", Length( proto.autreps ), " Aut(S)-classes, orders ", List( proto.autreps, Size ), "\n" );
    for E in ess do
        i := First( [ 1 .. Length( cands ) ], k -> Size( cands[k] ) = Size( E ) and IsConjugate( S, cands[k], E ) );
        j := First( [ 1 .. Length( proto.sreps ) ], k -> Size( proto.sreps[k] ) = Size( E ) and IsConjugate( S, proto.sreps[k], E ) );
        Say( "essential of order ", Size( E ), ": Stage 1a candidate ", i, ", proto S-class ", j, "\n" );
        if j = fail then continue; fi;
        g := RepresentativeAction( S, E, proto.sreps[j] );
        R := proto.autreps[ proto.label[j] ];
        alpha := proto.path[j][1]; s := proto.path[j][2];
        # phi: R -> E, x -> ( alpha(x)^s )^( g^-1 )
        phi := GroupHomomorphismByImagesNC( R, E, GeneratorsOfGroup( R ),
                   List( GeneratorsOfGroup( R ), x -> ( ImagesRepresentative( alpha, x )^s )^( g^-1 ) ) );
        inv := InverseGeneralMapping( phi );
        AE := AutF( P, E );
        AR := List( GeneratorsOfGroup( AE ), y -> GroupHomomorphismByImagesNC( R, R, GeneratorsOfGroup( R ),
                   List( GeneratorsOfGroup( R ), x -> ImagesRepresentative( inv, ImagesRepresentative( y, ImagesRepresentative( phi, x ) ) ) ) ) );
        h := FS_AutHandle( R );
        imgs := ClosureGroup( h.inn, List( AR, y -> h.to( y ) ) );
        Say( "  Aut_P(E): order ", Size( imgs ), ", Out ", StructureDescription( imgs / h.inn ), "\n" );
        cl := ProtoEssentialAutomizerCandidates( S, R, rec( candidates := FS38_Stage2Candidates ) );
        if IsRecord( cl ) then
            Say( "  candidates: kind ", cl.kind, ", ", Length( cl.closures ), " closures, orders ", List( cl.closures, Size ), "\n" );
            # the closures are the groups O^{3'}(A) Inn(R) of the candidates A
            Pc := ClosureGroup( h.inn, NormalClosure( imgs, SylowSubgroup( imgs, 3 ) ) );
            Say( "  O^{3'}(Aut_P(E)) Inn of order ", Size( Pc ), "; conjugate to closure(s) ",
                 Filtered( [ 1 .. Length( cl.closures ) ], k -> Size( cl.closures[k] ) = Size( Pc ) and IsConjugate( h.model, cl.closures[k], Pc ) ), "\n" );
        else
            Say( "  candidates: ", Length( cl ), ", orders ", List( cl, Size ), "\n" );
            found := Filtered( [ 1 .. Length( cl ) ], k -> Size( cl[k] ) = Size( imgs ) and IsConjugate( h.model, cl[k], imgs ) );
            Say( "  Aut_P(E) conjugate to candidate(s) ", found, "\n" );
        fi;
    od;
    borels := BorelSubgroups( S, fail );
    autSP := AutF( P, S );
    Say( "Borel subgroups: ", Length( borels ), ", |Out| ", List( borels, b -> Size( b.model ) ), "; |Out_P(S)| = ", Size( autSP ) * Size( Center( S ) ) / Size( S ), "\n" );
    Say( "DONE\n" );
    CloseStream( out );
end;

# trace: for the product P = A_a x B_b, conjugate P so that Aut_P(S) is one
# of the Borel subgroups, run the candidate stage of FS_FusionSystemsForBorel
# (debug_candidate_stage.g) and test, for each B-class Pess[j], whether the
# automizer Aut_P(Pess[j]) is among the Borel compatible candidates cand[j]
Read( FS_Repo( "order38/scripts/debug_candidate_stage.g" ) );
FS38_TraceProduct := function( a, b )
    local out, Say, S, D, A, B, MA, MB, isoA, isoB, trans, F1, F2, P, cheap, cands, proto, classcands, i, keep, borels, hS, Pm, bo, Bm, x,
          alpha, conj, ess, auts, k, E, E1, Pp, st, j, Q, AQ, hQ, Am, isess, inl;
    out := OutputTextFile( Concatenation( FS_Repo( "order38/logs/trace_798624_" ), String( a ), "_", String( b ), ".log" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    S := SmallGroup( 6561, 798624 );
    D := DirectFactorsOfGroup( S );
    A := SmallGroup( IdGroup( D[1] ) ); B := SmallGroup( IdGroup( D[2] ) );
    MA := AllFusionSystems( A ); MB := AllFusionSystems( B );
    isoA := IsomorphismGroups( A, D[1] ); isoB := IsomorphismGroups( B, D[2] );
    trans := function( F0, phi, other )
        local ext, gens1, gens2;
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
    F1 := trans( MA[a], isoA, D[2] ); F2 := trans( MB[b], isoB, D[1] );
    P := FusionSystem( S, Concatenation( F1.autS, F2.autS ), Concatenation( F1.ess, F2.ess ), Concatenation( F1.auts, F2.auts ) );
    Say( "P = A", a, " x B", b, ": saturated ", IsSaturated( P ), "; ", FS38_DescLine( FS38_Describe( P ) ), "\n" );
    cheap := FS38_Cheap( S );
    cands := List( cheap.cands, c -> c.E );
    proto := ProtoEssentialSubgroups( S, rec( candidates := cands, exhaustive := false ) );
    classcands := List( proto.autreps, R -> ProtoEssentialAutomizerCandidates( S, R, rec( candidates := FS38_Stage2Candidates ) ) );
    keep := Filtered( [ 1 .. Length( proto.autreps ) ], i -> FS_CandCount( classcands[i] ) > 0 );
    Say( "Aut(S)-classes ", List( proto.autreps, Size ), ", candidate counts ", List( classcands, FS_CandCount ), ", kept ", keep, "\n" );
    if Length( keep ) < Length( proto.autreps ) then
        i := Filtered( [ 1 .. Length( proto.sreps ) ], j -> proto.label[j] in keep );
        proto := rec( autreps := proto.autreps{ keep }, sreps := proto.sreps{ i },
                      label := List( proto.label{ i }, l -> Position( keep, l ) ), path := proto.path{ i } );
        classcands := classcands{ keep };
    fi;
    hS := FS_AutHandle( S );
    Pm := ClosureGroup( hS.inn, List( P!.autSgens, hS.to ) );
    borels := BorelSubgroups( S, [ Size( Pm ) / Size( hS.inn ) ] );
    bo := fail;
    for k in borels do
        Bm := ClosureGroup( hS.inn, List( k.gens, hS.to ) );
        x := RepresentativeAction( hS.model, Pm, Bm );
        if x <> fail then bo := k; break; fi;
    od;
    Say( Length( borels ), " Borel subgroups of this order; conjugate found: ", bo <> fail, "\n" );
    alpha := FS_AsHom( hS.from( x ), S );
    conj := function( a, E, E1 )
        local g;
        g := GeneratorsOfGroup( E1 );
        return GroupHomomorphismByImagesNC( E1, E1, g, List( g, y -> ImagesRepresentative( alpha, ImagesRepresentative( a, PreImagesRepresentative( alpha, y ) ) ) ) );
    end;
    ess := []; auts := [];
    for k in [ 1 .. Length( P!.ess ) ] do
        E := P!.ess[k]; E1 := ImagesSet( alpha, E );
        Add( ess, E1 ); Add( auts, List( P!.essauts[k], y -> conj( y, E, E1 ) ) );
    od;
    Pp := FusionSystem( S, List( P!.autSgens, y -> conj( y, S, S ) ), ess, auts );
    Say( "conjugated system: Aut_P'(S) = Borel: ", ClosureGroup( hS.inn, List( Pp!.autSgens, hS.to ) ) = ClosureGroup( hS.inn, List( bo.gens, hS.to ) ),
         ", saturated ", IsSaturated( Pp ), "\n" );
    st := FS38_CandidateStage( S, bo, proto, classcands, rec( OpTriv := true, pPerfect := true, OutFSOrders := fail, exhaustive := false ) );
    for j in [ 1 .. Length( st.Pess ) ] do
        Q := st.Pess[j];
        AQ := AutF( Pp, Q );
        hQ := FS_AutHandle( Q );
        Am := ClosureGroup( hQ.inn, List( GeneratorsOfGroup( AQ ), hQ.to ) );
        isess := IsFCentric( Pp, Q ) and IsFullyNormalized( Pp, Q ) and HasStronglyPEmbeddedSubgroup( Am / hQ.inn, 3 );
        inl := ForAny( st.cand[j], K -> Size( K ) = Size( Am ) and K = Am );
        Say( "Pess[", j, "] order ", Size( Q ), ": essential in P' ", isess, ", |Out_P'(Q)| = ", Size( Am ) / Size( hQ.inn ),
             ", ", Length( st.cand[j] ), " compatible candidates of orders ", Collected( List( st.cand[j], K -> Size( K ) / Size( hQ.inn ) ) ),
             ", Aut_P'(Q) among them: ", inl, "\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
