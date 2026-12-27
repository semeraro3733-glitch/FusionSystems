# The invariants of invariants.g for the two groups of r3c4 with systems (1 December 2026)
SetPrintFormattingStatus( "*stdout*", false );
L := [ [ "r3c4.116444", 26786983954486368319606936568217225296624744899284110052760252910017800918311780121 ], [ "r3c4.124374", 26786984046675549817127557133730070943631723090530747057866296000047078268601253657 ] ];
for x in L do
    S := PcGroupCode( x[2], 3^9 );
    # 3-rank: the largest rank of an elementary abelian subgroup (normal ones first, then all classes of subgroups of exponent 3)
    ea := Filtered( List( ConjugacyClassesSubgroups( S ), Representative ), U -> IsElementaryAbelian( U ) );
    rk := Maximum( List( ea, U -> Log( Size( U ), 3 ) ) );
    ab := ForAny( MaximalSubgroups( S ), M -> IsAbelian( M ) );
    Print( x[1], ": |Z(S)| = ", Size( Centre( S ) ), ", d(S) = ", RankPGroup( S ), ", 3-rank ", rk, ", abelian subgroup of index 3: ", ab,
           ", class ", NilpotencyClassOfGroup( S ), ", exponent ", Exponent( S ), "\n" );
od;
QUIT;
