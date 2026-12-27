# H^1(M11, U) and H^1(M11, U^*) for the two absolutely irreducible GF(3)M11-modules U of dimension 5
# (scripts/c9e5.g, FS39_M11Modules5), as the number of conjugacy classes of complements of U in the affine group
# U : M11 <= GL_6(3) (13 December 2026).  For the M11 case of Lemma C9E5: P/L is an extension of the trivial module
# P/W by U = W/L (U a submodule), not split since every t in T has Jordan type [3, 3] on P/L and [3, 2] on U, so it
# needs Ext^1(k, U) = H^1(M11, U) <> 0; W is an extension of U by the trivial module L, classified by
# Ext^1(U, k) = H^1(M11, U^*).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
FS39_Path := function( f ) return Concatenation( FS_Repo( "order39/" ), f ); end;
Read( FS39_Path( "scripts/c9e5.g" ) );
F3 := GF( 3 );
aff := function( mats )
    local gens, i, x, k, n;
    n := Length( mats[1] );
    gens := [];
    for x in mats do
        k := List( [ 1 .. n + 1 ], i -> List( [ 1 .. n + 1 ], j -> Zero( F3 ) ) );
        for i in [ 1 .. n ] do k[i]{[ 1 .. n ]} := x[i]; od;
        k[n+1][n+1] := One( F3 );
        Add( gens, ImmutableMatrix( F3, k ) );
    od;
    for i in [ 1 .. n ] do
        k := MutableCopyMat( IdentityMat( n + 1, F3 ) );
        k[n+1][i] := One( F3 );
        Add( gens, ImmutableMatrix( F3, k ) );
    od;
    return gens;
end;
mods := FS39_M11Modules5();
for m in mods do
    for dual in [ false, true ] do
        if dual then mm := List( m, x -> TransposedMat( x^-1 ) ); else mm := m; fi;
        gens := aff( mm );
        G := Group( gens );
        N := Subgroup( G, gens{[ Length( mm ) + 1 .. Length( gens ) ]} );
        cc := ComplementClassesRepresentatives( G, N );
        Print( "#H1 module ", Position( mods, m ), " dual ", dual, ": |G| = ", Size( G ), ", |N| = ", Size( N ),
               ", complement classes ", Length( cc ), " (dim H^1 = ", Log( Length( cc ), 3 ), ")\n" );
    od;
od;
Print( "#H1 DONE\n" );
QUIT;
