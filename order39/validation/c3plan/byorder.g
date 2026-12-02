SetPrintFormattingStatus( "*stdout*", false );
Read( "data/grps39_class_matrix.g" );
for r in [ 3, 4, 5, 6 ] do
    pl := GRPS39_CLASS_MATRIX[r][3];
    Print( "r", r, "c3: ", Length( pl ), " parents, ", Sum( pl, x -> x[3] ), " groups\n" );
    for o in Set( List( pl, x -> x[1] ) ) do
        l := Filtered( pl, x -> x[1] = o );
        Print( "  parent order ", o, ": ", Length( l ), " parents, ", Sum( l, x -> x[3] ), " groups, max ", Maximum( List( l, x -> x[3] ) ), "\n" );
    od;
od;
QUIT;
