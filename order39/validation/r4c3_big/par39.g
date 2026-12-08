# Parametrised descendants of order 3^9 with |P_2(S)| = 27 of the parents Q = SmallGroup(729, PID), PID in
# [440, 453, 469] (exponent 3, class 2, rank 4, Z(Q) = Phi(Q) = Q' of order 9).  8 December 2026.
# Pc generators x1..x4 (V = S/Phi), w1, w2 (W = Phi/Z), e1, e2, e3 (Z = P_2(S), central).
# The commutator form f : V x V -> W (f(x_j, x_i) = [x_j, x_i] mod Z) is, for j > i:
#   453 (3^{1+2} x 3^{1+2}): [x2, x1] = w1, [x4, x3] = w2;
#   469 (UT_3(9), V = GF(9)^2): [x3, x1] = w1, [x4, x1] = w2, [x3, x2] = w2, [x4, x2] = w1^-1;
#   440 (one degenerate form):  [x2, x1] = w1, [x4, x3] = w1, [x3, x1] = w2.
# Parameters P = 12 vectors in GF(3)^3 (lists of 3 integers): P[1..4] the nucleus (the free values of
# beta(w_k, x_i) = [w_k, x_i], the others are fixed by the Jacobi identity), P[5..8] the Z-parts of the four
# commutators [x_j, x_i] that do not define w1, w2 (relator [x_j, x_i] w^-f(x_j, x_i)), P[9..12] = x1^3 .. x4^3.
# S is a descendant of Q iff P[1..4] span GF(3)^3, and every descendant arises in this way.
PAR39 := rec();
# DEF[k] = [j, i]: w_k = [x_j, x_i];  FC[j][i] (j > i) = W-part of [x_j, x_i] as [a, b] (w1^a w2^b);
# CORR = the four other pairs [j, i] (rows 5..8); BETA[k][i] = coefficients of [w_k, x_i] on P[1..4];
# NUCREL[l] = [k, i] with P[l] = [w_k, x_i].
PAR39.453 := rec(
  DEF := [ [ 2, 1 ], [ 4, 3 ] ],
  FC := function( j, i ) if [ j, i ] = [ 2, 1 ] then return [ 1, 0 ]; elif [ j, i ] = [ 4, 3 ] then return [ 0, 1 ]; else return [ 0, 0 ]; fi; end,
  CORR := [ [ 3, 1 ], [ 4, 1 ], [ 3, 2 ], [ 4, 2 ] ],
  BETA := [ [ [ 1, 0, 0, 0 ], [ 0, 1, 0, 0 ], [ 0, 0, 0, 0 ], [ 0, 0, 0, 0 ] ],
            [ [ 0, 0, 0, 0 ], [ 0, 0, 0, 0 ], [ 0, 0, 1, 0 ], [ 0, 0, 0, 1 ] ] ],
  NUCREL := [ [ 1, 1 ], [ 1, 2 ], [ 2, 3 ], [ 2, 4 ] ] );
PAR39.469 := rec(
  DEF := [ [ 3, 1 ], [ 4, 1 ] ],
  FC := function( j, i )
      if [ j, i ] = [ 3, 1 ] then return [ 1, 0 ]; elif [ j, i ] = [ 4, 1 ] then return [ 0, 1 ];
      elif [ j, i ] = [ 3, 2 ] then return [ 0, 1 ]; elif [ j, i ] = [ 4, 2 ] then return [ 2, 0 ]; else return [ 0, 0 ]; fi; end,
  CORR := [ [ 3, 2 ], [ 4, 2 ], [ 2, 1 ], [ 4, 3 ] ],
  # beta(w1, x_i) = A, B, C, D; beta(w2, x_i) = B, -A, D, -C
  BETA := [ [ [ 1, 0, 0, 0 ], [ 0, 1, 0, 0 ], [ 0, 0, 1, 0 ], [ 0, 0, 0, 1 ] ],
            [ [ 0, 1, 0, 0 ], [ 2, 0, 0, 0 ], [ 0, 0, 0, 1 ], [ 0, 0, 2, 0 ] ] ],
  NUCREL := [ [ 1, 1 ], [ 1, 2 ], [ 1, 3 ], [ 1, 4 ] ] );
