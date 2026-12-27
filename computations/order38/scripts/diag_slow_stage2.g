# Where the time goes in Stage 2 for a slow group (the groups of
# data/stage2_skip.txt): the steps of AllFusionSystems one by one, timed,
# with InfoFusionSystems at level 2.
#   gap -q -b -o 8g -c 'FS38_DiagId := 1387662; FS38_DiagFull := true; Read("scripts/diag_slow_stage2.g"); QUIT;'
# (FS38_DiagFull: also the whole of Stage 2, the Info lines with CPU times)
# (the command line must not contain the separate runs' spelling of
# SmallGroup, see scripts/slow_stage2_scheduler.py)
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "sglppow" );
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_DiagSlow := function( id )
    local out, S, t, h, cheap, c, E, proto, i, cc, say;
    out := OutputTextFile( Concatenation( FS_Repo( "order38/logs/diag_slow_" ), String( id ), ".log" ), false );
    SetPrintFormattingStatus( out, false );
    say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg, [ "\n" ] ) ); end;
    S := SmallGroup( 6561, id );
    t := Runtime(); h := FS_AutHandle( S );
    say( "SmallGroup(6561,", id, "): |Aut(S)| = ", Size( h.group ), ", model of order ", Size( h.model ), " (", Runtime() - t, " ms)" );
    t := Runtime(); cheap := FS38_Cheap( S );
    say( "Stage 1a: ", cheap.status, ", ", Length( cheap.cands ), " candidates (", Runtime() - t, " ms)" );
    for c in cheap.cands do
        E := c.E;
        say( "  E of order ", Size( E ), ", rank ", RankPGroup( E ), ", |Z(E)| = ", Size( Center( E ) ),
             ", |E'| = ", Size( DerivedSubgroup( E ) ), ", |Phi(E)| = ", Size( FrattiniSubgroup( E ) ),
             ", exponent ", Exponent( E ), ", abelian invariants ", AbelianInvariants( E ) );
    od;
    SetInfoLevel( InfoFusionSystems, 2 );
    t := Runtime();
    proto := ProtoEssentialSubgroups( S, rec( exhaustive := false, candidates := List( cheap.cands, c -> c.E ) ) );
    say( "ProtoEssentialSubgroups: ", Length( proto.autreps ), " Aut(S)-classes, ", Length( proto.sreps ), " S-classes (", Runtime() - t, " ms)" );
    for i in [ 1 .. Length( proto.autreps ) ] do
        E := proto.autreps[i];
        t := Runtime(); h := FS_AutHandle( E );
        say( "  class ", i, ": order ", Size( E ), ", rank ", RankPGroup( E ), ", |Aut(E)| = ", Size( h.group ), " (", Runtime() - t, " ms)" );
        t := Runtime(); cc := FS38_Stage2Candidates( S, E );
        if cc = fail then
            say( "    FS38_Stage2Candidates: fail (", Runtime() - t, " ms)" );
        elif IsRecord( cc ) then
            say( "    FS38_Stage2Candidates: ", Length( cc.closures ), " t-closures (", Runtime() - t, " ms)" );
        else
            say( "    FS38_Stage2Candidates: ", Length( cc ), " candidates (", Runtime() - t, " ms)" );
        fi;
        t := Runtime();
        cc := ProtoEssentialAutomizerCandidates( S, E, rec( candidates := FS38_Stage2Candidates ) );
        say( "    ProtoEssentialAutomizerCandidates: ", FS_CandCount( cc ), " classes (", Runtime() - t, " ms)" );
    od;
    # then the whole of Stage 2, every Info line with the CPU time so far
    if IsBound( FS38_DiagFull ) and FS38_DiagFull then
        t := Runtime();
        SetInfoHandler( InfoFusionSystems, function( cls, lev, list )
            CallFuncList( say, Concatenation( [ "[", Int( ( Runtime() - t ) / 1000 ), " s] " ], list ) );
        end );
        cc := FS38_Stage2( S, Concatenation( "SmallGroup(6561,", String( id ), ")" ),
                  Concatenation( FS_Repo( "order38/logs/diag_slow_" ), String( id ), "_stage2.log" ), rec() );
        say( Length( cc.systems ), " systems (", Runtime() - t, " ms)" );
    fi;
    say( "DONE" );
    CloseStream( out );
end;
FS38_DiagSlow( FS38_DiagId );
