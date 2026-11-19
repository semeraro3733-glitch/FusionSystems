##  Stage 1a (FS38_Cheap) on random members of the 2187#9302 family (sample.g); one line per group:
##  k;status;reason or invariants;candidates;parameters;ms
Read( "r6c3_9302/sample.g" );
FS39_9302Sample := function( n, seed, outfile )
    local k, par, S, t, res, line;
    Reset( GlobalMersenneTwister, seed );
    for k in [ 1 .. n ] do
        par := FS39_9302Random();
        S := FS39_9302PcGroup( par );
        if S = fail then Error( "inconsistent parameters" ); fi;
        t := Runtime();
        res := FS38_Cheap( S );
        line := Concatenation( String( k ), ";", FS38_Line( k, res ) );
        line := Concatenation( line, ";", ReplacedString( String( par ), " ", "" ), ";", String( Runtime() - t ) );
        FS39_AppendLine( outfile, line );
    od;
end;
