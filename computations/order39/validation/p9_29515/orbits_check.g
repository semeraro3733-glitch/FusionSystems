# orbits_check.g (14 December 2026, 10:57 UTC): checks of scripts/c9e5_orbits.g on class 1 of Lemma C9E5 (p9.29515,
# whose candidates in G6 were computed by scripts/c9e5.g at 07:46 UTC and stored in c9e5_cache: 21 candidates, all
# from M11; the lines gave 0, 0, 39 and 31 candidates and the hyperplane 0, all conjugate to M11 candidates).
#  (A) the stored path with the new W6-conjugacy test: the 21 stored candidates must be pairwise not W6-conjugate;
#  (B) the new computation without the store (W6-orbits on the lines and hyperplanes, hyperplanes by duality, the
#      conjugacy test in the permutation action), written to the new store directory c9e5_cache_check1;
#  (C) the candidates of (A) and (B) must correspond one to one under W6-conjugacy.
# Run from order39/:  gap -q -b -o 5g -c 'CODE := <#CODE p9.29515 of t6u142.out>;' validation/p9_29515/orbits_check.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/c9e5_orbits.g" ) );
FS39_USE_C9E5 := true;
SetInfoLevel( InfoFusionSystems, 2 );
F3 := GF( 3 );
S := PcGroupCode( CODE, 3^9 );
t := Runtime();
Ps := Filtered( NormalSubgroups( S ), N -> Size( N ) = 3^7 and IsAbelian( N ) and AbelianInvariants( N ) = [ 3, 3, 3, 3, 3, 9 ] );
su := fail;
for P in Ps do
    su := FS39_C9E5Setup( S, P );
    if IsRecord( su ) then break; fi;
od;
if not IsRecord( su ) then Error( "orbits_check: no C9E5 setup" ); fi;
G6 := su.G6; T6 := su.T6;
Print( "#S setup done, ", Length( Ps ), " normal subgroups of the type, |G6| = ", Size( G6 ), " (", Runtime() - t, " ms)\n" );
# (A)
FS39_C9E5CacheDir := FS39_Path( "validation/p9_29515/c9e5_cache" );
FS39_C9E5Cache := fail;
FS39_C9E5Name := "orbits_check_A";
t := Runtime();
cA := FS39_C9E5CandidatesG6( G6, T6, rec() );
Print( "#A stored path: ", Length( cA ), " candidates, cache ", FS39_C9E5Diag.cache, ", dedup [ tests, ms ] ", FS39_C9E5Diag.dedup,
       " (", Runtime() - t, " ms)\n" );
# (B)
FS39_C9E5CacheDir := FS39_Path( "validation/p9_29515/c9e5_cache_check1" );
FS39_C9E5Cache := fail;
FS39_C9E5Name := "orbits_check_B";
Unbind( FS39_C9E5Diag.cache );
t := Runtime();
cB := FS39_C9E5CandidatesG6( G6, T6, rec() );
Print( "#B new computation: ", Length( cB ), " candidates, sources ", Collected( List( cB, c -> c[2] ) ), " (", Runtime() - t, " ms)\n" );
Print( "#B m11 ", FS39_C9E5Diag.m11, "\n" );
Print( "#B lines [ |G1|, candidates, ms, orbit length ] ", List( FS39_C9E5Diag.lines, x -> x{[ 2 .. 5 ]} ), "\n" );
Print( "#B hyps [ |G1|, candidates, ms, orbit length ] ", FS39_C9E5Diag.hyps, "\n" );
Print( "#B dedup [ tests, ms ] ", FS39_C9E5Diag.dedup, "\n" );
# (C)
W6 := Normalizer( G6, T6 );
vecs := List( Filtered( AsList( FullRowSpace( F3, 6 ) ), x -> not IsZero( x ) ), x -> ImmutableVector( F3, x ) );
hom := ActionHomomorphism( G6, vecs, OnRight );
W6p := Group( List( GeneratorsOfGroup( W6 ), x -> ImagesRepresentative( hom, x ) ), () );
pc := K -> Group( List( GeneratorsOfGroup( K ), x -> ImagesRepresentative( hom, x ) ), () );
pA := List( cA, c -> pc( c[1] ) );
pB := List( cB, c -> pc( c[1] ) );
match := List( pB, K -> Filtered( [ 1 .. Length( pA ) ], i -> Size( pA[i] ) = Size( K ) and RepresentativeAction( W6p, pA[i], K ) <> fail ) );
Print( "#C orders A ", Collected( List( cA, c -> Size( c[1] ) ) ), ", B ", Collected( List( cB, c -> Size( c[1] ) ) ), "\n" );
Print( "#C each candidate of B is W6-conjugate to exactly one of A: ", ForAll( match, m -> Length( m ) = 1 ),
       "; one to one: ", Length( pA ) = Length( pB ) and Length( Set( Concatenation( match ) ) ) = Length( pA ), "\n" );
Print( "#DONE\n" );
QUIT;
