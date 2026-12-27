# desc_iso.g (14 December 2026): the descriptions of the 75 systems of p9.118929 from seed 1 (data/systems/p9.118929.g)
# and seed 2 (systems_118929_seed2.g, rerun.g) agree as multisets once one string is replaced by another: the
# StructureDescription of Out_F(E) (order 1536) for the essential subgroup E of order 3^8 with |Z(E)| = 243.  Seed 1
# writes d1 in 8 systems, seed 2 writes d2 in 8 (the same pair of strings as for p9.118932,
# validation/p9_118932_sys/desc_iso.g).  StructureDescription is not an isomorphism-invariant string; this checks that
# all these 16 groups Out_F(E) are isomorphic to one of them (the first of seed 2).
#   run (in order39): gap -q -b -o 4g validation/p9_118929_sys/desc_iso.g > validation/p9_118929_sys/desc_iso.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
d1 := "C2 x C2 x (((((C2 x C2 x C2 x C2) : C2) : C2) : C3) : C2)";
d2 := "C2 x C2 x (((((C2 x C2 x C2) : (C2 x C2)) : C3) : C2) : C2)";
Read( FS39_Path( "data/systems/p9.118929.g" ) );
SYS1 := FS39_SYSTEMS;
Read( FS39_Path( "validation/p9_118929_sys/systems_118929_seed2.g" ) );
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
Print( "#P systems with d1 in seed 1: ", Length( p1 ), ", with d2 in seed 1: ",
       Number( SYS1, r -> PositionSublist( r.desc, d2 ) <> fail ), "; with d2 in seed 2: ", Length( p2 ),
       ", with d1 in seed 2: ", Number( SYS2, r -> PositionSublist( r.desc, d1 ) <> fail ), "\n" );
G := fail; ok := true; n := 0;
for r in Concatenation( p2, p1 ) do
    o := Filtered( OutE( r ), x -> Size( x ) = 1536 );
    if Length( o ) <> 1 then Print( "#P unexpected: ", List( OutE( r ), Size ), "\n" ); ok := false; continue; fi;
    H := Image( IsomorphismPcGroup( o[1] ) );
    if G = fail then G := H; fi;
    t := Runtime();
    iso := IsomorphismGroups( G, H ) <> fail;
    n := n + 1;
    Print( "#P group ", n, " (seed ", Position( [ false, true ], r in p2 ), "): isomorphic to the first: ", iso, " (", Runtime() - t, " ms)\n" );
    ok := ok and iso;
od;
Print( "#P all ", n, " groups Out_F(E) of order 1536 isomorphic: ", ok, "\n" );
Print( "#P DONE\n" );
QUIT;
