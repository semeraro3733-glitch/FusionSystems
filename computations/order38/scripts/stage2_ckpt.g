#############################################################################
##
##  stage2_ckpt.g   Stage 2 with checkpoints, for the slow groups (the
##                  separate runs of scripts/run_stage2_separate.sh).
##
##  The machine is restarted about once a day and a run of Stage 2 on one of
##  the slow groups can take longer.  FS38_Stage2Ckpt does what FS38_Stage2
##  does (the Stage 1a candidates, AllFusionSystems, the descriptions) but
##  treats the Borel subgroups one at a time (FS_AllFusionSystemsSetup, then
##  FS_FusionSystemsForBorel; systems of different Borel subgroups are never
##  isomorphic) and appends the descriptions of the systems of each Borel
##  subgroup to a checkpoint file as soon as it is done.  A rerun after a
##  restart recomputes the setup (minutes) and skips the Borel subgroups in
##  the checkpoint.  The Borel subgroups are identified by their position:
##  the random sources are reset before the setup, so that it runs exactly
##  as in the first run, and the file records the number of Borel subgroups
##  and the order and abelian invariants of each (a mismatch discards the
##  checkpoint).
##
##  Checkpoint format: a header line "H <n> <hash>", then for each finished
##  Borel subgroup i a block "B <i> <order> <abelian invariants> <number of
##  systems> <incomplete 0/1> <ms>", one line "F: <description>" per system
##  and "E <i>"; an unterminated block (a run killed while writing) is
##  ignored.
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_BorelKey := function( b )
    local ai;
    ai := AbelianInvariants( b.model );
    if Length( ai ) = 0 then ai := [ 1 ]; fi;
    return Concatenation( String( Size( b.model ) ), " ", JoinStringsWithSeparator( List( ai, String ), "," ) );
end;

FS38_ReadCheckpoint := function( ckfile, hdr, keys )
    local done, lines, k, w, i, n, F, blk;
    done := [];
    if not IsReadableFile( ckfile ) then return fail; fi;
    lines := SplitString( StringFile( ckfile ), "\n" );
    if Length( lines ) = 0 or lines[1] <> hdr then return fail; fi;
    k := 2;
    while k <= Length( lines ) do
        w := SplitString( lines[k], " " );
        if Length( w ) <> 7 or w[1] <> "B" then break; fi;
        i := Int( w[2] );
        if i = fail or i > Length( keys ) or Concatenation( w[3], " ", w[4] ) <> keys[i] then return fail; fi;
        n := Int( w[5] );
        if k + n + 1 > Length( lines ) or lines[ k + n + 1 ] <> Concatenation( "E ", w[2] ) then break; fi;
        F := List( lines{ [ k + 1 .. k + n ] }, l -> l{ [ 4 .. Length( l ) ] } );
        if ForAny( lines{ [ k + 1 .. k + n ] }, l -> Length( l ) < 3 or l{ [ 1 .. 3 ] } <> "F: " ) then break; fi;
        done[i] := rec( descs := F, incomplete := w[6] = "1", ms := Int( w[7] ) );
        k := k + n + 2;
    od;
    return done;
end;

FS38_Stage2Ckpt := function( S, name, logfile, ckfile )
    local out, t, cheap, opts, d, inc, msgs, descs, keys, hdr, done, ck, i, b, tb, res, di, ms, nres;
    out := OutputTextFile( logfile, false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, "# Stage 2 for ", name, " (checkpoint ", ckfile, ")\n" );
    t := Runtime();
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then
        AppendTo( out, "# Stage 1a rejects the group: ", cheap.reason, "\n# 0 fusion systems\nDONE\n" );
        CloseStream( out );
        return rec( incomplete := false, descriptions := [], time := Runtime() - t );
    fi;
    AppendTo( out, "# ", Length( cheap.cands ), " candidate essential subgroups from Stage 1a, orders ", List( cheap.cands, c -> c.order ), "\n" );
    opts := rec( protoCandidates := List( cheap.cands, c -> c.E ), candidates := FS38_Stage2Candidates );
    FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
    Reset( GlobalMersenneTwister, 1 ); Reset( GlobalRandomSource, 1 );
    d := FS_AllFusionSystemsSetup( S, opts );
    inc := FS_Diagnostics.incomplete; msgs := ShallowCopy( FS_Diagnostics.messages );
    if IsBound( d.systems ) then
        descs := List( d.systems, F -> FS38_DescLine( FS38_Describe( F ) ) );
        ms := Runtime() - t;
    else
        keys := List( d.borels, FS38_BorelKey );
        hdr := Concatenation( "H ", String( Length( keys ) ), " ",
                   String( Sum( [ 1 .. Length( keys ) ], i -> i * Sum( List( keys[i], IntChar ) ) ) mod 1000000007 ) );
        done := FS38_ReadCheckpoint( ckfile, hdr, keys );
        if done = fail then
            done := [];
            ck := OutputTextFile( ckfile, false ); SetPrintFormattingStatus( ck, false );
            AppendTo( ck, hdr, "\n" ); CloseStream( ck );
        fi;
        AppendTo( out, "# ", Length( d.borels ), " Borel subgroups, ", Number( done ), " of them in the checkpoint (", Runtime() - t, " ms)\n" );
        descs := []; ms := Runtime() - t;
        for i in [ 1 .. Length( d.borels ) ] do
            if IsBound( done[i] ) then
                di := done[i];
            else
                b := d.borels[i];
                FS_Diagnostics.incomplete := false;
                tb := Runtime();
                res := FS_FusionSystemsForBorel( d.S, b, d.proto, d.classcands, d.opts );
                di := rec( descs := List( res, F -> FS38_DescLine( FS38_Describe( F ) ) ),
                           incomplete := FS_Diagnostics.incomplete, ms := Runtime() - tb );
                ck := OutputTextFile( ckfile, true ); SetPrintFormattingStatus( ck, false );
                AppendTo( ck, "B ", i, " ", keys[i], " ", Length( di.descs ), " ", function() if di.incomplete then return 1; else return 0; fi; end(), " ", di.ms, "\n" );
                for nres in di.descs do AppendTo( ck, "F: ", nres, "\n" ); od;
                AppendTo( ck, "E ", i, "\n" );
                CloseStream( ck );
                ms := ms + di.ms;
            fi;
            Append( descs, di.descs );
            inc := inc or di.incomplete;
        od;
        # the time is that of the setup in this run plus that of all Borel subgroups
        ms := ms + Sum( List( Filtered( [ 1 .. Length( d.borels ) ], i -> IsBound( done[i] ) ), i -> done[i].ms ) );
    fi;
    AppendTo( out, "# ", Length( descs ), " fusion systems (", ms, " ms)\n" );
    if inc then
        AppendTo( out, "# WARNING: the enumeration of automizer candidates was incomplete: ",
                  JoinStringsWithSeparator( Concatenation( msgs, FS_Diagnostics.messages ), "; " ), "\n" );
    fi;
    for i in descs do AppendTo( out, "F: ", i, "\n" ); od;
    AppendTo( out, "DONE\n" );
    CloseStream( out );
    return rec( incomplete := inc, descriptions := descs, time := ms );
end;
