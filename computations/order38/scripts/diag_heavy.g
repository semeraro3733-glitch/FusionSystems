# Diagnostic for the Stage 1b survivors whose Stage 2 exhausted the memory
# limit (SmallGroup(6561, 23218) etc.): the automorphism groups of the
# proto-essential candidates.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_DiagHeavy := function( id )
    local S, cheap, c, E, t, A, h, out;
    out := OutputTextFile( Concatenation( FS_Repo( "order38/logs/diag_" ), String( id ), ".log" ), false ); SetPrintFormattingStatus( out, false );
    S := SmallGroup( 6561, id );
    AppendTo( out, "SmallGroup(6561,", id, "): ", StructureDescription( S ), ", |Aut(S)| = ", Size( AutomorphismGroup( S ) ), "\n" );
    cheap := FS38_Cheap( S );
    AppendTo( out, cheap.status, ": ", Length( cheap.cands ), " candidates\n" );
    for c in cheap.cands do
        E := c.E; t := Runtime();
        A := AutomorphismGroup( E );
        AppendTo( out, "  E of order ", Size( E ), " (", StructureDescription( E ), "), rank ", RankPGroup( E ), ", |Z| = ", Size( Center( E ) ),
                  ", |Aut(E)| = ", Size( A ), " = 3^", Length( Filtered( Factors( Size( A ) ), x -> x = 3 ) ), " * ", Size( A ) / 3^Length( Filtered( Factors( Size( A ) ), x -> x = 3 ) ),
                  ", N_S(E):E = ", Index( Normalizer( S, E ), E ), " (", Runtime() - t, " ms)\n" );
        t := Runtime();
        h := FS_AutHandle( E );
        AppendTo( out, "    FS_AutHandle: model ", h.model, " of order ", Size( h.model ), " (", Runtime() - t, " ms)\n" );
    od;
    AppendTo( out, "DONE\n" ); CloseStream( out );
end;
