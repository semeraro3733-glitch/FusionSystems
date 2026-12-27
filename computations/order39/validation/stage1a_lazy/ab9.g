# A/B of the two-pass Stage 1a (scripts/stage1a_lazy.g, with the candidate cache of scripts/stage1a_cache.g, chain
# cache off) for the family p9: FS39_Run9UnitB of validation/c3gen/stage9b.g on the lines AB_FIRST .. AB_LAST of the
# residual file AB_R, with AB_V = "plain" (as run9s.sh) or "lazycc"; outputs AB_OUT.txt, AB_OUT_codes.txt,
# AB_OUT_pre1b.txt.  Run in the context of scripts/stage1b2_batch.g after validation/c3gen/stage9.g and stage9b.g.
if AB_V = "lazycc" then
    FS39_CHAIN_CACHE := false;
    Read( FS39_Path( "scripts/stage1a_cache.g" ) );
    Read( FS39_Path( "scripts/stage1a_lazy.g" ) );
fi;
SizeScreen( [ 4096, 24 ] );
AB_T0 := Runtime();
FS39_Run9UnitB( AB_R, AB_FIRST, AB_LAST, Concatenation( AB_OUT, ".txt" ), Concatenation( AB_OUT, "_codes.txt" ),
                Concatenation( AB_OUT, "_pre1b.txt" ), AB_OFF );
FS39_AppendLine( Concatenation( AB_OUT, ".txt" ), Concatenation( "# ", AB_V, ": total ms ", String( Runtime() - AB_T0 ) ) );
if IsBound( FS39_LZ_Counts ) then
    FS39_AppendLine( Concatenation( AB_OUT, ".txt" ), Concatenation( "# LZ ", String( FS39_LZ_Counts ) ) );
fi;
QUIT;
