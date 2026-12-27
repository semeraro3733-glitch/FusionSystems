# The invariants of invariants.g for r6c3.52310 (30 November 2026).  The 3-rank is computed as the sum of the 3-ranks of the direct
# factors (the 3-rank of a direct product is the sum of those of the factors: an elementary abelian E <= A x B lies in
# pi_A(E) x pi_B(E)), as ConjugacyClassesSubgroups( S ) is too large for this direct product with abelian factors.
SetPrintFormattingStatus( "*stdout*", false );
S := PcGroupCode( 5282461163869979421416446108416, 3^9 );
D := DirectFactorsOfGroup( S );
rkf := List( D, F -> Maximum( List( Filtered( List( ConjugacyClassesSubgroups( F ), Representative ), IsElementaryAbelian ), U -> Log( Size( U ), 3 ) ) ) );
ab := ForAny( MaximalSubgroups( S ), M -> IsAbelian( M ) );
Print( "r6c3.52310: |Z(S)| = ", Size( Centre( S ) ), ", d(S) = ", RankPGroup( S ), ", 3-rank ", Sum( rkf ), " (factors ", List( D, IdGroup ), " of 3-ranks ", rkf, ")",
       ", abelian subgroup of index 3: ", ab, ", class ", NilpotencyClassOfGroup( S ), ", exponent ", Exponent( S ), "\n" );
QUIT;
