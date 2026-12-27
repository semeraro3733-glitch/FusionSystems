#############################################################################
##
##  inspect_band704.g
##
##  First look at the groups of the band from 704059 carrying fusion systems:
##  invariants, the essential subgroup E = 3^4 and N_S(E), the isomorphism
##  of SmallGroup(6561,704128) with Syl_3(PSp4(9)).
##  Output: logs/inspect_band704.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "sglppow" );
out := OutputTextFile( FS_Repo( "order38/logs/inspect_band704.log" ), false );;
SetPrintFormattingStatus( out, false );;
Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;;
P := Image( IsomorphismPcGroup( SylowSubgroup( PSp( 4, 9 ), 3 ) ) );;
for id in [ 704128, 704148, 704154 ] do
    S := SmallGroup( 6561, id );
    Say( "SmallGroup(6561,", id, "): |Z| = ", Size( Center( S ) ), ", class ", NilpotencyClassOfGroup( S ),
         ", exponent ", Exponent( S ), ", |S'| = ", Size( DerivedSubgroup( S ) ), ", S/S' = ", AbelianInvariants( S ),
         ", rank ", RankPGroup( S ), ", derived length ", DerivedLength( S ), "\n" );
    Say( "  lower central factors: ", List( LowerCentralSeries( S ), Size ), "; upper: ", List( UpperCentralSeries( S ), Size ), "\n" );
    A := Filtered( List( ConjugacyClassesSubgroups( S ), Representative ), x -> IsNormal( S, x ) and IsAbelian( x ) and Size( x ) >= 3^5 );
    Say( "  normal abelian subgroups of order >= 3^5: ", List( A, x -> [ Size( x ), AbelianInvariants( x ) ] ), "\n" );
    Say( "  isomorphic to Syl_3(PSp4(9)): ", IsomorphismGroups( S, P ) <> fail, "\n" );
od;
Say( "DONE\n" );
CloseStream( out );
QUIT;
