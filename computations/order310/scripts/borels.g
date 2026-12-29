#############################################################################
##
##  borels.g   the groups Aut_F(S) up to conjugacy, for Aut(S) modulo O_3(Aut(S)) soluble (REDUCTION.md, 11.4);  read by stages.g after tree.g
##
##  Aut_F(S) = Inn(S) K with a 3'-subgroup K of M = Aut(S), and only the class of K in M is important.  With O = O_3(M) and Q = M/O the map K -> K O/O is a bijection between the
##  classes of 3'-subgroups of M and of Q.  Let Q be soluble, H^ a Hall 3'-subgroup of Q and H a complement of O in the preimage of H^:  every 3'-subgroup of Q is conjugate to a subgroup
##  of H^, and the inverse of the isomorphism H -> H^ gives a member of the corresponding class of M.  So one Hall subgroup of M is enough for all classes (the function BorelSubgroups
##  of the package forms one for each class of subgroups of composite order, and conjugates each lift).
##
##  For some groups S there are more than 10,000 classes, and almost all of them give no system.  The tests (N) and (O) of tree.g (is there a candidate at the classes of subgroups P_j that are normal
##  in S?  can the focal subgroup be S and O_3(F) = 1 with the classes that are left?) are made here for the subgroups of H^, before anything is lifted (S1_BorelFilter).  All maps that are needed
##  are maps of H^: the action on the S-classes, the action on S/Phi(S), and for each P_j that is normal in S the map from the stabiliser of P_j in H^ to W/U.
##
S1_BStat := rec( classes := 0, left := 0 );;

# the Hall subgroup:  rec( Q, iso: Aut(S)/O -> Q (a pc group), Hb = H^, gb, gl = generators of H^ and of H, psi: H^ -> H, tr = elements c such that the conjugates Hb^(c^-1) are all conjugates of H^ )
S1_HallData := function( S )
    local h, md, r, pr, L, gl;
    h := FS_AutHandle( S ); if IsBound( h.s1hall ) then return h.s1hall; fi;
    md := FS_AutModuloPCore( S ); if not IsSolvableGroup( md.Q ) then h.s1hall := fail; return fail; fi;
    r := rec( md := md ); if IsPcGroup( md.Q ) then r.iso := IdentityMapping( md.Q ); r.Q := md.Q; else r.iso := IsomorphismPcGroup( md.Q ); r.Q := Image( r.iso ); fi;
    pr := Difference( PrimeDivisors( Size( r.Q ) ), [ 3 ] ); if Length( pr ) = 0 then h.s1hall := fail; return fail; fi;
    r.Hb := HallSubgroup( r.Q, pr ); L := PreImage( md.q, PreImage( r.iso, r.Hb ) ); if Size( md.O ) > 1 then L := HallSubgroup( L, pr ); fi;
    if Size( L ) <> Size( r.Hb ) then Error( "S1_HallData: size" ); fi;
    gl := Filtered( GeneratorsOfGroup( L ), x -> not IsOne( x ) );
    r.psi := GroupHomomorphismByImagesNC( r.Hb, h.model, List( gl, x -> ImagesRepresentative( r.iso, ImagesRepresentative( md.q, x ) ) ), gl );
    r.gb := List( Pcgs( r.Hb ), x -> x ); r.gl := List( r.gb, x -> ImagesRepresentative( r.psi, x ) );
    r.tr := List( RightTransversal( r.Q, Normalizer( r.Q, r.Hb ) ), x -> x^-1 ); r.tr := Concatenation( [ One( r.Q ) ], Filtered( r.tr, x -> not IsOne( x ) ) );
    h.s1hall := r; return r;
end;;

