#############################################################################
##
##  psl5.g   The saturated fusion systems F with O_5(F) = 1, O^5(F) = F on the Sylow 5-subgroup S of PSL_5(q), v_5(q-1) = k (order 5^(4k): 5^4#7 for k = 1, 7.1287.10020 of order 5^8 for k = 2).
##           THEORY.md, Section 8.
##
##  S = A:<x>, A = { v in Z^5 : sum of the coordinates = 0 mod 5 } / ( 5^k Z^5 + Z(1,1,1,1,1) ), x = the cyclic shift of the coordinates; |A| = 5^m, m = 4k-1.  A is uniserial for x with the
##  elements w_i = e_0 (x-1)^i, i = 1, .., m.  D = the group of the automorphisms (r,l): x -> x^r, the coordinate i goes to r i, multiplication by the root of unity l of order 4 in Z/5^k (r, l in GF(5)*).
##  Classes of subgroups outside A:  H_i = < x w_1^i, w_m > (pearls), B_i = < x w_1^i, w_(m-1) >, i in GF(5);  (r,l) maps the class i to the class l i.
##  The systems are given by  (1) D_S <= D, the image of Aut_F(S);  (2) the classes in H and B which are essential;  (3) whether A is essential;  then Aut_F(A) = < A_5, D_S > and D_S contains (r,1) for all r = +-1.
##  Conditions:  H_i needs (r,1) in D_S for all r;  B_0 needs (r,r) in D_S for all r;  B_i, i <> 0, is not possible;  H_0 and B_0 are not both essential;  at least one H_i is essential, or A and B_0.
##
##  P5_List()   the 30 cases;   P5_System( k, c )   the fusion system in the package;   usage (in this directory):
##     gap -q -b -o 6g -l ";../../../gap" -c 'P5_K := 2;' psl5.g < /dev/null      (P5_K := 1: also the comparison with the 30 systems of ../../order57/validation/5_4)
##
if not IsBound( FS76_P ) then FS76_P := 5; FS76_N := 8; fi;
Read( "stage2_58.g" ); SetPrintFormattingStatus( "*stdout*", false );
# the cases: rec( D := generators (r,l) of D_S, H := set of indices, B := set of indices, A := true or false )
P5_Close := function( D ) local G, a, b, n; G := [ [ 1, 1 ] ]; repeat n := Length( G ); for a in ShallowCopy( G ) do for b in D do AddSet( G, [ a[1]*b[1] mod 5, a[2]*b[2] mod 5 ] ); od; od; until Length( G ) = n; return G; end;
P5_List := function()
  local res, all, gens, D, A, h, b, c, subs, ok, orb, x, key, seen, l, j, t, sg;
  all := Cartesian( [ 1 .. 4 ], [ 1 .. 4 ] ); res := []; subs := Set( Concatenation( List( all, a -> P5_Close( [ a ] ) ), List( Combinations( all, 2 ), P5_Close ) ) );
  for D in subs do seen := [];
    for A in [ false, true ] do
      if A and not ForAll( [ 1, 4 ], r -> [ r, 1 ] in D ) then continue; fi;      # D_S contains the normalizer of <x> in A_5
      for h in Combinations( [ 0 .. 4 ] ) do for b in [ [], [ 0 ] ] do
        if h <> [] and not ForAll( [ 1 .. 4 ], r -> [ r, 1 ] in D ) then continue; fi; if b <> [] and not ForAll( [ 1 .. 4 ], r -> [ r, r ] in D ) then continue; fi;
        if 0 in h and b <> [] then continue; fi; if h = [] and not ( A and b <> [] ) then continue; fi;
        if ForAny( D, d -> Set( h, i -> d[2]*i mod 5 ) <> h ) then continue; fi;
        # up to the automorphisms of S that normalize D_S: i -> l i, and i -> i+j if D_S acts trivially on the classes
        orb := []; for l in [ 1 .. 4 ] do for j in [ 0 .. 4 ] do if j = 0 or ForAll( D, d -> d[2] = 1 ) then AddSet( orb, [ A, Set( h, i -> ( l*i+j ) mod 5 ), b ] ); fi; od; od;
        if orb[1] = [ A, h, b ] then Add( res, rec( D := D, H := h, B := b, A := A ) ); fi; od; od; od; od;
  return res; end;
