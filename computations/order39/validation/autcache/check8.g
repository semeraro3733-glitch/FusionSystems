# check of scripts/autcache.g (Aut(P) and Out(P) of 3^{1+2}_+ x 3^k transported, FS39_AUTCACHE := true) against the
# Stage 2 results with systems; a copy of validation/tuples_1.2.11/check.g (9 December 2026)
# usage (from order39): gap ... validation/autcache/check8.g, with V1211_OUT (directory) and
# V1211_FROM (first entry of V1211 to compute) optionally set before
Read( "scripts/stage1b2_batch.g" );
Read( "scripts/autcache.g" );
FS39_AUTCACHE := true;
FS_Options.tupleBound := 10^7;
SetInfoLevel( InfoFusionSystems, 1 );
if not IsBound( V1211_OUT ) then V1211_OUT := "validation/autcache/check8"; fi;
if not IsBound( V1211_FROM ) then V1211_FROM := 1; fi;
V1211 := [ [ 2, 8, 3 ], [ 3, 4, 124374 ], [ 3, 4, 116444 ], [ "known", 0, 3 ], [ 4, 5, 23638 ], [ 4, 5, 23620 ], [ 4, 4, 6981759 ], [ 4, 4, 6984357 ] ];
# the group: from the family list if it is there, else from the code in the header of data/systems/<label>.g
# (the family r3c4 was treated in units by the helpers and has no local list)
V1211Group := function( v )
    local fam, s, p, q, S, c, out, w;
    fam := FS39_ReadFamily( v[1], v[2] );
    if IsBound( fam[ v[3] ] ) then return FS39_Group( v[1], v[2], v[3] ); fi;
    s := StringFile( FS39_Path( "data/systems/", FS39_Label( v[1], v[2], v[3] ), ".g" ) );
    p := PositionSublist( s, "(code " );
    if p <> fail then
        q := Position( s, ')', p );
        c := Int( s{[ p + 6 .. q - 1 ]} );
    else
        # (9 December 2026) the systems files of r4c4 do not give the code: take it from the code files of the units
        # (lines idx;porder;pid;age;code)
        out := "";
        Process( DirectoryCurrent(), Filename( DirectoriesSystemPrograms(), "sh" ), InputTextNone(), OutputTextString( out, true ),
                 [ "-c", Concatenation( "grep -h '^", String( v[3] ), ";' data/stage1a/", FS39_FamilyName( v[1], v[2] ), "/u*_codes.txt | head -1" ) ] );
        w := SplitString( Chomp( out ), ";" );
        if Length( w ) <> 5 or Int( w[1] ) <> v[3] then Error( "no code found for ", FS39_Label( v[1], v[2], v[3] ) ); fi;
        c := Int( w[5] );
    fi;
    S := PcGroupCode( c, FS39_ORDER );
    FS39_PresetAut( FS39_FamilyName( v[1], v[2] ), v[3], S );
    return S;
end;
for v in V1211{[ V1211_FROM .. Length( V1211 ) ]} do
    label := FS39_Label( v[1], v[2], v[3] );
    S := V1211Group( v );
    FS_Options.borelListFile := fail;
    if IsExistingFile( FS39_Path( "data/borels/", label, ".g" ) ) then FS_Options.borelListFile := FS39_Path( "data/borels/", label, ".g" ); fi;
    res := FS39_Stage2( S, Concatenation( "the group ", label, " (check of autcache.g)" ), Concatenation( V1211_OUT, "/stage2_", label, ".log" ), Concatenation( V1211_OUT, "/stage2_", label, "_ckpt.txt" ) );
    FS39_AppendLine( Concatenation( V1211_OUT, "/results.txt" ), Concatenation( label, ";", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ) ) );
od;
FS39_AppendLine( Concatenation( V1211_OUT, "/results.txt" ), Concatenation( "# done; autcache hits ", String( FS39_AutCacheHits ), ", orders of the first subgroups ", String( List( FS39_AutCacheReps, r -> 3^r.n ) ) ) );
