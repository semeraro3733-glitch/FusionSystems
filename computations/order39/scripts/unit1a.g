#############################################################################
##
##  unit1a.g   Generation and Stage 1a for one unit of a large family
##             (scripts/units.py, scripts/run_units.sh).
##
##  FS39_RunUnit( r, c, segs, outfile, codesfile ): for each segment
##  [ k, a, b ] the descendants number a..b of the k-th parent of the family
##  (GRPS39_CLASS_MATRIX[r][c][k]) are computed with PqDescendants (the
##  number of descendants and the rank and p-class of each are checked
##  against the metadata), and Stage 1a (FS38_Cheap) is applied to each.
##  outfile gets the lines of FS39_RunStage1a (index;result;...;ms), indices
##  already in outfile are skipped (so an interrupted unit is resumed), and
##  codesfile gets index;order of the parent;number of the parent;age;code
##  for the groups which survive.  The index of a group is its position in
##  the family (the parents in the order of GRPS39, the descendants of a
##  parent in the order of PqDescendants), as in the family files.
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1a.g" ) );
LoadPackage( "anupq", false );
Read( FS39_Path( "data/grps39_class_matrix.g" ) );

FS39_UnitDescCache := rec( key := fail, desc := fail );
# The descendants of a parent, by age: the groups from PqDescendants, or, for a parent whose descendants are stored
# (data/descendants/<order>_<id>.txt.gz, lines age;code, written by scripts/gen_descendants_stream.g for the parents
# with too many descendants to hold in memory, 1 December 2026), their codes; FS39_DescCode gives the code either way.
FS39_DescCode := function( g ) if IsInt( g ) then return g; fi; return CodePcGroup( g ); end;
# The descendants of a parent by PqDescendants.  anupq computes the automorphism group of the parent twice (in
# PQ_DESCENDANTS and again in PQ_AUT_INPUT, for the same group object) with AutomorphismGroupPGroup of AutPGrp, which
# is randomised: for some parents and random states it takes a slow path in step 2 (BlockOrbitStabilizer, after an
# ag-orbit of length 2 instead of 1: more than 400 000 calls of the action function and growing memory, where the
# normal path needs about 9 000; e.g. the r4c3 parents 6561#284965 and 6561#285046, one descendant each: 3 of 6 seeds
# of PqDescendants gave no result in 100 s, the others about 0.5 s; 2 December 2026, validation/r4c3_gen/).  The
# descendants and their order do not depend on the initialisation of AutPGrp or on the random state (pq takes the
# least element of each orbit of allowable subspaces; validation/r4c3_gen/: the same codes in the same order for
# 6561#263799 and 6561#263756 under five seeds and initialisations, and the recorded codes of 45 Stage 1a survivors of
# r4c4 and r3c4 regenerated).  So during the generation
#   * the automorphism group of the parent is computed once (a one-place cache for the two calls),
#   * BlockOrbitStabilizer counts the calls of its action function and raises an error above FS39_BOS_CAP (20 000;
#     at most 6 678 in the successful runs on about 900 parents of r4c3, about 0.6 s on the slow path), which the
#     wrapper of AutomorphismGroupPGroup catches: the computation is then repeated with another seed and the next
#     initialisation ("default", "Char", "Full", ...), at most FS39_AUT_TRIES times, the last time without the cap
#     (30 tries: on the tail parents about 37% of all tries take the slow path, some parents needed 9 tries, and for
#     6561#284512 the six tries of the first version, with seeds fixed by the parent, all did; validation/r4c3_gen/);
#   * the random sources are reset with a seed fixed by the parent and FS39_GenAttempt, so a run can be repeated.
# An error caught by CALL_WITH_CATCH empties the options stack (OnQuit, lib/error.g), which would make PqDescendants
# lose its options (StepSize: a first test gave 5 descendants of 6561#285007 instead of 4); so the options stack is
# saved before each try and restored after a failed one.
# The runners (scripts/run_units*.sh) also restart a unit whose generation stalls or fails, with FS39_GenAttempt
# increased (another seed and first initialisation).
if not IsBound( FS39_GenAttempt ) then FS39_GenAttempt := 0; fi;
FS39_GEN_INITS := [ "default", "Char", "Full" ];
FS39_BOS_CAP := 20000;
FS39_AUT_TRIES := 30;
FS39_BOS_Max := infinity;
FS39_BOS_N := 0;
FS39_GenStats := rec( parents := 0, autcalls := 0, retries := 0, maxcalls := 0 );
FS39_BOS_Orig := BlockOrbitStabilizer;
FS39_BOS_Capped := function( B, oper, os, fpt, info )
    local fpt2, r;
    FS39_BOS_N := 0;
    fpt2 := function( pt, op, inf )
        FS39_BOS_N := FS39_BOS_N + 1;
        if FS39_BOS_N > FS39_BOS_Max then Error( "FS39_BOS_Capped: more than ", FS39_BOS_Max, " points" ); fi;
        return fpt( pt, op, inf );
    end;
    r := FS39_BOS_Orig( B, oper, os, fpt2, info );
    FS39_GenStats.maxcalls := Maximum( FS39_GenStats.maxcalls, FS39_BOS_N );
    return r;
