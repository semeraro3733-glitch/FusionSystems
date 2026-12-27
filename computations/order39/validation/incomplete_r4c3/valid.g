# validation of FS39_Transvection32SectionExcluded (scripts/transvection.g.new, 8 December 2026)
# (uses FS39_Transvection32SectionExcluded of scripts/transvection.g)
FS39_CodeOf := function( fam, idx )
    local f, line, w, files;
    files := [ Concatenation( "work/recompute/", fam, ".", String( idx ), "_codes.txt" ) ];
    if IsDirectoryPath( Concatenation( "data/stage1a/", fam ) ) then
        Append( files, List( Filtered( DirectoryContents( Concatenation( "data/stage1a/", fam ) ), x -> EndsWith( x, "_codes.txt" ) ),
                             x -> Concatenation( "data/stage1a/", fam, "/", x ) ) );
    fi;
    for f in files do
        if not IsExistingFile( f ) then continue; fi;
        for line in SplitString( StringFile( f ), "\n" ) do
            w := SplitString( line, ";" );
            if Length( w ) >= 5 and w[1] = String( idx ) then return Int( w[5] ); fi;
        od;
    od;
    return fail;
end;
FS39_GroupOfLabel := function( lab )
    local w, fam, idx, r, c, code;
    w := SplitString( lab, "." ); fam := w[1]; idx := Int( w[2] );
    if fam = "known" then return FS39_Group( "known", 0, idx ); fi;
    r := Int( fam{[ 2 ]} ); c := Int( fam{[ 4 .. Length( fam ) ]} );
    if IsExistingFile( FS39_Path( "data/groups/", fam, ".txt" ) ) and IsBound( FS39_ReadFamily( r, c )[ idx ] ) then return FS39_Group( r, c, idx ); fi;
    code := FS39_CodeOf( fam, idx );
    if code = fail then return fail; fi;
    return PcGroupCode( code, 3^9 );
end;
Check := function( lab, old )
    local S, cheap, c, o, n, res;
    S := FS39_GroupOfLabel( lab );
    if S = fail then Print( lab, ": no group\n" ); return; fi;
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then Print( lab, ": Stage 1a ", cheap.status, "\n" ); return; fi;
    res := [];
    for c in cheap.cands do
        n := FS39_Transvection32SectionExcluded( S, c.E );
        if old then o := FS39_Transvection32Excluded( S, c.E ); else o := "-"; fi;
        Add( res, [ LogInt( Size( c.E ), 3 ), Index( Normalizer( S, c.E ), c.E ), IsAbelian( c.E ), o, n ] );
    od;
    Print( lab, ": [log|P|, |N:P|, abelian, old, new] ", res, "\n" );
end;
SetInfoLevel( InfoFusionSystems, 0 );
Print( "# the two INCOMPLETE groups\n" );
for lab in [ "r4c3.246994975", "r4c3.246995025" ] do Check( lab, true ); od;
Print( "# the r6c3 groups where the old rule fired\n" );
for i in [ 49865, 50977, 50978, 50979, 50980, 51242, 51243, 51244, 51476, 51479 ] do Check( Concatenation( "r6c3.", String( i ) ), true ); od;
Print( "# the groups with systems\n" );
for f in SortedList( DirectoryContents( "data/systems" ) ) do
    if EndsWith( f, ".g" ) then Check( f{[ 1 .. Length( f ) - 2 ]}, false ); fi;
od;
QUIT;
