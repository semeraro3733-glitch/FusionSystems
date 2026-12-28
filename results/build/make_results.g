#############################################################################
##
##  make_results.g   Writes the files results/<order>/<group>.g from the systems stored by the computations (../../computations).
##  usage (in this directory):  gap -q -b -o 4g -l ";../../gap" -c 'WHICH := "5_7";' make_results.g < /dev/null
##  WHICH:  "3_3", ..., "3_10", "5_3", ..., "5_8", "7_3", ..., "7_7"  (for "5_8" and "7_7" with the absolute path of the directory gap after -l)
##  ONLY := [ "17595" ] (optional): only the files for these groups.
##  Every file is written from the group S used in the computation: the code of S and, for every system, the images of the generators.  For every
##  file it is checked that the group given by the code has the same relations as S with respect to the same generators.
##  For some groups of the orders 5^8 and 7^7 the systems are not stored in ../../computations; they are constructed here by the programs psl5.g, b4.g, construct_products.g (../../computations/order58/scripts) and
##  construct_2393.g (../../computations/order77/scripts).  These groups are written one at a time, with ONLY := [ "7.1287.10020" ], [ "C5wrC5_x_C5_x_C5" ], [ "125_3_x_3125_30" ] or [ "625_7_x_625_7" ] for "5_8" and
##  ONLY := [ "2393" ] or [ "111015" ] for "7_7" (some minutes each, half an hour for "625_7_x_625_7").
##
LoadPackage( "FusionSystems", false );; LoadPackage( "autpgrp", false );; LoadPackage( "sglppow", false );;
C := Concatenation( DirectoriesPackageLibrary( "FusionSystems", "" )[1]![1], "../../../computations/" );; R := Concatenation( C, "../results/" );;
MR_Rel := function( S ) local pc, ex, n; pc := Pcgs( S ); n := Length( pc ); ex := x -> ExponentsOfPcElement( pc, x );
  return [ RelativeOrders( pc ), List( pc, x -> ex( x^RelativeOrderOfPcElement( pc, x ) ) ), List( [ 1 .. n ], i -> List( [ 1 .. i-1 ], j -> ex( pc[i]^pc[j] ) ) ) ]; end;;
MR_Vec := function( v ) return Filtered( String( v ), c -> c <> ' ' and c <> '\n' ); end;;
# If the paper has a table for a group, the systems get the numbers in this table.  The number of the system in the computation, for the rows 1, 2, 3, ...:
MR_Order := [ [ "3_8/2221", [ 1, 2, 3, 4, 5, 7, 6 ] ], [ "3_8/704148", [ 1, 4, 2, 3, 5 ] ], [ "3_9/17595", [ 1, 2, 6, 5, 4, 3, 7 ] ],
  [ "3_8/704128", [ 1, 4, 2, 3, 5, 6, 7, 11, 12, 8, 9, 10, 17, 21, 22, 13, 18, 19, 20, 14, 15, 16, 23, 24, 25 ] ],
  # the smaller orders: the numbers are those of the tables of [PS21]; the table for 3_6/100 calls the two subgroups V_0 and V_2 of the paper V_1 and V_2
  [ "3_4/9", [ 1, 2, 3, 4, 5, 7, 6 ] ],
  [ "5_4/7", [ 1, 2, 3, 4, 5, 6, 7, 9, 8, 10, 11, 14, 12, 13, 17, 15, 16, 18, 20, 19, 21, 22, 23, 28, 26, 24, 25, 27, 30, 29 ] ],
  [ "7_4/7", [ 1, 2, 5, 3, 4, 6, 7, 8 ] ],
  [ "3_5/26", [ 1, 2, 5, 6, 4, 3, 7 ] ],
  [ "3_5/51", [ 1, 5, 2, 3, 4, 7, 6, 9, 8 ] ],
  [ "5_5/30", [ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 20, 17, 15, 21, 16, 22, 18, 19, 30, 29, 26, 23, 24, 25, 31, 27, 28, 57, 38, 37, 34, 32, 33, 39, 35, 36, 46, 45, 42, 40, 41, 47, 43, 44, 55, 54, 51, 48, 49, 50, 56, 52, 53, 58 ] ],
  [ "7_5/32", [ 1, 2, 4, 3, 5, 9, 8, 7, 6, 10 ] ],
  [ "3_6/95", [ 1, 2, 3, 4, 5, 7, 6 ] ],
  [ "3_6/307", [ 1, 5, 6, 7, 2, 3, 4, 9, 10, 8 ] ],
  [ "3_6/321", [ 1, 5, 6, 2, 3, 4, 10, 9, 8, 7, 11, 13, 12 ] ],
  [ "3_6/479", [ 2, 1, 3, 4 ] ],
  [ "5_6/631", [ 8, 7, 9, 1, 5, 6, 4, 3, 2, 16, 17, 21, 22, 20, 19, 18, 23, 10, 14, 15, 13, 12, 11, 30, 31, 35, 36, 34, 33, 32, 24, 28, 29, 27, 26, 25, 37 ] ],
  [ "5_6/643", [ 1, 2, 3, 5, 4 ] ],
  [ "3_7/386", [ 1, 2, 6, 5, 4, 3, 7 ] ],
  [ "3_7/2007", [ 1, 3, 2 ] ] ];;