PAR39.440 := rec(
  DEF := [ [ 2, 1 ], [ 3, 1 ] ],
  FC := function( j, i )
      if [ j, i ] = [ 2, 1 ] then return [ 1, 0 ]; elif [ j, i ] = [ 4, 3 ] then return [ 1, 0 ];
      elif [ j, i ] = [ 3, 1 ] then return [ 0, 1 ]; else return [ 0, 0 ]; fi; end,
  CORR := [ [ 4, 3 ], [ 3, 2 ], [ 4, 1 ], [ 4, 2 ] ],
  # beta(w1, x_i) = A, 0, C, 0; beta(w2, x_i) = E1, C, E3, -A  (P[1..4] = A, C, E1, E3)
  BETA := [ [ [ 1, 0, 0, 0 ], [ 0, 0, 0, 0 ], [ 0, 1, 0, 0 ], [ 0, 0, 0, 0 ] ],
            [ [ 0, 0, 1, 0 ], [ 0, 1, 0, 0 ], [ 0, 0, 0, 1 ], [ 2, 0, 0, 0 ] ] ],
  NUCREL := [ [ 1, 1 ], [ 1, 3 ], [ 2, 1 ], [ 2, 3 ] ] );

# The group with "central part" given by a function CEN(l, g) (l = 1..12) returning a word in the central generators
# of the free generators g: for S, CEN(l, g) = e^P[l]; for the covering group Qs, CEN(l, g) = m_l.
MakeGroup39 := function( pid, ngen, CEN )
    local D, F, g, coll, i, j, k, fc, w, l, pos, b;
    D := PAR39.( pid );
    F := FreeGroup( ngen ); g := GeneratorsOfGroup( F );
    coll := SingleCollector( F, List( [ 1 .. ngen ], i -> 3 ) );
    for i in [ 1 .. 4 ] do SetPower( coll, i, CEN( 8 + i, g ) ); od;
    for j in [ 2 .. 4 ] do for i in [ 1 .. j - 1 ] do
        fc := D.FC( j, i );
        w := g[5]^fc[1] * g[6]^fc[2];
        pos := Position( D.CORR, [ j, i ] );
        if pos <> fail then w := w * CEN( 4 + pos, g ); fi;
        SetConjugate( coll, j, i, g[j] * w );
    od; od;
    for k in [ 1, 2 ] do for i in [ 1 .. 4 ] do
        b := D.BETA[k][i];
        w := One( F );
        for l in [ 1 .. 4 ] do w := w * CEN( l, g )^b[l]; od;
        SetConjugate( coll, 4 + k, i, g[4 + k] * w );
    od; od;
    UpdatePolycyclicCollector( coll );
    if not IsConfluent( coll ) then Error( "MakeGroup39: presentation not consistent" ); fi;
    return GroupByRwsNC( coll );
end;
MakeS39 := function( pid, P )
    return MakeGroup39( pid, 9, function( l, g ) return g[7]^( P[l][1] mod 3 ) * g[8]^( P[l][2] mod 3 ) * g[9]^( P[l][3] mod 3 ); end );
end;
MakeQs39 := function( pid )
    return MakeGroup39( pid, 18, function( l, g ) return g[6 + l]; end );
end;
RandomP39 := function()
    local P;
    repeat
        P := List( [ 1 .. 12 ], i -> List( [ 1 .. 3 ], j -> Random( [ 0 .. 2 ] ) ) );
    until RankMat( P{[ 1 .. 4 ]} * One( GF( 3 ) ) ) = 3;
    return P;
end;
# The 12 relators of M as words in images x1..x4 (any group): used for the action of Aut(Q) on M.
Relators39 := function( pid, x )
    local D, w, rel, p, fc, k;
    D := PAR39.( pid );
    w := List( D.DEF, p -> Comm( x[ p[1] ], x[ p[2] ] ) );
    rel := List( D.NUCREL, p -> Comm( w[ p[1] ], x[ p[2] ] ) );
    for p in D.CORR do
        fc := D.FC( p[1], p[2] );
        Add( rel, Comm( x[ p[1] ], x[ p[2] ] ) * w[1]^-fc[1] * w[2]^-fc[2] );
    od;
    Append( rel, List( [ 1 .. 4 ], k -> x[k]^3 ) );
    return rel;
end;
