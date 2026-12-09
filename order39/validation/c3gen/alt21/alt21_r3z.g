# Reference implementation (on actual groups) of the planned filter for the descendants S = Q*/U of order 3^9 with
# |P_2(S)| = 9 of a parent Q of order 3^7 (8 December 2026).  For random allowable U it lists the candidates and
# decides Lemma R3Z (Z = P_2(S) normal in every saturated fusion system on S).
#
# Candidates: Gautam's C(S) for the refinement S > ... > S' > (preimages of a fixed chain of Q' down to 1) = D >
# ... > 1, D = S' cap Z (any refinement works): the upper ones are the preimages of C_Q(xA/A) for A in the fixed chain
# of Q' and xA of order 3 in Q/A (independent of U); the lower ones are C_S(x) (x of order 3 in S) and
# {s : [s, x] in A} for A of order 3 in D with x^3 in A (all such A: a superset).
#
# Necessary conditions (each holds for every essential subgroup of every saturated fusion system on S, so for
# Gautam's E_0): |E| > 3, E not cyclic, T = N_S(E)/E <> 1 of a possible type, |E/Phi(E)| >= |T|^2, E centric, no
# element of N_S(E) \ E acts trivially on the factors of the characteristic chain Ch(E) (below), and if T is not
# cyclic some factor of Ch(E) has order > 3^safe(T), and E is not elementary abelian of order 3^6 with T = 3^3 (Lemma E27).
#
# R3Z for a surviving candidate E: (i) Z is one of the named characteristic subgroups; (iii) a characteristic chain
# 1 < X_1 < ... < X_k = X with Z <= X and all factors of order <= 3^safe(T), where safe(T) = 1 for cyclic T and, for
# non-cyclic T, safe(3^2) = 3 (A6, M11, L_3(4) need 5, 11 or 7), safe(3^3) = 5 (L_2(27): 7), safe(3^{1+2}) = 5
# (U_3(3): 7), safe(3^4) = 7 (L_2(81): 41), other non-cyclic types 3; (ii) a Mov chain (factors centralised by N_S(E)),
# or Lemma X1 (T = 3^2) or X2 (T = C3) for the automorphisms of N_S(E) normalising E and Z.  (ii) is valid for E normal
# in S; for E not normal it covers the case that E is fully normalised in F, and Lemma NN (NNCaseB) the other case.
#
# Output per sample: k;U-code;verdict;candidate list, verdict OK (every live candidate passes R3Z) or FAIL:<reasons>.
#   o<log3|E|>i<|T|>n<normal><type>:<R3Z reason or -> with reasons for the live ones; dropped ones are only counted.
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6485; NSAMPLE := 5; SEED := 5;' validation/c3gen/r3zfilt.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 5; fi;
if not IsBound( SEED ) then SEED := 5; fi;
if not IsBound( TAG ) then TAG := ""; fi;
if not IsBound( OUTDIR ) then OUTDIR := FS39_Path( "validation/c3gen" ); fi;
OUT := Concatenation( OUTDIR, "/r3zfilt", TAG, "_", String( PORD ), "_", String( PID ), ".out" );
OUTS := OutputTextFile( OUT, true ); SetPrintFormattingStatus( OUTS, false );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
Q := SmallGroup( PORD, PID );
n := Length( Factors( PORD ) ); s := 9 - n; d := RankPGroup( Q );
Qs := PqPCover( Q ); pc := Pcgs( Qs );
mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
Mg := SubgroupNC( Qs, mg );
N0 := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
vec := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * One( GF( 3 ) );
Nb := List( GeneratorsOfGroup( N0 ), vec );
natM := NaturalHomomorphismByNormalSubgroupNC( Qs, Mg ); Qb := Image( natM );
# the fixed chain of Q' and the upper candidates (subgroups of Qs containing M)
ipc := InducedPcgs( Pcgs( Qb ), DerivedSubgroup( Qb ) );
CHAIN := List( [ 0 .. Length( ipc ) ], i -> SubgroupNC( Qb, ipc{[ i + 1 .. Length( ipc ) ]} ) );
UPPER := [];
for A in CHAIN do
    hA := NaturalHomomorphismByNormalSubgroupNC( Qb, A ); QA := Image( hA );
    for cl in ConjugacyClasses( QA ) do
        r := Representative( cl );
        if Order( r ) <> 3 then continue; fi;
        Eb := PreImage( hA, Centralizer( QA, r ) );
        if Eb = Qb or ForAny( UPPER, X -> X = Eb ) then continue; fi;
        Add( UPPER, Eb );
    od;
