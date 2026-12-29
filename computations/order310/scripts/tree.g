#############################################################################
##
##  tree.g   the saturated fusion systems with a given Borel subgroup, essential subgroups treated in decreasing order
##           (REDUCTION.md, Section 11);  read by stages.g after closures3.g
##
##  FS_FusionSystemsForBorel of the package first lists all automizer candidates of every proto-essential subgroup and then goes through the
##  product of these lists.  For |S| = 3^10 the lists are long (729 candidates for one subgroup of order 3^9 in the first example), although most
##  of the members are equivalent under automorphisms of S.  Here the choices are made one after the other, and the symmetry is used at once.
##
##  Let F be saturated on S with O_3(F) = 1 and O^3(F) = F, and let Aut_F(S) be given.  Let P_1, P_2, ... be representatives of the classes of
##  proto-essential subgroups under N_F(S), |P_1| >= |P_2| >= ...  Every F-class of essential subgroups has a fully normalised member, and it is
##  one of the P_j up to N_F(S)-conjugacy.  Let J be the set of all j with P_j essential and fully normalised in F, A_j = Aut_F(P_j),
##  T_j = Aut_S(P_j), and F_j = < Aut_F(S), A_i : i in J, i < j >.  Let j be in J and N = N_S(P_j).
##  (1) Aut_F(N) = Aut_(F_j)(N):  by Alperin's theorem the F-automorphisms of N are composites of restrictions of automorphisms of S and of fully
##      normalised essential subgroups of order >= |N| > |P_j|.
##  (2) N_(A_j)(T_j) = Res_j := the restriction to P_j of the stabiliser of P_j in Aut_F(N):  P_j is receptive, so the elements of N_(A_j)(T_j)
##      extend to N.  In particular Res_j/T_j has order prime to 3.
##  (3) A_j = K_j Res_j with K_j = O^3'(A_j) (Frattini argument), N_(K_j)(T_j) <= Res_j, and K_j is normalised by Res_j.
##  So A_j is one of finitely many groups that depend only on the choices made before, and F is found at a leaf of the tree with the branches
##  "P_j is not in J" and "Aut_F(P_j) = A" for the candidates A of (3).  Isomorphic systems may be dropped: the stabiliser of the choices made so
##  far in N_Aut(S)(Aut_F(S)) acts on the candidates at P_j, and one candidate of each orbit is enough.  At the leaves the focal subgroup and O_3(F)
##  are tested with the functions of the package, and the saturation with the test of saturation.g.
##
##  The candidates:  W = N_Aut(P)(T), K one of the closures (up to W-conjugacy), R = N_W(K).  The groups K^w, w in W, normalised by Res correspond
##  to the cosets R w fixed by Res, i.e. by a complement Q of T in Res (T is normal in W).  Let U = O_3(W).  If the orbit R U w is fixed by Q, then
##  it contains a coset R v_0 fixed by Q, and the fixed cosets in it are the R v_0 c, c in C_U(Q) (Glauberman's lemma; the argument is written out
##  in the package at FS_MaxenoughCoprimeCandidates).  The condition N_K(T)^(v_0 c) <= Res does not depend on c, because c normalises T Q.
##  All computations are made in W/Inn(P), or in U Res/Inn(P) if W is not soluble, as pc groups.
##
##  Symmetry and exactness (REDUCTION.md, 11.4).  G_0 := N_Aut(S)(Aut_F(S)) acts on the systems with this group Aut_F(S).  A system F is described by f(j) = Aut_F(P_j)
##  for j in J and f(j) = "none" for the other j.  Order these functions by the first place where they differ: a group is smaller than "none", and groups are ordered
##  as in the list of candidates, which depends only on the choices made before.  It is enough to find the smallest member of each orbit of G_0:
##  (V)  at P_j, choice A:  dropped if some g in G_0 fixes the groups chosen so far and the class j and maps A to a group before A in the list;
##  (C)  at P_j, choice "a group":  dropped if some g in G_0 fixes the groups chosen so far and maps the class j to a class i < j;
##  (L)  at a leaf with the set C of chosen classes:  dropped if some g in G_0 maps C to C', the first place i where C and C' differ is in C', and for the chosen classes
##       before i the list of candidates had only one member;
##  (X)  a leaf whose choices are not the function f of the system F that they generate is dropped (F is found at the leaf of its own function f):  some P_k is F-conjugate to a chosen
##       P_i, |N_S(P_k)| = |N_S(P_i)| and k is not chosen, or Aut_F(P_i) is larger than the chosen group, or P_i is not F-centric or not fully normalised.
##  (N)  at P_j:  necessary conditions for a candidate in W/O_3(W), tested before anything else (S1_TQuick);  for P_j normal in S this is done before the tree is started;
##  (O)  with the classes chosen so far and those that can still be chosen the focal subgroup cannot be S, or O_3(F) is not trivial (hopeless, S1_TDead): the branch is dropped.
##  Two leaves that are left are isomorphic only if an element of G_0 maps the set C of the first one to that of the second one and the orders of the groups agree;
##  the isomorphism test of the package is used only for such pairs.
if not IsBound( S1_T_INFO ) then S1_T_INFO := false; fi;
S1_TStat := rec( nodes := 0, leaves := 0, tested := 0, cands := 0, big := 0, dropC := 0, dropL := 0, dropX := 0, iso := 0, pre := 0, pre2 := 0 );;
S1_TSay := function( arg ) if S1_T_INFO then CallFuncList( Print, Concatenation( [ "#T " ], arg, [ "\n" ] ) ); fi; end;;

