# Stage 1a for the descendants S of 3^6#122 from the subgroups between Phi(S) and S (1 December 2026).
# By r3c3_122/notes.md (Lemmas 4, 4', 9 and Lemma 8; writeup/r3c3_draft.tex, Lemma l:122more), if S has a good element
# (x^3 = 1, |[Phi, x]| <= 3), every essential subgroup E of every saturated fusion system on S satisfies Phi < E < S, and
# E is not <x> Phi with x good and |[Phi, x]| = 3.  So the 26 subgroups between Phi and S, without those of Lemma 8, are
# a complete list of candidates, up to equality (not only up to F-conjugacy as the list of [Gautam, Thm 3.6]): it is
# Aut(S)-invariant, and the rules (R3), (R3'), (R3a) of FS38_Cheap apply to it as they stand.  FS39_Cheap122 runs
# FS38_Cheap (with all its tests of a single candidate) on this list instead of the list of FS38_Candidates, and then
# rule T122: some remaining candidate must be able to move Phi (a maximal subgroup containing a good element, or an
# elementary abelian <x> Phi; r3c3_122/t122.g).  Without a good element, S is rejected (Theorem t:122).
FS39_122Cands := function( S, d )
    local L, v, n, basis, x;
    L := [];
    for v in FS39_T122Lines do
        x := Product( [ 1 .. 3 ], i -> d.gens[i]^v[i] );
        # Lemma 8: <x> Phi = 3^{1+2}_+ x 3^4 (x^3 = 1, |[Phi, x]| = 3) is never essential
        if IsOne( x^3 ) and Index( d.FrS, Centralizer( d.FrS, x ) ) = 3 then continue; fi;
        Add( L, Subgroup( S, Concatenation( GeneratorsOfGroup( d.FrS ), [ x ] ) ) );
    od;
    for n in FS39_T122Lines do
        basis := Filtered( FS39_T122Lines, u -> ( u * n ) mod 3 = 0 );
        Add( L, Subgroup( S, Concatenation( GeneratorsOfGroup( d.FrS ),
                                            List( basis{[ 1, 2 ]}, u -> Product( [ 1 .. 3 ], i -> d.gens[i]^u[i] ) ) ) ) );
    od;
    return L;
end;
# The subgroups between Phi and S that could move Phi (r3c3_122/notes.md, Lemmas 5 and 8): the maximal subgroups
# containing a good element, and the elementary abelian <x> Phi with x good.
FS39_122MoverCands := function( S, d )
    local L, planes, v, x, n, basis;
    L := []; planes := [];
    for v in FS39_T122Lines do
        x := Product( [ 1 .. 3 ], i -> d.gens[i]^v[i] );
        if not ( IsOne( x^3 ) and Index( d.FrS, Centralizer( d.FrS, x ) ) <= 3 ) then continue; fi;
        if IsTrivial( CommutatorSubgroup( d.FrS, Group( x ) ) ) then
            Add( L, Subgroup( S, Concatenation( GeneratorsOfGroup( d.FrS ), [ x ] ) ) );
        fi;
        for n in FS39_T122Lines do
            if ( v * n ) mod 3 = 0 and not n in planes then Add( planes, n ); fi;
        od;
    od;
    for n in planes do
        basis := Filtered( FS39_T122Lines, u -> ( u * n ) mod 3 = 0 );
        Add( L, Subgroup( S, Concatenation( GeneratorsOfGroup( d.FrS ),
                                            List( basis{[ 1, 2 ]}, u -> Product( [ 1 .. 3 ], i -> d.gens[i]^u[i] ) ) ) ) );
    od;
    return L;
end;
# FS38_Cheap (as it is when this file is read: with the wrappers of scripts/stage1a.g) on a given list of candidates
if not IsBound( FS39_122_Cheap0 ) then FS39_122_Cheap0 := FS38_Cheap; fi;
FS39_122CheapOn := function( S, L )
    local saved, r;
    saved := FS38_Candidates;
    FS38_Candidates := function( S0 )
        if IsBound( FS39_EC_CurrentS ) then FS39_EC_CurrentS := S0; fi;   # the caches of stage1a_cache.g act on S0
        return L;
    end;
    r := CALL_WITH_CATCH( FS39_122_Cheap0, [ S ] );
    FS38_Candidates := saved;
    if not r[1] then Error( "FS39_122CheapOn: FS38_Cheap failed" ); fi;
    return r[2];
end;
# Stage 1a for a descendant of 3^6#122.  First the tests of FS38_Cheap on the subgroups that could move Phi only: if none
# of them passes, no essential subgroup of a saturated F on S moves Phi, so Phi is normal in F (rule T122).  Otherwise
# FS38_Cheap on the complete list of FS39_122Cands (the rules (R3), (R3'), (R3a) need it), and then rule T122.
FS39_Cheap122 := function( S )
    local d, r, movers;
    d := FS39_T122Good( S );
    if Length( d.good ) = 0 then return rec( status := "reject", reason := "no good element (T122)" ); fi;
    r := FS39_122CheapOn( S, FS39_122MoverCands( S, d ) );
    if r.status = "reject" and r.reason = "no candidate essential subgroup" then
        return rec( status := "reject", reason := "no subgroup that could move Phi(S) passes the tests (T122)" );
    fi;
    r := FS39_122CheapOn( S, FS39_122Cands( S, d ) );
    if r.status = "survive" then
        movers := FS39_T122Movers( S, r.cands );
        if Length( movers ) = 0 then
            r := rec( status := "reject", reason := "no candidate between Phi(S) and S can move Phi(S) (T122)", cands := r.cands );
        fi;
    fi;
    return r;
end;
