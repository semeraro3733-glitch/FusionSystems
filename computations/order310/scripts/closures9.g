#############################################################################
##
##  closures9.g   the candidates for O^{3'}(Aut_F(P)) when |N_S(P):P| = 9, P not elementary abelian, rank(P) <= 7, without the group Out(P)
##                (REDUCTION.md, 11.3);  read by stages.g after closures3.g and elab310.g
##
##  Notation as in closures3.g:  T = Aut_S(P), H~ = the group induced by Aut(P) on the factors F_1, F_2, ... of an Aut(P)-composition series of P/Phi(P),
##  psi: Aut(P) -> H~ with kernel R = O_3(Aut(P)), X := psi(T).  We need the groups K with T <= K <= Aut(P), K = O^{3'}(K), T a Sylow 3-subgroup of K,
##  O_3(K/Inn(P)) = 1, such that K/Inn(P) has a strongly 3-embedded subgroup;  psi maps K/Inn(P) isomorphically to K~ := psi(K).
##
##  (1) By 9.1 and 9.2 a non-trivial composition factor of K~ in P/Phi(P) has dimension 4, 5, 6 (T = 3^2) or 6, 7 (T cyclic, with t^3 not trivial on it),
##      and the rank of P is at most 7:  so there is exactly one such factor.  It lies in one F_i, and K~ is trivial on the others (K~ is perfect, or the
##      others have dimension 1).  So X must be trivial on all F_j except one, F_i, of dimension D >= 4;  otherwise there is no K.
##  (2) If H~ induces GL(F_i), the groups K~ are, up to conjugation in N(X), those of ../lists/gl78_table.g:  the K~-module F_i + 1^(8-D) of dimension 8 is
##      one of the modules of the table (S1_C9Table takes off the trivial direct summands).  Otherwise they are enumerated in the kernel of H~ on
##      the other factors by the package (FS_CandidatesInGroup, complete for T = 3^2).
##  (3) The groups K above K~ as in closures3.g:  O = the orbit of T/Inn(P) under psi^-1(N(X)), as a set of classes under R/Inn(P);  a class is given by the
##      pair (n_1,n_2) of the elements above the fixed generators of X, and its canonical representative is found by linear algebra, layer by layer, for
##      both elements at the same time (S1_C9Canon).  The complements of R/Inn(P) in psi^-1(K~)/Inn(P) are found layer by layer from a presentation
##      of K~ (S1_C9Complements);  only those with a Sylow 3-subgroup in O are kept, already in every layer.
##
##  S1_Closures9( S, P )   returns rec( kind := "closures", closures := [ T, K_1, ... ], extra := [] ) or fail (then the older methods are used)
##
S1_C9Tab := rec();;
# the modules of dimension D: rec( name, size, gens, Tgens ), from the modules of dimension 8 with at least 8-D trivial direct summands
S1_C9Table := function( D, type )
    local key, F, res, r, gens, Tg, fix, com, U, v, W, act, one;
    key := Concatenation( String( D ), type ); if IsBound( S1_C9Tab.( key ) ) then return S1_C9Tab.( key ); fi;
    F := GF( 3 ); one := One( F ); res := [];
    for r in GL78 do
        if r.n <> 8 or r.Ttype <> type then continue; fi;
        gens := List( r.gens, m -> m * one ); Tg := List( r.Tgens, m -> m * one );
        fix := NullspaceMat( TransposedMat( Concatenation( List( gens, m -> TransposedMat( m - m^0 ) ) ) ) );
        com := BaseMat( Concatenation( List( gens, m -> m - m^0 ) ) ); U := [];
        for v in fix do if Length( U ) < 8 - D and RankMat( Concatenation( com, U, [ v ] ) ) > RankMat( Concatenation( com, U ) ) then Add( U, v ); fi; od;
        if Length( U ) < 8 - D then continue; fi;
        W := Concatenation( com, BaseSteinitzVectors( IdentityMat( 8, F ), Concatenation( com, U ) ).factorspace );
        act := m -> ImmutableMatrix( F, List( W, w -> SolutionMat( W, w * m ) ) );
        Add( res, rec( name := r.name, size := r.size, gens := List( gens, act ), Tgens := List( Tg, act ) ) );
    od;
    S1_C9Tab.( key ) := res; return res;
