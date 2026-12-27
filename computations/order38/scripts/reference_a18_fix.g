#############################################################################
##
##  reference_a18_fix.g
##
##  Follow-up to reference_a18_all.g (same enumeration, hence the same
##  numbering): identification of the systems on Syl_3(Alt(18)) with
##  PSU7(2), PSL7(4) (not found in that run because of the asymmetry of the
##  isomorphism test for systems with stored non-essential subgroups, fixed
##  in iso.gi) and with their almost simple extensions PSU7(2).2 (field),
##  PSL7(4).2 (graph), PSL7(4).2 (field), PSL7(4).2 (graph.field),
##  PSL7(4).2^2, built as permutation groups: PSL7(4) on the points and the
##  hyperplanes of the projective space (10922 points), the graph
##  automorphism swapping the two sets.
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_a18_classical.g" ) );

FS38_PGammaL7_4 := function()
    local G, pts, n, act1, act2, gensP, g, perm, frob, graph, PG, i, v;
    G := SL( 7, 4 );
    pts := Set( Orbit( G, NormedRowVector( IdentityMat( 7, GF(4) )[1] ), OnLines ) );   # 5461 points
    n := Length( pts );
    # the permutation of g on points (1..n) and on hyperplanes (n+1..2n), the
    # hyperplane with normal vector w being mapped to the one with normal w g^-T
    perm := function( g )
        local l, gi, i;
        l := [];
        gi := TransposedMat( g^-1 );
        for i in [ 1 .. n ] do
            l[i] := Position( pts, NormedRowVector( pts[i] * g ) );
            l[ n + i ] := n + Position( pts, NormedRowVector( pts[i] * gi ) );
        od;
        return PermList( l );
    end;
    gensP := List( GeneratorsOfGroup( G ), perm );
    frob := PermList( Concatenation( List( pts, v -> Position( pts, NormedRowVector( List( v, x -> x^2 ) ) ) ),
                                     List( pts, v -> n + Position( pts, NormedRowVector( List( v, x -> x^2 ) ) ) ) ) );
    graph := PermList( Concatenation( [ n + 1 .. 2 * n ], [ 1 .. n ] ) );
    PG := Group( gensP );
    return rec( PG := PG, frob := frob, graph := graph );
end;

FS38_A18Fix := function()
    local out, Say, K, S0, r, L, t, names, i, refs, R, F, hit, PG, d, G, pts, act, fr, sim;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_a18_fix.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    K := FS_KnownGroups38(); S0 := K[1].group;
    t := Runtime();
    r := FS38_Stage2( S0, K[1].name, FS_Repo( "order38/logs/stage2_a18_fix.log" ), rec() );
    L := r.systems;
    Say( "Syl_3(A18): ", Length( L ), " fusion systems (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
    for i in [ 1 .. Length( L ) ] do Say( "  F", i, ": ", FS38_DescLine( r.descriptions[i] ), "\n" ); od;
    names := List( L, F -> [] );
    d := FS38_PGammaL7_4();
    G := SU( 7, 2 );
    pts := Set( Orbit( G, NormedRowVector( FS38_IsotropicVector( G, 7, 4, true ) ), OnLines ) );
    act := ActionHomomorphism( G, pts, OnLines );
    fr := PermList( List( pts, v -> Position( pts, NormedRowVector( List( v, x -> x^2 ) ) ) ) );
    refs := [ [ "PSU7(2)", Image( act ) ], [ "PSU7(2).2 (field)", ClosureGroup( Image( act ), fr ) ],
              [ "PSL7(4)", d.PG ], [ "PSL7(4).2 (graph)", ClosureGroup( d.PG, d.graph ) ], [ "PSL7(4).2 (field)", ClosureGroup( d.PG, d.frob ) ],
              [ "PSL7(4).2 (graph.field)", ClosureGroup( d.PG, d.graph * d.frob ) ], [ "PSL7(4).2^2", ClosureGroup( d.PG, [ d.graph, d.frob ] ) ] ];
    Say( "orders of the reference groups: ", List( refs, R -> Size( R[2] ) ), "; graph and Frobenius normalise PSL7(4): ",
         ForAll( GeneratorsOfGroup( d.PG ), g -> g^d.graph in d.PG and g^d.frob in d.PG ), "\n" );
    for R in refs do
        t := Runtime();
        PG := R[2];
        if Size( PG ) mod 6561 <> 0 or Size( PG ) mod 19683 = 0 then Say( "  ", R[1], ": |G|_3 <> 3^8, skipped\n" ); continue; fi;
        F := GroupFusionSystem( PG, 3 );
        if not IsOpFTrivial( F ) or not IsPPerfectFusionSystem( F ) then
            Say( "  F_S(", R[1], "): O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), " (not in the list)\n" );
            continue;
        fi;
        hit := Filtered( [ 1 .. Length( L ) ], i -> IsIsomorphicFusionSystems( L[i], F ) or IsIsomorphicFusionSystems( F, L[i] ) );
        Say( "  F_S(", R[1], ") = ", List( hit, i -> Concatenation( "F", String( i ) ) ), " (", Runtime() - t, " ms); ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
        for i in hit do Add( names[i], R[1] ); od;
    od;
    Say( "Summary:\n" );
    for i in [ 1 .. Length( L ) ] do Say( "F", i, " [", JoinStringsWithSeparator( names[i], "; " ), "]: ", FS38_DescLine( r.descriptions[i] ), "\n" ); od;
    Say( "DONE\n" );
    CloseStream( out );
end;
