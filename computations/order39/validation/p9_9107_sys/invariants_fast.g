# Invariants of helper B's groups p9.119950 and p9.119975 (parent 2187#9107, 4 systems each; B's message of 13:35 UTC
# 14 December 2026) and, for comparison, of S_2 = p9.119983, for the tables of Theorem Thmp^9 and t:3^9groups, by
# ../systems_invariants/invariants_fast.g (checked against the reference values in
# ../systems_invariants/invariants_fast_check.out), as ../p9_6576_sys/invariants_fast5.g.  The codes are read from
# data/stage1a/p9/u184_codes.txt (lines ID;2187;9107;age;code).
#   run from order39/: gap -q -b -o 3g validation/p9_9107_sys/invariants_fast.g > validation/p9_9107_sys/invariants_fast.out
Read( "validation/systems_invariants/invariants_fast.g" );
CODELINES := Filtered( SplitString( StringFile( "data/stage1a/p9/u184_codes.txt" ), "\n" ), l -> l <> "" );
for ID9 in [ 119950, 119975, 119983 ] do
    w := SplitString( First( CODELINES, l -> StartsWith( l, Concatenation( String( ID9 ), ";" ) ) ), ";" );
    if w[2] <> "2187" or w[3] <> "9107" then Error( "code line" ); fi;
    S := PcGroupCode( Int( w[5] ), 3^9 );
    r := FS39_FastInvariants( S );
    Print( "#I p9.", ID9, ": |Z(S)| = ", r.Z, ", class ", r.class, ", exponent ", r.exponent, ", d(S) = ", r.d,
           ", |S'| = ", r.derived, ", abelian maximal subgroups: ", r.abmax, ", 3-rank ", r.rank3, ", sectional rank ",
           r.secrank, " (", r.ea_visited, " elementary abelian subgroups and ", r.sub_visited, " subgroups visited, ",
           r.ms, " ms)\n" );
od;
Print( "#DONE\n" );
QUIT;