S1_TGens := function( G ) if IsPcGroup( G ) then return List( Pcgs( G ), y -> y ); else return GeneratorsOfGroup( G ); fi; end;;

# chi: W -> the permutation group on the vectors of the W-composition factors of P/Phi(P); its kernel is U = O_3(W) (W a subgroup of the model);
# perm: the same for an automorphism of P that normalises T
S1_TChi := function( P, h, W )
    local F, phi, V, pv, n, reps, matOf, gens, mats, B, dims, starts, bas, binv, pts, permOf, imgs, G, chi, i;
    F := GF( 3 ); phi := NaturalHomomorphismByNormalSubgroup( P, FrattiniSubgroup( P ) ); V := Image( phi ); pv := Pcgs( V ); n := Length( pv );
    reps := List( pv, v -> PreImagesRepresentative( phi, v ) );
    matOf := a -> ImmutableMatrix( F, List( reps, r -> ExponentsOfPcElement( pv, ImagesRepresentative( phi, ImagesRepresentative( a, r ) ) ) * One( F ) ) );
    gens := Filtered( GeneratorsOfGroup( W ), g -> not IsOne( g ) );
    mats := List( gens, g -> matOf( h.from( g ) ) );
    B := MTX.BasesCompositionSeries( GModuleByMats( mats, n, F ) );
    dims := List( [ 2 .. Length( B ) ], i -> Length( B[i] ) - Length( B[i-1] ) );
    bas := []; for i in [ 2 .. Length( B ) ] do Append( bas, BaseSteinitzVectors( List( B[i], ShallowCopy ), List( B[i-1], ShallowCopy ) ).factorspace ); od;
    bas := ImmutableMatrix( F, bas ); binv := bas^-1;
    starts := List( [ 1 .. Length( dims ) ], i -> Sum( dims{[ 1 .. i-1 ]} ) + 1 );
    pts := Set( Concatenation( List( [ 1 .. Length( dims ) ], k -> List( Filtered( AsList( F^dims[k] ), v -> not IsZero( v ) ), v -> [ k, Immutable( v ) ] ) ) ) );
    permOf := function( mat )
        local mm, bl;
        mm := bas * mat * binv; bl := List( [ 1 .. Length( dims ) ], k -> mm{[ starts[k] .. starts[k] + dims[k] - 1 ]}{[ starts[k] .. starts[k] + dims[k] - 1 ]} );
        return PermList( List( pts, p -> PositionSorted( pts, [ p[1], Immutable( p[2] * bl[ p[1] ] ) ] ) ) );
    end;
    imgs := List( mats, permOf ); G := Group( imgs, () );
    chi := GroupHomomorphismByImagesNC( W, G, gens, imgs );
    return rec( chi := chi, U := Kernel( chi ), G := G, perm := a -> permOf( matOf( a ) ) );
end;;

# the data of an Aut(S)-class of proto-essential subgroups: P the representative, cc its automizer candidates
S1_TData := function( S, P, cc )
    local h, D, K, d, x, t0;
    t0 := Runtime(); h := FS_AutHandle( P );
    D := rec( P := P, h := h, cc := cc, T := ClosureGroup( h.inn, FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) ) ) );
    if not ( IsRecord( cc ) and IsBound( cc.kind ) and cc.kind = "closures" and Length( cc.extra ) = 0 ) then D.kind := "package"; return D; fi;
    D.kind := "closures";
    if IsBound( h.closureNT ) and h.closureNT.T = D.T then D.W := h.closureNT.W;
    else D.W := Normalizer( h.model, D.T ); h.closureNT := rec( T := D.T, W := D.W ); fi;
    x := S1_TChi( P, h, D.W ); D.chi := x.chi; D.U := x.U; D.Wt := x.G; D.perm := x.perm;
    if IsSolvableGroup( D.Wt ) then D.sec := S1_C3Sect( D, D.W ); fi;
    D.K := [];
    for K in cc.closures do
        if Size( K ) = Size( D.T ) then continue; fi;
        if HasFSClosureData( K ) then d := FSClosureData( K ); else d := rec( R := Normalizer( D.W, K ), Qs := rec() ); SetFSClosureData( K, d ); fi;
        if not IsBound( d.NKT ) then d.NKT := Normalizer( K, D.T ); fi;
        x := rec( K := K, R := d.R, NKT := d.NKT, gK := GeneratorsOfGroup( K ) );
        x.chiR := RestrictedMapping( D.chi, x.R ); x.Rt := Image( x.chiR ); x.RU := Kernel( x.chiR );
        x.tr := RightTransversal( D.Wt, x.Rt ); x.nkt := Filtered( List( GeneratorsOfGroup( x.NKT ), y -> ImageElm( D.chi, y ) ), y -> not IsOne( y ) );
        Add( D.K, x );
    od;
    S1_TSay( "data for |P| = ", Size( P ), ": |W/Inn(P)| = ", Size( D.W ) / Size( h.inn ), ", |U/Inn(P)| = ", Size( D.U ) / Size( h.inn ), ", soluble ", IsBound( D.sec ),
             ", closures ", List( D.K, x -> Size( x.K ) / Size( h.inn ) ), ", |W:RU| ", List( D.K, x -> Length( x.tr ) ), ", ", Runtime() - t0, " ms" );
    return D;
