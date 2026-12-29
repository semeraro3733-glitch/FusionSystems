#############################################################################
##  known_pairs.g   test of the filter (REDUCTION.md, Section 8) on the known systems
##
##  For every system F in results/<DIR>/ and every large member E of E* that is normal in S with |S/E| = 3:  all pairs (S,W), W = [ Omega_1(Z(E)), R ],
##  R = [R,x] a smallest x-invariant r-subgroup of O^{3'}(Aut_F(E)) that acts non-trivially on Omega_1(Z(E)).  Then
##    - an essential subgroup P <> E with W not in P must be as in Lemma V;
##    - filter 1 may reject (S,W) only with the reason "V_0 invariant", and only if W is Aut_F(P)-invariant for P = S and all essential P <> E;
##    - if the pair is not of type (b), every essential P <> E must be in the list of filter 2, up to conjugacy in F, and filter 2 must not reject.
##  To be set before: DIR (for example "3_7"), GENDIR (the directory scripts/), OUT; optional MODD, RESD.
##
Read( Concatenation( GENDIR, "/direct.g" ) );; Read( Concatenation( GENDIR, "/v5.g" ) );; Read( Concatenation( GENDIR, "/v5b.g" ) );; Read( Concatenation( GENDIR, "/next.g" ) );;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" ), "../../../results/load.g" ) );;
if not IsBound( MODD ) then MODD := 1;; RESD := 0;; fi;
KP := rec( systems := 0, small := 0, E := 0, pairs := 0, typeb := 0, survive := 0, inv := 0, big := 0, b9 := 0, b27 := 0, b81 := 0, b1_27 := 0, b1_81 := 0, notInList := 0, bad := 0 );;
KP_Line := function( s ) local o; o := OutputTextFile( OUT, true ); SetPrintFormattingStatus( o, false ); PrintTo( o, s, "\n" ); CloseStream( o ); end;;
KP_Bad := function( arg ) KP.bad := KP.bad + 1; KP_Line( Concatenation( "BAD ", JoinStringsWithSeparator( List( arg, String ), " " ) ) ); end;;
# the subgroups [ O, R ], O = Omega_1( Z( E ) ), for the smallest R as above
KP_Ws := function( S, E, A )
    local O, pc, F, one, gens, M, hom, P, x, res, y, J, r, R, mats, v, seen, W, X, C, cl;
    F := GF( 3 ); one := One( F ); O := Omega( Center( E ), 3 ); pc := Pcgs( O );
    gens := List( GeneratorsOfGroup( A ), a -> List( pc, g -> ExponentsOfPcElement( pc, ImagesRepresentative( a, g ) ) * one ) );
    X := First( GeneratorsOfGroup( S ), g -> not g in E ); x := List( pc, g -> ExponentsOfPcElement( pc, g^X ) * one );
    M := Group( Concatenation( gens, [ x ] ) );
    hom := ActionHomomorphism( M, Filtered( Elements( F^Length( pc ) ), w -> not IsZero( w ) ), OnRight, "surjective" );
    P := NormalClosure( Image( hom ), SylowSubgroup( Image( hom ), 3 ) ); x := Image( hom, x );      # O^{3'}
    C := Centralizer( P, x ); cl := Orbits( C, AsList( ConjugacyClass( P, x ) ) ); res := [];
    for y in cl do
        J := Group( x, y[1] ); if Size( J ) = 3 then continue; fi;
        r := Set( Factors( Size( J ) / 3 ) ); if Size( J ) mod 9 = 0 or Length( r ) <> 1 or r[1] = 3 then continue; fi;
        R := PCore( J, r[1] ); if 3 * Size( R ) <> Size( J ) then continue; fi;
        # smallest: [ Phi( R ), x ] = 1 and R/Phi( R ) irreducible, that is, every x-invariant proper subgroup [ R_1, x ] is trivial
        if Size( CommutatorSubgroup( FrattiniSubgroup( R ), Group( x ) ) ) <> 1 then continue; fi;
        if ForAny( ConjugacyClass( J, x ), z -> z <> x and Size( Group( x, z ) ) < Size( J ) and Size( Group( x, z ) ) > 3 ) then continue; fi;
        for R in Orbit( C, R ) do
            mats := List( GeneratorsOfGroup( R ), g -> PreImagesRepresentative( hom, g ) );
            v := BaseMat( Concatenation( List( mats, m -> m - One( m ) ) ) );
            W := Subgroup( S, List( v, w -> PcElementByExponentsNC( pc, List( w, IntFFE ) ) ) );
            if not W in res then Add( res, W ); fi;
        od;
    od;
    return res;
