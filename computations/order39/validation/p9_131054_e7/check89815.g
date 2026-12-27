# Validation of the label lift of scripts/e7gen.g (FS39_E7GEN_LABELS = "check": for every complement class the label
# lookup and the RepresentativeAction loop of scripts/e7r4.g must give the same transversal element) on p9.89815, whose
# class E1 = 3^7 has a hyperplane orbit with 32 lifts (validation/p9_89815/notes.md).  Then the candidates of
# FS39_E7GenHypMatrices are compared with those of FS39_E7R4CandidateMatrices: the number of lifts per hyperplane and
# the multiset of [ order, StructureDescription ] (the groups can differ by conjugation under C(T), from the choice of
# the conjugating element in U).
#   run from order39: gap -q -b -o 4g -l ";$PWD/../../gap" validation/p9_131054_e7/check89815.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/e7gen.g" ) );
if not IsBound( FS38_A6ExtraRows ) or not IsBound( FS38_A6ExtraRows[6] ) then Error( "the GL_6(3) table without the A6 correction" ); fi;
FS39_E7GEN_VERBOSE := true;
S := PcGroupCode( 161085750692920207159391182270607384053940992, 3^9 );
cheap := FS38_Cheap( S );
Pc := First( List( cheap.cands, c -> SubgroupNC( S, GeneratorsOfGroup( c.E ) ) ), x -> IsElementaryAbelian( x ) and Size( x ) = 3^7 );
tg := GeneratorsOfGroup( FS38_AutSMatrices( S, Pc, Normalizer( S, Pc ) ) );
dedup := function( L )
    local A, K, gens;
    A := [];
    for gens in L do
        K := Group( gens );
        if not ForAny( A, X -> Size( X ) = Size( K ) and X = K ) then Add( A, K ); fi;
    od;
    return A;
end;
FS39_E7GEN_LABELS := "check";
d1 := rec(); t := Runtime();
new := dedup( FS39_E7GenHypMatrices( tg, d1 ) );
Print( "#N labels (check mode): ", Length( new ), " candidates, hyperplanes ", d1.hyperplanes, ", label checks ", d1.labelchecks, ", ", Runtime() - t, " ms\n" );
FS39_E7GEN_LABELS := true;
d2 := rec(); t := Runtime();
new2 := dedup( FS39_E7GenHypMatrices( tg, d2 ) );
Print( "#N labels: ", Length( new2 ), " candidates, hyperplanes ", d2.hyperplanes, ", ", Runtime() - t, " ms\n" );
t := Runtime();
old := List( FS39_E7R4CandidateMatrices( tg ), Group );
Print( "#O e7r4.g: ", Length( old ), " candidates, hyperplanes ", FS39_E7R4Diag.hyperplanes, ", ", Runtime() - t, " ms\n" );
inv := L -> SortedList( List( L, K -> [ Size( K ), StructureDescription( K ) ] ) );
Print( "#R multisets equal (check mode / e7r4.g): ", inv( new ) = inv( old ), ", (labels / e7r4.g): ", inv( new2 ) = inv( old ), "\n" );
Print( "#R equal groups: ", Number( new, K -> ForAny( old, X -> X = K ) ), " of ", Length( new ), "\n" );
Print( "#DONE\n" );
QUIT;