# In the computations the maps stored for an essential subgroup E need not generate the whole group Aut_F(E) (the rest comes from restrictions of maps of larger subgroups), and maps may be stored for a subgroup
# that is not essential (see ../../computations/order38/scripts/stage2.g).  This happens for the following systems (../check.g finds them); their records are replaced by generators of the full groups Aut_F(E), E essential.
MR_Full := [ [ "3_8/528387", [ 12, 38, 39 ] ], [ "3_9/4034084638", [ 54, 56, 57, 58, 71, 72 ] ] ];;
MR_System := function( S, data ) local pc, el, ess; pc := Pcgs( S ); el := v -> PcElementByExponentsNC( pc, v ); ess := List( data.ess, e -> Subgroup( S, List( e.gens, el ) ) );
  return FusionSystem( S, List( data.autS, a -> GroupHomomorphismByImages( S, S, AsList( pc ), List( a, el ) ) ), ess, List( [ 1 .. Length( ess ) ], i -> List( data.ess[i].auts, a -> GroupHomomorphismByImages( ess[i], ess[i], List( data.ess[i].gens, el ), List( a, el ) ) ) ) ); end;;
MR_Normal := function( S, data ) local pc, ex, F, F2, new, comps, c, i, E, h, A, gens; pc := Pcgs( S ); ex := x -> ExponentsOfPcElement( pc, x ); F := MR_System( S, data ); new := rec( autS := data.autS, ess := [] ); comps := [];
  for i in [ 1 .. Length( F!.ess ) ] do E := F!.ess[i]; c := Set( FS_ComponentOf( F, FS_NodeOf( F, E )[1] ) ); if c in comps then continue; fi; Add( comps, c ); if not FS_IsGenuineEssentialNode( F, c[1] ) then continue; fi;
    h := FS_AutHandle( E ); A := FS_AutSubgroup( h, Concatenation( FS_AutSGenerators( F, E ), FS_AutFGenerators( F, E ) ) ); gens := List( data.ess[i].gens, v -> PcElementByExponentsNC( pc, v ) );
    Add( new.ess, rec( gens := data.ess[i].gens, auts := List( SmallGeneratingSet( A ), a -> List( gens, g -> ex( ImagesRepresentative( h.from( a ), g ) ) ) ) ) ); od;
  # the new generators are maps of F; they generate F if Aut(E) is the same in both systems for all E with stored maps
  F2 := MR_System( S, new ); for E in F!.ess do if Size( AutF( F, E ) ) <> Size( AutF( F2, E ) ) then Error( "different fusion systems" ); fi; od; return new; end;;
