#############################################################################
##
##  library_layout.g
##
##  The layout of the SmallGroups library of order 3^8 by the rank d(S)
##  (RankPGroup) and the 3-class (PClassPGroup): a sample every 500 library
##  numbers and a bisection at each change gives the first number of every
##  block, assuming the library is sorted by (d, class) in blocks (which the
##  sample confirms; a block lying strictly between two sample points and
##  re-entered later would be missed, but the result is monotone).  Output: logs/library_layout.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "sglppow", false );
FS38_LibraryLayout := function()
    local out, inv, N, sample, n, blocks, i, lo, hi, mid, a;
    out := OutputTextFile( FS_Repo( "order38/logs/library_layout.log" ), false ); SetPrintFormattingStatus( out, false );
    inv := function( n ) local G; G := SmallGroup( 6561, n ); return [ RankPGroup( G ), PClassPGroup( G ) ]; end;
    N := NrSmallGroups( 6561 );
    sample := Concatenation( [ 1 ], [ 500, 1000 .. 1396000 ], [ N ] );
    sample := List( sample, n -> [ n, inv( n ) ] );
    blocks := [ [ 1, sample[1][2] ] ];
    for i in [ 2 .. Length( sample ) ] do
        # bisect for the first n with inv(n) <> inv(lo), repeatedly, until
        # the block of the sample point is reached (blocks shorter than the
        # sampling step are found on the way)
        lo := sample[i-1][1]; a := sample[i-1][2];
        while a <> sample[i][2] do
            hi := sample[i][1];
            while hi - lo > 1 do
                mid := QuoInt( lo + hi, 2 );
                if inv( mid ) = a then lo := mid; else hi := mid; fi;
            od;
            a := inv( hi );
            Add( blocks, [ hi, a ] );
            lo := hi;
        od;
    od;
    for i in [ 1 .. Length( blocks ) ] do
        AppendTo( out, blocks[i][1], " ", blocks[i][2], "\n" );
    od;
    AppendTo( out, "DONE\n" );
    CloseStream( out );
end;
