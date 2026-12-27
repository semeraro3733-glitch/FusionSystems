# The case list of notes.md, checked configuration by configuration (8 December 2026).
# For each nucleus orbit of SmallGroup(729, PID) (representative P_N of the ladder's level 0): every possible
# configuration of a Z-mover E (Case A: Phi <= E, Z(E) <= Phi; B0: Phi <= E, Z(E) not in Phi (only when V0 <> 0);
# B: E not >= Phi), and the rule of notes.md that excludes it, or "TEST" (a configuration tested by filt39.h), or
# "OPEN" (not decided here; then the notes give the argument by hand).  Uses only f and beta (the nucleus), so the
# verdicts hold for every descendant whose nucleus part lies in the orbit.
# Run (in validation/r4c3_big):  gap -q -c 'PID := 453;' cases39.g
SetPrintFormattingStatus( "*stdout*", false );
Read( "par39.g" ); Read( Concatenation( "mats", String( PID ), ".g" ) );
F3 := GF(3); D := PAR39.( PID );
MATS := List( MATS39, m -> ImmutableMatrix( F3, m * One( F3 ) ) );
GM := Group( MATS );
NormP := function( P ) local T, R, piv; T := TransposedMat( P{[1..4]} ); R := TriangulizedMat( T ); piv := List( R, PositionNonZero );
    return P * TransposedMat( T{ [ 1 .. 3 ] }{ piv }^-1 ); end;
Act0 := function( P, A ) local Q; Q := NormP( A^-1 * P ); return ImmutableMatrix( F3, Concatenation( Q{[1..4]}, NullMat( 8, 3, F3 ) ) ); end;
orbs := OrbitsDomain( GM, List( Subspaces( F3^4, 3 ), U -> ImmutableMatrix( F3, Concatenation( TransposedMat( List( CanonicalBasis( U ), List ) ), NullMat( 8, 3, F3 ) ) ) ), Act0 );
fW := function( u, v ) local r, j, i, c; r := [ 0, 0 ] * One( F3 );
    for j in [ 1 .. 4 ] do for i in [ 1 .. 4 ] do if j > i then c := D.FC( j, i ) * One( F3 ); r := r + ( u[j] * v[i] - u[i] * v[j] ) * c; fi; od; od; return r; end;
