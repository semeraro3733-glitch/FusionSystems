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
