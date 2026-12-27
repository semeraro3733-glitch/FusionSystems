#############################################################################
##
##  known_groups.g   Sylow 3-subgroups of order 3^9 of known finite groups,
##                   as the family "known" (data/groups/known.txt, with the
##                   names in data/groups/known_names.txt).
##
##    1  PSp_6(3)
##    2  Omega_7(3)   (also a Sylow 3-subgroup of Fi_22 and of ^2E_6(2), which
##                     contain Omega_7(3) with index prime to 3)
##    3  PSL_3(27)    (the group UT_3(27))
##    4  Alt(21)      (= (C_3 wr C_3) x (C_3 wr C_3) x C_3, also a Sylow
##                     3-subgroup of Sym(21), Alt(22), Alt(23), GL_7(q) for
##                     3 || q - 1, ...)
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/known_groups.g -c 'FS39_WriteKnownGroups(); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );

FS39_KnownList := function()
    local L, G, S, W;
    L := [];
    G := Sp( 6, 3 );
    Add( L, [ "Syl_3(PSp_6(3))", SylowSubgroup( G, 3 ) ] );
    G := Omega( 7, 3 );
    Add( L, [ "Syl_3(Omega_7(3)) = Syl_3(Fi_22) = Syl_3(2E6(2))", SylowSubgroup( G, 3 ) ] );
    G := SL( 3, 27 );
    Add( L, [ "Syl_3(PSL_3(27)) = UT_3(27)", SylowSubgroup( G, 3 ) ] );
    Add( L, [ "Syl_3(Alt(21)) = (C3 wr C3) x (C3 wr C3) x C3", SylowSubgroup( AlternatingGroup( 21 ), 3 ) ] );
    return L;
end;

FS39_WriteKnownGroups := function()
    local L, k, G, out, names;
    L := FS39_KnownList();
    out := OutputTextFile( FS39_Path( "data/groups/known.txt" ), false ); SetPrintFormattingStatus( out, false );
    names := OutputTextFile( FS39_Path( "data/groups/known_names.txt" ), false ); SetPrintFormattingStatus( names, false );
    for k in [ 1 .. Length( L ) ] do
        G := Image( IsomorphismPcGroup( L[k][2] ) );
        if Size( G ) <> 3^9 then Error( "order of ", L[k][1] ); fi;
        AppendTo( out, k, ";0;0;0;", CodePcGroup( G ), "\n" );
        AppendTo( names, k, ";", L[k][1], ";rank ", RankPGroup( G ), ", p-class ", PClassPGroup( G ), ", class ", NilpotencyClassOfGroup( G ),
                  ", |Z| = ", Size( Center( G ) ), ", exponent ", Exponent( G ), "\n" );
    od;
    CloseStream( out ); CloseStream( names );
end;
