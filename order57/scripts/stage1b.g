#############################################################################
##
##  stage1b.g     Stage 1b for the groups of order 5^n: the functions of
##                ../order76/scripts/stage1b.g with the settings of
##                common.g, the additional tests of tests5.g, and one more
##                rule, (R7).
##
##  (R7) Involutions of Aut(S).  Let F be a saturated fusion system on S and
##  E an essential subgroup of F such that F has no essential subgroup of
##  order at least |N_S(E)|.  Let T = Out_S(E), K = O^{5'}(Out_F(E)), and
##  suppose that N_K(T) contains an involution xbar (this holds if |T| = 25,
##  where K contains SL_2(25) or L_2(25), and if |T| = 5 and |N_K(T)| is even
##  for all closures K of the Jordan type of T on V = E/Phi(E), see (N3) in
##  tests5.g).  A 2-element x of Aut_F(E) with image xbar is an involution
##  (x^2 is a 2-element of Inn(E)), it normalizes Aut_S(E), and so extends
##  to an F-automorphism phi of N_S(E).  By Alperin's theorem phi is a
##  composite of restrictions of F-automorphisms of S and of essential
##  subgroups of order at least |N_S(E)|, of which there are none: phi is
##  the restriction of some beta in Aut_F(S), beta(E) = E, and the 2-part of
##  beta restricts to x on E; it is an involution, since its square is a
##  5'-automorphism of S which is trivial on the centric subgroup E.  Hence:
##
##    there is an involution beta of Aut(S) with beta(E) = E which acts on V
##    as an involution of N_K(T).
##
##  The same argument for an element xbar of 2-power order 2^e of N_K(T)
##  gives an element beta of Aut(S) of order 2^e (the restriction to E is
##  injective on the 2-elements of the stabilizer of E in Aut(S)).  Taking
##  for xbar an element of the largest 2-power order of N_K(T):
##
##    for one of the closures K of the table row of T (for |T| = 25: for
##    K = SL_2(25) or L_2(25), according to the Jordan type of the elements
##    of T) there is a 2-element beta of Aut(S) with beta(E) = E which acts
##    on V with the order and the characteristic polynomial of an element
##    of the largest 2-power order of N_K(T).                           (*)
##
##  Every involution of Aut(S) is conjugate to one in a fixed Sylow
##  2-subgroup A_2, and an involution which maps the S-class of a subgroup E
##  to itself fixes a member of the class (the class has odd size); if
##  beta(E) = E^(s^-1) then beta acts on the fixed member as an element of
##  order 2^e of the coset of beta c_s in <beta c_s> Aut_S(E), which is conjugate
##  to a power of beta c_s.  So (*) is tested for the 2-elements of
##  A_2 and all S-classes of the proto-essential subgroups (the list is
##  closed under Aut(S)).  A class which fails (*) is called incompatible.
##
##  Pruning.  Starting from the list of all classes of proto-essential
##  subgroups, a class E is removed if it is incompatible, of one of the
##  two kinds above, and no remaining class has order at least |N_S(E)|.
##  By induction a removed class is never essential (if it were, F would
##  have no essential subgroup of order at least |N_S(E)|, the essential
##  subgroups being among the remaining classes).  The rules (R4), (R5),
##  (R3a) and (R6) are then applied to the remaining classes.  (The rule is
##  only used for rejecting groups; Stage 2 works with the full list.)  For
##  a subgroup E which is not elementary abelian, with |T| = 5, the closures
##  K are those inside the image of Aut(E) in GL(V) (FS57_ClosureInfo in
##  tests5.g) instead of all closures of the table row.  It
##  is not applied if a Sylow 2-subgroup of Aut(S) has more than 1024
##  elements.
##
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order57/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/stage1b.g" ) );
Read( Concatenation( FS76_REPO, "/order57/scripts/tests5.g" ) );

