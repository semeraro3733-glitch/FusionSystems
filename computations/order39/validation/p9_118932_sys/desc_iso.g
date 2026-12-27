# desc_iso.g (14 December 2026): the descriptions of the 22 systems of p9.118932 from seed 1 (data/systems/p9.118932.g)
# and seed 2 (systems_118932_seed2.g, rerun.g) agree as multisets except for one string: the StructureDescription of
# Out_F(E) (order 1536) for the essential subgroup of order 3^8 with |Z(E)| = 243 in one system with |Out_F(S)| = 32.
# StructureDescription is not an isomorphism invariant string; this checks that the two groups Out_F(E) are isomorphic.
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
d1 := "C2 x C2 x (((((C2 x C2 x C2 x C2) : C2) : C2) : C3) : C2)";
d2 := "C2 x C2 x (((((C2 x C2 x C2) : (C2 x C2)) : C3) : C2) : C2)";
Read( FS39_Path( "data/systems/p9.118932.g" ) );
SYS1 := FS39_SYSTEMS;
Read( FS39_Path( "validation/p9_118932_sys/systems_118932_seed2.g" ) );
SYS2 := P9_SYSTEMS;
S := PcGroupCode( P9_CODE, 3^9 );
OutE := function( r )
    local pcgsS, el, res, e, gens, E, auts, inn, A, nice, hom;
    pcgsS := Pcgs( S );
    el := v -> PcElementByExponentsNC( pcgsS, v );
    res := [];
    for e in r.data.ess do
        gens := List( e.gens, el );
        E := SubgroupNC( S, gens );
        if Size( E ) <> 3^8 or Size( Centre( E ) ) <> 243 then continue; fi;
        auts := List( e.auts, imgs -> GroupHomomorphismByImagesNC( E, E, gens, List( imgs, el ) ) );
        inn := List( GeneratorsOfGroup( E ), g -> ConjugatorAutomorphismNC( E, g ) );
        A := Group( Concatenation( auts, inn ) );
        SetIsGroupOfAutomorphisms( A, true );
        nice := IsomorphismPermGroup( A );
        hom := NaturalHomomorphismByNormalSubgroup( Image( nice ), Image( nice, Group( inn ) ) );
        Add( res, Image( hom ) );
    od;
    return res;
end;
p1 := Filtered( SYS1, r -> PositionSublist( r.desc, d1 ) <> fail );
p2 := Filtered( SYS2, r -> PositionSublist( r.desc, d2 ) <> fail );
Print( "#P systems with the seed-1 string in seed 1: ", Length( p1 ), "; with the seed-2 string in seed 2: ", Length( p2 ), "\n" );
o1 := OutE( p1[1] ); o2 := OutE( p2[1] );
Print( "#P Out_F(E) orders: ", List( o1, Size ), " ", List( o2, Size ), "\n" );
G1 := Image( IsomorphismPcGroup( o1[1] ) ); G2 := Image( IsomorphismPcGroup( o2[1] ) );
t := Runtime();
iso := IsomorphismGroups( G1, G2 );
Print( "#P Out_F(E) of seed 1 and seed 2 isomorphic: ", iso <> fail, " (", Runtime() - t, " ms)\n" );
Print( "#P StructureDescription now: ", StructureDescription( G1 ), " | ", StructureDescription( G2 ), "\n" );
Print( "#P DONE\n" );
QUIT;
