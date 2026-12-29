#############################################################################
##  colour.g   a test that needs no automorphism group: a partition of the vectors of W = P/Phi(P) that is invariant under Aut(P)
##  (invariants of the commutator and the cube map on P/P_2, ranks on P_2/P_3, membership in known characteristic subgroups,
##  then colour refinement); the spans of the classes are Aut(P)-invariant subspaces of W.
##  V5_Colour( P, chars ):   rec( d, pc, cols := colours of the vectors 1 .. 3^d (vector with code c has coordinates of c-1 in base 3) )
##  V5_Chain( r ):           a chain of invariant subspaces of W refined by all the classes
##  V5_ColourReject( N, P, Phi, x ):  true if x in N acts trivially on all factors of the chain (then x is in O_3(Aut(P))-part: P is not radical)
##
V5_TAB := [];;
V5_Table := function( d )
    local n, vec, co, pts, i, c, r, e;
    if not IsBound( V5_TAB[d] ) then
        n := 3^d; vec := []; co := List( [ 1 .. d ], j -> [] ); pts := [];
        for i in [ 0 .. n - 1 ] do
            c := i; e := []; for r in [ 1 .. d ] do e[r] := c mod 3; co[r][i+1] := e[r]; c := QuoInt( c, 3 ); od;
            vec[i+1] := e; r := First( e, y -> y <> 0 ); if r = 1 then Add( pts, i + 1 ); fi;
        od;
        V5_TAB[d] := rec( d := d, n := n, vec := vec, co := co, pts := pts, neg := List( vec, e -> 1 + Sum( [ 1 .. d ], j -> ( ( -e[j] ) mod 3 ) * 3^(j-1) ) ), sum := [],
                          gf := List( vec, e -> ImmutableVector( GF( 3 ), e * One( GF( 3 ) ) ) ) );
    fi;
    return V5_TAB[d];
end;;
V5_Sum := function( tab, v )       # the list u -> code of v + u
    local e, l, j;
    if not IsBound( tab.sum[v] ) then
        e := tab.vec[v]; l := ListWithIdenticalEntries( tab.n, 1 );
        for j in [ 1 .. tab.d ] do l := l + List( tab.co[j], a -> ( a + e[j] ) mod 3 ) * 3^(j-1); od;
        tab.sum[v] := l;
    fi;
    return tab.sum[v];
end;;
V5_Renumber := function( tab, keys )      # keys: list over the points; returns colours of all vectors (0 for the zero vector), number of colours
    local s, cols, i, c;
    s := Set( keys ); cols := ListWithIdenticalEntries( tab.n, 0 );
    for i in [ 1 .. Length( tab.pts ) ] do c := PositionSet( s, keys[i] ); cols[ tab.pts[i] ] := c; cols[ tab.neg[ tab.pts[i] ] ] := c; od;
    return [ cols, Length( s ) ];
end;;
V5_MAXD := 7;;
V5_ColourStart := function( P, chars )        # the colours that need only ranks
    local Phi, pc, d, tab, P2, P3, pf, m, ex, C, q, pts, keys, v, i, j, k, e, rk2, ps, mats, mem, U, r, zero, row, qv, r1, r2, new, gC;
    Phi := FrattiniSubgroup( P ); pc := ModuloPcgs( P, Phi ); d := Length( pc );
    if d > V5_MAXD or Size( Phi ) = 1 then return fail; fi;
    tab := V5_Table( d ); pts := tab.pts;
    P2 := ClosureGroup( CommutatorSubgroup( Phi, P ), Agemo( Phi, 3 ) );
    pf := ModuloPcgs( Phi, P2 ); m := Length( pf );
    ex := g -> ExponentsOfPcElement( pf, g );
    C := List( [ 1 .. d ], i -> List( [ 1 .. d ], j -> 0 ) ); zero := ListWithIdenticalEntries( m, 0 );
    for i in [ 1 .. d ] do C[i][i] := zero; for j in [ 1 .. i - 1 ] do C[i][j] := ex( Comm( pc[i], pc[j] ) ); C[j][i] := List( C[i][j], a -> ( -a ) mod 3 ); od; od;
    gC := List( C, x -> ImmutableMatrix( GF( 3 ), x * One( GF( 3 ) ) ) );            # gC[i] = matrix of u -> [ p_i, u ]
    q := List( pc, g -> ex( g^3 ) * One( GF( 3 ) ) );
    rk2 := fail;
    if Size( P2 ) > 1 then
        P3 := ClosureGroup( CommutatorSubgroup( P2, P ), Agemo( P2, 3 ) ); ps := ModuloPcgs( P2, P3 );
        mats := List( pc, g -> ImmutableMatrix( GF( 3 ), List( pf, c -> ExponentsOfPcElement( ps, Comm( c, g ) ) * One( GF( 3 ) ) ) ) );
        rk2 := true;
    fi;
    mem := List( pts, v -> [] );
    for U in chars do
        r := List( GeneratorsOfGroup( U ), g -> ExponentsOfPcElement( pc, g ) * One( GF( 3 ) ) ); r := Filtered( r, e -> not IsZero( e ) );
        if Length( r ) = 0 then continue; fi;
        r := BaseMat( r ); if Length( r ) = d then continue; fi;
        r := TransposedMat( NullspaceMat( TransposedMat( r ) ) );
        for i in [ 1 .. Length( pts ) ] do if IsZero( tab.gf[ pts[i] ] * r ) then Add( mem[i], 1 ); else Add( mem[i], 0 ); fi; od;
    od;
    keys := [];
    for i in [ 1 .. Length( pts ) ] do
        v := pts[i]; e := tab.gf[v];
        row := e * gC; r1 := RankMat( row );                                        # rank of u -> [ v, u ]
        qv := e * q; if IsZero( qv ) then r2 := 0; elif RankMat( Concatenation( row, [ qv ] ) ) = r1 then r2 := 2; else r2 := 1; fi;
        j := 0; if rk2 <> fail then j := RankMat( e * mats ); fi;
        keys[i] := [ mem[i], r2, r1, j ];
    od;
    new := V5_Renumber( tab, keys );
    return rec( d := d, pc := pc, cols := new[1], num := new[2], tab := tab, C := C, m := m );
