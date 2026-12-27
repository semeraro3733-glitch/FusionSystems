#############################################################################
##
##  check_known58.g   The check of altest58.g (check_al58.g) on groups with known fusion systems.
##  usage (in this directory):   gap -q -b -o 3g -l ";../../../gap" -c 'WHAT := "5";' check_known58.g < /dev/null 2> ../validation/al_5.log
##  WHAT = "3", "4", "5", "6": the systems on the groups of order 5^3, .., 5^6 (../../order57/validation);  "7:<id>": the systems on SmallGroup( 5^7, id ) (../../order57/data/systems);
##         "b1", "bw": the systems on S_1 and S_w (../../families/order5_8);  "35", "44": products of two systems on groups of orders 5^3, 5^5 or 5^4, 5^4 (variable NUM: how many, chosen at random).
##  With WHICH58 := "1a" the general tests of Stage 1a are checked instead (check_1a58.g), with WHICH58 := "1b" Stage 1b with the rules of natural.g (check_1b58.g); with FAST58 := false without the faster functions of fast58.g.
##  Every line (WHICH58 not set): the group, |Out_F(S)|, for every class of essential subgroups of maximal order [ log|E|, |N_S(E):E|, rank E, rk(t-1), rk(t-1)^2, [ found with an involution, found with an element of order 4 ] ]
##
Read( "stage1a58.g" ); Read( "tests58.g" ); if not IsBound( FAST58 ) or FAST58 then Read( "fast58.g" ); fi; Read( "altest58.g" ); Read( "check_al58.g" ); if IsBound( WHICH58 ) and WHICH58 = "1a" then Read( "check_1a58.g" ); elif IsBound( WHICH58 ) and WHICH58 = "1b" then Read( "stage1b58.g" ); Read( "check_1b58.g" ); fi;
if not IsBound( NUM ) then NUM := 20; fi; NF58 := [ 0, 0 ]; NS58 := 0;
FS58_Systems := function( file, id ) Read( file ); return ValueGlobal( Concatenation( "FS76_SYSTEMS_", String( id ) ) ); end;
FS58_CheckFile := function( n, file, id ) local T, S, j, c; T := FS58_Systems( file, id ); S := SmallGroup( 5^n, id ); c := NilpotencyClassOfGroup( S );
  for j in [ 1 .. Length( T ) ] do NS58 := NS58+1; NF58 := NF58+FS58_CheckSystem( S, T[j].data, Concatenation( "5^", String( n ), " #", String( id ), " cl ", String( c ), " sys ", String( j ) ) ); od; end;
# the product of the systems d1 on S1 and d2 on S2 in the form of FS76_SystemData, on the pc group S1 x S2 (pcgs of S1 followed by the pcgs of S2)
FS58_Prod := function( n1, d1, n2, d2 ) local z1, z2, id1, id2; z1 := 0*[ 1 .. n1 ]; z2 := 0*[ 1 .. n2 ]; id1 := IdentityMat( n1 ); id2 := IdentityMat( n2 );
  return rec( autS := Concatenation( List( d1.autS, a -> Concatenation( List( a, v -> Concatenation( v, z2 ) ), List( id2, v -> Concatenation( z1, v ) ) ) ),
      List( d2.autS, a -> Concatenation( List( id1, v -> Concatenation( v, z2 ) ), List( a, v -> Concatenation( z1, v ) ) ) ) ),
    ess := Concatenation( List( d1.ess, e -> rec( gens := Concatenation( List( e.gens, v -> Concatenation( v, z2 ) ), List( id2, v -> Concatenation( z1, v ) ) ) ) ),
      List( d2.ess, e -> rec( gens := Concatenation( List( id1, v -> Concatenation( v, z2 ) ), List( e.gens, v -> Concatenation( z1, v ) ) ) ) ) ) ); end;
FS58_CheckProducts := function( w ) local V, T1, T2, S1, S2, n1, n2, S, pc, l, rs, x; V := Concatenation( FS76_REPO, "/order57/validation/" );
  if w = "35" then T1 := FS58_Systems( Concatenation( V, "5_3/data/systems/3.g" ), 3 ); T2 := FS58_Systems( Concatenation( V, "5_5/data/systems/30.g" ), 30 ); S1 := SmallGroup( 125, 3 ); S2 := SmallGroup( 3125, 30 ); n1 := 3; n2 := 5;
  else T1 := FS58_Systems( Concatenation( V, "5_4/data/systems/7.g" ), 7 ); T2 := T1; S1 := SmallGroup( 625, 7 ); S2 := S1; n1 := 4; n2 := 4; fi;
  S := DirectProduct( S1, S2 ); pc := Concatenation( List( Pcgs( S1 ), g -> Image( Embedding( S, 1 ), g ) ), List( Pcgs( S2 ), g -> Image( Embedding( S, 2 ), g ) ) ); S := PcGroupWithPcgs( PcgsByPcSequenceNC( FamilyObj( One( S ) ), pc ) );
  l := Cartesian( [ 1 .. Length( T1 ) ], [ 1 .. Length( T2 ) ] ); if w = "44" then l := Filtered( l, x -> x[1] <= x[2] ); fi; rs := RandomSource( IsMersenneTwister, 1 ); l := Permuted( l, Random( rs, SymmetricGroup( Length( l ) ) ) ); l := l{[ 1 .. Minimum( NUM, Length( l ) ) ]};
  for x in l do NS58 := NS58+1; NF58 := NF58+FS58_CheckSystem( S, FS58_Prod( n1, T1[x[1]].data, n2, T2[x[2]].data ), Concatenation( "product ", w, " systems ", String( x ) ) ); od; end;
if WHAT in [ "3", "4", "5", "6" ] then
  D58 := Concatenation( FS76_REPO, "/order57/validation/5_", WHAT, "/data/systems" );
  for f in SortedList( Filtered( List( DirectoryContents( D58 ), x -> SplitString( x, "." ) ), x -> Length( x ) = 2 and x[2] = "g" ) ) do FS58_CheckFile( Int( WHAT ), Concatenation( D58, "/", f[1], ".g" ), Int( f[1] ) ); od;
elif WHAT{[ 1, 2 ]} = "7:" then FS58_CheckFile( 7, Concatenation( FS76_REPO, "/order57/data/systems/", WHAT{[ 3 .. Length( WHAT ) ]}, ".g" ), Int( WHAT{[ 3 .. Length( WHAT ) ]} ) );
elif WHAT in [ "b1", "bw" ] then Read( Concatenation( FS76_REPO, "/families/order5_8/lib.g" ) ); Read( Concatenation( FS76_REPO, "/families/order5_8/data/systems/", WHAT, ".g" ) );
  if WHAT = "b1" then S := mk( One( F25 ) ); else S := mk( w0 ); fi;
  for j in [ 1 .. Length( ValueGlobal( "FS76_SYSTEMS" ) ) ] do NS58 := NS58+1; NF58 := NF58+FS58_CheckSystem( S, ValueGlobal( "FS76_SYSTEMS" )[j].data, Concatenation( "S_", WHAT{[ 2 ]}, " sys ", String( j ) ) ); od;
else FS58_CheckProducts( WHAT ); fi;
PrintTo( "*errout*", "TOTAL ", WHAT, ": ", NS58, " systems, failures ", NF58[1], ", exceptions (B') ", NF58[2], ", time ", Runtime(), "\n" ); QUIT;
