#############################################################################
##
##  reference_a18_wreath2.g
##
##  The diagonal and wreath-type systems on Syl_3(Alt(18)) over the pair
##  W3 < W4, realised with L = PSL4(4) < H = PSL4(4).2 (graph automorphism;
##  F_{S1}(L) = W3, F_{S1}(H) = W4), in analogy with A9 < S9:
##    (L x L).2 diagonal, (A9 x L).2 diagonal (in S9 x H),
##    L wr C2, (L x L).4 = <L x L, swap.(h,1)>, (L x L).2^2 = <L x L, (h,h), swap>,
##    H wr C2  (h in H \ L).
##  Same enumeration as reference_a18_all.g (same numbering).
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_a18_classical.g" ) );

FS38_PSL44Ext := function()
    # PSL4(4) on points and hyperplanes (170 points) with the graph automorphism
    local G, pts, n, perm, gens, graph, P;
    G := SL( 4, 4 );
    pts := Set( Orbit( G, NormedRowVector( IdentityMat( 4, GF(4) )[1] ), OnLines ) ); n := Length( pts );
    perm := function( g ) local l, gi, i; l := []; gi := TransposedMat( g^-1 );
        for i in [ 1 .. n ] do l[i] := Position( pts, NormedRowVector( pts[i] * g ) ); l[n+i] := n + Position( pts, NormedRowVector( pts[i] * gi ) ); od;
        return PermList( l ); end;
    gens := List( GeneratorsOfGroup( G ), perm );
    graph := PermList( Concatenation( [ n + 1 .. 2 * n ], [ 1 .. n ] ) );
    P := Group( gens );
    return rec( L := P, H := ClosureGroup( P, graph ), h := graph );
end;

FS38_A18Wreath2 := function()
    local out, Say, K, S0, r, L, t, names, i, d, Lg, H, h, Wr, e1, e2, sw, a, b, LL, A9, S9, D, f1, f2, refs, R, F, hit, PG;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_a18_wreath2.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    K := FS_KnownGroups38(); S0 := K[1].group;
    t := Runtime();
    r := FS38_Stage2( S0, K[1].name, FS_Repo( "order38/logs/stage2_a18_wreath2.log" ), rec() );
    L := r.systems;
    Say( "Syl_3(A18): ", Length( L ), " fusion systems (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
    for i in [ 1 .. Length( L ) ] do Say( "  F", i, ": ", FS38_DescLine( r.descriptions[i] ), "\n" ); od;
    names := List( L, F -> [] );
    d := FS38_PSL44Ext(); Lg := d.L; H := d.H; h := d.h;
    Wr := WreathProduct( H, SymmetricGroup( 2 ) );
    e1 := Embedding( Wr, 1 ); e2 := Embedding( Wr, 2 ); sw := GeneratorsOfGroup( Image( Embedding( Wr, 3 ) ) )[1];
    a := Image( e1, h ); b := Image( e2, h );
    LL := Group( Concatenation( List( GeneratorsOfGroup( Lg ), x -> Image( e1, x ) ), List( GeneratorsOfGroup( Lg ), x -> Image( e2, x ) ) ) );
    A9 := AlternatingGroup( 9 ); S9 := SymmetricGroup( 9 );
    D := DirectProduct( S9, H ); f1 := Embedding( D, 1 ); f2 := Embedding( D, 2 );
    refs := [ [ "(PSL4(4) x PSL4(4)).2 diagonal", ClosureGroup( LL, a * b ) ],
              [ "(A9 x PSL4(4)).2 diagonal", ClosureGroup( Group( Concatenation( List( GeneratorsOfGroup( A9 ), x -> Image( f1, x ) ), List( GeneratorsOfGroup( Lg ), x -> Image( f2, x ) ) ) ), Image( f1, (1,2) ) * Image( f2, h ) ) ],
              [ "PSL4(4) wr C2", ClosureGroup( LL, sw ) ],
              [ "(PSL4(4) x PSL4(4)).4 = <L x L, swap.(h,1)>", ClosureGroup( LL, sw * a ) ],
              [ "(PSL4(4) x PSL4(4)).2^2 = <L x L, (h,h), swap>", ClosureGroup( LL, [ a * b, sw ] ) ],
              [ "PSL4(4).2 wr C2", Wr ] ];
    Say( "orders: ", List( refs, R -> Size( R[2] ) ), ", degrees: ", List( refs, R -> NrMovedPoints( R[2] ) ), "\n" );
    for R in refs do
        t := Runtime(); PG := R[2];
        if Size( PG ) mod 6561 <> 0 or Size( PG ) mod 19683 = 0 then Say( "  ", R[1], ": |G|_3 <> 3^8, skipped\n" ); continue; fi;
        F := GroupFusionSystem( PG, 3 );
        if not IsOpFTrivial( F ) or not IsPPerfectFusionSystem( F ) then
            Say( "  F_S(", R[1], "): O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), " (not in the list)\n" ); continue;
        fi;
        hit := Filtered( [ 1 .. Length( L ) ], i -> IsIsomorphicFusionSystems( L[i], F ) or IsIsomorphicFusionSystems( F, L[i] ) );
        Say( "  F_S(", R[1], ") = ", List( hit, i -> Concatenation( "F", String( i ) ) ), " (", Runtime() - t, " ms); ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
        for i in hit do Add( names[i], R[1] ); od;
    od;
    Say( "Summary:\n" );
    for i in [ 1 .. Length( L ) ] do Say( "F", i, " [", JoinStringsWithSeparator( names[i], "; " ), "]: ", FS38_DescLine( r.descriptions[i] ), "\n" ); od;
    Say( "DONE\n" ); CloseStream( out );
end;
