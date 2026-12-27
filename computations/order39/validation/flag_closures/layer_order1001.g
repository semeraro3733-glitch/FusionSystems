# where does FS39_FlagLift spend 3.3 s on r4c5.1001 (|P| = 729, |R| = 3^9)?
fam := FS39_ReadFamily( "r4c5", 0 );
S := PcGroupCode( fam[1001].code, 3^9 );
cheap := FS39_CheapPlain( S );
for c in cheap.cands do
    P := c.E;
    if IsAbelian( P ) or Size( Normalizer( S, P ) ) / Size( P ) <> 3 or Size( P ) <> 729 then continue; fi;
    outd := FS_OutData( P );
    if FS_LatticeFeasible( outd.Mbar, 3, 3 ) then continue; fi;
    FS39_LAYER_FLAGLIFT := false;
    t := Runtime(); pkg := FS38_LayerClosures( S, P ); Print( "#P package total ", Runtime() - t, " ms\n" );
    FS39_LAYER_FLAGLIFT := true; FS39_FLAG_DEBUG := true;
    ProfileOperationsAndMethods( true );
    t := Runtime(); fl := FS38_LayerClosures( S, P ); Print( "#P flaglift total ", Runtime() - t, " ms\n" );
    ProfileOperationsAndMethods( false );
    DisplayProfile();
    FS39_FLAG_DEBUG := false;
    break;
od;
QUIT;
