#############################################################################
##
##  small_orders.g   The saturated fusion systems F with O_3(F) = 1 and
##                   O^3(F) = F on the groups of p-class 2 (Phi(S) central
##                   and elementary abelian) of order 3^n, n = 3..7: test
##                   data for the analysis of the p-class 2 families of
##                   order 3^9 (pclass2/notes.md).
##
##  For each group with systems: library number, rank, |Phi(S)|, |Z(S)|,
##  and for each system |Out_F(S)| and the essential subgroups (order,
##  isomorphism invariants, |Out_S(E)|, Out_F(E)).
##
##  usage: gap -q -b -l ";<repo>/gap" pclass2/small_orders.g -c 'PC2_Run( 6, "out.txt" ); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1a.g" ) );

PC2_Run := function( n, file )
    local i, S, r, res, F, E, k, line, t, nb;
    PrintTo( file, "" );
    nb := 0;
    for i in [ 1 .. NrSmallGroups( 3^n ) ] do
        S := SmallGroup( 3^n, i );
        if PClassPGroup( S ) <> 2 then continue; fi;
        nb := nb + 1;
        r := FS38_Cheap( S );
        if r.status <> "survive" then continue; fi;
        t := Runtime();
        res := AllFusionSystems( S );
        FS39_AppendLine( file, Concatenation( "# 3^", String( n ), "#", String( i ), ": rank ", String( RankPGroup( S ) ),
            ", |Phi| = ", String( Size( FrattiniSubgroup( S ) ) ), ", |Z| = ", String( Size( Centre( S ) ) ),
            ", exponent ", String( Exponent( S ) ), ": ", String( Length( res ) ), " systems (", String( Runtime() - t ), " ms)" ) );
        for F in res do
            line := Concatenation( "   |Out_F(S)| = ", String( Size( FS_ComplementData( F ).model ) ), "; essentials:" );
            for k in [ 1 .. Length( F!.ess ) ] do
                E := F!.ess[k];
                Append( line, Concatenation( " [", String( Size( E ) ), " ", String( AbelianInvariants( E ) ), " ab=", String( IsAbelian( E ) ),
                    " |Phi(E)|=", String( Size( FrattiniSubgroup( E ) ) ), " |N:E|=", String( Index( Normalizer( S, E ), E ) ),
                    " normal=", String( IsNormal( S, E ) ), " |Out_F(E)|=", String( Size( Group( F!.essauts[k] ) ) / Size( Group( List( GeneratorsOfGroup( E ), g -> ConjugatorAutomorphismNC( E, g ) ) ) ) ), "]" ) );
            od;
            FS39_AppendLine( file, line );
        od;
    od;
    FS39_AppendLine( file, Concatenation( "# done: ", String( nb ), " groups of p-class 2 of order 3^", String( n ) ) );
end;
