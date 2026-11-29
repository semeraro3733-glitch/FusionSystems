SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "ctbllib" );
for name in [ "A6", "2.A6", "M11", "L3(4)", "2.L3(4)", "4_1.L3(4)", "4_2.L3(4)", "2^2.L3(4)", "(2x4).L3(4)", "4^2.L3(4)", "(2^2x4).L3(4)" ] do
    t := CharacterTable( name );
    if t = fail then Print( "#B ", name, ": no table\n" ); continue; fi;
    b := t mod 3;
    if b = fail then Print( "#B ", name, ": no 3-modular table\n" ); continue; fi;
    Print( "#B ", name, ": 3-modular degrees ", SortedList( List( Irr( b ), d -> d[1] ) ), "\n" );
od;
