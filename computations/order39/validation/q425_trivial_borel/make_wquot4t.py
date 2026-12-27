# make_wquot4t.py (15 December 2026): writes wquot4t.g, the function of wquot4.g with Runtime() timers (diagnostic).
#   run (in order39): python3 -I validation/q425_trivial_borel/make_wquot4t.py
D = "validation/q425_trivial_borel/"
src = open(D + "wquot4.g").read()
start = src.index("FS39_WQ4_BorelCompatibleCandidates := function( arg )")
end = src.index("end;\n", src.index("    return res;\n", start)) + len("end;\n")
f = src[start:end]
def rep(f, old, new):
    assert f.count(old) == 1, (old, f.count(old))
    return f.replace(old, new)
f = rep(f, "FS39_WQ4_BorelCompatibleCandidates := function( arg )", "FS39_WQ4T_BorelCompatibleCandidates := function( arg )")
f = rep(f, "restr, Ykeys, Ybuckets, done, Res, cls, Y, key, pos, NY, inv, ninv, invB, wcs, c, NAc, NF;",
           "restr, Ykeys, Ybuckets, done, Res, cls, Y, key, pos, NY, inv, ninv, invB, wcs, c, NAc, NF, tt, tq, tm, ta, tk;")
f = rep(f, "        if maxenough then\n            if Size( NA ) <> Size( AutB ) then continue; fi;\n",
           "        ta := Runtime(); tm := rec( subs := 0, conj := 0, repact := 0, norm := 0, loop := 0, nconj := 0 );\n"
           "        if maxenough then\n            if Size( NA ) <> Size( AutB ) then continue; fi;\n")
f = rep(f, "            subs := FS39_WQ3_Subs( NA, T, AutB );\n",
           "            tt := Runtime(); subs := FS39_WQ3_Subs( NA, T, AutB ); tm.subs := tm.subs + Runtime() - tt;\n")
f = rep(f, "                if FS39_WQ2_Conj( h.closureNT, sw, AutB, p ) = false then continue; fi;\n                w := RepresentativeAction( W, sw, AutB );\n",
           "                if FS39_WQ4T_STEPS then Print( \"#T4 c \", Size( A ), \"\\n\" ); fi;\n"
           "                tt := Runtime(); tq := FS39_WQ2_Conj( h.closureNT, sw, AutB, p ); tm.conj := tm.conj + Runtime() - tt;\n"
           "                if tq = false then continue; fi;\n"
           "                if FS39_WQ4T_STEPS then Print( \"#T4 r\\n\" ); fi;\n"
           "                tt := Runtime(); w := RepresentativeAction( W, sw, AutB ); tm.repact := tm.repact + Runtime() - tt;\n")
f = rep(f, "            tr := RightTransversal( NW, Normalizer( NW, cand ) );\n",
           "            if FS39_WQ4T_STEPS then Print( \"#T4 n\\n\" ); fi;\n"
           "            tt := Runtime(); tr := RightTransversal( NW, Normalizer( NW, cand ) ); tm.norm := tm.norm + Runtime() - tt;\n")
head = "            for n in tr do\n                found := ConjugateSubgroup( cand, n );\n                # wquot4.g: N_found(T) = N_A(T)^(w n)"
f = rep(f, head, "            if FS39_WQ4T_STEPS then Print( \"#T4 l \", Length( tr ), \"\\n\" ); fi;\n"
                  "            tt := Runtime(); tm.nconj := tm.nconj + Length( tr );\n" + head)
tail = "                if FS_CoreCompatible( F0, P, found ) then Add( res, found ); fi;\n            od;\n        od;\n    od;\n    return res;\n"
f = rep(f, tail,
        "                if FS_CoreCompatible( F0, P, found ) then Add( res, found ); fi;\n            od;\n"
        "            tm.loop := tm.loop + Runtime() - tt;\n        od;\n"
        "        Info( InfoFusionSystems, 3, \"FS39_WQ4T: |A| = \", Size( A ), \": \", Runtime() - ta, \" ms (subgroups sw \", tm.subs,\n"
        "              \", exact test \", tm.conj, \", RepresentativeAction \", tm.repact, \", normalizer and transversal \", tm.norm,\n"
        "              \", \", tm.nconj, \" conjugates \", tm.loop, \")\" );\n"
        "        FS39_WQ4T_TOTAL.cands := FS39_WQ4T_TOTAL.cands + 1;\n"
        "        for tk in RecNames( tm ) do FS39_WQ4T_TOTAL.(tk) := FS39_WQ4T_TOTAL.(tk) + tm.(tk); od;\n"
        "    od;\n    return res;\n")
hdr = """#############################################################################
##
##  wquot4t.g  (15 December 2026)  diagnostic: wquot4.g with timers
##
##  The function of wquot4.g (FS39_WQ4_BorelCompatibleCandidates) with Runtime() timers around the steps of the
##  plain-list branch for each candidate A, written by make_wquot4t.py: the subgroups sw of N_A(T) (FS39_WQ3_Subs),
##  the exact W-conjugacy test (FS39_WQ2_Conj), RepresentativeAction( W, sw, Aut_B(P) ), Normalizer( N_W(Aut_B(P)),
##  A^w ) with its right transversal, and the loop over the conjugates.  One line per candidate at InfoFusionSystems
##  level 3 ("FS39_WQ4T: ..."), totals in FS39_WQ4T_TOTAL.  Nothing else changes: the statements of wquot4.g are
##  kept as they are; only the timers, the line and the totals are added.  With FS39_WQ4T_STEPS = true (set before
##  reading, or later), a line "#T4 c|r|n|l" before each exact test, RepresentativeAction, normalizer and loop,
##  so that a step that takes long can be seen while it runs (with time-stamped output).
##
##  Read after wquot4.g (it reads wquot4.g if that was not read), and before validation/borel_split/dbg_bcc.g.
##
#############################################################################

if not IsBound( FS39_WQ4_BorelCompatibleCandidates ) then
    Read( FS39_Path( "validation/q425_trivial_borel/wquot4.g" ) );
fi;
FS39_WQ4T_TOTAL := rec( cands := 0, subs := 0, conj := 0, repact := 0, norm := 0, loop := 0, nconj := 0 );
if not IsBound( FS39_WQ4T_STEPS ) then FS39_WQ4T_STEPS := false; fi;

"""
tail = """if not IsBound( FS39_WQ4T_Installed ) then
    FS39_WQ4T_Installed := true;
    MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
    FS_BorelCompatibleCandidates := FS39_WQ4T_BorelCompatibleCandidates;
    MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
fi;
Print( "#I wquot4t.g read: FS_BorelCompatibleCandidates of wquot4.g with timers (FS39_WQ4_CHECK = ", FS39_WQ4_CHECK, ")\\n" );
"""
open(D + "wquot4t.g", "w").write(hdr + f + tail)
