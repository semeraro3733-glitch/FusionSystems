# A/B test of scripts/stage1a_shortcuts.g (24 November 2026): Stage 1a (FS38_Cheap with the (R3a)
# wrapper, as in the units) on the first descendants of some parents, with the shortcuts switched
# on or off (scripts/stage1a_shortcuts.g read or not); one line per group:
#   <label>.<k>;<line of FS38_Line without the time>;<ms>
# Usage (both runs, then compare the lines without the last field):
#   gap ... scripts/stage1a.g scripts/unit1a.g [scripts/stage1a_shortcuts.g] <settings> validation/stage1a_shortcuts/ab_test.g
# with <settings> defining FS39_AB_OUT and FS39_AB_PICKS
# ( [ rank, pclass, parent number, number of groups, label ] ).
PrintTo( FS39_AB_OUT, "" );
# a pick [ "q9302", a, b, step, label ] takes every step-th group (by position, from the first) among
# the groups with index in [ a .. b ] of the family file (data/groups/q9302.txt; for a family of
# survivors, the list of FS39_ReadFamily is indexed by the family index and has holes)
for p in FS39_AB_PICKS do
    if IsString( p[1] ) then
        fam := FS39_ReadFamily( p[1], 0 );
        ids := Filtered( [ p[2] .. Minimum( p[3], Length( fam ) ) ], i -> IsBound( fam[i] ) );
        ids := ids{ [ 1, 1 + p[4] .. 1 + p[4] * Int( ( Length( ids ) - 1 ) / p[4] ) ] };
        desc := List( ids, i -> PcGroupCode( fam[i].code, FS39_ORDER ) );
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
if IsBound( FS39_OC_Counts ) then FS39_AppendLine( FS39_AB_OUT, Concatenation( "# FS39_OC_Counts ", String( FS39_OC_Counts ), " FS38_CENTRIC_BY_FAITHFUL ", String( FS38_CENTRIC_BY_FAITHFUL ) ) ); fi;
if IsBound( FS39_KC_Counts ) then FS39_AppendLine( FS39_AB_OUT, Concatenation( "# FS39_KC_Counts ", String( FS39_KC_Counts ), " FS39_KERNEL_CM ", String( FS39_KERNEL_CM ) ) ); fi;
if IsBound( FS39_EO_Counts ) then FS39_AppendLine( FS39_AB_OUT, Concatenation( "# FS39_EO_Counts ", String( FS39_EO_Counts ), " FS39_EARLY_ORDER ", String( FS39_EARLY_ORDER ) ) ); fi;
if IsBound( FS39_KC ) then FS39_AppendLine( FS39_AB_OUT, Concatenation( "# FS39_KC (step check) ", String( FS39_KC ) ) ); fi;
QUIT;
