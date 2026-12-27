# Library of r3zfilt.g (Lemma R3Z for the candidates of S = Q*/U, |P_2(S)| = 9): the necessary conditions, the
# certificates (i), (ii) Mov / X1 / X2 with Lemma NN, (iii), and CandCheck.  Split from r3zfilt.g on 8 December 2026;
# used by r3zfilt.g and cand9.g.  Needs ASAMP (fail or Aut(S)) and AUTN (cache) set per group by the caller.
SafeDim := function( type )
    if type = "3^3" or type = "3^{1+2}_+" then return 5; fi;
    if type = "3^4" then return 7; fi;
    return 3;
end;
NamedChars := function( E )
    local ZE, PhiE, DE, O1Z, l, names, i, j, x, res, rn, ucs;
    ZE := Centre( E ); PhiE := FrattiniSubgroup( E ); DE := DerivedSubgroup( E ); O1Z := Omega( ZE, 3, 1 );
    ucs := UpperCentralSeries( E );
    l := [ ZE, PhiE, DE, O1Z, Agemo( ZE, 3 ), ucs[ Maximum( 1, Length( ucs ) - 2 ) ],
           Agemo( E, 3 ), Omega( E, 3, 1 ), Centralizer( E, PhiE ), Centralizer( E, DE ), CommutatorSubgroup( DE, E ),
           CommutatorSubgroup( PhiE, E ), Agemo( PhiE, 3 ), Centre( PhiE ) ];
    names := [ "Z", "F", "D", "O1Z", "Z3", "Z2", "E3", "O1", "CF", "CD", "D2", "FE", "F3", "ZF" ];
    res := []; rn := [];
    for i in [ 1 .. Length( l ) ] do
        if not ForAny( res, y -> y = l[i] ) then Add( res, l[i] ); Add( rn, names[i] ); fi;
    od;
    for i in [ 1 .. Length( res ) ] do for j in [ i + 1 .. Length( res ) ] do
        x := Intersection( res[i], res[j] );
        if not ForAny( res, y -> y = x ) then Add( res, x ); Add( rn, Concatenation( rn[i], "^", rn[j] ) ); fi;
    od; od;
    return [ res, rn ];
end;
# the characteristic subgroups from NamedChars, closed under products (one round) and intersections, sorted by order
CharLattice := function( E, cl )
    local L, k, i, j, x;
    L := [];
    for x in Concatenation( [ TrivialSubgroup( E ), E ], cl[1] ) do
        if not ForAny( L, y -> y = x ) then Add( L, x ); fi;
    od;
    k := Length( L );
    for i in [ 1 .. k ] do for j in [ i + 1 .. k ] do
        x := ClosureGroup( L[i], L[j] );
        if not ForAny( L, y -> y = x ) then Add( L, x ); fi;
        x := Intersection( L[i], L[j] );
        if not ForAny( L, y -> y = x ) then Add( L, x ); fi;
    od; od;
    SortBy( L, Size );
    return L;
end;
# longest-refined chain: for each member, a chain from 1 with the smallest possible maximal factor order (DP)
BestChains := function( L )
    local best, prev, i, j, f;
    best := List( L, x -> infinity ); prev := List( L, x -> 0 ); best[1] := 0;
    for i in [ 2 .. Length( L ) ] do
        for j in [ 1 .. i - 1 ] do
            if best[j] < infinity and Size( L[j] ) < Size( L[i] ) and IsSubset( L[i], L[j] ) then
                f := Maximum( best[j], LogInt( Size( L[i] ) / Size( L[j] ), 3 ) );
                if f < best[i] then best[i] := f; prev[i] := j; fi;
            fi;
        od;
    od;
    return [ best, prev ];
