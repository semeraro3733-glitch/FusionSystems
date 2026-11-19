##  The U-test (scripts/utest.g) on groups with known results.  The setup of FS39_Stage2 is run
##  with a borelFilter hook which applies the test after the automizer candidates and before the
##  Borel subgroups (the enumeration of the Borel subgroups is what is out of reach for some
##  groups): if the test holds, the hook stops the setup.
Read( "scripts/utest.g" );
FS39_UCheck := function( r, c, i, out )
    local S, t, cheap, pf, opts, res, old, label;
    S := FS39_Group( r, c, i ); t := Runtime(); label := FS39_Label( r, c, i );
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
