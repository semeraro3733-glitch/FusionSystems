# y81.g (14 Dec 2026): the saturated fusion systems on Y = SmallGroup(81,9) (Sylow 3-subgroup of PSL_3(19)) with
# O_3 = 1 = O^3, matched with those of PSL_3(19), PSU_3(8) and 3D4(2) (PrimitiveGroup(819,5)); then the group
# G = (L x L)<sigma,t> for L = 3D4(2), sigma = (tau, tau^-1) with tau an outer automorphism of order 3 (Aut(L) =
# PrimitiveGroup(819,6)) and t the interchange: is its Sylow 3-subgroup S_2 = p9.119983 by the invariants, and what
# is its fusion system (description, to compare with the 13 stored systems)?  Output validation/r5c3_psu8/y81.out.
Read( "scripts/stage2.g" );
SetInfoLevel( InfoFusionSystems, 0 );
OUTF := "validation/r5c3_psu8/y81.out";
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
Y := SmallGroup( 81, 9 );
LY := AllFusionSystems( Y );
Out( Length( LY ), " fusion systems on SmallGroup(81,9) with O_3 = 1 = O^3\n" );
LYd := List( LY, F -> FS38_DescLine( FS38_Describe( F ) ) );
for i in [ 1 .. Length( LY ) ] do Out( "Y", i, ": ", LYd[i], "\n" ); od;
refs := [ [ "PSL3(19)", PSL( 3, 19 ) ], [ "PSU3(8)", PSU( 3, 8 ) ], [ "3D4(2)", PrimitiveGroup( 819, 5 ) ] ];
for r in refs do
    Sr := SylowSubgroup( r[2], 3 );
    Out( r[1], ": |G| = ", Size( r[2] ), ", Sylow = SmallGroup", IdGroup( Sr ), "\n" );
    if IdGroup( Sr ) <> [ 81, 9 ] then continue; fi;
    isoS := IsomorphismPcGroup( Sr );
    rr := GroupSystemComplete( r[2], Sr, isoS );
    F := rr.F;
    d := FS38_DescLine( FS38_Describe( F ) );
    Out( "   ", d, "; saturated ", IsSaturated( F ), ", O_3 = 1 ", IsOpFTrivial( F ), ", O^3 = F ", IsPPerfectFusionSystem( F ), "\n" );
    th := IsomorphismGroups( Image( isoS ), Y );
    F1 := FS_TransportFusionSystem( F, th );
    Out( "   = Y", Filtered( [ 1 .. Length( LY ) ], k -> LYd[k] = d and FS_IsomorphismFusionSystemsSameS( F1, LY[k] ) <> fail ), "\n" );
od;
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
Read( "data/systems/p9.119983.g" );
storedDesc := List( FS39_SYSTEMS, r -> r.desc );
Out( "stored systems with this description: ", Filtered( [ 1 .. Length( storedDesc ) ], k -> storedDesc[k] = d ), "\n" );
Out( "DONE\n" );
QUIT;
