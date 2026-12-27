# Why does AllFusionSystems( SmallGroup(729,479) ) = C3^2 x (C3 wr C3) = Syl_3(Alt(15))
# not find the fusion systems of Alt(15), Sym(15) (shape 3^5, 3^4 in Parker's data)?
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_DebugA15 := function()
    local G, F, S, proto, M, i, r, d, cheap, L, hit, E;
    for G in [ AlternatingGroup( 15 ), SymmetricGroup( 15 ), AlternatingGroup( 16 ), AlternatingGroup( 17 ) ] do
        F := GroupFusionSystem( G, 3 );
        S := F!.S;
        Print( G, ": S = SmallGroup", IdGroup( S ), "; ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
        Print( "   O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), ", saturation criterion: ", FS_IsSaturatedWithReason( F ), "\n" );
        Print( "   stored essentials: ", List( F!.ess, E -> [ Size( E ), IsElementaryAbelian( E ), Index( Normalizer( S, E ), E ) ] ), "\n" );
    od;
    S := SmallGroup( 729, 479 );
    proto := ProtoEssentialSubgroups( S );
    Print( "ProtoEssentialSubgroups( SmallGroup(729,479) ): Aut(S)-classes of orders ", List( proto.autreps, Size ), " (elementary abelian: ", List( proto.autreps, IsElementaryAbelian ), ")\n" );
    proto := ProtoEssentialSubgroups( S, rec( exhaustive := true ) );
    Print( "  exhaustive: orders ", List( proto.autreps, Size ), "\n" );
    cheap := FS38_Cheap( S );
    Print( "FS38_Cheap: ", cheap.status, "; candidates ", List( cheap.cands, c -> [ c.order, c.index ] ), "\n" );
    r := FS38_Stage2( S, "SmallGroup(729,479)", FS_Repo( "order38/logs/debug_a15_stage2.log" ), rec() );
    Print( "FS38_Stage2: ", Length( r.systems ), " systems\n" );
    for d in r.descriptions do Print( "   ", FS38_DescLine( d ), "\n" ); od;
    SetInfoLevel( InfoFusionSystems, 2 );
    M := AllFusionSystems( S, rec( exhaustive := true ) );
    Print( "AllFusionSystems exhaustive: ", Length( M ), " systems\n" );
    for F in M do Print( "   ", FS38_DescLine( FS38_Describe( F ) ), "\n" ); od;
    F := GroupFusionSystem( AlternatingGroup( 15 ), 3 );
    hit := Filtered( [ 1 .. Length( M ) ], i -> IsIsomorphicFusionSystems( M[i], F ) or IsIsomorphicFusionSystems( F, M[i] ) );
    Print( "F_S(Alt(15)) among them: ", hit, "\n" );
end;
