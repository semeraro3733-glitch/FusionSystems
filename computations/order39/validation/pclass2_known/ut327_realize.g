# The two systems on known.3 = UT_3(27) = Syl_3(PSL_3(27)) (30 November 2026): the fusion systems of PSL_3(27) and of
# PSL_3(27):2 (graph automorphism), computed on the 757 points and 757 lines of PG(2,27) (as for PSL_3(9) in
# ut39_realize.g), with all proto-essential subgroups as candidates (as in ../known_realize/realize.g), and matched with
# the stored systems (data/systems/known.3.g).  gcd(3, 27 - 1) = 1, so PSL_3(27) = PGL_3(27); the field automorphism has
# order 3 and is not used (it would enlarge the Sylow subgroup).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
OUT := FS_Repo( "order39/validation/pclass2_known/ut327_realize.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );
GroupSystemComplete := function( G )
    local p, S, iso, Spc, pe, ess, auts, U, U0, N, K, pcU, gens, NS, pcS, autS, F, t;
    p := 3; t := Runtime();
    S := SylowSubgroup( G, p );
    iso := IsomorphismPcGroup( S ); Spc := Image( iso );
    pe := ProtoEssentialSubgroups( Spc );
    ess := []; auts := [];
    for U in pe.sreps do
        U0 := PreImage( iso, U );
        N := Normalizer( G, U0 );
        if FS_PPart( Size( N ), p ) <> Size( Normalizer( Spc, U ) ) then continue; fi;
        K := Centralizer( N, U0 );
        if FS_PPart( Size( K ), p ) <> Size( Centre( U0 ) ) then continue; fi;
        K := ClosureGroup( U0, K );
        if not FS_HasStronglyPEmbeddedSubgroupMod( N, K, p ) then continue; fi;
        pcU := FS_PcgsOf( U );
        Add( ess, U );
        Add( auts, List( GeneratorsOfGroup( N ), g -> GroupHomomorphismByImagesNC( U, U, pcU,
                 List( pcU, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) ) );
    od;
    NS := Normalizer( G, S );
    pcS := FS_PcgsOf( Spc );
    autS := List( GeneratorsOfGroup( NS ), g -> GroupHomomorphismByImagesNC( Spc, Spc, pcS,
                List( pcS, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) );
    F := FusionSystem( Spc, autS, ess, auts );
    return rec( F := F, nprot := Length( pe.sreps ), ness := Length( ess ), time := Runtime() - t );
end;
S0 := FS39_Group( "known", 0, 3 );
Read( Concatenation( FS39_DIR, "/data/systems/known.3.g" ) );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
Out( "known.3 = UT_3(27): ", Length( stored ), " stored systems\n" );
for k in [ 1 .. Length( stored ) ] do Out( "  #", k, ": ", FS38_DescLine( FS38_Describe( stored[k] ) ), "\n" ); od;
q := 27; Fq := GF( q );
pts := Set( List( Filtered( Elements( Fq^3 ), v -> not IsZero( v ) ), NormedRowVector ) );
n := Length( pts );
permOf := function( g )
    local gi;
    gi := TransposedMat( g )^-1;
    return PermList( Concatenation( List( pts, v -> Position( pts, NormedRowVector( v * g ) ) ),
                                    List( pts, w -> n + Position( pts, NormedRowVector( w * gi ) ) ) ) );
end;
L := Group( List( GeneratorsOfGroup( SL( 3, q ) ), permOf ) );
graph := PermList( Concatenation( List( [ 1 .. n ], i -> n + i ), [ 1 .. n ] ) );
Out( "PSL_3(27) on ", NrMovedPoints( L ), " points, order ", Size( L ), "; the graph automorphism normalizes it: ",
     ForAll( GeneratorsOfGroup( L ), g -> g^graph in L ), "\n" );
iso0 := fail;
for pr in [ [ "PSL_3(27)", [] ], [ "PSL_3(27):2 (graph)", [ graph ] ] ] do
    G := ClosureGroup( L, pr[2] );
    r := GroupSystemComplete( G );
    Out( pr[1], " (order ", Size( G ), "): ", r.nprot, " S-classes of proto-essential subgroups, ", r.ness, " essential (", r.time, " ms)\n" );
    Out( "  O_3(F) = 1: ", IsOpFTrivial( r.F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( r.F ), "; ", FS38_DescLine( FS38_Describe( r.F ) ), "\n" );
    # (IsomorphismGroups between the two pc presentations of UT_3(27) took more than 20 minutes and 4 GB, ut327_realize_try1.out;
    # the identification is by the invariants: the classification gives exactly two systems on UT_3(27), with |Out_F(S)| = 676
    # and 1352, and F_S(G) is saturated with O_3 = 1 and O^3 = F, so it is the stored system with the same |Out_F(S)|)
    Out( "  stored systems with the same |Out_F(S)| and the same description: ",
         Filtered( [ 1 .. Length( stored ) ], k -> OutFSOrder( stored[k] ) = OutFSOrder( r.F ) and
                   FS38_DescLine( FS38_Describe( stored[k] ) ) = FS38_DescLine( FS38_Describe( r.F ) ) ), " of known.3\n" );
od;
Out( "DONE\n" );
QUIT;