end;;
# small: Aut_F( P )/Inn( P ) has O^{3'} = SL_2(3) (order 24) and P has one non-central factor for it
T1_SmallAny := function( A, P )
    return Size( NormalClosure( A, SylowSubgroup( A, 3 ) ) ) = 24 * Size( P ) / Size( Center( P ) );
end;;
# the pcgs of S used by V5_Adapt
KP_AdaptPc := function( S )
    local ser, i;
    if IsBound( S!.kpPc ) then return S!.kpPc; fi;
    ser := RefinedLowerCentralSeries( S );
    S!.kpPc := PcgsByPcSequence( ElementsFamily( FamilyObj( S ) ), List( [ 1 .. Length( ser ) - 1 ], i -> First( GeneratorsOfGroup( ser[i] ), g -> not g in ser[i+1] ) ) );
    return S!.kpPc;
end;;
# E small: A_E/Inn( E ) = SL_2(3) and [ E, O^3( A_E ) ] = 3^2 or 3^{1+2}
KP_IsSmall := function( AE, E )
    local R, V;
    if Size( AE ) <> 24 * Size( E ) / Size( Center( E ) ) then return false; fi;
    R := NormalClosure( AE, SylowSubgroup( AE, 2 ) );
    V := Subgroup( E, Concatenation( List( GeneratorsOfGroup( R ), a -> List( GeneratorsOfGroup( E ), g -> g^-1 * ImagesRepresentative( a, g ) ) ) ) );
    V := NormalClosure( E, V );
    return Size( V ) = 9 or ( Size( V ) = 27 and not IsAbelian( V ) );
