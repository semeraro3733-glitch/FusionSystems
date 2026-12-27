# Stage 2 with checkpoints for the group whose id is in the environment
# variable FS38_DEFERRED_ID (scripts/run_stage2_deferred.sh).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "sglppow" );
Read( FS_Repo( "order38/scripts/stage2_ckpt.g" ) );
FS38_DeferredRun := function( id )
    local dir, r, res;
    dir := FS_Repo( "order38/logs/" );
    r := FS38_Stage2Ckpt( SmallGroup( 6561, id ), Concatenation( "SmallGroup(6561,", String( id ), ")" ),
             Concatenation( dir, "stage2_", String( id ), "_separate.log" ),
             Concatenation( dir, "stage2_", String( id ), "_ckpt.txt" ) );
    res := OutputTextFile( Concatenation( dir, "stage2_", String( id ), "_result.log" ), false );
    SetPrintFormattingStatus( res, false );
    AppendTo( res, id, ";", Length( r.descriptions ), ";", r.time, ";", JoinStringsWithSeparator( r.descriptions, " | " ),
              function() if r.incomplete then return ";INCOMPLETE"; else return ""; fi; end(), "\n" );
    CloseStream( res );
end;
FS38_DeferredRun( Int( GAPInfo.SystemEnvironment.FS38_DEFERRED_ID ) );
QUIT;
