# test_wq3.g (14 December 2026, 17:12 UTC): FS39_WQ3_Subs of validation/q425_trivial_borel/wquot3.g in its check mode
# (each subgroup of N of order |B| containing T, as the package lists them, must be N-conjugate to exactly one of the
# representatives).  Groups N = SmallGroup(m, i) with a normal Sylow 3-subgroup T, m = 36, 72, 144 (all) and 288, 576
# (samples), every divisor d of |N/T| with a subgroup B >= T of order d|T|; in the pc representation and, for every
# third group, in a permutation representation (as the subgroups of the model of Out(P) in Stage 2).
#   run (in order39): gap -q -b -o 3g validation/wquot/test_wq3.g > validation/wquot/test_wq3.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
FS39_WQ3_CHECK := 10^9;
Read( FS39_Path( "validation/q425_trivial_borel/wquot3.g" ) );
Reset( GlobalMersenneTwister, 1 ); Reset( GlobalRandomSource, 1 );
ntests := 0; nreps := 0; t0 := Runtime();
Test1 := function( N, T, B )
    local r;
    r := FS39_WQ3_Subs( N, T, B );
    ntests := ntests + 1; nreps := nreps + Length( r );
end;
for m in [ 36, 72, 144, 288, 576 ] do
    ids := [ 1 .. NrSmallGroups( m ) ];
    if m >= 288 then ids := Set( List( [ 1 .. 40 ], k -> Random( ids ) ) ); fi;
    for i in ids do
        N := SmallGroup( m, i );
        T := SylowSubgroup( N, 3 );
        if not IsNormal( N, T ) then continue; fi;
        cl := List( ConjugacyClassesSubgroups( N ), Representative );
        for d in DivisorsInt( m / Size( T ) ) do
            Bs := Filtered( cl, U -> Size( U ) = d * Size( T ) and IsSubset( U, T ) );
            if Bs = [] then continue; fi;
            B := Bs[1];
            Test1( N, T, B );
            if i mod 3 = 0 then
                iso := IsomorphismPermGroup( N );
                Test1( Image( iso ), Image( iso, T ), Image( iso, B ) );
            fi;
        od;
    od;
    Print( "#T order ", m, ": ", ntests, " tests so far, ", nreps, " representatives, ", FS39_WQ3_STATS.all,
           " subgroups in the package's lists, stats ", FS39_WQ3_STATS, " (", Runtime() - t0, " ms)\n" );
od;
Print( "#T all checks passed (an Error otherwise): ", ntests, " tests\n" );
Print( "#DONE\n" );
QUIT;
