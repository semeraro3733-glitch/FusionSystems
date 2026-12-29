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
##  Two leaves that are left are isomorphic only if an element of G_0 maps the set C of the first one to that of the second one and the orders of the groups agree;
##  the isomorphism test of the package is used only for such pairs.
if not IsBound( S1_T_INFO ) then S1_T_INFO := false; fi;
S1_TStat := rec( nodes := 0, leaves := 0, tested := 0, cands := 0, big := 0, dropC := 0, dropL := 0, dropX := 0, iso := 0 );;
S1_TSay := function( arg ) if S1_T_INFO then CallFuncList( Print, Concatenation( [ "#T " ], arg, [ "\n" ] ) ); fi; end;;

S1_TGens := function( G ) if IsPcGroup( G ) then return List( Pcgs( G ), y -> y ); else return GeneratorsOfGroup( G ); fi; end;;

# chi: W -> the permutation group on the vectors of the W-composition factors of P/Phi(P); its kernel is U = O_3(W) (W a subgroup of the model)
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
    return rec( chi := chi, U := Kernel( chi ), G := G );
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
    x := S1_TChi( P, h, D.W ); D.chi := x.chi; D.U := x.U; D.Wt := x.G;
    if IsSolvableGroup( D.Wt ) then D.sec := S1_C3Sect( D, D.W ); fi;
    D.K := [];
    for K in cc.closures do
        if Size( K ) = Size( D.T ) then continue; fi;
        if HasFSClosureData( K ) then d := FSClosureData( K ); else d := rec( R := Normalizer( D.W, K ), Qs := rec() ); SetFSClosureData( K, d ); fi;
        if not IsBound( d.NKT ) then d.NKT := Normalizer( K, D.T ); fi;
        x := rec( K := K, R := d.R, NKT := d.NKT, gK := GeneratorsOfGroup( K ) );
        x.chiR := RestrictedMapping( D.chi, x.R ); x.Rt := Image( x.chiR ); x.RU := Kernel( x.chiR );
        x.tr := RightTransversal( D.Wt, x.Rt );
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
    if Size( N ) = Size( S ) or Length( over ) = 0 then return FS_AutBGenerators( F0, P ); fi;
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

