# The computer checks for the argument of the report (paragraph "The groups
# 1396034-1396036") that SmallGroup(6561,n), n = 1396034, 1396035, 1396036,
# supports no saturated fusion system with O_3(F) = 1.
#
# 1. For each group: Z(S) and, for each S-class representative E of the
#    proto-essential candidates of Stage 1a, |N_S(E):E|, |S:N_S(E)|, whether
#    Z(S) <= E and Z(E) = Z(S), and for elementary abelian E the ranks of
#    t-1 and (t-1)^2 for t in N_S(E) \ E acting on E, and whether
#    C_E(t) = Z(S).
# 2. For L and 2.L, L in {A5, L2(7), L2(11), L2(13)}: the 3-modular
#    irreducibles of degree 6 or 7, their ordinary lifts, and the values of
#    the lifts on the elements of order 3 (a single non-trivial Jordan block
#    J3 of t on an n-dimensional reduction needs chi(t) = n - 3, since the
#    indecomposable Z_3 C_3-lattices reduce to J1, J2, J3 and have character
#    values 1, -1, 0 at t).
# 3. The non-abelian simple groups whose order divides
#    3 * |GL_7(3)|_{3'} = 2^14 * 3 * 5 * 7 * 11^2 * 13^2 * 1093 (from the order
#    list behind SimpleGroupsIterator and the orders of the L2(q)), and the
#    3-modular degrees of Sz(8).
#   usage: gap -q -b -l ";<repo>/gap" scripts/obstruction_1396034.g
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "sglppow" );
Read( FS_Repo( "order38/scripts/stage2.g" ) );
for k in [ 34, 35, 36 ] do
    S := SmallGroup( 6561, 1396000 + k );
    ZS := Centre( S );
    Print( "== 13960", k, ": |Z(S)| = ", Size( ZS ), ", elementary abelian ", IsElementaryAbelian( ZS ),
           ", |S'| = ", Size( DerivedSubgroup( S ) ), ", |Z(S) cap S'| = ",
           Size( Intersection( ZS, DerivedSubgroup( S ) ) ), "\n" );
    cheap := FS38_Cheap( S );
    proto := ProtoEssentialSubgroups( S, rec( candidates := List( cheap.cands, c -> c.E ) ) );
    Print( "   ", Length( proto.sreps ), " S-classes of candidates, Aut(S)-class labels ", proto.label, "\n" );
    for Ec in proto.sreps do
        N := Normalizer( S, Ec );
        y := First( GeneratorsOfGroup( N ), g -> not g in Ec );
        Print( "   E of order ", Size( Ec ), ": abelian ", IsAbelian( Ec ), ", elementary abelian ",
               IsElementaryAbelian( Ec ), ", |N_S(E):E| = ", Index( N, Ec ), ", |S:N_S(E)| = ", Index( S, N ),
               ", Z(S) <= E ", IsSubgroup( Ec, ZS ), ", Z(E) = Z(S) ", Centre( Ec ) = ZS );
        if IsElementaryAbelian( Ec ) then
            pc := Pcgs( Ec );
            mat := List( pc, x -> ExponentsOfPcElement( pc, x^y ) * One( GF(3) ) );
            Print( ", rank(t-1) = ", RankMat( mat - One( mat ) ), ", rank((t-1)^2) = ",
                   RankMat( ( mat - One( mat ) )^2 ), ", C_E(t) = Z(S) ", Centralizer( Ec, y ) = ZS );
        fi;
        Print( "\n" );
    od;
od;
for nam in [ "A5", "2.A5", "L3(2)", "2.L3(2)", "L2(11)", "2.L2(11)", "L2(13)", "2.L2(13)" ] do
    tbl := CharacterTable( nam );
    fus := GetFusionMap( tbl mod 3, tbl );
    c3 := Filtered( [ 1 .. NrConjugacyClasses( tbl ) ], i -> OrdersClassRepresentatives( tbl )[i] = 3 );
    Print( nam, ": 3-modular degrees ", List( Irr( tbl mod 3 ), x -> x[1] ), "\n" );
    for phi in Irr( tbl mod 3 ) do
        if phi[1] in [ 6, 7 ] then
            lifts := Filtered( Irr( tbl ), chi -> chi[1] = phi[1] and chi{ fus } = ValuesOfClassFunction( phi ) );
            Print( "   degree ", phi[1], ": ", Length( lifts ), " lift(s), values at the elements of order 3 ",
                   List( lifts, chi -> chi{ c3 } ), "\n" );
        fi;
    od;
od;
m := 2^14 * 3 * 5 * 7 * 11^2 * 13^2 * 1093;
LOADSIMPLE2();
Print( "simple groups of order dividing ", m, ": ", List( Filtered( SIMPLEGPSNONL2, a -> m mod a[1] = 0 ), a -> a{[1..3]} ),
       " and L2(q) for q = ", Filtered( [ 4 .. 40000 ], q -> IsPrimePowerInt( q ) and m mod SizeL2Q( q ) = 0 ), "\n" );
Print( "Sz(8): 3-modular degrees ", List( Irr( CharacterTable( "Sz(8)" ) mod 3 ), x -> x[1] ), "\n" );
QUIT;
