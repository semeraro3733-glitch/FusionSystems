# Positive control for FS39_CharacteristicSubgroupTestCands (scripts/stage1b.g, 8 December 2026, 22:30 UTC): on the
# groups with known systems of p-class > 2 (as posctl.g and posctl2.g), the candidates left by pattern32.g and
# e34.g, the new test and the package test FS_CharacteristicSubgroupTest; both must be false.
# Run with:  gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g validation/r4c3_425/prefilter_char/posctl3.g
SetPrintFormattingStatus( "*stdout*", false );
Read( "validation/r4c3_425/prefilter_char/autrec_fn.g" );
groups := [];
for f in SortedList( Filtered( DirectoryContents( FS39_Path( "data/systems" ) ), f -> Length( f ) > 2 and f{[ Length( f ) - 1 .. Length( f ) ]} = ".g" ) ) do
    label := f{[ 1 .. Length( f ) - 2 ]};
    w := SplitString( label, "." );
    if w[1] = "known" then rc := [ "known", 0 ]; else rc := List( SplitString( w[1]{[ 2 .. Length( w[1] ) ]}, "c" ), Int ); fi;
    fam := CALL_WITH_CATCH( FS39_ReadFamily, rc );
    if not fam[1] or not IsBound( fam[2][ Int( w[2] ) ] ) then continue; fi;
    Add( groups, [ label, FS39_Group( rc[1], rc[2], Int( w[2] ) ) ] );
od;
for line in SplitString( StringFile( "validation/r4c3_425/prefilter_char/posctl2_in.txt" ), "\n" ) do
    if Length( line ) = 0 then continue; fi;
    w := SplitString( line, ";" );
    Add( groups, [ w[1], PcGroupCode( Int( w[2] ), 3^9 ) ] );
od;
for x in groups do
    label := x[1]; S := x[2];
    if PClassPGroup( S ) = 2 then Print( label, ": p-class 2, not tested\n" ); continue; fi;
    r := FS38_Cheap( S );
    if r.status <> "survive" then Print( label, ": Stage 1a rejects (wrong!)\n" ); continue; fi;
    r := rec( status := r.status, inv := r.inv, cands := List( r.cands, function( c )
             local d;
             d := ShallowCopy( c );
             d.E := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
             return d;
         end ) );
    f := FS39_Pattern32Filter( S, r );
    if f <> fail then if f.status = "reject" then Print( label, ": pattern32 rejects (wrong!)\n" ); continue; fi; r := f.cheap; fi;
    g := FS39_E34Filter( S, r );
    if g <> fail then if g.status = "reject" then Print( label, ": e34 rejects (wrong!)\n" ); continue; fi; r := g.cheap; fi;
    h := FS_AutHandle( S );
    t0 := Runtime();
    cnew := FS39_CharacteristicSubgroupTestCands( r.cands, S );
    t1 := Runtime();
    cold := FS_CharacteristicSubgroupTest( List( r.cands, c -> c.E ), S );
    t2 := Runtime();
    Print( label, ": new ", cnew, " (", t1 - t0, " ms), package ", cold, " (", t2 - t1, " ms), ", Length( r.cands ), " candidates, orders ",
           List( r.cands, c -> Size( c.E ) ), "\n" );
od;
QUIT;