end;;
V5_ColourRefine := function( r, rounds )       # colour refinement with the relation "commute modulo P_2"; changes r
    local tab, pts, d, i, j, k, a, e, row, val, w, rnd, keys, code, new, v;
    tab := r.tab; pts := tab.pts; d := r.d;
    if not IsBound( r.rel ) then
        r.rel := [];
        for i in [ 1 .. Length( pts ) ] do
            e := tab.vec[ pts[i] ]; val := ListWithIdenticalEntries( tab.n, 0 );
            for k in [ 1 .. r.m ] do
                w := ListWithIdenticalEntries( tab.n, 0 );
                for j in [ 1 .. d ] do a := Sum( [ 1 .. d ], a -> e[a] * r.C[a][j][k] ) mod 3; if a <> 0 then w := w + a * tab.co[j]; fi; od;
                val := val + List( w, a -> a mod 3 ) * 3^(k-1);
            od;
            r.rel[i] := List( val, function( a ) if a = 0 then return 0; fi; return 1; end );
        od;
    fi;
    for rnd in [ 1 .. rounds ] do
        if r.num = Length( pts ) then break; fi;
        k := r.num + 1; keys := [];
        for i in [ 1 .. Length( pts ) ] do
            v := pts[i]; code := ( r.cols * k + r.cols{ V5_Sum( tab, v ) } ) * 2 + r.rel[i];
            Sort( code ); keys[i] := [ r.cols[v], code ];
        od;
        new := V5_Renumber( tab, keys ); if new[2] = r.num then return false; fi;
        r.cols := new[1]; r.num := new[2];
    od;
    return true;
end;;
V5_Colour := function( P, chars, maxround )
    local r; r := V5_ColourStart( P, chars ); if r <> fail and maxround > 0 then V5_ColourRefine( r, maxround ); fi; return r;
end;;
V5_Chain := function( r )
    local d, chain, c, U, i, new, X, s, one, gens, sizes, ch;
    d := r.d; one := IdentityMat( d, GF( 3 ) );
    chain := [ [], List( one, ShallowCopy ) ];
    gens := List( [ 1 .. r.num ], c -> [] );
    for i in r.tab.pts do Add( gens[ r.cols[i] ], r.tab.gf[i] ); od;
    gens := Set( List( gens, l -> BaseMat( l ) ) ); gens := Filtered( gens, U -> Length( U ) < d );
    repeat
        ch := false;
        for U in gens do
            new := [ chain[1] ];
            for i in [ 1 .. Length( chain ) - 1 ] do
                if Length( chain[i+1] ) - Length( chain[i] ) > 1 then
                    # R_i + ( U meet R_{i+1} )
                    X := SumIntersectionMat( U, chain[i+1] )[2];
                    if Length( X ) > 0 then
                        if Length( chain[i] ) > 0 then X := BaseMat( Concatenation( chain[i], X ) ); fi;
                        if Length( X ) > Length( chain[i] ) and Length( X ) < Length( chain[i+1] ) then Add( new, X ); ch := true; fi;
                    fi;
                fi;
                Add( new, chain[i+1] );
            od;
            chain := new;
            if Length( chain ) = d + 1 then return chain; fi;
        od;
    until not ch;
    return chain;
end;;
V5_TrivialOnChain := function( chain, X )     # X: the matrix of x on W; acts trivially on all factors?
    local i, one, D;
    one := X^0; D := X - one;
    for i in [ 1 .. Length( chain ) - 1 ] do
        if Length( chain[i+1] ) - Length( chain[i] ) > 1 then
            if Length( chain[i] ) = 0 then if not IsZero( chain[i+1] * D ) then return false; fi;
            elif RankMat( Concatenation( chain[i], chain[i+1] * D ) ) > Length( chain[i] ) then return false; fi;
        fi;
    od;
    return true;
end;;
