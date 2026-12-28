##  count58_types.g   The types O^{5'}(F) of the known systems F on 5^4 #7 and 5^5 #30, for part (2) of count58.g (helper A, 27 December 2026).
##  usage:  gap -q -b -o 2500m -c 'N := 5; I := 30; MODN := 6; MODI := 0;' count58_types.g < /dev/null      (the systems number j with j mod MODN = MODI; without MODN all; 5^5 #30: about 6 minutes in one process)
##  DV: the directory with the data 5_<N>/data/systems/<I>.g (order57/validation).  For every system one line P with: the group Out_F(S) and its part Gam0 = Out_{F0}(S), F0 = O^{5'}(F), as pairs ( r, s ):
##  2^r on S/A, 2^s on A/[A,S], A the abelian maximal subgroup; the index of foc(F0) in S; for the classes of essential subgroups E: log_5 |E|, the order of O^{5'}(Out_F(E)), and the coordinates i of the maximal
##  subgroups that contain E ( < x a^i > with x outside A; fail for E = A ).  Two systems have the same F0 iff the last entries and Gam0 agree up to Aut(S); H(F0) = the largest Out_F(S) of the type, modulo Gam0.
if not IsBound( DV ) then DV := "../../order57/validation/"; fi; D := DV;; SizeScreen( [ 4000, 100 ] );; p := 5;; if not IsBound( MODN ) then MODN := 1; MODI := 0; fi; OPA := fail;; OPx := fail;; OPa := fail;;
OP_Load := function( n, i ) Read( Concatenation( D, "5_", String( n ), "/data/systems/", String( i ), ".g" ) ); return ValueGlobal( Concatenation( "FS76_SYSTEMS_", String( i ) ) ); end;;
OP_Mat := function( S, f ) local mp; mp := ModuloPcgs( S, FrattiniSubgroup( S ) ); return List( mp, x -> ExponentsOfPcElement( mp, Image( f, x ) )*Z(p)^0 ); end;;
# O^{p'}(A): the normal closure of a Sylow p-subgroup
OP_Op := function( A ) return NormalClosure( A, SylowSubgroup( A, p ) ); end;;
OP_System := function( S, T )      # returns rec( Gam, Gam0, ess )
  local pc, autS, inn, Gam, ess, e, E, gE, a, A, O, N, L, m, x, y, cl, g, G0, i, tors, r, f, stab, h, el; pc := Pcgs( S ); inn := List( pc, g -> ConjugatorAutomorphism( S, g ) );
  autS := List( T.data.autS, a -> GroupHomomorphismByImagesNC( S, S, AsList( pc ), List( a, v -> PcElementByExponentsNC( pc, v ) ) ) ); for a in autS do SetIsBijective( a, true ); od;
  Gam := Group( Concatenation( autS, inn ) ); ess := []; G0 := ShallowCopy( inn );
  for e in T.data.ess do gE := List( e.gens, v -> PcElementByExponentsNC( pc, v ) ); E := Subgroup( S, gE ); 
    A := Group( List( e.auts, a -> GroupHomomorphismByImages( E, E, gE, List( a, v -> PcElementByExponentsNC( pc, v ) ) ) ) ); O := OP_Op( A );
    stab := Stabilizer( Gam, E, function( X, f ) return Image( f, X ); end ); Add( ess, rec( E := E, size := Size( E ), outF := Size( A )*Size( Center( E ) )/Size( E ), O := O, stab := stab ) );
    # the elements of the stabilizer of E in Aut_F(S) whose restriction to E lies in O^{p'}(Aut_F(E))
    h := List( GeneratorsOfGroup( stab ), f -> GroupHomomorphismByImages( E, E, gE, List( gE, x -> Image( f, x ) ) ) ); r := GroupHomomorphismByFunction( stab, Group( Concatenation( h, GeneratorsOfGroup( O ) ) ), f -> GroupHomomorphismByImages( E, E, gE, List( gE, x -> Image( f, x ) ) ) );
    Append( G0, GeneratorsOfGroup( PreImage( r, Intersection( O, Image( r ) ) ) ) ); od;
  return rec( S := S, Gam := Gam, Gam0 := NormalClosure( Gam, Group( G0 ) ), ess := ess ); end;;
