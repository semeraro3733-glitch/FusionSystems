#############################################################################
##
##  natural.g    Rules (N1)-(N5) for candidates of natural type; the theory is Section 9 of ../THEORY.md.  Used for the orders 5^8 and 7^7 (p = FS76_P >= 5).
##
##  Notation: S a p-group, F a saturated system on S with O_p(F) = 1 and O^p(F) = F, E an F-essential subgroup, T = N_S(E)/E, V = E/Phi(E), W = Omega_1(Z(E)), k = rank of Z(S).
##  E has *natural type* if |T| = p, T acts on V as a transvection and trivially on the factors L_i(E)/L_{i+1}(E), i >= 2, of the lower exponent-p central series of E.
##  Condition (ext) for E: no other essential subgroup contains a conjugate of N_S(E) under Aut(S).
##
##  (N1) If E has natural type, (ext) holds and |S:E| <= p^(p-2), then there is a normal subgroup C of S with Phi(E) <= C <= E, |E:C| = p^2, S/C of maximal class and |S : C C_S(C)| <= p
##       ( = 1 if |S:E| <= p^(p-3) ).
##  (N2) If E has natural type and R = N_S(E) acts on R/Phi(R) such that N_S(R)/R has order p with exactly one non-trivial Jordan block, of size 2 or 3, then E and R are not both essential.
##       So such an R does not count in (ext).
##  (N3) Sum of the e(E) over the S-classes of essential subgroups >= k, where e(E) = the number of non-trivial Jordan blocks of T on W if |T| = p and all blocks are smaller than p (else e(E) = k).
##  (N4) If all e(E) are 0 or 1, with T a transvection on W and (ext) for those with e(E) = 1, then (p-1)^k divides |Aut(S)|.
##  (N5) after pruning by (N1): (R4), (R3a) and (R6) for the remaining candidates.
##
FSN_Jordan := function( X, Y, t )      # Jordan block sizes (decreasing) of t on the elementary abelian section X/Y
  local p, mp, n, m, r, a, i, ty; p := FS76_P; mp := ModuloPcgs( X, Y ); n := Length( mp ); if n = 0 then return []; fi;
  m := List( mp, x -> ExponentsOfPcElement( mp, x^t )*Z(p)^0 )-IdentityMat( n, GF( p ) ); r := [ n ]; a := m^0; for i in [ 1 .. n+1 ] do a := a*m; Add( r, RankMat( a ) ); od;
  ty := []; for i in [ 1 .. n ] do Append( ty, ListWithIdenticalEntries( ( r[i]-r[i+1] )-( r[i+1]-r[i+2] ), i ) ); od; return Reversed( ty ); end;
FSN_LowerP := function( E )            # the lower exponent-p central series of E
  local p, L, U, x, y; p := FS76_P; L := [ E ]; U := E; while Size( U ) > 1 do U := ClosureGroup( CommutatorSubgroup( U, E ), List( GeneratorsOfGroup( U ), x -> x^p ) ); Add( L, U ); od; return L; end;
FSN_Info := function( S, E )
  local p, r, L, k, i, b; p := FS76_P; r := rec( E := E, N := Normalizer( S, E ), k := RankPGroup( Center( S ) ), natural := false, refl := false ); r.idx := Index( r.N, E ); r.e := r.k; r.VT := [];
  if r.idx <> p then return r; fi; r.t := First( GeneratorsOfGroup( r.N ), x -> not x in E ); L := FSN_LowerP( E ); r.VT := FSN_Jordan( E, L[2], r.t );
  b := FSN_Jordan( Omega( Center( E ), p ), TrivialSubgroup( S ), r.t ); r.WT := b; if not ForAny( b, x -> x >= p ) then r.e := Number( b, x -> x >= 2 ); r.refl := r.e = 1 and b[1] = 2; fi;
  r.natural := r.VT[1] = 2 and Number( r.VT, x -> x > 1 ) = 1 and ForAll( [ 2 .. Length( L )-1 ], i -> ForAll( FSN_Jordan( L[i], L[i+1], r.t ), x -> x = 1 ) ); return r; end;
