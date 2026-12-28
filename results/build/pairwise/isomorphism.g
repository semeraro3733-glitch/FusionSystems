#############################################################################
##
##  isomorphism.g   IsomorphismFusionSystems for pairs of fusion systems in one file results/<DIR>/<NAME>.g; see pairwise.py.
##  usage (in this directory):  gap -q -b -o 3g -l ";../../../gap" -c 'DIR := "5_8"; NAME := "7.1287.10120"; PAIRS := [ [ 3, 4 ], [ 5, 6 ] ];' isomorphism.g < /dev/null
##
##  output:  I;DIR;NAME;i;j;is there an isomorphism between the systems i and j?;ms
##           J;DIR;NAME;i;is there an isomorphism between the system i and its image under a random automorphism of S?;ms         (a control for the first system of each pair: the answer must be true)
##
Read( "../../load.g" ); SetPrintFormattingStatus( "*stdout*", false );
S := FusionResults( DIR, NAME ).group;; gensA := GeneratorsOfGroup( AutomorphismGroup( S ) );;
for x in PAIRS do
  t := Runtime(); F := FusionResult( DIR, NAME, x[1] ); f := IsomorphismFusionSystems( F, FusionResult( DIR, NAME, x[2] ) ); Print( "I;", DIR, ";", NAME, ";", x[1], ";", x[2], ";", f <> fail, ";", Runtime()-t, "\n" );
  t := Runtime(); a := Product( List( [ 1 .. 12 ], i -> Random( gensA )^Random( [ -1, 1 ] ) ) ); f := IsomorphismFusionSystems( F, FS_TransportFusionSystem( F, a ) ); Print( "J;", DIR, ";", NAME, ";", x[1], ";", f <> fail, ";", Runtime()-t, "\n" );
od;
Print( "END;", DIR, ";", NAME, ";", Runtime(), "\n" ); QUIT_GAP();
