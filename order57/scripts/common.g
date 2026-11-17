#############################################################################
##
##  common.g      Settings for the classification of the saturated fusion
##                systems F with O_5(F) = 1 and O^5(F) = F on the 34297
##                groups of order 5^7.
##
##  The stages are those of ../order76 (whose scripts do not depend on the
##  prime): this file sets the prime, the exponent and the directories and
##  then reads ../order76/scripts/common.g.  The look-up tables for GL_n(5)
##  are in order57/data.  FS76_DIR may be set before reading (the validation
##  runs on the orders 5^3, ..., 5^6 use order57/validation/5_<n>).
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_P ) then FS76_P := 5; fi;
if not IsBound( FS76_N ) then FS76_N := 7; fi;
if not IsBound( FS76_REPO ) then
    FS76_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "" );
    while FS76_REPO[ Length( FS76_REPO ) ] = '/' do FS76_REPO := FS76_REPO{[ 1 .. Length( FS76_REPO ) - 1 ]}; od;
    FS76_REPO := FS76_REPO{[ 1 .. Length( FS76_REPO ) - Length( "/gap/pkg/FusionSystems" ) ]};
fi;
if not IsBound( FS76_DIR ) then FS76_DIR := Concatenation( FS76_REPO, "/order57" ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/common.g" ) );
# the tables of subgroups of GL_n(5)
FS57_TABLEDIR := Concatenation( FS76_REPO, "/order57/data/" );
FS76_TablePath := function( name )
    return Concatenation( FS57_TABLEDIR, name );
end;
