#############################################################################
##
##  stage2_58.g   Stage 2 for groups of order 5^8 given as pc groups.
##
##  Reads common.g and ../../order57/scripts/stage2.g.  Two changes:
##  * Stage 1a is FS58_Cheap (tests58.g), if FS58_UseTests is true (default false: FS76_Cheap of ../../order57);
##  * the hook FS_Options.autHandleHook of ../../order57/scripts/stage2.g computes Out(X) together with Aut(X), for a reproducible list of closure candidates.  The saturation
##    test needs Aut(V) for many overgroups V but never Out(V); for groups V of order 5^7 the quotient Aut(V) -> Out(V) can take hours (S_0, Borel subgroup 561).  So the
##    hook is switched off during the saturation test.
##
##  FS58_RunStage2( id, S, dir )   writes dir/logs/stage2_<id>.log, ..._ckpt.txt, ..._borels.g, ..._result.log and dir/data/systems/<id>.g (formats of ../../order76/scripts/stage2.g).
##
if not IsBound( FS76_P ) then FS76_P := 5; FS76_N := 8; fi;
if not IsBound( FS76_OutFSDivisor ) then FS76_OutFSDivisor := 1; FS76_UseBorelFilter := true; FS76_LazyBorels := true; FS76_PersistBorels := true; FS76_Part := [ 0, 1 ]; fi;
if not IsBound( FS57_Seed ) then FS57_Seed := 1; fi;
LoadPackage( "FusionSystems", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order58/scripts/common.g" ) );
Read( Concatenation( FS76_REPO, "/order57/scripts/stage2.g" ) );
if IsBound( FS58_UseTests ) and FS58_UseTests = true then Read( Concatenation( FS76_REPO, "/order58/scripts/tests58.g" ) ); FS76_Cheap := FS58_Cheap; fi;
FS_Options.borelMethod := "auto";
if not IsBound( FS58_IsSaturatedWithReason0 ) then
  MakeReadWriteGlobal( "FS_IsSaturatedWithReason" ); FS58_IsSaturatedWithReason0 := FS_IsSaturatedWithReason;
  FS_IsSaturatedWithReason := function( arg ) local save, r; save := FS_Options.autHandleHook;
    FS_Options.autHandleHook := function( X ) if FS57_AutHandleHook0 <> fail then return FS57_AutHandleHook0( X ); fi; return fail; end;
    r := CallFuncList( FS58_IsSaturatedWithReason0, arg ); FS_Options.autHandleHook := save; return r; end;
fi;
FS58_RunStage2 := function( id, S, dir ) local f, r, line, out, k;
  f := Concatenation( dir, "/logs/stage2_", id ); FS76_BorelListFile := Concatenation( f, "_borels.g" );
  r := FS76_Stage2( S, Concatenation( id, " (order 5^8)" ), Concatenation( f, ".log" ), Concatenation( f, "_ckpt.txt" ) );
  line := Concatenation( id, ";", String( Length( r.descriptions ) ), ";", String( r.time ), ";", JoinStringsWithSeparator( r.descriptions, " | " ) ); if r.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
  out := OutputTextFile( Concatenation( f, "_result.log" ), false ); SetPrintFormattingStatus( out, false ); AppendTo( out, line, "\n" ); CloseStream( out );
  if Length( r.data ) > 0 then
    out := OutputTextFile( Concatenation( dir, "/data/systems/", id, ".g" ), false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, "# the saturated fusion systems F with O_5(F) = 1 and O^5(F) = F on ", id, ": for each the description and the data of FS76_SystemData (../../order76/scripts/stage2.g)\nFS76_SYSTEMS := [\n" );
    for k in [ 1 .. Length( r.data ) ] do AppendTo( out, "rec( desc := \"", r.descriptions[k], "\",\n     data := ", r.data[k], " ),\n" ); od; AppendTo( out, "];\n" ); CloseStream( out ); fi;
  return r; end;
