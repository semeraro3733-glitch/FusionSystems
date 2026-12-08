# Orbit ladder for the descendants S = Qs/U of order 3^9 with |P_2(S)| = 9 of a parent Q of order 3^7 and p-class 2
# (8 December 2026).  Read after cand9.g in the same session (NOQUIT := true; NSAMPLE := 0), which defines Qs, the
# basis B of the multiplicator M (nucleus N first, nN = dim N), the matrices GMB of generators of G_M (the action of
# Aut(Q) on M, in the basis B, on row vectors), KER3 and the data file of the tier-1 filter.
# Points: P' (m x 2 over GF(3); row i = image in Z = M/U = GF(3)^2 of the i-th vector of the adapted basis B' = C B),
# U = left kernel of P = C^-1 P', rank P'_N = 2 (U + N = M); normal form: (P'_N)^T in reduced row echelon form.  G_M
# acts by P' -> Norm(g'^-1 P') (g' = C g C^-1).  B' runs through a G_M-composition series of M/N (dimensions
# D[1] = nN < D[2] < ... of the terms M_j), so the truncation of P' to the rows 1 .. D[j+1] is equivariant.
# Level 0 (the rows of N) is done by lev0.c when dim N >= LEV0MIN (default 7; up to 8 069 620 points for dim N = 9).
# Levels 0 (the rows of N) to KT are done here: orbits and stabilisers of the truncated points, by the permutation
# action of the stabiliser of a point of level j-1 on its fibre (3^(2 f) completions).  For each orbit at level KT (a
# node) the affine action c -> L c + t of its stabiliser H on the remaining F = 2 (m - D[KT+1]) coordinates (rows
# D[KT+1]+1 .. m of P', row-major) is written to NODEFILE, generators of the subgroup of H acting by translations
# first (so that their span T is the full translation part of H, normalised by H).  KT is the first level with
# F <= FMAX.  Format (enum9.c):
#   "H9 <PORD> <PID> <m> <nN> <F> <KER3> <expected number of orbits> <number of nodes> <|G_M|> <K3P>" (K3P = the
#   3'-part of |ker(Aut(Q) -> G_M)|, for the 3'-part of |Aut(S)|; node files before 8 Dec 13:00 UTC lack it)
#   "C <m^2 digits of C^-1, row-major>"   "B <m^2 digits of B (rows in the pc coordinates of M)>"
#   per node "N <2m digits of P', row-major, the last F/2 rows zero> <ngen> <|H|> x<chi_1 .. chi_ngen>h<chi_H>", then per
#   generator "G <F^2 digits of L, row-major> <F digits of t>".  chi(h) = det of the action of h on N/(N cap U) = M/U
#   (the same for all U of the node; 1 or 2 = -1), a homomorphism on H, for Lemma X2d; chi_j for the generator lines,
#   chi_H = 1 iff chi is trivial on all of H (node files before 8 Dec 14:00 UTC lack the token).  Then
#   "a<4 digits of A_h, row-major, per generator line>r<rH>": A_h = Y_h^-1 with Y_h = (g'^-1 P'){piv} is the action
#   of h on the Z-coordinates z = v P (g P = P A_h for g in Stab_{G_M}(U), row vectors z -> z A_h), a homomorphism on
#   H, the same for all U of the node; rH = sum of 2^i over the lines i (0: (1,0), 1: (0,1), 2: (1,1), 3: (1,2)) that
#   are the (-1)-eigenline of some A_h of determinant -1 (a reflection), h in H (Lemma X2e; node files before
#   8 Dec 16:00 UTC lack the token).
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 9131; NSAMPLE := 0; NOQUIT := true; TAG := "p";' \
#            validation/c3gen/cand9.g validation/c3gen/ladder9.g
if not IsBound( FMAX ) then FMAX := 16; fi;
if not IsBound( CHECKHOM ) then CHECKHOM := true; fi;
if not IsBound( LEV0MIN ) then LEV0MIN := 7; fi;   # level 0 in C (lev0.c) for dim N >= LEV0MIN
if not IsBound( LEV0EXE ) then LEV0EXE := Concatenation( FS39_Path( "validation/c3gen" ), "/lev0" ); fi;
if not IsBound( NODEFILE ) then NODEFILE := Concatenation( OUTDIR, "/nodes9", TAG, "_", String( PORD ), "_", String( PID ), ".txt" ); fi;
tl0 := Runtime();
EXPECT := 0;
for lr in GRPS39_CLASS_MATRIX do for lc in lr do for x in lc do
    if x[1] = PORD and x[2] = PID then EXPECT := EXPECT + x[3]; fi;
