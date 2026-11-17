#############################################################################
##
##  stage1a.g   Stage 1a (the cheap necessary conditions of
##              ../order38/scripts/reduce.g, FS38_Cheap) for the groups of a
##              family of groups of order 3^9.
##
##  One line per group is appended to the output file:
##      index;reject;reason;ms          or
##      index;survive;invariants;candidates;ms
##  (the format of ../order38: FS38_Line), index being the number of the
##  group in its family (data/groups/r<rank>c<pclass>.txt).
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/stage1a.g -c 'FS39_RunStage1a( 2, 7, 1, 1, 984, "data/stage1a/r2c7.txt" ); QUIT;'
##         (the indices a, a+step, ..., <= b)
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/common.g" ) );
Read( Concatenation( FS39_REPO, "/order38/scripts/reduce.g" ) );

FS39_RunStage1a := function( r, c, a, step, b, file )
    local fam, idx, S, res, t, line, old;
    fam := FS39_ReadFamily( r, c );
    b := Minimum( b, Length( fam ) );
    if b < a then return; fi;
    b := b - ( ( b - a ) mod step );
    old := BreakOnError; BreakOnError := false;
    for idx in [ a, a + step .. b ] do
        S := PcGroupCode( fam[ idx ].code, FS39_ORDER );
        t := Runtime();
        res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
        if res[1] then
            line := FS38_Line( idx, res[2] );
        else
            line := Concatenation( String( idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
        fi;
        FS39_AppendLine( file, Concatenation( line, ";", String( Runtime() - t ) ) );
    od;
    BreakOnError := old;
end;
