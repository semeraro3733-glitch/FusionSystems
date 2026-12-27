# Which test of Stage 1a rejects each candidate (8 December 2026).  Random descendants S = Qs/U of a 3-class 2 parent
# Q = SmallGroup(PORD, PID) as in a0probe.g / r3zprobe.g.  The candidate loop of FS38_Cheap (../order38/scripts/reduce.g)
# is repeated test by test; for every candidate past the S-class test it records
#   o<log3|E|>i<|N_S(E):E|>n<normal><type>  z<class of Z = P_2(S) in E>  k<the test that rejects it>
# with z: Z (Z(E) = Z), C (Z in the char list of r3zprobe_fns.g), N (E normal in S and Lemma Mov), - (none of these),
# and k one of: tab (elementary abelian table), cache (cached |Aut(E)|), early (the early order test of stage1a_shortcuts.g,
# FS39_EC_EarlyOrig, not the cached wrapper of stage1a_cache.g, which runs all the later tests), order
# (FS38_ExtraOrderTest), stab (stability kernel), rad (FS38_ExtraRadicalTest), aut3 (Aut(E) a 3-group), autdiv
# (|Aut(E)| not divisible by the required divisor), radgl (FS38_RadicalTestGL), sol (soluble for a non-cyclic type),
# kept.  The candidates rejected before the S-class test are not listed.
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6576; NSAMPLE := 10; SEED := 1;' validation/c3gen/killprobe.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 10; fi;
if not IsBound( SEED ) then SEED := 1; fi;
if not IsBound( OUTDIR ) then OUTDIR := FS39_Path( "validation/c3gen" ); fi;
Read( FS39_Path( "validation/c3gen/r3zprobe_fns.g" ) );
OUT := Concatenation( OUTDIR, "/killprobe_", String( PORD ), "_", String( PID ), ".out" );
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

KillList := function( S )
    local Zs, cands, seen, seenkeys, pcgsS, E, N, idx, type, Phi, elab, key, g, nn, T, t1, ok, asize, idE, akey, charsE, pairs,
          C, a, rt, res, zc, kill, line;
    Zs := PCentralSeries( S, 3 )[ 3 ];
    cands := FS38_Candidates( S );
    seen := []; seenkeys := []; res := []; pcgsS := Pcgs( S );
    for E in cands do
        if Size( E ) <= 3 or IsCyclic( E ) then continue; fi;
        elab := IsElementaryAbelian( E );
        N := Normalizer( S, E );
        if N = E then continue; fi;
        idx := Index( N, E );
        if idx > 3 and Size( E ) < idx^2 then continue; fi;
        if idx = 3 then type := "C3";
        elif idx = 9 then
            if ForAny( GeneratorsOfGroup( N ), g -> not g^3 in E ) then type := "C9"; else type := "3^2"; fi;
        else type := FS38_SylowType( Image( NaturalHomomorphismByNormalSubgroup( N, E ) ) );
        fi;
        if type = fail then continue; fi;
        Phi := FrattiniSubgroup( E );
        if Index( E, Phi ) < idx^2 then continue; fi;
        if elab and not IsSubset( E, Centralizer( S, E ) ) then continue; fi;
        if not elab and not FS38_FaithfulOnFrattiniQuotient( N, E, Phi ) then continue; fi;
        key := FS38_SubgroupKey( pcgsS, E );
        if key in seenkeys then continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( E, g ) ) ); od;
        Add( seen, E );
        # class of Z
        if Centre( E ) = Zs then zc := "Z";
        elif ForAny( CharList( E ), X -> X = Zs ) then zc := "C";
        elif N = S and MovTest( E, N, Zs ) then zc := "N";
        else zc := "-";
        fi;
        kill := "kept";
        if elab then
            nn := RankPGroup( E );
            if IsBound( FS38_GLAdmissible[nn] ) and ( FS38_GLTableTypes[nn] = fail or type in FS38_GLTableTypes[nn] ) then
                T := GeneratorsOfGroup( FS38_AutSMatrices( S, E, N ) );
                if type = "C3" or type = "C9" then
                    t1 := First( T, x -> Order( x ) = Int( type{[ 2 .. Length( type ) ]} ) );
                    ok := FS38_JordanSig( t1 ) in FS38_GLJordan[nn].( type );
                elif type = "3^2" then
                    ok := ForAny( FS38_GLAdmissibleMats[nn], T0 -> Length( T0 ) >= 2 and FS38_ModuleConjugator( T0, T ) <> fail );
                else ok := true;
                fi;
                if not ok then kill := "tab"; fi;
            elif Size( GL( nn, 3 ) ) mod FS38_RequiredDivisor( type ) <> 0 then kill := "tab";
            fi;
        else
            asize := fail;
            if Size( E ) <= 729 then
                idE := IdGroup( E ); akey := Concatenation( "g", String( idE[1] ), "_", String( idE[2] ) );
                if IsBound( FS38_AutSizeCache.( akey ) ) then
                    asize := FS38_AutSizeCache.( akey );
                    if asize = 3^LogInt( asize, 3 ) or asize mod FS38_RequiredDivisor( type ) <> 0 then kill := "cache"; fi;
                fi;
            fi;
            if kill = "kept" and FS39_EC_EarlyOrig <> false and FS39_EC_EarlyOrig( E, type ) then kill := "early"; fi;
            if kill = "kept" then
                charsE := FS38_CharList( E );
                pairs := FS38_CoveringPairs( E, charsE );
                if FS38_ExtraOrderTest <> false and FS38_ExtraOrderTest( E, pairs, type ) then kill := "order"; fi;
            fi;
            if kill = "kept" then
                C := FS38_StabilityKernel( N, pairs, E );
                if not IsSubset( E, C ) then kill := "stab"; fi;
            fi;
            if kill = "kept" and FS38_ExtraRadicalTest <> false and FS38_ExtraRadicalTest( N, E, charsE ) then kill := "rad"; fi;
            if kill = "kept" then
                a := AutomorphismGroupPGroup( E );
                asize := a.size;
                if asize = 3^LogInt( asize, 3 ) then kill := "aut3";
                elif asize mod FS38_RequiredDivisor( type ) <> 0 then kill := "autdiv";
                else
                    rt := FS38_RadicalTestGL( E, N, Phi, a );
                    if not rt[1] then kill := "radgl";
                    elif type <> "C3" and type[1] <> 'C' and IsSolvableGroup( rt[2] ) then kill := "sol";
                    fi;
                fi;
            fi;
        fi;
        Add( res, Concatenation( "o", String( LogInt( Size( E ), 3 ) ), "i", String( idx ), "n", String( N = S ), type, "z", zc, "k", kill ) );
    od;
    return res;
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
    t := Runtime();
    kl := KillList( S );
    t := Runtime() - t;
    AppendTo( OUTS, k, ";", t, "ms;", JoinStringsWithSeparator( kl, "," ), ";code=", code, "\n" );
od;
AppendTo( OUTS, "# done\n" );
QUIT;