od; od; od;
# the composition series of M/N and the adapted basis B' = C B
for A in GMB do if not IsZero( A{[ 1 .. nN ]}{[ nN + 1 .. m ]} ) then Error( "ladder9: N is not invariant" ); fi; od;
cs := MTX.BasesCompositionSeries( GModuleByMats( List( GMB, A -> A{[ nN + 1 .. m ]}{[ nN + 1 .. m ]} ), F3 ) );
Wb := [];
for i in [ 2 .. Length( cs ) ] do
    if Length( cs[i-1] ) = 0 then new := List( cs[i] ); else new := BaseSteinitzVectors( List( cs[i] ), List( cs[i-1] ) ).factorspace; fi;
    if Length( new ) <> Length( cs[i] ) - Length( cs[i-1] ) or RankMat( Concatenation( List( cs[i-1] ), new ) ) <> Length( cs[i] )
       or RankMat( Concatenation( List( cs[i] ), new ) ) <> Length( cs[i] ) then Error( "ladder9: adapted basis" ); fi;
    Append( Wb, new );
od;
D := Concatenation( [ nN ], List( cs{[ 2 .. Length( cs ) ]}, b -> nN + Length( b ) ) );
if D[ Length( D ) ] <> m then Error( "ladder9: composition series" ); fi;
C := ImmutableMatrix( F3, Concatenation( IdentityMat( m, F3 ){[ 1 .. nN ]},
                                          List( Wb, w -> Concatenation( ListWithIdenticalEntries( nN, Zero( F3 ) ), w ) ) ) );
Cinv := C^-1;
for A in GMB do
    Ap := C * A * Cinv;
    for k in D do if not IsZero( Ap{[ 1 .. k ]}{[ k + 1 .. m ]} ) then Error( "ladder9: the flag is not invariant" ); fi; od;
od;
KT := First( [ 1 .. Length( D ) ], j -> 2 * ( m - D[j] ) <= FMAX ) - 1;   # level KT: rows 1 .. D[KT+1]
FTOP := 2 * ( m - D[ KT + 1 ] );
Say( "#L composition series of M/N: dims ", D - nN, "; top level ", KT, " (rows 1..", D[ KT + 1 ], "), top fibre 3^", FTOP,
     ", expected ", EXPECT, " orbits (", Runtime() - tl0, " ms)" );
# the group: pc if soluble, else permutations
if IsSolvableGroup( GM ) then iso := IsomorphismPcGroup( GM ); else iso := IsomorphismPermGroup( GM ); fi;
GG := Image( iso );
IsPcG := IsPcGroup( GG );
GensOf := function( H ) if IsPcG then return Pcgs( H ); else return GeneratorsOfGroup( H ); fi; end;
MatInvP := h -> ImmutableMatrix( F3, C * PreImagesRepresentative( iso, h^-1 ) * Cinv );   # g'^-1 in the basis B'
NormP := function( P )
    local T, R, piv;
    T := TransposedMat( P{[ 1 .. nN ]} ); R := TriangulizedMat( T ); piv := List( R, PositionNonZero );
    if Length( piv ) < 2 or piv[2] > nN then Error( "ladder9: rank of the nucleus part < 2" ); fi;
    return ImmutableMatrix( F3, P * TransposedMat( T{[ 1, 2 ]}{ piv{[ 1, 2 ]} }^-1 ) );
