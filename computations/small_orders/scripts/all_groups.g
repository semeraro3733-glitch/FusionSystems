#############################################################################
##
##  all_groups.g   All groups of order 3^n, n = 4, ..., 7: Stage 1a (../../order38/scripts/reduce.g) and, for the survivors, Stage 2 (as in systems.g).  A check of Theorems 5.1-5.7 of [PS21] for p = 3.
##
##  usage (in this directory):  gap -q -b -o 4g -l ";../../../gap" -c 'N := 7; PART := [ 0, 2 ];' all_groups.g < /dev/null > ../logs/all_3_7.0.txt
##  PART := [ i, m ]: only the groups with id mod m = i.  output: one line for each group:  id  a (abelian) | r <reason> (rejected) | s <number of candidates> <number of fusion systems>
##
LoadPackage( "FusionSystems", false ); LoadPackage( "sglppow", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( PART ) then PART := [ 0, 1 ]; fi;
SO_One := function( id )
  local S, c, res, log;
  S := SmallGroup( 3^N, id );
  if IsAbelian( S ) then return "a"; fi;
  c := CALL_WITH_CATCH( FS38_Cheap, [ S ] ); if not c[1] then return Concatenation( "ERROR in Stage 1a: ", String( c[2] ) ); fi;
  c := c[2]; if c.status <> "survive" then return Concatenation( "r ", c.reason ); fi;
  log := Filename( DirectoryTemporary(), "stage2.log" );
  res := CALL_WITH_CATCH( FS39_Stage2, [ S, Concatenation( "SmallGroup(", String( 3^N ), ",", String( id ), ")" ), log, Concatenation( log, ".ckpt" ) ] ); if not res[1] then return Concatenation( "ERROR in Stage 2: ", String( res[2] ) ); fi;
  if res[2].incomplete then return "ERROR incomplete"; fi;
  return Concatenation( "s ", String( Length( c.cands ) ), " ", String( Length( res[2].data ) ) ); end;;
t := Runtime();
for id in [ 1 .. NumberSmallGroups( 3^N ) ] do if id mod PART[2] = PART[1] then Print( id, " ", SO_One( id ), "\n" ); fi; od;
Print( "# END ", N, " ", PART, " ", Runtime()-t, " ms\n" );
QUIT_GAP();
