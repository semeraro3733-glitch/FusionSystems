##  The reflection refinement of the U-test (scripts/utest.g, FS39_UReflTest) on groups with
##  known results: groups with systems must not be rejected by it.  As work/utest_check.g, the
##  setup of FS39_Stage2 is run with a borelFilter hook which applies the tests after the
##  automizer candidates and stops the setup before the Borel subgroups.
##    gap -q -b -o 6g -l ";<repo>/gap" scripts/stage2.g validation/utest_refl/refl_check.g \
##        -c 'FS39_ReflBatch( "validation/utest_refl/check1.txt" ); QUIT;'
FS39_ReflCheckGroup := function( S, label, out )
    local t, cheap, pf, opts, res, old, u1, u2;
    t := Runtime();
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then FS39_AppendLine( out, Concatenation( label, ": rejected by Stage 1a" ) ); return; fi;
    pf := FS39_Pattern32Filter( S, cheap );
    if pf <> fail then if pf.status = "reject" then FS39_AppendLine( out, Concatenation( label, ": rejected by the pattern test" ) ); return; fi; cheap := pf.cheap; fi;
    pf := FS39_PClass2Filter( S, cheap );
    if pf <> fail then if pf.status = "reject" then FS39_AppendLine( out, Concatenation( label, ": rejected by the p-class 2 filter" ) ); return; fi; cheap := pf.cheap; fi;
    u1 := fail; u2 := fail;
    opts := rec( protoCandidates := List( cheap.cands, c -> c.E ), candidates := FS39_Stage2Candidates,
                 borelFilter := function( S, proto, classcands )
                     u1 := FS39_UTest( S, rec( proto := proto, classcands := classcands ), FS39_PECRecord );
                     u2 := FS39_UReflTest( S, rec( proto := proto, classcands := classcands ), FS39_PECRecord );
                     Error( "FS39_UTEST_DONE" );
                 end );
    FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
    Reset( GlobalMersenneTwister, FS39_SEED ); Reset( GlobalRandomSource, FS39_SEED );
    FS39_PECRecord := [];
    old := BreakOnError; BreakOnError := false;
    res := CALL_WITH_CATCH( FS_AllFusionSystemsSetup, [ S, opts ] );
    BreakOnError := old;
    if res[1] then
        FS39_AppendLine( out, Concatenation( label, ": the setup ended before the Borel subgroups (", String( IsBound( res[2].systems ) ), ")" ) );
    else
        FS39_AppendLine( out, Concatenation( label, ": U-test ", String( u1 ), "; reflections ", String( u2 ), " (", String( Runtime() - t ), " ms)" ) );
    fi;
end;
FS39_ReflBatch := function( arg )
    local out, skip, x;
    out := arg[1];
    # an optional list of labels which are skipped (already done)
    if Length( arg ) > 1 then skip := arg[2]; else skip := []; fi;
    # groups with systems first (the test must not hold for them), then the targets
    for x in [ [ "known", 0, 6 ], [ "known", 0, 5 ], [ "known", 0, 1 ], [ "known", 0, 2 ], [ "known", 0, 3 ],
               [ 4, 5, 23618 ], [ 4, 5, 23620 ], [ 4, 5, 23622 ], [ 4, 5, 23638 ], [ 4, 5, 23640 ], [ 2, 8, 3 ] ] do
        if FS39_Label( x[1], x[2], x[3] ) in skip then continue; fi;
        FS39_ReflCheckGroup( FS39_Group( x[1], x[2], x[3] ), FS39_Label( x[1], x[2], x[3] ), out );
    od;
    LoadPackage( "sglppow" );
    for x in [ 2221, 528387, 528472, 704128, 704148, 798624, 1387745 ] do
        if Concatenation( "6561#", String( x ) ) in skip then continue; fi;
        FS39_ReflCheckGroup( SmallGroup( 6561, x ), Concatenation( "6561#", String( x ) ), out );
    od;
    for x in [ 552, 110, 294 ] do
        if FS39_Label( "pc2fibre", 0, x ) in skip then continue; fi;
        FS39_ReflCheckGroup( FS39_Group( "pc2fibre", 0, x ), FS39_Label( "pc2fibre", 0, x ), out );
    od;
end;
