# iso_s2.g (14 Dec 2026, 01:15 UTC): realizations of systems on S_2 = p9.119983, compared with the 13 stored systems
# by an explicit isomorphism (ANUPQ standard presentations) and FS_IsomorphismFusionSystemsSameS.
#  (a) H = (L x L) Y K for L = PSU_3(8), Y = <sigma> (sigma = (phi, phi^-1), the line [0,1,0,2] of overgroups_s2.g,
#      whose Sylow 3-subgroup is S_2) and the classes of subgroups K of D = <psi_1, psi_2, t> = D_8 with an element
#      inverting Y (constructions of overgroups_s2.g);
#  (b) G = (M x M)<sigma', t> for M = 3D4(2) (PrimitiveGroup(819,5)), sigma' = (tau, tau^-1), tau an outer
#      automorphism of order 3 (as in y81.g).
# overgroups_s2.g compares the description strings before the isomorphism test, and FS38_Describe lists the
# essential classes in an order that depends on the computation, so it misses matches; here the descriptions are
# compared with the essential classes sorted, and the isomorphism test decides.  The pq runs (about 3.4 GB each) wait
# until overgroups_s2.g (PID 14219) has ended.  Output validation/r5c3_psu8/iso_s2.out.
SizeScreen( [ 4096, 24 ] );
Read( "scripts/stage2.g" );
LoadPackage( "anupq", false );
SetInfoLevel( InfoFusionSystems, 0 );
OUT := "validation/r5c3_psu8/iso_s2.out"; PrintTo( OUT, "" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
CanonDesc := function( d )   # the essential classes of FS38_DescLine sorted
    local i, parts;
    i := PositionSublist( d, "essentials: " );
    if i = fail then return d; fi;
    parts := List( SplitString( d{[ i + 12 .. Length( d ) ]}, ";" ), NormalizedWhitespace );
    Sort( parts );
    return Concatenation( d{[ 1 .. i + 11 ]}, JoinStringsWithSeparator( parts, "; " ) );
end;
GroupSystemComplete := function( G, S, iso )   # iso: IsomorphismPcGroup( S ), so that F!.S = Image( iso )
    local p, Spc, pe, ess, auts, U, U0, N, K, pcU, NS, pcS, autS, F, t;
    p := 3; t := Runtime();
    Spc := Image( iso );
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
# an isomorphism G1 -> G2 of pc 3-groups from the ANUPQ standard presentations (fail if not isomorphic); tested on
# SmallGroup(729, n) against regular-representation copies (scratchpad test, 23:57 UTC 13 Dec)
SPHom := function( G )
    local isoFp, F, epi, SP, P, gens, imgs;
    isoFp := IsomorphismFpGroup( G ); F := Image( isoFp );
    epi := EpimorphismPqStandardPresentation( F : Prime := PrimePGroup( G ), ClassBound := PClassPGroup( G ) );
    SP := Range( epi );
    P := PcGroupFpGroup( SP );
    gens := GeneratorsOfGroup( G );
    imgs := List( gens, g -> MappedWord( UnderlyingElement( ImagesRepresentative( epi, ImagesRepresentative( isoFp, g ) ) ),
                                         FreeGeneratorsOfFpGroup( SP ), GeneratorsOfGroup( P ) ) );
    return rec( P := P, hom := GroupHomomorphismByImages( G, P, gens, imgs ),
                ext := [ Length( FreeGeneratorsOfFpGroup( SP ) ), List( RelatorsOfFpGroup( SP ), ExtRepOfObj ) ] );
end;
SPIsomorphismTo := function( G1, r2 )
    local r1, rho;
    if Size( G1 ) <> Size( r2.P ) then return fail; fi;
    r1 := SPHom( G1 );
    if r1.ext <> r2.ext then return fail; fi;
    if r1.hom = fail or r2.hom = fail or not IsBijective( r1.hom ) or not IsBijective( r2.hom ) then Error( "SPHom" ); fi;
    rho := GroupHomomorphismByImages( r1.P, r2.P, GeneratorsOfGroup( r1.P ), GeneratorsOfGroup( r2.P ) );
    return r1.hom * rho * InverseGeneralMapping( r2.hom );
end;
# L x L on two copies of the 513 isotropic points of GF(64)^3, and the outer automorphisms
U := GU( 3, 8 ); form := InvariantSesquilinearForm( U ).matrix; F64 := GF( 64 );
iso := Filtered( NormedRowVectors( F64^3 ), v -> IsZero( v * form * List( v, x -> x^8 ) ) );
iso := Set( List( iso, Immutable ) ); n := Length( iso );
permOf := function( fun, shift )
    return PermList( Concatenation( [ 1 .. shift ], List( iso, v -> shift + PositionSorted( iso, NormedRowVector( fun( v ) ) ) ),
                                    [ shift + n + 1 .. 2 * n ] ){[ 1 .. 2 * n ]} );
end;
mat := M -> ( v -> v * M );
pw := e -> ( v -> List( v, x -> x^e ) );
L1 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), 0 ) );
L2 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), n ) );
B := Group( Concatenation( L1, L2 ) );
Md := First( GeneratorsOfGroup( U ), M -> Order( DeterminantMat( M ) ) = 9 );
while Md = fail do Md := PseudoRandom( U ); if Order( DeterminantMat( Md ) ) <> 9 then Md := fail; fi; od;
delta := [ permOf( mat( Md ), 0 ), permOf( mat( Md ), n ) ];
phi := [ permOf( pw( 4 ), 0 ), permOf( pw( 4 ), n ) ];
psi := [ permOf( pw( 8 ), 0 ), permOf( pw( 8 ), n ) ];
t := PermList( Concatenation( [ n + 1 .. 2 * n ], [ 1 .. n ] ) );
A := ClosureGroup( B, Concatenation( delta, phi, psi, [ t ] ) );
Out( "|Aut(L x L) : L x L| = ", Size( A ) / Size( B ), " (expected 2 * 18^2 = 648)\n" );
# the lines of O = F_3^4 (coordinates a, b, c, d of delta_1^a phi_1^b delta_2^c phi_2^d) up to D
F3 := GF( 3 ); one := One( F3 );
Dmats := [ DiagonalMat( [ -1, 1, 1, 1 ] * one ), DiagonalMat( [ 1, 1, -1, 1 ] * one ),
           PermutationMat( (1,3)(2,4), 4, F3 ) ];
