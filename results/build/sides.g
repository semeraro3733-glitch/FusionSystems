#############################################################################
##
##  sides.g   For the fusion systems F on a direct product S = S_1 x S_2 in this directory: how F is built from the two factors.
##  usage (in this directory):  gap -q -b -o 3g -l ";../../gap" -c 'PART := [ 0, 1 ];' sides.g < /dev/null > sides.0.out
##  PART := [ i, n ]: only every n-th fusion system.  The lines #SIDES of all parts, sorted, are the file sides.txt, which is read by index.py.
##
##  For an essential subgroup E = P x S_2 of F, with P essential in F_1, the normal closure N(E) of [ E, O^p(O^{p'}(Aut_F(E))) ] in S is contained in S_1.  Two such subgroups are on the same
##  side if they do not commute or have a non-trivial intersection.  The images of the groups N(E) under Aut_F(S) form two sides, and they generate subgroups M_1 of S_1 and M_2 of S_2.
##  The groups C_E( O^p(O^{p'}(Aut_F(E))) ) for the images E of the essential subgroups on the first side contain S_2, and conversely.  So the intersection C_1 of these groups for the first side contains
##  M_2, the intersection C_2 for the second side contains M_1, and S = C_1 C_2.  This is not true for the fusion system of PSU_7(2), for example, although it has the same automizers as that of PSp_4(3) wr 2.
##  G is the group induced by Aut_F(S) on M_1 and M_2, and G0 is the subgroup that does not interchange them.  A line
##      #SIDES folder/group  number of F  classes  type  k  a,b
##  gives the numbers of the essential subgroups in the list `ess' of F on each side; the type: x if G = G0, and the group G/(K_1 K_2 O_p(G)) if G interchanges M_1 and M_2, where K_i is the
##  kernel of the action of G0 on M_i;  the index k of K_1 K_2 in G0, without factors p;  and the groups G0/K_1 and G0/K_2 modulo O_p, as order.number for their numbers in the SmallGroups library.
##  If F has the constituents F_1 and F_2, these are the index k of F in F_1 x F_2 or F_1 wr 2, and the groups Out_{F_1}(S_1) and Out_{F_2}(S_2) (as far as they act faithfully on M_1 and M_2;
##  index.py compares them with the lists for S_1 and S_2).  The word `other' instead of all this means that there are not two such sides: F is not built from fusion systems on S_1 and S_2.
##
Read( "../load.g" ); SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( PART ) then PART := [ 0, 1 ]; fi;
JOBS := [ [ "3_8", "528387" ], [ "5_7", "32953" ], [ "3_9", "4034084638" ], [ "3_9", "4034084642" ], [ "3_9", "4034084640" ], [ "3_9", "347927605" ], [ "3_9", "347923739" ], [ "3_9", "347925007" ],
  [ "3_9", "355816130" ], [ "3_9", "355816132" ], [ "3_9", "355816134" ], [ "3_9", "355816150" ], [ "3_9", "355816152" ], [ "3_9", "4033258097" ], [ "3_9", "4716031896" ], [ "3_9", "4716032182" ],
  [ "3_9", "5937814051" ], [ "3_9", "UT3_3_x_UT3_9" ], [ "7_6", "262" ], [ "3_8", "528389" ], [ "3_8", "528391" ], [ "3_8", "528436" ], [ "3_8", "528438" ], [ "3_8", "528472" ],
  [ "3_8", "798624" ], [ "3_8", "1387745" ], [ "3_6", "453" ], [ "3_7", "8705" ], [ "3_7", "8707" ], [ "3_7", "8709" ], [ "5_6", "240" ] ];;
if IsBound( ONLY ) then JOBS := Filtered( JOBS, x -> x[2] in ONLY ); fi;

SD_PPrime := function( n, p ) while n mod p = 0 do n := n/p; od; return n; end;;

# [ N, C ] with N = [ E, K ] and C = C_E(K), where K = O^p(O^{p'}(<auts>)); the automorphisms are given by the images of gens
SD_Residue := function( S, E, gens, auts )
  local L, A, K, p, im, h, N, k, x, g, ch, q;
  p := PrimePGroup( S ); L := AsSSortedList( E ); A := [];
  for im in auts do h := GroupHomomorphismByImages( E, E, gens, im ); if h = fail then Error( "no homomorphism" ); fi; Add( A, PermList( List( L, x -> PositionSorted( L, ImagesRepresentative( h, x ) ) ) ) ); od;
  A := Group( A, () ); K := NormalClosure( A, SylowSubgroup( A, p ) );
  K := NormalClosure( K, Subgroup( K, Concatenation( List( Filtered( PrimeDivisors( Size( K ) ), q -> q <> p ), q -> GeneratorsOfGroup( SylowSubgroup( K, q ) ) ) ) ) );
  N := TrivialSubgroup( E );
  repeat ch := false;
    for k in GeneratorsOfGroup( K ) do for x in Concatenation( AsList( Pcgs( E ) ), GeneratorsOfGroup( N ) ) do g := x^-1 * L[ PositionSorted( L, x )^k ]; if not g in N then N := NormalClosure( E, ClosureGroup( N, g ) ); ch := true; fi; od; od;
  until not ch;
  return [ N, Subgroup( E, Filtered( L, x -> ForAll( GeneratorsOfGroup( K ), k -> PositionSorted( L, x )^k = PositionSorted( L, x ) ) ) ) ]; end;;

