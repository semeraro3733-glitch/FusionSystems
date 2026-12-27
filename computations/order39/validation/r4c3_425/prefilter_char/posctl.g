# Positive control for the prefilter of Stage 1b (scripts/stage1b.g, 8 December 2026): every group with known
# systems in data/systems whose family is stored here; each of p-class > 2 must be kept.
# Run with:  gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g validation/r4c3_425/prefilter_char/posctl.g
SetPrintFormattingStatus( "*stdout*", false );
for f in SortedList( Filtered( DirectoryContents( FS39_Path( "data/systems" ) ), f -> Length( f ) > 2 and f{[ Length( f ) - 1 .. Length( f ) ]} = ".g" ) ) do
    label := f{[ 1 .. Length( f ) - 2 ]};
    w := SplitString( label, "." );
    if w[1] = "known" then rc := [ "known", 0 ]; else rc := List( SplitString( w[1]{[ 2 .. Length( w[1] ) ]}, "c" ), Int ); fi;
    fam := CALL_WITH_CATCH( FS39_ReadFamily, rc );
    if not fam[1] or not IsBound( fam[2][ Int( w[2] ) ] ) then Print( label, ": not stored here\n" ); continue; fi;
    S := FS39_Group( rc[1], rc[2], Int( w[2] ) );
    if PClassPGroup( S ) = 2 then Print( label, ": p-class 2, not tested\n" ); continue; fi;
    t := Runtime();
    pre := CALL_WITH_CATCH( FS39_PreFilter1b, [ S ] );
    t := Runtime() - t;
    if not pre[1] then Print( label, ": ERROR in the prefilter: ", pre[2], "\n" );
    elif pre[2] = fail then Print( label, ": kept (", t, " ms)\n" );
    else Print( label, ": REJECTED (wrong!): ", pre[2], " (", t, " ms)\n" ); fi;
od;
QUIT;
