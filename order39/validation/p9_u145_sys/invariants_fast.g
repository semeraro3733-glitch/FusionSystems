# Invariants of helper A's groups p9.89816, p9.90082 and p9.90184 (unit 145, parent 2187#9109; 4, 3 and 1 systems) for
# the tables of Theorem Thmp^9 and t:3^9groups, by ../systems_invariants/invariants_fast.g (checked against the
# reference values in ../systems_invariants/invariants_fast_check.out), as ../p9_9107_sys/invariants_fast.g.  The codes
# are P9_CODE of systems_<index>_seed1.g (rerun.g; each checked there against the line of res9x_2187_9109.txt).
#   run from order39/: gap -q -b -o 3g validation/p9_u145_sys/invariants_fast.g > validation/p9_u145_sys/invariants_fast.out
Read( "validation/systems_invariants/invariants_fast.g" );
for ID9 in [ 89816, 90082, 90184 ] do
    Read( Concatenation( "validation/p9_u145_sys/systems_", String( ID9 ), "_seed1.g" ) );
    S := PcGroupCode( P9_CODE, 3^9 );
    r := FS39_FastInvariants( S );
    Print( "#I p9.", ID9, ": |Z(S)| = ", r.Z, ", class ", r.class, ", exponent ", r.exponent, ", d(S) = ", r.d,
           ", |S'| = ", r.derived, ", abelian maximal subgroups: ", r.abmax, ", 3-rank ", r.rank3, ", sectional rank ",
           r.secrank, " (", r.ea_visited, " elementary abelian subgroups and ", r.sub_visited, " subgroups visited, ",
           r.ms, " ms)\n" );
od;
Print( "#DONE\n" );
QUIT;
