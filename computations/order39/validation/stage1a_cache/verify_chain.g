# Verification of scripts/stage1a_cache.g, item 2 (29 November 2026): Stage 1a with both caches on
# and FS39_EC_VERIFY := true, so that every decision taken from the stores of the chain cache is
# computed again without them and compared (FS39_EC_Check stops with an error on a difference).
#   gap ... scripts/stage1a.g scripts/unit1a.g scripts/stage1a_cache.g validation/stage1a_cache/verify_chain.g
FS39_CAND_CACHE := true; FS39_CHAIN_CACHE := true; FS39_EC_VERIFY := true;
out := "validation/stage1a_cache/verify_chain.txt";
PrintTo( out, "" );
for p in [ [ 4, 4, 1083, 80 ], [ 4, 4, 27277, 60 ], [ 3, 4, 100, 30 ], [ 3, 4, 2000, 30 ], [ 4, 4, 10, 30 ], [ 4, 4, 28972, 20 ] ] do
    desc := FS39_ParentDescendants( GRPS39_CLASS_MATRIX[ p[1] ][ p[2] ][ p[3] ] );
    c0 := ShallowCopy( FS39_EC_Counts );
    for k in [ 1 .. Minimum( p[4], Length( desc ) ) ] do
        r := FS38_Cheap( PcGroupCode( CodePcGroup( desc[k] ), FS39_ORDER ) );
    od;
    FS39_AppendLine( out, Concatenation( "r", String( p[1] ), "c", String( p[2] ), " parent ", String( p[3] ), ", ", String( Minimum( p[4], Length( desc ) ) ), " groups: ",
        "calls ", String( FS39_EC_Counts.calls - c0.calls ), ", hits1 ", String( FS39_EC_Counts.hits1 - c0.hits1 ), ", hits2 ", String( FS39_EC_Counts.hits2 - c0.hits2 ),
        ", rejected ", String( FS39_EC_Counts.rejected - c0.rejected ), ", verified ", String( FS39_EC_Counts.verified - c0.verified ), " (no difference)" ) );
od;
FS39_AppendLine( out, Concatenation( "# done: ", String( FS39_EC_Counts ), "; candidate cache ", String( FS39_CC_Counts ) ) );
QUIT;