P5_Setup := function( k )
  local m, q, x, vec, w, zero, norm, act, ex, f, g, e, i, j, c, S, r;
  m := 4*k-1; q := 5^k;
  # sum 0 mod q, then modulo (q/5)(1,..,1): the last coordinate is reduced modulo q/5
  norm := function( v ) local s, t; s := Sum( v )/5; v := List( v, a -> ( a - s ) mod q ); t := v[5] - ( v[5] mod ( q/5 ) ); return List( v, a -> ( a - t ) mod q ); end;
  act := v -> v{[ 5, 1, 2, 3, 4 ]}; w := [ norm( [ -1, 1, 0, 0, 0 ] ) ]; for i in [ 2 .. m+1 ] do Add( w, norm( act( w[i-1] ) - w[i-1] ) ); od; zero := norm( [ 0, 0, 0, 0, 0 ] );
  if w[m] = zero or w[m+1] <> zero then Error( "m" ); fi;
  ex := function( v ) local res, i, c, u, j, y; res := []; v := norm( v ); for i in [ 1 .. m ] do for c in [ 0 .. 4 ] do u := norm( v - c*w[i] ); y := u; for j in [ 1 .. m-i ] do y := norm( act( y ) - y ); od; if y = zero then break; fi; if c = 4 then Error( "ex" ); fi; od; Add( res, c ); v := u; od; return res; end;
  f := FreeGroup( m+1 ); g := GeneratorsOfGroup( f ); e := [ g[1]^5 ];
  for i in [ 1 .. m ] do c := ex( 5*w[i] ); Add( e, g[i+1]^5 * Product( [ 1 .. m ], j -> g[j+1]^c[j] )^-1 ); c := ex( act( w[i] ) ); Add( e, g[i+1]^g[1] * Product( [ 1 .. m ], j -> g[j+1]^c[j] )^-1 ); od;
  for i in [ 2 .. m+1 ] do for j in [ 2 .. i-1 ] do Add( e, Comm( g[i], g[j] ) ); od; od;
  S := PcGroupFpGroup( f/e ); IsPGroup( S ); if Size( S ) <> 5^(m+1) then Error( "order" ); fi;
  r := rec( k := k, m := m, q := q, S := S, w := w, ex := ex, norm := norm, el := v -> Product( [ 1 .. m ], j -> S.(j+1)^( ex( v )[j] ) ) );
  r.A := SubgroupNC( S, List( [ 1 .. m ], j -> S.(j+1) ) );
  r.perm := pi -> ( v -> List( [ 0 .. 4 ], i -> v[ Position( pi, i ) ] ) );     # pi = [ image of 0, .., image of 4 ]: the entry at i goes to the place pi(i)
  r.lam := l -> First( [ 1 .. q ], a -> a mod 5 = l and a^4 mod q = 1 );
  r.autA := function( pi, l ) local h; h := r.perm( pi ); return GroupHomomorphismByImagesNC( r.A, r.A, List( [ 1 .. m ], j -> S.(j+1) ), List( [ 1 .. m ], j -> r.el( r.lam( l )*h( w[j] ) ) ) ); end;
  r.autS := function( a ) local pi, h; pi := List( [ 0 .. 4 ], i -> a[1]*i mod 5 ); h := r.perm( pi ); return GroupHomomorphismByImages( S, S, GeneratorsOfGroup( S ), Concatenation( [ S.1^a[1] ], List( [ 1 .. m ], j -> r.el( r.lam( a[2] )*h( w[j] ) ) ) ) ); end;
  return r; end;