end;
ChainOf := function( L, bc, i ) local ch; ch := []; while i > 1 do Add( ch, L[i] ); i := bc[2][i]; od; Add( ch, L[1] ); return Reversed( ch ); end;
MovChain := function( E, NE, Zs, L )
    local X, Y, i, ch;
    X := TrivialSubgroup( E ); ch := [];
    repeat
        Y := X;
        for i in [ 1 .. Length( L ) ] do
            if IsSubset( Y, L[i] ) then continue; fi;
            if IsSubset( X, CommutatorSubgroup( L[i], NE ) ) then Y := ClosureGroup( Y, L[i] ); fi;
        od;
        if Y = X then break; fi;
        X := Y; Add( ch, String( LogInt( Size( X ), 3 ) ) );
    until IsSubset( X, Zs );
    if IsSubset( X, Zs ) then return JoinStringsWithSeparator( ch, "." ); fi;
    return fail;
end;
# Lemmas X1 and X2 (notes, section "Lemmas X1, X2"): automorphisms normalising a candidate.  For E normal in S the
# group is Stab_{Aut(S)}(E); for E not normal (case (a) of Lemma NN: E fully normalised) it is Stab_{Aut(N_S(E))}(E, Z).
if not IsBound( XLEM ) then XLEM := true; fi;
if not IsBound( NNLEM ) then NNLEM := true; fi;
LoadPackage( "autpgrp" );
ACT := function( H, a ) return Image( a, H ); end;
AUTN := [];   # cache [ NE, Aut(NE) ] for the current sample
GetP2 := function( S, NE, Ec, Zs )   # a Sylow 2-subgroup of Stab_{Aut(NE)}(Ec, Zs)
    local A, p;
    if NE = S then
        if ASAMP = fail then ASAMP := AutomorphismGroup( S ); fi;
        return SylowSubgroup( Stabilizer( ASAMP, Ec, ACT ), 2 );
    fi;
    p := PositionProperty( AUTN, x -> x[1] = NE );
    if p = fail then Add( AUTN, [ NE, AutomorphismGroup( NE ) ] ); p := Length( AUTN ); fi;
    A := Stabilizer( AUTN[p][2], Ec, ACT );
    return SylowSubgroup( Stabilizer( A, Zs, ACT ), 2 );
end;
# X1: N_S(E)/E = 3^2; harmless if no 2-element of the group above induces an element of order 4 on N_S(E)/E
X1Harmless := function( S, NE, Ec, Zs )
    local P2, hq, Q2, pq, pre, a, A;
    P2 := GetP2( S, NE, Ec, Zs );
    hq := NaturalHomomorphismByNormalSubgroupNC( NE, Ec ); Q2 := Image( hq ); pq := Pcgs( Q2 );
    pre := List( pq, x -> PreImagesRepresentative( hq, x ) );
    for a in AsList( P2 ) do
        A := List( pre, x -> ExponentsOfPcElement( pq, Image( hq, Image( a, x ) ) ) ) * One( GF( 3 ) );
        if Order( A ) = 4 then return false; fi;
    od;
    return true;
end;
# X2: N_S(E)/E = C3 = <tE>, W characteristic in E with Z <= W <= Omega_1(Z(E)), t a transvection on W with centre c.
# Harmless if c is not in Z ("X2c"), or if no 2-element a of the group above acts on W as an involution z with
# [W, z] of order 9, z(c) = -c, z commuting with the action of t and det(z on Z) = -1 ("X2a")
X2Harmless := function( S, NE, Ec, Zs, L )
    local WW, cands, W, pw, t, tau, I, c, Zb, P2, a, A, zz, res, one;
    one := One( GF( 3 ) );
    WW := Omega( Centre( Ec ), 3, 1 );
    cands := [ WW ];
    Append( cands, Filtered( L, X -> Size( X ) = 27 and IsSubset( X, Zs ) and IsSubset( WW, X ) and X <> WW ) );
    t := First( GeneratorsOfGroup( NE ), g -> not g in Ec );
    for W in cands do
        pw := Pcgs( W );
        tau := List( pw, x -> ExponentsOfPcElement( pw, x^t ) ) * one;
        I := tau^0;
        if RankMat( tau - I ) <> 1 then continue; fi;
        c := First( TriangulizedMat( tau - I ), v -> not IsZero( v ) );
        Zb := List( Pcgs( Zs ), x -> ExponentsOfPcElement( pw, x ) ) * one;
        if RankMat( Concatenation( Zb, [ c ] ) ) > RankMat( Zb ) then return "X2c"; fi;
        P2 := GetP2( S, NE, Ec, Zs );
        res := true;
        for a in AsList( P2 ) do
            A := List( pw, x -> ExponentsOfPcElement( pw, Image( a, x ) ) ) * one;
            if A = I or A^2 <> I or RankMat( A - I ) <> 2 or c * A <> -c or A * tau <> tau * A then continue; fi;
            zz := List( Zb, v -> SolutionMat( Zb, v * A ) );
            if ForAny( zz, x -> x = fail ) then Error( "a does not normalise Z" ); fi;
            if DeterminantMat( zz ) <> -one then continue; fi;
            res := false; break;
        od;
        if res then return Concatenation( "X2a", String( LogInt( Size( W ), 3 ) ) ); fi;
    od;
    return fail;
