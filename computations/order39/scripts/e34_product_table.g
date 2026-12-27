#############################################################################
##
##  e34_product_table.g   The subgroups of order 9 of G = GL_2(3) x GL_4(3)
##                        up to conjugacy, with their automizer candidates
##                        (7 December 2026), for scripts/e34.g.
##
##  For every G-class of subgroups Tbar of order 9: the number of subgroups
##  of G with the Sylow 3-subgroup Tbar and a strongly 3-embedded subgroup
##  (FS_CandidatesInGroup of the package, as in closures32.g for
##  Out(P)/O_3(Out(P)) = GL_2(3) x GL_4(3)), and whether the enumeration was
##  complete (FS_Diagnostics.incomplete).  Each class is given by generators
##  as pairs of matrices (on V1 = GF(3)^2 and on V2 = GF(3)^4).
##
##  usage (from order39): gap -q -b -o 6g -l ";<repo>/gap" scripts/e34_product_table.g > validation/e34/product_table.log
##  output: data/e34_gl2xgl4_table.g
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );
SizeScreen( [ 4096, 100 ] );
F3 := GF( 3 );
G1 := GL( 2, F3 ); G2 := GL( 4, F3 );
iso1 := IsomorphismPermGroup( G1 ); iso2 := IsomorphismPermGroup( G2 );
P1 := Image( iso1 ); P2 := Image( iso2 );
Gp := DirectProduct( P1, P2 );
emb1 := Embedding( Gp, 1 ); emb2 := Embedding( Gp, 2 );
pr1 := Projection( Gp, 1 ); pr2 := Projection( Gp, 2 );
ToPerm := pair -> Image( emb1, Image( iso1, pair[1] ) ) * Image( emb2, Image( iso2, pair[2] ) );
ToPair := g -> [ PreImagesRepresentative( iso1, Image( pr1, g ) ), PreImagesRepresentative( iso2, Image( pr2, g ) ) ];
Print( "# |G| = ", Size( Gp ), ", degree ", NrMovedPoints( Gp ), "\n" );
Syl := SylowSubgroup( Gp, 3 );
t := Runtime();
sub9 := Filtered( List( ConjugacyClassesSubgroups( Syl ), Representative ), U -> Size( U ) = 9 );
Print( "# ", Length( sub9 ), " classes of subgroups of order 9 of the Sylow 3-subgroup (order ", Size( Syl ), ") (", Runtime() - t, " ms)\n" );
# an invariant of the G-class: for each non-identity element the Jordan types on V1 and V2, collected
JT := function( m )
    local n, a, r1, r2;
    n := Length( m ); a := m - m^0; r1 := RankMat( a ); r2 := RankMat( a * a );
    return [ n - 2 * r1 + r2, r1 - 2 * r2, r2, RankMat( a * a * a ) ];
end;
Inv := U -> [ IsCyclic( U ), Collected( List( Filtered( AsList( U ), x -> not IsOne( x ) ), x -> List( ToPair( x ), JT ) ) ) ];
reps := []; invs := [];
t := Runtime();
for U in sub9 do
    iv := Inv( U );
    if ForAny( [ 1 .. Length( reps ) ], i -> invs[i] = iv and RepresentativeAction( Gp, reps[i], U ) <> fail ) then continue; fi;
    Add( reps, U ); Add( invs, iv );
od;
Print( "# ", Length( reps ), " G-classes of subgroups of order 9 (", Runtime() - t, " ms)\n" );
total := Sum( reps, U -> Size( Gp ) / Size( Normalizer( Gp, U ) ) );
Print( "# subgroups of order 9 in these classes: ", total, "\n" );
out := FS39_Path( "data/e34_gl2xgl4_table.g" );
PrintTo( out, "# GL_2(3) x GL_4(3): the classes of subgroups Tbar of order 9 and the number of their automizer candidates\n",
         "# (scripts/e34_product_table.g; generators as pairs [ matrix on V1, matrix on V2 ])\nE34_PRODUCT_TABLE := [\n" );
ints := m -> List( m, v -> List( v, IntFFE ) );
for i in [ 1 .. Length( reps ) ] do
    U := reps[i];
    FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
    t := Runtime();
    cands := FS_CandidatesInGroup( Gp, 3, U, false, rec() );
    inc := FS_Diagnostics.incomplete;
    gens := List( MinimalGeneratingSet( U ), ToPair );
    Print( "class ", i, ": cyclic ", IsCyclic( U ), ", |N_G(T)| = ", Size( Normalizer( Gp, U ) ), ", |pi1(T)| = ", Size( Image( pr1, U ) ),
           ", |pi2(T)| = ", Size( Image( pr2, U ) ), ": ", Length( cands ), " candidates ", List( cands, Size ),
           ", incomplete ", inc, " (", Runtime() - t, " ms)\n" );
    AppendTo( out, "rec( cyclic := ", IsCyclic( U ), ", NT := ", Size( Normalizer( Gp, U ) ), ", pi1 := ", Size( Image( pr1, U ) ),
              ", pi2 := ", Size( Image( pr2, U ) ), ", ncands := ", Length( cands ), ", sizes := ", List( cands, Size ),
              ", incomplete := ", inc, ", gens := ", List( gens, p -> [ ints( p[1] ), ints( p[2] ) ] ), " ),\n" );
od;
AppendTo( out, "];\n" );
Print( "# done\n" );
QUIT;
