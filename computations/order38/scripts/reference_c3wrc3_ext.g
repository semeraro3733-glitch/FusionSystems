# Index-2 extensions of groups with Sylow 3-subgroup C3 wr C3 whose fusion
# system is W3: do they realise W4?  (Needed for the diagonal and wreath-type
# systems on Syl_3(Alt(18)) over the pair W3 < W4.)  Also PGL4(7), PGU4(5).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_C3wrC3Ext := function()
    local W, M, refs, R, G, F, hit, t, pts, act, PG, frob, graph, n, perm, gens, P, PGL44;
    W := SmallGroup( 81, 7 ); M := AllFusionSystems( W );
    # PSL4(4) on points and hyperplanes (85 + 85), with graph and field automorphisms
    G := SL( 4, 4 );
    pts := Set( Orbit( G, NormedRowVector( IdentityMat( 4, GF(4) )[1] ), OnLines ) ); n := Length( pts );
    perm := function( g ) local l, gi, i; l := []; gi := TransposedMat( g^-1 );
        for i in [ 1 .. n ] do l[i] := Position( pts, NormedRowVector( pts[i] * g ) ); l[n+i] := n + Position( pts, NormedRowVector( pts[i] * gi ) ); od;
        return PermList( l ); end;
    gens := List( GeneratorsOfGroup( G ), perm );
    frob := PermList( Concatenation( List( pts, v -> Position( pts, NormedRowVector( List( v, x -> x^2 ) ) ) ), List( pts, v -> n + Position( pts, NormedRowVector( List( v, x -> x^2 ) ) ) ) ) );
    graph := PermList( Concatenation( [ n + 1 .. 2 * n ], [ 1 .. n ] ) );
    P := Group( gens );
    refs := [ [ "PSL4(4)", P ], [ "PSL4(4).2 (graph)", ClosureGroup( P, graph ) ], [ "PSL4(4).2 (field)", ClosureGroup( P, frob ) ],
              [ "PSL4(4).2 (graph.field)", ClosureGroup( P, graph * frob ) ], [ "PSL4(4).2^2", ClosureGroup( P, [ graph, frob ] ) ],
              [ "PGL4(7)", PGL( 4, 7 ) ], [ "PGU4(5)", PGU( 4, 5 ) ], [ "PGO8-(2)", GO( -1, 8, 2 ) ], [ "PSp6(2)", PSp( 6, 2 ) ] ];
    for R in refs do
        t := Runtime(); G := R[2];
        if Size( G ) mod 81 <> 0 or Size( G ) mod 243 = 0 then Print( R[1], ": |G|_3 <> 81 (", Size( G ), "), skipped\n" ); continue; fi;
        F := GroupFusionSystem( G, 3 );
        if IdGroup( F!.S ) <> [ 81, 7 ] then Print( R[1], ": Sylow is SmallGroup", IdGroup( F!.S ), "\n" ); continue; fi;
        if not IsOpFTrivial( F ) or not IsPPerfectFusionSystem( F ) then Print( R[1], ": O_3 = 1: ", IsOpFTrivial( F ), ", O^3: ", IsPPerfectFusionSystem( F ), "\n" ); continue; fi;
        hit := Filtered( [ 1 .. Length( M ) ], j -> IsIsomorphicFusionSystems( M[j], F ) );
        Print( R[1], " (order ", Size( G ), ") = ", List( hit, j -> Concatenation( "W", String( j ) ) ), " (", Runtime() - t, " ms)\n" );
    od;
end;
