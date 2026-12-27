# maxenough_meets.g (14 December 2026, 12:49 UTC).  Read after scripts/stage2.g.
# FS_MaxenoughClosureCandidates( F0, P, closures ) with the closures K removed for which no W-conjugate of N_K(T)
# lies in Aut_B(P) (FS_ClosureMeetsAutB false; T = Aut_S(P), W = N_{Aut(P)}(T)).  Such a K gives no candidate:
# a candidate A = K^w Aut_B(P) (w in W) has N_A(T) = Aut_B(P), which contains N_K(T)^w.  The package skips such K
# only when |W : N_W(K)| exceeds FS_Options.closureCosetBound (200000); below it, it builds the action of W on the
# cosets of N_W(K) and rejects every coset in turn.  So the result is the same, without those coset actions
# (p9.30641: more than 45 minutes in Borel 2 for 11 closures with up to 177147 cosets, none meeting Aut_B(P)).
# With FS39_ME_DBG = true each call prints one line
#   #ME |P| = .., |T| = .., |Aut_B(P)| = .., closures kept k of n, c candidates, t ms, RSS before -> after
# and, for each kept closure whose scan raised the resident memory by more than FS39_ME_DBG_MB megabytes, a line
#   #ME   closure i: |K|, |N_K(T)|, |W : N_W(K)|, candidates from it, RSS growth.
MakeReadWriteGlobal( "FS_MaxenoughClosureCandidates" );
if not IsBound( FS39_ME_ORIG ) then FS39_ME_ORIG := FS_MaxenoughClosureCandidates; fi;
if not IsBound( FS39_ME_DBG ) then FS39_ME_DBG := false; fi;
if not IsBound( FS39_ME_DBG_MB ) then FS39_ME_DBG_MB := 200; fi;
FS39_ME_RSS := function()
    local f, l, r;
    f := InputTextFile( "/proc/self/status" ); r := 0;
    if f = fail then return 0; fi;
    while true do
        l := ReadLine( f );
        if l = fail then break; fi;
        if Length( l ) > 6 and l{[1..6]} = "VmRSS:" then
            r := Int( Filtered( l{[7..Length(l)]}, ch -> ch in "0123456789" ) );
        fi;
    od;
    CloseStream( f );
    return Int( r / 1024 );   # MB
end;
FS_MaxenoughClosureCandidates := function( F0, P, closures )
    local h, M, T, AutB, W, K, d, i, t, r, keep, idx, rss0, rss1, r1, n0, n1;
    h := FS_AutHandle( P );
    M := h.model;
    T := FS_AutSubgroup( h, FS_AutSGenerators( F0, P ) );
    AutB := FS_AutSubgroup( h, FS_AutBGenerators( F0, P ) );
    if IsBound( h.closureNT ) and h.closureNT.T = T then
        W := h.closureNT.W;
    else
        W := Normalizer( M, T );
        h.closureNT := rec( T := T, W := W );
    fi;
    t := Runtime(); rss0 := FS39_ME_RSS();
    keep := []; idx := [];
    for i in [ 1 .. Length( closures ) ] do
        K := closures[i];
        if Size( K ) = Size( T ) then Add( keep, K ); Add( idx, i ); continue; fi;
        if not IsSubset( K, T ) then return FS39_ME_ORIG( F0, P, closures ); fi;
        if HasFSClosureData( K ) then d := FSClosureData( K ); else
            d := rec( R := Normalizer( W, K ), Qs := rec() );
            SetFSClosureData( K, d );
        fi;
        if not IsBound( d.NKT ) then d.NKT := Normalizer( K, T ); fi;
        if FS_ClosureMeetsAutB( h, d.NKT, T, AutB ) then Add( keep, K ); Add( idx, i ); fi;
    od;
    if not FS39_ME_DBG then
        return FS39_ME_ORIG( F0, P, keep );
    fi;
    # with diagnostics: one closure at a time (the candidates are collected as in the package, without duplicates)
    r := [];
    for i in [ 1 .. Length( keep ) ] do
        rss1 := FS39_ME_RSS(); n0 := Length( r );
        r1 := FS39_ME_ORIG( F0, P, [ keep[i] ] );
        if r1 = fail then
            Print( "#ME |P| = ", Size( P ), ": fail from closure ", idx[i], "\n" );
            return fail;
        fi;
        for K in r1 do
            if not ForAny( r, X -> Size( X ) = Size( K ) and X = K ) then Add( r, K ); fi;
        od;
        n1 := FS39_ME_RSS();
        if n1 - rss1 > FS39_ME_DBG_MB then
            d := FSClosureData( keep[i] );
            Print( "#ME   closure ", idx[i], ": |K| = ", Size( keep[i] ), ", |N_K(T)| = ",
                   Size( d.NKT ), ", |W : N_W(K)| = ", Index( W, d.R ), ", ", Length( r ) - n0,
                   " new candidates, RSS +", n1 - rss1, " MB\n" );
        fi;
    od;
    Print( "#ME |P| = ", Size( P ), ", |T| = ", Size( T ), ", |Aut_B(P)| = ", Size( AutB ), ", closures kept ",
           Length( keep ), " of ", Length( closures ), ", ", Length( r ), " candidates, ", Runtime() - t, " ms, RSS ",
           rss0, " -> ", FS39_ME_RSS(), " MB\n" );
    return r;
end;
