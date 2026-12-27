#############################################################################
##
##  exotic_band704.g
##
##  The systems on the groups of the band from 704059 whose essential
##  subgroups are the elementary abelian E = 3^4 with Out_F(E) >= SL2(9):
##  for each group S (given by its library number) the Stage 2 systems,
##  the essential subgroups E with N_S(E) (IdGroup, = Syl_3(SL3(9)) =
##  SmallGroup(729,?)), the direct factors of S and of N_S(E), and the
##  proper non-trivial strongly closed subgroups of each system (Alperin
##  criterion, as in exotic_psp49.g).
##    FS38_ExoticBand704( ids )  ->  logs/exotic_band704.log
##
# reads stage2.g and defines FS38_StronglyClosedSubgroups
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_products.g" ) );

FS38_ExoticBand704 := function( ids )
    local out, Say, U, idU, id, S, r, i, F, E, N, sc, k;
    out := OutputTextFile( FS_Repo( "order38/logs/exotic_band704.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    U := SylowSubgroup( SL( 3, 9 ), 3 );
    idU := IdGroup( U );
    Say( "Syl_3(SL3(9)) = SmallGroup", idU, "\n" );
    for id in ids do
        S := SmallGroup( 6561, id );
        Say( "SmallGroup(6561,", id, "): direct factors ", List( DirectFactorsOfGroup( S ), Size ), ", ",
             Length( NormalSubgroups( S ) ), " normal subgroups\n" );
        r := FS38_Stage2( S, Concatenation( "SmallGroup(6561,", String( id ), ")" ),
                 Concatenation( FS_Repo( "order38/logs/stage2_" ), String( id ), "_exotic.log" ), rec() );
        Say( "  ", Length( r.systems ), " systems, incomplete = ", r.incomplete, "\n" );
        for i in [ 1 .. Length( r.systems ) ] do
            F := r.systems[i];
            Say( "  F", i, ": ", FS38_DescLine( r.descriptions[i] ), "\n" );
            for k in [ 1 .. Length( F!.ess ) ] do
                E := F!.ess[k]; N := Normalizer( S, E );
                Say( "    essential ", Size( E ), " (", AbelianInvariants( E ), "): |N_S(E)| = ", Size( N ),
                     ", N_S(E) = SmallGroup", IdGroup( N ), ", normal in S: ", IsNormal( S, N ), "\n" );
            od;
            sc := FS38_StronglyClosedSubgroups( F );
            Say( "    proper non-trivial strongly closed subgroups: ",
                 List( sc, M -> [ Size( M ), function() if Size( M ) <= 2000 and Size( M ) <> 512 then return IdGroup( M ); else return AbelianInvariants( M ); fi; end(),
                                  ForAny( F!.ess, E -> M = Normalizer( S, E ) ) ] ), " ([order, id or S/S', = N_S(E)])\n" );
        od;
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
