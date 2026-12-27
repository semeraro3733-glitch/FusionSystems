# make_wquot5.py (15 December 2026): writes wquot5.g and wquot5t.g.
#   wquot5.g:  the function of wquot4.g with its three calls RepresentativeAction( W, X, Y ) replaced by
#              FS39_WQ5_Conjugator( h.closureNT, X, Y, p ), which builds the conjugating element through the soluble
#              quotient W -> W/O_p(W) (the lemma of wquot.g, made constructive) and checks it.
#   wquot5t.g: the same change in the timed function of wquot4t.g (diagnostic).
#   run (in order39): python3 -I validation/q425_trivial_borel/make_wquot5.py
D = "validation/q425_trivial_borel/"

def func(src, name):
    start = src.index(name + " := function( arg )")
    end = src.index("end;\n", src.index("    return res;\n", start)) + len("end;\n")
    return src[start:end]

def rep(f, old, new, count=1):
    assert f.count(old) == count, (old, f.count(old))
    return f.replace(old, new)

def conj_calls(f):
    f = rep(f, "w := RepresentativeAction( W, NA, Y );", "w := FS39_WQ5_Conjugator( h.closureNT, NA, Y, p );")
    f = rep(f, "wcs[ c.c ] := RepresentativeAction( W, c.reg.reps[ c.c ], AutB );",
               "wcs[ c.c ] := FS39_WQ5_Conjugator( h.closureNT, c.reg.reps[ c.c ], AutB, p );")
    f = rep(f, "w := RepresentativeAction( W, sw, AutB );", "w := FS39_WQ5_Conjugator( h.closureNT, sw, AutB, p );")
    assert "RepresentativeAction(" not in f
    return f

install = """if not IsBound( FS39_{N}_Installed ) then
    FS39_{N}_Installed := true;
    MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
    FS_BorelCompatibleCandidates := FS39_{N}_BorelCompatibleCandidates;
    MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
fi;
"""

