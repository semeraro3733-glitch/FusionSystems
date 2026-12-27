# q425, unit 51: the block 152362-152487 (126 groups) and the lemma of notes.md in this directory (13 December 2026).
# For each group: Stage 1a (FS38_Cheap), then for every candidate E of "type U51" (E abelian of order 3^6,
# A = N_S(E) normal of index 3 in S with C_S(A) <= A, N_S(E)/E elementary abelian of order 9, |E : C_E(A)| = 9,
# C_S(E) = E, Z(A) <= E, C_E(A) = Z(A), |A : Z(A)| = 3^4, A' <= Z(A)) the check of the lemma:
#   X = the group of similitudes of the commutator map M x M -> A' on M = A/Z(A) (it contains the image of Aut(A)),
#   P = the image of Aut_S(A) in GL(M), l = E/Z(A) in M; for every phi in X with l phi = l, of order 8 on l and of
#   order 4 on M/l, the group <phi, P> has a Sylow 3-subgroup of order >= 9.
# If the check holds, E is not essential in any saturated F on S (notes.md), and the candidate is dropped; then the
# prefilter of Stage 1b (FS39_PreFilter1b: pattern32, e34, sl29, characteristic-subgroup test) runs on the candidates left.
# Input: U51_LINES (list of "idx digits ..." lines); output lines "#U51 ..." on stdout.
SetPrintFormattingStatus( "*stdout*", false );
# the context of the units of q425 (unit425b.g): Stage 1a (FS38_Cheap) and the prefilter of Stage 1b
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1b2_batch.g" ) );
Read( FS39_Path( "validation/r4c3_425/param425.g" ) );

