Read( FS39_AUTCANDS_FUNCS );
out := FS39_PROF_OUT5; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[4] ][ p[5] ][ p[2] ];
    desc := FS39_ParentDescendants( x );
    n := Minimum( p[3], Length( desc ) );
    nrad := 0; total := 0; ta := 0; catches := [ 0, 0, 0, 0 ]; times := [ 0, 0, 0, 0 ]; bad := 0; staged := 0; tstaged := 0;
    for i in [ 1 .. n ] do
        for r in FS39_CollectAutCands( desc[i] ) do
            total := total + 1;
            t := Runtime(); o := FS39_AutOutcome( r ); ta := ta + Runtime() - t;
            if o = "radical" then nrad := nrad + 1; fi;
            for v in [ 1 .. 3 ] do
                t := Runtime(); c := FS39_ChainsReject( r.N, r.E, FS39_VariantList( r.E, r.chars, v ) ); times[v] := times[v] + Runtime() - t;
                if c then catches[v] := catches[v] + 1; if o in [ "kept", "soluble" ] then bad := bad + 1; fi; fi;
            od;
            # staged: variant 2, then variant 3 only if 2 fails
            t := Runtime();
            c := FS39_ChainsReject( r.N, r.E, FS39_VariantList( r.E, r.chars, 2 ) );
            if not c then c := FS39_ChainsReject( r.N, r.E, FS39_VariantList( r.E, r.chars, 3 ) ); fi;
            tstaged := tstaged + Runtime() - t;
            if c then staged := staged + 1; fi;
        od;
    od;
    AppendTo( out, p[6], " parent ", p[2], ": ", n, " groups, ", total, " candidates at the Aut step (", nrad, " radical rejections), aut+radical ", ta, " ms\n",
              "   V1 (Omega, Agemo, Z(E/K), no closure): ", catches[1], " caught, ", times[1], " ms\n",
              "   V2 (V1 closed once): ", catches[2], " caught, ", times[2], " ms\n",
              "   V3 (V2 with Omega(E)): ", catches[3], " caught, ", times[3], " ms\n",
              "   staged V2 then V3: ", staged, " caught, ", tstaged, " ms;  caught but kept (must be 0): ", bad, "\n" );
od;
QUIT;
