##  Second batch of checks of the U-test: groups with systems must not be rejected by it.
Read( "work/utest_check.g" );
FS39_UCheckGroup := function( S, label, out )
    local t, cheap, pf, opts, res, old;
    t := Runtime();
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then FS39_AppendLine( out, Concatenation( label, ": rejected by Stage 1a" ) ); return; fi;
    pf := FS39_Pattern32Filter( S, cheap );
    if pf <> fail then if pf.status = "reject" then FS39_AppendLine( out, Concatenation( label, ": rejected by the pattern test" ) ); return; fi; cheap := pf.cheap; fi;
    pf := FS39_PClass2Filter( S, cheap );
    if pf <> fail then if pf.status = "reject" then FS39_AppendLine( out, Concatenation( label, ": rejected by the p-class 2 filter" ) ); return; fi; cheap := pf.cheap; fi;
    FS39_UResult := fail;
    opts := rec( protoCandidates := List( cheap.cands, c -> c.E ), candidates := FS39_Stage2Candidates,
                 borelFilter := function( S, proto, classcands )
                     FS39_UResult := FS39_UTest( S, rec( proto := proto, classcands := classcands ), FS39_PECRecord );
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
        FS39_AppendLine( out, Concatenation( label, ": ", String( FS39_UResult ), " (", String( Runtime() - t ), " ms)" ) );
    fi;
end;
FS39_UBatch2 := function( out )
    local x;
    for x in [ [ 4, 5, 23620 ], [ 4, 5, 23622 ], [ 4, 5, 23638 ], [ 4, 5, 23640 ], [ "known", 0, 1 ], [ "known", 0, 2 ] ] do
        FS39_UCheck( x[1], x[2], x[3], out );
    od;
    LoadPackage( "sglppow" );
    for x in [ 2221, 528387, 528472, 704128, 704148, 798624, 1387745 ] do
        FS39_UCheckGroup( SmallGroup( 6561, x ), Concatenation( "6561#", String( x ) ), out );
    od;
end;
