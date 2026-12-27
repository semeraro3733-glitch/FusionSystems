# The four systems on r3c4.116444 (3) and r3c4.124374 (1): their proper non-trivial strongly closed subgroups (test as in
# validation/r2c8_3/strongly_closed.g: N normal in S, Aut_F(S)-invariant, a(N cap E) <= N for the stored generators a of
# the automizers of the essential subgroups E), the structure of the essential subgroups, and the F-classes of
# elements (1 December 2026).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
OUT := FS_Repo( "order39/validation/r3c4_systems/strongly_closed.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );
code := function( label )
    return Int( SplitString( SplitString( StringFile( Concatenation( FS_Repo( "order39/work/recompute/" ), label, "_codes.txt" ) ), "\n" )[1], ";" )[5] );
end;
E0 := SmallGroup( 729, 481 );
Out( "SmallGroup(729,481): Z ", AbelianInvariants( Centre( E0 ) ), ", E/E' ", AbelianInvariants( E0 ), ", |E'| = ", Size( DerivedSubgroup( E0 ) ),
     ", class ", NilpotencyClassOfGroup( E0 ), ", exponent ", Exponent( E0 ), ", rank ", RankPGroup( E0 ), ", direct factors ", List( DirectFactorsOfGroup( E0 ), IdGroup ),
     ", abelian maximal subgroups ", Number( MaximalSubgroups( E0 ), IsAbelian ), "\n" );
for label in [ "r3c4.116444", "r3c4.124374" ] do
    S := PcGroupCode( code( label ), 3^9 );
    Read( Concatenation( FS39_DIR, "/data/systems/", label, ".g" ) );
    nS := NormalSubgroups( S );
    Out( label, ": ", Length( FS39_SYSTEMS ), " systems; ", Length( nS ), " normal subgroups\n" );
    for i in [ 1 .. Length( FS39_SYSTEMS ) ] do
        F := FS39_SystemFromData( S, FS39_SYSTEMS[i].data );
        sc := [];
        for N in nS do
            if Size( N ) = 1 or N = S then continue; fi;
            if not ForAll( F!.autSgens, a -> Image( a, N ) = N ) then continue; fi;
            ok := true;
            for k in [ 1 .. Length( F!.ess ) ] do
                M := Intersection( N, F!.ess[k] );
                if Size( M ) = 1 then continue; fi;
                if not ForAll( F!.essauts[k], a -> IsSubset( N, Image( a, M ) ) ) then ok := false; break; fi;
            od;
            if ok then Add( sc, N ); fi;
        od;
        Out( "  F", i, ": ", FS39_SYSTEMS[i].desc, "\n" );
        Out( "    essential subgroups (stored reps): ", List( F!.ess, E -> [ Size( E ), IdGroup( E ), IsNormal( S, E ), Size( Normalizer( S, E ) ) ] ), "\n" );
        Out( "    O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), "\n" );
        Out( "    proper non-trivial strongly closed subgroups: ", List( sc, N -> [ Size( N ), AbelianInvariants( N ), IsAbelian( N ), N = DerivedSubgroup( S ) ] ), "\n" );
    od;
od;
Out( "DONE\n" );
QUIT;