SD_Line := function( order, name, j )
  local r, S, p, pc, el, d, N, C, R, u, v, g, all, aut, i, k, a, new, comp, M, L, off, act, G, G0, K, P, q, type, a1, b1, ind, cls, o, X;
  r := FusionResults( order, name ); S := r.group; p := PrimePGroup( S ); pc := Pcgs( S ); el := v -> PcElementByExponentsNC( pc, v ); d := r.data[j];
  R := List( d.ess, e -> SD_Residue( S, Subgroup( S, List( e.gens, el ) ), List( e.gens, el ), List( e.auts, a -> List( a, el ) ) ) ); N := List( R, x -> NormalClosure( S, x[1] ) );
  aut := List( d.autS, a -> GroupHomomorphismByImages( S, S, AsList( pc ), List( a, el ) ) );
  all := ShallowCopy( Set( N ) ); for a in all do for k in aut do new := Image( k, a ); if not new in all then Add( all, new ); fi; od; od;
  comp := List( all, x -> [ x ] );
  for i in [ 1 .. Length( all ) ] do for k in [ 1 .. i-1 ] do if Size( Intersection( all[i], all[k] ) ) > 1 or Size( CommutatorSubgroup( all[i], all[k] ) ) > 1 then
    a := First( comp, c -> all[i] in c ); new := First( comp, c -> all[k] in c ); if not IsIdenticalObj( a, new ) then comp := Filtered( comp, c -> not IsIdenticalObj( c, a ) and not IsIdenticalObj( c, new ) ); Add( comp, Concatenation( a, new ) ); fi; fi; od; od;
  if Length( comp ) <> 2 then Print( "#SIDES ", order, "/", name, " ", j, " other\n" ); return; fi;
  cls := List( comp, c -> Filtered( [ 1 .. Length( N ) ], i -> N[i] in c ) );
  if cls[1] = [] or ( cls[2] <> [] and cls[2] < cls[1] ) then comp := Reversed( comp ); cls := Reversed( cls ); fi;
  M := List( comp, c -> ClosureGroup( TrivialSubgroup( S ), Concatenation( List( c, GeneratorsOfGroup ) ) ) );
  if Size( Intersection( M[1], M[2] ) ) > 1 or Size( CommutatorSubgroup( M[1], M[2] ) ) > 1 then Print( "#SIDES ", order, "/", name, " ", j, " other\n" ); return; fi;
  # the intersections of the groups C_E(K) for the images of the essential subgroups E on the two sides
  R := List( [ 1 .. Length( N ) ], i -> [ N[i], AsSubgroup( S, R[i][2] ) ] ); new := Concatenation( aut, List( pc, x -> InnerAutomorphismNC( S, x ) ) );
  for u in R do for k in new do v := [ Image( k, u[1] ), Image( k, u[2] ) ]; if not v in R then Add( R, v ); fi; od; od;
  C := List( comp, c -> Intersection( List( Filtered( R, u -> u[1] in c ), u -> u[2] ) ) );
  if not ( IsSubset( C[1], M[2] ) and IsSubset( C[2], M[1] ) and Size( C[1] )*Size( C[2] ) = Size( S )*Size( Intersection( C[1], C[2] ) ) ) then Print( "#SIDES ", order, "/", name, " ", j, " other\n" ); return; fi;
  L := List( M, m -> Filtered( AsSSortedList( m ), x -> x <> One( S ) ) ); off := Length( L[1] );
  act := function( h ) local f; f := function( x ) local y, q; y := ImagesRepresentative( h, x ); q := PositionSorted( L[1], y ); if q <= off and L[1][q] = y then return q; fi; q := PositionSorted( L[2], y );
      if q <= Length( L[2] ) and L[2][q] = y then return off+q; fi; Error( "not invariant" ); end; return PermList( Concatenation( List( L[1], f ), List( L[2], f ) ) ); end;
  G := Group( Concatenation( List( aut, act ), List( pc, x -> act( InnerAutomorphismNC( S, x ) ) ) ), () );
  q := OnSets( [ 1 .. off ], One( G ) ); G0 := Stabilizer( G, q, OnSets );
  K := [ Stabilizer( G0, [ 1 .. off ], OnTuples ), Stabilizer( G0, [ off+1 .. off+Length( L[2] ) ], OnTuples ) ];
  o := function( list ) local A; A := Group( List( GeneratorsOfGroup( G0 ), g -> RestrictedPerm( g, list ) ), () ); A := IdGroup( FactorGroup( A, PCore( A, p ) ) ); return Concatenation( String( A[1] ), ".", String( A[2] ) ); end;
  a1 := o( [ 1 .. off ] ); b1 := o( [ off+1 .. off+Length( L[2] ) ] ); ind := SD_PPrime( Size( G0 ) / ( Size( K[1] )*Size( K[2] ) ), p );
  if Size( G ) = Size( G0 ) then type := "x"; else X := FactorGroup( G, ClosureGroup( PCore( G, p ), ClosureGroup( K[1], K[2] ) ) ); type := ReplacedString( StructureDescription( X ), " ", "" ); fi;
  o := function( c ) if c = [] then return "-"; fi; return JoinStringsWithSeparator( List( c, String ), "," ); end;
  Print( "#SIDES ", order, "/", name, " ", j, " ", o( cls[1] ), "|", o( cls[2] ), " ", type, " ", ind, " ", a1, ",", b1, "\n" ); end;;

n := 0;;
for J in JOBS do for j in [ 1 .. FusionResults( J[1], J[2] ).number ] do n := n+1; if n mod PART[2] = PART[1] then SD_Line( J[1], J[2], j ); fi; od; od; Print( "#END\n" ); QUIT_GAP( 0 );
