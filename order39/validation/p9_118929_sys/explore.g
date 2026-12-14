# explore.g (14 December 2026): direct factors of p9.118929 (parent 2187#9107, local p9 loop; same
# proto-essential shape as p9.118932 = C3 x (C3 wr C3) x SmallGroup(81,8)).
#   run (in order39): gap -q -b -l ";/home/user/fusionsystems/order39/../gap" validation/p9_118929_sys/explore.g
SetPrintFormattingStatus( "*stdout*", false );
for pair in [ [ "p9.118929", 51980743867406129000657924529980161 ],
              [ "p9.118932", 103953562634430567056415357686907649 ] ] do
    G := PcGroupCode( pair[2], 19683 );
    df := DirectFactorsOfGroup( G );
    Print( "#D ", pair[1], ": direct factors ", List( df, U -> IdGroup( U ) ), ", |Z| = ", Size( Centre( G ) ),
           ", class ", NilpotencyClassOfGroup( G ), ", exponent ", Exponent( G ), "\n" );
od;
QUIT;