end;;

S1_THall := function( G )
    local pr;
    pr := Difference( PrimeDivisors( Size( G ) ), [ 3 ] );
    if Length( pr ) = 0 then return TrivialSubgroup( G ); elif Length( pr ) = 1 then return SylowSubgroup( G, pr[1] ); else return HallSubgroup( G, pr ); fi;
end;;

# Can there be candidates for the group Res generated by T and the automorphisms auts of P?  Necessary conditions in W/U:  T <= U, and Res/T has order prime to 3, so Res/T is
# isomorphic to its image Q in W/U;  for a candidate with K^w the order of N_K(T)/T divides |Q|, the image of N_K(T)^w lies in Q, and Q lies in the image of N_W(K)^w.
S1_TQuickGroup := function( D, Q )
    local s, x, wt;
    s := Size( Q ); if s mod 3 = 0 then return false; fi;
    for x in D.K do
        if s mod ( Size( x.NKT ) / Size( D.T ) ) <> 0 then continue; fi;
        for wt in x.tr do
            if ForAll( x.nkt, y -> y^wt in Q ) and ForAll( GeneratorsOfGroup( Q ), q -> q^( wt^-1 ) in x.Rt ) then return true; fi;
        od;
    od;
    return false;
end;;
S1_TQuick := function( D, auts ) if D.kind <> "closures" then return true; fi; return S1_TQuickGroup( D, Group( List( auts, D.perm ), () ) ); end;;

# the candidates A with N_A(T) = Res:  rec( list = labels, s = section, group = function( label ), act = function( delta in W normalising Res ) -> function on labels )
# or fail if there are more than S1_T_MAX
S1_T_MAX := 60000;;
S1_TCands := function( D, Res )
    local s, Ub, Rsb, Tb, Q, qs, qt, CU, tdata, list, k, x, i, wt, w, RUw, rq, Y, C, cs, th, g, Stab, ws, RUs, c, natU, y, nn, Rst;
    if ( Size( Res ) / Size( D.T ) ) mod 3 = 0 then return rec( list := [] ); fi;
    if ForAll( D.K, x -> ( Size( Res ) / Size( D.T ) ) mod ( Size( x.NKT ) / Size( D.T ) ) <> 0 ) then return rec( list := [] ); fi;
    if IsBound( D.sec ) then s := D.sec; else s := S1_C3Sect( D, ClosureGroup( D.U, Res ) ); fi;
    Ub := s.sub( D.U ); Rsb := s.sub( Res ); Tb := s.sub( D.T ); Q := S1_THall( Rsb );
    if Size( Q ) * Size( Tb ) <> Size( Rsb ) then Error( "S1_TCands: complement of T in Res" ); fi;
    qs := List( Pcgs( Q ), y -> y ); qt := List( qs, q -> ImageElm( D.chi, s.from( q ) ) );
    Rst := Group( List( GeneratorsOfGroup( Res ), y -> ImageElm( D.chi, y ) ), () );
    CU := Centralizer( Ub, Q ); tdata := S1_C3Data( s.G, Ub, One( s.G ), PCentralSeries( Ub, 3 ) );
    list := []; ws := []; RUs := [];
    for k in [ 1 .. Length( D.K ) ] do
        x := D.K[k]; ws[k] := []; RUs[k] := [];
        if ( Size( Res ) / Size( D.T ) ) mod ( Size( x.NKT ) / Size( D.T ) ) <> 0 then continue; fi;
        for i in [ 1 .. Length( x.tr ) ] do
            wt := x.tr[i];
            if not ForAll( qt, q -> q^( wt^-1 ) in x.Rt ) then continue; fi;
            w := PreImagesRepresentative( D.chi, wt ); ws[k][i] := w; RUw := s.sub( x.RU^w ); RUs[k][i] := RUw;
            rq := List( qt, q -> PreImagesRepresentative( x.chiR, q^( wt^-1 ) )^w );
            Y := ClosureGroup( RUw, List( rq, s.to ) ); C := S1_THall( Y );
            if Size( C ) <> Size( Q ) then Error( "S1_TCands: no complement of U in U Q inside R^w" ); fi;
            # g in U with qs[l]^g = the element of C that is congruent to qs[l] modulo U
            if Length( qs ) = 0 then g := One( s.G ); else
                cs := List( Pcgs( C ), y -> y ); natU := NaturalHomomorphismByNormalSubgroup( ClosureGroup( Ub, Q ), Ub );
                th := GroupHomomorphismByImagesNC( Image( natU ), C, List( cs, y -> ImageElm( natU, y ) ), cs );
                g := S1_C3Transporter( tdata, qs, List( qs, q -> ImageElm( th, ImageElm( natU, q ) ) ) );
            fi;
            # N_K(T)^(w g^-1) <= Res ?
            nn := List( GeneratorsOfGroup( x.NKT ), y -> y^w );
            if not ForAll( nn, y -> ImageElm( D.chi, y ) in Rst and s.to( y )^( g^-1 ) in Rsb ) then continue; fi;
            Stab := Intersection( CU, RUw^( g^-1 ) );
            if Length( list ) + Index( CU, Stab ) > S1_T_MAX then return fail; fi;
            for c in RightTransversal( CU, Stab ) do Add( list, [ k, i, CanonicalRightCosetElement( RUw, g^-1 * c ) ] ); od;
        od;
    od;
    list := Set( list );
    return rec( list := list, s := s,
        # A = K^v Res with v = w u
        group := function( l )
            local v, A, x;
            x := D.K[ l[1] ]; v := ws[ l[1] ][ l[2] ] * s.from( l[3] );
            A := Group( Concatenation( List( x.gK, y -> y^v ), GeneratorsOfGroup( Res ) ) );
            SetSize( A, Size( x.K ) * Size( Res ) / Size( x.NKT ) ); return A;
        end,
        # delta in W, normalising Res:  R w u delta = R w_2 ( m u^delta ),  m = w_2^-1 r^-1 w delta in U,  r in R
        act := function( delta )
            local dt, au, cache;
            dt := ImageElm( D.chi, delta ); au := S1_C3Act( s, delta ); cache := [];
            return function( l )
                local x, wt, j, r, m, key;
                x := D.K[ l[1] ]; key := [ l[1], l[2] ]; j := PositionProperty( cache, y -> y[1] = key );
                if j = fail then
                    wt := x.tr[ l[2] ] * dt; j := PositionCanonical( x.tr, wt );
                    r := PreImagesRepresentative( x.chiR, wt * x.tr[j]^-1 );
                    if not IsBound( ws[ l[1] ][j] ) then return fail; fi;
                    m := s.to( ws[ l[1] ][j]^-1 * r^-1 * ws[ l[1] ][ l[2] ] * delta );
                    Add( cache, [ key, j, m ] ); j := Length( cache );
                fi;
                return [ l[1], cache[j][2], CanonicalRightCosetElement( RUs[ l[1] ][ cache[j][2] ], cache[j][3] * au( l[3] ) ) ];
            end;
        end );
