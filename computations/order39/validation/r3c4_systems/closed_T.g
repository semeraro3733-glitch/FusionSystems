# The strongly closed subgroup T of order 3^8 (index 3) of the systems on r3c4.116444 and r3c4.124374: its SmallGroups
# number, direct factors, and whether it is Y x Y (Y = SmallGroup(81,9) = Syl_3(PSL_3(19))) (1 December 2026).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
OUT := FS_Repo( "order39/validation/r3c4_systems/closed_T.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );
code := function( label )
    return Int( SplitString( SplitString( StringFile( Concatenation( FS39_DIR, "/work/recompute/", label, "_codes.txt" ) ), "\n" )[1], ";" )[5] );
end;
for label in [ "r3c4.116444", "r3c4.124374" ] do
    S := PcGroupCode( code( label ), 3^9 );
    Read( Concatenation( FS39_DIR, "/data/systems/", label, ".g" ) );
    F := FS39_SystemFromData( S, FS39_SYSTEMS[1].data );
    for N in Filtered( NormalSubgroups( S ), N -> Size( N ) = 3^8 ) do
        if not ForAll( F!.autSgens, a -> Image( a, N ) = N ) then continue; fi;
        if not ForAll( [ 1 .. Length( F!.ess ) ], k -> ForAll( F!.essauts[k], a -> IsSubset( N, Image( a, Intersection( N, F!.ess[k] ) ) ) ) ) then continue; fi;
        df := DirectFactorsOfGroup( N );
        Out( label, ": T of order ", Size( N ), ", direct factors ", List( df, IdGroup ), ", class ", NilpotencyClassOfGroup( N ), ", |Z(T)| = ", Size( Centre( N ) ),
             "; essential subgroups inside T: ", List( F!.ess, E -> IsSubset( N, E ) ), "; S/T acts on the factors: ",
             List( df, D -> List( GeneratorsOfGroup( S ), g -> D^g = D ) ), "\n" );
    od;
od;
Out( "DONE\n" );
QUIT;
