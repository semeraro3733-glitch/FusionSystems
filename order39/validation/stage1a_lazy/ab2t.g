# A/B of Stage 1a on q425 groups with and without Aut(E) carried over (scripts/stage1a_lazy.g, FS39_LZ_TRANSPORT;
# README.md, "Aut(E) carried over"), as ab2.g: AB_V = "plain" (Stage 1a of unit425b.g before 9 December 2026, 10:40
# UTC), "lazy" (scripts/stage1a_lazy.g), "lazycc" (scripts/stage1a_cache.g with the candidate cache only, then
# scripts/stage1a_lazy.g without the transport), "lazyt" (the file AB_LZFILE, by default scripts/stage1a_lazy.g, with
# the transport; AB_TV = true compares each Aut(E) carried over with autpgrp, FS39_LZ_TVERIFY).  The first AB_N
# groups of each unit in AB_UNITS that are not on the I.2-4 lists; output AB_OUT.  Run in the context of
# scripts/stage1b2_batch.g.  (The runs of 9 December 2026 used the file before its installation, which differs from
# scripts/stage1a_lazy.g only in comments, and a lazycc that read the file of 10:40 UTC without the transport.)
SizeScreen( [ 4096, 24 ] );
if not IsBound( AB_LZFILE ) then AB_LZFILE := FS39_Path( "scripts/stage1a_lazy.g" ); fi;
if not IsBound( AB_TV ) then AB_TV := false; fi;
if AB_V = "lazyt" then
    FS39_CHAIN_CACHE := false; FS39_LZ_TVERIFY := AB_TV; FS39_LZ_TRANSPORT := true;
    Read( FS39_Path( "scripts/stage1a_cache.g" ) );
    Read( AB_LZFILE );
elif AB_V = "lazycc" then
    FS39_CHAIN_CACHE := false; FS39_LZ_TRANSPORT := false;
    Read( FS39_Path( "scripts/stage1a_cache.g" ) );
elif AB_V = "lazy" then
    FS39_LZ_TRANSPORT := false;
fi;
if AB_V = "lazy" or AB_V = "lazycc" then
    Read( FS39_Path( "scripts/stage1a_lazy.g" ) );
fi;
Read( FS39_Path( "validation/r4c3_425/param425.g" ) );
skip := [];
for f in [ "validation/r4c3_425/i24/new0_idx.txt", "validation/r4c3_425/i24/new0b_idx.txt" ] do
    if IsReadableFile( FS39_Path( f ) ) then
        Append( skip, List( Filtered( SplitString( StringFile( FS39_Path( f ) ), "\n" ), l -> l <> "" ), Int ) );
    fi;
od;
skip := Set( skip );
PrintTo( AB_OUT, "" );
tall := 0; n := 0;
for u in AB_UNITS do
    lines := Filtered( SplitString( StringFile( FS39_Path( Concatenation( "work/q425/in/u", String( u ), ".txt" ) ) ), "\n" ), l -> l <> "" );
    k := 0;
    for l in lines do
        w := SplitString( l, " " );
        idx := Int( w[1] );
        if idx in skip then continue; fi;
        if k >= AB_N then break; fi;
        d := List( w[2], c -> IntChar( c ) - 48 );
        P := List( [ 0 .. 12 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
        S := PcGroupCode( CodePcGroup( MakeS425( P ) ), 3^9 );
        t := Runtime();
        res := FS38_Cheap( S );
        t := Runtime() - t; tall := tall + t;
        AppendTo( AB_OUT, FS38_Line( idx, res ), ";", t, "\n" );
        k := k + 1; n := n + 1;
    od;
od;
AppendTo( AB_OUT, "# ", AB_V, ": groups ", n, ", total ", tall, " ms\n" );
if IsBound( FS39_LZ_Counts ) then AppendTo( AB_OUT, "# LZ ", FS39_LZ_Counts, "\n" ); fi;
if IsBound( FS39_CC_Counts ) then AppendTo( AB_OUT, "# CC ", FS39_CC_Counts, "\n" ); fi;
QUIT;
