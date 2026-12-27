#############################################################################
##
##  profile1a.g   Timing of the generation (anupq) and of Stage 1a
##                (FS38_Cheap, with its stage timers) on the descendants of
##                single parents of a family.
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/profile1a.g -c 'FS39_Profile( 3, 4, [ 1, 500 ], 40 ); QUIT;'
##         (family rank 3, p-class 4; parents number 1 and 500 of the GRPS39
##          list; at most 40 descendants of each)
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1a.g" ) );
LoadPackage( "anupq", false );
Read( FS39_Path( "data/grps39_class_matrix.g" ) );

FS39_Profile := function( r, c, parents, nmax )
    local k, x, P, t, desc, n, i, res, tg, t1, reasons, nm;
    for k in parents do
        x := GRPS39_CLASS_MATRIX[r][c][k];
        P := SmallGroup( x[1], x[2] );
        t := Runtime();
        desc := PqDescendants( P : StepSize := 9 - LogInt( x[1], 3 ) );
        tg := Runtime() - t;
        n := Minimum( nmax, Length( desc ) );
        FS38_ResetTimers();
        reasons := [];
        t := Runtime();
        for i in [ 1 .. n ] do
            res := FS38_Cheap( Image( IsomorphismPcGroup( desc[i] ) ) );
            if res.status = "reject" then Add( reasons, res.reason ); else Add( reasons, "SURVIVE" ); fi;
        od;
        t1 := Runtime() - t;
        Print( "r", r, "c", c, " parent ", k, " (", x[1], "#", x[2], ", ", x[3], " descendants): generation ", tg, " ms (", Int( tg / Length( desc ) ), " ms per group); ",
               "Stage 1a on ", n, ": ", Int( t1 / n ), " ms per group\n" );
        Print( "   timers (ms per group): ", List( RecNames( FS38_Timers ), nm -> [ nm, Int( FS38_Timers.( nm ) / n ) ] ), "\n" );
        Print( "   outcomes: ", Collected( List( reasons, s -> ReplacedString( s, "of order", "" ) ) ), "\n" );
    od;
end;
