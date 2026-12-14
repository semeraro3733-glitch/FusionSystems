# Invariants of helper B's two further u142 groups with systems, p9.86644 and p9.86660 (B's p9 report seq=2 of
# 12:00 UTC; parent 2187#6576), as invariants_fast.g for the other 19 for the tables of Theorem Thmp^9 and
# t:3^9groups (14 December 2026), by ../systems_invariants/invariants_fast.g (checked against the reference values in
# ../systems_invariants/invariants_fast_check.out).  It replaces invariants{,3,4}.g (depth-first search through the
# classes of maximal subgroups with IdGroup dedup only up to 3^6, which did not finish the first group in 85 minutes).
# The codes are read from systems_<index>_seed1.g (P9_CODE).
#   run from order39/: gap -q -b -o 3g validation/p9_6576_sys/invariants_fast5.g > validation/p9_6576_sys/invariants_fast5.out
Read( "validation/systems_invariants/invariants_fast.g" );
for ID9 in [ 86644, 86660 ] do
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
