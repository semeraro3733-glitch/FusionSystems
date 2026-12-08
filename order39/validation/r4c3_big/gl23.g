# Check for Lemma P (notes.md, section "Aut(S) a 3-group"; 8 December 2026): the only subgroup H of GL_2(3) whose
# Sylow 3-subgroup P has order 3 and satisfies N_H(P) = P is H = P.   run: gap -q gl23.g
G := GL( 2, 3 );
cls := List( ConjugacyClassesSubgroups( G ), Representative );
bad := Filtered( cls, H -> Size( H ) mod 3 = 0 and Size( H ) <> 3 and
                 ( function( P ) return Normalizer( H, P ) = P; end )( SylowSubgroup( H, 3 ) ) );
Print( "subgroups of GL(2,3) with a self-normalising Sylow 3-subgroup of order 3, other than C3: ", Length( bad ), "\n" );
QUIT;
