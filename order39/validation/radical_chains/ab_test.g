# A/B test of scripts/radical_chains.g (23 November 2026): Stage 1a (FS38_Cheap with the (R3a)
# wrapper, as in the units) on the first descendants of some parents, with the extra test switched
# on or off (FS39_USE_RADICAL_CHAINS, set before this file is read); one line per group:
#   <label>.<k>;<line of FS38_Line without the time>;<ms>
# Usage (both runs, then compare the lines without the last field):
#   gap ... scripts/stage1a.g scripts/unit1a.g scripts/radical_chains.g <settings> validation/radical_chains/ab_test.g
# with <settings> defining FS39_USE_RADICAL_CHAINS, FS39_AB_OUT and FS39_AB_PICKS
# ( [ rank, pclass, parent number, number of groups, label ] ).
PrintTo( FS39_AB_OUT, "" );
# a pick [ "q9302", a, b, step, label ] takes the groups a, a+step, .. <= b of data/groups/q9302.txt
for p in FS39_AB_PICKS do
    if IsString( p[1] ) then
        fam := FS39_ReadFamily( p[1], 0 );
        desc := List( [ p[2], p[2] + p[4] .. p[3] ], i -> PcGroupCode( fam[i].code, FS39_ORDER ) );
        p := [ 0, 0, 0, Length( desc ), p[5] ];
    else
        x := GRPS39_CLASS_MATRIX[ p[1] ][ p[2] ][ p[3] ];
        desc := FS39_ParentDescendants( x );
    fi;
    for k in [ 1 .. Minimum( p[4], Length( desc ) ) ] do
        t := Runtime();
        r := FS38_Cheap( desc[k] );
        t := Runtime() - t;
        FS39_AppendLine( FS39_AB_OUT, Concatenation( p[5], ".", String( k ), ";", FS38_Line( k, r ), ";", String( t ) ) );
    od;
od;
FS39_AppendLine( FS39_AB_OUT, Concatenation( "# FS39_RC_Counts ", String( FS39_RC_Counts ) ) );
QUIT;
