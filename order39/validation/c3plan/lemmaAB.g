# Kill rate of two sound pre-tests on the Stage 1a candidates of random descendants S = Qs/U of a 3-class 2 parent
# (Z = P_2(S), central; Phi = Phi(S), abelian):
#  (B) E not containing Phi, and Z visibly characteristic in E: the elements c_a (a in Phi) stabilize E >= Z >= 1, so
#      they would lie in O_3(Aut_F(E)) = Inn(E), forcing Phi <= E.
#  (A) E containing Phi, and both Phi and Z visibly characteristic in E: S/E stabilizes E >= Phi >= Z >= 1.
# "Visibly characteristic": equal to one of a few characteristic subgroups of E.
#   run: gap scripts/unit1a.g -c 'PORD := 729; PID := 425; NSAMPLE := 12; SEED := 3;' work/c3plan/lemmaAB.g
SetPrintFormattingStatus( "*stdout*", false );
OUT := FS39_Path( Concatenation( "work/c3plan/lemmaAB_", String( PORD ), "_", String( PID ), ".out" ) );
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
charsOf := function( X )
    local L, P, F, ZX, D;
    P := PCentralSeries( X, 3 ); F := FrattiniSubgroup( X ); ZX := Centre( X ); D := DerivedSubgroup( X );
    L := Concatenation( P, [ F, ZX, D, Intersection( ZX, F ), Intersection( ZX, D ), ClosureGroup( F, ZX ), Centralizer( X, F ),
          Centralizer( X, D ), Omega( ZX, 3 ), Agemo( X, 3 ), CommutatorSubgroup( D, X ), CommutatorSubgroup( F, X ) ] );
    return L;
end;
AppendTo( OUTS, "# parent ", PORD, "#", PID, ", seed ", SEED, "\n" );
tot := rec( cand := 0, A := 0, B := 0 );
k := 0;
while k < NSAMPLE do
    U := RandomMat( m - s, m, GF( 3 ) );
    if RankMat( U ) <> m - s or RankMat( Concatenation( U, Nb ) ) <> m then continue; fi;
    k := k + 1;
    Ug := Subgroup( Qs, List( U, v -> Product( [ 1 .. m ], i -> mg[i]^IntFFE( v[i] ) ) ) );
    S := Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) );
    S := PcGroupCode( CodePcGroup( S ), 3^9 );
    PhiS := FrattiniSubgroup( S ); ZP2 := PCentralSeries( S, 3 )[3];
    cnt := rec( cand := 0, A := 0, B := 0, keptA := [], keptB := [] );
    for candE in FS38_Candidates( S ) do
        if Size( candE ) <= 3 or IsCyclic( candE ) then continue; fi;
        NE := Normalizer( S, candE ); idx := Index( NE, candE );
        if idx = 1 then continue; fi;
        if idx > 3 and Size( candE ) < idx^2 then continue; fi;
        PhiE := FrattiniSubgroup( candE );
        if Index( candE, PhiE ) < idx^2 then continue; fi;
        if not IsSubset( candE, Centralizer( S, candE ) ) then continue; fi;
        if not IsElementaryAbelian( candE ) and not FS38_FaithfulOnFrattiniQuotient( NE, candE, PhiE ) then continue; fi;
        cnt.cand := cnt.cand + 1;
        L := charsOf( candE );
        if IsSubset( candE, PhiS ) then
            if ZP2 in L and PhiS in L then cnt.A := cnt.A + 1; else Add( cnt.keptA, [ LogInt( Size( candE ), 3 ), idx, ZP2 in L, PhiS in L ] ); fi;
        else
            if ZP2 in L then cnt.B := cnt.B + 1; else Add( cnt.keptB, [ LogInt( Size( candE ), 3 ), idx, IdGroup( candE / ZP2 ) ] ); fi;
        fi;
    od;
    tot.cand := tot.cand + cnt.cand; tot.A := tot.A + cnt.A; tot.B := tot.B + cnt.B;
    AppendTo( OUTS, "S", k, ": ", cnt.cand, " candidates past the cheap tests; killed by (A) ", cnt.A, ", by (B) ", cnt.B,
              "; left (A-type: [log|E|, idx, Z char, Phi char]) ", Collected( cnt.keptA ), " (B-type: [log|E|, idx, E/Z]) ", Collected( cnt.keptB ), "\n" );
od;
AppendTo( OUTS, "# total ", tot, "\n" );
QUIT;
