#############################################################################
##
##  exotic_528389.g
##
##  Strongly closed subgroups for the exoticity argument on
##  S = SmallGroup(6561,528389) = X x W, X = SmallGroup(81,8),
##  W = SmallGroup(81,7) = C3 wr C3: of the two systems X1, X2 on X, of the
##  six systems W1, ..., W6 on W, and of the 15 systems on S, built as the
##  12 products Xi x Wj and the 3 diagonal subsystems of index 2 of
##  X2 x W4, X2 x W5, X2 x W6 (identified with the Stage 2 systems in
##  scripts/reference_528389.g).  Also: the direct factors of the Sylow
##  3-subgroup of PSp4(9).  Output: logs/exotic_528389.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
Read( FS_Repo( "order38/scripts/known_groups.g" ) );
if not IsBound( FS38_StronglyClosedSubgroups ) then
FS38_StronglyClosedSubgroups := function( F )
    local S, res, N, ok, a, i, E, M;
    S := F!.S;
    res := [];
    for N in NormalSubgroups( S ) do
        if Size( N ) = 1 or N = S then continue; fi;
        ok := ForAll( F!.autSgens, a -> Image( a, N ) = N );
        if not ok then continue; fi;
        for i in [ 1 .. Length( F!.ess ) ] do
            E := F!.ess[i];
            M := Intersection( N, E );
            if Size( M ) = 1 then continue; fi;
            if not ForAll( F!.essauts[i], a -> IsSubset( N, Image( a, M ) ) ) then ok := false; break; fi;
        od;
        if ok then Add( res, N ); fi;
    od;
    return res;
end;
fi;

FS38_Exotic528389 := function()
    local out, Say, X, W, MX, MW, j, k, sc, S, S1, S2, alpha, beta, trans, F1, F2, prod, systems, hS, Inn, A, ess, auts, E, hE, AE, O3,
          H, gensH, Fsub, sys, F, desc, N, idX, idW, k0, ps, D;
    out := OutputTextFile( FS_Repo( "order38/logs/exotic_528389.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    X := SmallGroup( 81, 8 ); W := SmallGroup( 81, 7 );
    MX := AllFusionSystems( X ); MW := AllFusionSystems( W );
    for j in [ 1 .. Length( MX ) ] do
        sc := FS38_StronglyClosedSubgroups( MX[j] );
        Say( "X", j, " (|Out_F(X)| = ", Size( FS_ComplementData( MX[j] ).model ), "): strongly closed ", List( sc, IdGroup ), "\n" );
    od;
    for j in [ 1 .. Length( MW ) ] do
        sc := FS38_StronglyClosedSubgroups( MW[j] );
        Say( "W", j, " (|Out_F(W)| = ", Size( FS_ComplementData( MW[j] ).model ), "): strongly closed ", List( sc, IdGroup ), "\n" );
    od;
    # S = S1 x S2
    S := DirectProduct( X, W );
    S1 := Image( Embedding( S, 1 ) ); S2 := Image( Embedding( S, 2 ) );
    alpha := Embedding( S, 1 ); beta := Embedding( S, 2 );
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
    systems := [];
    for j in [ 1 .. Length( MX ) ] do
        for k in [ 1 .. Length( MW ) ] do
            F1 := trans( MX[j], alpha, S2 ); F2 := trans( MW[k], beta, S1 );
            prod := FusionSystem( S, Concatenation( F1.autS, F2.autS ), Concatenation( F1.ess, F2.ess ), Concatenation( F1.auts, F2.auts ) );
            Add( systems, rec( name := Concatenation( "X", String( j ), " x W", String( k ) ), F := prod, j := j, k := k ) );
        od;
    od;
    # the diagonal subsystems: index-2 subsystems of the products with |Out| = 16 which are not products
    hS := FS_AutHandle( S );
    Inn := FS_AutSubgroup( hS, FS_InnerAutGenerators( S ) );
    for ps in ShallowCopy( systems ) do
        A := FS_AutSubgroup( hS, Concatenation( FS_InnerAutGenerators( S ), ps.F!.autSgens ) );
        if Size( A ) / Size( Inn ) <> 16 then continue; fi;
        ess := ps.F!.ess; auts := [];
        for E in ess do
            hE := FS_AutHandle( E );
            AE := FS_AutSubgroup( hE, Concatenation( FS_AutSGenerators( ps.F, E ), FS_AutFGenerators( ps.F, E ) ) );
            O3 := NormalClosure( AE, SylowSubgroup( AE, 3 ) );
            Add( auts, List( GeneratorsOfGroup( O3 ), x -> FS_AsHom( hE.from( x ), E ) ) );
        od;
        for H in Filtered( List( ConjugacyClassesSubgroups( A ), Representative ), U -> Index( A, U ) = 2 and IsSubset( U, Inn ) ) do
            gensH := List( GeneratorsOfGroup( H ), x -> FS_AsHom( hS.from( x ), S ) );
            Fsub := FusionSystem( S, gensH, ess, auts );
            if not IsSaturated( Fsub ) or not IsOpFTrivial( Fsub ) or not IsPPerfectFusionSystem( Fsub ) then continue; fi;
            if ForAny( systems, s -> FS_IsomorphismFusionSystemsSameS( s.F, Fsub ) <> fail ) then continue; fi;
            Add( systems, rec( name := Concatenation( "diagonal in ", ps.name ), F := Fsub ) );
        od;
    od;
    Say( Length( systems ), " systems on S = X x W\n" );
    for sys in systems do
        sc := FS38_StronglyClosedSubgroups( sys.F );
        desc := List( sc, N -> [ Size( N ), Size( Intersection( N, S1 ) ), Size( Intersection( N, S2 ) ),
                                 Size( N ) = Size( Intersection( N, S1 ) ) * Size( Intersection( N, S2 ) ),
                                 IdGroup( Intersection( N, S1 ) ), IdGroup( Intersection( N, S2 ) ) ] );
        Say( sys.name, ": strongly closed [ |N|, |N meet X|, |N meet W|, N = (N meet X)(N meet W), ids ] ", desc, "\n" );
    od;
    # the Sylow 3-subgroup of PSp4(9): direct factors
    for k0 in FS_KnownGroups38() do
        D := DirectFactorsOfGroup( k0.group );
        Say( k0.name, ": direct factors of orders ", List( D, Size ), ", |Z| = ", Size( Center( k0.group ) ), "\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;

FS38_Exotic528389();
QUIT;