end;;

S1_C9Setup := function( S, P )
    local d, N, nat, Q;
    d := S1_C3Setup( S, P ); N := Normalizer( S, P ); nat := NaturalHomomorphismByNormalSubgroup( N, P ); Q := Image( nat );
    d.type := FS38_SylowType( Q );
    d.ts := List( MinimalGeneratingSet( Q ), q -> d.h.to( ConjugatorAutomorphismNC( P, PreImagesRepresentative( nat, q ) ) ) );
    d.bxs := List( d.ts, t -> d.blockOf( d.matOf( d.h.from( t ) ) ) ); d.xs := List( d.ts, t -> ImageElm( d.psi, t ) ); d.X := Group( d.xs, () );
    if List( d.bxs, d.permMat ) <> d.xs then Error( "S1_C9Setup: psi( t )" ); fi;
    d.orders := List( d.xs, Order );
    return d;
end;;

# the groups K~ that contain X, up to conjugation in N_H~(X) (possibly with repetitions), as permutation groups; [] if there are none; or fail
S1_C9Kbars := function( d )
    local F, bl, nt, i, D, rg, pts, rest, Hi, Tm, res, r, g, emb, G0, A, inc, msg, K, gl;
    F := GF( 3 ); bl := j -> [ d.starts[j] .. d.starts[j] + d.dims[j] - 1 ];
    nt := Filtered( [ 1 .. Length( d.dims ) ], j -> ForAny( d.bxs, b -> not IsOne( b{bl( j )}{bl( j )} ) ) );
    if Length( nt ) <> 1 then return []; fi;
    i := nt[1]; D := d.dims[i]; rg := bl( i ); if D < 4 then return []; fi;
    pts := Filtered( [ 1 .. Length( d.points ) ], k -> d.points[k][1] = i ); rest := Difference( [ 1 .. Length( d.points ) ], pts );
    Hi := Action( d.Gp, pts ); gl := Size( GL( D, 3 ) );
    if Size( Hi ) = gl then
        d.how := "table"; Tm := Group( List( d.bxs, b -> ImmutableMatrix( F, b{rg}{rg} ) ) ); res := [];
        emb := function( m ) local e; e := IdentityMat( d.n, F ); e{rg}{rg} := m; return ImmutableMatrix( F, e ); end;
        for r in S1_C9Table( D, d.type ) do
            g := S1_Conj( r.Tgens, Tm ); if g = fail then continue; fi;
            K := Group( List( r.gens, m -> d.permMat( emb( g^-1 * m * g ) ) ), () );
            if Size( K ) <> r.size or not IsSubset( K, d.X ) then Error( "S1_C9Kbars: table" ); fi;
            Add( res, K );
        od;
        return res;
    fi;
    if d.type <> "3^2" then return fail; fi;
    d.how := "package"; if Length( rest ) = 0 then G0 := d.Gp; else G0 := Stabilizer( d.Gp, rest, OnTuples ); fi;
    inc := FS_Diagnostics.incomplete; msg := ShallowCopy( FS_Diagnostics.messages ); FS_Diagnostics.incomplete := false;
    res := FS_CandidatesInGroup( G0, 3, d.X, false, rec() );
    if FS_Diagnostics.incomplete then FS_Diagnostics.incomplete := inc; FS_Diagnostics.messages := msg; return fail; fi;
    FS_Diagnostics.incomplete := inc; A := [];
    for K in res do K := NormalClosure( K, d.X ); if not K in A then Add( A, K ); fi; od;
    return A;
end;;

# canonical representatives of tuples ns = (n_1, ..., n_r) of elements above (x_1, ..., x_r) under conjugation with R (cf. S1_C3Canon);  D.ts = the fixed tuple
S1_C9Image := function( mp, ns, cent )
    local F, basis, ker, i, g, w, b, c, p;
    F := GF( 3 ); basis := []; ker := [];
    for i in [ Length( cent ), Length( cent ) - 1 .. 1 ] do
        g := cent[i]; w := Concatenation( List( ns, n -> ExponentsOfPcElement( mp, Comm( n, g ) ) ) ) * One( F );
        for b in basis do c := w[ b[3] ]; if not IsZero( c ) then w := w - c * b[1]; g := g * b[2]^( -IntFFE( c ) mod 3 ); fi; od;
        p := PositionNonZero( w );
        if p > Length( w ) then Add( ker, g ); else if w[p] <> One( F ) then w := -w; g := g^2; fi; Add( basis, [ w, g, p ] ); fi;
    od;
    return rec( basis := basis, ker := Reversed( ker ) );
