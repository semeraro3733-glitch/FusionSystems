#############################################################################
##
##  stage1a.g   Stage 1a (the cheap necessary conditions of
##              ../order38/scripts/reduce.g, FS38_Cheap) for the groups of a
##              family of groups of order 3^9.
##
##  One line per group is appended to the output file:
##      index;reject;reason;ms          or
##      index;survive;invariants;candidates;ms
##  (the format of ../order38: FS38_Line), index being the number of the
##  group in its family (data/groups/r<rank>c<pclass>.txt).
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/stage1a.g -c 'FS39_RunStage1a( 2, 7, 1, 1, 984, "data/stage1a/r2c7.txt" ); QUIT;'
##         (the indices a, a+step, ..., <= b)
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/common.g" ) );
Read( Concatenation( FS39_REPO, "/order38/scripts/reduce.g" ) );
# reduce.g reads the look-up tables (GL_n(3) tables, fingerprints) from the absolute path
# /home/user/FusionSystems/order38/data and silently goes on without them if the path is
# missing, which makes Stage 1a weaker (on a sample of r3c4, 53 instead of 3 survivors of
# 1047 groups, observed by a helper session).  So check that they were read.
if FS38_FingerprintSets = fail or ForAny( [ 2 .. 6 ], n -> not IsBound( FS38_GLTables[n] ) ) then
    Error( "Stage 1a: the look-up tables of order38/data were not read; the path /home/user/FusionSystems must exist (see scripts/restart.sh)" );
fi;

# a further radical test before Aut(E) for candidates of order > 3^6 with |N_S(E):E| = 3
# (scripts/radical_chains.g, from 23 November 2026, about 21:00 UTC): the same outcome, fewer
# automorphism groups (validation/radical_chains/)
Read( FS39_Path( "scripts/radical_chains.g" ) );

# two more shortcuts with the same outcome (scripts/stage1a_shortcuts.g, from 24 November 2026,
# about 06:20 UTC): the centralizer test only for elementary abelian candidates (implied by the
# faithful test otherwise), and the order of Aut(E) through characteristic series before the
# stability kernel and Aut(E) (validation/stage1a_shortcuts/)
Read( FS39_Path( "scripts/stage1a_shortcuts.g" ) );

# rule (R3a) with the characteristic check (scripts/r3a_rule.g, from 23 November 2026)
Read( FS39_Path( "scripts/r3a_rule.g" ) );

# the work shared by the descendants of one parent (scripts/stage1a_cache.g, from 29 November 2026,
# about 09:55 UTC): the candidates of the proper quotients S/ser[i] and their normalizers, cached by
# the presentation of the quotient, and the decisions of the order tests, the stability kernel and
# Aut(E) of a candidate, cached by the presentation of the candidate and of the action of N_S(E); the
# same lines (validation/stage1a_cache/).  Read after r3a_rule.g, which keeps autpgrp for its test.
Read( FS39_Path( "scripts/stage1a_cache.g" ) );

# item 3 of the caches (29 November 2026, 14:47 UTC): a kept candidate is not tested again
# (validation/stage1a_cache/README.md); FS39_KEEP_CACHE := false switches it off
Read( FS39_Path( "scripts/stage1a_keep.g" ) );

# Omega_1(S) in rule (R3') through the conjugacy classes of S instead of GAP's randomised method
# (scripts/stage1a_omega.g, from 7 December 2026, about 11:25 UTC): the same subgroup, so the same
# lines; 10-21% less time per group (validation/r4c3_prof/); FS39_OMEGA_BY_CLASSES := false switches it off
Read( FS39_Path( "scripts/stage1a_omega.g" ) );

FS39_RunStage1a := function( r, c, a, step, b, file )
    local fam, idx, S, res, t, line, old;
    fam := FS39_ReadFamily( r, c );
    b := Minimum( b, Length( fam ) );
    if b < a then return; fi;
    b := b - ( ( b - a ) mod step );
    old := BreakOnError; BreakOnError := false;
    for idx in [ a, a + step .. b ] do
        S := PcGroupCode( fam[ idx ].code, FS39_ORDER );
        t := Runtime();
        res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
        if res[1] then
            line := FS38_Line( idx, res[2] );
        else
            line := Concatenation( String( idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
        fi;
        FS39_AppendLine( file, Concatenation( line, ";", String( Runtime() - t ) ) );
    od;
    BreakOnError := old;
end;