S1_TreeForBorel := function( S, borel, proto, classcands, opts )
    local t0, h, F0, Pess, Pinv, Pidx, i, P, SdS, n, ord, th, D, sym, clhom, results, walk, kept, F, theta, st, Pi, PiL, pats, nS, dropL, dropX, G;
    if PrimePGroup( S ) <> 3 or not opts.OpTriv or not opts.pPerfect then return S1_FFBOld( S, borel, proto, classcands, opts ); fi;
    t0 := Runtime(); h := FS_AutHandle( S ); FS_RealizeBorel( borel );
    F0 := FusionSystem( S, borel.gens, [], [] ); F0!.cpl := FS_ComplementDataOfBorel( S, borel );
    Pess := []; Pinv := []; Pidx := [];
    ord := [ 1 .. Length( proto.sreps ) ]; SortBy( ord, i -> -Size( proto.sreps[i] ) );
    for i in ord do
        P := proto.sreps[i];
        if FS_BClassPosition( F0, Pess, Pinv, P ) = fail then Add( Pess, P ); Add( Pinv, FS_SubgroupInvariants( S, P ) ); Add( Pidx, i ); fi;
    od;
    n := Length( Pess );
    Info( InfoFusionSystems, 1, "Borel with |Out_F(S)| = ", Size( borel.model ), ": ", n, " B-classes of proto-essential subgroups of orders ", List( Pess, Size ) );
    SdS := FS_CommutatorWithAutomorphisms( S, Concatenation( FS_InnerAutGenerators( S ), borel.gens ) );
    if Size( ClosureGroup( SdS, Concatenation( List( Pess, GeneratorsOfGroup ) ) ) ) < Size( S ) then Info( InfoFusionSystems, 1, "  focal subgroup cannot be S: Borel skipped" ); return []; fi;
    if not IsBound( proto.s1data ) or not IsIdenticalObj( proto.s1data.cc, classcands ) then proto.s1data := rec( cc := classcands, D := [] ); fi;
    # theta_j: representative of the Aut(S)-class -> P_j, and the conjugate of the Borel subgroup at the representative
    th := []; D := [];
    theta := function( j )
        local i, l, A0, a, s, pcS, beta, betainv, F1, pc;
        if IsBound( th[j] ) then return th[j]; fi;
        i := Pidx[j]; l := proto.label[i]; A0 := proto.autreps[l]; a := proto.path[i][1]; s := proto.path[i][2];
        if not IsBound( proto.s1data.D[l] ) then proto.s1data.D[l] := S1_TData( S, A0, classcands[l] ); fi;
        pcS := FS_PcgsOf( S ); beta := GroupHomomorphismByImagesNC( S, S, pcS, List( pcS, x -> ImagesRepresentative( a, x )^s ) );
        if IsIdenticalObj( Pess[j], A0 ) and IsOne( beta ) then th[j] := rec( id := true, D := proto.s1data.D[l], F1 := F0 ); return th[j]; fi;
        betainv := GroupHomomorphismByImagesNC( S, S, pcS, List( pcS, y -> PreImagesRepresentative( beta, y ) ) );
        F1 := FusionSystem( S, List( borel.gens, g -> FS_ComposeHoms( [ beta, g, betainv ] ) ), [], [] );
        pc := FS_PcgsOf( A0 );
        th[j] := rec( id := false, D := proto.s1data.D[l], F1 := F1, map := GroupHomomorphismByImagesNC( A0, Pess[j], pc, List( pc, x -> ImagesRepresentative( beta, x ) ) ),
                      inv := GroupHomomorphismByImagesNC( Pess[j], A0, FS_PcgsOf( Pess[j] ), List( FS_PcgsOf( Pess[j] ), x -> ImagesRepresentative( betainv, x ) ) ) );
        return th[j];
    end;
    sym := S1_TSym( S, F0, borel ); clhom := fail;
    if sym <> fail then
        i := GeneratorsOfGroup( sym.G );
        clhom := List( i, function( g ) local a; a := sym.aut( g ); return PermList( List( Pess, P -> FS_BClassPosition( F0, Pess, Pinv, ImagesSet( a, P ) )[1] ) ); end );
        if fail in clhom then Error( "S1_TreeForBorel: action on the classes" ); fi;
        clhom := GroupHomomorphismByImagesNC( sym.G, SymmetricGroup( n ), i, clhom );
    fi;
    results := []; pats := []; st := rec( nodes := 0, leaves := 0, tested := 0, cands := 0, dropC := 0, dropL := 0, dropX := 0, iso := 0 );
    nS := List( Pess, P -> Size( Normalizer( S, P ) ) );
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
        # can the focal subgroup be S?
        if Size( ClosureGroup( SdS, Concatenation( Concatenation( List( chosen, c -> c.foc ), List( Pess{[ j .. n ]}, GeneratorsOfGroup ) ) ) ) ) < Size( S ) then return; fi;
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
        x := theta( j ); Dj := x.D; h0 := Dj.h;
        if Dj.kind = "closures" and Length( Dj.K ) = 0 then return; fi;
        res := S1_TRes( F0, borel, chosen, Pess[j] );
        if not x.id then res := List( res, a -> FS_TransportAut( a, x.inv ) ); fi;
        Res := ClosureGroup( h0.inn, FS_AutSubgroup( h0, res ) );
        if Dj.kind = "closures" then c := S1_TCands( Dj, Res ); else c := S1_TCandsPackage( Dj, x.F1, Res ); fi;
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
                  foc := Concatenation( List( gens, a -> List( GeneratorsOfGroup( Pess[j] ), y -> y^-1 * ImagesRepresentative( a, y ) ) ) ) ) ] ), St );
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
