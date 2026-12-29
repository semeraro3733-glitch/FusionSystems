#############################################################################
##  elab310.g   abelian candidates P for |S| = 3^10 (REDUCTION.md, Section 11);  read by stages.g after ../../order39/scripts/stage2.g, in this directory
##
##  (AB)  P abelian and essential in a saturated F on S, N_S(P) <> S.  Then K = O^{3'}(Aut_F(P)) = SL_2(q), q = |N_S(P)/P|, and P = [P,K] x C_P(K)
##        with [P,K] a natural SL_2(q)-module.  So for T = N_S(P)/P:  T is elementary abelian,  |P : C_P(T)| = |[P,T]| = q,
##        C_P(t) = C_P(T) for all t <> 1 in T.   S1_ABTest( S, P ) = false: these conditions do not hold, P is not essential.
##  (N)   P elementary abelian and normal in S, |P| = 3^7 or 3^8, |S/P| = 27 or 9: K is one of the groups of lists/gl78_table.g.
##  S1_ElabClosures( S, P ):  [] if no K is possible,  rec( kind := "closures", ... ) (K up to N_{Aut(P)}(T), as ../../order39/scripts/closures32.g), or fail if
##  the program does not treat P (rank at most 6; |S/P| = 3).
##
Read( "../lists/gl78_table.g" );;
S1_F3 := GF( 3 );;
S1_ABTest := function( S, P )
    local N, q, C, t, l, hom, T;
    if not IsAbelian( P ) then return true; fi;
    N := Normalizer( S, P ); if Size( N ) = Size( S ) then return true; fi;
    q := Size( N ) / Size( P ); C := Centralizer( P, N );
    if Size( P ) / Size( C ) <> q or Size( CommutatorSubgroup( P, N ) ) <> q then return false; fi;
    if q = 3 then return true; fi;
    hom := NaturalHomomorphismByNormalSubgroupNC( N, P ); T := Image( hom ); if not IsElementaryAbelian( T ) then return false; fi;
    for t in AsList( T ) do if not IsOne( t ) and Size( Centralizer( P, PreImagesRepresentative( hom, t ) ) ) <> Size( C ) then return false; fi; od;
    return true;
end;;
# g with g^-1 <T0> g = Tm for a list T0 of generators and a matrix group Tm (3-groups), or fail
S1_Conj := function( T0, Tm )
    local M1, els, sig, ords, k, find, G0;
    G0 := Group( T0 ); if Size( G0 ) <> Size( Tm ) then return fail; fi;
    els := Filtered( Elements( Tm ), x -> not IsOne( x ) );
    if Collected( List( Filtered( Elements( G0 ), x -> not IsOne( x ) ), x -> [ Order( x ), FS38_JordanSig( x ) ] ) ) <> Collected( List( els, x -> [ Order( x ), FS38_JordanSig( x ) ] ) ) then return fail; fi;
    M1 := GModuleByMats( T0, S1_F3 ); k := Length( T0 ); sig := List( T0, FS38_JordanSig ); ords := List( T0, Order );
    find := function( cs )
        local i, c, X, M2, g, H;
        i := Length( cs );
        if i = k then
            H := Group( cs ); if Size( H ) <> Size( Tm ) then return fail; fi;
            M2 := GModuleByMats( cs, S1_F3 ); X := MTX.IsomorphismModules( M1, M2 ); if X = fail then return fail; fi;
            if ForAll( [ 1 .. k ], j -> X^-1 * T0[j] * X = cs[j] ) then return ImmutableMatrix( S1_F3, X ); fi;
            if ForAll( [ 1 .. k ], j -> X * T0[j] * X^-1 = cs[j] ) then return ImmutableMatrix( S1_F3, X^-1 ); fi;
            Error( "S1_Conj: convention" );
        fi;
        for c in els do
            if Order( c ) <> ords[i+1] or FS38_JordanSig( c ) <> sig[i+1] then continue; fi;
            if ForAny( [ 1 .. i ], j -> FS38_JordanSig( cs[j] * c ) <> FS38_JordanSig( T0[j] * T0[i+1] ) or Order( cs[j] * c ) <> Order( T0[j] * T0[i+1] )
                or FS38_JordanSig( cs[j] * c^2 ) <> FS38_JordanSig( T0[j] * T0[i+1]^2 ) ) then continue; fi;
            g := find( Concatenation( cs, [ c ] ) ); if g <> fail then return g; fi;
        od;
        return fail;
    end;
    return find( [] );
