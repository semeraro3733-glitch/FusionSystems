# AutomorphismGroupPGroup with the cap on BlockOrbitStabilizer and the retries of scripts/unit1a.g
# (FS39_PqDescendantsSeeded), for cand3.g (13 December 2026).  AutPGrp is randomised, and for some parents and random
# states it takes a slow path in BlockOrbitStabilizer (unit1a.g, comment before FS39_PqDescendantsSeeded).  In cand3.g
# the random sources are reset for each parent, so such a parent fails every time: the r4c3 parents 6561#285046 and
# #285043 (the end of parents3_r4c3_C.txt) ran out of the 3g limit at cand3.g line 63 after about 14 minutes (helper
# C, 13 December 2026).  The first try here is the plain call, in the current random state and with the default
# initialisation, only with the cap FS39_BOS_CAP (at most 6 678 calls of the action function in the successful runs on
# about 900 parents of r4c3; the slow path needs more than 400 000).  So for every parent on which the plain call
# finished within the cap, the result is the same as before.  A try that hits the cap is repeated with the random
# sources reset to SEED + 7919 k and the next initialisation ("default", "Char", "Full"), at most FS39_AUT_TRIES times,
# the last time without the cap.  The automorphism group of Q does not depend on the try; the tries made are in
# FS39_AutRetryTries.  Needs the definitions of scripts/unit1a.g (FS39_BOS_Capped, FS39_BOS_Orig, FS39_GEN_INITS).
FS39_AutRetryTries := 0;
FS39_AutPGroupRetry := function( G, seed )
    local k, init, s, saved, oldbreak;
    saved := ShallowCopy( OptionsStack );
    oldbreak := BreakOnError; BreakOnError := false;
    MakeReadWriteGlobal( "BlockOrbitStabilizer" );
    BlockOrbitStabilizer := FS39_BOS_Capped;
    for k in [ 0 .. FS39_AUT_TRIES - 1 ] do
        init := FS39_GEN_INITS[ k mod Length( FS39_GEN_INITS ) + 1 ];
        if k > 0 then Reset( GlobalMersenneTwister, seed + 7919 * k ); Reset( GlobalRandomSource, seed + 7919 * k ); fi;
        if k < FS39_AUT_TRIES - 1 then FS39_BOS_Max := FS39_BOS_CAP; else FS39_BOS_Max := infinity; fi;
        if init = "default" or IsHomoCyclic( G ) then s := CALL_WITH_CATCH( AutomorphismGroupPGroup, [ G ] );
        else s := CALL_WITH_CATCH( AutomorphismGroupPGroup, [ G, init ] ); fi;
        FS39_BOS_Max := infinity;
        if s[1] then
            BlockOrbitStabilizer := FS39_BOS_Orig; MakeReadOnlyGlobal( "BlockOrbitStabilizer" );
            BreakOnError := oldbreak;
            FS39_AutRetryTries := k + 1;
            return s[2];
        fi;
        # a caught error empties the options stack (OnQuit in lib/error.g)
        while Length( OptionsStack ) > 0 do Remove( OptionsStack ); od;
        Append( OptionsStack, saved );
    od;
    BlockOrbitStabilizer := FS39_BOS_Orig; MakeReadOnlyGlobal( "BlockOrbitStabilizer" );
    BreakOnError := oldbreak;
    Error( "FS39_AutPGroupRetry: AutomorphismGroupPGroup failed in ", FS39_AUT_TRIES, " tries" );
end;
