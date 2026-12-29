#############################################################################
##  bottom.g   the groups G with G/O_3( G ) = H0 = SL_2(3) (A_4), chief factors a times N, b times M, k times 1 in E = O_3( G ), that have a minimal normal
##             subgroup N_1 = N (or M) in E:  these are the groups that are needed in REDUCTION.md, 7.6, because V_0( R ) <> 1 is a central subgroup of E
##             and a sum of modules N and M.  G/N_1 belongs to the set ( a-1, b, k ) (or ( a, b-1, k )), so one extension step from this set is enough.
##
##  To be set before:  WORK (directory with the sets of sets.g), H0NAME ("SL23" or "A4"), ABK = [ a, b, k ], BOT ("N" or "M"), OUTF (output file, one code
##                     of G in each line), MODD, RESD (only the source groups with number mod MODD = RESD);  run in this directory
##  A group is written only if N_1 has the smallest key among the minimal normal subgroups of its type (the key is an invariant of G/N_1);
##  with BOT = "M" the groups that also have a minimal normal subgroup N in E are left out (run both, if a and b are not 0).
##
Read( "sets.g" );;
BOT_Run := function()
    local h, m, abk, n, s, l, i, G, X, o, cnt, kept, t;
    h := EXT_Setup( H0NAME ); m := First( h.mods, x -> x.name = BOT ); abk := ShallowCopy( ABK );
    if BOT = "N" then abk[1] := abk[1] - 1; else abk[2] := abk[2] - 1; fi;
    n := EXT_Order( h, abk[1], abk[2], abk[3] ); s := InputTextFile( EXT_File( h, abk[1], abk[2], abk[3] ) );
    l := Filtered( SplitString( ReadAll( s ), "\n" ), x -> Length( x ) > 0 ); CloseStream( s );
    o := OutputTextFile( OUTF, false ); SetPrintFormattingStatus( o, false ); cnt := 0; kept := 0; t := Runtime();
    for i in [ 1 .. Length( l ) ] do
        if i mod MODD <> RESD then continue; fi;
        G := PcGroupCode( Int( l[i] ), n );
        for X in EXT_All( h, G, m, true ) do
            cnt := cnt + 1; if not BOT_IsCanonical( h, X, BOT ) then continue; fi;
            kept := kept + 1; PrintTo( o, String( CodePcGroup( X ) ), "\n" );
        od;
        if i mod 20 = RESD then Print( "#I source ", i, " of ", Length( l ), ": extensions ", cnt, ", kept ", kept, ", time ", Runtime() - t, "\n" ); fi;
    od;
    CloseStream( o ); Print( "BOTTOM ", H0NAME, " ", ABK, " ", BOT, " (", RESD, " mod ", MODD, "): sources ", Length( l ), ", extensions ", cnt, ", kept ", kept, ", time ", Runtime() - t, "\n" );
end;;
BOT_IsCanonical := function( h, G, nm )
    local pc, d, W0, l, k0;
    pc := Pcgs( G ); d := 3; if nm = "N" then d := 2; fi; W0 := Subgroup( G, pc{[ Length( pc ) - d + 1 .. Length( pc ) ]} );
    l := EXT_MinNormal( h, G ); if nm = "M" and ForAny( l, x -> x[1] = "N" ) then return false; fi;      # found with BOT = "N"
    l := Filtered( l, x -> x[1] = nm ); if Length( l ) = 1 then return true; fi;
    k0 := EXT_Fp( h, G / W0 );
    return not ForAny( l, x -> x[2] <> W0 and EXT_Fp( h, G / x[2] ) < k0 );
end;;
BOT_Run(); Print( "CHUNKEND\n" );
QUIT;