# FS57_R7Rows[r]: for the complete rows of the table of GL_r(5) in which
# |N_K(T)| is even for all closures K, the record
#   rec( jordan := sorted block sizes, allowed := the pairs [ order,
#        characteristic polynomial ] of the elements of the largest 2-power
#        order of N_K(T), K over the closures )
# FS57_R7Rows25: the same for T = 5^2 (from the tables gl<n>_5x5_table.g: the
# first candidate of a row is the perfect residuum Y), with jordan the type
# of the non-trivial elements of T.
FS57_R7Rows := []; FS57_R7Rows25 := [];
FS57_MaxTwoElements := function( mats, nT, F )
    # mats: generators of the group, the first nT of them generating T
    local n, seeds, orb, gens, G, T, N, hom, z, o, els, res;
    n := Length( mats[1] );
    seeds := List( IdentityMat( n, F ), v -> ImmutableVector( F, v ) );
    orb := Set( Concatenation( Orbits( Group( mats ), seeds, OnRight ) ) );
    gens := List( mats, m -> PermList( List( orb, v -> PositionSorted( orb, v * m ) ) ) );
    G := Group( gens, () ); T := Subgroup( G, gens{[ 1 .. nT ]} );
    N := Normalizer( G, T );
    hom := GroupHomomorphismByImagesNC( G, Group( mats ), gens, mats );
    els := Filtered( Elements( SylowSubgroup( N, 2 ) ), z -> not IsOne( z ) );
    if Length( els ) = 0 then return []; fi;
    o := Maximum( List( els, Order ) );
    return Set( Filtered( els, z -> Order( z ) = o ), z -> [ o, CharacteristicPolynomial( F, F, ImagesRepresentative( hom, z ), 1 ) ] );
end;
FS57_ReadR7Rows := function()
    local F, n, f, name, r, t, c, allowed, mat, x, jt;
    F := GF( 5 );
    mat := m -> ImmutableMatrix( F, m * One( F ) );
    for n in [ 2 .. 6 ] do
        FS57_R7Rows[n] := []; FS57_R7Rows25[n] := [];
        f := FS76_TablePath( Concatenation( "gl", String( n ), "_c5_table.g" ) );
        if IsExistingFile( f ) then
            Read( f );
            name := Concatenation( "GLTABLE_C5_", String( n ) );
            for r in ValueGlobal( name ) do
                if Length( r.incomplete ) > 0 or ForAny( r.closures, c -> c.NKT mod 2 <> 0 ) then continue; fi;
                t := mat( r.Tmats[1] ); allowed := [];
                for c in r.closures do
                    UniteSet( allowed, FS57_MaxTwoElements( Concatenation( [ t ], List( c.gens, mat ) ), 1, F ) );
                od;
                Add( FS57_R7Rows[n], rec( jordan := SortedList( r.jordan ), allowed := allowed ) );
            od;
        fi;
        f := FS76_TablePath( Concatenation( "gl", String( n ), "_5x5_table.g" ) );
        if IsExistingFile( f ) then
            Read( f );
            name := Concatenation( "GLTABLE_5x5_", String( n ) );
            for r in ValueGlobal( name ) do
                c := First( r.cands, x -> x.index = 1 );
                jt := SortedList( FS76_JordanBlocks( mat( r.Tmats[1] ) ) );
                Add( FS57_R7Rows25[n], rec( jordan := jt,
                     allowed := FS57_MaxTwoElements( Concatenation( List( r.Tmats, mat ), List( c.gens, mat ) ), Length( r.Tmats ), F ) ) );
            od;
        fi;
    od;
end;
if FS76_P = 5 then FS57_ReadR7Rows(); fi;

