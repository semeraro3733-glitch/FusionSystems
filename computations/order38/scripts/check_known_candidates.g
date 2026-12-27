#############################################################################
##
##  check_known_candidates.g
##
##  Regression check for the Stage 1a candidate tests (reduce.g): the
##  candidate lists of the known Sylow 3-subgroups (known_groups.g) must be
##  the ones recorded here (sorted tuples [ |E|, |N_S(E):E|, type, elementary
##  abelian, rank ]).  Run after every change of reduce.g, before restarting
##  the sweep:  gap -q -b -l ";<repo>/gap" scripts/check_known_candidates.g < /dev/null
##  The lists were recorded on 19 October after the table-test fault (rows
##  with three generators) had been corrected; Syl_3(PSp4(9)) is the case
##  that fault missed (its elementary abelian 3^6).
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reduce.g" ) );
Read( FS_Repo( "order38/scripts/known_groups.g" ) );

FS38_KnownCandidatesExpected := rec(
    ( "Syl_3(A18)" ) := [ [ 729, 3, "C3", false, 4 ], [ 729, 3, "C3", false, 4 ], [ 729, 9, "3^2", true, 6 ], [ 2187, 3, "C3", false, 4 ], [ 2187, 3, "C3", false, 4 ], [ 2187, 3, "C3", false, 5 ], [ 2187, 3, "C3", false, 5 ] ],
    ( "Syl_3(PSp4(9))" ) := [ [ 81, 9, "3^2", true, 4 ], [ 729, 9, "3^2", true, 6 ], [ 729, 9, "3^2", false, 4 ] ],
    ( "Syl_3(PSL3(q)), q = 1 mod 81" ) := [ [ 9, 3, "C3", true, 2 ], [ 9, 3, "C3", true, 2 ], [ 9, 3, "C3", true, 2 ], [ 27, 3, "C3", false, 2 ], [ 27, 3, "C3", false, 2 ], [ 27, 3, "C3", false, 2 ] ],
    ( "Syl_3(3D4(q)), 27 || q^2-1" ) := [ [ 9, 3, "C3", true, 2 ], [ 9, 3, "C3", true, 2 ], [ 9, 3, "C3", true, 2 ], [ 27, 3, "C3", false, 2 ], [ 27, 3, "C3", false, 2 ], [ 27, 3, "C3", false, 2 ] ] );

FS38_CheckKnownCandidates := function()
    local k, r, c, ok, all;
    all := true;
    for k in FS_KnownGroups38() do
        r := FS38_Cheap( k.group );
        if IsBound( r.cands ) then c := List( r.cands, x -> [ x.order, x.index, x.type, x.elab, x.rank ] ); Sort( c ); else c := []; fi;
        ok := r.status = "survive" and IsBound( FS38_KnownCandidatesExpected.( k.name ) ) and c = FS38_KnownCandidatesExpected.( k.name );
        Print( k.name, ": ", r.status, ", ", Length( c ), " candidates: " );
        if ok then Print( "PASS\n" ); else all := false; Print( "FAIL, found ", c, "\n" ); fi;
    od;
    if all then Print( "check_known_candidates: all PASS\n" ); else Print( "check_known_candidates: FAILURES\n" ); fi;
    return all;
end;

if not IsBound( FS38_NoAutoRun ) then
    FS38_CheckKnownCandidates();
fi;
