# A realization of the fusion system on r3c4.124374: G = (L x L).<sigma>.<t> with L = PSU_3(8) (3^2 || 8 + 1),
# sigma = (phi delta, phi^-1 delta^-1), phi the field automorphism x -> x^4 of GF(64) (order 3), delta = diag(1,beta,1)
# (beta of order 9; a diagonal automorphism of order 3 modulo PSU_3(8)), t the interchange of the two factors.
# G acts on two copies of the 513 isotropic points.  Fusion system computed with all proto-essential subgroups as
# candidates (as in order39/validation/r3c4_systems/realize.g) and compared with the stored system.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
LoadPackage( "anupq", false );
OUT := "realize_field_psl64.out"; PrintTo( OUT, "" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
GroupSystemComplete := function( G, S )
    local p, iso, Spc, pe, ess, auts, U, U0, N, K, pcU, NS, pcS, autS, F, t;
    p := 3; t := Runtime();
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
code124374 := 26786984046675549817127557133730070943631723090530747057866296000047078268601253657;
S0 := PcGroupCode( code124374, 3^9 );
Read( FS_Repo( "order39/data/systems/r3c4.124374.g" ) );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
Out( "stored systems on r3c4.124374: ", Length( stored ), "; saturated: ", List( stored, IsSaturated ), "\n" );
q := 64; Fq := GF( q ); els := AsList( Fq );
iso := Concatenation( Concatenation( List( els, x -> List( els, y -> [ One( Fq ), x, y ] ) ) ),
                      List( els, x -> [ Zero( Fq ), One( Fq ), x ] ), [ [ Zero( Fq ), Zero( Fq ), One( Fq ) ] ] );
iso := Set( List( iso, Immutable ) ); n := Length( iso );
permOf := function( fun, shift )
    return PermList( Concatenation( [ 1 .. shift ], List( iso, v -> shift + PositionSorted( iso, NormedRowVector( fun( v ) ) ) ),
                                    [ shift + n + 1 .. 2 * n ] ){[ 1 .. 2 * n ]} );
end;
mat := M -> ( v -> v * M );
frob := v -> List( v, x -> x^4 );
mu := PrimitiveRoot( Fq )^7; dU := DiagonalMat( [ mu, One( Fq ), One( Fq ) ] );
fdmap := function( a, i ) return function( v ) local w, k; w := v; for k in [ 1 .. a ] do w := frob( w ); od; return w * dU^i; end; end;
L1 := List( GeneratorsOfGroup( SL( 3, q ) ), M -> permOf( mat( M ), 0 ) );
L2 := List( GeneratorsOfGroup( SL( 3, q ) ), M -> permOf( mat( M ), n ) );
B := Group( Concatenation( L1, L2 ) );
sigma := permOf( fdmap( 1, 1 ), 0 ) * permOf( fdmap( 2, 2 ), n );
t := PermList( Concatenation( [ n + 1 .. 2 * n ], [ 1 .. n ] ) );
G := ClosureGroup( B, [ sigma, t ] );
Out( "G = (PSL_3(64) x PSL_3(64)).<sigma>.<t> on ", NrMovedPoints( G ), " points: |G : PSL_3(64)^2| = ", Size( G ) / Size( B ),
     ", |G| = ", Size( G ), "\n" );
Out( "G/(L x L) = ", StructureDescription( Image( NaturalHomomorphismByNormalSubgroup( G, B ) ) ), " (L x L perfect, so O^3(G) = G iff G/(L x L) has no quotient of order 3)\n" );
S := SylowSubgroup( G, 3 );
Out( "|S| = 3^", LogInt( Size( S ), 3 ), "\n" );
r := GroupSystemComplete( G, S );
F := r.F;
Out( r.nprot, " S-classes of proto-essential subgroups, ", r.ness, " essential (", r.time, " ms)\n" );
Out( "saturated: ", IsSaturated( F ), "; O_3(F) = 1: ", IsOpFTrivial( F ), "; O^3(F) = F: ", IsPPerfectFusionSystem( F ), "\n" );
Out( FS38_DescLine( FS38_Describe( F ) ), "\n" );
Out( "S isomorphic to r3c4.124374: ", IsIsomorphicPGroup( F!.S, S0 ), "\n" );
isoS := IsomorphismGroups( F!.S, S0 );
F1 := FS_TransportFusionSystem( F, isoS );
Out( "isomorphic to the stored systems: ", Filtered( [ 1 .. Length( stored ) ], k -> FS_IsomorphismFusionSystemsSameS( F1, stored[k] ) <> fail ), "\n" );
Out( "DONE\n" );
