# realize_l43.g (14 December 2026, about 21:00 UTC): SmallGroup(729,307), the factor of order 3^6 of p3.20218
# (validation/p3_20218/explore.out), should be a Sylow 3-subgroup of PSL_4(3) (unitriangular 4 x 4 matrices over GF(3)).
# Which of its ten saturated fusion systems with O_3 = 1 and O^3 = S (factors_729_307.out) are the fusion systems of
# PSL_4(3) and of the four groups L4(3).2_1, L4(3).2_2, L4(3).2_3, L4(3).2^2 (Out(PSL_4(3)) = 2^2)?  The groups between
# Inn(L) and Aut(L), L = PSL(4,3) of GAP (on the 40 points of PG(3,3)), are taken inside a permutation representation
# of AutomorphismGroup( L ).  The ATLAS names 2_1, 2_2, 2_3 are attached by comparing the number of conjugacy classes
# and the centralizer orders of the outer involutions with the character tables L4(3).2_1, L4(3).2_2, L4(3).2_3 of
# CTblLib.  The fusion systems are computed as in ../p9_118625_sys/realize_g23.g (GroupSystemComplete, copied) and
# compared with AllFusionSystems( SmallGroup(729,307) ) by isomorphism of fusion systems.
#   run from order39/: gap -q -b -o 4g validation/p3_20218/realize_l43.g > validation/p3_20218/realize_l43.out
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );

GroupSystemComplete := function( G )
    local p, S, iso, Spc, pe, ess, auts, U, U0, N, K, pcU, gens, NS, pcS, autS, F, t;
    p := 3;
    t := Runtime();
    S := SylowSubgroup( G, p );
    iso := IsomorphismPcGroup( S );
    Spc := Image( iso );
    pe := ProtoEssentialSubgroups( Spc );
    ess := []; auts := [];
    for U in pe.sreps do
        U0 := PreImage( iso, U );
        N := Normalizer( G, U0 );
        if FS_PPart( Size( N ), p ) <> Size( Normalizer( Spc, U ) ) then continue; fi;      # fully normalized
        K := Centralizer( G, U0 );
        if FS_PPart( Size( K ), p ) <> Size( Centre( U0 ) ) then continue; fi;            # 3-centric
        K := ClosureGroup( U0, K );
        if not FS_HasStronglyPEmbeddedSubgroupMod( N, K, p ) then continue; fi;
        pcU := FS_PcgsOf( U );
        gens := GeneratorsOfGroup( N );
        Add( ess, U );
        Add( auts, List( gens, g -> GroupHomomorphismByImagesNC( U, U, pcU,
                 List( pcU, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) ) );
    od;
    NS := Normalizer( G, S );
    pcS := FS_PcgsOf( Spc );
    autS := List( GeneratorsOfGroup( NS ), g -> GroupHomomorphismByImagesNC( Spc, Spc, pcS,
                List( pcS, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) );
    F := FusionSystem( Spc, autS, ess, auts );
    return rec( F := F, nprot := Length( pe.sreps ), ness := Length( ess ), time := Runtime() - t );
end;

Q := SmallGroup( 729, 307 );
sysQ := AllFusionSystems( Q );
Print( "#X SmallGroup(729,307): ", Length( sysQ ), " systems\n" );
for k in [ 1 .. Length( sysQ ) ] do Print( "#X  #", k, ": ", FS38_DescLine( FS38_Describe( sysQ[k] ) ), "\n" ); od;
L := PSL( 4, 3 );
Print( "#L PSL(4,3): ", NrMovedPoints( L ), " points, order ", Size( L ), ", Sylow 3-subgroup IdGroup ", IdGroup( SylowSubgroup( L, 3 ) ), "\n" );
t := Runtime();
A := AutomorphismGroup( L );
nice := IsomorphismPermGroup( A );
AP := Image( nice );
AP := Image( SmallerDegreePermutationRepresentation( AP ) );
Print( "#L Aut(PSL(4,3)): order ", Size( AP ), " = ", Size( AP ) / Size( L ), " |L|, degree ", NrMovedPoints( AP ), " (", Runtime() - t, " ms)\n" );
LP := DerivedSubgroup( AP );
if Size( LP ) <> Size( L ) then Error( "derived subgroup of Aut(L) is not L" ); fi;
hom := NaturalHomomorphismByNormalSubgroup( AP, LP );
O := Image( hom );
Print( "#L Out(L) = ", StructureDescription( O ), "\n" );
subs := List( ConjugacyClassesSubgroups( O ), Representative );
for H in subs do
    G := PreImagesSet( hom, H );
    t := Runtime();
    # invariants to attach the ATLAS name: the number of conjugacy classes and the classes of involutions outside L
    inv := Filtered( ConjugacyClasses( G ), c -> Order( Representative( c ) ) = 2 and not Representative( c ) in LP );
    Print( "#G L.", StructureDescription( H ), " (index ", Index( G, LP ), "): ", NrConjugacyClasses( G ), " classes; outer involution classes with centralizer orders ",
           List( inv, c -> Size( Centralizer( G, Representative( c ) ) ) ), "\n" );
    r := GroupSystemComplete( G );
    Print( "#G  ", r.nprot, " S-classes of proto-essential subgroups, ", r.ness, " of them essential in F_S(G) (", r.time, " ms)\n" );
    Print( "#G  O_3(F) = 1: ", IsOpFTrivial( r.F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( r.F ), "; ", FS38_DescLine( FS38_Describe( r.F ) ), "\n" );
    iso := IsomorphismGroups( r.F!.S, Q );
    if iso = fail then Print( "#G  S is NOT isomorphic to SmallGroup(729,307)\n" ); continue; fi;
    G1 := FS_TransportFusionSystem( r.F, iso );
    ks := Filtered( [ 1 .. Length( sysQ ) ], k -> FS_IsomorphismFusionSystemsSameS( G1, sysQ[k] ) <> fail );
    Print( "#G  F_S(L.", StructureDescription( H ), ") is isomorphic to the systems ", ks, " of AllFusionSystems( SmallGroup(729,307) ) (", Runtime() - t, " ms in all)\n" );
od;
# the ATLAS character tables, for the names 2_1, 2_2, 2_3: number of classes and outer involution centralizer orders
for nm in [ "L4(3).2_1", "L4(3).2_2", "L4(3).2_3", "L4(3).2^2" ] do
    tbl := CharacterTable( nm );
    if tbl = fail then Print( "#T ", nm, ": no table\n" ); continue; fi;
    ord := OrdersClassRepresentatives( tbl );
    fus := GetFusionMap( CharacterTable( "L4(3)" ), tbl );
    if fus = fail then Print( "#T ", nm, ": ", NrConjugacyClasses( tbl ), " classes (no stored class fusion from L4(3))\n" ); continue; fi;
    Print( "#T ", nm, ": ", NrConjugacyClasses( tbl ), " classes; outer involution centralizer orders ",
           SizesCentralizers( tbl ){ Filtered( [ 1 .. Length( ord ) ], i -> ord[i] = 2 and not i in fus ) }, "\n" );
od;
Print( "#DONE\n" );
QUIT;