end;;
S1_C9Coord := function( D, ns, key, j )
    local res, i, r, k, l;
    res := [];
    for i in [ 1 .. Length( ns ) ] do
        r := D.ts[i]^-1 * ns[i];
        for k in [ 1 .. j-1 ] do l := Length( D.mp[k] ); r := PcElementByExponents( D.mp[k], key[k]{[ (i-1)*l+1 .. i*l ]} )^-1 * r; od;
        Append( res, ExponentsOfPcElement( D.mp[j], r ) );
    od;
    return res * One( GF( 3 ) );
end;;
# upto = number of layers;  returns [ canonical representative, conjugating element, key, pcgs of the centraliser ] or fail (the class is not in O)
S1_C9Canon := function( D, ns, upto )
    local cent, U, key, j, b, r;
    cent := List( Pcgs( D.R ), x -> x ); U := One( D.A ); key := [];
    for j in [ 1 .. upto ] do
        b := S1_C9Image( D.mp[j], ns, cent ); r := S1_C3Reduce( b.basis, S1_C9Coord( D, ns, key, j ), One( D.A ) );
        ns := List( ns, n -> n^r[2] ); U := U * r[2]; cent := List( b.ker, y -> y^r[2] ); Add( key, List( r[1], IntFFE ) );
        if D.prefix <> fail and not key in D.prefix[j] then return fail; fi;
    od;
    return [ ns, U, key, cent ];
end;;

# the orbit O of the class of T/Inn(P) under psi^-1( N_H~(X) ), and W = N_Aut(P)(T)
S1_C9Orbit := function( d )
    local s, Rb, tb, D, N, gens, lifts, act, words, reps, back, keys, sorted, c, i, j, y, sch, conjm, path, W, cent, w, exps;
    s := S1_C3Sect( d, ClosureGroup( d.R, d.ts ) ); Rb := s.sub( d.R ); tb := List( d.ts, s.to );
    D := S1_C3Data( s.G, Rb, tb[1], PCentralSeries( Rb, 3 ) ); D.ts := tb; D.s := s;
    N := Normalizer( d.Gp, d.X ); d.Nt := N; gens := SmallGeneratingSet( N ); lifts := List( gens, g -> PreImagesRepresentative( d.psi, g ) );
    act := List( lifts, g -> S1_C3Act( s, g ) );
    # x_i as a word in the conjugates x_k^g
    exps := Cartesian( List( d.orders, o -> [ 0 .. o-1 ] ) );
    words := List( gens, g -> List( d.xs, x -> First( exps, e -> Product( [ 1 .. Length( e ) ], k -> ( d.xs[k]^g )^e[k] ) = x ) ) );
    c := S1_C9Canon( D, tb, Length( D.mp ) ); cent := List( c[4], y -> y^( c[2]^-1 ) );
    reps := [ c[1] ]; keys := [ c[3] ]; sorted := [ c[3] ]; back := [ [ 0, s.from( c[2] ) ] ]; sch := []; path := [ One( N ) ];
    i := 1;
    while i <= Length( reps ) do
        for j in [ 1 .. Length( gens ) ] do
            y := List( reps[i], act[j] ); y := List( words[j], e -> Product( [ 1 .. Length( e ) ], k -> y[k]^e[k] ) );
            c := S1_C9Canon( D, y, Length( D.mp ) );
            if not c[3] in sorted then
                Add( reps, c[1] ); Add( keys, c[3] ); AddSet( sorted, c[3] ); Add( back, [ i, j, c[2] ] ); Add( path, path[i] * gens[j] );
            else Add( sch, [ i, j, c[2], c[3] ] ); fi;
        od;
        if Length( reps ) > 5000 then return fail; fi;
        i := i + 1;
    od;
    conjm := function( i ) if back[i][1] = 0 then return back[i][2]; fi; return conjm( back[i][1] ) * lifts[ back[i][2] ] * s.from( back[i][3] ); end;
    D.reps := reps; D.keys := keys; D.conjm := conjm; D.len := Length( reps );
    D.prefix := List( [ 1 .. Length( D.mp ) ], j -> Set( keys, k -> k{[ 1 .. j ]} ) );
    sch := List( sch, function( x ) local pos; pos := Position( keys, x[4] );
        return [ path[ x[1] ] * gens[ x[2] ] * path[ pos ]^-1, function() return conjm( x[1] ) * lifts[ x[2] ] * s.from( x[3] ) * conjm( pos )^-1; end ]; end );
    y := S1_C3Collect( N, Length( reps ), d.xs, sch );
    W := Group( Concatenation( GeneratorsOfGroup( d.h.inn ), d.ts, List( cent, s.from ), y ), One( d.h.model ) );
    SetSize( W, Size( d.h.inn ) * 3^Length( cent ) * Size( N ) / Length( reps ) );
    D.W := W;
    return D;