# the kind of the proto-essential subgroup E for (R7): fail (no condition),
# or rec( allowed := pairs [ order, characteristic polynomial ] )
FS57_R7Kind := function( S, E, N )
    local Phi, pcgsQ, r, tm, jt, row, info;
    if not Index( N, E ) in [ 5, 25 ] then return fail; fi;
    Phi := FrattiniSubgroup( E );
    pcgsQ := ModuloPcgs( E, Phi );
    r := Length( pcgsQ );
    if r > 6 then return fail; fi;
    tm := FS76_FrattiniMatrix( pcgsQ, g -> g^( First( GeneratorsOfGroup( N ), x -> not x in E ) ) );
    jt := SortedList( FS76_JordanBlocks( tm ) );
    if Index( N, E ) = 25 then
        row := First( FS57_R7Rows25[r], x -> x.jordan = jt );
    else
        # for E not elementary abelian: the closures inside Aut(E) ((N5) in tests5.g)
        if not IsElementaryAbelian( E ) then
            info := FS57_ClosureInfoOf( S, E, N );
            if info <> fail then
                if info.nclosures > 0 and info.min2 = 1 then return fail; fi;
                return rec( allowed := info.allowed );
            fi;
        fi;
        row := First( FS57_R7Rows[r], x -> x.jordan = jt );
    fi;
    if row = fail or Length( row.allowed ) = 0 then return fail; fi;
    return rec( allowed := row.allowed );
end;

# (R7): the indices of the S-classes proto.sreps which remain after the pruning,
# or fail if the rule is not applied
FS57_R7Remaining := function( S, proto, h )
    local F, A2, invs, n, kinds, compat, norms, j, E, N, b, beta, img, s, pcgsQ, m, y, one, k, remaining, changed, c, cls, lab, nlab, ords, o;
    F := GF( 5 );
    A2 := SylowSubgroup( h.model, 2 );
    if Size( A2 ) > 1024 then return fail; fi;
    n := Length( proto.sreps );
    nlab := Length( proto.autreps );
    norms := List( proto.sreps, E -> Normalizer( S, E ) );
    # the kind and the compatibility of the Aut(S)-classes
    kinds := List( [ 1 .. nlab ], l -> FS57_R7Kind( S, proto.sreps[ Position( proto.label, l ) ], norms[ Position( proto.label, l ) ] ) );
    compat := List( [ 1 .. nlab ], l -> kinds[l] = fail );
    ords := Set( Concatenation( List( Filtered( kinds, k -> k <> fail ), k -> List( k.allowed, x -> x[1] ) ) ) );
    invs := Filtered( Elements( A2 ), x -> Order( x ) in ords );
    for b in invs do
        if ForAll( compat, x -> x ) then break; fi;
        o := Order( b );
        beta := h.from( b );
        for j in [ 1 .. n ] do
            lab := proto.label[j];
            if compat[lab] or not ForAny( kinds[lab].allowed, x -> x[1] = o ) then continue; fi;
            E := proto.sreps[j];
            img := Image( beta, E );
            if img = E then
                s := One( S );
            else
                s := RepresentativeAction( S, img, E );
                if s = fail then continue; fi;
            fi;
            pcgsQ := ModuloPcgs( E, FrattiniSubgroup( E ) );
            m := FS76_FrattiniMatrix( pcgsQ, g -> ImagesRepresentative( beta, g )^s );
            # the power of m of order o in the coset of m modulo the image of Aut_S(E)
            y := m^ChineseRem( [ o, 5 ], [ 1, 0 ] );
            if Order( y ) <> o then continue; fi;
            if not [ o, CharacteristicPolynomial( F, F, y, 1 ) ] in kinds[lab].allowed then continue; fi;
            compat[lab] := true;
        od;
    od;
    remaining := [ 1 .. nlab ];
    repeat
        changed := false;
        for c in ShallowCopy( remaining ) do
            if compat[c] then continue; fi;
            j := Position( proto.label, c );
            if ForAny( remaining, d -> d <> c and Size( proto.autreps[d] ) >= Size( norms[j] ) ) then continue; fi;
            RemoveSet( remaining, c ); changed := true;
        od;
    until not changed;
    return Filtered( [ 1 .. n ], j -> proto.label[j] in remaining );
end;

