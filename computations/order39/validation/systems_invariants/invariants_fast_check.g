# Check of invariants_fast.g against the reference values (validation/systems_invariants/invariants.out and
# sectional39_summary.txt; validation/p9_89817/invariants.out), 14 December 2026.
#   run from order39/: gap -q -b -o 3g validation/systems_invariants/invariants_fast_check.g
Read( "validation/systems_invariants/invariants_fast.g" );
L := [
[ "p9.89817", 6, 6, "file" ],
[ "r2c8.3", 2, 2, "59495143631109732420191909427774566669542327833709658968065867646" ],
[ "r3c5.39817", 5, 6, "1170923915758537894759335648479410202059849192015256542663491663591168" ],
[ "r3c5.61011", 6, 6, "1340262257028439286334012431227328878290202278332515363402403222492706405566232866809584316210640642" ],
[ "r3c5.115488", 4, 4, "7802030390538360564214224574622300538858835198113103" ],
[ "r4c5.23618", 4, 4, "6045486456788514310610563967027134808731250740000999916858194" ],
[ "r4c4.6980491", 5, 5, "15609214722047111018821092750468303057778435004971794" ],
[ "r4c4.6984357", 4, 4, "307236173374053286183455568607467609081751746645191703318" ] ];
for x in L do
    if x[4] = "file" then Read( "validation/p9_89817/systems_seed1.g" ); S := PcGroupCode( P9_89817_CODE, 3^9 );
    else S := PcGroupCode( Int( x[4] ), 3^9 ); fi;
    r := FS39_FastInvariants( S );
    Print( "#C ", x[1], ": 3-rank ", r.rank3, " (expected ", x[2], "), sectional rank ", r.secrank, " (expected ", x[3], "); ",
           r, "\n" );
od;
Print( "#DONE\n" );
QUIT;
