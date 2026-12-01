# Stage 2 (FS39_Stage2 of scripts/stage2.g, unchanged) for the T122 survivors of one unit of the reduced descendants of
# 3^6#122 (r3c3_122/notes.md), all in one GAP process (each group takes seconds, much less than a GAP start).
# Run with:  gap scripts/stage2.g r3c3_122/stage2_122.g -c 'FS39_Run122Stage2( i, codesfile, resfile ); QUIT;'
# codesfile: lines i;c;code;movers (r3c3_122/unit122.g); resfile lines, as logs/stage2_<label>_result.log:
#   q122.<idx>;<number of systems>;<ms>;<descriptions>[;INCOMPLETE]     with idx = 729 (i - 1) + c + 1.
# A group with systems gets data/systems/q122.<idx>.g and logs/stage2_q122.<idx>.log; the logs of the others are removed.
# Lemma 8 of r3c3_122/notes.md: a candidate E = <x> Phi(S) isomorphic to 3^{1+2}_+ x 3^4 (x^3 = 1, |[Phi(S), x]| = 3)
# is never essential on a descendant of 3^6#122; it is removed from the Stage 1a candidates that Stage 2 starts from
# (this saves the closures32 computation, about 70 s, for the groups of the plane D').  Only for this file.
Read( "r3c3_122/t122.g" );
FS39_122_CheapOrig := FS38_Cheap;
FS39_122_DropLemma8 := function( S, c )
    local E, FrS, x;
    E := c.E;
    if Index( S, E ) <> 9 then return false; fi;
    FrS := FrattiniSubgroup( S );
    if not IsSubset( E, FrS ) then return false; fi;
    x := First( GeneratorsOfGroup( E ), g -> not g in FrS );
    if x = fail or not IsOne( x^3 ) then return false; fi;   # (x^3 depends only on x Phi)
    return Index( FrS, Centralizer( FrS, x ) ) = 3;
end;
FS38_Cheap := function( S )
    local r;
    r := FS39_122_CheapOrig( S );
    if r.status = "survive" and IsBound( r.cands ) then
        r := ShallowCopy( r );
        # Lemmas 3, 4', 8, 9 of r3c3_122/notes.md (FS39_T122Remaining): only the candidates that can be essential
        r.cands := FS39_T122Remaining( S, r.cands, FS39_T122Good( S ) );
        if Length( r.cands ) = 0 then r.status := "reject"; r.reason := "no candidate after Lemmas 4', 8, 9 (q122)"; fi;
    fi;
    return r;
end;
FS39_Run122Stage2 := function( i, codesfile, resfile )
    local done, l, w, c, idx, label, S, res, line, f, out, k, logf, ckf;
    if not IsReadableFile( codesfile ) then return 0; fi;
    done := [];
    if IsReadableFile( resfile ) then
        for l in SplitString( StringFile( resfile ), "\n" ) do
            if Length( l ) > 0 then AddSet( done, SplitString( l, ";" )[1] ); fi;
        od;
    fi;
    for l in SplitString( StringFile( codesfile ), "\n" ) do
        w := SplitString( l, ";" );
        if Length( w ) < 3 then continue; fi;
        c := Int( w[2] );
        idx := 729 * ( i - 1 ) + c + 1;
        label := Concatenation( "q122.", String( idx ) );
        if label in done then continue; fi;
        S := PcGroupCode( Int( w[3] ), 3^9 );
        Unbind( FS_Options.borelListFile );
        logf := FS39_Path( "work/q122/s2_", label, ".log" ); ckf := FS39_Path( "work/q122/s2_", label, "_ckpt.txt" );
        res := FS39_Stage2( S, Concatenation( "the group ", label, " (unit ", String( i ), ", f-number ", w[2], ") of order 3^9" ), logf, ckf );
        line := Concatenation( label, ";", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ) );
        if res.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
        if Length( res.data ) > 0 or res.incomplete then
            Exec( Concatenation( "cp ", logf, " ", FS39_Path( "logs/stage2_", label, ".log" ) ) );
        fi;
        if Length( res.data ) > 0 then
            f := FS39_Path( "data/systems/", label, ".g" );
            out := OutputTextFile( f, false ); SetPrintFormattingStatus( out, false );
            AppendTo( out, "# the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on the group ", label, " of order 3^9 (r3c3_122): for each the description and the data of FS39_SystemData (scripts/stage2.g)\n" );
            AppendTo( out, "FS39_SYSTEMS := [\n" );
            for k in [ 1 .. Length( res.data ) ] do
                AppendTo( out, "rec( desc := \"", res.descriptions[k], "\",\n     data := ", res.data[k], " ),\n" );
            od;
            AppendTo( out, "];\n" );
            CloseStream( out );
        fi;
        FS39_AppendLine( resfile, line );
        Exec( Concatenation( "rm -f ", logf, " ", ckf ) );
    od;
    return Length( done );
end;