OP_Log := e -> First( [ 0 .. 3 ], k -> (Z(5)^k) = e );;
OP_Pairs := function( S, A, G ) local m1, m2, l; m1 := ModuloPcgs( S, A ); m2 := ModuloPcgs( A, CommutatorSubgroup( A, S ) ); if Length( m2 ) <> 1 then return "?"; fi;
  l := List( GeneratorsOfGroup( G ), f -> [ OP_Log( ExponentsOfPcElement( m1, Image( f, m1[1] ) )[1]*Z(5)^0 ), OP_Log( ExponentsOfPcElement( m2, Image( f, m2[1] ) )[1]*Z(5)^0 ) ] ); l := Set( l );
  repeat m1 := Length( l ); l := Union( l, Set( Cartesian( l, l ), x -> [ ( x[1][1]+x[2][1] ) mod 4, ( x[1][2]+x[2][2] ) mod 4 ] ) ); until Length( l ) = m1; return l; end;;
# the classes of the maximal subgroups different from A: coordinates i of < x a^i, [A,S]Phi >, for x = the first generator outside A and a in A
OP_Coord := function( S, A, x, a, X ) local C; C := ClosureGroup( FrattiniSubgroup( S ), X ); return First( [ 0 .. 4 ], i -> x*a^i in C ); end;;
OP_Foc := function( S, r ) local g, e, h, x, R; g := []; for h in GeneratorsOfGroup( r.Gam0 ) do Append( g, List( GeneratorsOfGroup( S ), x -> x^-1*Image( h, x ) ) ); od;
  for e in r.ess do for h in GeneratorsOfGroup( e.O ) do Append( g, List( GeneratorsOfGroup( e.E ), x -> x^-1*Image( h, x ) ) ); od; od; R := NormalClosure( S, Subgroup( S, g ) );
  repeat x := Size( R ); for h in GeneratorsOfGroup( r.Gam0 ) do R := ClosureGroup( R, Image( h, R ) ); od; R := NormalClosure( S, R ); until Size( R ) = x; return R; end;;
OP_Run := function( n, i ) local S, T, j, r; S := SmallGroup( p^n, i ); T := OP_Load( n, i ); 
  for j in Filtered( [ 1 .. Length( T ) ], j -> j mod MODN = MODI ) do r := OP_System( S, T[j] ); if OPA = fail then OPA := First( MaximalSubgroups( S ), IsAbelian ); OPx := First( Pcgs( S ), g -> not g in OPA ); OPa := First( Pcgs( S ), g -> g in OPA and not g in FrattiniSubgroup( S ) ); fi;
    Print( "P;", n, ";", i, ";", j, ";Gam ", OP_Pairs( S, OPA, r.Gam ), ";Gam0 ", OP_Pairs( S, OPA, r.Gam0 ), ";index of foc of O^p' ", Index( S, OP_Foc( S, r ) ), ";", List( r.ess, e -> [ LogInt( e.size, p ), Size( e.O )*Size( Center( e.E ) )/e.size, Set( Orbit( r.Gam, e.E, function( X, f ) return Image( f, X ); end ), X -> OP_Coord( S, OPA, OPx, OPa, X ) ) ] ), "\n" );
    Print( n, ";", i, ";", j, ";|Gam/Inn| ", Size( r.Gam )/( Size( S )/Size( Center( S ) ) ), ";|Gam0/Inn| ", Size( r.Gam0 )/( Size( S )/Size( Center( S ) ) ), ";", List( r.ess, e -> [ LogInt( e.size, p ), e.outF, Size( e.O )*Size( Center( e.E ) )/e.size, Index( r.Gam, e.stab ) ] ), ";", Runtime(), "\n" ); od; end;;
OP_Run( N, I ); QUIT;
