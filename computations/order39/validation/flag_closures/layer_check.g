# Check of FS39_LAYER_FLAGLIFT (order38/scripts/layer_closures.g, 24 November 2026): for every Stage 1a
# candidate P (non-abelian, |N_S(P):P| = 3) on which FS38_LayerClosures succeeds, its t-closures with the
# lift of the package (FS_LiftClosures, FS39_LAYER_FLAGLIFT := false) and with FS39_FlagLift (the lift
# by elements with one class, FS39_LAYER_FLAGLIFT := true), compared up to conjugacy under C_{Out(P)}(t).
FS39L := rec( groups := 0, cands := 0, same := 0, different := 0, tpkg := 0, tflag := 0 );
FS39L_Check := function( lab, S )
    local cheap, c, P, outd, Mbar, h, T, Tbar, tb, t, r, pkg, fl, C, ok, pkgc, flc;
    cheap := FS39_CheapPlain( S );
    FS39L.groups := FS39L.groups + 1;
    if not IsBound( cheap.cands ) then Print( "#L ", lab, ": no candidates\n" ); return; fi;
    for c in cheap.cands do
        P := c.E;
        if IsAbelian( P ) or Size( Normalizer( S, P ) ) / Size( P ) <> 3 then continue; fi;
        outd := FS_OutData( P ); Mbar := outd.Mbar;
        if FS_LatticeFeasible( Mbar, 3, 3 ) then continue; fi;
        h := FS_AutHandle( P );
        T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) ); Tbar := Image( outd.q, T );
        if Size( Tbar ) <> 3 then continue; fi;
        tb := First( GeneratorsOfGroup( Tbar ), g -> not IsOne( g ) );
        FS39_LAYER_FLAGLIFT := true;
        r := Runtime(); fl := FS38_LayerClosures( S, P ); r := Runtime() - r;
        if fl = fail then continue; fi;
        FS39_LAYER_FLAGLIFT := false;
        t := Runtime(); pkg := FS38_LayerClosures( S, P ); t := Runtime() - t;
        FS39L.cands := FS39L.cands + 1; FS39L.tpkg := FS39L.tpkg + t; FS39L.tflag := FS39L.tflag + r;
        pkgc := List( pkg.closures, K -> Image( outd.q, K ) );
        flc := List( fl.closures, K -> Image( outd.q, K ) );
        C := Centralizer( Mbar, tb );
        ok := Length( pkgc ) = Length( flc )
              and ForAll( pkgc, K -> ForAny( flc, L -> Size( L ) = Size( K ) and RepresentativeAction( C, K, L ) <> fail ) )
              and ForAll( flc, L -> ForAny( pkgc, K -> Size( L ) = Size( K ) and RepresentativeAction( C, K, L ) <> fail ) );
        if ok then FS39L.same := FS39L.same + 1; else FS39L.different := FS39L.different + 1; fi;
        Print( "#L ", lab, " |P| = ", Size( P ), ", |Out(P)| = ", Size( Mbar ), ": package lift ", List( pkgc, Size ), " (", t, " ms), FS39_FlagLift ",
               List( flc, Size ), " (", r, " ms): ", ok, "\n" );
    od;
end;
SetInfoLevel( InfoFusionSystems, 1 );
# an entry of FS39L_GROUPS is a label of a family held here, or [ label, code ]
for lab in FS39L_GROUPS do
    if IsString( lab ) then
        fam := FS39_ReadFamily( SplitString( lab, "." )[1], 0 );
        FS39L_Check( lab, PcGroupCode( fam[ Int( SplitString( lab, "." )[2] ) ].code, 3^9 ) );
    else
        FS39L_Check( lab[1], PcGroupCode( lab[2], 3^9 ) );
    fi;
    Print( "#S ", FS39L, "\n" );
od;
Print( "#S final ", FS39L, "\n" );
QUIT;
