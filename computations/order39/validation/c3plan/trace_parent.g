# For random descendants S = Qs/U of a 3-class 2 parent Q (as in validation/c3plan/sample_parent.g), list the Stage 1a
# candidates candE of S (FS38_Candidates) with: |candE|, |N_S(candE):candE|, |candE:Phi(candE)|, elementary abelian, candE >= Phi(S), centric,
# faithful on candE/Phi(candE), and the first cheap test that rejects candE (type/frattini/centric/faithful) or "pass".
#   run: gap scripts/unit1a.g -c 'PORD := 729; PID := 425; NSAMPLE := 10; SEED := 1;' work/c3plan/trace_parent.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 10; fi;
if not IsBound( SEED ) then SEED := 1; fi;
OUT := FS39_Path( Concatenation( "work/c3plan/trace_", String( PORD ), "_", String( PID ), ".out" ) );
OUTS := OutputTextFile( OUT, true ); SetPrintFormattingStatus( OUTS, false );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
Q := SmallGroup( PORD, PID );
n := Length( Factors( PORD ) ); s := 9 - n; d := RankPGroup( Q );
Qs := PqPCover( Q );
pc := Pcgs( Qs );
mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
N0 := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
vec := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * One( GF( 3 ) );
Nb := List( GeneratorsOfGroup( N0 ), vec );
AppendTo( OUTS, "# parent ", PORD, "#", PID, ", seed ", SEED, "\n" );
k := 0;
while k < NSAMPLE do
    U := RandomMat( m - s, m, GF( 3 ) );
    if RankMat( U ) <> m - s or RankMat( Concatenation( U, Nb ) ) <> m then continue; fi;
    k := k + 1;
    Ug := Subgroup( Qs, List( U, v -> Product( [ 1 .. m ], i -> mg[i]^IntFFE( v[i] ) ) ) );
    S := Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) );
    S := PcGroupCode( CodePcGroup( S ), 3^9 );
    PhiS := FrattiniSubgroup( S ); ZS := Centre( S );
    FS38_ResetTimers();
    res := FS38_Cheap( S );
    AppendTo( OUTS, "S", k, ": |Z(S)| = ", Size( ZS ), ", Stage 1a: ", res.status, " ", res.reason, " counts ", FS38_Counts, "\n" );
    if not IsBound( DETAIL ) or not DETAIL then continue; fi;
    cands := FS38_Candidates( S );
    for candE in cands do
        if Size( candE ) <= 3 or IsCyclic( candE ) then continue; fi;
        NE := Normalizer( S, candE ); idx := Index( NE, candE );
        if idx = 1 then AppendTo( OUTS, "   ", Size( candE ), " self-normalizing\n" ); continue; fi;
        PhiE := FrattiniSubgroup( candE );
        elab := IsElementaryAbelian( candE );
        cen := IsSubset( candE, Centralizer( S, candE ) );
        fai := FS38_FaithfulOnFrattiniQuotient( NE, candE, PhiE );
        verdict := "pass";
        if idx > 3 and Size( candE ) < idx^2 then verdict := "type";
        elif Index( candE, PhiE ) < idx^2 then verdict := "frattini";
        elif not cen then verdict := "centric";
        elif not elab and not fai then verdict := "faithful";
        fi;
        AppendTo( OUTS, "   |candE| = 3^", LogInt( Size( candE ), 3 ), " idx ", idx, " |candE:Phi(candE)| = 3^", LogInt( Index( candE, PhiE ), 3 ),
            " elab ", elab, " >=Phi ", IsSubset( candE, PhiS ), " centric ", cen, " faithful ", fai, " class ", NilpotencyClassOfGroup( candE ),
            " -> ", verdict, "\n" );
    od;
od;
QUIT;
