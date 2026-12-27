#############################################################################
##
##  exotic_a18.g
##
##  Strongly closed subgroups of the six systems W1, ..., W6 on C3 wr C3 and
##  of the 45 systems on S = Syl_3(Alt(18)) = S1 x S2 (S1, S2 = C3 wr C3), for
##  the exoticity argument for the systems built from W2, W6.  For each
##  system on S: |Out_F(S)|, whether Aut_F(S) stabilises S1 and S2 (product
##  or diagonal type) or interchanges them (wreath type), the essential
##  subgroups, and the proper non-trivial strongly closed subgroups with
##  their orders and their position relative to S1, S2, Z(S1), Z(S2).
##  Output: logs/exotic_a18.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
# FS38_StronglyClosedSubgroups as in exotic_psp49.g (that file is not read
# here, as reading stage2.g twice is not possible)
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

FS38_ExoticA18 := function()
    local out, Say, W, M, j, sc, K, S, S1, S2, Z1, Z2, t, r, L, i, F, descr, stab, pos, N;
    out := OutputTextFile( FS_Repo( "order38/logs/exotic_a18.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    # (1) the six systems on C3 wr C3
    W := SmallGroup( 81, 7 );
    M := AllFusionSystems( W );
    Say( Length( M ), " fusion systems on C3 wr C3\n" );
    for j in [ 1 .. Length( M ) ] do
        sc := FS38_StronglyClosedSubgroups( M[j] );
        Say( "  W", j, ": ", FS38_DescLine( FS38_Describe( M[j] ) ), "\n" );
        Say( "       proper non-trivial strongly closed subgroups: ", List( sc, N -> [ Size( N ), IsAbelian( N ), N = Center( W ) ] ), " (order, abelian, = Z)\n" );
    od;
    # (2) the systems on Syl_3(Alt(18))
    K := FS_KnownGroups38();
    S := K[1].group;
    Say( "S = ", K[1].name, ": ", K[1].desc, "\n" );
    # the two direct factors: the Sylow 3-subgroup of Alt(18) is built as a
    # direct product in known_groups.g; recover S1, S2 as the two normal
    # subgroups of order 81 isomorphic to C3 wr C3 with S = S1 x S2
    L := Filtered( NormalSubgroups( S ), N -> Size( N ) = 81 and IdGroup( N ) = [ 81, 7 ] );
    S1 := L[1]; S2 := First( L, N -> Size( Intersection( N, S1 ) ) = 1 );
    Say( "direct factors found: ", S2 <> fail and Size( ClosureGroup( S1, S2 ) ) = Size( S ), "; normal C3 wr C3 subgroups: ", Length( L ), "\n" );
    Z1 := Center( S1 ); Z2 := Center( S2 );
    pos := function( N )
        local s;
        s := [ Size( N ) ];
        if N = S1 then Add( s, "S1" ); elif N = S2 then Add( s, "S2" );
        elif N = Z1 then Add( s, "Z1" ); elif N = Z2 then Add( s, "Z2" );
        elif N = ClosureGroup( Z1, Z2 ) then Add( s, "Z1Z2" );
        elif IsSubset( S1, N ) then Add( s, "<S1" ); elif IsSubset( S2, N ) then Add( s, "<S2" );
        elif N = ClosureGroup( S1, Z2 ) then Add( s, "S1Z2" ); elif N = ClosureGroup( S2, Z1 ) then Add( s, "S2Z1" );
        elif IsSubset( N, S1 ) then Add( s, ">S1" ); elif IsSubset( N, S2 ) then Add( s, ">S2" );
        else Add( s, "other" ); fi;
        Add( s, IsAbelian( N ) );
        return s;
    end;
    t := Runtime();
    r := FS38_Stage2( S, K[1].name, FS_Repo( "order38/logs/stage2_a18_exotic.log" ), rec() );
    L := r.systems;
    Say( Length( L ), " fusion systems on S (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
    for i in [ 1 .. Length( L ) ] do
        F := L[i];
        stab := ForAll( F!.autSgens, a -> Image( a, S1 ) = S1 );
        sc := FS38_StronglyClosedSubgroups( F );
        Say( "  F", i, " [", stab, "]: ", FS38_DescLine( r.descriptions[i] ), "\n" );
        Say( "       Aut_F(S) stabilises S1, S2: ", stab, "; proper non-trivial strongly closed subgroups: ", Length( sc ), " ", List( sc, pos ), " (order, position, abelian)\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
