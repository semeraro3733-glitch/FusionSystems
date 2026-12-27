#############################################################################
##
##  cands_products.g    PR_Cands( q1, i1, q2, i2 )   the assumptions of Theorem 17 of THEORY.md for S = SmallGroup( q1, i1 ) x SmallGroup( q2, i2 ):  for the candidates for essential subgroups of S which are left by the tests
##                               (Stage 1a and the rules (N1)-(N10)) it prints the factor E_i, and whether  (1) the candidate contains S_1 or S_2;  (2) |N_S(P)/P| = p, and P has natural type or E_i is elementary
##                               abelian with exactly one non-trivial Jordan block, of size < p;  (3) (ext): no other candidate contains an image of N_S(P) under Aut(S).
##                               Also Z(S_i) <= S_i' is tested.
##  This file is read by products58.g (p = 5) and ../../order77/scripts/products77.g (p = 7), after the files with FS58_Cheap (Stage 1a) and natural.g.
##
PR_Cands := function( q1, i1, q2, i2 )
    local S1, S2, D, S, iso, F1, F2, c, r, ok, all, i, x, f, E, info, b, type;
    S1 := SmallGroup( q1, i1 ); S2 := SmallGroup( q2, i2 ); D := DirectProduct( S1, S2 );
    S := PcGroupWithPcgs( PcgsByPcSequenceNC( FamilyObj( One( D ) ), Concatenation( List( Pcgs( S1 ), g -> Image( Embedding( D, 1 ), g ) ), List( Pcgs( S2 ), g -> Image( Embedding( D, 2 ), g ) ) ) ) );
    F1 := Subgroup( S, Pcgs( S ){[ 1 .. Length( Pcgs( S1 ) ) ]} ); F2 := Subgroup( S, Pcgs( S ){[ Length( Pcgs( S1 ) )+1 .. Length( Pcgs( S ) ) ]} );
    if not ( IsSubset( DerivedSubgroup( F1 ), Center( F1 ) ) and IsSubset( DerivedSubgroup( F2 ), Center( F2 ) ) ) then Print( "Z(S_i) is not contained in S_i'\n" ); fi;
    c := FS58_Cheap( S ); Print( "# S = ", [ q1, i1 ], " x ", [ q2, i2 ], ": Stage 1a ", c.status, "\n" ); if c.status <> "survive" then return; fi;
    r := FSN_Reduce( S, FSN_Cands( c.cands ) ); if r.reason <> fail then Print( "# rejected: ", r.reason, "\n" ); return; fi; all := true;
    for i in r.left do x := c.cands[i]; E := x.E; info := FSN_Info( S, E ); f := fail;
        if IsSubset( E, F2 ) then f := Intersection( E, F1 ); elif IsSubset( E, F1 ) then f := Intersection( E, F2 ); fi;
        type := "none"; if f <> fail and info.idx = FS76_P then b := FSN_Jordan( E, FrattiniSubgroup( E ), info.t );
            if info.natural then type := "natural"; elif IsElementaryAbelian( f ) and Number( b, y -> y > 1 ) = 1 and b[1] < FS76_P then type := "one block"; fi; fi;
        ok := f <> fail and type <> "none" and ForAll( r.info[i].into, l -> not l in r.left or l = r.conf[i] ); all := all and ok;
        Print( "#   |P| = ", Size( E ) ); if f <> fail then Print( ", P = E_i x S_j with E_i <= S_", First( [ 1, 2 ], j -> IsSubset( [ F1, F2 ][j], f ) ), ", |E_i| = ", Size( f ), ", exponent ", Exponent( f ), ", abelian: ", IsAbelian( f ) ); fi;
        Print( ", |N_S(P)/P| = ", info.idx, ", blocks on P/Phi(P) ", info.VT, ", type: ", type, ", assumptions ", ok, "\n" ); od;
    Print( "RESULT candidates of ", [ q1, i1 ], " x ", [ q2, i2 ], ": ", Length( r.left ), "; the assumptions of Theorem 17 hold for all: ", all, " (", Runtime(), " ms)\n" );
end;
