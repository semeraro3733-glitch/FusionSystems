# dual3.g (14 December 2026, 10:45 UTC): class 3 of Lemma C9E5 (p9.89938, the group whose Stage 2 computes the store
# of class 3).  That run printed the four line stabilizers (0, 118, 118, 118 candidates, about 4 minutes each for the
# lift through O_3) by 09:17 UTC, and then "118 candidates of G/O_p" for the first hyperplane stabilizer, whose lift
# had not ended at 10:40 UTC.  This script, in a process of its own and without the store (FS39_C9E5CacheDir := fail):
#  (1) the orbits of W6 = N_G6(T6) on the T6-invariant lines and hyperplanes of U (as in FS39_C9E5CandidatesG6);
#  (2) the duality tau: g -> (g^-1)^T, an automorphism of G6 = GL_1(3) x GL_5(3) (block diagonal), which maps the
#      stabilizer of a hyperplane H = ker(v) of U to the stabilizer of the line <v> (for g in Stab(H), u in <v> and
#      h in H: (u g^-T)(h g)^T = u h^T = 0) and T6 to tau(T6).  Being defined group-theoretically,
#      FS_RadicalCandidates( Stab(H), 3, T6 ) is, up to conjugacy, the tau-image of
#      FS_RadicalCandidates( Stab(<v>), 3, tau(T6) );
#  (3) whether tau(T6) is G6-conjugate to T6 (FS39_C9E5ConjugateT);
#  (4) for each hyperplane: FS_RadicalCandidates on the line stabilizer with tau(T6), timed, mapped back by tau and
#      checked (each image stabilizes H and contains T6 as a Sylow 3-subgroup).
# Run from order39/:  gap -q -b -o 5g validation/p9_29515/dual3.g > validation/p9_29515/dual3.out
SetPrintFormattingStatus( "*stdout*", false );
FS39_C9E5CacheDir := fail;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
FS39_USE_C9E5 := true;
FS39_C9E5CacheDir := fail;
SetInfoLevel( InfoFusionSystems, 2 );
F3 := GF( 3 );
S := PcGroupCode( 1585395919294510398760015317746582202113758724872, 3^9 );
t := Runtime();
Ps := Filtered( NormalSubgroups( S ), N -> Size( N ) = 3^7 and IsAbelian( N ) and AbelianInvariants( N ) = [ 3, 3, 3, 3, 3, 9 ] );
Print( "#N ", Length( Ps ), " normal abelian subgroups of order 3^7 of type [3,3,3,3,3,9] (", Runtime() - t, " ms)\n" );
su := fail;
for P in Ps do
    su := FS39_C9E5Setup( S, P );
    if IsRecord( su ) then break; fi;
od;
if not IsRecord( su ) then Error( "dual3: no C9E5 setup" ); fi;
G6 := su.G6; T6 := su.T6;
Print( "#S setup done, |G6| = ", Size( G6 ), " (", Runtime() - t, " ms)\n" );
t := Runtime();
W6 := Normalizer( G6, T6 );
Print( "#W |W6| = ", Size( W6 ), " (", Runtime() - t, " ms)\n" );
# the lines and hyperplanes exactly as in FS39_C9E5CandidatesG6
CU := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( T6 ), x -> TransposedMat( x - x^0 ) ) ) ) );
lines := Filtered( NormedRowVectors( VectorSpace( F3, CU, Zero( CU[1] ) ) ), x -> IsZero( x[1] ) );
UT := Concatenation( List( GeneratorsOfGroup( T6 ), x -> List( [ 2 .. 6 ], i -> IdentityMat( 6, F3 )[i] * ( x - x^0 ) ) ) );
UT := Filtered( UT, x -> not IsZero( x ) );
UT := BaseMat( UT );
comp := NullspaceMat( TransposedMat( List( UT, x -> x{[ 2 .. 6 ]} ) ) );
comp := NormedRowVectors( VectorSpace( F3, comp ) );
hyps := [];
for v in comp do
    H := List( NullspaceMat( TransposedMat( [ v ] ) ), x -> Concatenation( [ Zero( F3 ) ], x ) );
    H := MutableCopyMat( H );
    TriangulizeMat( H );
    Add( hyps, ImmutableMatrix( F3, H ) );
od;
Print( "#L ", Length( lines ), " T6-invariant lines, ", Length( hyps ), " T6-invariant hyperplanes; dim [U, T6] = ", Length( UT ), "\n" );
t := Runtime();
ol := Orbits( W6, lines, OnLines );
oh := Orbits( W6, hyps, OnSubspacesByCanonicalBasis );
Print( "#O W6-orbits on the lines (positions in the order of the run): ", List( ol, o -> List( o, x -> Position( lines, x ) ) ), "\n" );
Print( "#O W6-orbits on the hyperplanes: ", List( oh, o -> List( o, x -> Position( hyps, x ) ) ), " (", Runtime() - t, " ms)\n" );
tau := g -> ImmutableMatrix( F3, TransposedMat( g^-1 ) );
Tp := Group( List( GeneratorsOfGroup( T6 ), tau ) );
Xc := FS39_C9E5ConjugateT( Tp, T6 );
Print( "#X tau(T6) is G6-conjugate to T6: ", Xc <> fail, "\n" );
# for each hyperplane: the dual computation on the line <v>
for i in [ 1 .. Length( hyps ) ] do
    w := ImmutableVector( F3, Concatenation( [ Zero( F3 ) ], comp[i] ) );
    t := Runtime();
    G1p := Stabilizer( G6, w, OnLines );
    c := FS_RadicalCandidates( G1p, 3, Tp, rec() );
    if c = fail then Print( "#H hyperplane ", i, ": O_3 trivial\n" ); continue; fi;
    cH := List( c, K -> Group( List( GeneratorsOfGroup( K ), tau ), One( G6 ) ) );
    for K in cH do
        if not IsSubset( K, T6 ) or FS_PPart( Size( K ), 3 ) <> 9
           or ForAny( GeneratorsOfGroup( K ), g -> OnSubspacesByCanonicalBasis( hyps[i], g ) <> hyps[i] ) then
            Error( "dual3: a mapped candidate does not stabilize H or does not have T6 as a Sylow subgroup" );
        fi;
    od;
    Print( "#H hyperplane ", i, " (W6-orbit ", PositionProperty( oh, o -> hyps[i] in o ), "): |Stab| = ", Size( G1p ), ", ",
           Length( c ), " candidates by duality, orders ", Collected( List( cH, Size ) ), " (", Runtime() - t, " ms)\n" );
od;
Print( "#DONE\n" );
QUIT;
