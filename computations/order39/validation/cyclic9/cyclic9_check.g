# Check of FS39_CyclicJordanExcluded (scripts/transvection.g, 23 November 2026) on the groups with
# fusion systems (O_3(F) = 1) used for the checks of the U-test: for every Stage 1a candidate E,
# whether the test excludes it (it must not exclude a class containing an essential subgroup).
SetInfoLevel( InfoFusionSystems, 0 );
out := "validation/cyclic9/check.txt";
PrintTo( out, "" );
chk := function( S, label )
    local cheap, c, ex, nonab, c9;
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then FS39_AppendLine( out, Concatenation( label, ": rejected by Stage 1a (", cheap.reason, ")" ) ); return; fi;
    ex := []; nonab := 0; c9 := 0;
    for c in cheap.cands do
        if not IsElementaryAbelian( c.E ) then nonab := nonab + 1; fi;
        if c.type = "C9" then c9 := c9 + 1; fi;
        if FS39_CyclicJordanExcluded( S, c.E ) then Add( ex, [ c.order, c.index, c.type ] ); fi;
    od;
    FS39_AppendLine( out, Concatenation( label, ": ", String( Length( cheap.cands ) ), " candidates (", String( nonab ), " not elementary abelian, ",
                                         String( c9 ), " of type C9); excluded by the test: ", String( ex ) ) );
end;
for x in [ [ "known", 0, 6 ], [ "known", 0, 5 ], [ "known", 0, 1 ], [ "known", 0, 2 ], [ "known", 0, 3 ],
           [ 4, 5, 23618 ], [ 4, 5, 23620 ], [ 4, 5, 23622 ], [ 4, 5, 23638 ], [ 4, 5, 23640 ], [ 2, 8, 3 ] ] do
    chk( FS39_Group( x[1], x[2], x[3] ), FS39_Label( x[1], x[2], x[3] ) );
od;
LoadPackage( "sglppow" );
for x in [ 2221, 528387, 528472, 704128, 704148, 798624, 1387745 ] do
    chk( SmallGroup( 6561, x ), Concatenation( "6561#", String( x ) ) );
od;
# and the two groups it is meant for
for x in [ 3034, 3076 ] do chk( FS39_Group( 3, 5, x ), FS39_Label( 3, 5, x ) ); od;
QUIT;