end;
LDigits := l -> Concatenation( "", Concatenation( List( l, x -> String( IntFFE( x ) ) ) ) );   # "" (not "[  ]") for an empty list
# all vectors of GF(3)^F in the order of NumberFFVector
AllVecs := function( F )
    local V;
    if F = 0 then return [ [] ]; fi;
    V := List( [ 0 .. 3^F - 1 ], function( n ) local v, i; v := []; for i in [ 1 .. F ] do v[F + 1 - i] := n mod 3; n := QuoInt( n, 3 ); od; return v * One( F3 ); end );
    return ImmutableMatrix( F3, V );
end;
# the affine map X -> L X + t (X = the rows a+1 .. b of P', as a vector of length 2(b-a), row-major) induced by G
# (= g'^-1 for an element fixing the truncation of Pk to the rows 1 .. a; Pk has b rows, the last b - a zero)
AffineOn := function( Pk, G, a, b )
    local Gb, img, t, L, j, E;
    Gb := G{[ 1 .. b ]}{[ 1 .. b ]};
    img := function( E ) local Q; Q := NormP( Gb * E ); if Q{[ 1 .. a ]} <> Pk{[ 1 .. a ]} then Error( "ladder9: not in the stabiliser" ); fi;
                         return Concatenation( List( Q{[ a + 1 .. b ]}, List ) ); end;
    t := img( Pk );
    L := [];
    for j in [ 1 .. 2 * ( b - a ) ] do
        E := MutableCopyMat( Pk ); E[ a + QuoInt( j - 1, 2 ) + 1 ][ ( j - 1 ) mod 2 + 1 ] := One( F3 );
        Add( L, img( E ) - t );
    od;
    if L = [] then return [ [], t ]; fi;
    return [ ImmutableMatrix( F3, TransposedMat( L ) ), t ];
end;
PermOfAffine := function( af, V )
    local img;
    if af[1] = [] then return (); fi;
    img := V * TransposedMat( af[1] );
    return PermList( List( img, v -> NumberFFVector( v + af[2], 3 ) + 1 ) );
end;
# level 0: the normalised P'_N (for nN >= LEV0MIN in C, lev0.c: orbits of G_M on the 2-dimensional subspaces of
# N with Schreier generators; the stabilisers are closed up to the order |G_M| / orbit size)
gens := GensOf( GG );
Ginv := List( gens, MatInvP );
nodes := [];
if nN >= LEV0MIN then
    NP0 := ( 3^nN - 1 ) * ( 3^( nN - 1 ) - 1 ) / 16;
    f0in := Concatenation( OUTDIR, "/lev0in", TAG, "_", String( PORD ), "_", String( PID ), ".txt" );
    f0out := Concatenation( OUTDIR, "/lev0out", TAG, "_", String( PORD ), "_", String( PID ), ".txt" );
    # (without print formatting: for nN = 9 the A lines have 83 characters, and GAP would break them with a backslash,
    # which lev0 cannot read; this stopped 2187#6477 on 8 December 2026)
    f0s := OutputTextFile( f0in, false ); SetPrintFormattingStatus( f0s, false );
    AppendTo( f0s, "L0 ", nN, " ", Length( gens ), "\n" );
    for G in Ginv do AppendTo( f0s, "A ", LDigits( Concatenation( List( G{[ 1 .. nN ]}{[ 1 .. nN ]}, List ) ) ), "\n" ); od;
    CloseStream( f0s );
    if Process( DirectoryCurrent(), LEV0EXE, InputTextNone(), OutputTextUser(), [ f0in, f0out ] ) <> 0 then Error( "ladder9: lev0 failed" ); fi;
    WordEl := l -> Product( List( l, i -> gens[i] ), One( GG ) );
    FinishNode := function( nd, osz )
        if nd = fail then return; fi;
        if Size( GG ) <> Size( nd.H ) * osz then Error( "ladder9: level 0 stabiliser of order ", Size( nd.H ), ", orbit ", osz ); fi;
        Unbind( nd.rep ); Add( nodes, nd );
    end;
    inp := InputTextFile( f0out ); nd := fail; osz := 0; SUMO := 0; NE := fail;
    while true do
        line := ReadLine( inp );
        if line = fail then break; fi;
        fl := SplitString( Chomp( line ), " " );
        if fl[1] = "O" then
            FinishNode( nd, osz );
            dg := List( fl[3], c -> IntChar( c ) - 48 ) * One( F3 );
            rep := ImmutableMatrix( F3, TransposedMat( [ dg{[ 1 .. nN ]}, dg{[ nN + 1 .. 2 * nN ]} ] ) );
            if NormP( rep ) <> rep then Error( "ladder9: lev0 representative not normalised" ); fi;
            osz := Int( fl[4] ); SUMO := SUMO + osz;
            nd := rec( P := ImmutableMatrix( F3, Concatenation( rep, NullMat( m - nN, 2, F3 ) ) ), H := TrivialSubgroup( GG ), rep := rep );
        elif fl[1] = "S" then
            if Size( nd.H ) * osz < Size( GG ) then
                fl := List( fl{[ 2 .. Length( fl ) ]}, Int );
                l1 := fl[1]; g := fl[ l1 + 2 ]; l2 := fl[ l1 + 3 ];
                el := WordEl( fl{[ 2 .. l1 + 1 ]} ) * gens[g] * WordEl( fl{[ l1 + 4 .. l1 + 3 + l2 ]} )^-1;
                if NormP( MatInvP( el ){[ 1 .. nN ]}{[ 1 .. nN ]} * nd.rep ) <> nd.rep then Error( "ladder9: lev0 Schreier generator moves the point" ); fi;
                nd.H := ClosureSubgroupNC( nd.H, el );
            fi;
        elif fl[1] = "E" then
            NE := List( fl{[ 2, 3 ]}, Int );
        fi;
    od;
    CloseStream( inp );
    FinishNode( nd, osz );
    if NE = fail or NE[1] <> Length( nodes ) or NE[2] <> NP0 or SUMO <> NP0 then Error( "ladder9: lev0 output incomplete" ); fi;
    RemoveFile( f0in ); RemoveFile( f0out );