Dgens := [ psi[1], psi[2], t ];
Dgrp := Group( Dmats );
lines := Set( List( Filtered( F3^4, v -> not IsZero( v ) ), NormedRowVector ) );
orbs := Orbits( Dgrp, lines, function( v, g ) return NormedRowVector( v * g ); end );
Out( Length( lines ), " lines of O in ", Length( orbs ), " D-orbits\n" );
elt := v -> delta[1]^IntFFE( v[1] ) * phi[1]^IntFFE( v[2] ) * delta[2]^IntFFE( v[3] ) * phi[2]^IntFFE( v[4] );
hom := GroupHomomorphismByImages( Dgrp, Group( Dgens ), Dmats, Dgens );   # D_8 -> permutations (mod L x L)
v := [ 0, 1, 0, 2 ] * one;   # Y = <phi_1 phi_2^-1> = <sigma>
y := elt( v );
HY := ClosureGroup( B, y );
S := SylowSubgroup( HY, 3 );
isoS := IsomorphismPcGroup( S ); SpcU := Image( isoS );
stab := Stabilizer( Dgrp, v, function( w, g ) return NormedRowVector( w * g ); end );
Out( "(a) Y = [0,1,0,2]: |Stab_D(Y)| = ", Size( stab ), "\n" );
resU := [];
for K in List( ConjugacyClassesSubgroups( stab ), Representative ) do
    if not ForAny( AsList( K ), g -> v * g = -v ) then continue; fi;
    H := ClosureGroup( HY, List( GeneratorsOfGroup( K ), g -> ImagesRepresentative( hom, g ) ) );
    r := GroupSystemComplete( H, S, isoS );
    F := r.F;
    d := FS38_DescLine( FS38_Describe( F ) );
    Out( "  K = ", StructureDescription( K ), " ", List( GeneratorsOfGroup( K ), g -> List( g, r -> List( r, IntFFE ) ) ),
         " (|H : L x L| = ", Size( H ) / Size( B ), "): ", r.ness, " essential classes; saturated ", IsSaturated( F ),
         ", O_3(F) = 1 ", IsOpFTrivial( F ), ", O^3(F) = F ", IsPPerfectFusionSystem( F ), "\n    ", d, "\n" );
    Add( resU, rec( K := StructureDescription( K ), order := Size( H ) / Size( B ), F := F, d := d ) );
