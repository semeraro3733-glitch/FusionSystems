#############################################################################
##
##  altest58.g    The first test for an entry (S, <al>) of the lists made by enum58.g (modes A and C), see Section 7 of ../THEORY.md.
##
##  Let F be a saturated fusion system on S with O_5(F) = 1 and O^5(F) = F, E a fully normalized essential subgroup of maximal order, T = N_S(E)/E,
##  L = O^{5'}(Out_F(E)) and K0 = O^5(O^{5'}(Aut_F(E))).  Then (up to the exceptions listed in THEORY.md) there is an entry (S, <al>) such that
##    * al(E) = E and al induces on E an element of K0 Inn(E); its image h in L normalizes T;
##    * for every al-invariant chief series 1 = A_0 < A_1 < ... of S there is an i such that K0 centralizes A_i (so all eigenvalues of al on A_i are 1) and
##      acts non-trivially on W = Omega_1( Z( E/A_i ) ); and E/A_i is the centralizer of yA_i in S/A_i for some y with yA_i in W which is an eigenvector of al.
##  The program finds all E of this form and applies necessary conditions with the action of T and al on sections of E.
##
FS58_Tau := 2^(5^7) mod 5^8;;      # the element of order 4 modulo 5^8 which is 2 modulo 5
FS58_Pow := List( [ 0 .. 3 ], w -> 2^w mod 5 );;

# S with a pcgs of eigenvectors of the automorphism al0 of order 2 or 4 of the 5-group S0:
# rec( S, pcgs, wt := weights (exponents of 2) of the generators, al := the automorphism, J := the eigenvalues modulo the exponent, n, iso := the isomorphism S0 -> S )
FS58_AdaptedOf := function( S0, al0 )
  local ser, bs, ws, l, mp, A, w, v, g, ex, J, low, lowp, k, d, c, m, S1, pcgs, fam, h, n, Z0, hZ;
  n := LogInt( Size( S0 ), 5 ); ex := Exponent( S0 ); Z0 := Center( S0 ); hZ := NaturalHomomorphismByNormalSubgroupNC( S0, Z0 );
  # a central series with elementary abelian factors through Z(S0)
  ser := Concatenation( List( Filtered( PCentralSeries( Image( hZ ), 5 ), U -> Size( U ) > 1 ), U -> PreImage( hZ, U ) ), PCentralSeries( Z0, 5 ) ); J := List( [ 0 .. 3 ], w -> FS58_Tau^w mod ex );
  bs := []; ws := []; fam := FamilyObj( One( S0 ) );
  for l in Reversed( [ 1 .. Length( ser )-1 ] ) do
    mp := ModuloPcgs( ser[l], ser[l+1] ); A := List( mp, g -> ExponentsOfPcElement( mp, ImagesRepresentative( al0, g ) )*Z(5)^0 );
    low := ShallowCopy( bs ); k := Length( low ); if k > 0 then lowp := PcgsByPcSequenceNC( fam, low ); fi; h := [];
    for w in [ 0 .. 3 ] do for v in NullspaceMat( A-Z(5)^w*A^0 ) do g := PcElementByExponentsNC( mp, List( v, IntFFE ) );
        # correct g to an exact eigenvector g^al = g^J
        for m in [ 1 .. k ] do d := ( g^J[w+1] )^-1*ImagesRepresentative( al0, g ); c := ExponentsOfPcElement( lowp, d )[m]; if c = 0 then continue; fi;
          if ws[m] = w then Error( "eigenvector" ); fi; c := -c/( FS58_Pow[ ws[m]+1 ]-FS58_Pow[ w+1 ] ) mod 5; g := g*low[m]^c; od;
        if g^J[w+1] <> ImagesRepresentative( al0, g ) then Error( "no exact eigenvector" ); fi;
        Add( h, [ g, w ] ); od; od;
    if Length( h ) <> Length( mp ) then Error( "al is not diagonalizable" ); fi;
    bs := Concatenation( List( h, z -> z[1] ), bs ); ws := Concatenation( List( h, z -> z[2] ), ws );
  od;
  S1 := PcGroupWithPcgs( PcgsByPcSequenceNC( fam, bs ) ); pcgs := FamilyPcgs( S1 ); IsPGroup( S1 );
  return rec( S := S1, pcgs := pcgs, wt := ws, J := J, ex := ex, n := n, nz := LogInt( Size( Z0 ), 5 ), base := bs, al := GroupHomomorphismByImagesNC( S1, S1, pcgs, List( [ 1 .. n ], i -> pcgs[i]^J[ ws[i]+1 ] ) ) );