# --- wquot5.g
f5 = func(open(D + "wquot4.g").read(), "FS39_WQ4_BorelCompatibleCandidates")
f5 = rep(f5, "FS39_WQ4_BorelCompatibleCandidates := function( arg )", "FS39_WQ5_BorelCompatibleCandidates := function( arg )")
f5 = conj_calls(f5)
hdr5 = """#############################################################################
##
##  wquot5.g  (15 December 2026, 01:40 UTC)
##
##  wquot4.g with one more change in FS_BorelCompatibleCandidates: the three calls RepresentativeAction( W, X, Y )
##  (X = N_A(T) and Y a subgroup of a restriction group; X a class representative of N_A(T) and Y = Aut_B(P) in the
##  maxenough case; X = sw <= N_A(T) and Y = Aut_B(P) otherwise) are replaced by FS39_WQ5_Conjugator.  In all three
##  T = Aut_S(P) is a normal Sylow p-subgroup of X and of Y (or the function falls back to RepresentativeAction), and
##  W = N_M(T) is soluble here.  The conjugating element is then built as in the proof of the lemma of wquot.g:
##   * Q = O_p(W) in the pc group W^iso; H_X, H_Y Hall p'-subgroups of X, Y; a conjugating element bar(w) of their
##     images in W/Q (RepresentativeAction in the small pc group W/Q), or fail: then X and Y are not conjugate in W
##     (the lemma);
##   * w1 a preimage of bar(w); H_X^w1 and H_Y are complements of the normal p-subgroup Q of K = Q H_Y, so they are
##     conjugate by an element c of K (Schur-Zassenhaus), found by RepresentativeAction in the pc group K;
##   * w = (w1 c)^(iso^-1): H_X^w = H_Y and T^w = T, so X^w = T H_Y = Y.
##  Every element found is checked (X^w = Y, an Error otherwise), so a wrong element cannot pass.  The answer fail
##  is the one of the exact test of wquot.g.  With FS39_WQ5_CHECK = k > 0 (before reading), the first k calls also
##  run RepresentativeAction( W, X, Y ) and compare whether an element exists (an Error on a difference).
##
##  Why: p9.34830, Borel subgroup 19, second class of order 729 (|Aut_B(P)| = 18): for a candidate of order 2880 and
##  a subgroup sw of order 18 that the exact test found conjugate to Aut_B(P), RepresentativeAction( W, sw,
##  Aut_B(P) ) in the permutation group W (|W| = 3265173504) ran for minutes (the partition backtrack of
##  ConjugatorPermGroup), where the calls of the first class took 30 to 40 ms (validation/borel_split/notes.md).
##
##  The function is written by make_wquot5.py from the one of wquot4.g; only the three calls differ.
##  Read after scripts/stage2.g and scripts/stage2_wq.g (it reads wquot4.g if that was not read).
##
#############################################################################

if not IsBound( FS39_WQ4_BorelCompatibleCandidates ) then
    Read( FS39_Path( "validation/q425_trivial_borel/wquot4.g" ) );
fi;
if not IsBound( FS39_WQ5_CHECK ) then FS39_WQ5_CHECK := 0; fi;
FS39_WQ5_STATS := rec( calls := 0, pc := 0, notconj := 0, fallback := 0, checked := 0, ms := 0 );

# an element w of W = r.W with X^w = Y, or fail if X and Y are not conjugate in W (r = rec( T, W ) as in wquot.g)
FS39_WQ5_Conjugator := function( r, X, Y, p )
    local t, T, q, primes, HX, HY, a, b, wb, w1, Q, K, c, w, old;
    t := Runtime();
    FS39_WQ5_STATS.calls := FS39_WQ5_STATS.calls + 1;
    T := r.T;
    if Size( X ) <> Size( Y ) then return fail; fi;
    q := fail;
    if FS39_WQ_NormalSylow( T, X, p ) and FS39_WQ_NormalSylow( T, Y, p ) and IsSolvableGroup( X ) and IsSolvableGroup( Y ) then
        q := FS39_WQ_Quotient( r, p );
    fi;
    if q = fail then
        FS39_WQ5_STATS.fallback := FS39_WQ5_STATS.fallback + 1;
        return RepresentativeAction( r.W, X, Y );
    fi;
    primes := Filtered( PrimeDivisors( Size( X ) ), l -> l <> p );
    if Length( primes ) = 0 then
        # X = T = Y
        w := One( r.W );
    else
        HX := HallSubgroup( X, primes );
        HY := HallSubgroup( Y, primes );
        if HX = fail or HY = fail or Size( HX ) * Size( T ) <> Size( X ) or Size( HY ) * Size( T ) <> Size( Y ) then
            Error( "wquot5.g: no Hall p'-subgroup" );
        fi;
        HX := Image( q.iso, HX );
        HY := Image( q.iso, HY );
        a := Image( q.hom, HX );
        b := Image( q.hom, HY );
        wb := RepresentativeAction( q.Wbar, a, b );
        if wb = fail then
            FS39_WQ5_STATS.notconj := FS39_WQ5_STATS.notconj + 1;
            if FS39_WQ5_STATS.checked < FS39_WQ5_CHECK then
                FS39_WQ5_STATS.checked := FS39_WQ5_STATS.checked + 1;
                old := RepresentativeAction( r.W, X, Y );
                if old <> fail then Error( "wquot5.g: not conjugate in W/O_p(W), but conjugate in W" ); fi;
            fi;
            FS39_WQ5_STATS.ms := FS39_WQ5_STATS.ms + Runtime() - t;
            return fail;
        fi;
        w1 := PreImagesRepresentative( q.hom, wb );
        Q := KernelOfMultiplicativeGeneralMapping( q.hom );
        K := ClosureGroup( Q, HY );
        c := RepresentativeAction( K, ConjugateSubgroup( HX, w1 ), HY );
        if c = fail then Error( "wquot5.g: two complements of O_p(W) in K are not conjugate" ); fi;
        w := PreImagesRepresentative( q.iso, w1 * c );
    fi;
    if ConjugateSubgroup( X, w ) <> Y then Error( "wquot5.g: the element found does not conjugate X to Y" ); fi;
    FS39_WQ5_STATS.pc := FS39_WQ5_STATS.pc + 1;
    if FS39_WQ5_STATS.checked < FS39_WQ5_CHECK then
        FS39_WQ5_STATS.checked := FS39_WQ5_STATS.checked + 1;
        old := RepresentativeAction( r.W, X, Y );
        if old = fail then Error( "wquot5.g: conjugate by the element found, but RepresentativeAction says no" ); fi;
    fi;
    FS39_WQ5_STATS.ms := FS39_WQ5_STATS.ms + Runtime() - t;
    return w;
end;

"""
tail5 = install.replace("{N}", "WQ5") + """Print( "#I wquot5.g read: FS_BorelCompatibleCandidates with the conjugating elements from W/O_p(W) (FS39_WQ4_CHECK = ",
       FS39_WQ4_CHECK, ", FS39_WQ5_CHECK = ", FS39_WQ5_CHECK, ")\\n" );
"""
open(D + "wquot5.g", "w").write(hdr5 + f5 + tail5)