# generators of a conjugate of the 3'-subgroup Kbar of Aut(S)/O_3(Aut(S)) in H^
S1_IntoHall := function( r, Kbar )
    local g, x, y;
    g := List( Filtered( GeneratorsOfGroup( Kbar ), y -> not IsOne( y ) ), y -> ImagesRepresentative( r.iso, y ) );
    for x in r.tr do y := List( g, z -> z^x ); if ForAll( y, z -> z in r.Hb ) then return y; fi; od;
    Error( "S1_IntoHall: no conjugate in the Hall subgroup" );
end;;

# a function ( S, Kbar ) -> true/false;  false: there is no F with O_3(F) = 1, O^3(F) = F and Out_F(S) in the class of Kbar
S1_BorelFilter := function( S, proto, classcands )
    local r, h, pd, n, perms, act, auts, mats, rep, nc, i, x, st, A, G, iso, one, full;
    r := S1_HallData( S ); if r = fail or PrimePGroup( S ) <> 3 then return fail; fi;
    h := FS_AutHandle( S ); pd := S1_TProto( S, proto, classcands ); n := Length( proto.sreps );
    perms := List( r.gl, y -> ImagesRepresentative( pd.act, y ) ); act := GroupHomomorphismByImagesNC( r.Hb, Group( perms, () ), r.gb, perms );
    auts := List( r.gl, h.from ); one := IdentityMat( pd.d, GF( 3 ) );
    mats := List( auts, a -> ImmutableMatrix( GF( 3 ), List( pd.bas, b -> pd.vec( ImagesRepresentative( a, b ) ) ) ) );
    if pd.basv <> one then Error( "S1_BorelFilter: basis" ); fi;
    rep := k -> Product( [ 1 .. Length( r.gb ) ], j -> mats[j]^ExponentOfPcElement( Pcgs( r.Hb ), k, j ), one );
    # nc[i]: true (a class that is not normal in S, or whose candidates are not closures: always possible), false (never possible), or the data for the test (N)
    nc := [];
    for i in [ 1 .. n ] do
        nc[i] := true; if pd.nS[i] < Size( S ) then continue; fi;
        x := S1_TTheta( S, proto, i ); if x.D.kind <> "closures" then continue; elif Length( x.D.K ) = 0 then nc[i] := false; continue; fi;
        st := Stabilizer( r.Hb, i, r.gb, perms, OnPoints ); G := List( Pcgs( st ), y -> y );
        A := List( G, y -> h.from( ImagesRepresentative( r.psi, y ) ) );
        A := List( A, a -> GroupHomomorphismByImagesNC( proto.sreps[i], proto.sreps[i], FS_PcgsOf( proto.sreps[i] ), List( FS_PcgsOf( proto.sreps[i] ), y -> ImagesRepresentative( a, y ) ) ) );
        if not x.id then A := List( A, a -> FS_TransportAut( a, x.inv ) ); fi;
        A := List( A, x.D.perm ); st := rec( D := x.D, st := st, keys := [], vals := [] ); st.im := Group( A, () ); st.iso := IsomorphismPcGroup( st.im ); st.fam := Pcgs( Image( st.iso ) );
        st.eta := GroupHomomorphismByImagesNC( st.st, Image( st.iso ), G, List( A, y -> ImagesRepresentative( st.iso, y ) ) );
        nc[i] := st;
    od;
    full := L -> Length( L ) > 0 and RankMat( L ) = pd.d;
    S1_TSay( "filter for Aut_F(S): |H^| = ", Size( r.Hb ), ", ", Length( r.tr ), " conjugates, ", Number( nc, IsRecord ), " classes with test (N)" );
    return function( S1, Kbar )
        local g, K, ps, L, o, e, st, im, key, k;
        if not IsIdenticalObj( S1, S ) then return true; fi;
        g := S1_IntoHall( r, Kbar ); K := SubgroupNC( r.Hb, g ); ps := List( g, k -> ImagesRepresentative( act, k ) ); L := [];
        for o in Orbits( Group( ps, () ), [ 1 .. n ] ) do
            e := nc[ o[1] ]; if e = false then continue; elif e = true then Add( L, o[1] ); continue; fi;
            if ForAll( ps, y -> o[1]^y = o[1] ) then st := g; else st := GeneratorsOfGroup( Stabilizer( K, o[1], g, ps, OnPoints ) ); fi;
            im := List( st, k -> ImagesRepresentative( e.eta, k ) );
            key := List( CanonicalPcgs( InducedPcgsByGeneratorsNC( e.fam, im ) ), y -> ExponentsOfPcElement( e.fam, y ) ); k := PositionSorted( e.keys, key );
            if not IsBound( e.keys[k] ) or e.keys[k] <> key then
                Add( e.keys, key, k ); Add( e.vals, S1_TQuickGroup( e.D, Group( List( im, y -> PreImagesRepresentative( e.iso, y ) ), () ) ), k );
            fi;
            if e.vals[k] then Add( L, o[1] ); fi;
        od;
        if Length( L ) = 0 or S1_TDead( S, proto, Set( proto.label{ L } ) ) then return false; fi;
        return full( Concatenation( Concatenation( List( g, k -> rep( k ) - one ) ), Concatenation( pd.v{ L } ) ) );
    end;
