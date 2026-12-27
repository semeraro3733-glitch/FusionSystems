#############################################################################
##
##  check_al58.g   Check of altest58.g on groups with known fusion systems F ( O_5(F) = 1, O^5(F) = F ): every essential subgroup E of maximal order must be
##                 found by FS58_AlTest( D, 2 ) for some involution of Aut_F(S), and by FS58_AlTest( D, 4 ) for some element of order 4 if a generator t of T
##                 (|T| = 5) has blocks of size at most 3 and at least one block of size 2 on E/Phi(E), or if |T| = 25.
##
##  FS58_CheckSystem( S, d, name ):  d = rec( autS, ess := [ rec( gens, auts ) ] ) with exponent vectors as in FS76_SystemData;  returns [ number of failures, number of exceptions (B') that were missed ]
##
FS58_CheckSystem := function( S, d, name )
  local pc, el, A, AA, iso, H, cl, res, max, Es, E, orbs, o, al, ord, D, r, f, c, N, idx, mp, ms, t, need4, ok, fail1, exc, i, x, B, n, info;
  pc := Pcgs( S ); el := v -> PcElementByExponentsNC( pc, v ); n := LogInt( Size( S ), 5 );
  A := Group( Concatenation( List( d.autS, im -> GroupHomomorphismByImagesNC( S, S, AsList( pc ), List( im, el ) ) ), List( pc, g -> ConjugatorAutomorphism( S, g ) ) ) );
  SetIsGroupOfAutomorphismsFiniteGroup( A, true ); iso := IsomorphismPermGroup( A ); AA := Image( iso );
  cl := List( ConjugacyClasses( AA ), Representative ); cl := Filtered( cl, x -> Order( x ) in [ 2, 4 ] );
  Es := List( d.ess, e -> SubgroupNC( S, List( e.gens, el ) ) ); max := Maximum( List( Es, Size ) ); Es := Filtered( Es, E -> Size( E ) = max );
  orbs := List( Es, E -> Orbit( A, E, function( X, a ) return Image( a, X ); end ) ); ok := List( Es, E -> [ false, false ] ); info := [];
  for x in cl do ord := Order( x ); al := PreImagesRepresentative( iso, x ); D := FS58_AdaptedOf( S, al ); r := FS58_AlTest( D, ord );
    f := GroupHomomorphismByImagesNC( D.S, S, D.pcgs, D.base );
    for c in r do B := Image( f, c.E ); for i in [ 1 .. Length( Es ) ] do if B in orbs[i] then ok[i][ LogInt( ord, 2 ) ] := true; fi; od; od; od;
  fail1 := 0; exc := 0;
  for i in [ 1 .. Length( Es ) ] do E := Es[i]; N := Normalizer( S, E ); idx := Index( N, E ); mp := ModuloPcgs( E, FrattiniSubgroup( E ) );
    ms := List( ModuloPcgs( N, E ), g -> FS58_Mat( mp, g ) ); t := ms[1];
    need4 := idx = 25 or ( idx = 5 and IsZero( ( t-t^0 )^3 ) and FS58_R( t ) > 2*FS58_R2( t ) );
    Add( info, [ LogInt( Size( E ), 5 ), idx, Length( mp ), FS58_R( t ), FS58_R2( t ), ok[i] ] );
    if not ok[i][1] or ( need4 and not ok[i][2] ) then if idx = 5 and Size( S ) = 5*Size( E ) and IsAbelian( E ) and RankMat( ( t-t^0 )^4 ) = 1 then exc := exc+1; else fail1 := fail1+1; fi; fi; od;
  PrintTo( "*errout*", name, " |Out_F(S)|=", Size( AA )/( Size( S )/Size( Centre( S ) ) ), " ", info, " exceptions ", exc, " failures ", fail1, "\n" ); return [ fail1, exc ]; end;;
