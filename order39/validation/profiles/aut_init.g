x := GRPS39_CLASS_MATRIX[4][4][17849];
desc := PqDescendants( SmallGroup( x[1], x[2] ) : StepSize := 9 - LogInt( x[1], 3 ) );
Ss := List( [ 1 .. 30 ], i -> Image( IsomorphismPcGroup( desc[i] ) ) );
orig := AutomorphismGroupPGroup;
sizes := rec();
for mode in [ "default", "Char" ] do
    MakeReadWriteGlobal( "AutomorphismGroupPGroup" );
    if mode = "default" then
        AutomorphismGroupPGroup := orig;
    else
        AutomorphismGroupPGroup := function( arg ) if Length( arg ) = 1 then return orig( arg[1], "Char" ); fi; return CallFuncList( orig, arg ); end;
    fi;
    MakeReadOnlyGlobal( "AutomorphismGroupPGroup" );
    FS38_ResetTimers();
    t := Runtime();
    res := List( Ss, S -> FS39_CheapPlain( S ) );
    t := Runtime() - t;
    sizes.( mode ) := List( res, r -> [ r.status, function() if IsBound( r.reason ) then return r.reason; fi; return List( r.cands, c -> c.autorder ); end() ] );
    Print( mode, ": ", Int( t / 30 ), " ms per group, aut timer ", Int( FS38_Timers.aut / 30 ), " ms per group\n" );
od;
Print( "same outcomes: ", sizes.default = sizes.Char, "\n" );
QUIT;
