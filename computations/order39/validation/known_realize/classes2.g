# Library facts for the identification of the systems of 2E6(2) and 2E6(2).2 on r3c5.39817 (30 November 2026):
# (1) Fi22 is a maximal subgroup of 2E6(2) (the maxes stored in the character table library), of index prime to 3;
# (2) no element of G.2 outside G centralizes a Sylow 3-subgroup of G (G = O7(3), Fi22, 2E6(2)): the centralizer orders
#     of the outer classes of G.2 are not divisible by |G|_3.  If t in G.2 - G centralized S, then F_S(G.2) = F_S(G);
#     conversely F_S(G.2) = F_S(G) gives such an element (t g^-1 for t in N_{G.2}(S) - G and g in N_G(S) inducing the
#     same automorphism of S).  So F_S(G.2) is not F_S(G).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
LoadPackage( "ctbllib" );
OUT := FS_Repo( "order39/validation/known_realize/classes2.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );
t := CharacterTable( "2E6(2)" );
if HasMaxes( t ) then Out( "maxes of 2E6(2): ", Maxes( t ), "\n" ); else Out( "maxes of 2E6(2) not stored\n" ); fi;
f := CharacterTable( "Fi22" );
Out( "|2E6(2) : Fi22| = ", Size( t ) / Size( f ), ", prime to 3: ", ( Size( t ) / Size( f ) ) mod 3 <> 0, "; stored class fusion Fi22 -> 2E6(2): ", GetFusionMap( f, t ) <> fail, "\n" );
for name in [ "O7(3)", "Fi22", "2E6(2)" ] do
    g := CharacterTable( name ); g2 := CharacterTable( Concatenation( name, ".2" ) );
    p3 := 3^Number( Factors( Size( g ) ), p -> p = 3 );
    inner := ClassPositionsOfDerivedSubgroup( g2 );
    outer := Difference( [ 1 .. NrConjugacyClasses( g2 ) ], inner );
    m := Maximum( List( outer, i -> 3^Number( Factors( SizesCentralizers( g2 )[i] ), p -> p = 3 ) ) );
    Out( name, ".2: |G.2 : G| = ", Size( g2 ) / Size( g ), ", ", Length( outer ), " outer classes, largest 3-part of their centralizer orders 3^",
         Number( Factors( m ), p -> p = 3 ), " (|G|_3 = 3^", Number( Factors( p3 ), p -> p = 3 ), ")\n" );
od;
Out( "DONE\n" );
QUIT;
