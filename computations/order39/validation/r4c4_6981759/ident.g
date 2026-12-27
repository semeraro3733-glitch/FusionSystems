# r4c4.6981759 = SmallGroup(81,8) x SmallGroup(243,26): which of its 15 saturated fusion systems with O_3(F) = 1
# and O^3(F) = F (data/systems/r4c4.6981759.g) are products F1 x F2 of systems on the two direct factors, and what
# is the other one?  (29 November 2026)
#   1. S is the direct product of S1 = 81#8 and S2 = 243#26 (DirectFactorsOfGroup, IdGroup).
#   2. AllFusionSystems (O_3 = 1, O^3 = F, the same conditions as the classification) on S1 and S2.
#   3. The 2 x 7 products F1 x F2 as fusion systems on S (essential subgroups E1 x S2 and S1 x E2), each tested
#      for isomorphism with the 15 stored systems (IsomorphismFusionSystems of the package).
#   4. The system left over: the subsystem of index 2 of a product G1 x G2 whose automizer of S is the
#      "diagonal" subgroup {(x, y) : det(x on E1) = det(y on V)} of index 2 in Aut_{G1}(S1) x Aut_{G2}(S2)
#      (E1, V the essential subgroups of order 9 of G1 and G2), generated with O^{3'} of the automizers of the
#      essential subgroups; tested for isomorphism with the stored system and for containment in G1 x G2.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/scripts/stage2.g" ) );
SetPrintFormattingStatus( "*stdout*", false );
code := 307236173374053286183455568607467609080712945651454982934;
S := PcGroupCode( code, 3^9 );
Read( FS_Repo( "order39/data/systems/r4c4.6981759.g" ) );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S, r.data ) );
Print( "stored systems: ", Length( stored ), "\n" );

# 1. the direct factors
df := ShallowCopy( DirectFactorsOfGroup( S ) );
SortBy( df, Size );
Print( "direct factors: ", List( df, IdGroup ), "\n" );
S1 := df[1]; S2 := df[2];
g1 := AsList( Pcgs( S1 ) ); g2 := AsList( Pcgs( S2 ) );
iso1 := IsomorphismPcGroup( S1 ); Q1 := Image( iso1 );
iso2 := IsomorphismPcGroup( S2 ); Q2 := Image( iso2 );

# 2. the systems on the factors
sys1 := AllFusionSystems( Q1 );
sys2 := AllFusionSystems( Q2 );
Print( "systems on 81#8: ", Length( sys1 ), ", on 243#26: ", Length( sys2 ), "\n" );
for G in sys1 do Print( "  81#8:   ", FS38_DescLine( FS38_Describe( G ) ), "\n" ); od;
for G in sys2 do Print( "  243#26: ", FS38_DescLine( FS38_Describe( G ) ), "\n" ); od;

# an automorphism a of a subgroup Y of Q1 (Q2) as the automorphism of Y' x S2 (S1 x Y') which is a on Y'
# (the preimage of Y) and the identity on the other factor
Lift1 := function( Y, a )
    local Yp, Z, gens, imgs;
    Yp := PreImagesSet( iso1, Y );
    if Size( Y ) = Size( Q1 ) then Z := S; else Z := ClosureGroup( Yp, S2 ); fi;
    gens := Concatenation( AsList( Pcgs( Yp ) ), g2 );
    imgs := Concatenation( List( Pcgs( Yp ), x -> PreImagesRepresentative( iso1, ImagesRepresentative( a, ImagesRepresentative( iso1, x ) ) ) ), g2 );
    return GroupHomomorphismByImagesNC( Z, Z, gens, imgs );
end;
Lift2 := function( Y, a )
    local Yp, Z, gens, imgs;
    Yp := PreImagesSet( iso2, Y );
    if Size( Y ) = Size( Q2 ) then Z := S; else Z := ClosureGroup( S1, Yp ); fi;
    gens := Concatenation( g1, AsList( Pcgs( Yp ) ) );
    imgs := Concatenation( g1, List( Pcgs( Yp ), x -> PreImagesRepresentative( iso2, ImagesRepresentative( a, ImagesRepresentative( iso2, x ) ) ) ) );
    return GroupHomomorphismByImagesNC( Z, Z, gens, imgs );
