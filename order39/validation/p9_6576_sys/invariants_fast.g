# Invariants of helper B's 19 u142 groups with systems (parent 2187#6576) for the tables of Theorem Thmp^9 and
# t:3^9groups (14 December 2026), by ../systems_invariants/invariants_fast.g (checked against the reference values in
# ../systems_invariants/invariants_fast_check.out).  It replaces invariants{,3,4}.g (depth-first search through the
# classes of maximal subgroups with IdGroup dedup only up to 3^6, which did not finish the first group in 85 minutes).
# The codes are read from systems_<index>_seed1.g (P9_CODE).
#   run from order39/: gap -q -b -o 3g validation/p9_6576_sys/invariants_fast.g > validation/p9_6576_sys/invariants_fast.out
Read( "validation/systems_invariants/invariants_fast.g" );
for ID9 in [ 86064, 86070, 86074, 86076, 86078, 86079, 86235, 86247, 86250, 86252, 86254, 86256, 86257, 86258, 86259,
             86654, 86657, 86658, 86661 ] do
    f := Concatenation( "validation/p9_6576_sys/systems_", String( ID9 ), "_seed1.g" );
    if not IsReadableFile( f ) then Print( "#I p9.", ID9, ": no systems file\n" ); continue; fi;
    Unbind( P9_CODE );
    Read( f );
    S := PcGroupCode( P9_CODE, 3^9 );
    r := FS39_FastInvariants( S );
    Print( "#I p9.", ID9, ": |Z(S)| = ", r.Z, ", class ", r.class, ", exponent ", r.exponent, ", d(S) = ", r.d,
           ", |S'| = ", r.derived, ", abelian maximal subgroups: ", r.abmax, ", 3-rank ", r.rank3, ", sectional rank ",
           r.secrank, " (", r.ea_visited, " elementary abelian subgroups and ", r.sub_visited, " subgroups visited, ",
           r.ms, " ms)\n" );
od;
Print( "#DONE\n" );
QUIT;
