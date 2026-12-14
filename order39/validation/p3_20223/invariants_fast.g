# Invariants of p3.20223 = 3^{1+2}_+ x SmallGroup(729,321) (parent 6561#1379028, unit u2111 of the family p3; the
# local p3 loop found systems on it, Stage 2 resumed by validation/p3_20223/resume.sh), for the tables of Theorem
# Thmp^9 and t:3^9groups, by ../systems_invariants/invariants_fast.g as ../p9_118929_sys/invariants_fast.g.  The code
# is read from data/stage1a/p3/u2111_codes.txt (line ID;6561;1379028;age;code).
#   run from order39/: gap -q -b -o 3g validation/p3_20223/invariants_fast.g > validation/p3_20223/invariants_fast.out
Read( "validation/systems_invariants/invariants_fast.g" );
CODELINES := Filtered( SplitString( StringFile( "data/stage1a/p3/u2111_codes.txt" ), "\n" ), l -> l <> "" );
for ID3 in [ 20223 ] do
    w := SplitString( First( CODELINES, l -> StartsWith( l, Concatenation( String( ID3 ), ";" ) ) ), ";" );
    if w[2] <> "6561" or w[3] <> "1379028" then Error( "code line" ); fi;
    S := PcGroupCode( Int( w[5] ), 3^9 );
    r := FS39_FastInvariants( S );
    Print( "#I p3.", ID3, ": |Z(S)| = ", r.Z, ", class ", r.class, ", exponent ", r.exponent, ", d(S) = ", r.d,
           ", |S'| = ", r.derived, ", abelian maximal subgroups: ", r.abmax, ", 3-rank ", r.rank3, ", sectional rank ",
           r.secrank, " (", r.ea_visited, " elementary abelian subgroups and ", r.sub_visited, " subgroups visited, ",
           r.ms, " ms)\n" );
od;
Print( "#DONE\n" );
QUIT;
