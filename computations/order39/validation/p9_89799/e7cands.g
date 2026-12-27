# p9.89799: the automizer candidates of the elementary abelian class E1 = 3^7 by scripts/e7r4.g (the T-invariant
# hyperplanes containing [E1, T] and the GL_6(3) table), with diagnostics per hyperplane.
#   run: gap -q -b -o 4g validation/p9_89799/e7cands.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/e7r4.g" ) );
FS39_USE_E7R4 := true; FS39_E7R4_VERBOSE := true;
S := PcGroupCode( 120813034956100554855666976419731283499418368, 3^9 );
cheap := FS38_Cheap( S );
Pc := First( List( cheap.cands, c -> SubgroupNC( S, GeneratorsOfGroup( c.E ) ) ), x -> IsElementaryAbelian( x ) and Size( x ) = 3^7 );
t := Runtime();
r := FS39_E7R4Candidates( S, Pc );
Print( "#E ", Length( r ), " candidates (", Runtime() - t, " ms)\n" );
for x in FS39_E7R4Diag.hyperplanes do Print( "#H ", x, "\n" ); od;
for x in FS39_E7R4Diag.candidates do Print( "#C ", x, "\n" ); od;
Print( "#DONE\n" );
QUIT;