end;

# 3. the products
Prod := function( G1, G2 )
    local autS, ess, auts, i;
    autS := Concatenation( List( G1!.autSgens, a -> Lift1( Q1, a ) ), List( G2!.autSgens, b -> Lift2( Q2, b ) ) );
    ess := []; auts := [];
    for i in [ 1 .. Length( G1!.ess ) ] do
        Add( ess, ClosureGroup( PreImagesSet( iso1, G1!.ess[i] ), S2 ) );
        Add( auts, List( G1!.essauts[i], a -> Lift1( G1!.ess[i], a ) ) );
    od;
    for i in [ 1 .. Length( G2!.ess ) ] do
        Add( ess, ClosureGroup( S1, PreImagesSet( iso2, G2!.ess[i] ) ) );
        Add( auts, List( G2!.essauts[i], b -> Lift2( G2!.ess[i], b ) ) );
    od;
    return FusionSystem( S, autS, ess, auts );
end;
match := [];
for i in [ 1 .. Length( sys1 ) ] do
    for j in [ 1 .. Length( sys2 ) ] do
        P := Prod( sys1[i], sys2[j] );
        ks := Filtered( [ 1 .. Length( stored ) ], k -> IsomorphismFusionSystems( P, stored[k] ) <> fail );
        Print( "product of system ", i, " on 81#8 and system ", j, " on 243#26: isomorphic to the stored system(s) ", ks, "\n" );
        Add( match, [ i, j, ks ] );
    od;
od;
hit := Concatenation( List( match, m -> m[3] ) );
left := Difference( [ 1 .. Length( stored ) ], hit );
Print( "stored systems matched by products: ", Length( Set( hit ) ), " (each once: ", Length( hit ) = Length( Set( hit ) ), "); not products: ", left, "\n" );

# 4. the diagonal subsystem
# the element of Aut(Q) mapped to one normalizing Y (Q-conjugation), and its determinant on Y (order 9, elementary abelian)
NormY := function( Q, Y, x ) return x * InnerAutomorphism( Q, RepresentativeAction( Q, ImagesSet( x, Y ), Y ) ); end;
DetOn := function( Y, y )
    local pc;
    pc := Pcgs( Y );
    return DeterminantMat( List( pc, g -> ExponentsOfPcElement( pc, ImagesRepresentative( y, g ) ) ) * One( GF( 3 ) ) );
end;
Restr := function( Y, y ) return GroupHomomorphismByImagesNC( Y, Y, AsList( Pcgs( Y ) ), List( Pcgs( Y ), g -> ImagesRepresentative( y, g ) ) ); end;
# matrices over GF(3) of automorphisms of Y (order 9, elementary abelian) with respect to Pcgs(Y), row i the
# image of the i-th generator (so the product of mappings y*z, y first, has the matrix M_y M_z), and back
MatOf := function( Y, y )
    local pc;
    pc := Pcgs( Y );
    return List( pc, g -> ExponentsOfPcElement( pc, ImagesRepresentative( y, g ) ) ) * One( GF( 3 ) );
end;
MatToAut := function( Y, M )
    local pc;
    pc := Pcgs( Y );
    return GroupHomomorphismByImagesNC( Y, Y, AsList( pc ), List( M, row -> PcElementByExponents( pc, List( row, IntFFE ) ) ) );
end;
# the full automizer of Y (order 9) in G on Q, as a matrix group: stored generators, restrictions of Aut_G(Q),
# conjugation by N_Q(Y)
AutOf := function( G, Q, Y, k )
    local gens;
    gens := ShallowCopy( G!.essauts[k] );
    Append( gens, List( G!.autSgens, a -> Restr( Y, NormY( Q, Y, a ) ) ) );
    Append( gens, List( GeneratorsOfGroup( Normalizer( Q, Y ) ), n -> Restr( Y, InnerAutomorphism( Q, n ) ) ) );
    return Group( List( gens, y -> MatOf( Y, y ) ), IdentityMat( 2, GF( 3 ) ) );
