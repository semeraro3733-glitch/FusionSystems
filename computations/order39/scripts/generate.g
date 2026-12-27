#############################################################################
##
##  generate.g   Families of groups of order 3^9 by p-group generation.
##
##  The descendants library of the GAP package GRPS39 (D. Burrell; the data
##  are on Zenodo) lists the 5 937 876 645 groups of order 3^9 by rank,
##  p-class, parent and age.  Its metadata (data/grps39_class_matrix.g,
##  converted from gap/class_matrix_39.g of the package) give, for every
##  rank and p-class, the parents (groups of order 3^k, k <= 8, by their
##  numbers in the SmallGroups library and in sglppow) with the numbers of
##  their immediate descendants of order 3^9.  This script computes these
##  descendants with the p-group generation algorithm (package anupq),
##  checks their number, rank and p-class against the metadata and writes
##  them to data/groups/r<rank>c<pclass>.txt, one line
##
##      index;order of the parent;number of the parent;age;code
##
##  per group: index is the position in the family (parents in the order of
##  GRPS39, the descendants of one parent in the order in which
##  PqDescendants returns them), age the position among the descendants of
##  the parent, and code the integer of CodePcGroup (the group is
##  PcGroupCode( code, 3^9 )).  If GRPS39 numbers the descendants of a
##  parent in the same order, the group is SmallGroup( 3^9,
##  GRPS39_FIRST_ID[rank][pclass] + index - 1 ) of GRPS39; this could not
##  be checked here (the library data were not accessible).
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/generate.g -c 'FS39_Generate( 2, 4 ); QUIT;'
##
LoadPackage( "anupq", false );
LoadPackage( "sglppow", false );
if not IsBound( FS39_DIR ) then
    FS39_DIR := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39" );
fi;
Read( Concatenation( FS39_DIR, "/data/grps39_class_matrix.g" ) );

FS39_FamilyFile := function( r, c )
    return Concatenation( FS39_DIR, "/data/groups/r", String( r ), "c", String( c ), ".txt" );
end;

FS39_Generate := function( r, c )
    local plist, file, out, idx, x, P, s, desc, k, G, t, bad, total;
    plist := GRPS39_CLASS_MATRIX[r][c];
    file := FS39_FamilyFile( r, c );
    out := OutputTextFile( Concatenation( file, ".tmp" ), false ); SetPrintFormattingStatus( out, false );
    idx := 0; bad := 0; t := Runtime();
    total := Sum( plist, x -> x[3] );
    for x in plist do
        P := SmallGroup( x[1], x[2] );
        s := 9 - LogInt( x[1], 3 );
        desc := PqDescendants( P : StepSize := s );
        if Length( desc ) <> x[3] then
            Print( "MISMATCH: ", x[1], "#", x[2], " has ", Length( desc ), " descendants of order 3^9, expected ", x[3], "\n" );
            bad := bad + 1;
        fi;
        for k in [ 1 .. Length( desc ) ] do
            G := desc[k];
            if Size( G ) <> 3^9 or RankPGroup( G ) <> r or PClassPGroup( G ) <> c then
                Print( "MISMATCH: descendant ", k, " of ", x[1], "#", x[2], " has order ", Size( G ), ", rank ", RankPGroup( G ), ", p-class ", PClassPGroup( G ), "\n" );
                bad := bad + 1;
            fi;
            idx := idx + 1;
            AppendTo( out, idx, ";", x[1], ";", x[2], ";", k, ";", CodePcGroup( G ), "\n" );
        od;
    od;
    CloseStream( out );
    Print( "rank ", r, ", p-class ", c, ": ", Length( plist ), " parents, ", idx, " groups (expected ", total, "), ", bad, " mismatches, ", Runtime() - t, " ms\n" );
    if bad = 0 and idx = total then
        Exec( Concatenation( "mv \"", file, ".tmp\" \"", file, "\"" ) );
    fi;
    return bad = 0 and idx = total;
end;
