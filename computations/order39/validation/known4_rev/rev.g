#############################################################################
##
##  rev.g   A second worker for the Borel loop of Stage 2 of known.4, from the last Borel subgroup down
##
##  9 December 2026.  The Stage 2 run of known.4 (Syl_3(Alt(21))), started at about 04:53 UTC, goes through
##  its 331 Borel subgroups in order, writing logs/stage2_known.4_ckpt.txt.  This file replaces FS39_Stage2 of
##  scripts/stage2.g by a copy (made by validation/known4_rev/mkrev.py) that differs in four places only:
##    * it writes its log to FS39_REV_LOG and its checkpoint to FS39_REV_CKPT, and only reads the checkpoint
##      of the forward run (the file name FS39_RunStage2 passes);
##    * it stops at once if the forward checkpoint has another header, i.e. if the setup found another list
##      of Borel subgroups (the header holds their number and a hash of their keys);
##    * it takes the Borel subgroups from the last one down, and before each one it reads the forward
##      checkpoint again: if that has the Borel subgroup, the two workers have met, and it stops ("MET i");
##    * it stops after the Borel loop.
##  The two checkpoints are then merged (validation/known4_rev/merge.sh) and the forward run is started again
##  from the merged checkpoint, which gives the log, the result and the systems file as usual.
##
#############################################################################

