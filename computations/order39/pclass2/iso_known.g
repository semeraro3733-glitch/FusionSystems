#############################################################################
##
##  iso_known.g   Which groups of the family pc2fibre are isomorphic to the
##                known groups of p-class 2 with systems, known.5 = UT_3(9) x
##                UT_3(3) and known.6 = UT_3(3)^3?  Their Stage 2 takes hours
##                and is done once, for the known group.
##
##  A candidate must have exponent 3, |Z(S)| = 27, rank 6 and the number of
##  conjugacy classes of the known group (979 = 89 * 11 resp. 1331 = 11^3,
##  q^2 + q - 1 classes for UT_3(q)).  Then the direct factors of S are
##  compared (Krull-Schmidt: S is isomorphic to the known group if and only if
##  its indecomposable direct factors have the same isomorphism types).
##  Matches are appended to the file as index;known.<i>;reason.
##
##  usage: gap -q -b -l ";<repo>/gap" pclass2/iso_known.g -c 'FB_IsoKnown( [ 1, 2 ], "pclass2/fibre/pc2fibre_isomorphic.txt" ); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );

FB_KnownP2 := [ [ "known.5", 979, [ [ 27, 3 ], [ 729, 469 ] ], "UT_3(9) x UT_3(3)" ],
                [ "known.6", 1331, [ [ 27, 3 ], [ 27, 3 ], [ 27, 3 ] ], "UT_3(3)^3" ] ];

FB_IsoKnown := function( indices, file )
    local i, S, k, D, ids, x;
    for i in indices do
        S := FS39_Group( "pc2fibre", 0, i );
        if Exponent( S ) <> 3 or Size( Centre( S ) ) <> 27 or RankPGroup( S ) <> 6 then continue; fi;
        k := NrConjugacyClasses( S );
        x := First( FB_KnownP2, y -> y[2] = k );
        if x = fail then continue; fi;
        D := DirectFactorsOfGroup( S );
        if ForAny( D, F -> Size( F ) > 729 ) then continue; fi;
        ids := SortedList( List( D, IdGroup ) );
        if ids = x[3] then
            FS39_AppendLine( file, Concatenation( String( i ), ";", x[1], ";pc2fibre.", String( i ), " = ", x[4],
                " (DirectFactorsOfGroup: ", String( ids ), "), the group ", x[1] ) );
        fi;
    od;
end;
