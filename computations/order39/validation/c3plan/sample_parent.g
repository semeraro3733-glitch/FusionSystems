# Random descendants of order 3^9 of a 3-class 2 parent Q = SmallGroup(PORD, PID) (2 December 2026): S = Qs/U for
# random subspaces U of the multiplicator M of Qs = PqPCover(Q) of codimension s = 9 - log_3 |Q| with U + N = M
# (N = P_2(Qs), the nucleus).  Each isomorphism type appears with probability proportional to its Aut(Q)-orbit length.
# Stage 1a (FS38_Cheap as in scripts/unit1a.g) on each, with the time.
#   run: gap scripts/unit1a.g -c 'PORD := 729; PID := 425; NSAMPLE := 50; SEED := 1;' work/c3plan/sample_parent.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 50; fi;
if not IsBound( SEED ) then SEED := 1; fi;
OUT := FS39_Path( Concatenation( "work/c3plan/sample_", String( PORD ), "_", String( PID ), ".out" ) );
OUTS := OutputTextFile( OUT, true ); SetPrintFormattingStatus( OUTS, false );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
Q := SmallGroup( PORD, PID );
n := Length( Factors( PORD ) ); s := 9 - n; d := RankPGroup( Q );
Qs := PqPCover( Q );
pc := Pcgs( Qs );
mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
Mg := Subgroup( Qs, mg );
if not ( IsElementaryAbelian( Mg ) and IsSubset( Centre( Qs ), Mg ) and IdGroup( Qs / Mg ) = [ PORD, PID ] ) then Error( "M" ); fi;
N := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
vec := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * One( GF( 3 ) );
Nb := List( GeneratorsOfGroup( N ), vec );
nn := RankMat( Nb );
AppendTo( OUTS, "# parent ", PORD, "#", PID, ": rank ", d, ", step ", s, ", multiplicator 3^", m, ", nucleus 3^", nn, ", seed ", SEED, "\n" );
stat := rec();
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
    t := Runtime();
    res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
    t := Runtime() - t;
    if res[1] then line := FS38_Line( k, res[2] ); else line := Concatenation( String( k ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) ); fi;
    w := SplitString( line, ";" );
    key := w[2];
    if w[2] = "reject" then key := Concatenation( "reject;", w[3] ); fi;
    key := ReplacedString( ReplacedString( key, " ", "_" ), ";", "_" );
    if not IsBound( stat.( key ) ) then stat.( key ) := 0; fi;
    stat.( key ) := stat.( key ) + 1;
    AppendTo( OUTS, line, ";", t, ";|Z|=", Size( Centre( S ) ), ";code=", code, "\n" );
od;
AppendTo( OUTS, "# ", NSAMPLE, " samples (seed ", SEED, "): ", stat, "\n" );
QUIT;