FS39_Stage2 := function( S, name, logfile, ckfile )
    local log, t, cheap, opts, d, inc, msgs, descs, data, keys, hdr, done, ck, i, k, b, tb, res, di, ms, nb, rej, pf, pec, uold, ures, ur, fwdck, other;
    log := function( arg )
        local out;
        out := OutputTextFile( logfile, true ); SetPrintFormattingStatus( out, false );
        CallFuncList( AppendTo, Concatenation( [ out ], arg, [ "\n" ] ) );
        CloseStream( out );
    end;
    # (reverse worker) the log and the checkpoint of this worker; the checkpoint of the forward run is only read
    fwdck := ckfile; logfile := FS39_REV_LOG; ckfile := FS39_REV_CKPT;
    PrintTo( logfile, "" );
    log( "# Stage 2 for ", name );
    t := Runtime();
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then
        if PClassPGroup( S ) = 2 and IsBound( FS39_UnfilteredCandidates ) then
            log( "# (p-class 2: the candidates of Stage 1a are restricted by Lemmas 1, 4, 9 of pclass2/notes.md, scripts/pclass2_filter.g)" );
        fi;
        log( "# Stage 1a rejects the group: ", cheap.reason, "\n# 0 fusion systems\nDONE" );
        return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
    fi;
    log( "# ", Length( cheap.cands ), " candidate essential subgroups from Stage 1a, orders ", List( cheap.cands, c -> c.order ) );
    if PClassPGroup( S ) = 2 and IsBound( FS39_UnfilteredCandidates ) then
        log( "# (p-class 2: the candidates of Stage 1a are restricted by Lemmas 1, 4, 9 of pclass2/notes.md, scripts/pclass2_filter.g)" );
    fi;
    # candidates excluded by the fusion-pattern test (scripts/pattern32.g), and
    # the rules (R3a), (R3), (R3') of Stage 1a applied to the others
    pf := FS39_Pattern32Filter( S, cheap );
    if pf <> fail then
        log( "# ", pf.log );
        if pf.status = "reject" then
            log( "# 0 fusion systems (", Runtime() - t, " ms)\nDONE" );
            return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
        fi;
        cheap := pf.cheap;
    fi;
    # the candidates excluded by scripts/e34.g (order 3^7 with |Z(P)| = 3^5, |Phi(P)| = 3 and
    # |N_S(P) : P| = 9; abelian C9 x 3^4 with |N_S(P) : P| = 9; elementary abelian without table
    # candidates), and the rules (R3a), (R3), (R3') applied to the others (on by default from
    # 7 December 2026, 17:35 UTC; validation/e34/README.md)
    if FS39_USE_E34 then
        pf := FS39_E34Filter( S, cheap );
        if pf <> fail then
            log( "# ", pf.log );
            if pf.status = "reject" then
                log( "# 0 fusion systems (", Runtime() - t, " ms)\nDONE" );
                return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
            fi;
            cheap := pf.cheap;
        fi;
    fi;
    # candidates which cannot be essential on a group of p-class 2 (scripts/pclass2_filter.g)
    pf := FS39_PClass2Filter( S, cheap );
    if pf <> fail then
        log( "# ", pf.log );
        if pf.status = "reject" then
            log( "# 0 fusion systems (", Runtime() - t, " ms)\nDONE" );
            return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
        fi;
        cheap := pf.cheap;
    fi;
    opts := rec( protoCandidates := List( cheap.cands, c -> c.E ), candidates := FS39_Stage2Candidates );
    FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
    FS_Diagnostics.rejectedByCompleteTest := 0;
    Reset( GlobalMersenneTwister, FS39_SEED ); Reset( GlobalRandomSource, FS39_SEED );
    if FS39_SEED <> 1 then log( "# random seed ", FS39_SEED ); fi;
    FS39_PECRecord := []; FS39_ProtoRecord := fail; FS39_ProtoRecords := [];
    if FS39_USE_UTEST then
        # the U-test of scripts/utest.g, after the automizer candidates and before the Borel
        # subgroups (through the borelFilter hook of the setup): if it holds, no saturated F on S
        # has O_3(F) = 1, and the setup is stopped (by the error FS39_UTEST_OK, caught here); if
        # the setup fails for another reason, it is repeated without the hook, so that the error
        # appears as before
        FS39_UResult := fail;
        opts.borelFilter := function( S, proto, classcands )
            local pr, ur;
            FS39_UResult := FS39_UTest( S, rec( proto := proto, classcands := classcands ), FS39_PECRecord );
            # (29 November 2026, FS39_U_EARLY) a class whose enumeration is incomplete is not among the
            # classes of proto, which the setup keeps for the Borel loop; the U-test with the bound of
            # FS39_UBoundIncomplete is then made here with the record of the setup's call whose class
            # representatives are the subgroups of FS39_PECRecord, as after the Borel loop below
            if ( FS39_UResult = fail or not FS39_UResult.ok ) and FS39_U_INCOMPLETE and FS39_U_EARLY
               and ForAny( FS39_PECRecord, x -> x.incomplete ) and IsList( FS39_ProtoRecords ) then
                pr := First( Reversed( FS39_ProtoRecords ), r -> Length( r.autreps ) = Length( FS39_PECRecord ) and
                        ForAll( FS39_PECRecord, x -> ForAny( r.autreps, P -> IsIdenticalObj( x.P, P ) ) ) );
                if pr <> fail then
                    ur := List( pr.autreps, P -> First( FS39_PECRecord, x -> IsIdenticalObj( x.P, P ) or x.P = P ) );
                    if ForAll( ur, x -> x <> fail ) then
                        ur := FS39_UTest( S, rec( proto := pr, classcands := List( ur, x -> x.cands ) ), FS39_PECRecord );
                        if ur <> fail and ur.ok then FS39_UResult := ur; fi;
                    fi;
                fi;
            fi;
            if FS39_UResult <> fail and FS39_UResult.ok then Error( "FS39_UTEST_OK" ); fi;
            return fail;
        end;
        uold := BreakOnError; BreakOnError := false;
        ures := CALL_WITH_CATCH( FS_AllFusionSystemsSetup, [ S, opts ] );
        BreakOnError := uold;
        Unbind( opts.borelFilter );
        if ures[1] then
            d := ures[2];
        elif FS39_UResult <> fail and FS39_UResult.ok then
            log( "# U-test (scripts/utest.g): ", FS39_UResult.reason, " (", FS39_UResult, "): U <> 1 for every saturated F on S, so O_3(F) <> 1" );
            log( "# 0 fusion systems (", Runtime() - t, " ms)\nDONE" );
            return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
        else
            FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
            Reset( GlobalMersenneTwister, FS39_SEED ); Reset( GlobalRandomSource, FS39_SEED );
            FS39_PECRecord := []; FS39_ProtoRecord := fail; FS39_ProtoRecords := [];
            d := FS_AllFusionSystemsSetup( S, opts );
        fi;
    else
        d := FS_AllFusionSystemsSetup( S, opts );
    fi;
    pec := ShallowCopy( FS39_PECRecord );
    inc := FS_Diagnostics.incomplete; msgs := ShallowCopy( FS_Diagnostics.messages );
    descs := []; data := [];
    if IsBound( d.systems ) then
        descs := List( d.systems, F -> FS38_DescLine( FS38_Describe( F ) ) );
        data := List( d.systems, F -> FS39_DataString( FS39_SystemData( F ) ) );
        ms := Runtime() - t; nb := 0;
        log( "# the setup gives the answer: ", Length( descs ), " systems (", ms, " ms)" );
    else
        keys := List( d.borels, FS39_BorelKey );
        nb := Length( keys );
        hdr := Concatenation( "H ", String( nb ), " ",
                   String( Sum( [ 1 .. nb ], i -> i * Sum( List( keys[i], IntChar ) ) ) mod 1000000007 ) );
        done := FS39_ReadCheckpoint( ckfile, hdr, keys );
        if done = fail then
            done := [];
            PrintTo( ckfile, hdr, "\n" );
        fi;
        log( "# ", Length( d.proto.autreps ), " Aut(S)-classes (", Length( d.proto.sreps ), " S-classes) of proto-essential subgroups of orders ", List( d.proto.autreps, Size ) );
        log( "# ", nb, " Borel subgroups, ", Number( done ), " of them in the checkpoint (setup ", Runtime() - t, " ms)" );
        other := FS39_ReadCheckpoint( fwdck, hdr, keys );
        if other = fail then log( "# the forward checkpoint ", fwdck, " does not match these Borel subgroups: stop" ); log( "MISMATCH" ); QuitGap( 1 ); fi;
        log( "# reverse worker: Borel subgroups from ", nb, " down; the forward checkpoint ", fwdck, " has ", Number( other ), " of them" );
        ms := Runtime() - t;
        for i in Reversed( [ 1 .. nb ] ) do
            if IsBound( done[i] ) then
                di := done[i];
            else
                other := FS39_ReadCheckpoint( fwdck, hdr, keys );
                if other <> fail and IsBound( other[i] ) then
                    log( "# Borel ", i, " is in the forward checkpoint: the two workers have met (", Number( done ), " Borel subgroups from this worker in ", ckfile, ")" );
                    log( "MET ", i );
                    QuitGap( 0 );
                fi;
                b := d.borels[i];
                FS_Diagnostics.incomplete := false;
                tb := Runtime();
                res := FS_FusionSystemsForBorel( d.S, b, d.proto, d.classcands, d.opts );
                di := rec( descs := List( res, F -> FS38_DescLine( FS38_Describe( F ) ) ),
                           data := List( res, F -> FS39_DataString( FS39_SystemData( F ) ) ),
                           incomplete := FS_Diagnostics.incomplete, ms := Runtime() - tb );
                ck := OutputTextFile( ckfile, true ); SetPrintFormattingStatus( ck, false );
                AppendTo( ck, "B ", i, " ", keys[i], " ", Length( di.descs ), " ", function() if di.incomplete then return 1; else return 0; fi; end(), " ", di.ms, "\n" );
                for k in [ 1 .. Length( di.descs ) ] do AppendTo( ck, "F: ", di.descs[k], "\n", "D: ", di.data[k], "\n" ); od;
                AppendTo( ck, "E ", i, "\n" );
                CloseStream( ck );
                ms := ms + di.ms;
                log( "# Borel ", i, "/", nb, " (|Out_F(S)| = ", Size( b.model ), "): ", Length( di.descs ), " systems (", di.ms, " ms)" );
                Unbind( res ); Unbind( b );
            fi;
            Unbind( d.borels[i] );
            Append( descs, di.descs ); Append( data, di.data );
            inc := inc or di.incomplete;
        od;
        log( "# all ", nb, " Borel subgroups done by this worker" ); log( "MET 0" ); QuitGap( 0 );
        ms := ms + Sum( List( Filtered( [ 1 .. nb ], i -> IsBound( done[i] ) ), i -> done[i].ms ) );
    fi;
    rej := FS_Diagnostics.rejectedByCompleteTest;
    log( "# ", Length( descs ), " fusion systems (", ms, " ms); systems rejected only by the complete saturation test in this run: ", rej );
    # An incomplete enumeration does not matter if (R3) holds for the proto-essential
    # subgroups which can still be essential: those whose Aut(S)-class has automizer
    # candidates or an incomplete enumeration (a class with a complete empty list
    # cannot contain an essential subgroup).  If some non-trivial subgroup W,
    # characteristic in S, lies in all of them and is characteristic in each
    # (FS_CharacteristicSubgroupTest; the conditions are invariant under Aut(S) and
    # S-conjugacy, so the class representatives suffice), then every morphism of a
    # saturated F on S extends to one mapping W to W (Alperin-Goldschmidt), W is
    # normal in F and O_3(F) <> 1: there are no systems, and the result 0 is complete.
    # (The case of a single possible class, normal and Aut(S)-invariant, is (R3a).)
    if inc and Length( pec ) > 0 then
        pf := List( Filtered( pec, x -> x.incomplete or x.count > 0 ), x -> x.P );
        if Length( pf ) = 0 or FS39_PostCharTest( pf, S ) then
            if Length( descs ) > 0 then Error( "FS39_Stage2: systems found although (R3) holds for the possible proto-essential classes" ); fi;
            log( "# the enumeration of automizer candidates was incomplete for the proto-essential subgroups of orders ",
                 List( Filtered( pec, x -> x.incomplete ), x -> Size( x.P ) ), " (",
                 JoinStringsWithSeparator( Concatenation( msgs, FS_Diagnostics.messages ), "; " ), ")" );
            log( "# but a non-trivial subgroup characteristic in S lies in each of the ", Length( pf ),
                 " Aut(S)-classes of proto-essential subgroups which have automizer candidates or an incomplete enumeration (orders ",
                 List( pf, Size ), ") and is characteristic in it (R3 after the automizer enumeration): O_3(F) <> 1 for every saturated F on S, so the result 0 is complete" );
            inc := false;
        fi;
    fi;
    # The U-test with the bound of FS39_UBoundIncomplete (scripts/utest.g) for the classes whose
    # enumeration is incomplete, on the classes of the setup (FS39_ProtoRecord) and their candidates
    # (FS39_PECRecord), when FS39_U_INCOMPLETE is true (29 November 2026)
    # (the record of the setup's call: the one whose class representatives are exactly the subgroups of
    # FS39_PECRecord, as later calls, e.g. in the Borel loop, may have replaced FS39_ProtoRecord)
    if IsBound( FS39_ProtoRecords ) and IsList( FS39_ProtoRecords ) then
        FS39_ProtoRecord := First( Reversed( FS39_ProtoRecords ), r -> Length( r.autreps ) = Length( pec ) and
            ForAll( pec, x -> ForAny( r.autreps, P -> IsIdenticalObj( x.P, P ) ) ) );
    fi;
    if inc and FS39_U_INCOMPLETE and FS39_ProtoRecord <> fail and Length( pec ) > 0 then
        ur := List( FS39_ProtoRecord.autreps, P -> First( pec, x -> IsIdenticalObj( x.P, P ) or x.P = P ) );
        if ForAll( ur, x -> x <> fail ) then
            ur := FS39_UTest( S, rec( proto := FS39_ProtoRecord, classcands := List( ur, x -> x.cands ) ), pec );
        else
            ur := fail;
        fi;
        log( "# U-test with the bound for incomplete classes: ", ur );
        if ur <> fail and ur.ok then
            if Length( descs ) > 0 then Error( "FS39_Stage2: systems found although the U-test holds" ); fi;
            log( "# the enumeration of automizer candidates was incomplete for the proto-essential subgroups of orders ",
                 List( Filtered( pec, x -> x.incomplete ), x -> Size( x.P ) ), " (",
                 JoinStringsWithSeparator( Concatenation( msgs, FS_Diagnostics.messages ), "; " ), ")" );
            log( "# but the U-test with the bound of FS39_UBoundIncomplete for these classes holds (", ur, "): U <> 1 for every saturated F on S, so O_3(F) <> 1, and the result 0 is complete" );
            inc := false;
        fi;
    fi;
    if inc then
        log( "# WARNING: the enumeration of automizer candidates was incomplete: ",
             JoinStringsWithSeparator( Concatenation( msgs, FS_Diagnostics.messages ), "; " ) );
    fi;
    for i in descs do log( "F: ", i ); od;
    log( "DONE" );
    return rec( incomplete := inc, descriptions := descs, data := data, time := ms, nborel := nb, rejectedByCompleteTest := rej );
end;
