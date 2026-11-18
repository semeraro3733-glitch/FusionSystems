#############################################################################
##
##  common.g   Groups of order 3^9 from the family files, and the settings
##             shared by the stages.
##
##  The stages use the functions of the classification for the order 3^8
##  (../order38/scripts: FS38_Cheap, the tables for GL_n(3), n <= 6, ...),
##  which take a group S and do not depend on its order except where noted
##  in README.md.
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS39_REPO ) then
    FS39_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "" );
    while FS39_REPO[ Length( FS39_REPO ) ] = '/' do FS39_REPO := FS39_REPO{[ 1 .. Length( FS39_REPO ) - 1 ]}; od;
    FS39_REPO := FS39_REPO{[ 1 .. Length( FS39_REPO ) - Length( "/gap/pkg/FusionSystems" ) ]};
fi;
if not IsBound( FS39_DIR ) then FS39_DIR := Concatenation( FS39_REPO, "/order39" ); fi;
FS39_ORDER := 3^9;

FS39_Path := function( arg )
    return Concatenation( FS39_DIR, "/", Concatenation( arg ) );
end;

# (a family is given by its rank r and p-class c, or by a name r, e.g. "known")
FS39_FamilyName := function( r, c )
    if IsString( r ) then return r; fi;
    return Concatenation( "r", String( r ), "c", String( c ) );
end;

# the family (rank r, p-class c): a list of records rec( idx, porder, pid, age, code )
FS39_FamilyCache := rec();
FS39_ReadFamily := function( r, c )
    local name, res, line, w, files, f;
    name := FS39_FamilyName( r, c );
    if IsBound( FS39_FamilyCache.( name ) ) then return FS39_FamilyCache.( name ); fi;
    res := [];
    files := [ FS39_Path( "data/groups/", name, ".txt" ) ];
    if not IsExistingFile( files[1] ) and IsDirectoryPath( FS39_Path( "data/stage1a/", name ) ) then
        # a family treated in units (scripts/run_units.sh) whose Stage 1a is not
        # finished: the survivors of the finished units, from their code files
        files := List( Filtered( DirectoryContents( FS39_Path( "data/stage1a/", name ) ),
                                 f -> Length( f ) > 10 and f{[ Length( f ) - 9 .. Length( f ) ]} = "_codes.txt" ),
                       f -> FS39_Path( "data/stage1a/", name, "/", f ) );
    fi;
    for f in files do
        for line in SplitString( StringFile( f ), "\n" ) do
            if Length( line ) = 0 then continue; fi;
            w := SplitString( line, ";" );
            res[ Int( w[1] ) ] := rec( idx := Int( w[1] ), porder := Int( w[2] ), pid := Int( w[3] ), age := Int( w[4] ), code := Int( w[5] ) );
        od;
    od;
    FS39_FamilyCache.( name ) := res;
    return res;
end;

# the group number idx of the family (rank r, p-class c), and its label
FS39_Group := function( r, c, idx )
    return PcGroupCode( FS39_ReadFamily( r, c )[ idx ].code, FS39_ORDER );
end;
FS39_Label := function( r, c, idx )
    return Concatenation( FS39_FamilyName( r, c ), ".", String( idx ) );
end;

# the automorphism groups of extraspecial candidates without autpgrp
Read( FS39_Path( "scripts/extraspecial.g" ) );

# append one line to a file without line wrapping
FS39_AppendLine := function( file, line )
    local out;
    out := OutputTextFile( file, true ); SetPrintFormattingStatus( out, false );
    AppendTo( out, line, "\n" );
    CloseStream( out );
end;