MR_Desc := function( d ) local i; i := PositionSublist( d, " {generators also stored for" ); if i <> fail then return d{[ 1 .. i-1 ]}; fi; return d; end;;
if not IsBound( ONLY ) then ONLY := fail; fi;
MR_Write := function( dir, file, name, S, T ) local code, H, p, out, j, e, a, b, k;
  if T = [] or ( ONLY <> fail and not file in ONLY ) then return; fi; a := First( MR_Order, x -> x[1] = Concatenation( dir, "/", file ) ); if a <> fail then T := T{a[2]}; fi; b := First( MR_Full, x -> x[1] = Concatenation( dir, "/", file ) ); if b <> fail then T := ShallowCopy( T ); for j in b[2] do T[j] := rec( desc := T[j].desc, data := MR_Normal( S, T[j].data ) ); od; fi; code := CodePcGroup( S ); H := PcGroupCode( code, Size( S ) );
  if MR_Rel( S ) <> MR_Rel( H ) then Error( "the code does not give the same presentation: ", name ); fi; p := PrimePGroup( S );
  out := OutputTextFile( Concatenation( R, dir, "/", file, ".g" ), false ); SetPrintFormattingStatus( out, false );
  AppendTo( out, "# ", name, ", of order ", p, "^", LogInt( Size( S ), p ), ": ", Length( T ), " saturated fusion system", First( [ "s", "" ], x -> ( x = "" ) = ( Length( T ) = 1 ) ), " F with O_", p, "(F) = 1 and O^", p, "(F) = F.\n" );
  AppendTo( out, "# Read this file with ../load.g; the format is explained in ../README.md.\nreturn rec(\norder := ", Size( S ), ",\nname := \"", name, "\",\ncode := ", code, ",\nsystems := [\n" );
  for j in [ 1 .. Length( T ) ] do AppendTo( out, "rec( number := ", j, ", desc := \"", MR_Desc( T[j].desc ), "\",\n     autS := ", MR_Vec( T[j].data.autS ), ",\n     ess := [" );
    for k in [ 1 .. Length( T[j].data.ess ) ] do e := T[j].data.ess[k]; if k > 1 then AppendTo( out, "," ); fi; AppendTo( out, "\n       rec( gens := ", MR_Vec( e.gens ), ",\n            auts := ", MR_Vec( e.auts ), " )" ); od;
    AppendTo( out, " ] )", First( [ ",", "" ], x -> ( x = "" ) = ( j = Length( T ) ) ), "\n" ); od;
  AppendTo( out, "] );\n" ); CloseStream( out ); Print( "RESULT ", dir, "/", file, ": ", Length( T ), " systems\n" ); end;;
MR_Load := function( file, var ) if IsBoundGlobal( var ) and not IsReadOnlyGlobal( var ) then UnbindGlobal( var ); fi; Read( file ); return ValueGlobal( var ); end;;
MR_Ids := D -> SortedList( List( Filtered( DirectoryContents( D ), f -> Length( f ) > 2 and f{[ Length( f )-1, Length( f ) ]} = ".g" ), f -> f{[ 1 .. Length( f )-2 ]} ) );;
MR_Do := function( file ) return ONLY <> fail and file in ONLY; end;;     # for the groups that are written one at a time
MR_Of := function( name, F ) return rec( desc := Concatenation( name, ": ", FS76_DescLine( FS76_Describe( F ) ) ), data := FS76_SystemData( F ) ); end;;
MR_Set := function( l ) return Concatenation( "{", JoinStringsWithSeparator( l, "," ), "}" ); end;;
if WHICH = "3_8" then D := Concatenation( C, "order38/data/systems" ); for i in MR_Ids( D ) do MR_Write( WHICH, i, Concatenation( "SmallGroup(6561,", i, ")" ), SmallGroup( 6561, Int( i ) ), MR_Load( Concatenation( D, "/", i, ".g" ), Concatenation( "FS38_SYSTEMS_", i ) ) ); od;
elif WHICH = "5_7" then D := Concatenation( C, "order57/data/systems" ); for i in MR_Ids( D ) do MR_Write( WHICH, i, Concatenation( "SmallGroup(78125,", i, ")" ), SmallGroup( 5^7, Int( i ) ), MR_Load( Concatenation( D, "/", i, ".g" ), Concatenation( "FS76_SYSTEMS_", i ) ) ); od;
elif WHICH = "7_6" then D := Concatenation( C, "order76/data/systems" ); for i in MR_Ids( D ) do MR_Write( WHICH, i, Concatenation( "SmallGroup(117649,", i, ")" ), SmallGroup( 7^6, Int( i ) ), MR_Load( Concatenation( D, "/", i, ".g" ), Concatenation( "FS76_SYSTEMS_", i ) ) ); od;
elif WHICH in [ "3_3", "3_4", "3_5", "3_6", "3_7", "5_3", "5_4", "5_5", "5_6", "7_3", "7_4", "7_5" ] then p := Int( WHICH{[ 1 ]} );; n := Int( WHICH{[ 3 ]} );;
  D := Concatenation( C, rec( 3 := "small_orders/data/", 5 := "order57/validation/", 7 := "order76/validation/" ).( p ), WHICH );; if p > 3 then D := Concatenation( D, "/data/systems" ); fi;
  for i in MR_Ids( D ) do if p = 3 then T := "FS39_SYSTEMS"; else T := Concatenation( "FS76_SYSTEMS_", i ); fi;
    MR_Write( WHICH, i, Concatenation( "SmallGroup(", String( p^n ), ",", i, ")" ), SmallGroup( p^n, Int( i ) ), MR_Load( Concatenation( D, "/", i, ".g" ), T ) ); od;
