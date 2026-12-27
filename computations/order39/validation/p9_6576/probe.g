# Probe of the family p9, parent 2187#6576 (helper A's units 138-142, 13 December 2026): Stage 2 of these groups
# spends most of its time on Out(P) of a candidate of order 3^7 that ends with no automizer candidate.  For the
# lines LNS of res9x_2187_6576.txt: the Stage 1a candidates, then the Stage 2 setup as in FS39_Stage2 with info level 2.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
PORD := 2187; PID := 6576;
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
if not IsBound( LNS ) then LNS := [ 1 ]; fi;
PB_lines := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_6576.txt" ) ), "\n" );
PB_Group := function( ln )
    local w, P;
    w := SplitString( PB_lines[ln], " " );
    P := List( [ 1 .. m ], i -> [ IntChar( w[2][2*i-1] ) - 48, IntChar( w[2][2*i] ) - 48 ] ) * one;
    return PcGroupCode( CodePcGroup( MakeS9( P ) ), 3^9 );
end;
for PB_ln in LNS do
    S := PB_Group( PB_ln );
    t0 := Runtime();
    cheap := FS38_Cheap( S );
    Print( "# line ", PB_ln, ": Stage 1a ", cheap.status, " (", Runtime() - t0, " ms), candidates of orders ", List( cheap.cands, c -> Size( c.E ) ), "\n" );
    for c in cheap.cands do
        Print( "#   |E| = ", Size( c.E ), ", normal ", IsNormal( S, c.E ), ", |N_S(E):E| = ", Index( Normalizer( S, c.E ), c.E ),
               ", |Z(E)| = ", Size( Centre( c.E ) ), ", |Phi(E)| = ", Size( FrattiniSubgroup( c.E ) ), ", exp ", Exponent( c.E ),
               ", class ", NilpotencyClassOfGroup( c.E ), ", abelian invariants ", AbelianInvariants( c.E ), "\n" );
    od;
    PB_rej := false;
    for PB_f in [ FS39_Pattern32Filter, FS39_E34Filter, FS39_PClass2Filter ] do
        if PB_rej then break; fi;
        pf := PB_f( S, cheap );
        if pf <> fail then
            Print( "# ", pf.log, "\n" );
            if pf.status = "reject" then PB_rej := true; else cheap := pf.cheap; fi;
        fi;
    od;
    if PB_rej then Print( "# line ", PB_ln, ": rejected by the prefilters\n" ); continue; fi;
    Print( "# line ", PB_ln, ": candidates left ", List( cheap.cands, c -> Size( c.E ) ), "\n" );
    SetInfoLevel( InfoFusionSystems, 2 );
    t0 := Runtime();
    opts := rec( protoCandidates := List( cheap.cands, c -> c.E ), candidates := FS39_Stage2Candidates );
    Reset( GlobalMersenneTwister, FS39_SEED ); Reset( GlobalRandomSource, FS39_SEED );
    FS39_PECRecord := []; FS39_ProtoRecord := fail; FS39_ProtoRecords := [];
    d9 := FS_AllFusionSystemsSetup( S, opts );
    Print( "# line ", PB_ln, ": setup ", Runtime() - t0, " ms; ", Length( d9.borels ), " Borel subgroups; classes ",
           List( d9.proto.autreps, Size ), "; candidates per class ", List( d9.classcands, FS_CandCount ), "\n" );
    SetInfoLevel( InfoFusionSystems, 0 );
od;
QUIT;
