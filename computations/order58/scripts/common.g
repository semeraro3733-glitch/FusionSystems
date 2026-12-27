#############################################################################
##
##  common.g      Settings for the groups of order 5^8.  The stages are those of ../../order57 (p = 5) and ../../order76
##                (whose scripts do not depend on the prime); this file sets the exponent and the directory.  The look-up tables for
##                GL_n(5) are those of ../../order57/data and the additional tables of ../data (gl6_5x5_table.g).
##
if not IsBound( FS76_N ) then FS76_N := 8; fi;
if not IsBound( FS76_P ) then FS76_P := 5; fi;
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_REPO ) then
    FS76_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "" );
    while FS76_REPO[ Length( FS76_REPO ) ] = '/' do FS76_REPO := FS76_REPO{[ 1 .. Length( FS76_REPO ) - 1 ]}; od;
    FS76_REPO := Concatenation( FS76_REPO{[ 1 .. Length( FS76_REPO ) - Length( "/gap/pkg/FusionSystems" ) ]}, "/computations" );
fi;
if not IsBound( FS76_DIR ) then FS76_DIR := Concatenation( FS76_REPO, "/order58" ); fi;
Read( Concatenation( FS76_REPO, "/order57/scripts/common.g" ) );
FS76_TablePath := function( name )
    local f;
    f := Concatenation( FS76_REPO, "/order58/data/", name );
    if IsExistingFile( f ) then return f; fi;
    return Concatenation( FS57_TABLEDIR, name );
end;
