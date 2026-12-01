#############################################################################
##
##  gen_descendants_stream.g   The immediate descendants of order 3^9 of one
##                             parent, written as codes without holding them
##                             all in memory (1 December 2026).
##
##  PqDescendants lets the pq binary write all descendants to the file
##  GAP_library and then reads the whole file at once (PqList): 4.8 GB for
##  the 149 813 descendants of 3^6#115, and twice that for the largest parents
##  of r3c3 (243#37: 350 652; 3^7#398: 322 464).  Here the same steps of
##  PQ_DESCENDANTS (anupq, lib/anupga.gi) run up to the construction, and
##  GAP_library is then read one block "ANUPQgroups[k] := function( L ) ...
##  end;" at a time (the automorphism blocks are skipped); each block gives the
##  group exactly as PqList does, and its code is written at once.  The order
##  is that of PqDescendants (the age).
##
##  usage:  gap -q -b -o 2g scripts/gen_descendants_stream.g \
##            -c 'FS39_StreamDescendants( 729, 115, 149813, "data/descendants/729_115.txt" ); QUIT;'
##  output: lines  age;code  (PcGroupCode( code, 3^9 ) is the group), then a line  DONE;<count>
##
LoadPackage( "anupq", false );

FS39_StreamDescendants := function( porder, pid, expected, outfile )
    local P, p, class, step, id, datarec, n, f, inp, line, block, inblock, k, func, L, G, out, t;
    t := Runtime();
    P := SmallGroup( porder, pid );
    p := PrimePGroup( P );
    class := PClassPGroup( P );
    step := 9 - LogInt( porder, 3 );
    id := PqStart( P );
    datarec := ANUPQData.io[ id ];
    PQ_AUT_GROUP( datarec.group );
    PushOptions( rec( nonuser := true, StepSize := step ) );
    PQ_PC_PRESENTATION( datarec, "pQ" : Prime := p, ClassBound := class );
    PQ_P_COVER( datarec );
    PQ_PG_SUPPLY_AUTS( datarec, "pG" );
    n := PQ_PG_CONSTRUCT_DESCENDANTS( datarec );
    PopOptions();
    Print( "#I  ", porder, "#", pid, ": pq constructed ", n, " descendants (expected ", expected, ") in ", Runtime() - t, " ms\n" );
    f := Filename( ANUPQData.tmpdir, "GAP_library" );
    if not IsExistingFile( f ) then Error( "FS39_StreamDescendants: no file ", f ); fi;
    out := OutputTextFile( outfile, false );
    SetPrintFormattingStatus( out, false );
    inp := InputTextFile( f );
    k := 0; inblock := false; block := [];
    while true do
        line := ReadLine( inp );
        if line = fail then break; fi;
        if not inblock then
            if StartsWith( line, "ANUPQgroups[" ) then
                inblock := true;
                block := [ "return function( L )\n" ];
            fi;
        else
            if StartsWith( line, "end;" ) then
                Add( block, "end;\n" );
                func := ReadAsFunction( InputTextString( Concatenation( block ) ) )();
                L := [];
                func( L );
                G := L[1];
                k := k + 1;
                AppendTo( out, k, ";", CodePcGroup( G ), "\n" );
                inblock := false; block := [];
            else
                Add( block, line );
            fi;
        fi;
    od;
    CloseStream( inp );
    AppendTo( out, "DONE;", k, "\n" );
    CloseStream( out );
    PqQuit( id );
    Print( "#I  ", porder, "#", pid, ": ", k, " codes written to ", outfile, " in ", Runtime() - t, " ms\n" );
    if k <> expected or n <> expected then
        Error( "FS39_StreamDescendants: ", porder, "#", pid, " has ", k, " descendants, expected ", expected );
    fi;
    return k;
end;
