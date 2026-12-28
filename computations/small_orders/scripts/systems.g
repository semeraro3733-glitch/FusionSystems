#############################################################################
##
##  systems.g   All saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on given groups of order 3^n, n <= 7, stored with generators.
##
##  usage (in this directory):  gap -q -b -o 4g -l ";../../../gap" -c 'N := 6; IDS := [ 95, 97 ];' systems.g < /dev/null
##
##  This is Stage 2 of the computation for the order 3^9 (../../order39/scripts/stage2.g), with the complete tables of subgroups of GL_n(3) for the elementary abelian essential subgroups.  The function
##  AllFusionSystems of the package alone is not enough for the groups 8713 and 9035 of order 3^7.  For the group of order 27 there is nothing to prepare, and AllFusionSystems is used.
##  output: DIR/3_<n>/<id>.g (optional: DIR := "..."; the default is ../data) and one line for each group.
##
LoadPackage( "FusionSystems", false ); LoadPackage( "sglppow", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( DIR ) then DIR := "../data"; fi;
SO_Vec := v -> Filtered( String( v ), c -> c <> ' ' and c <> '\n' );
SO_Write := function( n, id, T )                   # T: list of records with the components desc and data
  local out, k;
  out := OutputTextFile( Concatenation( DIR, "/3_", String( n ), "/", String( id ), ".g" ), false ); SetPrintFormattingStatus( out, false );
  AppendTo( out, "# the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on SmallGroup(", 3^n, ",", id, "): for each the description and the data of FS39_SystemData (../../../order39/scripts/stage2.g)\nFS39_SYSTEMS := [\n" );
  for k in [ 1 .. Length( T ) ] do
    AppendTo( out, "rec( desc := \"", T[k].desc, "\",\n     data := rec( autS := ", SO_Vec( T[k].data.autS ), ", ess := [ ",
      JoinStringsWithSeparator( List( T[k].data.ess, e -> Concatenation( "rec( auts := ", SO_Vec( e.auts ), ", gens := ", SO_Vec( e.gens ), " )" ) ), ", " ), " ] ) )", First( [ ",", "" ], x -> ( x = "" ) = ( k = Length( T ) ) ), "\n" );
  od;
  AppendTo( out, "];\n" ); CloseStream( out ); end;;

for id in IDS do
  S := SmallGroup( 3^N, id );; name := Concatenation( "SmallGroup(", String( 3^N ), ",", String( id ), ")" );; t := Runtime();;
  if N = 3 then
    T := List( AllFusionSystems( S ), F -> rec( desc := FS38_DescLine( FS38_Describe( F ) ), data := FS39_SystemData( F ) ) );;
  else
    log := Filename( DirectoryTemporary(), "stage2.log" );;
    res := FS39_Stage2( S, name, log, Concatenation( log, ".ckpt" ) );;
    if res.incomplete then Error( "incomplete: ", name ); fi;
    T := List( [ 1 .. Length( res.data ) ], k -> rec( desc := res.descriptions[k], data := EvalString( res.data[k] ) ) );;
  fi;
  if T <> [] then SO_Write( N, id, T ); fi;
  Print( "RESULT ", name, ": ", Length( T ), " fusion systems, ", Runtime()-t, " ms\n" );
od;
QUIT_GAP();
