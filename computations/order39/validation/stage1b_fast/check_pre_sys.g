# the pre-filter (prefilter.g) on the groups of order 3^9 with known saturated fusion systems: it must keep all
nkept := 0; nrej := 0; nskip := 0;
for f in SortedList( Filtered( DirectoryContents( FS39_Path( "data/systems" ) ), f -> Length( f ) > 2 and f{[ Length( f ) - 1 .. Length( f ) ]} = ".g" ) ) do
    label := f{[ 1 .. Length( f ) - 2 ]};
    w := SplitString( label, "." );
    if w[1] = "known" then rc := [ "known", 0 ];
    else rc := List( SplitString( w[1]{[ 2 .. Length( w[1] ) ]}, "c" ), Int ); fi;
    if not IsBound( FS39_ReadFamily( rc[1], rc[2] )[ Int( w[2] ) ] ) then
        Print( label, ": not stored here\n" ); nskip := nskip + 1; continue;
    fi;
    S := FS39_Group( rc[1], rc[2], Int( w[2] ) );
    t := Runtime();
    r := FS39_PreFilter1b( S );
    t := Runtime() - t;
    if r = fail then nkept := nkept + 1; Print( label, ": kept (p-class ", PClassPGroup( S ), ", ", t, " ms)\n" );
    else nrej := nrej + 1; Print( "ERROR: ", label, " rejected by the pre-filter: ", r, "\n" ); fi;
od;
Print( "# groups with systems: kept ", nkept, ", rejected ", nrej, ", not stored here ", nskip, "\n" );
