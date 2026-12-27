# p9.131054: data of the elementary abelian class E of order 3^7 (T = Aut_S(E) = 3^2, all of T# of Jordan type
# J3 + J2 + 2 J1) for a complete list of its automizer candidates: dimensions, the M11 rows of the GL_5(3) table whose
# T matches a T-invariant decomposition E = V0 + M' with T trivial on V0 (dim 2), and the candidates with an invariant
# hyperplane (scripts/e7r4.g applied to T) or an invariant line (the same applied to the contragredient T*).
#   run from order39: gap -q -b -o 4g -l ";$PWD/../../gap" validation/borel_split/p9_131054/e7probe.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/e7r4.g" ) );
FS39_USE_E7R4 := true; FS39_E7R4_VERBOSE := true;
F3 := GF( 3 );
S := PcGroupCode( 51980740647770179884340358332023552, 3^9 );
cheap := FS38_Cheap( S );
Ec := First( List( cheap.cands, c -> SubgroupNC( S, GeneratorsOfGroup( c.E ) ) ), x -> IsElementaryAbelian( x ) and Size( x ) = 3^7 );
N := Normalizer( S, Ec );
T := FS38_AutSMatrices( S, Ec, N );
tg := GeneratorsOfGroup( T );
Print( "#D |Z(S)| = 3^", LogInt( Size( Centre( S ) ), 3 ), ", |Aut(S)|_{3'} from Stage 1b: see notes; |T| = ", Size( T ), "\n" );
Bm := BaseMat( Concatenation( List( tg, t -> t - t^0 ) ) );
Zm := NullspaceMat( TransposedMat( Concatenation( List( tg, t -> TransposedMat( t - t^0 ) ) ) ) );
Print( "#D dim [V,T] = ", Length( Bm ), ", dim C_V(T) = ", Length( Zm ), ", dim [V,T] cap C_V(T) = ",
       Length( SumIntersectionMat( Bm, Zm )[2] ), ", dim C_E(S) as in utest = ", LogInt( Size( Intersection( Ec, Centralizer( S, N ) ) ), 3 ), "\n" );
Print( "#D FS39_UBoundIncomplete = ", FS39_UBoundIncomplete( S, Ec ), "\n" );
# M11 rows of the GL_5(3) table and the decomposition E = V0 + M'
blk := function( m ) local x, i; x := List( [ 1 .. 7 ], i -> ListWithIdenticalEntries( 7, Zero( F3 ) ) );
    x[1][1] := One( F3 ); x[2][2] := One( F3 ); for i in [ 1 .. 5 ] do x[i+2]{[ 3 .. 7 ]} := m[i]; od; return ImmutableMatrix( F3, x ); end;
nrow := 0;
for r in FS38_GLTables[5] do
    nrow := nrow + 1;
    if not IsList( r.cands ) or Size( Group( r.Tmats ) ) <> 9 then continue; fi;
    sizes := List( r.cands, H -> Size( Group( H ) ) );
    if not ForAny( sizes, s -> s mod 7920 = 0 ) then continue; fi;
    g := FS38_ModuleConjugator( List( r.Tmats, blk ), tg );
    Print( "#M GL_5 row ", nrow, ": candidate orders ", sizes, ", Jordan signatures ", FS38_SigMultiset( Group( r.Tmats ) ),
           ", E = V0 + M' with T|M' this row: ", g <> fail, "\n" );
od;
t := Runtime();
hyp := FS39_E7R4CandidateMatrices( tg );
Print( "#H ", Length( hyp ), " candidates with an invariant hyperplane (", Runtime() - t, " ms)\n" );
for x in FS39_E7R4Diag.hyperplanes do Print( "#H   ", x, "\n" ); od;
for x in FS39_E7R4Diag.candidates do Print( "#H   ", x, "\n" ); od;
t := Runtime();
tstar := List( tg, x -> ImmutableMatrix( F3, TransposedMat( x^-1 ) ) );
lin := FS39_E7R4CandidateMatrices( tstar );
Print( "#L ", Length( lin ), " candidates with an invariant line (dual, ", Runtime() - t, " ms)\n" );
for x in FS39_E7R4Diag.hyperplanes do Print( "#L   ", x, "\n" ); od;
for x in FS39_E7R4Diag.candidates do Print( "#L   ", x, "\n" ); od;
Print( "#DONE\n" );
QUIT;