end;
FS39_PqDescendantsSeeded := function( x )
    local P, i0, seed, orig, cache, old, opts, r;
    P := SmallGroup( x[1], x[2] );
    i0 := FS39_GenAttempt mod Length( FS39_GEN_INITS );
    seed := 1000 * x[2] + FS39_GenAttempt + 1;
    Reset( GlobalMersenneTwister, seed ); Reset( GlobalRandomSource, seed );
    orig := AutomorphismGroupPGroup;
    cache := [];
    FS39_GenStats.parents := FS39_GenStats.parents + 1;
    MakeReadWriteGlobal( "AutomorphismGroupPGroup" );
    AutomorphismGroupPGroup := function( arg )
        local G, k, init, s, saved;
        if Length( arg ) <> 1 then return CallFuncList( orig, arg ); fi;
        G := arg[1];
        if Length( cache ) = 2 and IsIdenticalObj( cache[1], G ) then return cache[2]; fi;
        FS39_GenStats.autcalls := FS39_GenStats.autcalls + 1;
        saved := ShallowCopy( OptionsStack );
        for k in [ 0 .. FS39_AUT_TRIES - 1 ] do
            init := FS39_GEN_INITS[ ( i0 + k ) mod Length( FS39_GEN_INITS ) + 1 ];
            if k > 0 then
                FS39_GenStats.retries := FS39_GenStats.retries + 1;
                Reset( GlobalMersenneTwister, seed + 7919 * k ); Reset( GlobalRandomSource, seed + 7919 * k );
            fi;
            if k < FS39_AUT_TRIES - 1 then FS39_BOS_Max := FS39_BOS_CAP; else FS39_BOS_Max := infinity; fi;
            if init = "default" or IsHomoCyclic( G ) then s := CALL_WITH_CATCH( orig, [ G ] );
            else s := CALL_WITH_CATCH( orig, [ G, init ] ); fi;
            FS39_BOS_Max := infinity;
            if s[1] then cache := [ G, s[2] ]; return s[2]; fi;
            # a caught error empties the options stack (OnQuit in lib/error.g); anupq needs its options back
            while Length( OptionsStack ) > 0 do Remove( OptionsStack ); od;
            Append( OptionsStack, saved );
        od;
        Error( "FS39_PqDescendantsSeeded: AutomorphismGroupPGroup failed for ", x[1], "#", x[2] );
    end;
    MakeReadWriteGlobal( "BlockOrbitStabilizer" );
    BlockOrbitStabilizer := FS39_BOS_Capped;
    old := BreakOnError; BreakOnError := false;
    opts := ShallowCopy( OptionsStack );
    PushOptions( rec( StepSize := 9 - LogInt( x[1], 3 ) ) );
    r := CALL_WITH_CATCH( PqDescendants, [ P ] );
    while Length( OptionsStack ) > 0 do Remove( OptionsStack ); od;
    Append( OptionsStack, opts );
    BreakOnError := old;
    BlockOrbitStabilizer := FS39_BOS_Orig;
    MakeReadOnlyGlobal( "BlockOrbitStabilizer" );
    AutomorphismGroupPGroup := orig;
    MakeReadOnlyGlobal( "AutomorphismGroupPGroup" );
    FS39_BOS_Max := infinity;
    if not r[1] then Error( "FS39_PqDescendantsSeeded: PqDescendants failed for ", x[1], "#", x[2] ); fi;
    return r[2];
