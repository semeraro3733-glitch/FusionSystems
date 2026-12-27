# classroute_check.g (helper B, 25 December 2026): the t-closures of FS39_FlagClosures with FS39_FlagLift as in
# scripts/flag_closures.g and as in flaglift_class.g, where FS39_FLAG_CONJ_MINCOSETS = FS39_FLAG_CONJ_MAXC = 0 sends every
# lift through the class of t; compared up to conjugacy under C_Out(P)(t), for the groups of conj_run1.g.
#   run (in order39): gap -q -b -o 700m -l ";<gap root>" validation/flag_closures/classroute_check.g -c 'QUIT;'
# FS39CR_FILE: the file with the new FS39_FlagLift.
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SetInfoLevel( InfoFusionSystems, 0 );
if not IsBound( FS39CR_FILE ) then FS39CR_FILE := FS39_Path( "scripts/flaglift_class.g" ); fi;
FS39CR := rec( old := FS39_FlagLift, mincosets := FS39_FLAG_CONJ_MINCOSETS, maxc := FS39_FLAG_CONJ_MAXC, used := 0,
               groups := 0, cands := 0, branch := 0, same := 0, different := 0, failed := 0 );
Read( FS39CR_FILE );
FS39CR.new := FS39_FlagLift; FS39CR.rclass := FS39_RClass;
FS39_RClass := function( R, t ) FS39CR.used := FS39CR.used + 1; return FS39CR.rclass( R, t ); end;
Read( FS39_Path( "validation/flag_closures/conj_run1.g" ) );    # FS39C_GROUPS
for g in FS39C_GROUPS do
    if IsString( g ) then lab := g; w := SplitString( g, "." ); S := FS39_Group( Int( w[1]{[ 2 ]} ), Int( w[1]{[ 4 ]} ), Int( w[2] ) );
    else lab := g[1]; S := PcGroupCode( g[2], 3^9 ); fi;
    FS39CR.groups := FS39CR.groups + 1; cheap := FS39_CheapPlain( S );
    if not IsBound( cheap.cands ) then Print( "#C ", lab, ": no candidates\n" ); continue; fi;
    for c in cheap.cands do
        P := c.E;
        if IsAbelian( P ) or Size( Normalizer( S, P ) ) / Size( P ) <> 3 then continue; fi;
        FS39_FlagLift := FS39CR.old; FS39_FLAG_CONJ_MINCOSETS := FS39CR.mincosets; FS39_FLAG_CONJ_MAXC := FS39CR.maxc;
        a := FS39_FlagClosures( S, P );
        FS39_FlagLift := FS39CR.new; FS39_FLAG_CONJ_MINCOSETS := 0; FS39_FLAG_CONJ_MAXC := 0; u := FS39CR.used;
        b := FS39_FlagClosures( S, P ); u := FS39CR.used > u;
        if a = fail and b = fail then continue; fi;
        FS39CR.cands := FS39CR.cands + 1; if u then FS39CR.branch := FS39CR.branch + 1; fi;
        if a = fail or b = fail then FS39CR.failed := FS39CR.failed + 1; Print( "#C ", lab, ": one of the two failed\n" ); continue; fi;
        outd := FS_OutData( P ); ka := List( a.closures, K -> Image( outd.q, K ) ); kb := List( b.closures, K -> Image( outd.q, K ) );
        t := First( GeneratorsOfGroup( First( ka, K -> Size( K ) = 3 ) ), x -> not IsOne( x ) ); Ct := Centralizer( outd.Mbar, t );
        ok := Length( ka ) = Length( kb )
              and ForAll( ka, K -> Number( kb, L -> Size( K ) = Size( L ) and RepresentativeAction( Ct, K, L ) <> fail ) = 1 );
        if ok then FS39CR.same := FS39CR.same + 1; else FS39CR.different := FS39CR.different + 1; fi;
        Print( "#C ", lab, " |P| = ", Size( P ), ", |Out(P)| = ", Size( outd.Mbar ), ": as it is ", List( ka, Size ),
               ", through the class of t ", List( kb, Size ), " (branch used: ", u, "): same ", ok, "\n" );
    od;
od;
Print( "#C total: ", FS39CR.groups, " groups, ", FS39CR.cands, " candidates, branch used for ", FS39CR.branch, "; same ", FS39CR.same,
       ", different ", FS39CR.different, ", failed ", FS39CR.failed, "\n" );
