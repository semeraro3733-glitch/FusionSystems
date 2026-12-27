# p9.131054: the automizer candidates of the elementary abelian class E = 3^7 (normal, T = 3^2, every element of T# of
# type J3 + J2 + 2 J1, dim C_E(T) = 4, |Aut(S)|_3' = 2^9) by scripts/e7gen.g (notes.md), with diagnostics.  The
# candidates are written to the cache cands_cache.g (FS39_E7GEN_CACHE), which the Stage 2 parts read.  E is the
# subgroup of the Stage 1a candidates (FS38_Cheap) that the setup of Stage 2 receives; Aut(S) from data/aut/p9.txt.
#   run from order39: gap -q -b -o 6g -l ";$PWD/../../gap" validation/p9_131054_e7/cands.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/e7gen.g" ) );
if not IsBound( FS38_A6ExtraRows ) or not IsBound( FS38_A6ExtraRows[6] ) then Error( "the GL_6(3) table without the A6 correction" ); fi;
FS39_E7GEN_VERBOSE := true;
S := PcGroupCode( 51980740647770179884340358332023552, 3^9 );
cheap := FS38_Cheap( S );
FS39_PresetAut( "p9", 131054, S );
Pc := First( List( cheap.cands, c -> c.E ), x -> IsElementaryAbelian( x ) and Size( x ) = 3^7 );
Tm := FS38_AutSMatrices( S, Pc, Normalizer( S, Pc ) );
tg := GeneratorsOfGroup( Tm );
FS39_USE_E7GEN := true;
FS39_E7GEN_CACHE := FS39_Path( "validation/p9_131054_e7/cands_cache.g" );
if IsExistingFile( FS39_E7GEN_CACHE ) then Error( "the cache exists already" ); fi;
t := Runtime();
auts := FS39_E7GenCandidates( S, Pc );
Print( "#E ", Length( auts ), " candidates (", Runtime() - t, " ms), raw ", FS39_E7GenDiag.raw, ", orders ", FS39_E7GenDiag.candidates, "\n" );
Print( "#E line: orbits ", FS39_E7GenDiag.line.orbits, ", hyperplanes of V* [coeffs, c in C, table, classes, lifts] ", FS39_E7GenDiag.line.hyperplanes, "\n" );
Print( "#E M11: rows ", FS39_E7GenDiag.m11.m11rows, ", Q ", FS39_E7GenDiag.m11.m11Q, "\n" );
# the matrices of the candidates (in the basis Pcgs( Pc )), and a reread of the cache
pcgs := Pcgs( Pc );
r := List( auts, gens -> List( gens, a -> List( pcgs, x -> ExponentsOfPcElement( pcgs, Image( a, x ) ) * One( GF( 3 ) ) ) ) );
t := Runtime();
auts2 := FS39_E7GenCandidates( S, Pc );
Print( "#E reread of the cache: ", Length( auts2 ), " candidates, the same generators: ", List( auts2, gens -> List( gens, a -> List( pcgs, x -> Image( a, x ) ) ) ) = List( auts, gens -> List( gens, a -> List( pcgs, x -> Image( a, x ) ) ) ),
       ", diag ", FS39_E7GenDiag.basischange, " (", Runtime() - t, " ms)\n" );
# checks: each candidate leaves a line in C_E(T) invariant, or is M11 x Q with V = V0 + M'
CT := NullspaceMat( TransposedMat( Concatenation( List( tg, t -> TransposedMat( t - t^0 ) ) ) ) );
nline := 0; nm11 := 0;
for gens in r do
    M := GModuleByMats( gens, GF( 3 ) );
    lines := Filtered( MTX.BasesMinimalSubmodules( M ), b -> Length( b ) = 1 );
    if ForAny( lines, b -> RankMat( Concatenation( CT, b ) ) = Length( CT ) ) then nline := nline + 1;
    elif Size( PerfectResiduum( Group( gens ) ) ) = 7920 then nm11 := nm11 + 1;
    else Error( "a candidate of neither kind" ); fi;
od;
Print( "#E with an invariant line in C_E(T): ", nline, ", M11 x Q without one: ", nm11, "\n" );
Print( "#DONE\n" );
QUIT;
