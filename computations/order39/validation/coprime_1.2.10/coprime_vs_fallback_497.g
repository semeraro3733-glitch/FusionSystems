# FusionSystems 1.2.10: the package function FS_MaxenoughCoprimeCandidates against the fallback which it
# replaces, inside a Stage 2 run of pc2fibre.497 (resumed from a copy of its checkpoint at Borel 469/1579).
# For every call of FS_MaxenoughClosureCandidates for which version 1.2.9 (FS_Options.coprimeFixedCosets
# = false) returns fail, i.e. some closure K has |W : N_W(K)| > closureCosetBound and N_K(T) has a
# W-conjugate in Aut_B(P), two candidate lists are computed:
#   coprime:  FS_MaxenoughClosureCandidates with coprimeFixedCosets = true, filtered by FS_CoreCompatible
#             (what FS_BorelCompatibleCandidates does with it from 1.2.10 on);
#   fallback: FS_BorelCompatibleCandidates( F0, P, FS_CandidatesFromClosures( F0, P, closures, true ), true )
#             (what FS_BorelCompatibleCandidates did up to 1.2.9 when the function returned fail).
# They are compared as sets of subgroups.  The coprime result is returned, so the run goes on as with 1.2.10.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
FS39V := rec( calls := 0, failed129 := 0, compared := 0, same := 0, different := 0, notappl := 0,
              nonempty := 0, ncand := 0, tcop := 0, tfb := 0 );
FS39V_Orig := FS_MaxenoughClosureCandidates;
MakeReadWriteGlobal( "FS_MaxenoughClosureCandidates" ); UnbindGlobal( "FS_MaxenoughClosureCandidates" );
BindGlobal( "FS_MaxenoughClosureCandidates", function( F0, P, closures )
    local old, a, af, b, t;
    FS39V.calls := FS39V.calls + 1;
    old := FS_Options.coprimeFixedCosets;
    FS_Options.coprimeFixedCosets := false;
    b := FS39V_Orig( F0, P, closures );
    FS_Options.coprimeFixedCosets := old;
    if b <> fail then return b; fi;
    FS39V.failed129 := FS39V.failed129 + 1;
    FS_Options.coprimeFixedCosets := true;
    t := Runtime(); a := FS39V_Orig( F0, P, closures ); FS39V.tcop := FS39V.tcop + Runtime() - t;
    FS_Options.coprimeFixedCosets := old;
    if a = fail then FS39V.notappl := FS39V.notappl + 1; Print( "#V not applicable\n" ); return fail; fi;
    t := Runtime();
    af := Filtered( a, A -> FS_CoreCompatible( F0, P, A ) );
    FS39V.tcop := FS39V.tcop + Runtime() - t;
    t := Runtime();
    b := FS_BorelCompatibleCandidates( F0, P, FS_CandidatesFromClosures( F0, P, closures, true ), true );
    FS39V.tfb := FS39V.tfb + Runtime() - t;
    FS39V.compared := FS39V.compared + 1;
    FS39V.ncand := FS39V.ncand + Length( af );
    if Length( b ) > 0 then FS39V.nonempty := FS39V.nonempty + 1; fi;
    if Length( af ) = Length( b ) and ForAll( af, X -> ForAny( b, Y -> Size( Y ) = Size( X ) and X = Y ) )
       and ForAll( b, X -> ForAny( af, Y -> Size( Y ) = Size( X ) and X = Y ) ) then
        FS39V.same := FS39V.same + 1;
    else
        FS39V.different := FS39V.different + 1;
        Print( "#D DIFFERENT: coprime ", Length( af ), " (", Length( a ), " before the core test), fallback ", Length( b ), "\n" );
    fi;
    Print( "#V ", FS39V, "\n" );
    return a;
end );
FS_Options.coprimeFixedCosets := true;
D := FS_Repo( "order39/validation/coprime_1.2.10" );
S := FS39_Group( "pc2fibre", 0, 497 );
if IsExistingFile( FS39_Path( "data/borels/", "pc2fibre.497", ".g" ) ) then
    FS_Options.borelListFile := FS39_Path( "data/borels/", "pc2fibre.497", ".g" );
fi;
SetInfoLevel( InfoFusionSystems, 1 );
res := FS39_Stage2( S, "pc2fibre.497 (1.2.10 coprime against the 1.2.9 fallback)", Concatenation( D, "/stage2_497_check.log" ), Concatenation( D, "/stage2_497_check_ckpt.txt" ) );
Print( "#V final ", FS39V, "\n" );
Print( "RESULT ", Length( res.descriptions ), " ", res.time, " ", res.incomplete, "\n" );
QUIT;