else
    if nN = 2 then pts0 := [ IdentityMat( 2, F3 ) ];
    else pts0 := List( Subspaces( F3^nN, 2 ), V -> NormP( TransposedMat( List( Basis( V ), List ) ) ) ); fi;
    pts0 := Set( List( pts0, p -> ImmutableMatrix( F3, p ) ) );
    NP0 := Length( pts0 );
    perms0 := List( Ginv, G -> List( pts0, p -> Position( pts0, NormP( G{[ 1 .. nN ]}{[ 1 .. nN ]} * p ) ) ) );
    if ForAny( perms0, l -> fail in l ) then Error( "ladder9: level 0 action" ); fi;
    perms0 := List( perms0, PermList );
    if fail in perms0 then Error( "ladder9: level 0 action" ); fi;
    orbs := OrbitsDomain( GG, [ 1 .. Length( pts0 ) ], gens, perms0, OnPoints );
    for o in orbs do
        St := Stabilizer( GG, o[1], gens, perms0, OnPoints );
        if Size( GG ) <> Size( St ) * Length( o ) then Error( "ladder9: orbit-stabiliser at level 0" ); fi;
        Add( nodes, rec( P := ImmutableMatrix( F3, Concatenation( pts0[ o[1] ], NullMat( m - nN, 2, F3 ) ) ), H := St ) );
    od;
fi;
Say( "#L level 0: ", Length( nodes ), " nodes (", Runtime() - tl0, " ms)" );
# levels 1 .. KT
for j in [ 1 .. KT ] do
    a := D[j]; b := D[j + 1]; F := 2 * ( b - a ); V := AllVecs( F );
    new := [];
    for nd in nodes do
        gH := GensOf( nd.H );
        perms := List( gH, h -> PermOfAffine( AffineOn( nd.P{[ 1 .. b ]}, MatInvP( h ), a, b ), V ) );
        if CHECKHOM and Length( gH ) > 0 and GroupHomomorphismByImages( nd.H, Group( perms ), gH, perms ) = fail then Error( "ladder9: not an action" ); fi;
        orbs := OrbitsDomain( nd.H, [ 1 .. 3^F ], gH, perms, OnPoints );
        for o in orbs do
            St := Stabilizer( nd.H, o[1], gH, perms, OnPoints );
            if Size( nd.H ) <> Size( St ) * Length( o ) then Error( "ladder9: orbit-stabiliser at level ", j ); fi;
            P := MutableCopyMat( nd.P );
            for i in [ 1 .. b - a ] do P[ a + i ] := V[ o[1] ]{[ 2 * i - 1, 2 * i ]}; od;
            Add( new, rec( P := ImmutableMatrix( F3, P ), H := St ) );
        od;
    od;
    nodes := new;
    Say( "#L level ", j, " (rows ", a + 1, "..", b, ", fibre 3^", F, "): ", Length( nodes ), " nodes (", Runtime() - tl0, " ms)" );
