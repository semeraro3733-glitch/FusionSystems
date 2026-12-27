# The A6-subgroups of GL_5(3) with module 1/4 (head 1, socle M4) up to GL_5(3)-conjugacy, from the complements of M4 in
# the affine group M4 : A6; and their Sylow 3-subgroups (Jordan signatures, conjugacy to the gl5direct T-classes).
F3 := GF(3);
A6 := AlternatingGroup( 6 );
pm := PermutationGModule( A6, F3 );
subs := MTX.BasesSubmodules( pm );
aug := First( subs, b -> Length( b ) = 5 );
N5 := MTX.InducedActionSubmodule( pm, aug );
H4 := MTX.InducedActionFactorModule( N5, First( MTX.BasesSubmodules( N5 ), b -> Length( b ) = 1 ) );
g4 := H4.generators;
n := 4; one := One( F3 );
aff := function( g, v ) local m, i; m := List( [ 1 .. n+1 ], i -> ListWithIdenticalEntries( n+1, 0*one ) );
    for i in [ 1 .. n ] do m[i]{[1..n]} := g[i]; od; m[n+1]{[1..n]} := v; m[n+1][n+1] := one; return ImmutableMatrix( F3, m ); end;
Agens := Concatenation( List( g4, g -> aff( g, ListWithIdenticalEntries( n, 0*one ) ) ), List( IdentityMat( n, F3 ), v -> aff( IdentityMat( n, F3 ), v ) ) );
AG := Group( Agens );
Mg := Subgroup( AG, List( IdentityMat( n, F3 ), v -> aff( IdentityMat( n, F3 ), v ) ) );
cc := ComplementClassesRepresentatives( AG, Mg );
Print( "#complement classes ", Length( cc ), "\n" );
G5 := GL( 5, 3 );
iso := IsomorphismPermGroup( G5 );
P5 := Image( iso );
imgs := List( cc, C -> Image( iso, C ) );
classes := [];
for i in [ 1 .. Length( imgs ) ] do
    pos := First( [ 1 .. Length( classes ) ], j -> RepresentativeAction( P5, imgs[ classes[j][1] ], imgs[i] ) <> fail );
    if pos = fail then Add( classes, [ i ] ); else Add( classes[pos], i ); fi;
od;
Print( "#GL_5(3)-classes of the complements: ", classes, "\n" );
# split one: the complement fixing a vector (trivial submodule)
for cl in classes do
    C := cc[ cl[1] ];
    M := GModuleByMats( GeneratorsOfGroup( C ), F3 );
    T := SylowSubgroup( C, 3 );
    Print( "#class ", cl, ": indecomposable summands ", List( MTX.Indecomposition( M ), x -> x[2].dimension ),
           ", Jordan signatures of T# ", Collected( List( Filtered( AsList( T ), x -> not IsOne( x ) ), FS38_JordanSig ) ), "\n" );
od;
# the gl5direct table: is each class's T in a table row, and is C (or a conjugate) among the candidates?
for cl in classes do
    C := cc[ cl[1] ];
    T := SylowSubgroup( C, 3 );
    Tm := MinimalGeneratingSet( T );
    found := false;
    for r in FS38_GLTables[5] do
        if not IsList( r.cands ) or Size( Group( r.Tmats ) ) <> 9 then continue; fi;
        gm := FS38_ModuleConjugator( r.Tmats, Tm );
        if gm = fail then continue; fi;
        # candidates containing T: is C conjugate (under N(T)) to one of them?
        cands := List( r.cands, H -> Group( List( H, m -> gm^-1 * m * gm ) ) );
        hits := Filtered( [ 1 .. Length( cands ) ], k -> Size( cands[k] ) = 360 and RepresentativeAction( P5, Image( iso, cands[k] ), Image( iso, C ) ) <> fail );
        Print( "#class ", cl, ": table row with |cands| = ", Length( r.cands ), ", A6 hits ", hits, "\n" );
        found := true;
    od;
    if not found then Print( "#class ", cl, ": T not in the GL_5(3) table\n" ); fi;
od;
Print( "#DONE\n" );
QUIT;
