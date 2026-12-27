# Positive control for r5c3 (13 December 2026): S = Syl_3(G), G = (PSU_3(8) x PSU_3(8))<sigma, t>, sigma = (phi, phi^-1)
# (phi: x -> x^4 on GF(64)), t the interchange (construction of validation/r3c4_systems/realize_field_only_psu8.g).
# Computes the lower exponent-3 central series of S, the parent Q = S/P_2(S) and its id: IdGroup for order 3^7, and
# for order 3^8 invariants and IsIsomorphicPGroup against the r5c3 parents of validation/c3p3/parents3_all.txt.
# Writes the pc code of S to psu8_S.g.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "anupq", false );
DIR := FS_Repo( "order39/validation/r5c3_psu8/" );
U := GU( 3, 8 ); form := InvariantSesquilinearForm( U ).matrix; F2 := GF( 64 );
iso := Filtered( NormedRowVectors( F2^3 ), v -> IsZero( v * form * List( v, x -> x^8 ) ) );
iso := Set( List( iso, Immutable ) ); n := Length( iso );
permOf := function( fun, shift )
    return PermList( Concatenation( [ 1 .. shift ], List( iso, v -> shift + PositionSorted( iso, NormedRowVector( fun( v ) ) ) ),
                                    [ shift + n + 1 .. 2 * n ] ){[ 1 .. 2 * n ]} );
end;
mat := M -> ( v -> v * M );
frob := v -> List( v, x -> x^4 );
fmap := function( a ) return function( v ) local w, k; w := v; for k in [ 1 .. a ] do w := frob( w ); od; return w; end; end;
L1 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), 0 ) );
L2 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), n ) );
B := Group( Concatenation( L1, L2 ) );
sigma := permOf( fmap( 1 ), 0 ) * permOf( fmap( 2 ), n );
t := PermList( Concatenation( [ n + 1 .. 2 * n ], [ 1 .. n ] ) );
G := ClosureGroup( B, [ sigma, t ] );
Print( "|G : L x L| = ", Size( G ) / Size( B ), "\n" );
S0 := SylowSubgroup( G, 3 );
S := Image( IsomorphismPcGroup( S0 ) );
Print( "|S| = 3^", LogInt( Size( S ), 3 ), ", rank ", RankPGroup( S ), ", 3-class ", PClassPGroup( S ), ", |Z(S)| = ", Size( Centre( S ) ), "\n" );
PrintTo( Concatenation( DIR, "psu8_S.g" ), "PSU8_CODE := ", CodePcGroup( S ), ";\n" );
ser := PCentralSeries( S, 3 );
Print( "lower exponent-3 central series: ", List( ser, Size ), "\n" );
nat := NaturalHomomorphismByNormalSubgroup( S, ser[3] );
Q := Image( nat );
Print( "|P_2(S)| = ", Size( ser[3] ), ", parent order ", Size( Q ), ", rank ", RankPGroup( Q ), ", 3-class ", PClassPGroup( Q ), "\n" );
inv := G -> [ Size( Centre( G ) ), Size( DerivedSubgroup( G ) ), AbelianInvariants( G ), AbelianInvariants( Centre( G ) ), Exponent( G ),
              Size( Omega( G, 3, 1 ) ) ];
if Size( Q ) = 3^7 then
    Print( "IdGroup(Q) = ", IdGroup( Q ), "\n" );
elif Size( Q ) = 3^8 then
    iq := inv( Q );
    Print( "invariants of Q: ", iq, "\n" );
    pids := List( Filtered( SplitString( StringFile( FS_Repo( "order39/validation/c3p3/parents3_all.txt" ) ), "\n" ), x -> x <> "" ), Int );
    Print( Length( pids ), " r5c3 parents of order 3^8\n" );
    cand := Filtered( pids, k -> inv( SmallGroup( 6561, k ) ) = iq );
    Print( "same invariants: ", cand, "\n" );
    hits := Filtered( cand, k -> IsIsomorphicPGroup( SmallGroup( 6561, k ), Q ) );
    Print( "isomorphic: ", hits, "\n" );
fi;
Print( "DONE\n" );
QUIT;
