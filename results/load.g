#############################################################################
##
##  load.g   Access to the saturated fusion systems in this directory from GAP.  See README.md.
##
##  Start GAP with the package FusionSystems of this repository,
##      gap -l ";<repository>/gap"
##  and read this file.  Then:
##
##    FusionResultsGroups( "3_8" );                 the names of the groups in the directory 3_8, with the numbers of fusion systems
##    r := FusionResults( "3_8", "2221" );          the record for the group in 3_8/2221.g:  r.group (a pc group S), r.name, r.descriptions, r.number (of systems), r.data
##    F := FusionResult( "3_8", "2221", 4 );        the fourth fusion system on this group, as a fusion system of the package FusionSystems
##
if LoadPackage( "FusionSystems", false ) <> true then Error( "the package FusionSystems was not found: start GAP with  gap -l \";<repository>/gap\"" ); fi;

if not IsBound( FUSION_RESULTS_DIR ) then
    FUSION_RESULTS_DIR := Filename( DirectoriesPackageLibrary( "FusionSystems", "" ), "../../../results/load.g" );
    if FUSION_RESULTS_DIR = fail then Error( "set FUSION_RESULTS_DIR to the path of the directory results before reading load.g" ); fi;
    FUSION_RESULTS_DIR := FUSION_RESULTS_DIR{[ 1 .. Length( FUSION_RESULTS_DIR ) - Length( "/load.g" ) ]};
fi;
FUSION_RESULTS_CACHE := rec();;

FusionResults := function( order, name )
    local key, r;
    if IsInt( name ) then name := String( name ); fi;
    key := Concatenation( order, "/", name );
    if not IsBound( FUSION_RESULTS_CACHE.( key ) ) then
        r := ReadAsFunction( Concatenation( FUSION_RESULTS_DIR, "/", key, ".g" ) )();
        FUSION_RESULTS_CACHE.( key ) := rec( group := PcGroupCode( r.code, r.order ), name := r.name, number := Length( r.systems ),
                                             descriptions := List( r.systems, x -> x.desc ), data := r.systems );
    fi;
    return FUSION_RESULTS_CACHE.( key );
end;;

FusionResultsGroups := function( order )
    local d, names;
    d := Concatenation( FUSION_RESULTS_DIR, "/", order );
    if not IsDirectoryPath( d ) then Error( "there is no directory ", d ); fi;
    names := Filtered( DirectoryContents( d ), f -> Length( f ) > 2 and f{[ Length( f )-1, Length( f ) ]} = ".g" );
    names := List( names, f -> f{[ 1 .. Length( f )-2 ]} );
    SortBy( names, n -> [ Length( n ), n ] );
    return List( names, n -> [ n, FusionResults( order, n ).number ] );
end;;

FusionResult := function( order, name, j )
    local r, S, pc, el, d, autS, ess, auts, e, gens, E;
    r := FusionResults( order, name );
    if not j in [ 1 .. r.number ] then Error( "there are ", r.number, " fusion systems on this group" ); fi;
    S := r.group;  pc := AsList( Pcgs( S ) );  d := r.data[j];
    el := v -> PcElementByExponents( Pcgs( S ), v );
    autS := List( d.autS, a -> GroupHomomorphismByImages( S, S, pc, List( a, el ) ) );
    ess := [];  auts := [];
    for e in d.ess do
        gens := List( e.gens, el );
        E := Subgroup( S, gens );
        Add( ess, E );
        Add( auts, List( e.auts, a -> GroupHomomorphismByImages( E, E, gens, List( a, el ) ) ) );
    od;
    if fail in autS or ForAny( auts, a -> fail in a ) then Error( "a map in the file ", order, "/", name, ".g is not a homomorphism" ); fi;
    return FusionSystem( S, autS, ess, auts );
end;;
