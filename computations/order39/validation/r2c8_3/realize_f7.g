# r2c8.3: F7 = F_S(PGL_3(q):<tau>) for q = 163 (3^4 || q - 1), tau the graph automorphism (1 December 2026).  The group
# acts on the 26733 points and 26733 lines of PG(2,163); the fusion system is computed with all proto-essential
# subgroups as candidates (as in ../known_realize/realize_co1.g, with smaller faithful representations of the
# normalizers) and matched with the seven stored systems (data/systems/r2c8.3.g).  Also F_S(PGL_3(q)) itself, for
# comparison (it has O^3(F) of index 3, so it is not among the seven).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
OUT := FS_Repo( "order39/validation/r2c8_3/realize_f7.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );
GroupSystemComplete := function( G )
    local p, S, iso, Spc, pe, ess, auts, U, U0, N, iN, Nm, Um, K, pcU, NS, pcS, autS, F, t;
    p := 3; t := Runtime();
    S := SylowSubgroup( G, p );
    iso := IsomorphismPcGroup( S ); Spc := Image( iso );
    pe := ProtoEssentialSubgroups( Spc );
    Out( "  ", Length( pe.sreps ), " proto-essential S-classes (", Runtime() - t, " ms)\n" );
    ess := []; auts := [];
    for U in pe.sreps do
        U0 := PreImage( iso, U );
        N := Normalizer( G, U0 );
        Out( "  candidate of order ", Size( U ), ": |N_G(U)| = ", Size( N ) );
        if FS_PPart( Size( N ), p ) <> Size( Normalizer( Spc, U ) ) then Out( ", not fully normalized\n" ); continue; fi;
        iN := SmallerDegreePermutationRepresentation( N );
        Nm := Image( iN ); Um := Image( iN, U0 );
        K := Centralizer( Nm, Um );
        if FS_PPart( Size( K ), p ) <> Size( Centre( U0 ) ) then Out( ", not 3-centric\n" ); continue; fi;
        K := ClosureGroup( Um, K );
        if not FS_HasStronglyPEmbeddedSubgroupMod( Nm, K, p ) then Out( ", no strongly 3-embedded subgroup\n" ); continue; fi;
        Out( ", essential (", Runtime() - t, " ms)\n" );
        pcU := FS_PcgsOf( U );
        Add( ess, U );
        Add( auts, List( GeneratorsOfGroup( N ), g -> GroupHomomorphismByImagesNC( U, U, pcU,
                 List( pcU, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) ) );
    od;
    NS := Normalizer( Normalizer( G, Centre( S ) ), S );
    pcS := FS_PcgsOf( Spc );
    autS := List( GeneratorsOfGroup( NS ), g -> GroupHomomorphismByImagesNC( Spc, Spc, pcS,
                List( pcS, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) );
    F := FusionSystem( Spc, autS, ess, auts );
    return rec( F := F, nprot := Length( pe.sreps ), ness := Length( ess ), time := Runtime() - t );
end;
S0 := FS39_Group( 2, 8, 3 );
Read( Concatenation( FS39_DIR, "/data/systems/r2c8.3.g" ) );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
Out( "r2c8.3: ", Length( stored ), " stored systems\n" );
for k in [ 1 .. Length( stored ) ] do Out( "  F", k, ": ", FS38_DescLine( FS38_Describe( stored[k] ) ), "\n" ); od;
q := 163; Fq := GF( q );
# the normed vectors [1,a,b], [0,1,a], [0,0,1] (first non-zero entry 1), without listing all of GF(163)^3
els := AsList( Fq );
pts := Concatenation( Concatenation( List( els, a -> List( els, b -> [ One( Fq ), a, b ] ) ) ), List( els, a -> [ Zero( Fq ), One( Fq ), a ] ), [ [ Zero( Fq ), Zero( Fq ), One( Fq ) ] ] );
pts := Set( List( pts, Immutable ) );
if Length( pts ) <> q^2 + q + 1 or not ForAll( pts, IsRowVector ) then Error( "points" ); fi;
n := Length( pts );
pos := function( v ) return PositionSorted( pts, NormedRowVector( v ) ); end;
permOf := function( g )
    local gi;
    gi := TransposedMat( g )^-1;
    return PermList( Concatenation( List( pts, v -> pos( v * g ) ), List( pts, w -> n + pos( w * gi ) ) ) );
end;
P := Group( List( GeneratorsOfGroup( GL( 3, q ) ), permOf ) );
tau := PermList( Concatenation( List( [ 1 .. n ], i -> n + i ), [ 1 .. n ] ) );
Out( "PGL_3(163) on ", NrMovedPoints( P ), " points, order ", Size( P ), "\n" );
for pr in [ [ "PGL_3(163):<tau>", ClosureGroup( P, tau ) ], [ "PGL_3(163)", P ] ] do
    G := pr[2];
    Out( pr[1], " (order ", Size( G ), ")\n" );
    r := GroupSystemComplete( G );
    Out( "  ", r.ness, " essential classes; O_3(F) = 1: ", IsOpFTrivial( r.F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( r.F ), "; ",
         FS38_DescLine( FS38_Describe( r.F ) ), " (", r.time, " ms)\n" );
    iso := IsomorphismGroups( r.F!.S, S0 );
    if iso = fail then Out( "  S is NOT isomorphic to r2c8.3\n" ); continue; fi;
    G1 := FS_TransportFusionSystem( r.F, iso );
    Out( "  isomorphic to the stored systems ", Filtered( [ 1 .. Length( stored ) ], k -> FS_IsomorphismFusionSystemsSameS( G1, stored[k] ) <> fail ), "\n" );
od;
Out( "DONE\n" );
QUIT;