od;
# the top level: affine actions on the last FTOP coordinates
a := D[ KT + 1 ];
out := OutputTextFile( NODEFILE, false ); SetPrintFormattingStatus( out, false );
AppendTo( out, "H9 ", PORD, " ", PID, " ", m, " ", nN, " ", FTOP, " ", Number( [ KER3 ], IdFunc ), " ", EXPECT, " ", Length( nodes ), " ", Size( GG ),
          " ", Part3prime( AQ.size / Size( GM ) ), "\n" );   # last field K3P: the 3'-part of |ker(Aut(Q) -> G_M)|
AppendTo( out, "C ", LDigits( Concatenation( List( Cinv, List ) ) ), "\n" );
AppendTo( out, "B ", LDigits( Concatenation( List( B, List ) ) ), "\n" );   # the basis B of M (pc coordinates), for setup9.g
MASS := 0; NTR := []; NCHI := 0;
LAMZ := [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ], [ 1, 2 ] ] * One( F3 );   # the lines of Z (as in filt9.h)
for nd in nodes do
    gH := GensOf( nd.H );
    # chi(h) = det of h on M/U: g' P' = P' X_h for h in Stab(U), and (g'^-1 P')_N X_h = P'_N with P'{piv} = 1
    piv := List( TriangulizedMat( TransposedMat( nd.P{[ 1 .. nN ]} ) ), PositionNonZero ){[ 1, 2 ]};
    if nd.P{piv} <> IdentityMat( 2, F3 ) then Error( "ladder9: pivot rows of the nucleus part" ); fi;
    ChiOf := h -> DeterminantMat( ( MatInvP( h ) * nd.P ){piv} );
    AOf := h -> ( ( MatInvP( h ) * nd.P ){piv} )^-1;   # A_h: g P = P A_h on Stab(U), z -> z A_h
    afs := List( gH, h -> AffineOn( nd.P, MatInvP( h ), a, m ) );
    trs := [];
    if FTOP > 0 and Length( gH ) > 0 then
        # the kernel K of the linear action (h -> L_h^T is a homomorphism for the right action v -> v L_h^T):
        # the stabiliser of the standard basis vectors
        K := nd.H;
        for i in [ 1 .. FTOP ] do
            gK := GensOf( K );
            if Length( gK ) = 0 then break; fi;
            actsK := List( gK, h -> TransposedMat( AffineOn( nd.P, MatInvP( h ), a, m )[1] ) );
            K := Stabilizer( K, ImmutableMatrix( F3, IdentityMat( FTOP, F3 ) )[i], gK, actsK, OnRight );
        od;
        trs := List( GensOf( K ), h -> AffineOn( nd.P, MatInvP( h ), a, m ) );
        if ForAny( trs, af -> af[1] <> IdentityMat( FTOP, F3 ) ) then Error( "ladder9: kernel element with non-trivial linear part" ); fi;
        if ForAny( GensOf( K ), h -> not IsOne( ChiOf( h ) ) ) then Error( "ladder9: translation with chi = -1" ); fi;
        chitr := List( GensOf( K ), ChiOf );
        Atr := List( GensOf( K ), AOf );
        if ForAny( Atr, A -> A <> IdentityMat( 2, F3 ) and A <> -IdentityMat( 2, F3 ) ) then Error( "ladder9: translation with A not +-1" ); fi;
        Add( NTR, RankMat( Concatenation( [ ListWithIdenticalEntries( FTOP, Zero( F3 ) ) ], List( trs, af -> af[2] ) ) ) );
        if CHECKHOM then   # the linear parts: a homomorphism (pc relations / random words)
            for i in [ 1 .. 5 ] do
                w := List( [ 1 .. 4 ], k -> Random( [ 1 .. Length( gH ) ] ) );
                if AffineOn( nd.P, MatInvP( Product( List( w, k -> gH[k] ) ) ), a, m )[1] <> Product( Reversed( List( w, k -> afs[k][1] ) ) ) then Error( "ladder9: linear parts" ); fi;
            od;
        fi;
    fi;
    if FTOP = 0 or Length( gH ) = 0 then afs := []; trs := []; chitr := []; Atr := []; fi;
    chiH := List( gH, ChiOf );
    AH := List( gH, AOf );
    if ForAny( [ 1 .. Length( gH ) ], i -> DeterminantMat( AH[i] ) <> chiH[i] ) then Error( "ladder9: det A <> chi" ); fi;
    if CHECKHOM and Length( gH ) > 0 then   # h -> A_h is a homomorphism (random words)
        for i in [ 1 .. 5 ] do
            w := List( [ 1 .. 4 ], k -> Random( [ 1 .. Length( gH ) ] ) );
            if AOf( Product( List( w, k -> gH[k] ) ) ) <> Product( AH{w} ) then Error( "ladder9: A is not a homomorphism" ); fi;
        od;
    fi;
    # the reflection lines of the image of H on Z
    AHG := Group( Concatenation( [ IdentityMat( 2, F3 ) ], AH ) );
    rH := Sum( [ 1 .. 4 ], i -> 2^( i - 1 ) * Number( [ ForAny( AsList( AHG ), A -> DeterminantMat( A ) = -One( F3 ) and LAMZ[i] * A = -LAMZ[i] ) ], IdFunc ) );
    if CHECKHOM and Length( gH ) > 0 then   # chi is a homomorphism (random words)
        for i in [ 1 .. 5 ] do
            w := List( [ 1 .. 4 ], k -> Random( [ 1 .. Length( gH ) ] ) );
            if ChiOf( Product( List( w, k -> gH[k] ) ) ) <> Product( chiH{w} ) then Error( "ladder9: chi is not a homomorphism" ); fi;
        od;
    fi;
    if not ForAll( chiH, IsOne ) then NCHI := NCHI + 1; fi;
    AppendTo( out, "N ", LDigits( Concatenation( List( nd.P, List ) ) ), " ", Length( trs ) + Length( afs ), " ", Size( nd.H ),
              " x", LDigits( Concatenation( chitr, chiH{[ 1 .. Length( afs ) ]} ) ), "h", Number( [ ForAll( chiH, IsOne ) ], IdFunc ) + 2 * Number( [ not ForAll( chiH, IsOne ) ], IdFunc ),
              " a", LDigits( Concatenation( List( Concatenation( Atr, AH{[ 1 .. Length( afs ) ]} ), A -> Concatenation( List( A, List ) ) ) ) ), "r", rH, "\n" );
    for af in Concatenation( trs, afs ) do
        AppendTo( out, "G ", LDigits( Concatenation( List( af[1], List ) ) ), " ", LDigits( af[2] ), "\n" );
    od;
    MASS := MASS + Size( GG ) / Size( nd.H );
od;
CloseStream( out );
# mass check at level KT: the orbits partition the truncated points
NPTS := NP0 * 3^( 2 * ( a - nN ) );
if MASS <> NPTS then Error( "ladder9: mass check at level KT: ", MASS, " <> ", NPTS ); fi;
Say( "#L top: ", Length( nodes ), " nodes written to ", NODEFILE, ", mass check ok (", NPTS, " truncated points); chi non-trivial on H at ", NCHI,
     " nodes; dim T: ", Collected( NTR ),
     "; |H|: ", Collected( List( nodes, nd -> Size( nd.H ) ) ), " (", Runtime() - tl0, " ms)" );
if not IsBound( NOQUIT2 ) then QuitGap(); fi;