end;
# invariants of (E, Z) under isomorphisms mapping Z to Z (for Lemma NN, case (b))
ZINV := function( E, Zs )
    local ZE, l;
    ZE := Centre( E );
    l := [ ZE, FrattiniSubgroup( E ), DerivedSubgroup( E ), Omega( ZE, 3, 1 ), Agemo( E, 3 ), Omega( E, 3, 1 ) ];
    return [ Size( E ), AbelianInvariants( E ), Exponent( E ), List( l, X -> [ Size( X ), Size( Intersection( X, Zs ) ) ] ) ];
end;
TypeOf := function( NE, E, idx )
    if idx = 3 then return "C3"; fi;
    if idx = 9 then
        if ForAny( GeneratorsOfGroup( NE ), g -> not g^3 in E ) then return "C9"; else return "3^2"; fi;
    fi;
    return FS38_SylowType( Image( NaturalHomomorphismByNormalSubgroup( NE, E ) ) );
end;
NNCaseB := fail;   # defined below
# Necessary conditions and R3Z for a subgroup Ec of S with NE = N_S(Ec).  Returns [ "drop", reason ] (Ec fails a
# necessary condition), or [ "ok", reason, type ] / [ "fail", reason, type ].  Reasons (i) Z=<name> and (iii) need no transport
# of the embedding; (ii) Mov, X1 and X2 are valid for Ec normal in S, and for Ec not normal they cover case (a) of
# Lemma NN (Ec fully normalised), case (b) being NNCaseB.
CandCheck := function( S, Ec, NE, Zs )
    local idx, type, PhiE, cl, L, bc, ie, ch, Kst, j, hj, cyc, why, iz, rsn, mc, x2, nn, ftag;
    if Size( Ec ) <= 3 or IsCyclic( Ec ) or NE = Ec then return [ "drop", "small" ]; fi;
    idx := Index( NE, Ec );
    type := TypeOf( NE, Ec, idx );
    if type = fail then return [ "drop", "type" ]; fi;
    PhiE := FrattiniSubgroup( Ec );
    if Index( Ec, PhiE ) < idx^2 then return [ "drop", "rank" ]; fi;
    if not IsSubset( Ec, Centralizer( S, Ec ) ) then return [ "drop", "nc" ]; fi;
    cl := NamedChars( Ec );
    L := CharLattice( Ec, cl );
    bc := BestChains( L );
    ie := PositionProperty( L, y -> y = Ec );
    ch := ChainOf( L, bc, ie );
    # stability on the factors of ch
    Kst := NE;
    for j in [ 2 .. Length( ch ) ] do
        hj := NaturalHomomorphismByNormalSubgroupNC( NE, ch[j-1] );
        Kst := Intersection( Kst, PreImage( hj, Centralizer( Image( hj ), Image( hj, ch[j] ) ) ) );
    od;
    if not IsSubset( Ec, Kst ) then return [ "drop", "kst" ]; fi;
    cyc := type[1] = 'C';
    if not cyc and bc[1][ie] <= SafeDim( type ) then return [ "drop", "safe" ]; fi;
    if type = "3^3" and Size( Ec ) = 3^6 and IsElementaryAbelian( Ec ) then return [ "drop", "e27" ]; fi;
    # R3Z (i), (iii); for cyclic T the safe dimension is 1
    why := cl[2]{ Filtered( [ 1 .. Length( cl[1] ) ], i -> cl[1][i] = Zs ) };
    if why <> [] then return [ "ok", Concatenation( "Z=", why[1] ), type ]; fi;
    if cyc then
        iz := Filtered( [ 1 .. Length( L ) ], i -> IsSubset( L[i], Zs ) and bc[1][i] <= 1 );
        if iz <> [] then return [ "ok", Concatenation( "iiic", String( LogInt( Size( L[ iz[1] ] ), 3 ) ) ), type ]; fi;
    else
        iz := Filtered( [ 1 .. Length( L ) ], i -> IsSubset( L[i], Zs ) and bc[1][i] <= SafeDim( type ) );
        if iz <> [] then return [ "ok", Concatenation( "iii", String( LogInt( Size( L[ iz[1] ] ), 3 ) ) ), type ]; fi;
    fi;
    ftag := Concatenation( "-w", String( LogInt( Size( Omega( Centre( Ec ), 3, 1 ) ), 3 ) ), "c", String( bc[1][ie] ) );
    if NE <> S and not NNLEM then return [ "fail", ftag, type ]; fi;
    # R3Z (ii), X1, X2
    rsn := fail;
    mc := MovChain( Ec, NE, Zs, L );
    if mc <> fail then rsn := Concatenation( "Mov", mc );
    elif XLEM and type = "3^2" and X1Harmless( S, NE, Ec, Zs ) then rsn := "X1";
    elif XLEM and type = "C3" then
        x2 := X2Harmless( S, NE, Ec, Zs, L );
        if x2 <> fail then rsn := x2; fi;
    fi;
    if rsn = fail then return [ "fail", ftag, type ]; fi;
    if NE = S then return [ "ok", rsn, type ]; fi;
    nn := NNCaseB( S, Ec, NE, Zs );
    if nn = fail then return [ "fail", Concatenation( rsn, "/nb", ftag ), type ]; fi;
    return [ "ok", Concatenation( rsn, "/", nn ), type ];
