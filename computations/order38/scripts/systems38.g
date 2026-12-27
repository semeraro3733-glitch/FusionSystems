#############################################################################
##
##  systems38.g   The saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on one group of order 3^8, computed again with Stage 2 of the order 3^9
##                (../../order39/scripts/stage2.g) and stored with generators.
##  usage (in this directory):
##    gap -q -b -o 6g -l ";../../../gap" -c 'ID := 704128;' systems38.g < /dev/null
##  Output:  ../data/systems/<ID>.g               for each system the description and the generators of the automizers, in the format of FS39_SystemData
##           ../logs/systems/stage2_<ID>_result.log   the line  ID;number of systems;ms;descriptions;0   for the comparison with ../data/stage2.txt
##                                                (OUT38=../logs/systems python3 -I ../../order76/scripts/recheck_38_compare.py)
##
LoadPackage( "FusionSystems", false ); LoadPackage( "sglppow", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
S := SmallGroup( 6561, ID );; name := Concatenation( "SmallGroup(6561,", String( ID ), ")" );;
log := Concatenation( "../logs/systems/stage2_", String( ID ) );;
res := FS39_Stage2( S, name, Concatenation( log, ".log" ), Concatenation( log, "_ckpt.txt" ) );;
out := OutputTextFile( Concatenation( log, "_result.log" ), false );; SetPrintFormattingStatus( out, false );
AppendTo( out, ID, ";", Length( res.descriptions ), ";", res.time, ";", JoinStringsWithSeparator( res.descriptions, " | " ), ";0", "\n" ); CloseStream( out );
if res.incomplete then Print( "INCOMPLETE\n" ); else
  out := OutputTextFile( Concatenation( "../data/systems/", String( ID ), ".g" ), false );; SetPrintFormattingStatus( out, false );
  AppendTo( out, "# the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on ", name, ": for each the description and the data of FS39_SystemData (../../order39/scripts/stage2.g)\nFS38_SYSTEMS_", ID, " := [\n" );
  for k in [ 1 .. Length( res.data ) ] do AppendTo( out, "rec( desc := \"", res.descriptions[k], "\",\n     data := ", res.data[k], " ),\n" ); od;
  AppendTo( out, "];\n" ); CloseStream( out ); fi;
Print( "RESULT ", ID, ": ", Length( res.data ), " systems, ", res.time, " ms\n" );
QUIT;
