# realize_g23.g (14 December 2026, 17:49 UTC): is X = SmallGroup(729,149), the second direct factor of p9.118625, a Sylow
# 3-subgroup of G2(3), and are its two saturated fusion systems with O_3 = 1 and O^3 = X (ident_118625.out: X #1 with
# Out_F(X) = C2 x C2 and two F-classes of essential subgroups 3^5 with Out_F(E) = GL(2,3), X #2 with Out_F(X) = D8 and
# one class) the fusion systems of G2(3) and G2(3):2?  The fusion systems of G2(3) and G2(3).2 are computed from the
# permutation representations of the ATLAS of Group Representations (package AtlasRep), as in
# ../known_realize/realize.g (GroupSystemComplete is copied from there), and compared with AllFusionSystems( X ) by
# isomorphism of fusion systems.
#   run from order39/: gap -q -b -o 3g validation/p9_118625_sys/realize_g23.g > validation/p9_118625_sys/realize_g23.out
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
LoadPackage( "atlasrep" );
SetUserPreference( "AtlasRep", "AtlasRepAccessRemoteFiles", true );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );

GroupSystemComplete := function( G )
    local p, S, iso, Spc, pe, ess, auts, U, U0, N, K, pcU, gens, NS, pcS, autS, F, t;
    p := 3;
    t := Runtime();
    S := SylowSubgroup( G, p );
    iso := IsomorphismPcGroup( S );
    Spc := Image( iso );
    pe := ProtoEssentialSubgroups( Spc );
    ess := []; auts := [];
    for U in pe.sreps do
        U0 := PreImage( iso, U );
        N := Normalizer( G, U0 );
        if FS_PPart( Size( N ), p ) <> Size( Normalizer( Spc, U ) ) then continue; fi;      # fully normalized
        K := Centralizer( G, U0 );
        if FS_PPart( Size( K ), p ) <> Size( Centre( U0 ) ) then continue; fi;            # 3-centric
        K := ClosureGroup( U0, K );
        if not FS_HasStronglyPEmbeddedSubgroupMod( N, K, p ) then continue; fi;
        pcU := FS_PcgsOf( U );
        gens := GeneratorsOfGroup( N );
        Add( ess, U );
        Add( auts, List( gens, g -> GroupHomomorphismByImagesNC( U, U, pcU,
                 List( pcU, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) ) );
    od;
    NS := Normalizer( G, S );
    pcS := FS_PcgsOf( Spc );
    autS := List( GeneratorsOfGroup( NS ), g -> GroupHomomorphismByImagesNC( Spc, Spc, pcS,
                List( pcS, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) );
    F := FusionSystem( Spc, autS, ess, auts );
    return rec( F := F, nprot := Length( pe.sreps ), ness := Length( ess ), time := Runtime() - t );
end;

Q149 := SmallGroup( 729, 149 );
sysX := AllFusionSystems( Q149 );
Print( "#X SmallGroup(729,149): ", Length( sysX ), " systems\n" );
for k in [ 1 .. Length( sysX ) ] do Print( "#X  #", k, ": ", FS38_DescLine( FS38_Describe( sysX[k] ) ), "\n" ); od;
# (17:52 UTC) AtlasGroup( "G2(3)", IsPermGroup, true ) returned fail in the first run (realize_g23_run1.out), so G2(3) is
# also taken as the derived subgroup of G2(3).2 (index 2).
G2A := AtlasGroup( "G2(3).2", IsPermGroup, true );
G2D := DerivedSubgroup( G2A );
Print( "#G (G2(3).2)' has index ", Index( G2A, G2D ), " in G2(3).2 and is simple: ", IsSimpleGroup( G2D ), "\n" );
for name in [ "G2(3)", "(G2(3).2)'", "G2(3).2" ] do
    t := Runtime();
    if name = "(G2(3).2)'" then G := G2D; else G := AtlasGroup( name, IsPermGroup, true ); fi;
    if G = fail then Print( "#G ", name, ": no ATLAS group\n" ); continue; fi;
    Print( "#G ", name, " on ", NrMovedPoints( G ), " points, order ", Size( G ), "\n" );
    Print( "#G  Sylow 3-subgroup: IdGroup ", IdGroup( SylowSubgroup( G, 3 ) ), "\n" );
    r := GroupSystemComplete( G );
    Print( "#G  ", r.nprot, " S-classes of proto-essential subgroups, ", r.ness, " of them essential in F_S(G) (", r.time, " ms)\n" );
    Print( "#G  O_3(F) = 1: ", IsOpFTrivial( r.F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( r.F ), "; ", FS38_DescLine( FS38_Describe( r.F ) ), "\n" );
    iso := IsomorphismGroups( r.F!.S, Q149 );
    if iso = fail then Print( "#G  S is NOT isomorphic to SmallGroup(729,149)\n" ); continue; fi;
    G1 := FS_TransportFusionSystem( r.F, iso );
    ks := Filtered( [ 1 .. Length( sysX ) ], k -> FS_IsomorphismFusionSystemsSameS( G1, sysX[k] ) <> fail );
    Print( "#G  F_S(", name, ") is isomorphic to the systems ", ks, " of AllFusionSystems( SmallGroup(729,149) ) (", Runtime() - t, " ms in all)\n" );
od;
Print( "#DONE\n" );
QUIT;
