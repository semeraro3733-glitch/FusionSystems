# |Z(S)|, d(S), 3-rank (largest elementary abelian subgroup, over all classes of subgroups), whether S has an abelian subgroup of index 3, class and exponent of the groups of order 3^9 with systems (29 November 2026), for the table of the results
SetPrintFormattingStatus( "*stdout*", false );
L := [
[ "r2c8.3", 59495143631109732420191909427774566669542327833709658968065867646 ],
[ "r3c5.39817", 1170923915758537894759335648479410202059849192015256542663491663591168 ],
[ "r3c5.61011", 1340262257028439286334012431227328878290202278332515363402403222492706405566232866809584316210640642 ],
[ "r3c5.115488", 7802030390538360564214224574622300538858835198113103 ],
[ "r4c5.23618", 6045486456788514310610563967027134808731250740000999916858194 ],
[ "r4c5.23620", 6045486456788514310610563967027134808731250740018592102902610 ],
[ "r4c5.23622", 6045486456788514310610563967027134808731250740036184288947026 ],
[ "r4c5.23638", 118993309928180482235313307562496738361194636074345094070221040466 ],
[ "r4c5.23640", 118993309928180482235313307562496738361194636074345111662407084882 ],
[ "r4c4.6980491", 15609214722047111018821092750468303057778435004971794 ],
[ "r4c4.6981759", 307236173374053286183455568607467609080712945651454982934 ],
[ "r4c4.6984357", 307236173374053286183455568607467609081751746645191703318 ] ];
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
