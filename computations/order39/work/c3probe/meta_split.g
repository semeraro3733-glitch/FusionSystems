SetPrintFormattingStatus( "*stdout*", false );
Read( "data/grps39_class_matrix.g" );
for r in [ 3, 4, 5 ] do
    pl := GRPS39_CLASS_MATRIX[r][3];
    for lim in [ 10^5, 10^6, 10^7 ] do
        small := Filtered( pl, x -> x[3] <= lim );
        Print( "r", r, "c3: parents with at most ", lim, " descendants: ", Length( small ), " parents, ", Sum( small, x -> x[3] ), " groups\n" );
    od;
    big := Filtered( pl, x -> x[3] > 10^6 );
    Print( "  parents with more than 10^6: ", List( big, x -> [ x[1], x[2], x[3] ] ), "\n" );
od;
QUIT;
