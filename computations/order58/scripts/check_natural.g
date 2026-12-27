#############################################################################
##
##  check_natural.g    Check of the rules (N1)-(N5) of natural.g on known fusion systems F with O_p(F) = 1, O^p(F) = F:  FSN_Reduce is applied to the list of the essential
##                     subgroups of F; it must keep all of them, accept them as a possible set, and give no reason for a rejection.  The same for all essential subgroups of all systems on S together.
##  usage (in this directory):  gap -q -b -o 3g -l ";../../gap" -c 'WHAT := "5_6";' check_natural.g < /dev/null 2> ../validation/natural_5_6.log
##  WHAT = "5_3", .., "5_8", "7_3", .., "7_6":  the systems on the groups of order p^n in ../../order57, ../../order76, ../../families/order5_8 and ../data/systems;  "44": the products of two systems on groups of order 5^4.
##
FS76_P := 5; if WHAT{[ 1, 2 ]} = "7_" then FS76_P := 7; fi; if FS76_P = 7 then Read( "../../order77/scripts/common.g" ); else Read( "common.g" ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/reduce.g" ) ); Read( "natural.g" ); LoadPackage( "autpgrp", false );;
NG := 0; NS := 0; NBAD := 0; NEX := [ 0, 0, 0, 0 ];;      # NEX: natural type with (ext) and |S:E| <= p^(p-2);  pairs of (N2) in one system (must be 0);  systems with sum of e(E) = rank of Z(S);  systems where (N4) applies
FSN_Test := function( S, L, name, exact ) local r, ok; if L = [] then return; fi; r := FSN_Reduce( S, L ); ok := r.reason = fail and Length( r.left ) = Length( L ); if ok and IsBound( r.sets ) and exact then ok := [ 1 .. Length( L ) ] in r.sets; fi;
  if not ok then NBAD := NBAD+1; PrintTo( "*errout*", "FAILURE ", name, ": ", r.reason, ", left ", r.left, " of ", Length( L ), "\n" ); fi; return r; end;;
FSN_Class := function( S, L, E ) return First( [ 1 .. Length( L ) ], i -> Size( L[i] ) = Size( E ) and IsConjugate( S, L[i], E ) ); end;;
FSN_Systems := function( S, T, name ) local pc, all, j, L, e, E, i, r, k, s, n, autS, m, a; pc := Pcgs( S ); all := []; NG := NG+1; k := RankPGroup( Center( S ) ); n := 0;
  for j in [ 1 .. Length( T ) ] do NS := NS+1; L := []; autS := List( T[j].data.autS, a -> GroupHomomorphismByImagesNC( S, S, AsList( pc ), List( a, v -> PcElementByExponentsNC( pc, v ) ) ) );
    for e in T[j].data.ess do Add( L, SubgroupNC( S, List( e.gens, v -> PcElementByExponentsNC( pc, v ) ) ) ); od; m := 1;      # all S-classes: the images under Aut_F(S)
    while m <= Length( L ) do for a in autS do E := Image( a, L[m] ); if FSN_Class( S, L, E ) = fail then Add( L, E ); fi; od; m := m+1; od;
    L := List( L, function( E ) local i; i := FSN_Class( S, all, E ); if i = fail then Add( all, E ); i := Length( all ); fi; return i; end ); L := Set( L ); r := FSN_Test( S, all{L}, Concatenation( name, " system ", String( j ) ), true ); if not IsRecord( r ) then continue; fi;
    s := Number( [ 1 .. Length( L ) ], i -> r.info[i].natural and ForAll( r.info[i].into, l -> l = r.conf[i] ) and Index( S, all[L[i]] ) <= FS76_P^( FS76_P-2 ) ); NEX[1] := NEX[1]+s; if s > 0 then n := n+1; fi; NEX[2] := NEX[2]+Number( r.conf, x -> x > 0 );
    if Sum( r.info, x -> x.e ) = k then NEX[3] := NEX[3]+1; fi; if IsBound( r.n4 ) and r.n4 then NEX[4] := NEX[4]+1; fi; od;
  if Length( T ) > 0 then r := FSN_Test( S, all, Concatenation( name, " all" ), false ); PrintTo( "*errout*", "# ", name, ": ", Length( T ), " systems, ", Length( all ), " classes of essential subgroups ", List( r.info, x -> [ LogInt( Size( x.E ), FS76_P ), LogInt( x.idx, FS76_P ), x.VT, x.WT, x.natural ] ), ", ", n, " systems test (N1)\n" ); fi; end;;
FSN_Load := function( file, id ) Read( file ); return ValueGlobal( Concatenation( "FS76_SYSTEMS_", String( id ) ) ); end;;
FSN_Dir := function( n, D ) local f; for f in SortedList( List( Filtered( List( DirectoryContents( D ), x -> SplitString( x, "." ) ), x -> Length( x ) = 2 and x[2] = "g" ), x -> Int( x[1] ) ) ) do
  FSN_Systems( SmallGroup( FS76_P^n, f ), FSN_Load( Concatenation( D, "/", String( f ), ".g" ), f ), Concatenation( String( FS76_P ), "^", String( n ), " #", String( f ) ) ); od; end;;
if WHAT in [ "5_3", "5_4", "5_5", "5_6" ] then FSN_Dir( Int( WHAT{[ 3 ]} ), Concatenation( FS76_REPO, "/order57/validation/", WHAT, "/data/systems" ) );
elif WHAT = "5_7" then FSN_Dir( 7, Concatenation( FS76_REPO, "/order57/data/systems" ) );
elif WHAT in [ "7_3", "7_4", "7_5" ] then FSN_Dir( Int( WHAT{[ 3 ]} ), Concatenation( FS76_REPO, "/order76/validation/", WHAT, "/data/systems" ) );
elif WHAT = "7_6" then FSN_Dir( 6, Concatenation( FS76_REPO, "/order76/data/systems" ) );
elif WHAT = "5_8" then Read( Concatenation( FS76_REPO, "/families/order5_8/lib.g" ) );
  for x in [ [ "b0", Zero( F25 ) ], [ "b1", One( F25 ) ], [ "bw", w0 ] ] do Read( Concatenation( FS76_REPO, "/families/order5_8/data/systems/", x[1], ".g" ) ); FSN_Systems( mk( x[2] ), ValueGlobal( "FS76_SYSTEMS" ), Concatenation( "S_", x[1]{[ 2 ]} ) ); od;
  Read( "gen58.g" ); Read( "stage1a58.g" ); D58 := Concatenation( FS76_REPO, "/order58/data/systems" ); for f in Filtered( DirectoryContents( D58 ), x -> Length( x ) > 2 and x{[ Length( x )-1, Length( x ) ]} = ".g" ) do
    Read( Concatenation( D58, "/", f ) ); f := f{[ 1 .. Length( f )-2 ]}; FSN_Systems( S58_GroupOfId( f ), ValueGlobal( "FS76_SYSTEMS" ), f ); od;
else V := Concatenation( FS76_REPO, "/order57/validation/5_4/data/systems/" ); S1 := SmallGroup( 625, 7 ); T1 := FSN_Load( Concatenation( V, "7.g" ), 7 );
  S := DirectProduct( S1, S1 ); pc := Concatenation( List( Pcgs( S1 ), g -> Image( Embedding( S, 1 ), g ) ), List( Pcgs( S1 ), g -> Image( Embedding( S, 2 ), g ) ) ); S := PcGroupWithPcgs( PcgsByPcSequenceNC( FamilyObj( One( S ) ), pc ) ); z := 0*[ 1 .. 4 ]; id := IdentityMat( 4 );
  FSN_Systems( S, Concatenation( List( T1, a -> List( T1, b -> rec( data := rec( autS := Concatenation( List( a.data.autS, f -> Concatenation( List( f, v -> Concatenation( v, z ) ), List( id, v -> Concatenation( z, v ) ) ) ), List( b.data.autS, f -> Concatenation( List( id, v -> Concatenation( v, z ) ), List( f, v -> Concatenation( z, v ) ) ) ) ), ess := Concatenation( List( a.data.ess, e -> rec( gens := Concatenation( List( e.gens, v -> Concatenation( v, z ) ), List( id, v -> Concatenation( z, v ) ) ) ) ),
    List( b.data.ess, e -> rec( gens := Concatenation( List( id, v -> Concatenation( v, z ) ), List( e.gens, v -> Concatenation( z, v ) ) ) ) ) ) ) ) ) ) ), "5^4 #7 x 5^4 #7" ); fi;
PrintTo( "*errout*", "TOTAL ", WHAT, ": groups ", NG, ", systems ", NS, ", failures ", NBAD, "; essential classes which test (N1): ", NEX[1], ", pairs excluded by (N2): ", NEX[2], ", systems with equality in (N3): ", NEX[3], ", systems which test (N4): ", NEX[4], "; time ", Runtime(), "\n" ); QUIT;
