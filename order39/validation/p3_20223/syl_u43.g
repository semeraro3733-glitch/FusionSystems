# syl_u43.g (14 December 2026): is the factor SmallGroup(729,321) of p3.20223 (explore.out) a Sylow 3-subgroup of
# PSU_4(3) (and so of McL and Co_2, whose Sylow 3-subgroups are those of U_4(3))?
#   run (in order39): gap -q -b -o 2g validation/p3_20223/syl_u43.g > validation/p3_20223/syl_u43.out
SetPrintFormattingStatus( "*stdout*", false );
G := PSU( 4, 3 );
P := SylowSubgroup( G, 3 );
Print( "#U |PSU(4,3)| = ", Size( G ), ", IdGroup of a Sylow 3-subgroup: ", IdGroup( P ), "\n" );
G := PSL( 4, 3 );
Print( "#U |PSL(4,3)| = ", Size( G ), ", IdGroup of a Sylow 3-subgroup: ", IdGroup( SylowSubgroup( G, 3 ) ), "\n" );
QUIT;