end;;
# the entry: x = parsed line, im = images of the generators of P^* (strings of digits)
FS58_Adapted := function( x, im )
  local R, C, pc, u, U, nat, S0, gens, imgs;
  R := S58_Parent( x.k, x.i ); C := R.C; pc := Pcgs( C );
  u := NullspaceMat( TransposedMat( List( x.rows, r -> List( r, c -> ( INT_CHAR( c )-48 )*Z(5)^0 ) ) ) );
  U := SubgroupNC( C, List( u, v -> Product( [ 1 .. R.m ], j -> R.mg[j]^IntFFE( v[j] ) ) ) );
  nat := NaturalHomomorphismByNormalSubgroupNC( C, U ); S0 := Image( nat );
  gens := List( [ 1 .. Length( im ) ], i -> ImagesRepresentative( nat, pc[i] ) );
  imgs := List( im, s -> ImagesRepresentative( nat, PcElementByExponentsNC( pc, List( s, c -> INT_CHAR( c )-48 ) ) ) );
  return FS58_AdaptedOf( S0, GroupHomomorphismByImagesNC( S0, S0, gens, imgs ) ); end;;
# the multiplicities [ m0, m1, m2, m3 ] of the eigenvalues of al on the elementary abelian section with modulo pcgs mp
FS58_Mult := function( D, mp ) local A, n; n := Length( mp ); if n = 0 then return [ 0, 0, 0, 0 ]; fi; A := List( mp, g -> ExponentsOfPcElement( mp, ImagesRepresentative( D.al, g ) )*Z(5)^0 );
  return List( [ 0 .. 3 ], w -> n-RankMat( A-Z(5)^w*A^0 ) ); end;;
# Representatives y (exact eigenvectors, y^al = y^J with J the eigenvalue of weight w modulo the exponent of S) of the eigenvectors of weight w <> 0 of al on S/Z(S), without 1,
# up to scalars and conjugation by C_S( al ).  Every eigenvector of S/Z(S) is the image of one of S, and E = C_S( yA/A ) depends only on y modulo Z(S).
# The last D.nz elements of the pcgs generate Z(S); the elements modulo Z(S) are numbered by their first D.n-D.nz exponents.
FS58_Eigen := function( D, w )
  local pc, L, j, y, new, d, c, J, e, z, C, seen, reps, orb, g, i, p, k, r, code, pos;
  pc := D.pcgs; J := D.J[w+1]; r := D.n-D.nz; L := [ One( D.S ) ];
  for j in [ 1 .. D.n ] do new := []; for y in L do d := ( y^J )^-1*ImagesRepresentative( D.al, y ); c := ExponentOfPcElement( pc, d, j );
      if D.wt[j] = w then if c <> 0 then Error( "fixed points" ); fi; if j <= r then for e in [ 0 .. 4 ] do Add( new, y*pc[j]^e ); od; else Add( new, y ); fi;
      elif c = 0 then Add( new, y ); else Add( new, y*pc[j]^( -c/( FS58_Pow[ D.wt[j]+1 ]-FS58_Pow[ w+1 ] ) mod 5 ) ); fi; od; L := new; od;
  code := function( y ) local v, s, i; v := ExponentsOfPcElement( pc, y ); s := 0; for i in [ 1 .. r ] do s := 5*s+v[i]; od; return s+1; end;
  pos := ListWithIdenticalEntries( 5^r, 0 ); for i in [ 1 .. Length( L ) ] do pos[ code( L[i] ) ] := i; od;
  C := pc{ Filtered( [ 1 .. r ], j -> D.wt[j] = 0 ) }; seen := BlistList( [ 1 .. Length( L ) ], [] ); seen[ pos[1] ] := true; reps := [];
  for i in [ 1 .. Length( L ) ] do if seen[i] then continue; fi; Add( reps, L[i] ); orb := [ L[i] ]; seen[i] := true;
    for y in orb do for g in C do z := y^g; p := pos[ code( z ) ]; if not seen[p] then seen[p] := true; Add( orb, z ); fi; od;
      for k in [ 2, 3, 4 ] do z := y^k; p := pos[ code( z ) ]; if not seen[p] then seen[p] := true; Add( orb, z ); fi; od; od; od;
  return reps; end;;
