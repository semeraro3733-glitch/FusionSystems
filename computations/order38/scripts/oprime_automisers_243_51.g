#############################################################################
##
##  oprime_automisers_243_51.g
##
##  For the nine systems on SmallGroup(243,51) = C3 x (C3 wr C3): the
##  essential subgroups and the groups O^{3'}(Out_F(E)) (invariants of the
##  subsystems of index prime to 3), for the exoticity argument for the
##  systems which share their essential subgroups with F_S(Alt(12)) and
##  F_S(Sym(12)).  Output: logs/oprime_automisers_243_51.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_OPrimeAutomisers := function()
    local out, M, j, F, E, A, Inn, O, Ob, desc;
    out := OutputTextFile( FS_Repo( "order38/logs/oprime_automisers_243_51.log" ), false ); SetPrintFormattingStatus( out, false );
    M := AllFusionSystems( SmallGroup( 243, 51 ) );
    for j in [ 1 .. Length( M ) ] do
        F := M[j];
        desc := [];
        for E in List( FS_GenuineEssentialClasses( F ), c -> F!.nodes[ c[1] ].rep ) do
            A := AutF( F, E );
            O := NormalClosure( A, SylowSubgroup( A, 3 ) );
            Inn := Subgroup( A, FS_InnerAutGenerators( E ) );
            Ob := Image( NaturalHomomorphismByNormalSubgroup( O, Intersection( O, Inn ) ) );
            Add( desc, [ Size( E ), IsAbelian( E ), StructureDescription( Image( NaturalHomomorphismByNormalSubgroup( A, Inn ) ) ), StructureDescription( Ob ), Size( Ob ) ] );
        od;
        AppendTo( out, j, ": ", desc, "\n" );
    od;
    AppendTo( out, "DONE\n" );
    CloseStream( out );
end;
