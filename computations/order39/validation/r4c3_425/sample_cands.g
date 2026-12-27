# Random descendants of order 3^9 of Q = SmallGroup(729, 425) (7 December 2026), as in
# ../validation/c3plan/sample_parent.g (S = Qs/U for random allowable U, so weighted by orbit length), with the
# candidates that Stage 1a keeps (for groups that survive and for groups rejected by (R3)/(R3')):
# for each kept candidate E its order, index, type of Out_S(E), whether Phi(S) <= E, whether E <= Ahat (the preimage of
# the abelian maximal subgroup A of Q), |E meet Phi|, and the order of EZ/Z and whether it contains Phi(Q).
# Also per group: the number of "good" elements x outside Phi (x^3 = 1 and |[Phi, x]| <= 3).
#   run: gap scripts/unit1a.g -c 'NSAMPLE := 300; SEED := 1;' validation/r4c3_425/sample_cands.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 100; fi;
if not IsBound( SEED ) then SEED := 1; fi;
PORD := 729; PID := 425;
OUT := FS39_Path( Concatenation( "validation/r4c3_425/sample_cands_", String( SEED ), ".out" ) );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
Q := SmallGroup( PORD, PID );
n := 6; s := 3; d := 4;
Qs := PqPCover( Q );
pc := Pcgs( Qs );
mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
N := PCentralSeries( Qs, 3 )[ 3 ];
vec := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * One( GF( 3 ) );
Nb := List( GeneratorsOfGroup( N ), vec );
AppendTo( OUT, "# parent 729#425, multiplicator 3^", m, ", nucleus 3^", RankMat( Nb ), ", seed ", SEED, "\n" );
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
    t := Runtime();
    res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
    t := Runtime() - t;
    PhiS := FrattiniSubgroup( S );
    ZS := PCentralSeries( S, 3 )[ 3 ];
    Ahat := Filtered( MaximalSubgroups( S ), M -> IsElementaryAbelian( M / ZS ) );
    if Length( Ahat ) <> 1 then Error( "Ahat" ); fi;
    Ahat := Ahat[1];
    good := Number( Filtered( Elements( S ), x -> not x in PhiS and IsOne( x^3 ) ), x -> Size( CommutatorSubgroup( PhiS, Subgroup( S, [ x ] ) ) ) <= 3 );
    if not res[1] then
        line := Concatenation( String( k ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
        key := "error";
    else
        r := res[2];
        key := r.status;
        if r.status = "reject" then key := Concatenation( "reject;", r.reason ); fi;
        line := Concatenation( String( k ), ";", key, ";good=", String( good ), ";|Z(S)|=", String( Size( Centre( S ) ) ), ";" );
        if IsBound( r.cands ) then
            for c in r.cands do
                line := Concatenation( line, "[", String( c.order ), ",", String( c.index ), ",", c.type,
                    ",Phi<=E:", String( IsSubset( c.E, PhiS ) ), ",E<=Ahat:", String( IsSubset( Ahat, c.E ) ),
                    ",|EnPhi|=", String( Size( Intersection( c.E, PhiS ) ) ), ",|EZ/Z|=", String( Size( ClosureGroup( c.E, ZS ) ) / 27 ),
                    ",ab:", String( c.abelian ), ",rk:", String( c.rank ), "]" );
            od;
        fi;
    fi;
    key := ReplacedString( ReplacedString( ReplacedString( key, " ", "_" ), ";", "_" ), "(", "" );
    key := ReplacedString( key, ")", "" );
    if not IsBound( stat.( key ) ) then stat.( key ) := 0; fi;
    stat.( key ) := stat.( key ) + 1;
    AppendTo( OUT, line, ";", t, " ms;code=", code, "\n" );
od;
AppendTo( OUT, "# ", NSAMPLE, " samples (seed ", SEED, "): ", stat, "\n" );
QUIT;
