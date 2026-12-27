# T(b1,b2,c), all 54 classes of triples: the group Gamma of the automorphisms (al,ga,f) of the model
#   v(s) -> v(al s^f), x(w) -> x(ga w^f), u(t) -> u(al ga t^f), d(r) -> d(al^2 ga r^f), z(y) -> z(al^2 ga^-2 y^f), f in {1,3},
# which exist iff  b1 al ga^3 = b1^f,  b2 al^7 ga^5 = b2^f,  c ga^2 al^-2 = c^f ,
# the subgroups Theta >= Lambda = < (om^-1, om^3, 1) > up to conjugacy, and the condition foc(F_Theta) = S.
F := AsList( GF(9) );; om := Z(9);; U := Filtered( F, y -> not IsZero( y ) );;
LogF := function( al ) if IsZero( al ) then return "0"; else return Concatenation( "w", String( LogFFE( al, om ) ) ); fi; end;;
reps := [];;
for b1 in F do for b2 in F do for c in F do
  t := Set( Concatenation( List( [1,3], f -> List( U, m -> [ b1^f/m, b2^f*m, c^f*m^2 ] ) ) ) );
  if t[1] = [ b1, b2, c ] then Add( reps, t[1] ); fi;
od; od; od;
# faithful permutation action of (al,ga,f) on pairs (s,w) and on y
pts := Concatenation( Cartesian( ["v"], F ), Cartesian( ["x"], F ), Cartesian( ["z"], F ) );;
perm := function( t ) local al, ga, f; al := t[1]; ga := t[2]; f := t[3];
  return PermList( List( pts, function( p ) local m; m := rec( v := al, x := ga, z := al^2*ga^-2 ).( p[1] ); return Position( pts, [ p[1], m*p[2]^f ] ); end ) ); end;;
ytot := 0;; yb := 0;;
for t in reps do
  b1 := t[1]; b2 := t[2]; c := t[3];
  L := Filtered( Cartesian( U, U, [1,3] ), g -> b1*g[1]*g[2]^3 = b1^g[3] and b2*g[1]^7*g[2]^5 = b2^g[3] and c*g[2]^2*g[1]^-2 = c^g[3] );
  G := Group( List( L, perm ) );; Lam := Group( perm( [ om^-1, om^3, 1 ] ) );
  if Size( G ) <> Length( L ) or not IsSubset( G, Lam ) then Error( "group" ); fi;
  im := Set( F, r -> b1*r + b2*r^3 );
  sub := Filtered( List( ConjugacyClassesSubgroups( G ), ClassElementLargest -> ClassElementLargest ), x -> true );
  sub := Filtered( Concatenation( List( ConjugacyClassesSubgroups( G ), cl -> AsList( cl ) ) ), H -> IsSubset( H, Lam ) );
  # up to conjugacy in G
  cls := [];
  for H in sub do if not ForAny( cls, K -> IsConjugate( G, K, H ) ) then Add( cls, H ); fi; od;
  # foc = S iff Theta has no nontrivial fixed points on Z/im(beta), i.e. im(beta) + [Z,Theta] = Z
  foc := function( H ) local gens, span, new;
    gens := ShallowCopy( im );
    Append( gens, Concatenation( List( GeneratorsOfGroup( H ), h -> List( F, y -> pts[ Position( pts, ["z",y] )^h ][2] - y ) ) ) );
    return Size( AdditiveGroup( Concatenation( [ 0*om ], gens ) ) ) = 9; end;
  good := Filtered( cls, foc );
  Print( "(", JoinStringsWithSeparator( List( t, LogF ), "," ), ") |im beta| = ", Length( im ), ", |Gamma| = ", Size( G ), ", classes of Theta: ", Length( cls ), ", with foc = S: ", Length( good ), " of orders ", List( good, Size ), "\n" );
  ytot := ytot + Length( good ); if Length( im ) = 9 then yb := yb + Length( good ); fi;
od;
Print( "classes of triples ", Length( reps ), "; systems F_Theta with foc = S: ", ytot, ", of these on groups with beta bijective ", yb, "\n" );
QUIT;