P5_System := function( r, c )
  local S, m, ess, auts, autS, x, z, gP, P, i, reps, st, rest, d, g, s, k1, k2, y, D;
  S := r.S; m := r.m; D := c.D; autS := List( Filtered( D, d -> d <> [ 1, 1 ] ), r.autS ); if fail in autS then Error( "automorphism of S" ); fi; ess := []; auts := []; z := S.(m+1);
  if c.A then Add( ess, r.A ); Add( auts, Concatenation( [ r.autA( [ 1, 2, 3, 4, 0 ], 1 ), r.autA( [ 1, 2, 0, 3, 4 ], 1 ) ], List( D, d -> r.autA( List( [ 0 .. 4 ], i -> d[1]*i mod 5 ), d[2] ) ) ) ); fi;
  reps := Filtered( c.H, i -> i = Minimum( List( D, d -> d[2]*i mod 5 ) ) );
  rest := function( P, gP, st ) return List( st, function( d ) local g, s; g := r.autS( d ); s := RepresentativeAction( S, Image( g, P ), P ); if s = fail then Error( "class" ); fi; g := g*InnerAutomorphism( S, s ); return GroupHomomorphismByImagesNC( P, P, gP, List( gP, y -> Image( g, y ) ) ); end ); end;
  for i in reps do x := S.1*S.2^i; gP := [ x, z ]; P := SubgroupNC( S, gP ); st := Filtered( D, d -> d[2]*i mod 5 = i );
    Add( ess, P ); Add( auts, Concatenation( [ GroupHomomorphismByImagesNC( P, P, gP, [ x*z, z ] ), GroupHomomorphismByImagesNC( P, P, gP, [ x, z*x ] ) ], rest( P, gP, st ) ) ); od;
  if c.B <> [] then x := S.1; y := S.(m); gP := [ x, y, z ]; P := SubgroupNC( S, gP ); k1 := GroupHomomorphismByImages( P, P, gP, [ x*y, y, z ] ); k2 := GroupHomomorphismByImages( P, P, gP, [ x, y*x, z ] );
    if k1 = fail or k2 = fail then Error( "B_0" ); fi; Add( ess, P ); Add( auts, Concatenation( [ k1, k2 ], rest( P, gP, D ) ) ); fi;
  return FusionSystem( S, autS, ess, auts ); end;
P5_Check := function( k )
  local L, r, c, F, t, n, s, Fs, T, K, iso, hit, i, S7; L := P5_List(); Print( "# ", Length( L ), " cases, ", Number( L, c -> c.A ), " with A essential\n" ); r := P5_Setup( k ); n := 0; Fs := [];
  for c in L do t := Runtime(); F := P5_System( r, c ); s := [ IsSaturated( F ), IsOpFTrivial( F ), IsPPerfectFusionSystem( F ) ]; if s = [ true, true, true ] then n := n+1; fi; Add( Fs, F );
    Print( "SYSTEM |D_S| = ", Length( c.D ), " ", c.D{[ 1 .. Minimum( 4, Length( c.D ) ) ]}, ", A essential: ", c.A, ", H: ", c.H, ", B: ", c.B, ": saturated, O_5 = 1, O^5(F) = F: ", s, " (", Runtime()-t, " ms)\n" ); od;
  Print( "TOTAL: ", n, " systems on the Sylow 5-subgroup of PSL_5(q), v_5(q-1) = ", k, "\n" );
  if k = 1 then S7 := SmallGroup( 625, 7 ); Read( "../../order57/validation/5_4/data/systems/7.g" ); T := List( ValueGlobal( "FS76_SYSTEMS_7" ), x -> FS76_SystemFromData( S7, x.data ) );
    hit := List( Fs, F -> Filtered( [ 1 .. Length( T ) ], i -> IsIsomorphicFusionSystems( F, T[i] ) ) ); Print( "comparison with the known systems on 5^4#7: ", hit, "\n", "every known system occurs once: ", SortedList( Concatenation( hit ) ) = [ 1 .. Length( T ) ], "\n" ); fi;
  return n; end;
if IsBound( P5_K ) then P5_Check( P5_K ); fi;
