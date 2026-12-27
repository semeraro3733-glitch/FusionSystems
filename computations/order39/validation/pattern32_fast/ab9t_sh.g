# validation/stage1a_lazy/ab9t.g without its QUIT, then the totals of shadow.g (its InstallAtExit does not run at QUIT)
# A/B of Stage 1a for the family p9 with and without Aut(E) carried over (scripts/stage1a_lazy.g, FS39_LZ_TRANSPORT;
# README.md, "Aut(E) carried over"): FS39_Run9UnitB of validation/c3gen/stage9b.g on the lines AB_FIRST .. AB_LAST of
# the residual file AB_R, with AB_V = "lazycc" (two passes, no transport: FS39_LZ_TRANSPORT := false) or "lazyt" (the
# file AB_LZFILE, by default scripts/stage1a_lazy.g, with the transport; AB_TV = true compares each Aut(E) carried over
# with autpgrp, FS39_LZ_TVERIFY); outputs AB_OUT.txt, AB_OUT_codes.txt, AB_OUT_pre1b.txt.  Run in the context of
# scripts/stage1b2_batch.g after validation/c3gen/stage9.g and stage9b.g.  (The runs of 9 December 2026 used the file
# before its installation, which differs from scripts/stage1a_lazy.g only in comments, and a lazycc that read the file
# of 10:40 UTC without the transport.)
if not IsBound( AB_LZFILE ) then AB_LZFILE := FS39_Path( "scripts/stage1a_lazy.g" ); fi;
if not IsBound( AB_TV ) then AB_TV := false; fi;
if AB_V = "lazyt" then
    FS39_CHAIN_CACHE := false; FS39_LZ_TVERIFY := AB_TV; FS39_LZ_TRANSPORT := true;
    Read( FS39_Path( "scripts/stage1a_cache.g" ) );
    Read( AB_LZFILE );
elif AB_V = "lazycc" then
    FS39_CHAIN_CACHE := false; FS39_LZ_TRANSPORT := false;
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
SH_Totals();
QUIT;
