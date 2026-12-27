# Test of scripts/e3std7.g on known.4 = Syl_3(Alt(21)): the class of E = 3^7 gets the 32 candidates through
# FS39_Stage2Candidates, and ProtoEssentialAutomizerCandidates keeps all of them (9 December 2026).
#   gap -q -b -o 3g scripts/stage1b2_batch.g validation/known4_a6/test_hook.g   (output: test_hook.run)
SetPrintFormattingStatus( "*stdout*", false );
S := FS39_Group( "known", 0, 4 );
Print( "# known.4: |S| = ", Size( S ), "\n" );
# the candidates of Stage 1a (FS38_Cheap) contain the proto-essential subgroups
cheap := FS38_Cheap( S );
cls := Filtered( List( cheap.cands, c -> c.E ), Q -> Size( Q ) = 3^7 and IsElementaryAbelian( Q ) );
Print( "# ", Length( cls ), " elementary abelian candidates of order 3^7 among the ", Length( cheap.cands ), " candidates of Stage 1a\n" );
for P7 in cls do
    N := Normalizer( S, P7 );
    Print( "# E: |N_S(E) : E| = ", Index( N, P7 ), ", normal: ", IsNormal( S, P7 ), ", centric: ", Centralizer( S, P7 ) = P7, "\n" );
    t := Runtime();
    r := FS39_E3Std7Candidates( S, P7 );
    if r = fail then Print( "#   e3std7: fail\n" ); continue; fi;
    Print( "#   e3std7: ", Length( r ), " candidates (", Runtime() - t, " ms)\n" );
    t := Runtime();
    c := ProtoEssentialAutomizerCandidates( S, P7, rec( candidates := FS39_Stage2Candidates ) );
    Print( "#   ProtoEssentialAutomizerCandidates with FS39_Stage2Candidates: ", Length( c ), " candidates of orders ",
           SortedList( List( c, Size ) ), " (", Runtime() - t, " ms)\n" );
    # the Sylow 3-subgroup of each candidate is Aut_S(E)
    h := FS_AutHandle( P7 );
    T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P7 ) );
    Print( "#   all contain Aut_S(E) as a Sylow 3-subgroup: ", ForAll( c, A -> IsSubset( A, T ) and Size( A ) mod 27 <> 0 ), "\n" );
od;
QUIT;
