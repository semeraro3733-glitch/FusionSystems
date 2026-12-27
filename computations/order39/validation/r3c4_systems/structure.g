# Structure of r3c4.116444 and r3c4.124374 (descendants 10 and 7940 of SmallGroup(2187,1286)), the first groups of
# r3c4 with systems (helper A, report 22; recomputed here 1 December 2026), and of their essential subgroups.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
LoadPackage( "anupq", false );
OUT := FS_Repo( "order39/validation/r3c4_systems/structure.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );
code := function( label )
    return Int( SplitString( SplitString( StringFile( Concatenation( FS_Repo( "order39/work/recompute/" ), label, "_codes.txt" ) ), "\n" )[1], ";" )[5] );
end;
Ss := [];
for label in [ "r3c4.116444", "r3c4.124374" ] do
    S := PcGroupCode( code( label ), 3^9 );
    Add( Ss, S );
    Out( label, ": order ", Size( S ), ", rank ", RankPGroup( S ), ", p-class ", PClassPGroup( S ), ", class ", NilpotencyClassOfGroup( S ),
         ", exponent ", Exponent( S ), "\n" );
    Out( "  |Z(S)| = ", Size( Centre( S ) ), " (", AbelianInvariants( Centre( S ) ), "), S/S' ", AbelianInvariants( S ), ", |S'| = ", Size( DerivedSubgroup( S ) ),
         ", S' abelian: ", IsAbelian( DerivedSubgroup( S ) ), ", |Phi(S)| = ", Size( FrattiniSubgroup( S ) ), "\n" );
    Out( "  lower central series orders ", List( LowerCentralSeries( S ), Size ), "; upper ", List( UpperCentralSeries( S ), Size ), "\n" );
    Out( "  direct factors: ", List( DirectFactorsOfGroup( S ), Size ), "\n" );
    mx := MaximalSubgroups( S );
    Out( "  maximal subgroups: ", Length( mx ), "; abelian ones: ", Number( mx, IsAbelian ), "; their invariants ", List( Filtered( mx, IsAbelian ), AbelianInvariants ), "\n" );
    ab := Filtered( List( ConjugacyClassesSubgroups( S ), Representative ), U -> IsAbelian( U ) and IsNormal( S, U ) );
    Out( "  largest normal abelian subgroup order ", Maximum( List( ab, Size ) ), "\n" );
od;
Out( "isomorphic: ", IsIsomorphicPGroup( Ss[1], Ss[2] ), "\n" );
E := SmallGroup( 729, 481 );
Out( "E = SmallGroup(729,481): ", StructureDescription( E ), "; Z(E) ", AbelianInvariants( Centre( E ) ), ", E/E' ", AbelianInvariants( E ),
     ", class ", NilpotencyClassOfGroup( E ), ", exponent ", Exponent( E ), ", rank ", RankPGroup( E ), ", direct factors ", List( DirectFactorsOfGroup( E ), IdGroup ), "\n" );
Out( "DONE\n" );
QUIT;
