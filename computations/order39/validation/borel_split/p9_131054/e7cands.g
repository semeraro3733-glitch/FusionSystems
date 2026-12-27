# p9.131054: the automizer candidates of the elementary abelian class of order 3^7 (|Out(P)| = |GL_7(3)|, too large
# for the package's enumeration, so the setup drops the class and the result would be INCOMPLETE) by scripts/e7r4.g,
# if the class is of the e7r4 kind (T = Aut_S(P) = 3^2, every element of T# of Jordan type J3 + J3 + J1,
# dim C_P(T) = 3); as validation/p9_89815/e7cands.g.
#   run from order39: gap -q -b -o 4g -l ";$PWD/../../gap" validation/borel_split/p9_131054/e7cands.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/e7r4.g" ) );
FS39_USE_E7R4 := true; FS39_E7R4_VERBOSE := true;
S := PcGroupCode( 51980740647770179884340358332023552, 3^9 );
cheap := FS38_Cheap( S );
Print( "#S ", Length( cheap.cands ), " Stage 1a candidates, orders ", List( cheap.cands, c -> Size( c.E ) ), "\n" );
Ps := Filtered( List( cheap.cands, c -> SubgroupNC( S, GeneratorsOfGroup( c.E ) ) ), x -> IsElementaryAbelian( x ) and Size( x ) = 3^7 );
Print( "#S ", Length( Ps ), " elementary abelian candidates of order 3^7\n" );
for Pc in Ps do
    N := Normalizer( S, Pc );
    Tmat := FS38_AutSMatrices( S, Pc, N );
    Print( "#T |N_S(P):P| = ", Index( N, Pc ), ", |T| = ", Size( Tmat ), ", T elementary abelian ", IsElementaryAbelian( Tmat ),
           ", Jordan signatures ", Collected( List( Filtered( AsList( Tmat ), g -> not IsOne( g ) ), FS38_JordanSig ) ), "\n" );
    t := Runtime();
    r := FS39_E7R4Candidates( S, Pc );
    if r = fail then
        Print( "#E fail: the class is not of the e7r4 kind (", Runtime() - t, " ms)\n" );
    else
        Print( "#E ", Length( r ), " candidates (", Runtime() - t, " ms)\n" );
        for x in FS39_E7R4Diag.hyperplanes do Print( "#H ", x, "\n" ); od;
        for x in FS39_E7R4Diag.candidates do Print( "#C ", x, "\n" ); od;
    fi;
od;
Print( "#DONE\n" );
QUIT;
