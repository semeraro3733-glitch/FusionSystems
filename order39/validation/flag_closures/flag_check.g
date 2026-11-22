# Check of scripts/flag_closures.g (22 November 2026): for groups whose Stage 2 printed
# "FS38_LayerClosures: the layer action is not faithful on Out(P)/O_3" and then finished with the
# package's FS_CyclicClosures, every Stage 1a candidate P (non-abelian, |N_S(P) : P| = 3, lattice
# infeasible) for which FS38_LayerClosures gives fail: the t-closures of FS39_FlagClosures against those
# of FS_CyclicClosures( Out(P), 3, t ), compared up to conjugacy under C_{Out(P)}(t).
Read( FS39_Path( "scripts/flag_closures.g" ) );
FS39F := rec( groups := 0, cands := 0, same := 0, different := 0, flagfail := 0, reffail := 0, tflag := 0, tref := 0 );
FS39F_Label := function( lab )
    local parts, fam, idx;
    parts := SplitString( lab, "." );
    fam := parts[1]; idx := Int( parts[2] );
    if fam = "pc2fibre" then return FS39_Group( "pc2fibre", 0, idx ); fi;
    return FS39_Group( Int( fam{[ 2 ]} ), Int( fam{[ 4 ]} ), idx );
end;
FS39F_Check := function( lab )
    local S, cheap, c, P, outd, h, Mbar, T, Tbar, tb, r, t, new, ref, C, ok, K, newc, ii;
    S := FS39F_Label( lab );
    cheap := FS38_Cheap( S );
    FS39F.groups := FS39F.groups + 1;
    if cheap.status <> "survive" then Print( "#F ", lab, ": Stage 1a rejects\n" ); return; fi;
    for c in cheap.cands do
        P := c.E;
        if IsAbelian( P ) or Size( Normalizer( S, P ) ) / Size( P ) <> 3 then continue; fi;
        outd := FS_OutData( P ); Mbar := outd.Mbar;
        if FS_LatticeFeasible( Mbar, 3, 3 ) then continue; fi;
        h := FS_AutHandle( P );
        T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) ); Tbar := Image( outd.q, T );
        if Size( Tbar ) <> 3 then continue; fi;
        r := FS38_LayerClosures( S, P );
        if r <> fail then continue; fi;
        tb := First( GeneratorsOfGroup( Tbar ), g -> not IsOne( g ) );
        FS39F.cands := FS39F.cands + 1;
        t := Runtime(); new := FS39_FlagClosures( S, P ); t := Runtime() - t; FS39F.tflag := FS39F.tflag + t;
        if new = fail then
            FS39F.flagfail := FS39F.flagfail + 1; Print( "#F ", lab, " |P| = ", Size( P ), ": FS39_FlagClosures gives fail\n" ); continue;
        fi;
        newc := List( new.closures, K -> Image( outd.q, K ) );
        ii := Runtime(); ref := FS_CyclicClosures( Mbar, 3, tb ); ii := Runtime() - ii; FS39F.tref := FS39F.tref + ii;
        if ref = fail then
            FS39F.reffail := FS39F.reffail + 1; Print( "#F ", lab, " |P| = ", Size( P ), ": FS_CyclicClosures gives fail\n" ); continue;
        fi;
        C := Centralizer( Mbar, tb );
        ok := Length( newc ) = Length( ref )
              and ForAll( newc, K -> ForAny( ref, L -> Size( L ) = Size( K ) and RepresentativeAction( C, K, L ) <> fail ) )
              and ForAll( ref, L -> ForAny( newc, K -> Size( L ) = Size( K ) and RepresentativeAction( C, K, L ) <> fail ) );
        if ok then FS39F.same := FS39F.same + 1; else FS39F.different := FS39F.different + 1; fi;
        Print( "#F ", lab, " |P| = ", Size( P ), ", |Out(P)| = ", Size( Mbar ), ": flag ", List( newc, Size ), " (", t, " ms), package ",
               List( ref, Size ), " (", ii, " ms): ", ok, "\n" );
    od;
end;
SetInfoLevel( InfoFusionSystems, 1 );
for lab in FS39F_GROUPS do
    FS39F_Check( lab );
    Print( "#S ", FS39F, "\n" );
od;
Print( "#S final ", FS39F, "\n" );
QUIT;
