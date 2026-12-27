# Is the fusion system of G = (L x L)<sigma, t> on S_2 one of the 13 systems that Stage 2 found on p9.119983?
# (13 December 2026, 23:45 UTC.)  L = PSU_3(8) acting on its 513 isotropic points, G on two copies of them:
# sigma = (phi, phi^-1) with phi the field automorphism x -> x^4 of GF(64) (order 3), t the interchange of the two
# factors, as in validation/r3c4_systems/realize_field_only_psu8.g (which found F_S(G) saturated with O_3(F) = 1,
# O^3(F) = F and the description of system 1 below).  Here: F_S(G) again (all proto-essential subgroups of S as
# candidates, kept when they are essential in G), then S is mapped onto p9.119983 (code from work/p9/u184_codes.txt
# or data/stage1a/p9/u184_codes.txt) and F_S(G) is compared with each stored system of data/systems/p9.119983.g by
# FS_IsomorphismFusionSystemsSameS.
#   run (from order39): gap -q -b -o 4g -l ";<repo>/gap" validation/r5c3_psu8/realize_s2.g
SizeScreen( [ 4096, 24 ] );
Read( "scripts/stage2.g" );
LoadPackage( "anupq", false );
OUT := "validation/r5c3_psu8/realize_s2.out"; PrintTo( OUT, "" );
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
# p9.119983 (2187#9107, line 1510 of validation/c3gen/res9x_2187_9107.txt)
code119983 := 396404339464317693241067370986092901623816391433;
S0 := PcGroupCode( code119983, 3^9 );
Read( "data/systems/p9.119983.g" );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
Out( "stored systems on p9.119983: ", Length( stored ), "\n" );
U := GU( 3, 8 ); form := InvariantSesquilinearForm( U ).matrix; F2 := GF( 64 );
iso := Filtered( NormedRowVectors( F2^3 ), v -> IsZero( v * form * List( v, x -> x^8 ) ) );
iso := Set( List( iso, Immutable ) ); n := Length( iso );
permOf := function( fun, shift )
    return PermList( Concatenation( [ 1 .. shift ], List( iso, v -> shift + PositionSorted( iso, NormedRowVector( fun( v ) ) ) ),
                                    [ shift + n + 1 .. 2 * n ] ){[ 1 .. 2 * n ]} );
end;
mat := M -> ( v -> v * M );
frob := v -> List( v, x -> x^4 );
fmap := function( a ) return function( v ) local w, k; w := v; for k in [ 1 .. a ] do w := frob( w ); od; return w; end; end;
L1 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), 0 ) );
L2 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), n ) );
B := Group( Concatenation( L1, L2 ) );
sigma := permOf( fmap( 1 ), 0 ) * permOf( fmap( 2 ), n );
t := PermList( Concatenation( [ n + 1 .. 2 * n ], [ 1 .. n ] ) );
G := ClosureGroup( B, [ sigma, t ] );
Out( "G = (PSU_3(8) x PSU_3(8))<sigma, t> on ", NrMovedPoints( G ), " points: |G : L x L| = ", Size( G ) / Size( B ),
     ", G/(L x L) = ", StructureDescription( Image( NaturalHomomorphismByNormalSubgroup( G, B ) ) ), "\n" );
S := SylowSubgroup( G, 3 );
r := GroupSystemComplete( G, S );
F := r.F;
Out( r.nprot, " S-classes of proto-essential subgroups, ", r.ness, " essential (", r.time, " ms)\n" );
Out( "saturated: ", IsSaturated( F ), "; O_3(F) = 1: ", IsOpFTrivial( F ), "; O^3(F) = F: ", IsPPerfectFusionSystem( F ), "\n" );
Out( FS38_DescLine( FS38_Describe( F ) ), "\n" );
Out( "S isomorphic to p9.119983: ", IsIsomorphicPGroup( F!.S, S0 ), "\n" );
isoS := IsomorphismGroups( F!.S, S0 );
F1 := FS_TransportFusionSystem( F, isoS );
Out( "isomorphic to the stored systems: ", Filtered( [ 1 .. Length( stored ) ], k -> FS_IsomorphismFusionSystemsSameS( F1, stored[k] ) <> fail ), "\n" );
Out( "DONE\n" );
QUIT;