end;;

# BorelSubgroups for soluble Aut(S)/O_3(Aut(S))
if not IsBound( S1_BorelSubgroupsOld ) then S1_BorelSubgroupsOld := BorelSubgroups; fi;
S1_BorelSubgroups := function( arg )
    local S, r, h, cl, res, U, g, K, t0, f, n;
    S := arg[1]; if PrimePGroup( S ) <> 3 or ( Length( arg ) > 1 and arg[2] <> fail ) or FS_Options.borelListFile <> fail then return CallFuncList( S1_BorelSubgroupsOld, arg ); fi;
    r := S1_HallData( S ); if r = fail then return CallFuncList( S1_BorelSubgroupsOld, arg ); fi;
    t0 := Runtime(); h := FS_AutHandle( S ); f := FS_Options.borelFilter;
    # the classes of 3'-subgroups of Q  (consider: GAP goes through a series of normal subgroups N > M;  the groups U modulo M with U N = a and U ∩ N = b have order |a/N| |b|, b taken modulo M)
    cl := SubgroupsSolvableGroup( r.Q, rec( consider := function( c, a, n, b, m ) return ( Size( a ) / Size( n ) * Size( b ) ) mod 3 <> 0; end ) );
    cl := Filtered( cl, U -> Size( U ) mod 3 <> 0 ); n := Length( cl ); S1_TSay( "Aut(S)/O_3(Aut(S)) of order ", Size( r.Q ), ": ", n, " classes of 3'-subgroups, ", Runtime() - t0, " ms" );
    res := [];
    for U in cl do
        U := PreImage( r.iso, U ); if f <> fail and Size( U ) > 1 and not f( S, U ) then continue; fi;
        g := S1_IntoHall( r, U ); K := SubgroupNC( h.model, List( g, y -> ImagesRepresentative( r.psi, y ) ) ); SetSize( K, Size( U ) );
        Add( res, rec( model := K, size := Size( U ), gens := List( GeneratorsOfGroup( K ), y -> FS_AsHom( h.from( y ), S ) ), bar := SubgroupNC( r.md.Q, List( g, y -> PreImagesRepresentative( r.iso, y ) ) ) ) );
    od;
    StableSortBy( res, y -> y.size ); S1_BStat.classes := S1_BStat.classes + n; S1_BStat.left := S1_BStat.left + Length( res );
    if f <> fail then Info( InfoFusionSystems, 1, n, " classes of groups Aut_F(S), ", Length( res ), " are left after the tests (N) and (O)" ); fi;
    S1_TSay( Length( res ), " of ", n, " groups Aut_F(S) are left, ", Runtime() - t0, " ms" );
    return res;
end;;
MakeReadWriteGlobal( "BorelSubgroups" ); BorelSubgroups := S1_BorelSubgroups;;
FS39_BorelFilter := S1_BorelFilter;;
