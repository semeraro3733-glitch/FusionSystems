#############################################################################
##
##  stage1b.g   Stage 1b (the tests with automorphism groups of
##              ../order38/scripts/stage1b.g, FS38_Stage1b) for survivors of
##              Stage 1a among the groups of a family of order 3^9.
##
##  One line per group (the format of ../order38: FS38_Stage1bLine, with the
##  index of the group in its family) is appended to the output file.
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/stage1b.g -c 'FS39_RunStage1b( 2, 7, [ 3, 5 ], "data/stage1b/r2c7.txt" ); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/common.g" ) );
Read( Concatenation( FS39_REPO, "/order38/scripts/stage1b.g" ) );

FS39_RunStage1b := function( r, c, indices, file )
    local fam, idx, S, res, line, old, t;
    fam := FS39_ReadFamily( r, c );
    old := BreakOnError; BreakOnError := false;
    for idx in indices do
        S := PcGroupCode( fam[ idx ].code, FS39_ORDER );
        t := Runtime();
        res := CALL_WITH_CATCH( FS38_Stage1b, [ S ] );
        if res[1] then
            line := FS38_Stage1bLine( idx, res[2] );
        else
            line := Concatenation( String( idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ), ";", String( Runtime() - t ) );
        fi;
        FS39_AppendLine( file, line );
    od;
    BreakOnError := old;
end;
