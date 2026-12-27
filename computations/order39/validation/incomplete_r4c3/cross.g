# cross-check: for candidates excluded by FS39_Transvection32SectionExcluded, the old enumeration must give no automizer candidate
# (uses FS39_Transvection32SectionExcluded of scripts/transvection.g; the old enumeration: FS39_USE_TRANSV32S := false)
FS39_USE_TRANSV32S := false;
Read( FS39_Path( "validation/incomplete_r4c3/valid_lib.g" ) );
SetInfoLevel( InfoFusionSystems, 0 );
for lab in [ "r6c3.52310", "known.6" ] do
    S := FS39_GroupOfLabel( lab );
    cheap := FS38_Cheap( S );
    k := 0;
    for c in cheap.cands do
        if not FS39_Transvection32SectionExcluded( S, c.E ) then continue; fi;
        k := k + 1;
        if k > 8 then break; fi;
        FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
        t := Runtime();
        r := ProtoEssentialAutomizerCandidates( S, c.E, rec( candidates := FS39_Stage2Candidates ) );
        if IsRecord( r ) then n := Concatenation( "closures ", String( Length( r.closures ) ), " extra ", String( Length( r.extra ) ) ); else n := Length( r ); fi;
        Print( lab, " cand ", k, ": |P| = 3^", LogInt( Size( c.E ), 3 ), " abelian ", IsAbelian( c.E ), " -> old enumeration: ", n,
               " incomplete ", FS_Diagnostics.incomplete, " (", Runtime() - t, " ms)\n" );
    od;
od;
QUIT;