end;;
S1_ToAuts := function( P, mats )
    local pcgs, n; pcgs := Pcgs( P ); n := Length( pcgs );
    return List( mats, m -> GroupHomomorphismByImagesNC( P, P, pcgs, List( [ 1 .. n ], i -> PcElementByExponentsNC( pcgs, List( m[i], IntFFE ) ) ) ) );
end;;
# SL_2(q) on the natural module plus 1^(n-2a), q = 3^a: generators of the group and of its Sylow 3-subgroup
S1_NaturalSL2 := function( a, n )
    local B, bl, F, t, k;
    F := GF( 3^a ); if a = 1 then bl := m -> m; else B := Basis( F ); bl := m -> BlownUpMat( B, m ); fi;
    k := n - 2 * a;
    t := function( m ) m := bl( m ); if k > 0 then m := DirectSumMat( m, IdentityMat( k, S1_F3 ) ); fi; return ImmutableMatrix( S1_F3, m ); end;
    return rec( gens := List( GeneratorsOfGroup( SL( 2, 3^a ) ), t ), Tgens := List( [ 0 .. a - 1 ], i -> t( [ [ 1, Z(3^a)^i ], [ 0, 1 ] ] * Z(3)^0 ) ) );
end;;
if not IsBound( S1_TableLog ) then S1_TableLog := []; fi;
S1_ElabClosures := function( S, P )
    local n, N, Tm, q, a, r, g, res, x, type, one;
    if not IsElementaryAbelian( P ) then return fail; fi;
    n := RankPGroup( P ); if n < 7 then return fail; fi;
    N := Normalizer( S, P ); q := Size( N ) / Size( P ); one := Z(3)^0;
    if Size( N ) < Size( S ) then
        if not S1_ABTest( S, P ) then return []; fi;
        a := LogInt( q, 3 ); Tm := FS38_AutSMatrices( S, P, N ); r := S1_NaturalSL2( a, n ); g := S1_Conj( r.Tgens, Tm );
        if g = fail then return []; fi;
        return rec( kind := "closures", closures := [ S1_ToAuts( P, List( r.gens, m -> g^-1 * m * g ) ) ], extra := [] );
    fi;
    if not [ n, q ] in [ [ 7, 27 ], [ 8, 9 ] ] then return fail; fi;
    type := FS38_SylowType( N / P ); if type = fail then return []; fi;
    Tm := FS38_AutSMatrices( S, P, N ); res := [];
    for r in GL78 do
        if r.n <> n or r.Ttype <> type then continue; fi;
        g := S1_Conj( List( r.Tgens, m -> ImmutableMatrix( S1_F3, m * one ) ), Tm ); if g = fail then continue; fi;
        Add( res, S1_ToAuts( P, List( r.gens, m -> g^-1 * ImmutableMatrix( S1_F3, m * one ) * g ) ) ); Add( S1_TableLog, r.name );
    od;
    if Length( res ) = 0 then return []; fi;
    return rec( kind := "closures", closures := res, extra := [] );
end;;
# the hooks: the source of the automizer candidates in Stage 2, and the filter before Aut(S)
S1_Stage2CandidatesOld := FS39_Stage2Candidates;;
FS39_Stage2Candidates := function( S, P )
    local r;
    r := S1_ElabClosures( S, P ); if r <> fail then return r; fi;
    if IsAbelian( P ) and not S1_ABTest( S, P ) then return []; fi;
    return S1_Stage2CandidatesOld( S, P );
end;;
S1_TableTestOld := FS39_TableTest;;
FS39_TableTest := function( S, P )
    local r;
    P := SubgroupNC( S, GeneratorsOfGroup( P ) );
    if IsAbelian( P ) then
        if not S1_ABTest( S, P ) then return rec( excluded := true, reason := Concatenation( "abelian of order ", String( Size( P ) ), ", not normal in S, not of the type natural SL_2(q)-module x centre (AB)" ) ); fi;
        r := S1_ElabClosures( S, P );
        if r = [] then return rec( excluded := true, reason := Concatenation( "elementary abelian of order ", String( Size( P ) ), ": not in the table lists/gl78_table.g" ) ); fi;
        if r <> fail then return rec( excluded := false ); fi;
    fi;
    return S1_TableTestOld( S, P );
end;;
