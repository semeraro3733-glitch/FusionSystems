#############################################################################
##
##  check.g   Check of the files in this directory.
##  usage (in this directory):  gap -q -b -o 4g -l ";../gap" -c 'WHICH := [ "5_7" ]; SAT := 20;' check.g < /dev/null
##  WHICH: the directories to check (default: all); PART := [ i, n ]: only every n-th group, starting with the group number i (n > i >= 0).  For every fusion system the maps must be automorphisms, and |Out_F(S)| and the orders of the essential
##  subgroups E and of Out_F(E), computed from the generators, must be those of the description.
##  The orders of the automizers are computed from their action on S/Phi(S) and E/Phi(E): it is faithful for Out_F(S) and Out_F(E), because these groups have no normal p-subgroup different from 1.
##  FAST := false: they are computed from the automorphism groups instead (this needs hours, and some gigabytes of memory).
##  SAT := n: also the test that F is saturated, O_p(F) = 1 and O^p(F) = F for every n-th system (default 0: none; this test can take minutes for one system).
##
Read( "load.g" );
if not IsBound( WHICH ) then WHICH := [ "3_3", "3_4", "3_5", "3_6", "3_7", "3_8", "3_9", "3_10", "5_3", "5_4", "5_5", "5_6", "5_7", "5_8", "7_3", "7_4", "7_5", "7_6", "7_7" ]; fi;
if not IsBound( SAT ) then SAT := 0; fi;
if not IsBound( FAST ) then FAST := true; fi;
if not IsBound( PART ) then PART := [ 0, 1 ]; fi;   # the groups with the numbers i = PART[1] modulo PART[2]
CR_IntAfter := function( s, t ) local i, j; i := PositionSublist( s, t ); if i = fail then return fail; fi; i := i+Length( t ); j := i; while j <= Length( s ) and IsDigitChar( s[j] ) do j := j+1; od; return Int( s{[ i .. j-1 ]} ); end;;
# "3^2", "3^{1+2}_+", "81x81", "3^7 (|Z|=9, cl 3, exp 9)", ..: the order
CR_Order := function( t, p ) local i, k, w; i := PositionSublist( t, " " ); if i <> fail then t := t{[ 1 .. i-1 ]}; fi;
  if PositionSublist( t, "^{1+" ) <> fail then return p^( 1+CR_IntAfter( t, "^{1+" ) ); fi; if PositionSublist( t, "^" ) <> fail then return p^CR_IntAfter( t, "^" ); fi;
  return Product( List( SplitString( t, "x" ), Int ) ); end;;
# the order of the group of automorphisms of X/Phi(X) induced by the maps in the list auts
CR_Matrix := function( X, auts ) local mp, one; mp := ModuloPcgs( X, FrattiniSubgroup( X ) ); one := One( GF( PrimePGroup( X ) ) );
  return Size( Group( Concatenation( [ IdentityMat( Length( mp ), one ) ], List( auts, a -> List( mp, x -> ExponentsOfPcElement( mp, ImagesRepresentative( a, x ) )*one ) ) ) ) ); end;;
N := 0; BAD := 0; NSAT := 0; TOTAL := []; F := fail; r := fail; p := fail;;
for dir in WHICH do n0 := N; g := 0; names := FusionResultsGroups( dir );
  for x in names{Filtered( [ 1 .. Length( names ) ], i -> i mod PART[2] = PART[1] )} do g := g+1; r := FusionResults( dir, x[1] ); p := PrimePGroup( r.group );
    for j in [ 1 .. r.number ] do N := N+1; F := FusionResult( dir, x[1], j ); ok := ForAll( F!.autSgens, IsBijective ) and ForAll( F!.essauts, l -> ForAll( l, IsBijective ) );
      d := r.descriptions[j]; i := PositionSublist( d, "essentials: " ); w := []; s := d{[ i+12 .. Length( d ) ]};
      for t in SplitString( ReplacedString( s, "]; ", "]\n" ), "\n" ) do Add( w, [ CR_Order( t, p ), CR_IntAfter( t{[ PositionSublist( t, "Out_F(E) = " ) .. Length( t ) ]}, "of order " ) ] ); od;
      if FAST then v := List( [ 1 .. Length( F!.ess ) ], k -> [ Size( F!.ess[k] ), CR_Matrix( F!.ess[k], F!.essauts[k] ) ] ); o := CR_Matrix( r.group, F!.autSgens );
      else v := List( [ 1 .. Length( F!.ess ) ], k -> [ Size( F!.ess[k] ), Size( EssentialAutomizers( F )[k] ) / Index( F!.ess[k], Center( F!.ess[k] ) ) ] ); o := OutFSOrder( F ); fi;
      if not ( ok and o = CR_IntAfter( d, "|Out_F(S)| = " ) and SortedList( v ) = SortedList( w ) ) then BAD := BAD+1; Print( "FAILURE ", dir, " ", x[1], " system ", j, ": ", v, " and ", w, "\n" ); fi;
      if SAT > 0 and N mod SAT = 0 then NSAT := NSAT+1; if not ( IsSaturated( F ) and IsOpFTrivial( F ) and IsPPerfectFusionSystem( F ) ) then BAD := BAD+1; Print( "FAILURE ", dir, " ", x[1], " system ", j, ": not saturated or not reduced\n" ); fi; fi;
    od; Print( "checked: ", dir, " ", x[1], " (", r.number, " systems, ", Runtime(), " ms)\n" ); Unbind( FUSION_RESULTS_CACHE.( Concatenation( dir, "/", x[1] ) ) ); od; Add( TOTAL, [ dir, g, N-n0 ] ); od;
Print( "RESULT groups and systems: ", TOTAL, ", tested for saturation: ", NSAT, ", failures: ", BAD, ", ", Runtime(), " ms\n" ); QUIT_GAP();
