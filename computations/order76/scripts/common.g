#############################################################################
##
##  common.g      Settings shared by the scripts of the classification of
##                the saturated fusion systems F with O_p(F) = 1 and
##                O^p(F) = F on the groups of order p^n, here p = 7, n = 6.
##
##  The scripts are those of order38/scripts (p = 3, n = 8) made independent
##  of the prime.  Before reading, the following variables may be set:
##    FS76_P    the prime (default 7),
##    FS76_N    the exponent (default 6),
##    FS76_DIR  the directory for data/, logs/ and tables/ (default: the
##              directory order76 of the repository; the validation runs for
##              other orders use order76/validation/<p>_<n>).
##  The repository is found from the directory of the package, which must be
##  loaded from <repository>/gap/pkg/FusionSystems
##  (gap -l ";<repository>/gap").
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_P ) then FS76_P := 7; fi;
if not IsBound( FS76_N ) then FS76_N := 6; fi;
if not IsBound( FS76_REPO ) then
    FS76_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "" );
    # .../../gap/pkg/FusionSystems/ -> the repository
    while FS76_REPO[ Length( FS76_REPO ) ] = '/' do FS76_REPO := FS76_REPO{[ 1 .. Length( FS76_REPO ) - 1 ]}; od;
    FS76_REPO := Concatenation( FS76_REPO{[ 1 .. Length( FS76_REPO ) - Length( "/gap/pkg/FusionSystems" ) ]}, "/computations" );
fi;
if not IsBound( FS76_DIR ) then FS76_DIR := Concatenation( FS76_REPO, "/order76" ); fi;
FS76_ORDER := FS76_P^FS76_N;
FS76_F := GF( FS76_P );
FS76_Path := function( arg )
    return Concatenation( FS76_DIR, "/", Concatenation( arg ) );
end;
# the tables of subgroups of GL_n(p) are in the data directory of the prime
FS76_TablePath := function( name )
    if FS76_P = 7 then return Concatenation( FS76_REPO, "/order76/data/", name ); fi;
    return Concatenation( FS76_REPO, "/order76/validation/tables_p", String( FS76_P ), "/", name );
end;
# append one line to a file without line wrapping
FS76_AppendLine := function( file, line )
    local out;
    out := OutputTextFile( file, true ); SetPrintFormattingStatus( out, false );
    AppendTo( out, line, "\n" );
    CloseStream( out );
end;
FS76_PName := String( FS76_P );
