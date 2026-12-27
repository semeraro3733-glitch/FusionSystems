# The 21 systems on S2 = (3^{1+2}_+)^2 = SmallGroup(729,453), the second factor in the identification of known.6
# (run_known6.g), as fusion systems of finite groups (1 December 2026).  With L1 = PSL_3(3) < A1 = Aut(PSL_3(3)) (on the
# 13 points and 13 lines of PG(2,3)) and L2 = 2F4(2)' < A2 = 2F4(2) (ATLAS, 1755 points), the groups are the subgroups
# between L_i x L_i and A_i wr 2 (i = 1, 2; the quotient is D8, 8 classes of subgroups) and between L1 x L2 and
# A1 x A2 (the quotient is 2^2, 5 subgroups): 21 groups G with G/O^{3'}... = a 2-group and Sylow 3-subgroup
# (3^{1+2}_+)^2.  Their fusion systems (all proto-essential subgroups as candidates, as in ../known_realize/realize.g)
# are matched with the 21 systems of FS38_Stage2 on SmallGroup(729,453).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
LoadPackage( "atlasrep" );
SetUserPreference( "AtlasRep", "AtlasRepAccessRemoteFiles", true );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
OUT := FS_Repo( "order39/validation/pclass2_known/s2_realize.out" );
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
Q2 := SmallGroup( 729, 453 );
r2 := FS38_Stage2( Q2, "SmallGroup(729,453)", FS_Repo( "order39/validation/pclass2_known/s2_realize_stage2.log" ), rec() );
sys2 := r2.systems;
Out( "SmallGroup(729,453): ", Length( sys2 ), " systems (incomplete: ", r2.incomplete, ")\n" );
for j in [ 1 .. Length( sys2 ) ] do Out( "  #", j, ": ", FS38_DescLine( FS38_Describe( sys2[j] ) ), "\n" ); od;
# A1 = Aut(PSL_3(3)) on the points and lines of PG(2,3)
q := 3; Fq := GF( q );
pts := Set( List( Filtered( Elements( Fq^3 ), v -> not IsZero( v ) ), NormedRowVector ) );
n := Length( pts );
permOf := function( g )
    local gi;
    gi := TransposedMat( g )^-1;
    return PermList( Concatenation( List( pts, v -> Position( pts, NormedRowVector( v * g ) ) ),
                                    List( pts, w -> n + Position( pts, NormedRowVector( w * gi ) ) ) ) );
end;
L1 := Group( List( GeneratorsOfGroup( SL( 3, q ) ), permOf ) );
A1 := ClosureGroup( L1, PermList( Concatenation( List( [ 1 .. n ], i -> n + i ), [ 1 .. n ] ) ) );
A2 := AtlasGroup( "2F4(2)'.2", NrMovedPoints, 1755 );
L2 := DerivedSubgroup( A2 );
Out( "A1 = Aut(PSL_3(3)): order ", Size( A1 ), ", L1 order ", Size( L1 ), "; A2 = 2F4(2): order ", Size( A2 ), ", L2 order ", Size( L2 ), "\n" );
groups := [];
for pr in [ [ "1,1", A1, L1 ], [ "2,2", A2, L2 ] ] do
    W := WreathProduct( pr[2], SymmetricGroup( 2 ) );
    B0 := ClosureGroup( Image( Embedding( W, 1 ), pr[3] ), Image( Embedding( W, 2 ), pr[3] ) );
    hom := NaturalHomomorphismByNormalSubgroup( W, B0 );
    for c in ConjugacyClassesSubgroups( Image( hom ) ) do
        Add( groups, [ Concatenation( "type {", pr[1], "}, H = ", StructureDescription( Representative( c ) ), " (", String( Size( c ) ), " conjugates)" ),
                       PreImage( hom, Representative( c ) ) ] );
    od;
od;
D := DirectProduct( A1, A2 );
B0 := ClosureGroup( Image( Embedding( D, 1 ), L1 ), Image( Embedding( D, 2 ), L2 ) );
hom := NaturalHomomorphismByNormalSubgroup( D, B0 );
for c in ConjugacyClassesSubgroups( Image( hom ) ) do
    Add( groups, [ Concatenation( "type {1,2}, H = ", StructureDescription( Representative( c ) ) ), PreImage( hom, Representative( c ) ) ] );
od;
Out( Length( groups ), " groups\n" );
found := [];
for gr in groups do
    G := gr[2];
    r := GroupSystemComplete( G );
    iso := IsomorphismGroups( r.F!.S, Q2 );
    if iso = fail then Out( gr[1], ": Sylow subgroup not SmallGroup(729,453)\n" ); continue; fi;
    G1 := FS_TransportFusionSystem( r.F, iso );
    ks := Filtered( [ 1 .. Length( sys2 ) ], j -> IsomorphismFusionSystems( G1, sys2[j] ) <> fail );
    Append( found, ks );
    Out( gr[1], ": |G| = ", Size( G ), ", ", r.ness, " essential classes, O_3(F) = 1: ", IsOpFTrivial( r.F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( r.F ),
         ", |Out_F(S)| = ", OutFSOrder( r.F ), "; isomorphic to the systems ", ks, " (", r.time, " ms)\n" );
od;
Out( "systems realized: ", Set( found ), " (", Length( Set( found ) ), " of ", Length( sys2 ), "); each by exactly one group: ", Length( found ) = Length( Set( found ) ), "\n" );
Out( "DONE\n" );
QUIT;