if not IsBound( FS57_UseR7 ) then FS57_UseR7 := true; fi;
FS57_Stage1bOriginal := FS76_Stage1b;
FS76_Stage1b := function( S )
    local p, h, proto, r, O, x, auts, t, cheap, rem, sreps;
    p := FS76_P;
    t := Runtime();
    r := rec( proto := [] );
    cheap := FS76_Cheap( S );
    if cheap.status <> "survive" then
        r.status := "reject"; r.reason := Concatenation( "Stage 1a: ", cheap.reason ); r.autorder := 0; r.time := Runtime() - t; return r;
    fi;
    FS76_PrepareGroup( S );
    h := FS_AutHandle( S );
    r.autorder := Size( h.model );
    if p >= 5 and IsPrimePowerInt( r.autorder ) and r.autorder mod p = 0 then
        r.status := "reject"; r.reason := "Aut(S) is a p-group (R0)"; r.time := Runtime() - t; return r;
    fi;
    proto := ProtoEssentialSubgroups( S, rec( candidates := List( cheap.cands, c -> c.E ), test := FS76_IsCandidate ) );
    r.proto := List( [ 1 .. Length( proto.autreps ) ], function( k ) local E;
                     E := proto.autreps[k];
                     return rec( order := Size( E ), index := Index( Normalizer( S, E ), E ),
                     elab := IsElementaryAbelian( E ), abelian := IsAbelian( E ), rank := RankPGroup( E ),
                     nS := Number( proto.label, l -> l = k ) ); end );
    r.nclosure := Length( proto.sreps );
    r.ncheap := Length( cheap.cands );
    if Length( proto.sreps ) = 0 then r.status := "reject"; r.reason := "no proto-essential subgroup (R4)"; r.time := Runtime() - t; return r; fi;
    if FS_CharacteristicSubgroupTest( proto.sreps, S ) then
        r.status := "reject"; r.reason := "characteristic subgroup in all proto-essentials (R5)"; r.time := Runtime() - t; return r;
    fi;
    if Length( proto.sreps ) = 1 and IsNormal( S, proto.sreps[1] ) then
        r.status := "reject"; r.reason := "a single proto-essential subgroup, normal in S (R3a)"; r.time := Runtime() - t; return r;
    fi;
    O := FS76_OpResidual( h.model, p );
    r.OpAutIndex := Size( h.model ) / Size( O );
    auts := List( GeneratorsOfGroup( O ), h.from );
    x := ClosureGroup( FS_CommutatorWithAutomorphisms( S, auts ), Concatenation( List( proto.sreps, GeneratorsOfGroup ) ) );
    if Size( x ) < Size( S ) then
        r.status := "reject"; r.reason := "[S,O^p(Aut(S))] and the proto-essentials do not generate S (R6)"; r.time := Runtime() - t; return r;
    fi;
    # (R7)
    if FS57_UseR7 and p = 5 then
        rem := FS57_R7Remaining( S, proto, h );
        if rem <> fail and Length( rem ) < Length( proto.sreps ) then
            sreps := proto.sreps{ rem };
            r.status := "reject";
            if Length( sreps ) = 0 then
                r.reason := "no proto-essential subgroup compatible with Aut(S) (R7)";
            elif FS_CharacteristicSubgroupTest( sreps, S ) then
                r.reason := "characteristic subgroup in all proto-essentials compatible with Aut(S) (R7, R5)";
            elif Length( sreps ) = 1 and IsNormal( S, sreps[1] ) then
                r.reason := "a single proto-essential subgroup compatible with Aut(S), normal in S (R7, R3a)";
            elif Size( ClosureGroup( FS_CommutatorWithAutomorphisms( S, auts ), Concatenation( List( sreps, GeneratorsOfGroup ) ) ) ) < Size( S ) then
                r.reason := "[S,O^p(Aut(S))] and the proto-essentials compatible with Aut(S) do not generate S (R7, R6)";
            else
                r.status := "survive";
            fi;
            if r.status = "reject" then r.time := Runtime() - t; return r; fi;
        fi;
    fi;
    r.status := "survive";
    r.time := Runtime() - t;
    return r;
end;
