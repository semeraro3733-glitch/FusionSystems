# Probe for the families of 3-class 3 not yet treated (r4c3 with |P_2(S)| = 9, r5c3), 8 December 2026.
# For random descendants S = Qs/U of a 3-class 2 parent Q (as in validation/c3plan/sample_parent.g; each isomorphism
# type with probability proportional to its Aut(Q)-orbit length):
#   * Stage 1a (FS38_Cheap) and its time;
#   * |Aut(S)| (AutomorphismGroupPGroup) and its 3'-part;
#   * for each Stage 1a candidate E (FS38_Candidates) past the cheap tests (type, Frattini, centric, faithful, as in
#     validation/c3plan/trace_parent.g): log_3 |E|, |N_S(E):E|, E normal in S, E >= Phi(S), N_S(E)/E cyclic, |P_2(E)|,
#     and for |N_S(E):E| = 3, with s in N_S(E) \ E:
#       F1: (s - 1)^2 <> 0 on E/Phi(E)  (a Jordan block of size 3),
#       F3: (s - 1)^2 <> 0 on Omega_1(Z(E)).
# Lemma F (notes.md): if Aut(S) is a 3-group and E is a normal essential subgroup, then Out_S(E) is cyclic of order 3,
# Out_F(E) = K : Out_S(E) with K = O_3'(Out_F(E)) <> 1 and C_K(Out_S(E)) = 1, [E/Phi(E), K] is a free F_3<s>-module
# (so F1 holds), and if E moves Z = P_2(S) then F3 holds.
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6576; NSAMPLE := 10; SEED := 1;' validation/c3gen/a0probe.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 10; fi;
if not IsBound( SEED ) then SEED := 1; fi;
if not IsBound( OUTDIR ) then OUTDIR := FS39_Path( "validation/c3gen" ); fi;
OUT := Concatenation( OUTDIR, "/a0probe_", String( PORD ), "_", String( PID ), ".out" );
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
AppendTo( OUTS, "# parent ", PORD, "#", PID, ": rank ", d, ", step ", s, ", multiplicator 3^", m, ", nucleus 3^", RankMat( Nb ),
    ", seed ", SEED, "\n" );

# the matrix of conjugation by x on the elementary abelian section A/B (A, B normal in N_S(E), B <= A)
SectionMatrix := function( A, B, x )
    local mp;
    mp := ModuloPcgs( A, B );
    return List( mp, g -> ExponentsOfPcElement( mp, g^x ) * One( GF( 3 ) ) );
end;
Sq := function( M ) local D; D := M - M^0; return D * D; end;

k := 0;
while k < NSAMPLE do
    U := RandomMat( m - s, m, GF( 3 ) );
    if RankMat( U ) <> m - s or RankMat( Concatenation( U, Nb ) ) <> m then continue; fi;
    k := k + 1;
    Ug := Subgroup( Qs, List( U, v -> Product( [ 1 .. m ], i -> mg[i]^IntFFE( v[i] ) ) ) );
    S := Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) );
    code := CodePcGroup( S );
    S := PcGroupCode( code, 3^9 );
    if RankPGroup( S ) <> d or PClassPGroup( S ) <> 3 then Error( "wrong family" ); fi;
    PhiS := FrattiniSubgroup( S );
    t := Runtime();
    res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
    t := Runtime() - t;
    if res[1] then line := FS38_Line( k, res[2] ); else line := Concatenation( String( k ), ";error" ); fi;
    t2 := Runtime();
    A := AutomorphismGroupPGroup( S );
    t2 := Runtime() - t2;
    a3 := A.size; while a3 mod 3 = 0 do a3 := a3 / 3; od;
    t3 := Runtime();
    cands := FS38_Candidates( S );
    desc := [];
    for candE in cands do
        if Size( candE ) <= 3 or IsCyclic( candE ) then continue; fi;
        NE := Normalizer( S, candE ); idx := Index( NE, candE );
        if idx = 1 then continue; fi;
        PhiE := FrattiniSubgroup( candE );
        cen := IsSubset( candE, Centralizer( S, candE ) );
        elab := IsElementaryAbelian( candE );
        fai := elab or FS38_FaithfulOnFrattiniQuotient( NE, candE, PhiE );
        if idx > 3 and Size( candE ) < idx^2 then continue;
        elif Index( candE, PhiE ) < idx^2 then continue;
        elif not cen then continue;
        elif not fai then continue;
        fi;
        nor := IsNormal( S, candE );
        cyc := IsCyclic( NE / candE );
        p2 := Size( PCentralSeries( candE, 3 )[ 3 ] );
        f1 := "-"; f3 := "-";
        if idx = 3 then
            x := First( GeneratorsOfGroup( NE ), g -> not g in candE );
            f1 := String( Sq( SectionMatrix( candE, PhiE, x ) ) <> 0 * Sq( SectionMatrix( candE, PhiE, x ) ) );
            O1 := Omega( Centre( candE ), 3, 1 );
            M1 := SectionMatrix( O1, TrivialSubgroup( O1 ), x );
            f3 := String( Sq( M1 ) <> 0 * M1 );
        fi;
        Add( desc, Concatenation( "o", String( LogInt( Size( candE ), 3 ) ), "i", String( idx ), "n", String( nor ),
            "p", String( IsSubset( candE, PhiS ) ), "c", String( cyc ), "P", String( p2 ), "F1", f1, "F3", f3 ) );
    od;
    t3 := Runtime() - t3;
    AppendTo( OUTS, line, ";", t, "ms;|Aut|=", A.size, ";3'=", a3, ";", t2, "ms;cands=", Length( desc ), ";", t3, "ms;",
        JoinStringsWithSeparator( desc, "," ), ";code=", code, "\n" );
od;
AppendTo( OUTS, "# done\n" );
QUIT;
