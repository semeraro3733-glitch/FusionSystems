# flaglift_class.g (25 December 2026, helper B): FS39_FlagLift of scripts/flag_closures.g with a third way to find the
# complements, through the class of t under R = O_3(G).  To be read after scripts/stage2_wq.g.  Written by
# make_flaglift_class.py from scripts/flag_closures.g (sha256-16 477af9e4e2ed0786): the same text with one branch added.
# The branch is reached only where the text as it is would take the coset route with more than FS39_FLAG_CONJ_MINCOSETS
# cosets, that is where C = C_R(Dt) has more than FS39_FLAG_CONJ_MAXC elements, and only if the class of t under R has at
# most maxorb elements (the bound of the breadth-first searches); every other call runs as before.
# Reason: p3.21840, |R| = 3^21, |C| = 3^11: RightTransversal( R, C ) had not returned after 39 minutes.  The class of t
# under R has 729 elements.
#   The coset C r passes iff n = t_j^(r^-1) lies in N.  The element n depends only on the coset r C_R(t_j), it runs
# through the class of t_j under R, and c in C on the left of r replaces n by n^(c^-1).  So the C_R(t_j)-orbits of cosets
# that pass correspond to the C-classes of the elements of N in the class of t_j under R, which is the class of t under R
# moved by a_j (R is normal).  For a representative n = t_j^u, u in R, the complement is ( Dt <n> )^(u^-1), as in the
# lift by elements (whose C-orbits on n0 C that pass are the same): |R : C_R(t)| elements instead of |C|.
if not IsBound( FS39_FLAG_CLASSROUTE ) then FS39_FLAG_CLASSROUTE := true; fi;
# the class of t under R, breadth first, with a Schreier vector: t^(conj( k )) = orb[k] (as in the lift by elements)
FS39_RClass := function( R, t )
    local rgens, cls, i, k, y;
    rgens := GeneratorsOfGroup( R );
    cls := rec( orb := [ t ], parent := [ 0 ], gen := [ 0 ], dict := NewDictionary( t, true ), big := false );
    AddDictionary( cls.dict, t, 1 );
    i := 1;
    while i <= Length( cls.orb ) do
        for k in [ 1 .. Length( rgens ) ] do
            y := cls.orb[i]^rgens[k];
            if LookupDictionary( cls.dict, y ) = fail then
                Add( cls.orb, y ); Add( cls.parent, i ); Add( cls.gen, k ); AddDictionary( cls.dict, y, Length( cls.orb ) );
            fi;
        od;
        i := i + 1;
    od;
    cls.conj := function( k )
        local path, u, g;
        path := [];
        while k > 1 do Add( path, cls.gen[k] ); k := cls.parent[k]; od;
        u := One( R );
        for g in Reversed( path ) do u := u * rgens[g]; od;
        return u;
    end;
    return cls;
end;

