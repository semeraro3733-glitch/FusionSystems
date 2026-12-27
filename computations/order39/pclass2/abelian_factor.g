#############################################################################
##
##  abelian_factor.g   The groups S = S_0 x 3^k of order 3^9 and p-class 2
##                     with an elementary abelian direct factor of rank
##                     k >= 3 (S_0 of order 3^(9-k) and p-class 2, from the
##                     SmallGroups library): Stage 1a (FS38_Cheap), and
##                     AllFusionSystems for the survivors.
##
##  Lemma 5 of notes.md: a group of rank 7 and p-class 2 with an essential
##  subgroup of index 9 is 3^3 x S_0 with |S_0| = 3^6, d(S_0) = 4; the same
##  splitting argument gives 3^k x S_0, k >= 4, for an elementary abelian
##  essential subgroup of index 3 on which Out_S(E) acts as a transvection.
##  This covers all such products (any rank).
##
##  usage: gap -q -b -l ";<repo>/gap" pclass2/abelian_factor.g -c 'AF_Run( "pclass2/abelian_factor.txt" ); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1a.g" ) );

AF_Run := function( file )
    local k, n, i, S0, S, r, res, nb, ns, t;
    PrintTo( file, "" );
    nb := 0; ns := 0;
    for k in [ 3 .. 7 ] do
        n := 9 - k;
        for i in [ 1 .. NrSmallGroups( 3^n ) ] do
            S0 := SmallGroup( 3^n, i );
            if PClassPGroup( S0 ) <> 2 then continue; fi;
            S := Image( IsomorphismPcGroup( DirectProduct( S0, ElementaryAbelianGroup( 3^k ) ) ) );
            nb := nb + 1;
            t := Runtime();
            r := FS38_Cheap( S );
            if r.status <> "survive" then
                FS39_AppendLine( file, Concatenation( "3^", String( n ), "#", String( i ), " x 3^", String( k ), " (rank ", String( RankPGroup( S ) ),
                    "): reject; ", r.reason ) );
                continue;
            fi;
            ns := ns + 1;
            res := AllFusionSystems( S );
            FS39_AppendLine( file, Concatenation( "3^", String( n ), "#", String( i ), " x 3^", String( k ), " (rank ", String( RankPGroup( S ) ),
                "): survives Stage 1a; ", String( Length( res ) ), " systems (", String( Runtime() - t ), " ms)" ) );
        od;
    od;
    FS39_AppendLine( file, Concatenation( "# done: ", String( nb ), " groups S_0 x 3^k (k >= 3) of order 3^9 and p-class 2, ",
        String( ns ), " survive Stage 1a" ) );
end;