# (N1): is there a subgroup C as required?
FSN_HasC := function( S, r )
  local p, E, j, Y, hom, Q, Eb, X, tb, y, m, bas, tup, C, C0, lim; p := FS76_P; E := r.E; j := LogInt( Index( S, E ), p ); if j > p-2 then return true; fi;
  Y := NormalClosure( S, FrattiniSubgroup( E ) ); if not IsSubset( E, Y ) or Index( E, Y ) < p^2 then return false; fi;
  hom := NaturalHomomorphismByNormalSubgroup( S, Y ); Q := Image( hom ); Eb := Image( hom, E ); tb := Image( hom, r.t );
  if j <= p-3 then X := Intersection( Eb, Center( Q ) ); lim := 1; else X := Intersection( Eb, Centralizer( Q, tb ) ); lim := p; fi;
  if Index( Eb, X ) > p^2 then return false; fi; if Index( Eb, X ) = p^2 then X := [ X ]; else
    y := Comm( First( GeneratorsOfGroup( Eb ), x -> not x in X ), tb ); if IsOne( y ) or not y in X then return false; fi;
    bas := []; C := Subgroup( Q, [ y ] ); for m in GeneratorsOfGroup( X ) do if not m in C then Add( bas, m ); C := ClosureGroup( C, m ); fi; od;
    X := Iterator( Tuples( [ 0 .. p-1 ], Length( bas ) ) ); X := List( X, tup -> Subgroup( Q, List( [ 1 .. Length( bas ) ], i -> bas[i]*y^tup[i] ) ) ); fi;
  for C in X do if not IsNormal( Q, C ) then continue; fi; if j >= 1 and NilpotencyClassOfGroup( Q/C ) <> j+1 then continue; fi;
    C0 := PreImage( hom, C ); if Size( C0 )*Size( Centralizer( S, C0 ) )/Size( Center( C0 ) )*lim < Size( S ) then continue; fi; return true; od; return false; end;
# does the S-class of A contain a member that lies in B ?
FSN_Into := function( S, A, B ) return Size( A ) <= Size( B ) and ForAny( RightTransversal( S, Normalizer( S, B ) ), g -> IsSubset( B^g, A ) ); end;
# the pruning; L = representatives of the S-classes of the candidates.  Returns rec( left := indices, info := .., reason := fail or a string )
FSN_Reduce := function( S, L )
  local p, I, n, isN, okR, i, l, ext, left, changed, res, x, k, best, sub, conf, tot, D; p := FS76_P; n := Length( L ); I := List( L, E -> FSN_Info( S, E ) );
  # conf[i] = the index of the class of N_S(E_i), if it is a candidate and (N2) applies; into[i] = the indices of the classes containing a conjugate of N_S(E_i)
  conf := ListWithIdenticalEntries( n, 0 );
  for i in [ 1 .. n ] do I[i].into := Filtered( [ 1 .. n ], l -> l <> i and Size( L[l] ) >= Size( I[i].N ) and FSN_Into( S, I[i].N, L[l] ) );
    if I[i].natural then l := First( I[i].into, l -> Size( L[l] ) = Size( I[i].N ) ); if l <> fail and I[l].idx = p and Number( I[l].VT, x -> x > 1 ) = 1 and I[l].VT[1] <= 3 then conf[i] := l; fi; fi; od;
  ext := function( i, left ) return ForAll( I[i].into, l -> not l in left or l = conf[i] ); end;
  for i in [ 1 .. n ] do I[i].hasC := not I[i].natural or FSN_HasC( S, I[i] ); od;
  left := [ 1 .. n ]; repeat changed := false; for i in ShallowCopy( left ) do if not I[i].hasC and ext( i, left ) then RemoveSet( left, i ); changed := true; fi; od; until not changed;
  res := rec( left := left, info := I, conf := conf, reason := fail ); k := RankPGroup( Center( S ) );
  if left = [] then res.reason := "no candidate left (N1)"; return res; fi;
  if Length( left ) = 1 and IsNormal( S, L[left[1]] ) then res.reason := "one candidate left, normal in S (N1, R3a)"; return res; fi;
  # (N3)
  best := 0; if Length( left ) <= 14 then for sub in Combinations( left ) do if ForAny( sub, i -> conf[i] in sub ) then continue; fi; best := Maximum( best, Sum( sub, i -> I[i].e ) ); if best >= k then break; fi; od;
  else best := Sum( left, i -> I[i].e ); fi;
  if best < k then res.reason := Concatenation( "the centre: ", String( best ), " < rank ", String( k ), " (N3)" ); return res; fi;
  # (N4)
  res.n4 := k >= 1 and ForAll( left, i -> I[i].e = 0 or ( I[i].refl and ext( i, left ) ) );
  if res.n4 then res.aut := AutomorphismGroupPGroup( S ).size; if res.aut mod (p-1)^k <> 0 then res.reason := Concatenation( "(p-1)^", String( k ), " does not divide |Aut(S)| (N4)" ); return res; fi; fi;
  return res; end;
