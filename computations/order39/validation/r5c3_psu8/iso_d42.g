# iso_d42.g (14 Dec 2026): G = (L x L)<sigma, t> for L = 3D4(2) (PrimitiveGroup(819,5)), sigma = (tau, tau^-1) with
# tau an outer automorphism of order 3, t the interchange (as in y81.g).  Computes F_S(G), then (after
# overgroups_s2.g, PID 14219, has ended: one pq at a time) an explicit isomorphism S -> S_2 = p9.119983 from the
# ANUPQ standard presentations (SPHom / SPIsomorphismTo of overgroups_s2.g), transports F_S(G) by it and compares
# with the 13 stored systems by FS_IsomorphismFusionSystemsSameS.  Output validation/r5c3_psu8/iso_d42.out.
Read( "scripts/stage2.g" );
SetInfoLevel( InfoFusionSystems, 0 );
OUTF := "validation/r5c3_psu8/iso_d42.out";
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUTF ], arg ) ); end;
PrintTo( OUTF, "" );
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
Inv := P -> [ Size( P ), RankPGroup( P ), List( PCentralSeries( P, 3 ), Size ), List( LowerCentralSeries( P ), Size ),
              List( DerivedSeriesOfGroup( P ), Size ), Size( Centre( P ) ), AbelianInvariants( P ), Exponent( P ),
              AbelianInvariants( Centre( P ) ), Size( Agemo( P, 3 ) ) ];
S0 := PcGroupCode( 396404339464317693241067370986092901623816391433, 3^9 );
isoS := IsomorphismPcGroup( S ); Spc := Image( isoS );
Out( "invariants of Syl_3(G): ", Inv( Spc ), "\ninvariants of S_2:      ", Inv( S0 ), "\nequal: ", Inv( Spc ) = Inv( S0 ), "\n" );
rr := GroupSystemComplete( G, S, isoS );
F := rr.F;
d := FS38_DescLine( FS38_Describe( F ) );
Out( "F_S(G): ", rr.nprot, " proto-essential classes, ", rr.ness, " essential (", rr.time, " ms); saturated ", IsSaturated( F ),
     ", O_3 = 1 ", IsOpFTrivial( F ), ", O^3 = F ", IsPPerfectFusionSystem( F ), "\n   ", d, "\n" );
code119983 := 396404339464317693241067370986092901623816391433;
S0 := PcGroupCode( code119983, 3^9 );
Read( "data/systems/p9.119983.g" );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
storedDesc := List( stored, F -> FS38_DescLine( FS38_Describe( F ) ) );
Out( "stored systems with this description: ", Filtered( [ 1 .. Length( storedDesc ) ], k -> storedDesc[k] = d ), "\n" );
while IsExistingFile( "/proc/14219/status" ) do Sleep( 60 ); od;   # overgroups_s2.g and its pq runs
Out( "pq runs start ", StringTime( Runtime() ), " (runtime)\n" );
SP0 := SPHom( S0 );
th := SPIsomorphismTo( Spc, SP0 );
Out( "Sylow 3-subgroup isomorphic to S_2 (ANUPQ standard presentations): ", th <> fail, "\n" );
if th <> fail then
    F1 := FS_TransportFusionSystem( F, th );   # F!.S = Spc, th: Spc -> S0
    m := Filtered( [ 1 .. Length( stored ) ], k -> storedDesc[k] = d and FS_IsomorphismFusionSystemsSameS( F1, stored[k] ) <> fail );
    Out( "F_S(G) transported to p9.119983 is isomorphic to the stored system(s) ", m, "\n" );
fi;
Exec( "rm -f /tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/heavy.hold" );
Out( "DONE\n" );
QUIT;
