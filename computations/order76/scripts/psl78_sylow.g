#############################################################################
##
##  psl78_sylow.g
##
##  A Sylow 7-subgroup S of PSL_7(8) (7 || 8-1): S = A:<w> with A the image
##  of the diagonal matrices of order dividing 7 and determinant 1, and w a
##  7-cycle permutation matrix.  Checks: S is SmallGroup(7^6,794); for every
##  u in S \ A the preimage in SL_7(8) of V = <u, Z(S)> is non-abelian
##  (extraspecial of order 7^3 modulo the scalars), so N(V) contains the
##  class C_6 subgroup 7^2:Sp_2(7) and V is essential in the fusion system
##  of PSL_7(8); the number of S-classes of these subgroups V.
##  Output: ../data/psl78_sylow.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
F := GF(8); z := Z(8);
n := 7;
diag := function( l ) return DiagonalMat( l ); end;
gensT := List( [ 1 .. 6 ], i -> diag( Concatenation( List( [ 1 .. 7 ], j -> z^( 0 ) ) {[1..i-1]}, [ z ], List( [ 1 .. 7 - i ], j -> z^0 ) ) ) );
# determinant 1: use d_i = diag(.., z, z^-1, ..) at positions i, i+1
gensT := List( [ 1 .. 6 ], i -> diag( List( [ 1 .. 7 ], function( j ) if j = i then return z; elif j = i + 1 then return z^-1; else return z^0; fi; end ) ) );
w := PermutationMat( CycleFromList( [ 1 .. 7 ] ), 7, F );
H := Group( Concatenation( gensT, [ w, z * IdentityMat( 7, F ) ] ) );
Print( "|H| = 7^", Log( Size( H ), 7 ), "\n" );
Zs := Group( z * IdentityMat( 7, F ) );
hom := NaturalHomomorphismByNormalSubgroup( H, Zs );
S := Image( hom );
out := OutputTextFile( FS_Repo( "order76/data/psl78_sylow.txt" ), false );
SetPrintFormattingStatus( out, false );
P := Image( IsomorphismPcGroup( S ) );
AppendTo( out, "|S| = 7^", Log( Size( S ), 7 ), ", isomorphic to SmallGroup(7^6,794): ", IsomorphismGroups( P, SmallGroup( 7^6, 794 ) ) <> fail, "\n" );
A := Image( hom, Group( Concatenation( gensT, [ z * IdentityMat( 7, F ) ] ) ) );
AppendTo( out, "A = image of the diagonal subgroup: order 7^", Log( Size( A ), 7 ), ", elementary abelian ", IsElementaryAbelian( A ), "\n" );
ZS := Centre( S );
nonab := 0; ab := 0; Vs := [];
for u in Elements( S ) do
    if not u in A then
        V := ClosureGroup( ZS, u );
        pre := PreImage( hom, V );
        if IsAbelian( pre ) then ab := ab + 1; else nonab := nonab + 1; fi;
        AddSet( Vs, V );
    fi;
od;
AppendTo( out, "elements u of S \\ A: ", ab + nonab, "; preimage of <u, Z(S)> non-abelian for ", nonab, ", abelian for ", ab, "\n" );
classes := [];
for V in Vs do
    if not ForAny( classes, c -> IsConjugate( S, c, V ) ) then Add( classes, V ); fi;
od;
AppendTo( out, "subgroups V = <u, Z(S)>: ", Length( Vs ), " in ", Length( classes ), " S-classes; |N_S(V)| = ", List( classes, V -> Size( Normalizer( S, V ) ) ), "\n" );
AppendTo( out, "DONE\n" );
CloseStream( out );
QUIT;