end;;

# the same for other kinds of candidates (lists of groups, frames, extra candidates) with the functions of the package;  F1 = the system of the Borel subgroup at D.P
S1_TCandsPackage := function( D, F1, Res )
    local L, AutB, h;
    if ( Size( Res ) / Size( D.T ) ) mod 3 = 0 then return rec( list := [] ); fi;
    h := D.h; AutB := ClosureGroup( h.inn, FS_AutSubgroup( h, FS_AutBGenerators( F1, D.P ) ) );
    if Size( AutB ) = Size( Res ) then L := FS_BorelCompatibleCandidates( F1, D.P, D.cc, true );
    else L := FS_BorelCompatibleCandidates( F1, D.P, D.cc, false, rec( kind := "restrictions", restr := [ Res ] ) ); fi;
    L := Filtered( L, A -> Size( A ) > Size( Res ) and Normalizer( A, D.T ) = Res );
    return rec( list := L, group := A -> A, act := delta -> ( A -> First( L, B -> Size( B ) = Size( A ) and B = A^delta ) ) );
end;;

# the restriction to P of the stabiliser of P in Aut_F(N), N = N_S(P), F generated by Aut_F(S) and the automizers chosen so far (automorphisms of P)
S1_TRes := function( F0, borel, chosen, P )
    local S, N, over, c, G, acts, Fc, hN, St, gens;
    S := F0!.S; N := Normalizer( S, P ); over := Filtered( chosen, c -> Size( c.P ) >= Size( N ) );
    if Length( over ) = 0 then return FS_AutBGenerators( F0, P ); fi;
    hN := FS_AutHandle( N ); c := First( over, c -> c.P = N );
    if c <> fail then
        acts := c.gens; gens := List( acts, hN.to ); G := Group( gens );
        if IsBound( c.size ) then SetSize( G, c.size ); fi;
    else
        Fc := FusionSystem( S, borel.gens, List( chosen, c -> c.P ), List( chosen, c -> c.gens ) ); Fc!.cpl := F0!.cpl;
        acts := List( Concatenation( FS_AutSGenerators( Fc, N ), FS_AutFGenerators( Fc, N ) ), a -> FS_AsHom( a, N ) );
        gens := List( acts, hN.to ); G := Group( gens, One( hN.model ) );
    fi;
    St := Stabilizer( G, P, gens, acts, function( X, a ) return ImagesSet( a, X ); end );
    return Concatenation( FS_AutSGenerators( F0, P ), List( GeneratorsOfGroup( St ), a -> FS_RestrictAut( hN.from( a ), P ) ) );
end;;

# N_Aut(S)(Aut_F(S)):  rec( G, aut = function to automorphisms of S ), modulo Inn(S) if G is a section, or fail (then the symmetry is not used)
S1_TSym := function( S, F0, borel )
    local h, s;
    h := FS_AutHandle( S );
    if not IsPermGroup( h.model ) or NrMovedPoints( h.model ) <= FS_Options.normalizerDegreeBound then return rec( G := FS_AutFSNormalizer( F0 ), aut := h.from ); fi;
    if not IsBound( h.s1sect ) then
        if IsSolvableGroup( h.model ) then h.s1sect := S1_C3Sect( rec( h := h ), h.model ); else h.s1sect := fail; fi;
    fi;
    if h.s1sect = fail then return fail; fi;
    s := h.s1sect;
    return rec( G := Normalizer( s.G, s.sub( ClosureGroup( h.inn, borel.model ) ) ), aut := y -> h.from( s.from( y ) ) );
