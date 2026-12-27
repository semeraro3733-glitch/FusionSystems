# RepresentativeAction( G, H1, H2 ) for permutation groups G, H1, H2 with H1, H2 not necessarily inside G (the case
# used by scripts/c9e5_orbits.g): compare with a brute-force search over the elements of G.  G and H1 run over
# representatives of the classes of subgroups of Sym(6) (H1 conjugated by a random element of Sym(6)); H2 is H1^g
# for a random g in G (conjugate) or in Sym(6) (often not G-conjugate).
#   run (from order39/): gap -q -b -o 2g validation/p9_29515/conjtest_sym6.g > validation/p9_29515/conjtest_sym6.out  (14 December 2026, 11:10 UTC: "#T 3000 tests (2054 conjugate, 2938 with H1 not in G), 0 bad")
Reset( GlobalMersenneTwister, 11 );
S6 := SymmetricGroup( 6 );
reps := List( ConjugacyClassesSubgroups( S6 ), Representative );
gs := Filtered( reps, x -> Size( x ) > 1 and Size( x ) < 720 );
bad := 0; n := 0; nconj := 0; nout := 0;
for trial in [ 1 .. 3000 ] do
    G := Random( gs )^Random( S6 );
    H1 := Random( gs )^Random( S6 );
    if Random( [ 1, 2 ] ) = 1 then H2 := H1^Random( G ); else H2 := H1^Random( S6 ); fi;
    if not IsSubset( G, H1 ) then nout := nout + 1; fi;
    r1 := RepresentativeAction( G, H1, H2 );
    r2 := First( AsList( G ), g -> H1^g = H2 );
    n := n + 1;
    if r2 <> fail then nconj := nconj + 1; fi;
    if ( r1 <> fail ) <> ( r2 <> fail ) or ( r1 <> fail and ( not r1 in G or H1^r1 <> H2 ) ) then
        bad := bad + 1; Print( "BAD ", trial, " ", Size( G ), " ", Size( H1 ), "\n" );
    fi;
od;
Print( "#T ", n, " tests (", nconj, " conjugate, ", nout, " with H1 not in G), ", bad, " bad\n" );
QUIT;
