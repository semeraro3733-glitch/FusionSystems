#############################################################################
##  run_items.g   both filters (V5_Test, then NX_Test; REDUCTION.md, Section 8) on items ( S, W ) of the main list
##
##  To be set before:  GENDIR, NN, OUT, JOBS (see items.g).  Output lines:
##    D;<type>;<D>;<from>-<to>;<items>;<only E>;<V_0 invariant>;<characteristic subgroup>;<left after filter 1>;<only E>;<(R6')>;<(R5)>;<left after
##       filter 2>;<of these: left also without the small non-normal candidates>;<ms filter 1>;<ms filter 2>;<type (b)>;<ms type (b)>
##    P;<type>;<D>;<item>;<reject, survive or typeb>;<reason>;<t1>;<candidates>;<ms filter 1>;<ms filter 2>[;<code of S>;<exponents of generators of W>]
##       t1: for a rejected item "T1" if a candidate was removed by rule (T1''); for a survivor the reason for which it would be rejected without the
##       small non-normal candidates, or "-"
##    T;<type>;<D>;<from>-<to>;<numbers>   the items rejected by filter 1 for which rule (T1'') removed a candidate
##  "typeb": S may have a small member P of E* with W not in P (Lemma V (b)); then the filters say nothing, and S goes on.
##
Read( Concatenation( GENDIR, "/items.g" ) );;
RI_Keys := [ "n", "onlyE", "inv", "char", "open", "onlyE2", "r6", "r5", "left", "left1", "ms1", "ms2", "typeb", "msb" ];;
RI_New := function() local c, k; c := rec( t1 := [] ); for k in RI_Keys do c.( k ) := 0; od; return c; end;;
RI_One := function( c, name, i, S, W )
    local t, r, t1, line, b, tail, n1;
    t := Runtime(); n1 := V5_Count.t1; r := V5_Test( S, W ); t1 := Runtime() - t; c.n := c.n + 1; c.ms1 := c.ms1 + t1; name := Concatenation( name, ";", String( i ) );
    tail := function() return Concatenation( ";", String( CodePcGroup( S ) ), ";", RI_Str( List( GeneratorsOfGroup( W ), g -> ExponentsOfPcElement( Pcgs( S ), g ) ) ) ); end;
    if Sum( V5_Blocks( V5_Last.S, V5_Last.W ) ) = 1 then
        t := Runtime(); b := SM_TypeB( V5_Last.S, V5_Last.W, V5_Last.E, V5_Last.k0, V5_Last.n ); t := Runtime() - t; c.msb := c.msb + t;
        if Length( b ) > 0 then
            c.typeb := c.typeb + 1;
            RI_Line( OUT, Concatenation( "P;", name, ";typeb;filter 1: ", r.status, ";-;", RI_Str( List( b, P -> LogInt( Size( P ), 3 ) ) ), ";", String( t1 ), ";", String( t ), tail() ) );
            return;
        fi;
    fi;
    if r.status = "reject" then
        if r.reason = "only E" then c.onlyE := c.onlyE + 1; elif r.reason = "V_0 invariant" then c.inv := c.inv + 1; else c.char := c.char + 1; fi;
        if V5_Count.t1 > n1 then Add( c.t1, i ); fi;
        return;
    fi;
    c.open := c.open + 1; t := Runtime(); n1 := NX_Count.t1c; r := NX_Test( S, W ); t := Runtime() - t; c.ms2 := c.ms2 + t;
    if r.status = "reject" then
        if NX_Count.t1c > n1 then r.t1 := "T1"; fi;
        if r.reason = "only E" then c.onlyE2 := c.onlyE2 + 1; elif r.reason{[1..5]} = "focal" then c.r6 := c.r6 + 1; else c.r5 := c.r5 + 1; fi;
    else c.left := c.left + 1; if r.t1 = "-" then c.left1 := c.left1 + 1; fi; fi;
    line := Concatenation( "P;", name, ";", r.status, ";", r.reason, ";", r.t1, ";", RI_Str( r.cands ), ";", String( t1 ), ";", String( t ) );
    if r.status = "survive" then line := Concatenation( line, tail() ); fi;
    RI_Line( OUT, line );
end;;
RI_End := function( c, name )
    if Length( c.t1 ) > 0 then RI_Line( OUT, Concatenation( "T;", name, ";", RI_Str( c.t1 ) ) ); fi;
    RI_Line( OUT, Concatenation( "D;", name, ";", JoinStringsWithSeparator( List( RI_Keys, k -> String( c.( k ) ) ), ";" ) ) );
end;;
RI_Run();
Print( "#C ", V5_Count, "\n#T ", V5_Time, "\n#C2 ", NX_Count, "\n#T2 ", NX_Time, "\nCHUNKEND\n" );
QUIT;