U51_Build := function( digits )
    local d, P;
    d := List( digits, c -> IntChar( c ) - 48 );
    P := List( [ 0 .. 12 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
    return PcGroupCode( CodePcGroup( MakeS425( P ) ), 3^9 );
end;

# the matrix of g on the exterior square (rows = images of e_i ^ e_j, i < j), for row vectors v -> v g
U51_PAIRS := Filtered( Cartesian( [ 1 .. 4 ], [ 1 .. 4 ] ), p -> p[1] < p[2] );
U51_Wedge2 := function( g )
    return List( U51_PAIRS, ij -> List( U51_PAIRS, kl ->
        g[ ij[1] ][ kl[1] ] * g[ ij[2] ][ kl[2] ] - g[ ij[1] ][ kl[2] ] * g[ ij[2] ][ kl[1] ] ) );
end;
U51_Canon := function( B )
    local x;
    x := List( B, ShallowCopy );
    TriangulizeMat( x );
    return Immutable( Filtered( x, v -> not IsZero( v ) ) );
end;
U51_OnKernel := function( B, g ) return U51_Canon( B * U51_Wedge2( g ) ); end;

# the order of the map induced by phi on the subspace with basis L (phi-invariant) and on the quotient M/L
U51_OrdersOn := function( phi, L, Q )
    local onL, onQ, full;
    onL := List( L, v -> SolutionMat( L, v * phi ) );
    full := Concatenation( L, Q );
    onQ := List( Q, v -> SolutionMat( full, v * phi ){[ Length( L ) + 1 .. Length( full ) ]} );
    return [ Order( onL ), Order( onQ ) ];
end;

# the check for one candidate E; returns a record with ok (true: E is excluded) and a log string
U51_Check := function( S, E )
    local A, ZA, DA, mp, dp, n, comm, C, K, X, P, a, Lb, Q, B, bad, nphi, phi, o, ord3, gl, t;
    t := Runtime();
    if not IsAbelian( E ) or Size( E ) <> 3^6 then return rec( ok := false, log := "not abelian of order 3^6" ); fi;
    A := Normalizer( S, E );
    if Index( S, A ) <> 3 or not IsNormal( S, A ) then return rec( ok := false, log := "N_S(E) not normal of index 3" ); fi;
    if not IsElementaryAbelian( A / E ) or Index( A, E ) <> 9 then return rec( ok := false, log := "N_S(E)/E not 3^2" ); fi;
    if Centralizer( S, E ) <> E then return rec( ok := false, log := "C_S(E) <> E" ); fi;
    if not IsSubgroup( A, Centralizer( S, A ) ) then return rec( ok := false, log := "C_S(A) not in A" ); fi;
    ZA := Centre( A );
    if not IsSubgroup( E, ZA ) or Size( Intersection( E, Centralizer( S, A ) ) ) <> Size( ZA ) or Index( E, ZA ) <> 9
       or Index( A, ZA ) <> 3^4 then
        return rec( ok := false, log := "Z(A) / C_E(A) not as required" );
    fi;
    DA := DerivedSubgroup( A );
    if not IsSubgroup( ZA, DA ) or not IsElementaryAbelian( DA ) then return rec( ok := false, log := "A' not central" ); fi;
    mp := ModuloPcgs( A, ZA );
    dp := Pcgs( DA );
    n := Length( mp );
    # commutator map Lambda^2 M -> A' and its kernel K
    C := List( U51_PAIRS, ij -> ExponentsOfPcElement( dp, Comm( mp[ ij[1] ], mp[ ij[2] ] ) ) * One( GF(3) ) );
    K := NullspaceMat( C );
    K := U51_Canon( K );
    gl := GL( 4, 3 );
    X := Stabilizer( gl, K, U51_OnKernel );
    # Aut_S(A): conjugation by an element of S outside A (A is normal of index 3, and C_S(A) <= A)
    a := First( GeneratorsOfGroup( S ), x -> not x in A );
    P := List( mp, m -> ExponentsOfPcElement( mp, m^a ) ) * One( GF(3) );
    if not P in X then return rec( ok := false, log := "P not in X (?)" ); fi;
    Lb := U51_Canon( List( GeneratorsOfGroup( E ), e -> ExponentsOfPcElement( mp, e ) ) * One( GF(3) ) );
    if Length( Lb ) <> 2 then return rec( ok := false, log := "E/Z(A) not of dimension 2" ); fi;
    Q := BaseSteinitzVectors( IdentityMat( 4, GF(3) ), Lb ).factorspace;
    B := Stabilizer( X, Lb, OnSubspacesByCanonicalBasis );
    bad := 0; nphi := 0;
    for phi in AsList( B ) do
        o := U51_OrdersOn( phi, Lb, Q );
        if o = [ 8, 4 ] then
            nphi := nphi + 1;
            ord3 := 3^Valuation( Size( Group( phi, P ) ), 3 );
            if ord3 < 9 then bad := bad + 1; fi;
        fi;
    od;
    return rec( ok := bad = 0 and nphi > 0, sizeX := Size( X ), sizeB := Size( B ), nphi := nphi, bad := bad,
                log := Concatenation( "|X| = ", String( Size( X ) ), ", |Stab_X(l)| = ", String( Size( B ) ),
                    ", elements of order 8 on l and 4 on M/l: ", String( nphi ), ", of them with |<phi, P>|_3 < 9: ",
                    String( bad ), " (", String( Runtime() - t ), " ms)" ) );
end;

U51_Run := function( lines )
    local l, w, idx, S, t, r, keep, drop, c, cE, res, inner, r2, pre, s;
    for l in lines do
        w := SplitString( l, " " );
        idx := Int( w[1] );
        S := U51_Build( w[2] );
        t := Runtime();
        r := FS38_Cheap( S );
        if r.status <> "survive" then
            Print( "#U51 ", idx, " Stage1a ", r.status, "\n" );
            continue;
        fi;
        keep := []; drop := [];
        for c in r.cands do
            cE := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
            if Size( cE ) = 3^6 and IsAbelian( cE ) and not IsNormal( S, cE ) then
                res := U51_Check( S, cE );
                Print( "#U51 ", idx, " cand 3^6 (|S:N| = ", Index( S, Normalizer( S, cE ) ), "): ",
                       ReplacedString( res.log, "\n", " " ), " -> ", res.ok, "\n" );
                if res.ok then Add( drop, c ); else Add( keep, c ); fi;
            else
                Add( keep, c );
            fi;
        od;
        s := List( r.cands, c -> Size( c.E ) );
        inner := FS38_Cheap;
        r2 := ShallowCopy( r ); r2.cands := keep;
        FS38_Cheap := function( Y ) if IsIdenticalObj( Y, S ) then return r2; fi; return inner( Y ); end;
        pre := CALL_WITH_CATCH( FS39_PreFilter1b, [ S ] );
        FS38_Cheap := inner;
        Print( "#U51 ", idx, " candidates ", s, ", dropped by the lemma ", Length( drop ), ", left ", List( keep, c -> Size( c.E ) ),
               "; prefilter: ", pre, " (", Runtime() - t, " ms)\n" );
    od;
end;