end;
G1 := First( sys1, G -> OutFSOrder( G ) = 4 );
G2 := First( sys2, G -> ForAll( G!.ess, Y -> Size( Y ) = 9 ) );
k1 := PositionProperty( G1!.ess, Y -> Size( Y ) = 9 ); E1 := G1!.ess[k1];
k2 := 1; V := G2!.ess[k2];
Print( "G1: ", FS38_DescLine( FS38_Describe( G1 ) ), "\nG2: ", FS38_DescLine( FS38_Describe( G2 ) ), "\n" );
A1 := AutOf( G1, Q1, E1, k1 ); A2 := AutOf( G2, Q2, V, k2 );
Print( "Aut_G1(E1): order ", Size( A1 ), ", ", StructureDescription( A1 ), "; Aut_G2(V): order ", Size( A2 ), ", ", StructureDescription( A2 ), "\n" );
SL1 := Filtered( AsList( A1 ), M -> IsOne( DeterminantMat( M ) ) );
SL2 := Filtered( AsList( A2 ), M -> IsOne( DeterminantMat( M ) ) );
Print( "determinant 1: ", Length( SL1 ), " and ", Length( SL2 ), " elements; O^{3'}: ", Size( NormalClosure( A1, SylowSubgroup( A1, 3 ) ) ), " and ", Size( NormalClosure( A2, SylowSubgroup( A2, 3 ) ) ), "\n" );
# the generators of Aut_G1(S1) x Aut_G2(S2) modulo Inn(S) with their determinants on E1 and V
gens := Concatenation( List( G1!.autSgens, a -> [ Lift1( Q1, a ), DetOn( E1, NormY( Q1, E1, a ) ) ] ),
                       List( G2!.autSgens, b -> [ Lift2( Q2, b ), DetOn( V, NormY( Q2, V, b ) ) ] ) );
Print( "determinants of the generators of Aut_G1(S1) and Aut_G2(S2): ", List( gens, x -> x[2] ), "\n" );
g0 := First( gens, x -> not IsOne( x[2] ) );
Dgens := List( gens, function( x ) if IsOne( x[2] ) then return x[1]; else return x[1] * g0[1]; fi; end );
Add( Dgens, g0[1]^2 );
Dgens := Filtered( Dgens, a -> not IsOne( a ) );
Ddiag := FusionSystem( S, Dgens, [ ClosureGroup( PreImagesSet( iso1, E1 ), S2 ), ClosureGroup( S1, PreImagesSet( iso2, V ) ) ],
                       [ List( SL1, M -> Lift1( E1, MatToAut( E1, M ) ) ), List( SL2, M -> Lift2( V, MatToAut( V, M ) ) ) ] );
Print( "diagonal subsystem: ", FS38_DescLine( FS38_Describe( Ddiag ) ), "\n" );
P := Prod( G1, G2 );
Print( "G1 x G2: ", FS38_DescLine( FS38_Describe( P ) ), "\n" );
Print( "|Out_F(S)|: diagonal ", OutFSOrder( Ddiag ), ", G1 x G2 ", OutFSOrder( P ), "; diagonal contained in G1 x G2: ",
       FS_IsContainedIn( Ddiag, P, IdentityMapping( S ) ), "\n" );
Print( "the diagonal subsystem is isomorphic to the stored system(s) ", Filtered( [ 1 .. Length( stored ) ], k -> IsomorphismFusionSystems( Ddiag, stored[k] ) <> fail ), "\n" );
# the subsystem of G of index 2 (Out = C2 = the elements of determinant 1 on V, SL(2,3) on V): is it among the 7?
Gsub := FusionSystem( Q2, Filtered( G2!.autSgens, b -> IsOne( DetOn( V, NormY( Q2, V, b ) ) ) ), [ V ], [ List( SL2, M -> MatToAut( V, M ) ) ] );
Print( "subsystem of index 2 of G: ", FS38_DescLine( FS38_Describe( Gsub ) ), "; O^3(F) = F: ", IsPPerfectFusionSystem( Gsub ),
       "; isomorphic to one of the 7: ", ForAny( sys2, G -> IsomorphismFusionSystems( Gsub, G ) <> fail ), "\n" );
QUIT;
