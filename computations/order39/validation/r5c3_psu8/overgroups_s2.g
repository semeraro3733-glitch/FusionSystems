# Which of the 13 systems on p9.119983 (= S_2) are fusion systems of extensions of L x L, L = PSU_3(8)?
# (14 December 2026, about 00:00 UTC.)
# Out(L) = <delta, phi> x <psi>... more precisely Out(L) = <phi> x (<delta> : <psi>) = 3 x S_3: delta diagonal (an
# element of GU_3(8) with determinant of order 9), phi: x -> x^4 and psi: x -> x^8 field automorphisms of GF(64).
# Out(L x L) = Out(L) wr 2 = O : D with O = <delta_1, phi_1, delta_2, phi_2> = 3^4 and D = <psi_1, psi_2, t> = D_8
# (t the interchange of the factors); psi_i inverts delta_i and centralizes phi_i.  Every 3-element of Out(L) wr 2
# lies in O, so for L x L <= H <= Aut(L x L) with |H : L x L|_3 = 3 the group Y = (H/(L x L)) cap O has order 3, is
# normal in X = H/(L x L), and X/Y embeds in D; since D is a 2-group acting coprimely on O/Y, X is conjugate (by
# an element of O, which fixes Y) to Y K for a subgroup K of D stabilizing Y.  So: for each line Y of O = F_3^4
# (one in each D-orbit) with Syl_3((L x L) Y) isomorphic to S_2, and each subgroup K of Stab_D(Y) (one in each
# conjugacy class) containing an element that inverts Y (O^3(F) = F needs H to have no quotient of order 3; the
# stored systems are those with O_3(F) = 1 and O^3(F) = F), compute F_S(H) for H = (L x L) Y K as in realize_s2.g and
# compare it with the stored systems (explicit isomorphism S -> p9.119983 from ANUPQ standard presentations).
#   run (from order39): gap -q -b -o 4g -l ";<repo>/gap" validation/r5c3_psu8/overgroups_s2.g
SizeScreen( [ 4096, 24 ] );
Read( "scripts/stage2.g" );
LoadPackage( "anupq", false );
OUT := "validation/r5c3_psu8/overgroups_s2.out"; PrintTo( OUT, "" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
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
# p9.119983 (2187#9107, line 1510 of validation/c3gen/res9x_2187_9107.txt) and its stored systems
code119983 := 396404339464317693241067370986092901623816391433;
S0 := PcGroupCode( code119983, 3^9 );
Read( "data/systems/p9.119983.g" );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
storedDesc := List( stored, F -> FS38_DescLine( FS38_Describe( F ) ) );
SP0 := SPHom( S0 );
Out( "stored systems on p9.119983: ", Length( stored ), "\n" );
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
# cheap invariants of a 3-group of order 3^9 before the ANUPQ test
Inv := P -> [ Size( P ), RankPGroup( P ), List( PCentralSeries( P, 3 ), Size ), List( LowerCentralSeries( P ), Size ),
              List( DerivedSeriesOfGroup( P ), Size ), Size( Centre( P ) ), AbelianInvariants( P ), Exponent( P ),
              AbelianInvariants( Centre( P ) ), Size( Agemo( P, 3 ) ) ];
inv0 := Inv( S0 );
results := [];
for orb in orbs do
    v := orb[1];
    y := elt( v );
    HY := ClosureGroup( B, y );
    S := SylowSubgroup( HY, 3 );
    isoS := IsomorphismPcGroup( S ); Spc := Image( isoS );
    if Inv( Spc ) <> inv0 then
        th := fail;
        Out( "Y = ", List( v, IntFFE ), " (orbit length ", Length( orb ), "): Sylow not isomorphic to S_2 (invariants)\n" );
        continue;
    fi;
    th := SPIsomorphismTo( Spc, SP0 );
    Out( "Y = ", List( v, IntFFE ), " (orbit length ", Length( orb ), "): invariants of S_2; Sylow isomorphic to S_2 (ANUPQ): ", th <> fail, "\n" );
    if th = fail then continue; fi;
    stab := Stabilizer( Dgrp, v, function( w, g ) return NormedRowVector( w * g ); end );
    for K in List( ConjugacyClassesSubgroups( stab ), Representative ) do
        # some element of K must invert Y (otherwise H has a quotient of order 3 and O^3(F) <> F)
        if not ForAny( AsList( K ), g -> NormedRowVector( v * g ) = v and v * g = -v ) then
            Out( "  K = ", StructureDescription( K ), " ", List( GeneratorsOfGroup( K ), g -> List( g, r -> List( r, IntFFE ) ) ),
                 ": no element inverts Y, skipped\n" );
            continue;
        fi;
        H := ClosureGroup( HY, List( GeneratorsOfGroup( K ), g -> ImagesRepresentative( hom, g ) ) );
        r := GroupSystemComplete( H, S, isoS );
        F := r.F;
        sat := IsSaturated( F ); o3 := IsOpFTrivial( F ); pp := IsPPerfectFusionSystem( F );
        d := FS38_DescLine( FS38_Describe( F ) );
        Out( "  K = ", StructureDescription( K ), " (H/(L x L) of order ", Size( H ) / Size( B ), "): ", r.nprot,
             " proto-essential classes, ", r.ness, " essential (", r.time, " ms); saturated ", sat, ", O_3(F) = 1 ", o3,
             ", O^3(F) = F ", pp, "\n    ", d, "\n" );
        if o3 and pp then
            F1 := FS_TransportFusionSystem( F, th );   # F!.S = Spc, th: Spc -> S0
            m := Filtered( [ 1 .. Length( stored ) ], k -> storedDesc[k] = d and FS_IsomorphismFusionSystemsSameS( F1, stored[k] ) <> fail );
            Out( "    isomorphic to the stored systems ", m, "\n" );
            Add( results, rec( Y := List( v, IntFFE ), K := StructureDescription( K ), order := Size( H ) / Size( B ), match := m ) );
        fi;
    od;
od;
Out( "summary: ", results, "\nDONE\n" );
QUIT;