# --- wquot5t.g
f5t = func(open(D + "wquot4t.g").read(), "FS39_WQ4T_BorelCompatibleCandidates")
f5t = rep(f5t, "FS39_WQ4T_BorelCompatibleCandidates := function( arg )", "FS39_WQ5T_BorelCompatibleCandidates := function( arg )")
f5t = conj_calls(f5t)
f5t = f5t.replace("FS39_WQ4T_STEPS", "FS39_WQ5T_STEPS").replace("FS39_WQ4T_TOTAL", "FS39_WQ5T_TOTAL").replace('"#T4 ', '"#T5 ')
f5t = rep(f5t, '"FS39_WQ4T: |A| = "', '"FS39_WQ5T: |A| = "')
f5t = rep(f5t, '", RepresentativeAction ", tm.repact', '", conjugator ", tm.repact')
assert "WQ4T" not in f5t and "#T4" not in f5t
hdr5t = """#############################################################################
##
##  wquot5t.g  (15 December 2026, 01:40 UTC)  diagnostic: wquot5.g with timers
##
##  The timed function of wquot4t.g with the change of wquot5.g (the conjugating elements from W/O_p(W),
##  FS39_WQ5_Conjugator), written by make_wquot5.py: one line "FS39_WQ5T: ..." per candidate at InfoFusionSystems
##  level 3 (the time of FS39_WQ5_Conjugator in place of RepresentativeAction), totals in FS39_WQ5T_TOTAL, and with
##  FS39_WQ5T_STEPS = true the lines "#T5 c|r|n|l" before each exact test, conjugator, normalizer and loop.
##
##  Read after wquot5.g (it reads wquot5.g if that was not read), and before validation/borel_split/dbg_bcc.g.
##
#############################################################################

if not IsBound( FS39_WQ5_Conjugator ) then
    Read( FS39_Path( "validation/q425_trivial_borel/wquot5.g" ) );
fi;
FS39_WQ5T_TOTAL := rec( cands := 0, subs := 0, conj := 0, repact := 0, norm := 0, loop := 0, nconj := 0 );
if not IsBound( FS39_WQ5T_STEPS ) then FS39_WQ5T_STEPS := false; fi;

"""
tail5t = install.replace("{N}", "WQ5T") + """Print( "#I wquot5t.g read: FS_BorelCompatibleCandidates of wquot5.g with timers (FS39_WQ4_CHECK = ", FS39_WQ4_CHECK,
       ", FS39_WQ5_CHECK = ", FS39_WQ5_CHECK, ")\\n" );
"""
open(D + "wquot5t.g", "w").write(hdr5t + f5t + tail5t)
print("wrote wquot5.g and wquot5t.g")