end;;

# the complements of R/Inn(P) in psi^-1(K~)/Inn(P) whose Sylow 3-subgroup above X is in O, up to conjugation in R/Inn(P):
# tuples of elements of the model above the generators of K~, the first ones above d.xs
S1_C9Complements := function( d, cd, Kp )
    local F, gens, U, y, i, k, fp, fg, rels, ev, sols, j, mp, dim, b, exps, new, tup, base, M, s, part, ns, B, comp, c, w, coef, r, one;
    F := GF( 3 ); gens := ShallowCopy( d.xs ); r := Length( gens ); one := One( d.h.model ); U := fail;
    for i in [ 1 .. 500 ] do y := PseudoRandom( Kp ); if Size( Group( Concatenation( gens, [ y ] ) ) ) = Size( Kp ) then U := y; break; fi; od;
    if U <> fail then Add( gens, U ); else for y in GeneratorsOfGroup( Kp ) do if not y in Group( gens ) then Add( gens, y ); fi; od; fi;
    fp := IsomorphismFpGroupByGenerators( Group( gens ), gens ); fg := FreeGeneratorsOfFpGroup( Range( fp ) ); rels := RelatorsOfFpGroup( Range( fp ) );
    ev := tup -> List( rels, x -> MappedWord( x, fg, tup ) );
    sols := [ Concatenation( d.ts, List( gens{[ r+1 .. Length( gens ) ]}, g -> PreImagesRepresentative( d.psi, g ) ) ) ];
    for j in [ 1 .. Length( cd.mp ) ] do
        mp := cd.mp[j]; dim := Length( mp ); b := List( mp, cd.s.from ); exps := y -> ExponentsOfPcElement( mp, cd.s.to( y ) ) * One( F ); new := [];
        for tup in sols do
            base := List( ev( tup ), exps ); M := [];
            for i in [ 1 .. Length( tup ) ] do for k in [ 1 .. dim ] do s := ShallowCopy( tup ); s[i] := s[i] * b[k]; Add( M, Concatenation( List( ev( s ), exps ) - base ) ); od; od;
            part := SolutionMat( M, -Concatenation( base ) ); if part = fail then continue; fi;
            ns := NullspaceMat( M );
            B := Filtered( List( b, u -> Concatenation( List( tup, y -> exps( y^-1 * y^u ) ) ) ), v -> not IsZero( v ) );
            if Length( B ) > 0 then comp := BaseSteinitzVectors( ns, BaseMat( B ) ).factorspace; else comp := ns; fi;
            if Length( comp ) > 9 then return fail; fi;
            for c in Tuples( Elements( F ), Length( comp ) ) do
                w := part; for i in [ 1 .. Length( comp ) ] do w := w + c[i] * comp[i]; od; s := [];
                for i in [ 1 .. Length( tup ) ] do
                    y := tup[i]; for k in [ 1 .. dim ] do coef := IntFFE( w[ (i-1)*dim + k ] ); if coef <> 0 then y := y * b[k]^coef; fi; od; Add( s, y );
                od;
                if S1_C9Canon( cd, List( s{[ 1 .. r ]}, cd.s.to ), j ) <> fail then Add( new, s ); fi;
            od;
        od;
        sols := new; if Length( sols ) = 0 then return []; fi; if Length( sols ) > 5000 then return fail; fi;
    od;
    for tup in sols do if not ForAll( ev( tup ), y -> y in d.h.inn ) then Error( "S1_C9Complements: relators" ); fi; od;
    return sols;