# for w = 0 (order 2): representatives in C = C_S( al ) of the classes of elements <> 1 of C/( C meet Z(S) )
FS58_Eigen0 := function( D ) local C, j, h, U; j := Filtered( [ 1 .. D.n ], j -> D.wt[j] = 0 ); C := SubgroupNC( D.S, D.pcgs{j} ); U := Filtered( j, i -> i > D.n-D.nz );
  if U = [] then return Filtered( List( ConjugacyClasses( C ), Representative ), y -> not IsOne( y ) ); fi;
  h := NaturalHomomorphismByNormalSubgroupNC( C, SubgroupNC( D.S, D.pcgs{U} ) );
  return List( Filtered( List( ConjugacyClasses( Image( h ) ), Representative ), y -> not IsOne( y ) ), y -> PreImagesRepresentative( h, y ) ); end;;

# the conditions for one elementary abelian section M = X/Y invariant under K0, T = <ns>/E; ord = order of al (4 or 2); returns rec( ok, a, b )
#   ms the matrices of ns on M, m the multiplicities of al on M, wT = the weight of al on T
FS58_SectionOK := function( ms, m, ord, wT, small )
  local t, r1, r2, a, b, n;
  n := Length( ms[1] );
  if ord = 4 then
    if Length( ms ) = 1 then t := ms[1]; r1 := FS58_R( t ); r2 := FS58_R2( t ); a := r1-2*r2; return m[2] = a and m[4] = a and m[3] = 2*r2; fi;
    r1 := FS58_Comm( ms ); if r1 = 0 then return m[1] = n; fi;
    if wT = 2 then return m = [ n-4, 2, 0, 2 ]; else return m = [ n-4, 1, 2, 1 ]; fi;
  fi;
  # al = involution: determinant 1
  if m[3] mod 2 <> 0 then return false; fi;
  if Length( ms ) = 1 then t := ms[1]; if not small or RankMat( ( t-t^0 )^3 ) > 0 then return true; fi;
    r1 := FS58_R( t ); r2 := FS58_R2( t ); a := r1-2*r2; if wT = 0 then return m[3] = 2*a; else return a = 0 and m[3] = 2*r2; fi; fi;
  r1 := FS58_Comm( ms ); if r1 = 0 then return m[1] = n; fi;
  if wT = 0 then return m[3] = 4 and r1 = 2; elif n = 6 and r1 = 4 then return m[3] = 4; else return m[3] = 2 and r1 = 3; fi; end;;
FS58_AlStat := rec();; FS58_AlHit := function( x ) if IsBound( FS58_AlStat.( x ) ) then FS58_AlStat.( x ) := FS58_AlStat.( x )+1; else FS58_AlStat.( x ) := 1; fi; end;;
# the test of E0 = C_S( yA/A ), A = A_i
FS58_TestE := function( D, E0, A, y, ord )
  local S, N, idx, mpT, wT, mT, Phi, mpV, n, ns, ms, m, small, t, W, mpW, chars, ch, ty, ZE, q;
  S := D.S; N := Normalizer( S, E0 ); idx := Index( N, E0 ); if idx > 25 then FS58_AlHit( "idx" ); return fail; fi;
  mpT := ModuloPcgs( N, E0 ); ns := AsList( mpT );
  if idx = 25 and ( ForAny( ns, g -> not g^5 in E0 ) or not Comm( ns[1], ns[2] ) in E0 ) then FS58_AlHit( "T" ); return fail; fi;
  mT := FS58_Mult( D, mpT );
  if ord = 4 then
    if idx = 5 then if mT[3] <> 1 then FS58_AlHit( "wT" ); return fail; fi; wT := 2; elif mT[3] = 2 then wT := 2; elif mT[2] = 2 or mT[4] = 2 then wT := 1; else FS58_AlHit( "wT" ); return fail; fi;
  else if idx = 5 then wT := 0; if mT[3] = 1 then wT := 2; fi; elif mT[1] = 2 then wT := 0; elif mT[3] = 2 then wT := 2; else FS58_AlHit( "wT" ); return fail; fi; fi;
  Phi := FrattiniSubgroup( E0 ); mpV := ModuloPcgs( E0, Phi ); n := Length( mpV ); if n < 2 or ( idx = 25 and n < 4 ) then FS58_AlHit( "rank" ); return fail; fi;
  ms := List( ns, g -> FS58_Mat( mpV, g ) ); if ForAny( ms, IsOne ) then FS58_AlHit( "faithful" ); return fail; fi;
  if idx = 25 and not FS58_Type25( ms ) then FS58_AlHit( "type25" ); return fail; fi;
  small := idx = 25 or RankMat( ( ms[1]-ms[1]^0 )^3 ) = 0; m := FS58_Mult( D, mpV );
  if small and Size( A ) > 1 and Size( ClosureGroup( E0, Centralizer( N, A ) ) ) < Size( N ) then FS58_AlHit( "CA" ); return fail; fi;
  if not FS58_SectionOK( ms, m, ord, wT, small ) then FS58_AlHit( "V" ); return fail; fi;
  if ord = 4 and idx = 5 and m[2] = 0 then FS58_AlHit( "noN" ); return fail; fi;
  if ord = 2 and idx = 5 and small and wT = 0 and m[3] = 0 then FS58_AlHit( "noN" ); return fail; fi;
  # W = Omega_1( Z( E0/A ) )
  if Size( A ) = 1 then W := Omega( Center( E0 ), 5 ); else q := NaturalHomomorphismByNormalSubgroupNC( E0, A ); W := PreImage( q, Omega( Center( Image( q ) ), 5 ) ); fi;
  mpW := ModuloPcgs( W, A ); ms := List( ns, g -> FS58_Mat( mpW, g ) ); if ForAny( ms, IsOne ) then FS58_AlHit( "WT" ); return fail; fi;
  if not FS58_SectionOK( ms, FS58_Mult( D, mpW ), ord, wT, small ) then FS58_AlHit( "W" ); return fail; fi;
  # the further layers of the lower exponent-5 central series of E (E acts trivially on them)
  while Size( Phi ) > 1 do t := ClosureGroup( CommutatorSubgroup( Phi, E0 ), List( GeneratorsOfGroup( Phi ), g -> g^5 ) ); mpW := ModuloPcgs( Phi, t ); ms := List( ns, g -> FS58_Mat( mpW, g ) );
    if not FS58_SectionOK( ms, FS58_Mult( D, mpW ), ord, wT, small ) then FS58_AlHit( "Phi" ); return fail; fi; Phi := t; od;
  return rec( E := E0, N := N, idx := idx, wT := wT, n := n, small := small, A := A ); end;;