end;;

# data that do not depend on the Borel subgroup, kept with the list of the proto-essential subgroups:  the classes in the order of the tree, the action of Aut(S) on them, |N_S(P)|,
# the images in V = S/Phi(S), and (th) for each class the isomorphism from the representative of the Aut(S)-class
S1_TProto := function( S, proto, classcands )
    local pd, phi, pv, d, one, vec;
    if IsBound( proto.s1data ) and IsIdenticalObj( proto.s1data.cc, classcands ) then return proto.s1data; fi;
    phi := NaturalHomomorphismByNormalSubgroup( S, FrattiniSubgroup( S ) ); pv := Pcgs( Image( phi ) ); d := Length( pv ); one := One( GF( 3 ) );
    vec := g -> ExponentsOfPcElement( pv, ImagesRepresentative( phi, g ) ) * one;
    pd := rec( cc := classcands, D := [], th := [], dead := [], ord := [ 1 .. Length( proto.sreps ) ], act := FS_ProtoClassAction( S, proto ), d := d, vec := vec, bas := List( pv, v -> PreImagesRepresentative( phi, v ) ),
               nS := List( proto.sreps, P -> Size( Normalizer( S, P ) ) ), inv := List( proto.sreps, P -> FS_SubgroupInvariants( S, P ) ), v := List( proto.sreps, P -> List( GeneratorsOfGroup( P ), vec ) ) );
    SortBy( pd.ord, i -> -Size( proto.sreps[i] ) ); pd.basv := List( pd.bas, vec );
    if pd.act = fail then Error( "S1_TProto: action of Aut(S) on the classes" ); fi;
    proto.s1data := pd; return pd;
end;;

# the isomorphism from the representative A_l of the Aut(S)-class to P_i = proto.sreps[i]:  rec( id = is it the identity, D = data of the class, beta = automorphism of S, betainv, map, inv )
S1_TTheta := function( S, proto, i )
    local pd, P, l, A0, a, s, pcS, beta, betainv, pc;
    pd := proto.s1data; if IsBound( pd.th[i] ) then return pd.th[i]; fi;
    P := proto.sreps[i]; l := proto.label[i]; A0 := proto.autreps[l]; a := proto.path[i][1]; s := proto.path[i][2];
    if not IsBound( pd.D[l] ) then pd.D[l] := S1_TData( S, A0, pd.cc[l] ); fi;
    pcS := FS_PcgsOf( S ); beta := GroupHomomorphismByImagesNC( S, S, pcS, List( pcS, x -> ImagesRepresentative( a, x )^s ) );
    if IsIdenticalObj( P, A0 ) and IsOne( beta ) then pd.th[i] := rec( id := true, D := pd.D[l] ); return pd.th[i]; fi;
    betainv := GroupHomomorphismByImagesNC( S, S, pcS, List( pcS, y -> PreImagesRepresentative( beta, y ) ) ); pc := FS_PcgsOf( A0 );
    pd.th[i] := rec( id := false, D := pd.D[l], beta := beta, betainv := betainv, map := GroupHomomorphismByImagesNC( A0, P, pc, List( pc, x -> ImagesRepresentative( beta, x ) ) ),
                     inv := GroupHomomorphismByImagesNC( P, A0, FS_PcgsOf( P ), List( FS_PcgsOf( P ), x -> ImagesRepresentative( betainv, x ) ) ) );
    return pd.th[i];
end;;

# (O): is there a non-trivial subgroup X of S that is invariant under Aut(S) and under Aut(P) for the representatives P of the Aut(S)-classes in the list labels?
# Then O_3(F) >= X for every system F whose essential subgroups lie in these classes.  (X is found as the stable value of X -> largest invariant subgroup of X.)
S1_TDead := function( S, proto, labels )
    local pd, k, X, l, old, gens;
    pd := proto.s1data; k := PositionProperty( pd.dead, y -> y[1] = labels ); if k <> fail then return pd.dead[k][2]; fi;
    X := S; for l in labels do X := Intersection( X, proto.autreps[l] ); od; X := Core( S, X );
    gens := GeneratorsOfGroup( FS_AutHandle( S ).group );
    repeat
        old := Size( X ); if old > 1 then X := FS_LargestInvariantSubgroup( X, gens ); fi;
        for l in labels do if Size( X ) > 1 then X := FS_LargestInvariantSubgroup( X, GeneratorsOfGroup( FS_AutHandle( proto.autreps[l] ).group ) ); fi; od;
    until Size( X ) = old;
    Add( pd.dead, [ labels, Size( X ) > 1 ] ); S1_TSay( "largest invariant subgroup for the classes ", labels, ": order ", Size( X ) );
    return Size( X ) > 1;
end;;

