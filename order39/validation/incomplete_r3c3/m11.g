# The 5-dimensional GF(3)-modules of M11 and the action of its elements of order 3 on them (9 December 2026;
# README.md, step 5 of the proof).  Run with:  gap -q -b -o 2g validation/incomplete_r3c3/m11.g < /dev/null
# M11's 5-dimensional GF(3)-modules, from the 11-dimensional module induced from
# the sign character of M10 = Stab(11) (in characteristic 0 this is the irreducible
# character of degree 11; its reduction mod 3 should be 5 + 1 + 5*).
M11 := MathieuGroup( 11 );
hom := fail; fg := fail; P3 := fail;   # globals used inside functions below
M10 := Stabilizer( M11, 11 );
A6 := DerivedSubgroup( M10 );
Print( "|M10| = ", Size( M10 ), ", |M10'| = ", Size( A6 ), "\n" );
t := List( [ 1 .. 11 ], i -> RepresentativeAction( M11, 11, i ) );
eps := h -> One( GF(3) ) * ( -1 ) ^ ( 1 - Number( [ h ], x -> x in A6 ) );
mat := function( g )
    local m, i, j, h;
    m := NullMat( 11, 11, GF(3) );
    for i in [ 1 .. 11 ] do
        j := i ^ g;
        h := t[ i ] * g * t[ j ] ^ -1;
        if not h in M10 then Error( "coset bookkeeping" ); fi;
        m[ i ][ j ] := eps( h );
    od;
    return m;
end;
gens := GeneratorsOfGroup( M11 );
mats := List( gens, mat );
# check that it is a homomorphism on a few random products
for k in [ 1 .. 20 ] do
    a := PseudoRandom( M11 ); b := PseudoRandom( M11 );
    if mat( a * b ) <> mat( a ) * mat( b ) then Error( "not a homomorphism" ); fi;
od;
Print( "monomial representation checked on 20 random products\n" );
M := GModuleByMats( mats, GF(3) );
cf := MTX.CollectedFactors( M );
Print( "composition factors: ", List( cf, f -> [ MTX.Dimension( f[1] ), f[2] ] ), "\n" );
five := Filtered( List( cf, f -> f[1] ), f -> MTX.Dimension( f ) = 5 );
Print( "number of non-isomorphic 5-dim factors: ", Length( five ), "\n" );
if Length( five ) = 2 then
    Print( "the two are isomorphic: ", MTX.IsomorphismModules( five[1], five[2] ) <> fail, "\n" );
    Print( "second is dual of first: ", MTX.IsomorphismModules( MTX.DualModule( five[1] ), five[2] ) <> fail, "\n" );
fi;
el3 := List( Filtered( ConjugacyClasses( M11 ), c -> Order( Representative( c ) ) = 3 ), Representative );
Print( "classes of elements of order 3: ", Length( el3 ), "\n" );
for f in five do
    fg := MTX.Generators( f );
    Print( "  absolutely irreducible: ", MTX.IsAbsolutelyIrreducible( f ), "\n" );
    hom := GroupHomomorphismByImagesNC( M11, Group( fg ), gens, fg );
    img := List( el3, g -> ImagesRepresentative( hom, g ) );
    Print( "  image order ", Size( Group( fg ) ), "\n" );
    Print( "  dim 5: ranks of (g-1), (g-1)^2 for the classes of order 3: ",
           List( img, g -> [ RankMat( g - g^0 ), RankMat( ( g - g^0 )^2 ) ] ), "\n" );
    # all elements of order 3 are conjugate to these, so also check a whole Sylow 3-subgroup
    P3 := SylowSubgroup( M11, 3 );
    Print( "  Sylow 3-subgroup ", StructureDescription( P3 ), "; elements x<>1 with (x-1)^2 = 0: ",
           Number( Filtered( AsList( P3 ), x -> x <> One( P3 ) ), x -> IsZero( ( ImagesRepresentative( hom, x ) - One( Group( fg ) ) )^2 ) ), "\n" );
od;
QUIT;