# the list of all candidates for the entry
FS58_AlTest := function( D, ord )
  local S, As, A, q, ZA, m, z, res, w, ys, y, E0, c, seen, i, Qs, mp, ZP, ZPA, stop;
  S := D.S; D.Z := Center( S );
  # the chief series with eigenvalue 1, up to the first step where Omega_1( Z( S/A ) ) has another eigenvalue
  As := [ TrivialSubgroup( S ) ]; Qs := [ fail ]; stop := false;
  while not stop do A := As[ Length( As ) ]; if Size( A ) = 1 then ZA := Omega( D.Z, 5 ); else q := Qs[ Length( Qs ) ]; ZA := PreImage( q, Omega( Center( Image( q ) ), 5 ) ); fi;
    mp := ModuloPcgs( ZA, A ); m := FS58_Mult( D, mp ); if m[1] < Length( mp ) then stop := true; else A := ClosureGroup( A, mp[1] ); if Size( A ) >= 5^6 then stop := true; else Add( As, A ); Add( Qs, NaturalHomomorphismByNormalSubgroupNC( S, A ) ); fi; fi; od;
  res := []; seen := []; ys := [];
  if ord = 4 then for w in [ 1, 2, 3 ] do if w in D.wt then Append( ys, FS58_Eigen( D, w ) ); fi; od; else Append( ys, FS58_Eigen( D, 2 ) ); Append( ys, FS58_Eigen0( D ) ); fi;
  D.ny := Length( ys ); D.nA := Length( As ); ZP := SubgroupNC( S, List( D.pcgs{[ D.n-D.nz+1 .. D.n ]}, z -> z^5 ) ); ZPA := List( As, A -> ClosureGroup( A, ZP ) );
  for i in [ 1 .. Length( As ) ] do A := As[i]; for y in ys do
      # ( y z )^5 in A for some z in Z(S)
      if i = 1 then if not y^5 in ZP then continue; fi; E0 := Centralizer( S, y ); else if not y^5 in ZPA[i] then continue; fi; E0 := PreImage( Qs[i], Centralizer( Image( Qs[i] ), ImagesRepresentative( Qs[i], y ) ) ); fi;
      if Size( E0 ) = Size( S ) or [ i, E0 ] in seen then continue; fi; Add( seen, [ i, E0 ] );
      if not IsSubset( E0, A ) then continue; fi;
      c := FS58_TestE( D, E0, A, y, ord ); if c <> fail then Add( res, c ); fi; od; od;
  return res; end;;