end;

FS39_ParentDescendants := function( x )
    local key, desc, f, line, w;
    key := Concatenation( String( x[1] ), "_", String( x[2] ) );
    if FS39_UnitDescCache.key = key then return FS39_UnitDescCache.desc; fi;
    FS39_UnitDescCache.desc := fail;
    f := FS39_Path( "data/descendants/", String( x[1] ), "_", String( x[2] ), ".txt.gz" );
    if IsReadableFile( f ) then
        desc := [];
        for line in SplitString( StringFile( f ), "\n" ) do
            if Length( line ) = 0 or StartsWith( line, "DONE" ) then continue; fi;
            w := SplitString( line, ";" );
            desc[ Int( w[1] ) ] := Int( w[2] );
        od;
        if not IsDenseList( desc ) then Error( "FS39_ParentDescendants: ", f, " has gaps" ); fi;
    else
        desc := FS39_PqDescendantsSeeded( x );
    fi;
    if Length( desc ) <> x[3] then
        Error( "FS39_ParentDescendants: ", x[1], "#", x[2], " has ", Length( desc ), " descendants of order 3^9, expected ", x[3] );
    fi;
    FS39_UnitDescCache.key := key; FS39_UnitDescCache.desc := desc;
    return desc;
end;

FS39_RunUnit := function( r, c, segs, outfile, codesfile )
    local plist, offsets, k, done, line, w, seg, x, desc, age, idx, G, code, S, t, res, old, ok;
    plist := GRPS39_CLASS_MATRIX[r][c];
    offsets := [ 0 ];
    for k in [ 1 .. Length( plist ) ] do offsets[k + 1] := offsets[k] + plist[k][3]; od;
    done := [];
    if IsReadableFile( outfile ) then
        for line in SplitString( StringFile( outfile ), "\n" ) do
            w := SplitString( line, ";" );
            if Length( w ) > 1 and Int( w[1] ) <> fail then AddSet( done, Int( w[1] ) ); fi;
        od;
    fi;
    old := BreakOnError; BreakOnError := false;
    for seg in segs do
        k := seg[1];
        x := plist[k];
        if ForAll( [ seg[2] .. seg[3] ], age -> offsets[k] + age in done ) then continue; fi;
        if IsBound( FS39_UnitCurFile ) then PrintTo( FS39_UnitCurFile, "G ", offsets[k] + seg[2], " ", x[3], "\n" ); fi;
        desc := FS39_ParentDescendants( x );
        for age in [ seg[2] .. seg[3] ] do
            idx := offsets[k] + age;
            if idx in done then continue; fi;
            if IsBound( FS39_UnitCurFile ) then PrintTo( FS39_UnitCurFile, "S ", idx, "\n" ); fi;
            G := desc[age];
            code := FS39_DescCode( G );
            S := PcGroupCode( code, FS39_ORDER );
            t := Runtime();
            ok := Size( S ) = FS39_ORDER and RankPGroup( S ) = r and PClassPGroup( S ) = c;
            if not ok then
                line := Concatenation( String( idx ), ";error;rank or p-class differs from the metadata" );
            else
                res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
                if res[1] then
                    line := FS38_Line( idx, res[2] );
                    if res[2].status = "survive" then
                        FS39_AppendLine( codesfile, Concatenation( String( idx ), ";", String( x[1] ), ";", String( x[2] ), ";", String( age ), ";", String( code ) ) );
                    fi;
                else
                    line := Concatenation( String( idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
                fi;
            fi;
            FS39_AppendLine( outfile, Concatenation( line, ";", String( Runtime() - t ) ) );
        od;
    od;
    BreakOnError := old;
end;
