# (29 November 2026) Check of FS39_FLAG_DEDUP_ORIGIN (scripts/flag_closures.g.new): the t-closures of FS39_FlagClosures with the
# conjugates removed among all lifts (off) and among the lifts of each closure of the image (on), compared up to
# conjugacy under C_{Out(P)}(t).  Adapted from maxbytes_check.g, whose header follows.
# Check of the memory bound of the class search in the lift by elements (scripts/flag_closures.g,
# FS39_FLAG_CLASS_MAXBYTES, 29 November 2026): for every Stage 1a candidate P on which
# FS39_FlagClosures is used, the t-closures with the one breadth-first class of t
# (FS39_FLAG_CLASS_MAXBYTES := 10^12, as before for these candidates) and with the bound 1 byte, which
# sends every R-conjugacy test to the pc image of <R, t>, both with FS39_FLAG_CONJ := true and
# FS39_FLAG_CONJ_MINCOSETS := 0, compared up to conjugacy under C_{Out(P)}(t).  (Adapted from
# oneclass_check.g: "per t_j" there is "one class" here, "one class" there is "pc image" here.)
FS39C := rec( groups := 0, cands := 0, same := 0, different := 0, fail := 0, tcos := 0, tel := 0 );
FS39C_Group := function( lab )
    local parts, fam, idx;
    parts := SplitString( lab, "." );
    fam := parts[1]; idx := Int( parts[2] );
    if fam = "pc2fibre" then return FS39_Group( "pc2fibre", 0, idx ); fi;
    return FS39_Group( Int( fam{[ 2 ]} ), Int( fam{[ 4 ]} ), idx );
end;
FS39C_Check := function( lab, S )
    local cheap, c, P, outd, Mbar, h, T, Tbar, tb, r, t, cos, el, C, ok, cosc, elc;
    cheap := FS39_CheapPlain( S );
    FS39C.groups := FS39C.groups + 1;
    if not IsBound( cheap.cands ) then Print( "#C ", lab, ": no candidates\n" ); return; fi;
    for c in cheap.cands do
        P := c.E;
        if IsAbelian( P ) or Size( Normalizer( S, P ) ) / Size( P ) <> 3 then continue; fi;
        outd := FS_OutData( P ); Mbar := outd.Mbar;
        if FS_LatticeFeasible( Mbar, 3, 3 ) then continue; fi;
        h := FS_AutHandle( P );
        T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) ); Tbar := Image( outd.q, T );
        if Size( Tbar ) <> 3 then continue; fi;
        if FS38_LayerClosures( S, P ) <> fail then continue; fi;
        tb := First( GeneratorsOfGroup( Tbar ), g -> not IsOne( g ) );
        FS39C.cands := FS39C.cands + 1;
        FS39_FLAG_CONJ := true; FS39_FLAG_ONECLASS := true; FS39_FLAG_CLASS_MAXBYTES := 10^12;
        FS39_FLAG_DEDUP_ORIGIN := false;
        t := Runtime(); cos := FS39_FlagClosures( S, P ); t := Runtime() - t; FS39C.tcos := FS39C.tcos + t;
        FS39_FLAG_DEDUP_ORIGIN := true;
        r := Runtime(); el := FS39_FlagClosures( S, P ); r := Runtime() - r; FS39C.tel := FS39C.tel + r;
        FS39_FLAG_CLASS_MAXBYTES := 10^9;
        if cos = fail or el = fail then
            FS39C.fail := FS39C.fail + 1; Print( "#C ", lab, " |P| = ", Size( P ), ": fail (cosets ", cos = fail, ", elements ", el = fail, ")\n" ); continue;
        fi;
        cosc := List( cos.closures, K -> Image( outd.q, K ) );
        elc := List( el.closures, K -> Image( outd.q, K ) );
        C := Centralizer( Mbar, tb );
        ok := Length( cosc ) = Length( elc )
              and ForAll( cosc, K -> ForAny( elc, L -> Size( L ) = Size( K ) and RepresentativeAction( C, K, L ) <> fail ) )
              and ForAll( elc, L -> ForAny( cosc, K -> Size( L ) = Size( K ) and RepresentativeAction( C, K, L ) <> fail ) );
        if ok then FS39C.same := FS39C.same + 1; else FS39C.different := FS39C.different + 1; fi;
        Print( "#C ", lab, " |P| = ", Size( P ), ", |Out(P)| = ", Size( Mbar ), ": all lifts ", List( cosc, Size ), " (", t, " ms), per origin ",
               List( elc, Size ), " (", r, " ms): ", ok, "\n" );
    od;
end;
SetInfoLevel( InfoFusionSystems, 1 );
FS39_FLAG_CONJ_MINCOSETS := 0;
# an entry of FS39C_GROUPS is a label of a family held here, or [ label, code ]
for lab in FS39C_GROUPS do
    if IsString( lab ) then FS39C_Check( lab, FS39C_Group( lab ) );
    else FS39C_Check( lab[1], PcGroupCode( lab[2], 3^9 ) ); fi;
    Print( "#S ", FS39C, "\n" );
od;
Print( "#S final ", FS39C, "\n" );
QUIT;
