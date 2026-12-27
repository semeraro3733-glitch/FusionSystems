#############################################################################
##
##  make_results.g   Writes the files results/<order>/<group>.g from the systems stored by the computations (../../computations).
##  usage (in this directory):  gap -q -b -o 4g -l ";../../gap" -c 'WHICH := "5_7";' make_results.g < /dev/null
##  WHICH:  "3_8", "3_9", "3_10", "5_7", "5_8", "7_6"  (for "5_8" with the absolute path of the directory gap after -l)
##  ONLY := [ "17595" ] (optional): only the files for these groups.
##  Every file is written from the group S used in the computation: the code of S and, for every system, the images of the generators.  For every
##  file it is checked that the group given by the code has the same relations as S with respect to the same generators.
##
LoadPackage( "FusionSystems", false );; LoadPackage( "autpgrp", false );; LoadPackage( "sglppow", false );;
C := Concatenation( DirectoriesPackageLibrary( "FusionSystems", "" )[1]![1], "../../../computations/" );; R := Concatenation( C, "../results/" );;
MR_Rel := function( S ) local pc, ex, n; pc := Pcgs( S ); n := Length( pc ); ex := x -> ExponentsOfPcElement( pc, x );
  return [ RelativeOrders( pc ), List( pc, x -> ex( x^RelativeOrderOfPcElement( pc, x ) ) ), List( [ 1 .. n ], i -> List( [ 1 .. i-1 ], j -> ex( pc[i]^pc[j] ) ) ) ]; end;;
MR_Vec := function( v ) return Filtered( String( v ), c -> c <> ' ' and c <> '\n' ); end;;
# If the paper has a table for a group, the systems get the numbers in this table.  The number of the system in the computation, for the rows 1, 2, 3, ...:
MR_Order := [ [ "3_9/17595", [ 1, 2, 6, 5, 4, 3, 7 ] ] ];;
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
if WHICH = "3_8" then D := Concatenation( C, "order38/data/systems" ); for i in MR_Ids( D ) do MR_Write( WHICH, i, Concatenation( "SmallGroup(6561,", i, ")" ), SmallGroup( 6561, Int( i ) ), MR_Load( Concatenation( D, "/", i, ".g" ), Concatenation( "FS38_SYSTEMS_", i ) ) ); od;
elif WHICH = "5_7" then D := Concatenation( C, "order57/data/systems" ); for i in MR_Ids( D ) do MR_Write( WHICH, i, Concatenation( "SmallGroup(78125,", i, ")" ), SmallGroup( 5^7, Int( i ) ), MR_Load( Concatenation( D, "/", i, ".g" ), Concatenation( "FS76_SYSTEMS_", i ) ) ); od;
elif WHICH = "7_6" then D := Concatenation( C, "order76/data/systems" ); for i in MR_Ids( D ) do MR_Write( WHICH, i, Concatenation( "SmallGroup(117649,", i, ")" ), SmallGroup( 7^6, Int( i ) ), MR_Load( Concatenation( D, "/", i, ".g" ), Concatenation( "FS76_SYSTEMS_", i ) ) ); od;
elif WHICH = "3_9" then
  for x in ReadAsFunction( Concatenation( R, "build/groups39.g" ) )() do
    MR_Write( WHICH, x[1], x[2], PcGroupCode( x[4], 3^9 ), MR_Load( Concatenation( C, "order39/data/systems/", x[3], ".g" ), "FS39_SYSTEMS" ) ); od;
elif WHICH = "3_10" then Read( Concatenation( C, "families/order3_10/model.g" ) ); MR_el := function( n ) if n = "0" then return 0*om; fi; return om^Int( n{[ 2 .. Length( n ) ]} ); end;
  D := Concatenation( C, "families/order3_10/data/systems" ); for i in MR_Ids( D ) do w := SplitString( i, "_" ){[ 2 .. 4 ]}; T := MR_Load( Concatenation( D, "/", i, ".g" ), "FS39_SYSTEMS" );
    if T <> [] then MR_Write( WHICH, i, Concatenation( "T(", JoinStringsWithSeparator( w, "," ), ")" ), CallFuncList( Model10, List( w, MR_el ) ), T ); fi; od;
elif WHICH = "5_8" then Read( Concatenation( C, "families/order5_8/lib.g" ) );
  for x in [ [ "b0", Zero( F25 ), "S_0", "S_0(25), a Sylow 5-subgroup of PSp_4(25)" ], [ "b1", One( F25 ), "S_1", "S_1(25), the centralizer of Z_2(P) in a Sylow 5-subgroup P of the Monster" ], [ "bw", w0, "S_w", "S_w(25), w a generator of GF(25)^*" ] ] do
    MR_Write( WHICH, x[3], x[4], mk( x[2] ), MR_Load( Concatenation( C, "families/order5_8/data/systems/", x[1], ".g" ), "FS76_SYSTEMS" ) ); od;
  ChangeDirectoryCurrent( Concatenation( C, "order58/scripts" ) ); Read( "stage1a58.g" );
  for i in MR_Ids( Concatenation( C, "order58/data/systems" ) ) do MR_Write( WHICH, i, Concatenation( "the group ", i, " of ../../computations/order58" ), S58_GroupOfId( i ), MR_Load( Concatenation( C, "order58/data/systems/", i, ".g" ), "FS76_SYSTEMS" ) ); od;
fi; QUIT_GAP();
