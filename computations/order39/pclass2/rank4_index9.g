#############################################################################
##
##  rank4_index9.g   The unique group S* of order 3^9, rank 4 and p-class 2
##                   which can have an essential subgroup of index 9 (Lemma 6
##                   of notes.md), and its saturated fusion systems.
##
##  S* = < v1, v2, v3, v4 > with Phi(S*) = < w1, ..., w5 > central and
##  elementary abelian, v1^3 = v2^3 = 1, [v1, v2] = 1, and, identifying
##  < v1, v2 >, < v3, v4 > and < w1, w2 > with GF(9) (bases 1, z), the
##  commutators [x, y] = x * y for x in < v1, v2 >, y in < v3, v4 >;
##  [v3, v4] = w3, v3^3 = w4, v4^3 = w5.  E = < v1, v2, Phi(S*) > = 3^7.
##  S*/< w3, w4, w5 > = UT_3(9).
##
##  usage: gap -q -b -l ";<repo>/gap" pclass2/rank4_index9.g > pclass2/rank4_index9.txt
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1a.g" ) );
SizeScreen( [ 4096, 100 ] );

R9_Group := function()
    local F, g, z, coeffs, coll, i, j, prod, word;
    # pc generators v1, v2, v3, v4, w1, ..., w5 (the w central, at the bottom)
    F := FreeGroup( 9 );
    g := GeneratorsOfGroup( F );
    z := Z( 9 );
    coeffs := x -> Coefficients( Basis( GF( 9 ), [ One( GF( 9 ) ), z ] ), x );
    coll := SingleCollector( F, List( [ 1 .. 9 ], i -> 3 ) );
    # v3^3 = w3' = w4, v4^3 = w5 (the others are 1)
    SetPower( coll, 3, g[8] ); SetPower( coll, 4, g[9] );
    # [v_i, v_j] = word means v_j^(v_i) = v_j * word^-1 (j > i); the w are central
    SetConjugate( coll, 4, 3, g[4] * g[7]^-1 );          # [v3, v4] = w3
    for i in [ 1, 2 ] do
        for j in [ 3, 4 ] do
            prod := coeffs( z^( i - 1 ) * z^( j - 3 ) );
            word := g[5]^IntFFE( prod[1] ) * g[6]^IntFFE( prod[2] );
            SetConjugate( coll, j, i, g[j] * word^-1 );
        od;
    od;
    return GroupByRwsNC( coll );
end;

S := R9_Group();
Print( "# |S*| = ", Size( S ), " = 3^", LogInt( Size( S ), 3 ), ", rank ", RankPGroup( S ), ", p-class ", PClassPGroup( S ),
       ", |Phi| = ", Size( FrattiniSubgroup( S ) ), ", |Z| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), "\n" );
gens := Pcgs( S );
Ess := Subgroup( S, Concatenation( gens{[ 1, 2 ]}, gens{[ 5 .. 9 ]} ) );
Print( "# E = < v1, v2, Phi >: order ", Size( Ess ), ", elementary abelian ", IsElementaryAbelian( Ess ), ", normal ", IsNormal( S, Ess ),
       ", C_S(E) = E: ", Centralizer( S, Ess ) = Ess, "\n" );
t := Runtime();
r := FS38_Cheap( S );
Print( "# Stage 1a: ", r.status, " ", Filtered( [ IsBound( r.reason ) ], x -> x ), " ", ReplacedString( String( List( r.cands, c -> [ c.order, c.index, c.type, c.elab, c.abelian, c.rank ] ) ), " ", "" ), " (", Runtime() - t, " ms)\n" );
if IsBound( r.reason ) then Print( "# reason: ", r.reason, "\n" ); fi;
if r.status = "survive" then
    t := Runtime();
    res := AllFusionSystems( S, rec( protoCandidates := List( r.cands, c -> c.E ) ) );
    Print( "# AllFusionSystems: ", Length( res ), " systems (", Runtime() - t, " ms)\n" );
fi;
Print( "# done\n" );
QUIT;
