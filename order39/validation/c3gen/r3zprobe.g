# (R3)-with-W=P_2(S) probe (derived from r3zprobe.g) for the families of 3-class 3 not yet treated (8 December 2026).  Random descendants S = Qs/U of a 3-class 2
# parent Q as in a0probe.g.  Z = P_2(S) (central, elementary abelian).  By Lemma Z (validation/r4c3_425/notes.md) a saturated F
# on S with O_3(F) = 1 has a fully normalized essential subgroup E with L = O^{3'}(Aut_F(E)) not normalizing Z (a Z-mover),
# and by Lemma Mov E is not a Z-mover if some X char E with Z <= X has a chain 1 = X_0 < ... < X_k = X of characteristic
# subgroups of E with [X_i, N_S(E)] <= X_{i-1}.  For each Stage 1a candidate E past the cheap tests (as in a0probe.g):
#   type (log_3 |E|, |N_S(E):E|, normal), log_3 |Z(E)|, and "mov": the chain built from the characteristic subgroups
#   Z(E), Phi(E), E', P_2(E), Omega_1(Z(E)), Z(E)^3, Z_2(E), E^3, Omega_1(E), C_E(Phi(E)), C_E(E'), Z_2(E) cap Phi(E), ...
#   (and their pairwise intersections) reaches a subgroup containing Z  ->  E is not a Z-mover.
# Per sample: Stage 1a result, |Z(S)|, the number of candidates and of possible Z-movers (mov = false), with their types.
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6576; NSAMPLE := 10; SEED := 1;' validation/c3gen/r3zprobe.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 10; fi;
if not IsBound( SEED ) then SEED := 1; fi;
if not IsBound( OUTDIR ) then OUTDIR := FS39_Path( "validation/c3gen" ); fi;
OUT := Concatenation( OUTDIR, "/r3zprobe_", String( PORD ), "_", String( PID ), ".out" );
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

# characteristic subgroups of E (a list; all characteristic in E)
CharList := function( E )
    local ZE, PhiE, DE, l, i, j, x, res;
    ZE := Centre( E ); PhiE := FrattiniSubgroup( E ); DE := DerivedSubgroup( E );
    l := [ ZE, PhiE, DE, PCentralSeries( E, 3 )[ Minimum( 3, Length( PCentralSeries( E, 3 ) ) ) ], Omega( ZE, 3, 1 ),
           Agemo( ZE, 3 ), UpperCentralSeries( E )[ Maximum( 1, Length( UpperCentralSeries( E ) ) - 2 ) ], Agemo( E, 3 ),
           Omega( E, 3, 1 ), Centralizer( E, PhiE ), Centralizer( E, DE ) ];
    Append( l, [ Intersection( ZE, PhiE ), Intersection( ZE, DE ), Intersection( l[7], PhiE ), Intersection( l[5], PhiE ),
                 Intersection( l[5], DE ), Intersection( ZE, Agemo( E, 3 ) ) ] );
    res := [];
    for x in l do if not ForAny( res, y -> y = x ) then Add( res, x ); fi; od;
    for i in [ 1 .. Length( res ) ] do for j in [ i + 1 .. Length( res ) ] do
        x := Intersection( res[i], res[j] );
        if not ForAny( res, y -> y = x ) then Add( res, x ); fi;
    od; od;
    return res;
end;

# Lemma Mov: the ascending chain X_{i+1} = product of the listed C with [C, N] <= X_i; true if it reaches a group >= Z
MovTest := function( E, NE, Zs )
    local cl, X, Y, C;
    cl := CharList( E );
    X := TrivialSubgroup( E );
    repeat
        Y := X;
        for C in cl do
            if IsSubset( Y, C ) then continue; fi;
            if IsSubset( X, CommutatorSubgroup( C, NE ) ) then Y := ClosureGroup( Y, C ); fi;
        od;
        if Y = X then break; fi;
        X := Y;
    until IsSubset( X, Zs );
    return IsSubset( X, Zs );
end;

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
    Zs := PCentralSeries( S, 3 )[ 3 ];
    t := Runtime();
    res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
    t := Runtime() - t;
    if res[1] then line := FS38_Line( k, res[2] ); else line := Concatenation( String( k ), ";error" ); fi;
    t3 := Runtime();
    cands := FS38_Candidates( S );
    desc := []; nzm := 0;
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
        ZE := Centre( candE );
        if ZE = Zs then zc := "Z";
        elif ForAny( CharList( candE ), X -> X = Zs ) then zc := "C";
        elif MovTest( candE, NE, Zs ) then zc := "M"; nzm := nzm + 1;
        else zc := "-"; nzm := nzm + 1;
        fi;
        Add( desc, Concatenation( "o", String( LogInt( Size( candE ), 3 ) ), "i", String( idx ), "n",
            String( IsNormal( S, candE ) ), "z", String( LogInt( Size( ZE ), 3 ) ), zc ) );
    od;
    t3 := Runtime() - t3;
    AppendTo( OUTS, line, ";", t, "ms;|Z(S)|=3^", LogInt( Size( Centre( S ) ), 3 ), ";cands=", Length( desc ), ";notchar=", nzm,
        ";", t3, "ms;", JoinStringsWithSeparator( desc, "," ), ";code=", code, "\n" );
od;
AppendTo( OUTS, "# done\n" );
QUIT;
