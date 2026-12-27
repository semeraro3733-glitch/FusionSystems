#############################################################################
##
##  recompute_group.g   Stage 1a and Stage 2 here for one group of a large
##                      family given by its global index (as in the units and
##                      the helper reports), e.g. for the groups with an I
##                      record or with systems in a helper report (HELPERS.md).
##
##  The group is generated again from its parent and age (GRPS39 metadata and
##  scripts/unit1a.g), its Stage 1a line is written to
##  work/recompute/<label>_1a.txt, and if it survives, Stage 2 is run with the
##  current scripts and written as for FS39_RunStage2: logs/stage2_<label>.log,
##  logs/stage2_<label>_result.log (and data/systems/<label>.g if there are
##  systems).
##
##  usage: gap -q -b -o 10g -l ";<repo>/gap" scripts/stage2.g scripts/unit1a.g scripts/recompute_group.g \
##             -c 'FS39_RecomputeGroup( 5, 4, 338435 ); QUIT;'
##
FS39_RecomputeGroup := function( r, c, idx )
    local plist, offsets, k, age, label, dir, out, codes, line, code, S, res, rline, f, o, i;
    plist := GRPS39_CLASS_MATRIX[r][c];
    offsets := [ 0 ];
    for k in [ 1 .. Length( plist ) ] do offsets[k + 1] := offsets[k] + plist[k][3]; od;
    k := First( [ 1 .. Length( plist ) ], j -> offsets[j] < idx and idx <= offsets[j + 1] );
    age := idx - offsets[k];
    label := FS39_Label( r, c, idx );
    dir := FS39_Path( "work/recompute" );
    Exec( Concatenation( "mkdir -p ", dir ) );
    out := Concatenation( dir, "/", label, "_1a.txt" ); codes := Concatenation( dir, "/", label, "_codes.txt" );
    if IsExistingFile( out ) then RemoveFile( out ); fi;
    if IsExistingFile( codes ) then RemoveFile( codes ); fi;
    FS39_RunUnit( r, c, [ [ k, age, age ] ], out, codes );
    line := SplitString( StringFile( out ), "\n" )[1];
    Print( label, ": Stage 1a: ", line{[ 1 .. Minimum( 150, Length( line ) ) ]}, "\n" );
    if not IsExistingFile( codes ) then return; fi;
    code := Int( SplitString( SplitString( StringFile( codes ), "\n" )[1], ";" )[5] );
    S := PcGroupCode( code, FS39_ORDER );
    res := FS39_Stage2( S, Concatenation( "the group ", label, " of order 3^9 (parent ", String( plist[k][1] ), ";", String( plist[k][2] ),
                                           ", age ", String( age ), ")" ),
                        FS39_Path( "logs/stage2_", label, ".log" ), FS39_Path( "logs/stage2_", label, "_ckpt.txt" ) );
    rline := Concatenation( label, ";", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ) );
    if res.incomplete then rline := Concatenation( rline, ";INCOMPLETE" ); fi;
    PrintTo( FS39_Path( "logs/stage2_", label, "_result.log" ), "" );
    FS39_AppendLine( FS39_Path( "logs/stage2_", label, "_result.log" ), rline );
    if Length( res.data ) > 0 then
        f := FS39_Path( "data/systems/", label, ".g" );
        o := OutputTextFile( f, false ); SetPrintFormattingStatus( o, false );
        AppendTo( o, "# the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on the group ", label, " of order 3^9 (code ", String( code ), ")\n" );
        AppendTo( o, "FS39_SYSTEMS := [\n" );
        for i in [ 1 .. Length( res.data ) ] do
            AppendTo( o, "rec( desc := \"", res.descriptions[i], "\",\n     data := ", res.data[i], " ),\n" );
        od;
        AppendTo( o, "];\n" );
        CloseStream( o );
    fi;
    Print( label, ": ", rline{[ 1 .. Minimum( 200, Length( rline ) ) ]}, "\n" );
end;