Vsp := F3^4; Wsp := F3^2; Zsp := F3^3;
SpanL := function( sp, l ) l := Filtered( l, x -> not IsZero( x ) ); if l = [] then return TrivialSubspace( sp ); fi; return Subspace( sp, l ); end;
I := v -> List( v, IntFFE ); IB := U -> List( Basis( U ), I );
Wnz := Filtered( Elements( Wsp ), w -> not IsZero( w ) );
total := rec();
for o in orbs do
    P := o[1];
    B := List( [ 1, 2 ], k -> List( [ 1 .. 4 ], i -> D.BETA[k][i] * One( F3 ) * P{[ 1 .. 4 ]} ) );
    beta := function( w, v ) return Sum( [ 1, 2 ], k -> Sum( [ 1 .. 4 ], i -> w[k] * v[i] * B[k][i] ) ); end;
    bWX := XX -> SpanL( Zsp, Concatenation( List( Basis( XX ), x -> List( Basis( Wsp ), w -> beta( w, x ) ) ) ) );        # beta(W, X)
    bUX := function( UU, XX ) if Dimension( UU ) = 0 or Dimension( XX ) = 0 then return TrivialSubspace( Zsp ); fi;
        return SpanL( Zsp, Concatenation( List( Basis( XX ), x -> List( Basis( UU ), w -> beta( w, x ) ) ) ) ); end;  # beta(U, X)
    WX := function( XX ) local M, bw, bx; bw := Basis( Wsp ); bx := Basis( XX );
        if Dimension( XX ) = 0 then return Wsp; fi;
        M := List( bw, w -> Concatenation( List( bx, x -> beta( w, x ) ) ) );
        return SpanL( Wsp, List( NullspaceMat( M ), c -> c * bw ) ); end;
    CV := function( XX ) local M, bv; bv := Basis( Vsp );
        M := List( bv, v -> Concatenation( List( Basis( XX ), x -> fW( x, v ) ) ) );
        return SpanL( Vsp, List( NullspaceMat( M ), c -> c * bv ) ); end;
    fXX := XX -> SpanL( Wsp, List( Combinations( Basis( XX ), 2 ), c -> fW( c[1], c[2] ) ) );
    NVof := function( XX, wy ) local Ann;
        if Dimension( wy ) = 2 then return Vsp; fi;
        if Dimension( wy ) = 0 then Ann := IdentityMat( 2, F3 ); else Ann := TransposedMat( NullspaceMat( TransposedMat( List( Basis( wy ), List ) ) ) ); fi;
        return SpanL( Vsp, List( NullspaceMat( List( Basis( Vsp ), v -> Concatenation( List( Basis( XX ), x -> fW( x, v ) * Ann ) ) ) ), c -> c * Basis( Vsp ) ) ); end;
    minrk := XX -> Minimum( List( Wnz, w -> Dimension( SpanL( Zsp, List( Basis( XX ), x -> beta( w, x ) ) ) ) ) );
    V0 := SpanL( Vsp, Filtered( Elements( Vsp ), v -> Dimension( WX( Subspace( Vsp, [ v ] ) ) ) = 2 ) );
    Print( "== ", PID, " nucleus orbit of length ", Length( o ), ": beta(w1, x_i) = ", List( B[1], I ), ", beta(w2, x_i) = ", List( B[2], I ),
           ", V0 = ", IB( V0 ), "\n" );
    cnt := rec();
    Add1 := function( key ) if not IsBound( cnt.( key ) ) then cnt.( key ) := 0; fi; cnt.( key ) := cnt.( key ) + 1; end;
    # ---- Case A: Phi <= E = X~ Phi, Z(E) = W_X~ (Z(E) <= Phi); W_X <> 0 needed
    for d in [ 0 .. 3 ] do for XX in Subspaces( Vsp, d ) do
        if Dimension( Intersection( XX, V0 ) ) > 0 and d <= 1 then continue; fi;   # d <= 1 inside V0: Case B0
        wx := WX( XX ); if Dimension( wx ) = 0 then continue; fi;
        if d = 0 then v := "A0: E = Phi, |Out_S(E)| = 3^4 needs dim >= 8 (rule A01)";
        elif d = 1 then v := "A1: E/Phi(E) of dim <= 5 < 6 (rule A01)";
        elif d = 2 then
            if Dimension( Intersection( wx, fXX( XX ) ) ) = 0 then v := "A2: Lemma Q with D = Z(E) cap Phi(E) <= Z (rule A2i)";
            elif wx = fXX( XX ) and Dimension( bWX( XX ) ) <= 2 then v := "A2: Lemma Q with D = E' = <w_X~ z> beta(W, X) (rule A2ii)";
            else v := "A2 OPEN"; fi;
        elif PID = 453 then v := "A3: M1 without a central lift of x1, impossible (by hand, notes)";
        elif PID = 440 then v := "A3: M4 TEST (f440_m4, cases (alpha), (beta))";
        else v := "A3 OPEN"; fi;
        Print( "  A: X = ", IB( XX ), " W_X = ", IB( wx ), " f(X,X) = ", IB( fXX( XX ) ), " beta(W,X) dim ", Dimension( bWX( XX ) ), ": ", v, "\n" );
        Add1( v{[ 1 .. Minimum( 12, Length( v ) ) ]} );
    od; od;
    # ---- Case B0 (V0 <> 0): Y = V0, Phi <= E = X~ Phi, X <= C_V(V0), a lift of V0 central in E
    if Dimension( V0 ) > 0 then
        C := CV( V0 );
        for XX in Filtered( Concatenation( List( [ 1 .. Dimension( C ) ], k -> AsList( Subspaces( C, k ) ) ) ), XX -> IsSubset( XX, V0 ) ) do
            wx := WX( XX ); d := Dimension( XX );
            if d = 1 then v := "B0-1: E = R0, L_2(27) needs dim [R0, S] = 3 (rule R0)";
            elif d = 2 then
                if ForAny( Filtered( Elements( Vsp ), u -> not u in XX ), u -> Dimension( bUX( wx, Subspace( Vsp, [ u ] ) ) ) = 0 ) then
                    v := "B0-2: u outside X with |[Z(E), u]| <= 3 against the natural A6/SL_2(9) module (rule B02)";
                else v := "B0-2 OPEN"; fi;
            elif PID = 453 then v := "B0-3: M1 with a central lift of x1 TEST (f453_m1)";
            elif PID = 440 then v := "B0-3: M4 with a central lift of x4 TEST (f440_m4, (Zc))";
            else v := "B0-3 OPEN"; fi;
            Print( "  B0: X = ", IB( XX ), " W_X = ", IB( wx ), " f(X,X) = ", IB( fXX( XX ) ), " beta(W,X) dim ", Dimension( bWX( XX ) ), ": ", v, "\n" );
            Add1( v{[ 1 .. Minimum( 12, Length( v ) ) ]} );
        od;
    fi;
    # ---- Case B: E not >= Phi; Y = Z(E)Phi/Phi <> 0 isotropic, W_Y = {w : beta(w, Y) = 0} <> W, Y <= X <= C_V(Y), f(X,X) <= W_Y
    for dy in [ 1, 2, 3 ] do for YY in Subspaces( Vsp, dy ) do
        if Dimension( fXX( YY ) ) > 0 then continue; fi;
        wy := WX( YY ); if Dimension( wy ) = 2 then continue; fi;
        C := CV( YY );
        for XX in Filtered( Concatenation( List( [ dy .. Dimension( C ) ], k -> AsList( Subspaces( C, k ) ) ) ), XX -> IsSubset( XX, YY ) ) do
            if not IsSubset( wy, fXX( XX ) ) then continue; fi;
            b := 2 - Dimension( wy ); dx := Dimension( XX ); NV := NVof( XX, wy ); nv := Dimension( NV ) - dx; wx := WX( XX );
            if dx = 1 then v := "B-X1: abelian, offender of order 3 from Phi against |Out_S(E)| >= 27 (rule X1)";
            elif dy = 1 and dx = 2 and b = 2 then v := "B-void: E would be abelian, so Y = X (rule void)";
            elif dy = 1 and dx = 2 and b = 1 then
                if nv = 0 then
                    y := Basis( YY )[1]; x := First( Basis( XX ), x -> not x in YY ); w0 := Basis( wy )[1];
                    if bWX( YY ) = SpanL( Zsp, [ beta( w0, x ) ] ) then v := "B-Mov1: beta(W, y) = <beta(w0, x)> <= E' (rule Mov1)";
                    else v := "B-Mov1 OPEN"; fi;
                elif nv = 1 then v := "B-Q: |E| = 3^6, Out_S(E) = 3^2, Lemma Q on Phi(E) <= Z(E) <= E (rule Q1)";
                else v := "B-27n: |Out_S(E)| = 27 needs E elementary abelian of order 3^6, but E is not abelian (rule N27)"; fi;
            elif dy = 2 and dx = 2 and b = 2 then
                if nv > 0 then v := "B-dim: |E| = 3^5, |Out_S(E)| >= 27 (rule N27)";
                elif minrk( XX ) = 1 then v := "B-H2: offender Out_S(E) = Phi E/E of order 9, some w with |[E, w]| = 3 (rule H2)";
                elif PID = 469 then v := "B-B3 TEST (f469_plane)"; else v := "B-22b2 OPEN"; fi;
            elif dy = 2 and dx = 2 and b = 1 then
                if nv >= 1 and ForAny( Filtered( Wnz, w -> not w in wy ), w -> Dimension( SpanL( Zsp, List( Basis( XX ), x -> beta( w, x ) ) ) ) = 1 ) then
                    v := "B-off3: abelian, offender of order 3 from Phi against |Out_S(E)| >= 9 (rule Off3)";
                elif nv = 2 and PID = 440 then v := "B-U33: |E| = 3^6 abelian, |Out_S(E)| = 27, S/E = 3^{1+2}_+: U_3(3) lemma (rule U33)";
                else v := "B-22 OPEN"; fi;
            elif dy = 1 and dx = 3 and b = 1 and nv = 0 then
                y := Basis( YY )[1];
                if IsSubset( bUX( wy, XX ), bWX( YY ) ) then v := "B-Mov3: beta(W, y) <= beta(W_Y, X) <= E' (rule Mov3)";
                elif PID = 453 and ( IsSubset( Subspace( Vsp, [ [1,0,0,0], [0,1,0,0] ] * One( F3 ) ), YY ) or IsSubset( Subspace( Vsp, [ [0,0,1,0], [0,0,0,1] ] * One( F3 ) ), YY ) ) then
                    v := "B-pp TEST: pure point (f453_pure, f453_pure1)";
                else v := "B-13 OPEN"; fi;
            else v := "B-other OPEN"; fi;
            Print( "  B: Y = ", IB( YY ), " X = ", IB( XX ), " W_Y = ", IB( wy ), " W_X = ", IB( wx ), " NV/X = ", nv, " b = ", b,
                   " beta(W,Y) = ", IB( bWX( YY ) ), " beta(W_Y,X) = ", IB( bUX( wy, XX ) ), " beta(W,X) dim ", Dimension( bWX( XX ) ),
                   " minrk ", minrk( XX ), ": ", v, "\n" );
            Add1( v{[ 1 .. Minimum( 12, Length( v ) ) ]} );
        od;
    od; od;
    Print( "  summary: ", cnt, "\n" );
od;
QUIT;