end;;

S1_Closures9 := function( S, P )
    local t0, d, h, T, Kbars, cd, L, Kp, res, comps, tup, c, g, K, orders, r, cnt;
    t0 := Runtime();
    if IsElementaryAbelian( P ) or Index( Normalizer( S, P ), P ) <> 9 or Size( P ) / Size( FrattiniSubgroup( P ) ) > 3^7 then return fail; fi;
    d := S1_C9Setup( S, P ); h := d.h; r := Length( d.xs ); T := ClosureGroup( h.inn, d.ts );
    S1_C3Say( "|T| = 9, factors ", d.dims, ", |H~| = ", Size( d.Gp ), ", |R| = ", Size( d.R ), ", |X| = ", Size( d.X ), ", ", Runtime() - t0, " ms" );
    if Size( d.X ) < 9 then return rec( kind := "closures", closures := [ T ], extra := [] ); fi;
    Kbars := S1_C9Kbars( d ); if Kbars = fail then return fail; fi;
    S1_C3Say( "groups K~: ", List( Kbars, Size ), ", ", Runtime() - t0, " ms" );
    if Length( Kbars ) = 0 then return rec( kind := "closures", closures := [ T ], extra := [] ); fi;
    cd := S1_C9Orbit( d ); if cd = fail then Add( S1_C3Log, [ "orbit too long", Size( P ), d.dims ] ); return fail; fi;
    h.closureNT := rec( T := T, W := cd.W );
    S1_C3Say( "|N(X)| = ", Size( d.Nt ), ", classes of T under R/Inn(P): ", cd.len, ", layers of ranks ", List( cd.mp, Length ), ", |W/Inn(P)| = ", Size( cd.W ) / Size( h.inn ), ", ", Runtime() - t0, " ms" );
    L := []; for Kp in Kbars do if not ForAny( L, U -> Size( U ) = Size( Kp ) and IsConjugate( d.Nt, U, Kp ) ) then Add( L, Kp ); fi; od;
    res := []; orders := [];
    for Kp in L do
        cnt := Length( res ); comps := S1_C9Complements( d, cd, Kp );
        if comps = fail then Add( S1_C3Log, [ "complements", Size( P ), d.dims, Size( Kp ) ] ); return fail; fi;
        for tup in comps do
            c := S1_C9Canon( cd, List( tup{[ 1 .. r ]}, cd.s.to ), Length( cd.mp ) ); if c = fail then continue; fi;
            g := cd.s.from( c[2] ) * cd.conjm( Position( cd.keys, c[3] ) )^-1;
            K := Group( Concatenation( GeneratorsOfGroup( h.inn ), List( tup, y -> y^g ) ) );
            if Size( K ) <> Size( h.inn ) * Size( Kp ) or not ForAll( d.ts, t -> t in K ) then Error( "S1_Closures9: wrong group K" ); fi;
            Add( res, K );
        od;
        Add( orders, [ Size( Kp ), Length( res ) - cnt ] );
        S1_C3Say( "K~ of order ", Size( Kp ), ": ", Length( comps ), " complements, ", Length( res ) - cnt, " groups K, ", Runtime() - t0, " ms" );
    od;
    Add( S1_C3Log, [ "done", Size( P ), d.dims, orders, Runtime() - t0 ] );
    return rec( kind := "closures", closures := Concatenation( [ T ], res ), extra := [] );
end;;

# the source of the candidates for P not elementary abelian (see the hook in closures3.g)
S1_ClosuresFor3 := S1_ClosuresFor;;
S1_ClosuresFor := function( S, P )
    if Index( Normalizer( S, P ), P ) = 9 and Size( P ) >= 3^7 then return S1_Closures9( S, P ); fi;
    return S1_ClosuresFor3( S, P );
end;;