S1_TreeForBorel := function( S, borel, proto, classcands, opts )
    local t0, F0, pd, Pess, Pinv, Pidx, i, n, seen, perms, SdS, full, theta, stabAuts, sym, clhom, results, walk, kept, F, st, Pi, PiL, pats, nS, dropL, dropX, G, cache, candsAt, poss, hopeless;
    if PrimePGroup( S ) <> 3 or not opts.OpTriv or not opts.pPerfect then return S1_FFBOld( S, borel, proto, classcands, opts ); fi;
    t0 := Runtime(); FS_RealizeBorel( borel ); pd := S1_TProto( S, proto, classcands );
    F0 := FusionSystem( S, borel.gens, [], [] ); F0!.cpl := FS_ComplementDataOfBorel( S, borel );
    # the classes of proto-essential subgroups under N_F(S)
    Pidx := []; seen := BlistList( [ 1 .. Length( pd.ord ) ], [] ); perms := FS_ComplementClassPerms( F0, pd.act );
    for i in pd.ord do if not seen[i] then Add( Pidx, i ); for F in Orbit( Group( perms, () ), i ) do seen[F] := true; od; fi; od;
    n := Length( Pidx ); Pess := proto.sreps{ Pidx }; Pinv := pd.inv{ Pidx }; nS := pd.nS{ Pidx };
    Info( InfoFusionSystems, 1, "Borel with |Out_F(S)| = ", Size( borel.model ), ": ", n, " B-classes of proto-essential subgroups of orders ", List( Pess, Size ) );
    # the image of the focal subgroup in S/Phi(S) is spanned by the image SdS of [ S, Aut_F(S) ] and those of the groups [ P_j, Aut_F(P_j) ] <= P_j
    SdS := Concatenation( List( borel.gens, b -> List( [ 1 .. pd.d ], i -> pd.vec( ImagesRepresentative( b, pd.bas[i] ) ) - pd.basv[i] ) ) );
    full := L -> Length( L ) > 0 and RankMat( L ) = pd.d;
    if not full( Concatenation( SdS, Concatenation( pd.v{ Pidx } ) ) ) then Info( InfoFusionSystems, 1, "  focal subgroup cannot be S: Borel skipped" ); return []; fi;
    # no system with O_3(F) = 1 and focal subgroup S has its essential subgroups among the chosen ones and the P_j, j in L
    hopeless := function( chosen, L )
        return not full( Concatenation( SdS, Concatenation( List( chosen, c -> c.foc ) ), Concatenation( pd.v{ Pidx{ L } } ) ) ) or
               S1_TDead( S, proto, Set( proto.label{ Pidx{ Concatenation( List( chosen, c -> c.j ), L ) } } ) );
    end;
    theta := j -> S1_TTheta( S, proto, Pidx[j] );
    # P_j normal in S:  the automorphisms of P_j induced by generators of the stabiliser of P_j in the complement of Inn(S) in Aut_F(S)
    stabAuts := function( j )
        local elts, pcP;
        if ForAll( perms, y -> Pidx[j]^y = Pidx[j] ) then elts := borel.gens;
        else elts := List( GeneratorsOfGroup( Stabilizer( borel.model, Pidx[j], GeneratorsOfGroup( borel.model ), perms, OnPoints ) ), FS_AutHandle( S ).from ); fi;
        pcP := FS_PcgsOf( Pess[j] ); return List( elts, c -> GroupHomomorphismByImagesNC( Pess[j], Pess[j], pcP, List( pcP, x -> ImagesRepresentative( c, x ) ) ) );
    end;
    # the group Res_j and the candidates at P_j:  they depend on the choices made before only through Res_j, so they are computed once for each group Res_j
    cache := List( [ 1 .. n ], j -> [] );
    candsAt := function( j, chosen )
        local x, Dj, h0, res, Res, c, none;
        if nS[j] = Size( S ) and Length( cache[j] ) = 1 then return cache[j][1]; fi;                # (here Res_j depends on Aut_F(S) only)
        x := theta( j ); Dj := x.D; h0 := Dj.h; none := rec( Res := fail, c := rec( list := [] ) );
        if Dj.kind = "closures" and Length( Dj.K ) = 0 then return none; fi;
        if nS[j] = Size( S ) then res := stabAuts( j ); else res := S1_TRes( F0, borel, chosen, Pess[j] ); fi;
        if not x.id then res := List( res, a -> FS_TransportAut( a, x.inv ) ); fi;
        if not S1_TQuick( Dj, res ) then if nS[j] = Size( S ) then Add( cache[j], none ); fi; return none; fi;
        Res := ClosureGroup( Dj.T, List( res, h0.to ) );
        c := First( cache[j], y -> Size( y.Res ) = Size( Res ) and y.Res = Res ); if c <> fail then return c; fi;
        if Dj.kind = "closures" then c := S1_TCands( Dj, Res );
        elif x.id then c := S1_TCandsPackage( Dj, F0, Res );
        else c := S1_TCandsPackage( Dj, FusionSystem( S, List( borel.gens, g -> FS_ComposeHoms( [ x.beta, g, x.betainv ] ) ), [], [] ), Res ); fi;
        c := rec( Res := Res, c := c ); Add( cache[j], c ); return c;
    end;
    # the classes of subgroups P_j normal in S without candidates are never chosen:  can F have focal subgroup S and O_3(F) = 1 without them?
    poss := Filtered( [ 1 .. n ], function( j ) local x, res;
        if nS[j] < Size( S ) then return true; fi;
        x := theta( j ); if x.D.kind <> "closures" then return true; elif Length( x.D.K ) = 0 then return false; fi;
        res := stabAuts( j ); if not x.id then res := List( res, a -> FS_TransportAut( a, x.inv ) ); fi; return S1_TQuick( x.D, res ); end );
    if hopeless( [], poss ) then S1_TStat.pre := S1_TStat.pre + 1; return []; fi;
    poss := Filtered( poss, j -> nS[j] < Size( S ) or candsAt( j, [] ).c = fail or Length( candsAt( j, [] ).c.list ) > 0 );
    if hopeless( [], poss ) then S1_TStat.pre2 := S1_TStat.pre2 + 1; return []; fi;
    sym := S1_TSym( S, F0, borel ); clhom := fail;
    if sym <> fail then
        i := GeneratorsOfGroup( sym.G );
        clhom := List( i, function( g ) local a; a := sym.aut( g ); return PermList( List( Pess, P -> FS_BClassPosition( F0, Pess, Pinv, ImagesSet( a, P ) )[1] ) ); end );
        if fail in clhom then Error( "S1_TreeForBorel: action on the classes" ); fi;
        clhom := GroupHomomorphismByImagesNC( sym.G, SymmetricGroup( n ), i, clhom );
    fi;
    results := []; pats := []; st := rec( nodes := 0, leaves := 0, tested := 0, cands := 0, dropC := 0, dropL := 0, dropX := 0, iso := 0 );
    # the group of permutations of the classes, and the elements that are used for (L)
    if sym = fail then Pi := Group( () ); PiL := []; else
        Pi := Image( clhom ); if Size( Pi ) <= 3000 then PiL := Filtered( AsList( Pi ), y -> not IsOne( y ) ); else PiL := Concatenation( GeneratorsOfGroup( Pi ), List( [ 1 .. 1000 ], y -> PseudoRandom( Pi ) ) ); fi;
    fi;
    dropL := function( chosen )
        local C, one, y, D1, i0;
        C := Set( chosen, c -> c.j ); one := List( Filtered( chosen, c -> not c.one ), c -> c.j ); if Length( one ) = 0 then one := n + 1; else one := Minimum( one ); fi;
        for y in PiL do
            D1 := OnSets( C, y ); if D1 = C then continue; fi;
            i0 := Minimum( Difference( Union( C, D1 ), Intersection( C, D1 ) ) );
            if i0 in D1 and i0 <= one then return true; fi;
        od;
        return false;
    end;
    # true: F is not saturated (a chosen subgroup is not F-centric or not fully normalised), or the choices are not the function f of F (F is found elsewhere)
    dropX := function( F, chosen )
        local C, c, m, comp, k, P;
        C := Set( chosen, c -> c.j );
        for c in chosen do
            m := FS_NodeOf( F, c.P )[1];
            comp := FS_ComponentWithStop( F, m, node -> not node.centric or node.nS > nS[ c.j ] );
            if comp = fail then return true; fi;
            for k in [ 1 .. n ] do
                if not k in C and Size( Pess[k] ) = Size( c.P ) and nS[k] = nS[ c.j ] and FS_NodeOf( F, Pess[k] )[1] in comp then return true; fi;
            od;
            P := F!.nodes[m].rep;
            if Size( FS_AutSubgroup( FS_AutHandle( P ), Concatenation( FS_AutSGenerators( F, P ), FS_AutFGeneratorsOfNode( F, m ) ) ) ) <> c.size then return true; fi;
        od;
        return false;
    end;
    walk := function( j, chosen, Sym )
        local x, Dj, h0, res, Res, c, gens, perms, SymJ, idx, seen, o, k, A, ga, St, del, pos, invP;
        # can the focal subgroup be S and O_3(F) = 1?
        if hopeless( chosen, Filtered( poss, i -> i >= j ) ) then return; fi;
        if j > n then
            st.leaves := st.leaves + 1;
            if Length( chosen ) = 0 then return; fi;
            if dropL( chosen ) then st.dropL := st.dropL + 1; return; fi;
            F := FusionSystem( S, borel.gens, List( chosen, c -> c.P ), List( chosen, c -> c.gens ) ); F!.cpl := F0!.cpl;
            if not IsPPerfectFusionSystem( F ) or not IsOpFTrivial( F ) then return; fi;
            if dropX( F, chosen ) then st.dropX := st.dropX + 1; return; fi;
            st.tested := st.tested + 1; res := S1_SatClosed( F );
            if res[1] then
                # (a new object without the data of the saturation test)
                F := FusionSystem( S, borel.gens, List( chosen, c -> c.P ), List( chosen, c -> c.gens ) ); F!.cpl := F0!.cpl; SetIsSaturated( F, true );
                Add( results, F ); Add( pats, [ Set( chosen, c -> c.j ), List( chosen, c -> [ c.j, c.size ] ) ] );
            else Info( InfoFusionSystems, 3, "    not saturated: ", res[2] ); fi;
            return;
        fi;
        st.nodes := st.nodes + 1;
        walk( j + 1, chosen, Sym );
        # (C)
        if Sym <> fail then
            gens := S1_TGens( Sym ); perms := List( gens, g -> ImageElm( clhom, g ) );
            if ForAny( perms, p -> j^p <> j ) and Minimum( Orbit( Group( perms ), j ) ) < j then st.dropC := st.dropC + 1; return; fi;
        fi;
        if not j in poss then return; fi;
        x := theta( j ); Dj := x.D; h0 := Dj.h; c := candsAt( j, chosen ); Res := c.Res; c := c.c;
        if c = fail then S1_TStat.big := S1_TStat.big + 1; FS_Diagnostics.incomplete := true; Add( FS_Diagnostics.messages, "tree.g: too many candidates" ); return; fi;
        if Length( c.list ) = 0 then return; fi;
        # the action of the stabiliser of the choices made so far
        st.cands := st.cands + Length( c.list );
        if Sym = fail then idx := [ 1 .. Length( c.list ) ]; SymJ := fail; else
            gens := S1_TGens( Sym ); perms := List( gens, g -> ImageElm( clhom, g ) );
            if ForAny( perms, p -> j^p <> j ) then SymJ := Stabilizer( Sym, j, gens, perms, OnPoints ); else SymJ := Sym; fi;
            if Length( c.list ) = 1 then idx := [ 1 ]; perms := fail; else
                invP := [ Pinv[j] ]; gens := S1_TGens( SymJ ); perms := [];
                for ga in gens do
                    A := sym.aut( ga ); pos := FS_BClassPosition( F0, [ Pess[j] ], invP, ImagesSet( A, Pess[j] ) );
                    del := GroupHomomorphismByImagesNC( Pess[j], Pess[j], FS_PcgsOf( Pess[j] ), List( FS_PcgsOf( Pess[j] ), y -> ImagesRepresentative( pos[2], ImagesRepresentative( A, y ) )^pos[3] ) );
                    if not x.id then del := FS_TransportAut( del, x.inv ); fi;
                    A := c.act( h0.to( del ) ); Add( perms, PermList( List( c.list, l -> Position( c.list, A( l ) ) ) ) );
                od;
                if fail in perms then Error( "S1_TreeForBorel: action on the candidates" ); fi;
                idx := List( Orbits( Group( perms, () ), [ 1 .. Length( c.list ) ] ), Minimum );
            fi;
        fi;
        S1_TSay( "level ", j, ", |P| = ", Size( Pess[j] ), ", chosen ", List( chosen, c -> c.j ), ", |Res/T| = ", Size( Res ) / Size( Dj.T ), ", ", Length( c.list ), " candidates, ", Length( idx ), " orbits, ", Runtime() - t0, " ms" );
        for k in idx do
            A := c.group( c.list[k] ); ga := GeneratorsOfGroup( A );
            gens := List( ga, h0.from ); if not x.id then gens := List( gens, a -> FS_TransportAut( a, x.map ) ); fi;
            if SymJ = fail then St := fail; elif perms = fail then St := SymJ; else St := Stabilizer( SymJ, k, S1_TGens( SymJ ), perms, OnPoints ); fi;
            walk( j + 1, Concatenation( chosen, [ rec( j := j, P := Pess[j], gens := gens, size := Size( A ), one := Length( c.list ) = 1,
                  foc := Concatenation( List( gens, a -> List( GeneratorsOfGroup( Pess[j] ), y -> pd.vec( y^-1 * ImagesRepresentative( a, y ) ) ) ) ) ) ] ), St );
        od;
    end;
    if sym = fail then walk( 1, [], fail ); else walk( 1, [], sym.G ); fi;
    kept := [];
    for i in [ 1 .. Length( results ) ] do
        G := false;
        for F in kept do
            if Collected( List( pats[i][2], y -> [ Size( Pess[ y[1] ] ), y[2] ] ) ) <> Collected( List( pats[F][2], y -> [ Size( Pess[ y[1] ] ), y[2] ] ) ) then continue; fi;
            if sym <> fail and pats[i][1] <> pats[F][1] and RepresentativeAction( Pi, pats[i][1], pats[F][1], OnSets ) = fail then continue; fi;
            st.iso := st.iso + 1; if IsIsomorphicFusionSystems( results[i], results[F] ) then G := true; break; fi;
        od;
        if not G then Add( kept, i ); fi;
    od;
    kept := results{ kept };
    Info( InfoFusionSystems, 1, "  tree: ", st.nodes, " nodes, ", st.cands, " candidates, ", st.leaves, " leaves, ", st.tested, " systems tested (dropped: C ", st.dropC, ", L ", st.dropL, ", X ", st.dropX, "), ", Length( results ), " saturated, ", st.iso, " isomorphism tests, ", Length( kept ), " isomorphism classes (", Runtime() - t0, " ms)" );
    for i in [ "nodes", "leaves", "tested", "cands", "dropC", "dropL", "dropX", "iso" ] do S1_TStat.( i ) := S1_TStat.( i ) + st.( i ); od;
    return kept;
end;;

if not IsBound( S1_FFBOld ) then   # (the function of the package)
    S1_FFBOld := FS_FusionSystemsForBorel;
    MakeReadWriteGlobal( "FS_FusionSystemsForBorel" );
fi;
FS_FusionSystemsForBorel := S1_TreeForBorel;;

# Out_F(P) = Aut_F(P) / Inn(P) for the descriptions is formed inside Aut_F(P).  (FS38_OutDesc of order38/scripts/stage2.g takes the image in Out(P), and the factor group
# of the whole of Aut(P), not needed anywhere else in this program, can take some minutes: |P| = 3^9, |Aut(P)| = 17406027729792.)
FS38_OutDesc := function( A, P )
    local h, O;
    h := FS_AutHandle( P ); O := Image( NaturalHomomorphismByNormalSubgroup( ClosureGroup( h.inn, A ), h.inn ) );
    if Size( O ) <= 2000 and Size( O ) <> 1024 then return StructureDescription( O ); fi;
    return Concatenation( "order ", String( Size( O ) ) );
end;;
