#############################################################################
##
##  structure_band704.g
##
##  The three groups of the band from 704059 carrying fusion systems, as
##  extensions of N = 9^{1+2} (the normaliser of the essential 3^4) by 3^2:
##  complements, elements of order 9, Omega_1, agemo, the action of S/N on
##  Z(N) = 3^2 and on N/Z(N) = 3^4 (fixed points, endomorphism ring).
##  Output: logs/structure_band704.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "sglppow" );
out := OutputTextFile( FS_Repo( "order38/logs/structure_band704.log" ), false );;
SetPrintFormattingStatus( out, false );;
Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;;
for id in [ 704128, 704148, 704154 ] do
    S := SmallGroup( 6561, id );
    # N: the normal subgroup of order 3^6 isomorphic to 9^{1+2} = SmallGroup(729,469)
    Ns := Filtered( NormalSubgroups( S ), M -> Size( M ) = 729 and IdGroup( M ) = [ 729, 469 ] );
    Say( "SmallGroup(6561,", id, "): ", Length( Ns ), " normal subgroup(s) 9^{1+2}\n" );
    N := Ns[1];
    ZN := Center( N );
    Say( "  Z(S) = ", Size( Center( S ) ), ", Z(S) <= Z(N): ", IsSubset( ZN, Center( S ) ), ", S' = ", Size( DerivedSubgroup( S ) ),
         ", S' <= N: ", IsSubset( N, DerivedSubgroup( S ) ), ", [S,N] = ", Size( CommutatorSubgroup( S, N ) ), "\n" );
    Say( "  complement to N in S: ", ComplementClassesRepresentatives( S, N ) <> [], " (", Length( ComplementClassesRepresentatives( S, N ) ), " classes)\n" );
    o9 := Filtered( Elements( S ), x -> Order( x ) = 9 );
    Say( "  elements of order 9: ", Length( o9 ), ", all outside N: ", ForAll( o9, x -> not x in N ),
         "; Omega_1(S) = ", Size( Omega( S, 3 ) ), ", agemo_1(S) = ", Size( Agemo( S, 3 ) ), ", exponent of S/Z(N): ", Exponent( S / ZN ), "\n" );
    # action of S on Z(N) and on N/Z(N)
    hZ := NaturalHomomorphismByNormalSubgroup( S, ZN );
    gens := GeneratorsOfGroup( S );
    matsZ := List( gens, g -> List( Pcgs( ZN ), z -> ExponentsOfPcElement( Pcgs( ZN ), z^g ) ) * One( GF(3) ) );
    MZ := GModuleByMats( matsZ, GF(3) );
    Q := N / ZN; pq := Pcgs( Q ); hN := NaturalHomomorphismByNormalSubgroup( N, ZN );
    matsQ := List( gens, g -> List( pq, x -> ExponentsOfPcElement( pq, Image( hN, PreImagesRepresentative( hN, x )^g ) ) ) * One( GF(3) ) );
    MQ := GModuleByMats( matsQ, GF(3) );
    Say( "  action on Z(N) = 3^2: fixed points ", Size( Centralizer( S, ZN ) ) = Size( S ), " (trivial) / dim fixed ",
         Length( MTX.BasisRadical( MZ ) ), " radical; |C_S(Z(N))| = ", Size( Centralizer( S, ZN ) ), "\n" );
    Say( "  action on N/Z(N) = 3^4: |C_S(N/Z(N))| = ", Size( PreImage( hN, Centre( Q ) ) ), " ... kernel of the action: ",
         Size( Kernel( GroupHomomorphismByImages( S, Group( matsQ ), gens, matsQ ) ) ),
         ", composition factors ", List( MTX.CompositionFactors( MQ ), m -> m.dimension ),
         ", dim End = ", Length( MTX.BasisModuleEndomorphisms( MQ ) ), ", dim socle ", Length( MTX.BasisSocle( MQ ) ), "\n" );
    # the abelian normal subgroup A of order 3^6 and C_S(A)
    A := First( NormalSubgroups( S ), M -> Size( M ) = 729 and IsAbelian( M ) );
    Say( "  abelian normal A = ", AbelianInvariants( A ), ", A meet N = ", Size( Intersection( A, N ) ), " (", AbelianInvariants( Intersection( A, N ) ), "), A N = S: ", Size( ClosureGroup( A, N ) ) = Size( S ),
         ", C_S(A) = A: ", Centralizer( S, A ) = A, "\n" );
    # maximal subgroups: how many contain N, their isomorphism types' invariants
    Say( "  maximal subgroups containing N: ", Length( Filtered( MaximalSubgroups( S ), M -> IsSubset( M, N ) ) ),
         "; number of subgroups 3^4 in N normal in N with N_S = N and elementary abelian: ",
         Length( Filtered( Filtered( List( ConjugacyClassesSubgroups( N ), Representative ), E -> Size( E ) = 81 and IsElementaryAbelian( E ) and IsNormal( N, E ) ), E -> Normalizer( S, E ) = N ) ), " (N-classes)\n" );
od;
Say( "DONE\n" );
CloseStream( out );
QUIT;
