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
    FS39_REPO := Concatenation( FS39_REPO{[ 1 .. Length( FS39_REPO ) - Length( "/gap/pkg/FusionSystems" ) ]}, "/computations" );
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

# Aut(S) computed in advance for the groups of a family, in data/aut/<family>.txt (29 November 2026;
# for q9302 by r6c3_9302/aut_ladder.g, since autpgrp needs up to several hours for some of these
# groups): one line per group, index;|Stab|;|Aut(S)|;glOrder;agOrder;glAutos;agAutos, the automorphisms
# as the images of the family pcgs of PcGroupCode( code ) (exponents, one digit each).  The record in
# the format of AutomorphismGroupPGroup is set as the attribute FSAutRec of S, which FS_AutHandle and
# FS_FrattiniActionData then use instead of calling autpgrp.  Returns true if a record was set.
FS39_AutFileCache := rec();
FS39_PresetAut := function( name, idx, S )
    local file, tab, line, w, pG, n, auts, agOrder, glOrder, r;
    if not IsBound( FS39_AutFileCache.( name ) ) then
        file := FS39_Path( "data/aut/", name, ".txt" );
        if IsExistingFile( file ) then
            tab := [];
            for line in SplitString( StringFile( file ), "\n" ) do
                if Length( line ) = 0 or line[1] = '#' then continue; fi;
                tab[ Int( line{[ 1 .. Position( line, ';' ) - 1 ]} ) ] := line;
            od;
            FS39_AutFileCache.( name ) := tab;
        else
            FS39_AutFileCache.( name ) := false;
        fi;
    fi;
    tab := FS39_AutFileCache.( name );
    if tab = false or not IsBound( tab[ idx ] ) then return false; fi;
    w := SplitString( tab[ idx ], ";" );
    if Length( w ) = 6 then Add( w, "" ); fi;
    glOrder := Int( w[4] );
    agOrder := List( SplitString( w[5], "," ), Int );
    pG := FamilyPcgs( S ); n := Length( pG );
    # (PGAutomorphism needs the filter IsPGroup to be known)
    if not IsPGroup( S ) then Error( "FS39_PresetAut: not a p-group" ); fi;
    auts := s -> List( SplitString( s, "," ), a -> PGAutomorphism( S, pG, List( [ 0 .. n - 1 ], i ->
                PcElementByExponentsNC( pG, List( a{[ n * i + 1 .. n * i + n ]}, ch -> IntChar( ch ) - 48 ) ) ) ) );
    r := rec( glAutos := auts( w[6] ), glOrder := glOrder, glOper := [], agOrder := agOrder, group := S,
              agAutos := auts( w[7] ), one := IdentityPGAutomorphism( S ), size := Int( w[3] ) );
    if Length( r.agAutos ) <> Length( agOrder ) or glOrder * Product( agOrder ) <> r.size or ( glOrder = 1 ) <> ( r.glAutos = [] ) then
        Error( "FS39_PresetAut: the line of ", name, ".", idx, " is inconsistent" );
    fi;
    SetFSAutRec( S, r );
    return true;
end;

# the group number idx of the family (rank r, p-class c), and its label
FS39_Group := function( r, c, idx )
    local S;
    S := PcGroupCode( FS39_ReadFamily( r, c )[ idx ].code, FS39_ORDER );
    FS39_PresetAut( FS39_FamilyName( r, c ), idx, S );
    return S;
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