end;;
KP_IsInv := function( A, W ) return ForAll( GeneratorsOfGroup( A ), a -> ForAll( GeneratorsOfGroup( W ), w -> ImagesRepresentative( a, w ) in W ) ); end;;
KP_Cache := [];;
KP_System := function( name, j, F )
    local S, Z, ess, aut, i, E, A, AE, Ws, W, k, c, r1, r2, tb, noninv, P, N, d, T, small, bl, conj, S1, iso, l, found, Q;
    S := F!.S; Z := Omega( Center( S ), 3 ); ess := F!.ess; aut := EssentialAutomizers( F ); KP.systems := KP.systems + 1;
    for i in [ 1 .. Length( ess ) ] do
        E := ess[i]; if Index( S, E ) <> 3 then continue; fi;
        A := aut[i]; AE := NormalClosure( A, SylowSubgroup( A, 3 ) ); if KP_IsInv( AE, Z ) then continue; fi;
        if KP_IsSmall( AE, E ) then KP.small := KP.small + 1; continue; fi;
        KP.E := KP.E + 1;
        Ws := KP_Ws( S, E, A ); if Length( Ws ) = 0 then KP_Bad( name, j, "no pair" ); fi;
        for W in Ws do
            KP.pairs := KP.pairs + 1; bl := V5_Blocks( S, W );
            # essential subgroups that do not contain W
            for k in [ 1 .. Length( ess ) ] do
                P := ess[k]; if k = i or IsSubset( P, W ) then continue; fi;
                N := Normalizer( S, P );
                if Index( N, P ) <> 3 or Sum( bl ) <> 1 or not T1_SmallAny( aut[k], P ) then KP_Bad( name, j, "Lemma V", Size( W ), Size( P ), Index( N, P ), bl ); fi;
                if Size( Intersection( W, P ) ) * 3 = Size( W ) and Size( W ) > 9 then
                    if bl <> [ 0, 1 ] then KP_Bad( name, j, "Lemma V (b')", Size( W ), bl ); fi;
                    if Size( W ) = 27 then KP.b1_27 := KP.b1_27 + 1; else KP.b1_81 := KP.b1_81 + 1; fi;
                elif Size( W ) = 9 then KP.b9 := KP.b9 + 1; elif Size( W ) = 27 then KP.b27 := KP.b27 + 1; else KP.b81 := KP.b81 + 1; fi;
            od;
            c := First( KP_Cache, x -> x.name = name and x.W = GeneratorsOfGroup( W ) );
            if c = fail then
                r1 := V5_Test( S, W ); tb := Length( SM_TypeB( V5_Last.S, V5_Last.W, V5_Last.E, V5_Last.k0, V5_Last.n ) ) > 0;
                if r1.status = "survive" and not tb then r2 := NX_Test( S, W ); iso := V5_Adapt( S, W );
                    l := List( r2.left, x -> Subgroup( S, List( GeneratorsOfGroup( x.E ), g -> PcElementByExponentsNC( KP_AdaptPc( S ), ExponentsOfPcElement( Pcgs( r2.S ), g ) ) ) ) );
                else r2 := fail; l := []; fi;
                c := rec( name := name, W := GeneratorsOfGroup( W ), r1 := r1, tb := tb, r2 := r2, l := l ); Add( KP_Cache, c );
            fi;
            noninv := not KP_IsInv( AutomizerOfS( F ), W ) or ForAny( [ 1 .. Length( ess ) ], k -> k <> i and ( not IsSubset( ess[k], W ) or not KP_IsInv( aut[k], W ) ) );
            if c.tb then KP.typeb := KP.typeb + 1; continue; fi;
            if c.r1.status = "reject" then
                if c.r1.reason = "V_0 invariant" and not noninv then KP.inv := KP.inv + 1; else KP_Bad( name, j, "filter 1:", c.r1.reason, Size( W ) ); fi;
                continue;
            fi;
            KP.survive := KP.survive + 1;
            if c.r2.status = "reject" then KP_Bad( name, j, "filter 2:", c.r2.reason, Size( W ) ); fi;
            for k in [ 1 .. Length( ess ) ] do
                if k = i then continue; fi; P := ess[k];
                found := ForAny( c.l, Q -> Size( Q ) = Size( P ) and IsConjugate( S, Q, P ) );
                if not found then KP.notInList := KP.notInList + 1; if not ForAny( c.l, Q -> Size( Q ) = Size( P ) and IsFConjugate( F, Q, P ) ) then KP_Bad( name, j, "essential subgroup of order", Size( P ), "not in the list" ); fi; fi;
            od;
        od;
    od;
end;;
PrintTo( OUT, "" );;
KP_G := FusionResultsGroups( DIR );;
for KP_I in [ 1 .. Length( KP_G ) ] do
    if KP_I mod MODD <> RESD then continue; fi;
    KP_Cache := [];; KP_T := Runtime();;
    for KP_J in [ 1 .. KP_G[KP_I][2] ] do KP_System( KP_G[KP_I][1], KP_J, FusionResult( DIR, KP_G[KP_I][1], KP_J ) ); od;
    KP_Line( Concatenation( DIR, "/", KP_G[KP_I][1], ": ", String( KP_G[KP_I][2] ), " systems, ", JoinStringsWithSeparator( List( Collected( List( KP_Cache, c -> [ Size( Subgroup( Parent( Group( c.W ) ), c.W ) ), c.tb, c.r1.status ] ) ), String ), " " ), ", bad ", String( KP.bad ), ", ", String( Runtime() - KP_T ), " ms" ) );
od;
KP_Line( Concatenation( DIR, ": ", JoinStringsWithSeparator( List( [ "systems", "small", "E", "pairs", "typeb", "survive", "inv", "b9", "b27", "b81", "b1_27", "b1_81", "notInList", "bad" ], k -> Concatenation( k, " ", String( KP.( k ) ) ) ), ", " ) ) );
QUIT;
