#############################################################################
##
##  stage1b.g     Stage 1b for the groups of order 5^n: the functions of
##                ../order76/scripts/stage1b.g with the settings of
##                common.g and the additional tests of tests5.g.
##
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order57/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/stage1b.g" ) );
Read( Concatenation( FS76_REPO, "/order57/scripts/tests5.g" ) );
