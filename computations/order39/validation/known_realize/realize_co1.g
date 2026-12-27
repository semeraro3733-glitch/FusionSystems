# Co1 only (realize.g reached its 6 GB limit in Co1); with progress lines.
# Realizability of the systems on r3c5.39817 = Syl_3(Omega_7(3)) and r3c5.61011 = Syl_3(PSp_6(3)) (30 November 2026).
# The fusion systems of O7(3), O7(3):2, Fi22, Fi22:2 and of S6(3) = PSp_6(3), S6(3):2, Co1 are computed from the
# permutation representations of the ATLAS of Group Representations (package AtlasRep, downloaded) and compared with the
# systems found by the classification (data/systems/r3c5.39817.g, r3c5.61011.g) by isomorphism of fusion systems.
# The essential subgroups of F_S(G) are taken from the complete list of proto-essential subgroups of S
# (ProtoEssentialSubgroups: S-class representatives, closed under Aut(S) and under the automorphism groups of
# proto-essential overgroups), not from the shorter default candidate list of GroupFusionSystem: a candidate is kept if it
# is fully normalized in G, 3-centric in G, and N_G(U)/U C_G(U) has a strongly 3-embedded subgroup.  Every F-class of
# essential subgroups contains a fully normalized member, which is S-conjugate to one of the representatives.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
LoadPackage( "atlasrep" );
SetUserPreference( "AtlasRep", "AtlasRepAccessRemoteFiles", true );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
OUT := FS_Repo( "order39/validation/known_realize/realize_co1.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );

GroupSystemComplete := function( G )
    local p, S, iso, Spc, pe, ess, auts, U, U0, N, iN, Nm, Um, K, pcU, gens, NS, pcS, autS, F, t, z, NZ;
    p := 3;
    t := Runtime();
    S := SylowSubgroup( G, p );
    Out( "  Sylow subgroup (", Runtime() - t, " ms)\n" );
    iso := IsomorphismPcGroup( S );
    Spc := Image( iso );
    pe := ProtoEssentialSubgroups( Spc );
    Out( "  ", Length( pe.sreps ), " proto-essential S-classes (", Runtime() - t, " ms)\n" );
    ess := []; auts := [];
    for U in pe.sreps do
        U0 := PreImage( iso, U );
        N := Normalizer( G, U0 );
        Out( "  candidate of order ", Size( U ), ": |N_G(U)| = ", Size( N ), " (", Runtime() - t, " ms)" );
        if FS_PPart( Size( N ), p ) <> Size( Normalizer( Spc, U ) ) then Out( ", not fully normalized\n" ); continue; fi;
        # the rest in a faithful permutation representation of N of smaller degree; C_G(U) <= N_G(U)
        iN := SmallerDegreePermutationRepresentation( N );
        Nm := Image( iN ); Um := Image( iN, U0 );
        Out( ", degree ", NrMovedPoints( Nm ) );
        K := Centralizer( Nm, Um );
        if FS_PPart( Size( K ), p ) <> Size( Centre( U0 ) ) then Out( ", not 3-centric\n" ); continue; fi;
        K := ClosureGroup( Um, K );
        if not FS_HasStronglyPEmbeddedSubgroupMod( Nm, K, p ) then Out( ", no strongly 3-embedded subgroup (", Runtime() - t, " ms)\n" ); continue; fi;
        Out( ", essential (", Runtime() - t, " ms)\n" );
        pcU := FS_PcgsOf( U );
        gens := GeneratorsOfGroup( N );
        Add( ess, U );
        Add( auts, List( gens, g -> GroupHomomorphismByImagesNC( U, U, pcU,
                 List( pcU, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) ) );
    od;
    # N_G(S) <= N_G(Z(S)); |Z(S)| = 3 here
    z := Centre( S );
    NZ := Normalizer( G, z );
    Out( "  |N_G(Z(S))| = ", Size( NZ ), " (", Runtime() - t, " ms)\n" );
    NS := Normalizer( NZ, S );
    Out( "  |N_G(S)| = ", Size( NS ), " (", Runtime() - t, " ms)\n" );
    pcS := FS_PcgsOf( Spc );
    autS := List( GeneratorsOfGroup( NS ), g -> GroupHomomorphismByImagesNC( Spc, Spc, pcS,
                List( pcS, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) );
    F := FusionSystem( Spc, autS, ess, auts );
    return rec( F := F, nprot := Length( pe.sreps ), ness := Length( ess ), time := Runtime() - t );
end;

Match := function( label, groups )
    local fam, idx, S0, stored, gr, G, r, iso, G1, ks, k, t;
    fam := FS39_ReadFamily( "r3c5", 0 );
    idx := Int( SplitString( label, "." )[2] );
    S0 := PcGroupCode( fam[idx].code, FS39_ORDER );
    Read( Concatenation( FS39_DIR, "/data/systems/", label, ".g" ) );
    stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
    Out( label, ": ", Length( stored ), " stored systems\n" );
    for k in [ 1 .. Length( stored ) ] do Out( "  #", k, ": ", FS38_DescLine( FS38_Describe( stored[k] ) ), "\n" ); od;
    for gr in groups do
        t := Runtime();
        G := AtlasGroup( gr[2], NrMovedPoints, gr[3] );
        if G = fail then Out( gr[1], ": no ATLAS group\n" ); continue; fi;
        Out( gr[1], " (", gr[2], " on ", NrMovedPoints( G ), " points, order ", Size( G ), ")\n" );
        r := GroupSystemComplete( G );
        Out( "  ", r.nprot, " S-classes of proto-essential subgroups, ", r.ness, " of them essential in F_S(G) (", r.time, " ms)\n" );
        Out( "  O_3(F) = 1: ", IsOpFTrivial( r.F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( r.F ), "; ", FS38_DescLine( FS38_Describe( r.F ) ), "\n" );
        iso := IsomorphismGroups( r.F!.S, S0 );
        if iso = fail then Out( "  S is NOT isomorphic to ", label, "\n" ); continue; fi;
        G1 := FS_TransportFusionSystem( r.F, iso );
        ks := Filtered( [ 1 .. Length( stored ) ], k -> FS_IsomorphismFusionSystemsSameS( G1, stored[k] ) <> fail );
        Out( "  isomorphic to the stored systems ", ks, " of ", label, " (", Runtime() - t, " ms in all)\n" );
    od;
end;

Match( "r3c5.61011", [ [ "Co1", "Co1", 98280 ] ] );
Out( "DONE\n" );
QUIT;