FS39_FlagLift := function( G, R, psi, Kbars, t )
    local lcls, p, Gm, x, A, CA, tr, aj, reps, res, other, Kbar, Ds, D, OK, OD, primes, Dt, N, C, trRC, j, CRt, act, o, r, K, covered, i, n0, orbs, u, orb, conj, dict, rgens, big, g, y, k,
          Q, isoQ, Rpc, tpc, m, u0, cls, maxorb, usepc, Qpc, ki, origin;
    p := 3;
    Gm := Range( psi );
    x := ImageElm( psi, t );
    A := PreImage( psi, Centralizer( Gm, x ) );
    CA := Centralizer( A, t );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    aj := List( tr, a -> a );
    reps := List( aj, a -> t^a );
    # the largest class kept by the breadth-first searches (FS39_FLAG_CLASS_MAXBYTES)
    maxorb := Minimum( FS39_FLAG_CONJ_MAXORBIT, Int( FS39_FLAG_CLASS_MAXBYTES / ( MemoryUsage( t ) + 64 ) ) );
    usepc := FS39_FLAG_PCCONJ;
    if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
        Print( "#FLAG lift: |A| = ", Size( A ), ", |C_A(t)| = ", Size( CA ), ", ", Length( reps ), " conjugates t_j, |R| = ", Size( R ), "\n" );
    fi;
    res := []; other := []; origin := [];
    Q := fail; cls := fail; lcls := fail;
    for ki in [ 1 .. Length( Kbars ) ] do
        Kbar := Kbars[ki];
        if Size( Kbar ) = p then continue; fi;
        Ds := Filtered( NormalSubgroups( Kbar ), X -> Size( X ) mod p <> 0 );
        D := Ds[ PositionMaximum( List( Ds, Size ) ) ];
        if Size( D ) = 1 or Size( Kbar ) <> Size( D ) * p then Add( other, [ Kbar, ki ] ); continue; fi;
        OK := PreImage( psi, Kbar );
        OD := PreImage( psi, D );
        primes := PrimeDivisors( Size( D ) );
        if Length( primes ) = 1 then Dt := SylowSubgroup( OD, primes[1] ); else Dt := HallSubgroup( OD, primes ); fi;
        if Dt = fail or Size( Dt ) <> Size( D ) then Error( "FS39_FlagLift: no complement of R over O_3'(Kbar)" ); fi;
        N := Normalizer( OK, Dt );
        C := Intersection( N, R );
        if Size( N ) / Size( C ) <> Size( Kbar ) then Error( "FS39_FlagLift: |N_OK(Dt) : C_R(Dt)| <> |Kbar|" ); fi;
        if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
            Print( "#FLAG lift: Kbar of order ", Size( Kbar ), ", |D| = ", Size( D ), ", |R : C_R(Dt)| = ", Index( R, C ), ", bound ", FS_Options.liftDirectBound, "\n" );
        fi;
        if FS39_FLAG_CONJ and Index( R, C ) * Length( reps ) > FS39_FLAG_CONJ_MINCOSETS and Size( C ) <= FS39_FLAG_CONJ_MAXC then
            # the same complements through the elements instead of the cosets: a coset C r passes iff
            # n = t_j^(r^-1) lies in N; such n lie in the coset n0 C of C in N mapping to psi(t_j) = x,
            # and two of them belong to the same C_R(t_j)-orbit of cosets iff they are conjugate under C.
            # So: the orbits of C on n0 C (conjugation), and for a representative n the test whether
            # n = t_j^u with u in R; then Dt^(u^-1) <t_j> = ( Dt <n> )^(u^-1) is the complement of that
            # orbit.  |C| elements instead of |R : C| cosets (r5c4.189: 3^6 against 3^15).
            n0 := First( RightTransversal( N, C ), y -> ImageElm( psi, y ) = x );
            if n0 = fail then Error( "FS39_FlagLift: no element of N_OK(Dt) over psi(t)" ); fi;
            orbs := Orbits( C, List( AsList( C ), c -> n0 * c ), OnPoints );
            if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                Print( "#FLAG lift by elements: |C| = ", Size( C ), ", ", Length( orbs ), " C-orbits on n0 C\n" );
            fi;
            if FS39_FLAG_PCCONJ and Q = fail then
                # <R, t> is a 3-group (R = O_3(G) is normal, t has order 3): its pc image, where
                # RepresentativeAction works down a pc series; the conjugates t_j = t^(a_j) are
                # treated through n^(a_j^-1), as R^(a_j) = R
                Q := ClosureGroup( R, t ); isoQ := IsomorphismPcGroup( Q ); Qpc := Image( isoQ );
                Rpc := Image( isoQ, R ); tpc := ImageElm( isoQ, t );
                if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                    Print( "#FLAG lift by elements: pc image of <R, t> of order ", Size( Q ), "\n" );
                fi;
            fi;
            if FS39_FLAG_ONECLASS and cls = fail then
                # the class of t under R (breadth first), once, with a Schreier vector (the parent
                # and the generator of each member) instead of a conjugating element per member
                rgens := GeneratorsOfGroup( R );
                cls := rec( orb := [ t ], parent := [ 0 ], gen := [ 0 ], dict := NewDictionary( t, true ), big := false );
                AddDictionary( cls.dict, t, 1 );
                i := 1;
                while i <= Length( cls.orb ) and not cls.big do
                    for k in [ 1 .. Length( rgens ) ] do
                        y := cls.orb[i]^rgens[k];
                        if LookupDictionary( cls.dict, y ) = fail then
                            Add( cls.orb, y ); Add( cls.parent, i ); Add( cls.gen, k ); AddDictionary( cls.dict, y, Length( cls.orb ) );
                        fi;
                    od;
                    if Length( cls.orb ) > maxorb then cls.big := true; fi;
                    i := i + 1;
                od;
                # the conjugating element of member k: t^(conj(k)) = orb[k]
                cls.conj := function( k )
                    local path, u, g;
                    path := [];
                    while k > 1 do Add( path, cls.gen[k] ); k := cls.parent[k]; od;
                    u := One( R );
                    for g in Reversed( path ) do u := u * rgens[g]; od;
                    return u;
                end;
                if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                    Print( "#FLAG lift by elements: class of t under R: ", Length( cls.orb ), " elements (too large: ", cls.big, ")\n" );
                fi;
                # a class above the bound: its elements are not kept, and the tests go to the pc image
                if cls.big then cls.orb := []; cls.parent := []; cls.gen := []; cls.dict := fail; fi;
            fi;
            if FS39_FLAG_ONECLASS and cls.big and not usepc then
                usepc := true;
                Info( InfoFusionSystems, 2, "FS39_FlagLift: the class of t under R has more than ", maxorb, " elements; R-conjugacy in the pc image of <R, t>" );
            fi;
            if usepc and Q = fail then
                Q := ClosureGroup( R, t ); isoQ := IsomorphismPcGroup( Q ); Qpc := Image( isoQ );
                Rpc := Image( isoQ, R ); tpc := ImageElm( isoQ, t );
                if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                    Print( "#FLAG lift by elements: pc image of <R, t> of order ", Size( Q ), " (after the class)\n" );
                fi;
            fi;
            for j in [ 1 .. Length( reps ) ] do
                if FS39_FLAG_ONECLASS and not cls.big then
                    # n = o[1] is R-conjugate to t_j = t^(a_j) iff m = n^(a_j^-1) is in the class of t;
                    # if t^c = m (c = cls.conj[k] in R), then t_j^(c^(a_j)) = n
                    for o in orbs do
                        m := o[1]^( aj[j]^-1 );
                        k := LookupDictionary( cls.dict, m );
                        if k = fail then continue; fi;
                        u := cls.conj( k )^aj[j];
                        if reps[j]^u <> o[1] then Error( "FS39_FlagLift: wrong conjugating element (one class)" ); fi;
                        K := ( ClosureGroup( Dt, o[1] )^( u^-1 ) )^( aj[j]^-1 );
                        if not t in K then Error( "FS39_FlagLift: t not in the lifted closure (elements, one class)" ); fi;
                        if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
                    od;
                    continue;
                fi;
                if usepc then
                    # n = o[1] is R-conjugate to t_j = t^(a_j) iff m = n^(a_j^-1) is R-conjugate to t
                    # (then m lies in Q); for t^(u0) = m, u = u0^(a_j) has t_j^u = n
                    for o in orbs do
                        m := o[1]^( aj[j]^-1 );
                        if not m in Q then continue; fi;
                        if FS39_FLAG_PC_QCONJ then
                            u0 := FS39_RConjInQ( Qpc, Rpc, tpc, ImageElm( isoQ, m ) );
                        else
                            u0 := RepresentativeAction( Rpc, tpc, ImageElm( isoQ, m ), OnPoints );
                        fi;
                        if u0 = fail then continue; fi;
                        u := PreImagesRepresentative( isoQ, u0 )^aj[j];
                        if reps[j]^u <> o[1] then Error( "FS39_FlagLift: wrong conjugating element (pc)" ); fi;
                        K := ( ClosureGroup( Dt, o[1] )^( u^-1 ) )^( aj[j]^-1 );
                        if not t in K then Error( "FS39_FlagLift: t not in the lifted closure (elements, pc)" ); fi;
                        if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
                    od;
                    continue;
                fi;
                # the class of t_j under R, with a conjugating element for each member (breadth first,
                # |R : C_R(t_j)| elements); then each test is a look-up.  If the class is larger than
                # FS39_FLAG_CONJ_MAXORBIT, RepresentativeAction is used instead.
                orb := [ reps[j] ]; conj := [ One( R ) ];
                dict := NewDictionary( reps[j], true ); AddDictionary( dict, reps[j], 1 );
                rgens := GeneratorsOfGroup( R ); i := 1; big := false;
                while i <= Length( orb ) and not big do
                    for g in rgens do
                        y := orb[i]^g;
                        if LookupDictionary( dict, y ) = fail then
                            Add( orb, y ); Add( conj, conj[i] * g ); AddDictionary( dict, y, Length( orb ) );
                        fi;
                    od;
                    if Length( orb ) > maxorb then big := true; fi;
                    i := i + 1;
                od;
                if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                    Print( "#FLAG lift by elements: class of t_", j, " under R: ", Length( orb ), " elements (too large: ", big, ")\n" );
                fi;
                for o in orbs do
                    if big then
                        u := RepresentativeAction( R, reps[j], o[1], OnPoints );
                    else
                        k := LookupDictionary( dict, o[1] );
                        if k = fail then u := fail; else u := conj[k]; fi;
                    fi;
                    if u = fail then continue; fi;
                    if reps[j]^u <> o[1] then Error( "FS39_FlagLift: wrong conjugating element" ); fi;
                    K := ( ClosureGroup( Dt, o[1] )^( u^-1 ) )^( aj[j]^-1 );
                    if not t in K then Error( "FS39_FlagLift: t not in the lifted closure (elements)" ); fi;
                    if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
                od;
            od;
            continue;
        fi;
        if FS39_FLAG_CONJ and FS39_FLAG_CLASSROUTE and Index( R, C ) * Length( reps ) > FS39_FLAG_CONJ_MINCOSETS then
            # (|C| > FS39_FLAG_CONJ_MAXC here) through the class of t under R
            if lcls = fail then lcls := Size( R ) / Size( Centralizer( R, t ) ); fi;
            if lcls <= maxorb then
                if cls = fail or cls.big then cls := FS39_RClass( R, t ); fi;
                if Length( cls.orb ) <> lcls then Error( "FS39_FlagLift: the class of t under R has the wrong length" ); fi;
                for j in [ 1 .. Length( reps ) ] do
                    orb := [];
                    for m in cls.orb do y := m^aj[j]; if y in N then Add( orb, y ); fi; od;
                    orbs := Orbits( C, orb, OnPoints );
                    if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                        Print( "#FLAG lift by the class: |C| = ", Size( C ), ", class of t under R: ", lcls, " elements, ",
                               Sum( orbs, Length ), " of the class of t_", j, " in N, ", Length( orbs ), " C-classes\n" );
                    fi;
                    for o in orbs do
                        k := LookupDictionary( cls.dict, o[1]^( aj[j]^-1 ) );
                        u := cls.conj( k )^aj[j];
                        if reps[j]^u <> o[1] then Error( "FS39_FlagLift: wrong conjugating element (class)" ); fi;
                        K := ( ClosureGroup( Dt, o[1] )^( u^-1 ) )^( aj[j]^-1 );
                        if not t in K then Error( "FS39_FlagLift: t not in the lifted closure (class)" ); fi;
                        if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
                    od;
                od;
                continue;
            fi;
        fi;
        if Index( R, C ) * Length( reps ) > FS_Options.liftDirectBound then Add( other, [ Kbar, ki ] ); continue; fi;
        trRC := RightTransversal( R, C );
        act := function( i, c ) return PositionCanonical( trRC, trRC[i] * c ); end;
        for j in [ 1 .. Length( reps ) ] do
            # every coset C r is tested (as in the package), but when one passes, its whole
            # C_R(t_j)-orbit is marked, so that one complement is formed per orbit
            CRt := Centralizer( R, reps[j] );
            covered := BlistList( [ 1 .. Length( trRC ) ], [] );
            for i in [ 1 .. Length( trRC ) ] do
                if covered[i] then continue; fi;
                r := trRC[i];
                if not reps[j]^( r^-1 ) in N then continue; fi;
                for o in Orbit( CRt, i, act ) do covered[o] := true; od;
                K := ( ClosureGroup( Dt^r, reps[j] ) )^( aj[j]^-1 );
                if not t in K then Error( "FS39_FlagLift: t not in the lifted closure" ); fi;
                if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
            od;
        od;
    od;
    if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
        Print( "#FLAG lift: ", Length( res ), " complements by the coset method, ", Length( other ), " closures passed to FS_LiftClosures\n" );
    fi;
    # (the closures passed to the package one at a time, so that the origin of each lift is known)
    for o in other do
        K := FS_LiftClosures( G, R, psi, [ o[1] ], t );
        Append( res, K ); Append( origin, ListWithIdenticalEntries( Length( K ), o[2] ) );
    od;
    FS39_FlagLiftOrigin := origin;
    return res;
end;
Print( "#CLASSROUTE flaglift_class.g read: FS39_FLAG_CLASSROUTE = ", FS39_FLAG_CLASSROUTE, "\n" );