od;
UPPERHAT := List( UPPER, Eb -> PreImage( natM, Eb ) );
X3 := Filtered( List( ConjugacyClasses( Qb ), Representative ), x -> Order( x ) = 3 );
X3HAT := List( X3, x -> PreImagesRepresentative( natM, x ) );
AppendTo( OUTS, "# parent ", PORD, "#", PID, ", seed ", SEED, ", m = ", m, ", chain of Q' of length ", Length( CHAIN ) - 1,
          ", ", Length( UPPER ), " upper candidates, ", Length( X3 ), " classes of elements of order 3 in Q\n" );
Read( FS39_Path( "validation/c3gen/r3zlib.g" ) );
# --- positive control (9 December 2026): the U of Syl_3(Alt(21)) as a descendant of 2187#9107 ---
SALT := Image( IsomorphismPcGroup( SylowSubgroup( AlternatingGroup( 21 ), 3 ) ) );
nat2 := NaturalHomomorphismByNormalSubgroupNC( SALT, PCentralSeries( SALT, 3 )[3] );
iota := IsomorphismGroups( Qb, Image( nat2 ) );
gq := MinimalGeneratingSet( Qs );
hs := GroupHomomorphismByImages( Qs, SALT, gq, List( gq, x -> PreImagesRepresentative( nat2, Image( iota, Image( natM, x ) ) ) ) );
if hs = fail or not IsSurjective( hs ) then Error( "no homomorphism onto Syl_3(Alt(21))" ); fi;
KER := Kernel( hs );
Print( "kernel order 3^", LogInt( Size( KER ), 3 ), ", inside M: ", IsSubset( Mg, KER ), "\n" );
U := BaseMat( List( GeneratorsOfGroup( KER ), vec ) );
Print( "rank of U ", RankMat( U ), ", U + N = M: ", RankMat( Concatenation( U, Nb ) ) = m, "\n" );
ULIST := [ U ]; NSAMPLE := 1;
for k in [ 1 .. NSAMPLE ] do
    U := ULIST[k];
    ASAMP := fail;
    Ug := SubgroupNC( Qs, List( U, v -> Product( [ 1 .. m ], i -> mg[i]^IntFFE( v[i] ) ) ) );
    natU := NaturalHomomorphismByNormalSubgroupNC( Qs, Ug ); S := Image( natU );
    Zs := Image( natU, Mg );
    if Size( Zs ) <> 9 or Size( PCentralSeries( S, 3 )[3] ) <> 9 then Error( "Z" ); fi;
    D := Intersection( DerivedSubgroup( S ), Zs );
    cands := List( UPPERHAT, H -> Image( natU, H ) ); origin := List( cands, c -> "u" );
    for xh in X3HAT do
        x := Image( natU, xh );
        if Order( x ) = 3 then Add( cands, Centralizer( S, x ) ); Add( origin, "l" ); fi;
        for A in Filtered( AllSubgroups( D ), A -> Size( A ) = 3 ) do
            if x^3 in A then
                hA := NaturalHomomorphismByNormalSubgroupNC( S, A );
                Add( cands, PreImage( hA, Centralizer( Image( hA ), Image( hA, x ) ) ) ); Add( origin, "a" );
            fi;
        od;
    od;
    seenkeys := []; pcgsS := Pcgs( S ); out := []; ndrop := 0; fails := []; AUTN := [];
    for ic in [ 1 .. Length( cands ) ] do
        Ec := cands[ic];
        if Ec = S then continue; fi;
        key := FS38_SubgroupKey( pcgsS, Ec );
        if key in seenkeys then continue; fi;
        NE := Normalizer( S, Ec );
        for g in RightTransversal( S, NE ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( Ec, g ) ) ); od;
        r := CandCheck( S, Ec, NE, Zs );
        if r[1] = "drop" then ndrop := ndrop + 1; continue; fi;
        tag := Concatenation( origin[ic], "o", String( LogInt( Size( Ec ), 3 ) ), "i", String( Index( NE, Ec ) ), "n", String( NE = S ), r[3], ":" );
        Add( out, Concatenation( tag, r[2] ) );
        if r[1] = "fail" then Add( fails, tag ); fi;
    od;
    if fails = [] then verdict := "OK"; else verdict := "FAIL"; fi;
    Print( "Syl_3(Alt(21)): ", verdict, ";drop", ndrop, ";", JoinStringsWithSeparator( out, "," ), "\n" ); AppendTo( OUTS, k, ";", verdict, ";drop", ndrop, ";", JoinStringsWithSeparator( out, "," ), "\n" );
od;
AppendTo( OUTS, "# done\n" );
QUIT;
