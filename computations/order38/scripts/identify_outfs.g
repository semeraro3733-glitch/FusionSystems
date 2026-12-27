#############################################################################
##
##  identify_outfs.g   The groups Out_F(S) whose names in the tables are
##                     descriptions shared by several groups of their order
##                     ("(4x2):2", "8:4", "4:SD_16", "8:Q_8", "8:SD_16"):
##                     their IdGroup.
##
##  (1) For 704128, 704148, 704154: the systems again, with IdGroup of
##      Out_F(S) and the number of groups of that order with the same
##      StructureDescription.
##  (2) For the subgroups of index 2 of 2^2 wr 2 occurring as Out_F(S) of the
##      systems (F_j wr C_2)_4 and in Alt(18): N_G(S)/S C_G(S) for
##      G = Alt(18) and G = (Sym(9) wr C_2) meet Alt(18).
##  Output: ../data/automisers/identify_outfs.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_DescCache := rec();
FS38_SameDescription := function( G )
    local d, n, key;
    d := StructureDescription( G );
    key := String( Size( G ) );
    if not IsBound( FS38_DescCache.(key) ) then
        FS38_DescCache.(key) := List( [ 1 .. NumberSmallGroups( Size( G ) ) ], i -> StructureDescription( SmallGroup( Size( G ), i ) ) );
    fi;
    n := Number( FS38_DescCache.(key), x -> x = d );
    return [ d, n ];
end;

FS38_OutG := function( G )
    local S, N;
    S := SylowSubgroup( G, 3 );
    N := Normalizer( G, S );
    return N / ClosureGroup( S, Centralizer( G, S ) );
end;

FS38_RunOutFS := function()
    local out, Say, id, S, r, F, k, M, sd, G, O;
    out := OutputTextFile( FS_Repo( "order38/data/automisers/identify_outfs.txt" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    # (2) first (quick)
    G := AlternatingGroup( 18 );
    O := FS38_OutG( G );
    sd := FS38_SameDescription( O );
    Say( "Alt(18): Out_G(S) IdGroup ", IdGroup( O ), ", ", sd[1], " (", sd[2], " groups of this order with this description)\n" );
    G := Intersection( WreathProduct( SymmetricGroup( 9 ), CyclicGroup( IsPermGroup, 2 ) ), AlternatingGroup( 18 ) );
    O := FS38_OutG( G );
    sd := FS38_SameDescription( O );
    Say( "(Sym(9) wr 2) meet Alt(18): Out_G(S) IdGroup ", IdGroup( O ), ", ", sd[1], " (", sd[2], ")\n" );
    # (1)
    for id in [ 704128, 704148, 704154 ] do
        S := SmallGroup( 6561, id );
        r := FS38_Stage2( S, String( id ), Concatenation( FS_Repo( "order38/logs/identify_outfs_" ), String( id ), "_stage2.log" ), rec() );
        k := 0;
        for F in r.systems do
            k := k + 1;
            M := FS_ComplementData( F ).model;
            sd := FS38_SameDescription( M );
            Say( id, " F", k, ": Out_F(S) IdGroup ", IdGroup( M ), ", ", sd[1], " (", sd[2], ")\n" );
        od;
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;

FS38_RunOutFS();
QUIT;
