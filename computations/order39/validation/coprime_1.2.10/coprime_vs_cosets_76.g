# FusionSystems 1.2.10: the package function FS_MaxenoughCoprimeCandidates against the coset action, on
# groups of order 7^6 with systems (Stage 2 of ../order76).  Every call of FS_MaxenoughClosureCandidates
# is made twice:
#   reference: closureCosetBound = 200000 (default), coprimeFixedCosets = false (version 1.2.9: the
#              fixed cosets from the action of W on the cosets of N_W(K));
#   test:      closureCosetBound = 100, coprimeFixedCosets = true (every closure with more than 100
#              cosets which meets Aut_B(P) goes through FS_MaxenoughCoprimeCandidates).
# The candidate lists are compared as sets of subgroups.  The test list is returned (the reference one
# if the test gives fail), so the systems found come from the coprime method; they must be those of
# order76/logs/stage2_<id>.log.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
FS39C := rec( calls := 0, compared := 0, same := 0, different := 0, reffail := 0, testfail := 0,
              coprimeCalls := 0, coprimeFail := 0, coprimeCands := 0, cands := 0 );
FS39C_OrigMCC := FS_MaxenoughClosureCandidates;
FS39C_OrigCop := FS_MaxenoughCoprimeCandidates;
MakeReadWriteGlobal( "FS_MaxenoughCoprimeCandidates" ); UnbindGlobal( "FS_MaxenoughCoprimeCandidates" );
BindGlobal( "FS_MaxenoughCoprimeCandidates", function( K, d, T, AutB, W, p )
    local r;
    FS39C.coprimeCalls := FS39C.coprimeCalls + 1;
    r := FS39C_OrigCop( K, d, T, AutB, W, p );
    if r = fail then FS39C.coprimeFail := FS39C.coprimeFail + 1; else FS39C.coprimeCands := FS39C.coprimeCands + Length( r ); fi;
    return r;
end );
MakeReadWriteGlobal( "FS_MaxenoughClosureCandidates" ); UnbindGlobal( "FS_MaxenoughClosureCandidates" );
BindGlobal( "FS_MaxenoughClosureCandidates", function( F0, P, closures )
    local a, b;
    FS39C.calls := FS39C.calls + 1;
    FS_Options.closureCosetBound := 200000; FS_Options.coprimeFixedCosets := false;
    b := FS39C_OrigMCC( F0, P, closures );
    FS_Options.closureCosetBound := 100; FS_Options.coprimeFixedCosets := true;
    a := FS39C_OrigMCC( F0, P, closures );
    FS_Options.closureCosetBound := 200000; FS_Options.coprimeFixedCosets := false;
    if b = fail then FS39C.reffail := FS39C.reffail + 1; fi;
    if a = fail then FS39C.testfail := FS39C.testfail + 1; fi;
    if a <> fail and b <> fail then
        FS39C.compared := FS39C.compared + 1;
        FS39C.cands := FS39C.cands + Length( a );
        if Length( a ) = Length( b ) and ForAll( a, X -> ForAny( b, Y -> Size( Y ) = Size( X ) and X = Y ) )
           and ForAll( b, X -> ForAny( a, Y -> Size( Y ) = Size( X ) and X = Y ) ) then
            FS39C.same := FS39C.same + 1;
        else
            FS39C.different := FS39C.different + 1;
            Print( "#D DIFFERENT: coprime/bound 100 ", Length( a ), ", coset action ", Length( b ), "\n" );
        fi;
    fi;
    if a <> fail then return a; fi;
    return b;
end );
D := FS_Repo( "order39/validation/coprime_1.2.10" );
FS39C_Run76 := function( id )
    local S, r;
    S := SmallGroup( 7^6, id );
    r := FS76_Stage2( S, Concatenation( "7^6 #", String( id ), " (1.2.10 coprime check, coset bound 100)" ),
                      Concatenation( D, "/76_", String( id ), "_check.log" ), Concatenation( D, "/76_", String( id ), "_check_ckpt.txt" ) );
    Print( "#C 7^6 #", id, ": ", Length( r.descriptions ), " systems, incomplete ", r.incomplete, "; ", FS39C, "\n" );
end;
SetInfoLevel( InfoFusionSystems, 1 );
FS39C_Run76( 794 );
FS39C_Run76( 780 );
QUIT;
