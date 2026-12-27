# p9.89815: the bounds c of the U-test (scripts/utest.g) for the classes with a complete enumeration of automizer
# candidates (the classes of order 3^7 non-abelian and 3^5), from the setup of Stage 2.  For the elementary abelian
# class 3^7 (incomplete enumeration; FS39_UBoundIncomplete returns fail since all elements of T# have rank 4) this
# DIAGNOSTIC run uses the value 2 (the bound of validation/p9_89815/notes.md, to be checked); the printed records
# show the c of the other classes.  The result of this run is not used as a Stage 2 result.
#   run: gap -q -b -o 6g validation/p9_89815/udiag.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
FS39_UBoundIncompleteSaved := FS39_UBoundIncomplete;
FS39_UBoundIncomplete := function( S, P )
    local r;
    r := FS39_UBoundIncompleteSaved( S, P );
    Print( "#U FS39_UBoundIncomplete for |P| = ", Size( P ), ": ", r, "\n" );
    if r = fail and Size( P ) = 3^7 and IsElementaryAbelian( P ) then return 2; fi;
    return r;
end;
FS39_UTestSaved := FS39_UTest;
FS39_UTest := function( S, d, pec )
    local r;
    r := FS39_UTestSaved( S, d, pec );
    Print( "#U FS39_UTest: ", r, "\n" );
    Print( "#U   pec: ", List( pec, x -> [ Size( x.P ), x.incomplete ] ), "\n" );
    return r;
end;
S := PcGroupCode( 161085750692920207159391182270607384053940992, 3^9 );
t := Runtime();
res := FS39_Stage2( S, "p9.89815 (U diagnostic)", FS39_Path( "validation/p9_89815/udiag.log" ), FS39_Path( "validation/p9_89815/udiag_ckpt.txt" ) );
Print( "#P diagnostic: ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
Print( "#P DONE\n" );
QUIT;