od;
Out( "(b) 3D4(2) x 3D4(2):\n" );
# (3D4(2) x 3D4(2))<sigma, t> on 2 x 819 points
A1 := PrimitiveGroup( 819, 6 ); L1 := PrimitiveGroup( 819, 5 );
Out( "|PrimitiveGroup(819,6) : PrimitiveGroup(819,5)| = ", Size( A1 ) / Size( L1 ), ", 819,5 normal: ", IsNormal( A1, L1 ), "\n" );
tau := First( GeneratorsOfGroup( A1 ), g -> not g in L1 );
tau := tau^( Order( tau ) / 3^PValuation( Order( tau ), 3 ) );   # its 3-part
Out( "tau of order ", Order( tau ), ", tau^3 in L: ", tau^3 in L1, "\n" );
n := 819;
sh := g -> PermList( Concatenation( [ 1 .. n ], List( [ 1 .. n ], i -> n + i^g ) ) );
B := Group( Concatenation( GeneratorsOfGroup( L1 ), List( GeneratorsOfGroup( L1 ), sh ) ) );
sigma := tau * sh( tau^-1 );
t := PermList( Concatenation( [ n + 1 .. 2 * n ], [ 1 .. n ] ) );
G := ClosureGroup( B, [ sigma, t ] );
Out( "|G : L x L| = ", Size( G ) / Size( B ), "\n" );
S := SylowSubgroup( G, 3 );
isoS := IsomorphismPcGroup( S ); Spc := Image( isoS );
rr := GroupSystemComplete( G, S, isoS );
SpcD := Spc; FD := rr.F; dD := FS38_DescLine( FS38_Describe( FD ) );
Out( "  F_S(G): ", rr.ness, " essential classes; saturated ", IsSaturated( FD ), ", O_3(F) = 1 ", IsOpFTrivial( FD ),
     ", O^3(F) = F ", IsPPerfectFusionSystem( FD ), "\n    ", dD, "\n" );
code119983 := 396404339464317693241067370986092901623816391433;
S0 := PcGroupCode( code119983, 3^9 );
Read( "data/systems/p9.119983.g" );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
storedDesc := List( stored, F -> CanonDesc( FS38_DescLine( FS38_Describe( F ) ) ) );
Out( "the 13 stored systems have pairwise different sorted descriptions: ", Length( Set( storedDesc ) ) = Length( storedDesc ), "\n" );
for x in resU do x.cand := Filtered( [ 1 .. Length( stored ) ], k -> storedDesc[k] = CanonDesc( x.d ) ); od;
candD := Filtered( [ 1 .. Length( stored ) ], k -> storedDesc[k] = CanonDesc( dD ) );
Out( "stored systems with the same sorted description: (a) ", List( resU, x -> [ x.K, x.cand ] ), "; (b) ", candD, "\n" );
while IsExistingFile( "/proc/14219/status" ) do Sleep( 60 ); od;   # overgroups_s2.g and its pq runs
Out( "pq runs start\n" );
SP0 := SPHom( S0 );
th := SPIsomorphismTo( SpcU, SP0 );
Out( "(a) Sylow 3-subgroup isomorphic to S_2 (ANUPQ standard presentations): ", th <> fail, "\n" );
if th <> fail then
    for x in resU do
        F1 := FS_TransportFusionSystem( x.F, th );
        x.match := Filtered( x.cand, k -> FS_IsomorphismFusionSystemsSameS( F1, stored[k] ) <> fail );
        Out( "  K = ", x.K, ": isomorphic to the stored system(s) ", x.match, "\n" );
    od;
fi;
th := SPIsomorphismTo( SpcD, SP0 );
Out( "(b) Sylow 3-subgroup isomorphic to S_2 (ANUPQ standard presentations): ", th <> fail, "\n" );
if th <> fail then
    F1 := FS_TransportFusionSystem( FD, th );
    Out( "  F_S(G) is isomorphic to the stored system(s) ", Filtered( candD, k -> FS_IsomorphismFusionSystemsSameS( F1, stored[k] ) <> fail ), "\n" );
fi;
Exec( "rm -f /tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/heavy.hold" );
Out( "DONE\n" );
QUIT;
