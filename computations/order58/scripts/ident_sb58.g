#############################################################################
##
##  ident_sb58.g    Which groups of a list are isomorphic to one of the groups S_b(25), b = 0, 1, w (../../families/order5_8/lib.g)?
##  usage:  gap -q -b -o 2g -l ";../../../gap" -c 'IDS := [ "6.276.303031000000,242410100000" ];' ident_sb58.g < /dev/null
##
##  S_b = exp(L_b), with the generators g_1, g_2 = x(1), x(w), g_3, g_4 = v(1), v(w).  E = < v(s), d(r) > is elementary abelian of order 5^4, and E = C(v) for every v in E outside W = gamma_3.  An isomorphism S_b -> S maps E to a
##  subgroup E' = C_S(v') with these properties.  The classes of such E' correspond to the 26 lines of S/gamma_2(S) = GF(25)^2 at most, because y -> [v',y] maps S onto gamma_2(S)/W.  Aut(S_b) contains a torus which is transitive on the v(s), s <> 0, modulo W;
##  so for each E' one v' is enough as the image of v(1).  The image of v(w) is an element of E' (2 possibilities modulo W: the Galois automorphism), the image of x(1) is y_1 (24 x 25 possibilities modulo conjugation and W), and the image of x(w) is determined
##  modulo E' by the relation between [v(1),x(w)] and [v(w),x(1)] (25 possibilities).  All these are tried, so the search is complete.  Every isomorphism that is found is tested by GAP.
##
Read( "../../families/order5_8/lib.g" ); if not IsBound( S58_GroupOfId ) then Read( "stage1a58.g" ); fi;
IB_Ident := function( S, b )
    local Sb, g, gb, W, G2, G3, hom, V, vec, comm, v, E, x1, xw, s, tab, A, base, mat, lines, seen, u, c1, c2, wrd, rb, r3, cb, solve, e, y1, yw, yw0, z, tgt, c, h, N, E0, n, elW, zt, L, y, minp, coeffs, a1, a2, k, cand2, reps, p1, p2, q;
    Sb := mk( b );  g := GeneratorsOfGroup( Sb );
    G2 := DerivedSubgroup( S );  W := CommutatorSubgroup( G2, S );
    if Size( G2 ) <> 625 or Size( W ) <> 25 or Size( Centre( S ) ) <> 25 then return "sizes"; fi;
    hom := NaturalHomomorphismByNormalSubgroup( G2, W );  vec := x -> ExponentsOfPcElement( Pcgs( Image( hom ) ), x^hom ) * One( GF(5) );
    # relations of S_b: [g3,g2]^-1 [g4,g1] = c1^i c2^j with c1 = [g3,[g3,g1]], c2 = [g3,[g3,g2]], and [g4,g2] = [g3,g1]^i [g3,g2]^j c1^k c2^l
    wrd := function( x1, xw, y1, yw, a ) local p, q; p := Comm( x1, y1 ); q := Comm( x1, yw ); return p^a[1] * q^a[2] * Comm( x1, p )^a[3] * Comm( x1, q )^a[4]; end;
    rb := First( Tuples( [ 0 .. 4 ], 2 ), a -> wrd( g[3], g[4], g[1], g[2], [ 0, 0, a[1], a[2] ] ) = Comm( g[3], g[2] )^-1 * Comm( g[4], g[1] ) );
    r3 := First( Tuples( [ 0 .. 4 ], 4 ), a -> wrd( g[3], g[4], g[1], g[2], a ) = Comm( g[4], g[2] ) );
    if rb = fail or r3 = fail or not IsOne( Comm( g[1], g[2] ) ) then Error( "relations" ); fi;
    # A = matrix of w on gamma_2/gamma_3: [g3,g1] -> [g3,g2] -> [g4,g2]
    reps := List( RightTransversal( S, G2 ) );  seen := [];  n := 0;
    for v in reps do if v in G2 then continue; fi;
        E := Centralizer( S, v );  if ForAny( seen, U -> v in U ) then continue; fi;
        N := ClosureGroup( G2, E );  Add( seen, N );
        if Size( E ) <> 625 or not IsElementaryAbelian( E ) or Size( N ) <> 5^6 then continue; fi;  n := n+1;
        x1 := v;  elW := Elements( W );  zt := [];  for z in RightTransversal( G2, W ) do zt[Position( elW, Comm( x1, z ) )] := z; od;
        L := Filtered( List( RightTransversal( S, N ) ), y -> not y in N );  # 24 elements
        p1 := L[1]; p2 := First( L, y -> RankMat( [ vec( Comm( x1, p1 ) ), vec( Comm( x1, y ) ) ] ) = 2 );
        base := [ vec( Comm( x1, p1 ) ), vec( Comm( x1, p2 ) ) ];
        for xw in Filtered( List( RightTransversal( E, W ) ), e -> not e in W ) do
            mat := [ vec( Comm( xw, p1 ) ), vec( Comm( xw, p2 ) ) ] * base^-1;   # the map [x1,y] -> [xw,y]; for S_b it satisfies w^2 = r3[1] + r3[2] w
            mat := base^-1 * [ vec( Comm( xw, p1 ) ), vec( Comm( xw, p2 ) ) ];
            if mat^2 <> r3[1]*mat^0 + r3[2]*mat then continue; fi;
            for y in L do for e in RightTransversal( E, W ) do y1 := y*e;
                tgt := vec( Comm( xw, y1 ) );  yw0 := First( L, u -> vec( Comm( x1, u ) ) = tgt );
                for z in RightTransversal( E, W ) do yw := yw0*z;
                    c := Comm( x1, yw )^-1 * Comm( xw, y1 ) * wrd( x1, xw, y1, yw, [ 0, 0, rb[1], rb[2] ] )^-1;   # has to be [x1,u] for a u in gamma_2; then replace yw by yw u
                    if not c in W then continue; fi;  yw := yw * zt[Position( elW, c )];
                    if IsOne( Comm( y1, yw ) ) and Comm( xw, yw ) = wrd( x1, xw, y1, yw, r3 ) then
                        h := GroupHomomorphismByImages( Sb, S, [ g[3], g[4], g[1], g[2] ], [ x1, xw, y1, yw ] );
                        if h <> fail and IsBijective( h ) then return h; fi;
                    fi;
                od; od; od;
        od;
    od;
    return Concatenation( "no isomorphism (", String( n ), " classes of subgroups E)" );
end;
if IsBound( IDS ) then
  for id in IDS do S := S58_GroupOfId( id ); found := "none";
    for x in [ [ "S_0", Zero( F25 ) ], [ "S_1", One( F25 ) ], [ "S_w", w0 ] ] do r := IB_Ident( S, x[2] );
      if IsString( r ) then Print( "# ", id, " and ", x[1], ": ", r, " (", Runtime(), " ms)\n" ); else found := x[1]; Print( "RESULT ", id, " is isomorphic to ", x[1], " (", Runtime(), " ms)\n" ); break; fi; od;
    if found = "none" then Print( "RESULT ", id, " is not isomorphic to S_0, S_1, S_w (", Runtime(), " ms)\n" ); fi; od;
  QUIT_GAP();
fi;
