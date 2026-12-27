# validation of FS39_QuadraticC9Excluded (validation/incomplete_r3c3/quadc9.g, 9 December 2026): the rule on every
# Stage 1a candidate of r3c3.367883, of the two r4c3 groups of ../incomplete_r4c3 (C_9 x 3^5 with transvections) and of
# the 20 groups with systems (data/systems).  It must not fire on an essential subgroup of a known system.
# Run with:  gap -q -b -o 3g -l ";<repo>/gap" scripts/stage2.g validation/incomplete_r3c3/quadc9.g validation/incomplete_r3c3/valid.g
Read( FS39_Path( "validation/incomplete_r4c3/valid_lib.g" ) );
SetInfoLevel( InfoFusionSystems, 0 );
Check := function( lab )
    local S, cheap, c, res, t;
    t := Runtime();
    S := FS39_GroupOfLabel( lab );
    if S = fail then Print( lab, ": no group\n" ); return; fi;
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then Print( lab, ": Stage 1a ", cheap.status, "\n" ); return; fi;
    res := [];
    for c in cheap.cands do
        Add( res, [ LogInt( Size( c.E ), 3 ), Index( Normalizer( S, c.E ), c.E ), IsAbelian( c.E ),
                    IsAbelian( c.E ) and AbelianInvariants( c.E ) = Concatenation( List( [ 1 .. LogInt( Size( c.E ), 3 ) - 2 ], i -> 3 ), [ 9 ] ),
                    FS39_QuadraticC9Excluded( S, c.E ) ] );
    od;
    Print( lab, ": [log|P|, |N:P|, abelian, C9 x 3^r, quadc9] ", res, " (", Runtime() - t, " ms)\n" );
end;
Print( "# the INCOMPLETE group r3c3.367883\n" );
Check( "r3c3.367883" );
Print( "# the two r4c3 groups of ../incomplete_r4c3\n" );
for lab in [ "r4c3.246994975", "r4c3.246995025" ] do Check( lab ); od;
Print( "# the groups with systems\n" );
for f in SortedList( DirectoryContents( "data/systems" ) ) do
    if EndsWith( f, ".g" ) then Check( f{[ 1 .. Length( f ) - 2 ]} ); fi;
od;
QUIT;
