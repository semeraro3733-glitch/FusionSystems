# Realizations of the systems on r3c4.116444 and r3c4.124374 (1 December 2026).  Candidates: G = (L x L).<(d,d)>.H with
# L = PSL_3(19) (3^2 || 19 - 1), d a diagonal automorphism of order 3 (an element of PGL_3(19) outside PSL_3(19)),
# g the graph automorphism, t the interchange of the two factors, and H one of <(g,g)>, <(g,g)t>, <(g,g),t>, so that
# O^3(G) = G.  The Sylow 3-subgroup is (Y x Y).3, Y = SmallGroup(81,9) = Syl_3(PSL_3(19)).  PGL_3(19):<g> acts on the 381
# points and 381 lines of PG(2,19); G on two copies (1524 points).  The fusion systems are computed with all
# proto-essential subgroups as candidates (as in ../known_realize/realize.g) and matched with the stored systems.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
LoadPackage( "anupq", false );
OUT := FS_Repo( "order39/validation/r3c4_systems/realize.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );
GroupSystemComplete := function( G )
    local p, S, iso, Spc, pe, ess, auts, U, U0, N, K, pcU, NS, pcS, autS, F, t;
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
code := function( label )
    return Int( SplitString( SplitString( StringFile( Concatenation( FS39_DIR, "/work/recompute/", label, "_codes.txt" ) ), "\n" )[1], ";" )[5] );
end;
targets := [];
for label in [ "r3c4.116444", "r3c4.124374" ] do
    S0 := PcGroupCode( code( label ), 3^9 );
    Read( Concatenation( FS39_DIR, "/data/systems/", label, ".g" ) );
    Add( targets, rec( label := label, S := S0, stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) ) ) );
od;
q := 19; Fq := GF( q ); els := AsList( Fq );
pts := Concatenation( Concatenation( List( els, a -> List( els, b -> [ One( Fq ), a, b ] ) ) ), List( els, a -> [ Zero( Fq ), One( Fq ), a ] ), [ [ Zero( Fq ), Zero( Fq ), One( Fq ) ] ] );
pts := Set( List( pts, Immutable ) );
n := Length( pts );
pos := function( v ) return PositionSorted( pts, NormedRowVector( v ) ); end;
permOf := function( g, shift )
    local gi;
    gi := TransposedMat( g )^-1;
    return PermList( Concatenation( [ 1 .. shift ], List( pts, v -> shift + pos( v * g ) ), List( pts, w -> shift + n + pos( w * gi ) ) ) );
end;
z := PrimitiveRoot( Fq );
dmat := DiagonalMat( [ z, One( Fq ), One( Fq ) ] );
L1 := List( GeneratorsOfGroup( SL( 3, q ) ), g -> permOf( g, 0 ) );
L2 := List( GeneratorsOfGroup( SL( 3, q ) ), g -> permOf( g, 2 * n ) );
dd := permOf( dmat, 0 ) * permOf( dmat, 2 * n );
g1 := PermList( Concatenation( List( [ 1 .. n ], i -> n + i ), [ 1 .. n ] ) );
g2 := PermList( Concatenation( [ 1 .. 2 * n ], List( [ 1 .. n ], i -> 3 * n + i ), List( [ 1 .. n ], i -> 2 * n + i ) ) );
t := PermList( Concatenation( List( [ 1 .. 2 * n ], i -> 2 * n + i ), [ 1 .. 2 * n ] ) );
B := Group( Concatenation( L1, L2 ) );
Out( "PSL_3(19)^2 on ", NrMovedPoints( B ), " points, order ", Size( B ), "\n" );
for pr in [ [ "(L x L).<(d,d)>.<(g,g)>", [ dd, g1 * g2 ] ], [ "(L x L).<(d,d)>.<(g,g)t>", [ dd, g1 * g2 * t ] ], [ "(L x L).<(d,d)>.<(g,g),t>", [ dd, g1 * g2, t ] ] ] do
    G := ClosureGroup( B, pr[2] );
    Out( pr[1], ": order ", Size( G ), " = |PSL_3(19)|^2 * ", Size( G ) / Size( B ), "\n" );
    r := GroupSystemComplete( G );
    Out( "  ", r.nprot, " S-classes of proto-essential subgroups, ", r.ness, " essential (", r.time, " ms); O_3(F) = 1: ", IsOpFTrivial( r.F ), ", O^3(F) = F: ",
         IsPPerfectFusionSystem( r.F ), "\n  ", FS38_DescLine( FS38_Describe( r.F ) ), "\n" );
    for tg in targets do
        if not IsIsomorphicPGroup( r.F!.S, tg.S ) then Out( "  S is not ", tg.label, "\n" ); continue; fi;
        iso := IsomorphismGroups( r.F!.S, tg.S );
        G1 := FS_TransportFusionSystem( r.F, iso );
        Out( "  S = ", tg.label, "; isomorphic to the stored systems ", Filtered( [ 1 .. Length( tg.stored ) ], k -> FS_IsomorphismFusionSystemsSameS( G1, tg.stored[k] ) <> fail ), "\n" );
    od;
od;
Out( "DONE\n" );
QUIT;
