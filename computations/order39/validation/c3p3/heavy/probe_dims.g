# (14 December 2026) the four c3p3 parents that fail at 3g in cand3.g (Size( GM ), line 83) or in the ladder:
# d, m = rank of the p-multiplicator M, n = dim (N0 cap M), |Aut(Q)| and the order and composition factors of its
# image in GL(d,3), without forming G_M.  Output: probe_dims.out.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "sglppow", false ); LoadPackage( "anupq", false ); LoadPackage( "autpgrp", false );
OUT := FS_Repo( "order39/validation/c3p3/heavy/probe_dims.out" );
PrintTo( OUT, "" );
for PID in [ 281158, 804320, 803490, 804447 ] do
    t0 := Runtime();
    Q := SmallGroup( 6561, PID );
    d := RankPGroup( Q );
    Qs := PqPCover( Q ); pc := Pcgs( Qs );
    m := Length( pc ) - 8;
    N0 := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
    AQ := AutomorphismGroupPGroup( Q );
    gl := Group( List( AQ.glAutos, a -> List( Pcgs( Q ){[ 1 .. d ]}, g -> ExponentsOfPcElement( Pcgs( Q ), ImagesRepresentative( a, g ) ){[ 1 .. d ]} * One( GF( 3 ) ) ) ) );
    AppendTo( OUT, PID, ": d = ", d, ", m = ", m, ", |N0| = 3^", LogInt( Size( N0 ), 3 ), ", |Aut(Q)| = ", AQ.size,
              " = ", Collected( Factors( AQ.size ) ), ", glOrder = ", AQ.glOrder, ", |image in GL(d,3)| = ", Size( gl ),
              ", composition factors ", List( CompositionSeries( gl ), Size ), ", solvable ", IsSolvableGroup( gl ),
              ", #agAutos = ", Length( AQ.agAutos ), " (", Runtime() - t0, " ms)\n" );
od;
AppendTo( OUT, "DONE\n" );
QUIT;
