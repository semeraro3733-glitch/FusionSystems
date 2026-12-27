#############################################################################
##
##  common.g      Settings for the classification of the saturated fusion systems F with O_7(F) = 1 and O^7(F) = F on the 113147 groups of order 7^7.
##
##  The stages are those of ../../order76 and ../../order57 (whose scripts do not depend on the prime).  The look-up tables for GL_n(7) are in ../../order76/data.
##  FS76_N and FS76_DIR may be set before reading (validation runs).
##
if not IsBound( FS76_P ) then FS76_P := 7; fi;
if not IsBound( FS76_N ) then FS76_N := 7; fi;
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_REPO ) then
    FS76_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "" );
    while FS76_REPO[ Length( FS76_REPO ) ] = '/' do FS76_REPO := FS76_REPO{[ 1 .. Length( FS76_REPO ) - 1 ]}; od;
    FS76_REPO := Concatenation( FS76_REPO{[ 1 .. Length( FS76_REPO ) - Length( "/gap/pkg/FusionSystems" ) ]}, "/computations" );
fi;
if not IsBound( FS76_DIR ) then FS76_DIR := Concatenation( FS76_REPO, "/order77" ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/common.g" ) );