elif WHICH = "3_9" then
  for x in ReadAsFunction( Concatenation( R, "build/groups39.g" ) )() do
    MR_Write( WHICH, x[1], x[2], PcGroupCode( x[4], 3^9 ), MR_Load( Concatenation( C, "order39/data/systems/", x[3], ".g" ), "FS39_SYSTEMS" ) ); od;
elif WHICH = "3_10" then Read( Concatenation( C, "families/order3_10/model.g" ) ); MR_el := function( n ) if n = "0" then return 0*om; fi; return om^Int( n{[ 2 .. Length( n ) ]} ); end;
  D := Concatenation( C, "families/order3_10/data/systems" ); for i in MR_Ids( D ) do w := SplitString( i, "_" ){[ 2 .. 4 ]}; T := MR_Load( Concatenation( D, "/", i, ".g" ), "FS39_SYSTEMS" );
    if T <> [] then MR_Write( WHICH, i, Concatenation( "T(", JoinStringsWithSeparator( w, "," ), ")" ), CallFuncList( Model10, List( w, MR_el ) ), T ); fi; od;
elif WHICH = "5_8" and MR_Do( "7.1287.10020" ) then
  # the numbers are those of the table in the paper, which has the same rows as [PS21, Table 4] for the group SmallGroup(5^4,7);  the comparison of the list P5_List() with the systems on that group is
  # in ../../computations/order58/validation/psl5_1.out, and PC_Names.625_7 in construct_products.g gives their numbers in [PS21]
  ChangeDirectoryCurrent( Concatenation( C, "order58/scripts" ) ); Read( "psl5.g" ); r := P5_Setup( 2 );; L := P5_List();;
  row := [ 30, 24, 29, 27, 26, 25, 23, 28, 22, 20, 12, 15, 18, 19, 16, 11, 13, 14, 17, 21, 10, 8, 7, 5, 3, 9, 6, 4, 2, 1 ];; if SortedList( row ) <> [ 1 .. 30 ] then Error( "numbers" ); fi;
  T := [];; for i in [ 1 .. 30 ] do c := L[i];; T[ row[i] ] := MR_Of( MR_Set( Concatenation( List( Filtered( [ "A" ], x -> c.A ), x -> x ), List( c.H, i -> Concatenation( "V_", String( i ) ) ), List( c.B, i -> Concatenation( "E_", String( i ) ) ) ) ), P5_System( r, c ) );; od;
  MR_Write( WHICH, "7.1287.10020", "B(5,8;0,0,0,0), a Sylow 5-subgroup of PSL_5(q) where 25 divides q-1 exactly", r.S, T );