end;
# Lemma NN, case (b): Ec = E_0 not normal and not fully normalised.  The fully normalised F-conjugate V of the R3Z
# induction then satisfies |N_S(V)| > |N_S(Ec)|; for |S : N_S(Ec)| = 3, V is normal in S with (V, Z) isomorphic to
# (Ec, Z), and V is an essential subgroup with its own embedding.  For |S : Ec| = 27 (|T| = 9, |S/V| = 27) V is
# elementary abelian, so Ec must be.  Returns "nb<number of V checked>" if every such V fails a necessary condition or
# passes R3Z, else fail.
NNCaseB := function( S, Ec, NE, Zs )
    local inv, Vs, cnt, V, r, hab, A, B, M1, k;
    if Index( S, NE ) <> 3 then return fail; fi;
    k := Index( S, Ec );
    if k = 9 then
        hab := NaturalHomomorphismByNormalSubgroupNC( S, DerivedSubgroup( S ) ); A := Image( hab );
        Vs := [];
        for M1 in MaximalSubgroups( A ) do
            for B in MaximalSubgroups( M1 ) do
                if not ForAny( Vs, X -> X = B ) then Add( Vs, B ); fi;
            od;
        od;
        Vs := List( Vs, B -> PreImage( hab, B ) );
    elif k = 27 then
        if not IsElementaryAbelian( Ec ) then return "nb0"; fi;
        Vs := Filtered( NormalSubgroups( S ), V -> Size( V ) = Size( Ec ) and IsElementaryAbelian( V ) );
    else
        return fail;
    fi;
    inv := ZINV( Ec, Zs );
    cnt := 0;
    for V in Vs do
        if ZINV( V, Zs ) <> inv then continue; fi;
        r := CandCheck( S, V, S, Zs );
        if r[1] = "fail" then return fail; fi;
        cnt := cnt + 1;
    od;
    return Concatenation( "nb", String( cnt ) );
end;
# the samples are drawn first: AutomorphismGroup (autpgrp, for X1/X2) uses the random source
