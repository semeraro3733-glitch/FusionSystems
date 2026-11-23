#############################################################################
##
##  r3a_rule.g   Rule (R3a) with the characteristic check (23 November 2026).
##
##  Rule (R3a) of FS38_Cheap (../order38/scripts/reduce.g: "a single candidate
##  essential subgroup, normal in S") and of the filters of scripts/
##  pattern32.g and scripts/pclass2_filter.g ("a single candidate is left,
##  normal in S") needs every essential subgroup to be S-conjugate to a
##  candidate; Gautam's theorem only gives an F-conjugate one.  For the order
##  3^8 the closure computation (../order38/scripts/closure_check.g) showed
##  this for all groups concerned.  For the order 3^9 the rejection is kept
##  only if the candidate E is characteristic in S: then it is rule (R3) with
##  W = E, valid whatever the closure of the candidates is.  Otherwise the group
##  goes on with this candidate (to Stage 1b and Stage 2, which close the
##  candidates under Aut(S)).  The line of a group is unchanged when E is
##  characteristic.  The rejections by (R3a) made before (from 23 November
##  2026, 10:45 UTC on, this file is read) are checked by scripts/r3a_check.g.
##
##  This file is read after reduce.g by scripts/stage1a.g, scripts/stage2.g,
##  scripts/stage1b.g, and by scripts/pattern32.g and scripts/pclass2_filter.g.
##  Reading it again is harmless; if reduce.g was read again in between, the
##  wrapper of FS38_Cheap is installed again.  FS39_R3A_CHECK := false
##  switches the check off (used by scripts/r3a_check.g to see the plain
##  outcome).
##
if not IsBound( FS39_R3A_CHECK ) then FS39_R3A_CHECK := true; fi;
# the automorphism group of autpgrp, kept here so that a later replacement of the global
# (scripts/cheap_defer.g defers Aut(E) of large candidates) cannot reach this test
if not IsBound( FS39_AutPGroupOriginal ) then FS39_AutPGroupOriginal := AutomorphismGroupPGroup; fi;
if not IsBound( FS39_IsCharacteristicPGroup ) then
    FS39_IsCharacteristicPGroup := function( S, E )
        local a, f;
        a := FS39_AutPGroupOriginal( S );
        if IsBound( a.deferred ) then Error( "FS39_IsCharacteristicPGroup: no automorphism group" ); fi;
        for f in Concatenation( a.glAutos, a.agAutos ) do
            if ForAny( GeneratorsOfGroup( E ), e -> not ImagesRepresentative( f, e ) in E ) then return false; fi;
        od;
        return true;
    end;
fi;
if not IsBound( FS39_CheapWrapper ) then
    FS39_CheapWrapper := function( S )
        local r;
        r := FS39_CheapPlain( S );
        if FS39_R3A_CHECK and r.status = "reject" and r.reason = "a single candidate essential subgroup, normal in S"
           and not FS39_IsCharacteristicPGroup( S, r.cands[1].E ) then
            r := rec( status := "survive", cands := r.cands,
                      inv := [ Size( Centre( S ) ), NilpotencyClassOfGroup( S ), RankPGroup( S ), Exponent( S ),
                               Size( DerivedSubgroup( S ) ), Size( FrattiniSubgroup( S ) ) ] );
        fi;
        return r;
    end;
fi;
if IsBound( FS38_Cheap ) and not IsIdenticalObj( FS38_Cheap, FS39_CheapWrapper ) then
    FS39_CheapPlain := FS38_Cheap;
    FS38_Cheap := FS39_CheapWrapper;
fi;
