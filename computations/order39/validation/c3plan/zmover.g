# The Z-mover pre-test on random descendants S = Qs/U of a 3-class 2 parent: Z = P_2(S) is characteristic in S and lies
# in every essential subgroup; if F is saturated with O_3(F) = 1, some essential E has Z not Aut_F(E)-invariant, so
# P_2(E) < Z, and so does every F-conjugate of E (P_2(E') <= P_2(S) = Z and |P_2(E')| = |P_2(E)|), in particular a
# Stage 1a candidate.  Count, per group, the candidates past the cheap tests with P_2(E) < Z (and of these the ones
# not containing Phi(S) with |Z : Z meet Phi(E)| = 3 and |N_S(E):E| > 3, which Henke's theorem excludes (Lemma D)).
#   run: gap scripts/unit1a.g -c 'PORD := 729; PID := 425; NSAMPLE := 40; SEED := 5;' work/c3plan/zmover.g
SetPrintFormattingStatus( "*stdout*", false );
OUT := FS39_Path( Concatenation( "work/c3plan/zmover_", String( PORD ), "_", String( PID ), ".out" ) );
OUTS := OutputTextFile( OUT, true ); SetPrintFormattingStatus( OUTS, false );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
Q := SmallGroup( PORD, PID );
n := Length( Factors( PORD ) ); s := 9 - n;
Qs := PqPCover( Q );
pc := Pcgs( Qs );
mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
N0 := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
vec := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * One( GF( 3 ) );
Nb := List( GeneratorsOfGroup( N0 ), vec );
AppendTo( OUTS, "# parent ", PORD, "#", PID, ", seed ", SEED, "\n" );
k := 0; nrej := 0; nrejD := 0; tcheap := 0; tfull := 0;
while k < NSAMPLE do
    U := RandomMat( m - s, m, GF( 3 ) );
    if RankMat( U ) <> m - s or RankMat( Concatenation( U, Nb ) ) <> m then continue; fi;
    k := k + 1;
    Ug := Subgroup( Qs, List( U, v -> Product( [ 1 .. m ], i -> mg[i]^IntFFE( v[i] ) ) ) );
    S := Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) );
    S := PcGroupCode( CodePcGroup( S ), 3^9 );
    t := Runtime();
    PhiS := FrattiniSubgroup( S ); ZP2 := PCentralSeries( S, 3 )[3];
    movers := []; moversD := [];
    for candE in FS38_Candidates( S ) do
        if Size( candE ) <= 3 or IsCyclic( candE ) then continue; fi;
        NE := Normalizer( S, candE ); idx := Index( NE, candE );
        if idx = 1 then continue; fi;
        if idx > 3 and Size( candE ) < idx^2 then continue; fi;
        PhiE := FrattiniSubgroup( candE );
        if Index( candE, PhiE ) < idx^2 then continue; fi;
        if not IsSubset( candE, Centralizer( S, candE ) ) then continue; fi;
        if not IsElementaryAbelian( candE ) and not FS38_FaithfulOnFrattiniQuotient( NE, candE, PhiE ) then continue; fi;
        P2E := PCentralSeries( candE, 3 );
        P2E := P2E[ Minimum( 3, Length( P2E ) ) ];
        if Size( P2E ) = Size( ZP2 ) then continue; fi;
        Add( movers, [ LogInt( Size( candE ), 3 ), idx, IsSubset( candE, PhiS ), LogInt( Size( P2E ), 3 ) ] );
        if not IsSubset( candE, PhiS ) and idx > 3 and Index( ZP2, Intersection( ZP2, PhiE ) ) = 3 then continue; fi;
        Add( moversD, movers[ Length( movers ) ] );
    od;
    tcheap := tcheap + Runtime() - t;
    t := Runtime(); res := FS38_Cheap( S ); tfull := tfull + Runtime() - t;
    if Length( movers ) = 0 then nrej := nrej + 1; fi;
    if Length( moversD ) = 0 then nrejD := nrejD + 1; fi;
    AppendTo( OUTS, "S", k, ": Stage 1a ", res.status, "; Z-mover candidates [log|E|, idx, >=Phi, log|P_2(E)|] ", Collected( movers ),
              "; after Lemma D ", Collected( moversD ), "\n" );
od;
AppendTo( OUTS, "# ", NSAMPLE, " groups: rejected by the Z-mover test ", nrej, ", with Lemma D ", nrejD, "; time ", tcheap, " ms (pre-test) against ", tfull, " ms (Stage 1a)\n" );
QUIT;