elif WHICH = "5_8" and MR_Do( "C5wrC5_x_C5_x_C5" ) then
  ChangeDirectoryCurrent( Concatenation( C, "order58/scripts" ) ); Read( "b4.g" ); T := [];;
  # the groups Aut_F(A) in the order of the list B4_List(), and the numbers in the table of the paper
  L := [ [ "G(4,4,7)", 1 ], [ "G(4,2,7)", 2 ], [ "G(4,1,7)^+", 4 ], [ "G(4,1,7)", 5 ], [ "G(4,1,7)", 3 ], [ "W(D_7)", 6 ], [ "W(B_7)", 7 ], [ "4 x W(D_7)", 8 ], [ "W(A_7)", 9 ], [ "2 x W(A_7)", 10 ], [ "4 x W(A_7)", 11 ],
    [ "W(E_7)", 12 ], [ "4 o W(E_7)", 13 ] ];;
  k := 0;; for r in B4_List() do for ty in r.types do k := k+1; T[ L[k][2] ] := MR_Of( Concatenation( "Aut_F(A) = ", L[k][1], ", {A,", rec( H := "V_0", B := "E_0" ).( ty ), "}" ), B4_System( r, ty ) );; od; od;
  MR_Write( WHICH, "C5wrC5_x_C5_x_C5", "(C_5 wr C_5) x C_5 x C_5, a Sylow 5-subgroup of Alt(35)", B4_S, T );
elif WHICH = "5_8" and ( MR_Do( "125_3_x_3125_30" ) or MR_Do( "625_7_x_625_7" ) ) then
  FS76_P := 5; FS76_N := 8; ChangeDirectoryCurrent( Concatenation( C, "order58/scripts" ) ); Read( "construct_products.g" );
  for x in [ [ "125_3_x_3125_30", "5:3x5", "SmallGroup(125,3) x SmallGroup(3125,30)", [ 3, 30 ] ], [ "625_7_x_625_7", "5:4x4", "SmallGroup(625,7) x SmallGroup(625,7)", [ 7, 7 ] ] ] do if MR_Do( x[1] ) then
    L := PC_Systems( x[2] );; if List( L, y -> y.ids ) <> [ x[4] ] then Error( "groups" ); fi; MR_Write( WHICH, x[1], x[3], L[1].S, L[1].systems ); fi; od;
elif WHICH = "7_7" and MR_Do( "111015" ) then
  FS76_P := 7; FS76_N := 7; ChangeDirectoryCurrent( Concatenation( C, "order58/scripts" ) ); Read( "construct_products.g" ); L := PC_Systems( "7:3x4" );; if List( L, y -> y.ids ) <> [ [ 3, 7 ] ] then Error( "groups" ); fi;
  MR_Write( WHICH, "111015", "SmallGroup(823543,111015) = SmallGroup(343,3) x SmallGroup(2401,7)", L[1].S, L[1].systems );
elif WHICH = "7_7" and MR_Do( "2393" ) then
  ChangeDirectoryCurrent( Concatenation( C, "order77/scripts" ) ); Read( "construct_2393.g" ); T := List( C7_Systems(), x -> rec( desc := x.desc, data := FS76_SystemData( x.F ) ) );;
  MR_Write( WHICH, "2393", "SmallGroup(823543,2393), a Sylow 7-subgroup of PGL_7(q) where 7 divides q-1 exactly", SmallGroup( 7^7, 2393 ), T );
elif WHICH = "5_8" then Read( Concatenation( C, "families/order5_8/lib.g" ) );
  for x in [ [ "b0", Zero( F25 ), "S_0", "S_0(25), a Sylow 5-subgroup of PSp_4(25)" ], [ "b1", One( F25 ), "S_1", "S_1(25), the centralizer of Z_2(P) in a Sylow 5-subgroup P of the Monster" ], [ "bw", w0, "S_w", "S_w(25), w a generator of GF(25)^*" ] ] do
    MR_Write( WHICH, x[3], x[4], mk( x[2] ), MR_Load( Concatenation( C, "families/order5_8/data/systems/", x[1], ".g" ), "FS76_SYSTEMS" ) ); od;
  ChangeDirectoryCurrent( Concatenation( C, "order58/scripts" ) ); Read( "stage1a58.g" );
  for i in MR_Ids( Concatenation( C, "order58/data/systems" ) ) do MR_Write( WHICH, i, Concatenation( "the group ", i, " of ../../computations/order58" ), S58_GroupOfId( i ), MR_Load( Concatenation( C, "order58/data/systems/", i, ".g" ), "FS76_SYSTEMS" ) ); od;
fi; QUIT_GAP();
