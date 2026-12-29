#############################################################################
##  small.g   small members of E* that are not normal in S (REDUCTION.md, Section 3, B7):  P = V x K, V = 3^2, S = Q K or Q K <b> with
##            Q = [ S, t ] of maximal class.  Necessary conditions that need no automorphism group:
##  SM_J( S )            the maximal subgroups J = C_S( w ), w in Z_2( S ), w^3 = 1, such that S/J acts on J/Phi( J ) with exactly one
##                       non-trivial Jordan block; list of records rec( J, ws ), ws = representatives of these w modulo Z( S ) up to inversion
##  SM_IsPossible( S, N, C )   can C (with |N:C| = 3, N = N_S( C )) be such a subgroup P ?
##  SM_TypeB( S, W, E )  the subgroups P of this kind (up to conjugacy) that do not contain W and are not contained in E
##
SM_OneBlock := function( S, J )
    local pc, x, m, r1, r2, one;
    one := One( GF( 3 ) ); pc := ModuloPcgs( J, FrattiniSubgroup( J ) ); x := First( GeneratorsOfGroup( S ), g -> not g in J );
    m := List( pc, g -> ExponentsOfPcElement( pc, g^x ) * one ) - IdentityMat( Length( pc ), GF( 3 ) );
    r1 := RankMat( m ); if r1 = 0 or r1 > 2 then return false; fi;
    r2 := RankMat( m * m ); return r2 = r1 - 1;
end;;
SM_J := function( S )
    local Z, q, Q, CZ, pcz, res, e, l, w, J, r, z3, c, i, k, gS, om;
    if IsBound( S!.smJ ) then return S!.smJ; fi;
    Z := Center( S ); res := []; gS := GeneratorsOfGroup( S );
    q := NaturalHomomorphismByNormalSubgroup( S, Z ); Q := Image( q ); CZ := Center( Q );
    z3 := Subgroup( Z, List( GeneratorsOfGroup( Z ), z -> z^3 ) );      # the cubes of Z( S )
    pcz := Pcgs( CZ ); k := Length( pcz );
    for e in Tuples( [ 0 .. 2 ], k ) do
        l := First( e, a -> a <> 0 ); if l = fail or l = 2 then continue; fi;
        w := PreImagesRepresentative( q, PcElementByExponentsNC( pcz, e ) );
        c := Filtered( List( gS, g -> Comm( w, g ) ), y -> not IsOne( y ) );
        if Length( c ) = 0 or ForAny( c, y -> y <> c[1] and y <> c[1]^2 ) or c[1]^3 <> One( S ) then continue; fi;       # |[ w, S ]| = 3
        if not w^3 in z3 then continue; fi;             # ( w z )^3 = w^3 z^3 = 1 for some z in Z( S )
        J := Centralizer( S, w ); r := First( res, r -> r.J = J );
        if r <> fail then Add( r.ws, w ); else Add( res, rec( J := J, ws := [ w ] ) ); fi;
    od;
    res := Filtered( res, r -> SM_OneBlock( S, r.J ) );
    S!.smJ := res; return res;
end;;
SM_IsPossible := function( S, N, C )
    local l, r, O, d;
    l := SM_J( S ); if Length( l ) = 0 then return false; fi;
    O := Omega( Center( C ), 3 );
    for r in l do
        if IsSubset( r.J, O ) or not ForAny( r.ws, w -> w in N and not w in C ) then continue; fi;
        for d in O do if not d in r.J and Size( Centralizer( S, d ) ) = Size( C ) then return true; fi; od;
    od;
    return false;
end;;
# the S-classes (up to inversion) of the elements x of order 3 in S \ J with their centralisers; T with a pcgs through the refined lower central
# series (V5_Adapt), k0 = number of pcgs elements above T'
SM_Classes := function( T, J, k0, n )
    local g, cls, e, x, i, new, y, C, lam, p, j, c0, C1, full, d0, inA, l;
    g := Pcgs( T ); full := AsList( g ); cls := []; inA := function( y, i ) return DepthOfPcElement( g, y ) > i; end;
    d0 := First( full, a -> not a in J );
    for e in Tuples( [ 0 .. 2 ], k0 ) do
        x := PcElementByExponentsNC( g, Concatenation( e, ListWithIdenticalEntries( n - k0, 0 ) ) );
        if x * d0^-1 in J then Add( cls, [ x, full ] ); fi;
    od;
    for i in [ k0 .. n ] do
        if i > k0 then
            new := [];
            for y in cls do
                x := y[1]; C := y[2]; lam := List( C, c -> ExponentOfPcElement( g, Comm( x, c ), i ) );
                p := 0; for j in [ 1 .. Length( lam ) ] do if lam[j] <> 0 then p := j; fi; od;
                if p = 0 then Add( new, y ); Add( new, [ x * g[i], C ] ); Add( new, [ x * g[i]^2, C ] );
                else
                    c0 := C[p]; C1 := [];
                    for j in [ 1 .. Length( C ) ] do if j <> p then
                        if lam[j] = 0 then Add( C1, C[j] ); elif lam[j] = lam[p] then Add( C1, C[j] * c0^2 ); else Add( C1, C[j] * c0 ); fi;
                    fi; od;
                    Add( new, [ x, C1 ] );
                fi;
            od;
            cls := new;
        fi;
        cls := Filtered( cls, y -> inA( y[1]^3, i ) );
    od;
    return cls;
end;;
SM_TypeB := function( T, W, E, k0, n )
    local res, r, cl, y, P, N;
    res := [];
    if Sum( V5_Blocks( T, W ) ) <> 1 then return res; fi;       # Lemma V (b): one non-trivial Jordan block on W
    for r in SM_J( T ) do
        cl := SM_Classes( T, r.J, k0, n );
        for y in cl do
            if y[1] in E then continue; fi;
            P := SubgroupNC( T, y[2] ); if IsSubset( P, W ) then continue; fi;
            N := Normalizer( T, P ); if Index( N, P ) <> 3 or N = T then continue; fi;
            if not ForAny( r.ws, w -> w in N and not w in P ) then continue; fi;
            # W normalises P only modulo C_W( d ): N_W( P ) not in P
            if ForAll( GeneratorsOfGroup( Intersection( N, W ) ), w -> w in P ) then continue; fi;
            if not T1_Small32( N, P ) then continue; fi;
            Add( res, P );
        od;
    od;
    return res;
end;;
