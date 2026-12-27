# (ladder3h.g, 14 December 2026: ladder3.g acting with AUTP = Aut(Q) (a permutation group, or pc if soluble) through
# phiA: AUTP -> G_M of cand3h.g instead of G_M; |H| >= 10^19 is written as its 3'-part (all enum3.c uses).  Otherwise
# identical to ladder3.g; read after cand3h.g.)
# Orbit ladder for the descendants S = Qs/U of order 3^9 with |P_2(S)| = 3 of a parent Q of order 3^8 and p-class 2
# (codimension 1), the port of ../c3gen/ladder9.g, 8 December 2026.  Read after cand3.g in the same session
# (NOQUIT := true; NSAMPLE := 0), which defines Qs, the basis B of M (nucleus N first, nN = dim N), the generators GMB
# of G_M (in the basis B, on row vectors), KER3 and the data file of the tier-1 filter.
# Points: p' (m x 1 over GF(3); row i = the image in Z = M/U = GF(3) of the i-th vector of the adapted basis B' = C B),
# U = left kernel of p = C^-1 p', p'_N <> 0 (U + N = M); normal form: the first non-zero entry of p'_N is 1.  G_M acts
# by p' -> Norm(g'^-1 p') (g' = C g C^-1).  B' runs through a G_M-composition series of M/N (dimensions D[1] = nN <
# D[2] < ... of the terms M_j), so the truncation of p' to the rows 1 .. D[j+1] is equivariant.  Level 0 (the rows of
# N): the (3^nN - 1)/2 normalised vectors.  Levels 1 to KT: orbits and stabilisers of the truncated points, by the
# permutation action of the stabiliser of a point of level j-1 on its fibre (3^f completions).  For each orbit at
# level KT (a node) the affine action c -> L c + t of its stabiliser H on the remaining F = m - D[KT+1] coordinates
# is written to NODEFILE, generators of the translation subgroup of H first.  KT is the first level with F <= FMAX.
# Format (enum3.c):
#   "L3 <PORD> <PID> <m> <nN> <F> <KER3> <expected number of orbits> <number of nodes> <|G_M|> <K3P>"
#   "C <m^2 digits of C^-1, row-major>"   "B <m^2 digits of B (rows in the pc coordinates of M)>"
#   per node "N <m digits of p', the last F zero> <ngen> <|H|> x<chi_1 .. chi_ngen>h<chi_H>", then per generator
#   "G <F^2 digits of L, row-major> <F digits of t>".  chi(h) = the scalar (1 or 2 = -1) by which h acts on
#   N/(N cap U) = M/U, the same for all U of the node and a homomorphism on H (Lemma X2d; X2e is the same for dim Z = 1);
#   chi_H = 1 iff chi is trivial on H.
#   run: gap scripts/unit1a.g -c 'PORD := 6561; PID := 1105201; NSAMPLE := 0; NOQUIT := true; TAG := "x";' \
#            validation/c3p3/cand3.g validation/c3p3/ladder3.g
if not IsBound( FMAX ) then FMAX := 16; fi;
if not IsBound( CHECKHOM ) then CHECKHOM := true; fi;
if not IsBound( NODEFILE ) then NODEFILE := Concatenation( OUTDIR, "/nodes3", TAG, "_", String( PORD ), "_", String( PID ), ".txt" ); fi;
tl0 := Runtime();
EXPECT := 0;
for lr in GRPS39_CLASS_MATRIX do for lc in lr do for x in lc do
    if x[1] = PORD and x[2] = PID then EXPECT := EXPECT + x[3]; fi;
od; od; od;
# the composition series of M/N and the adapted basis B' = C B
for A in GMB do if not IsZero( A{[ 1 .. nN ]}{[ nN + 1 .. m ]} ) then Error( "ladder3: N is not invariant" ); fi; od;
cs := MTX.BasesCompositionSeries( GModuleByMats( List( GMB, A -> A{[ nN + 1 .. m ]}{[ nN + 1 .. m ]} ), F3 ) );
Wb := [];
for i in [ 2 .. Length( cs ) ] do
    if Length( cs[i-1] ) = 0 then new := List( cs[i] ); else new := BaseSteinitzVectors( List( cs[i] ), List( cs[i-1] ) ).factorspace; fi;
    if Length( new ) <> Length( cs[i] ) - Length( cs[i-1] ) or RankMat( Concatenation( List( cs[i-1] ), new ) ) <> Length( cs[i] )
       or RankMat( Concatenation( List( cs[i] ), new ) ) <> Length( cs[i] ) then Error( "ladder3: adapted basis" ); fi;
    Append( Wb, new );
od;
D := Concatenation( [ nN ], List( cs{[ 2 .. Length( cs ) ]}, b -> nN + Length( b ) ) );
if D[ Length( D ) ] <> m then Error( "ladder3: composition series" ); fi;
C := ImmutableMatrix( F3, Concatenation( IdentityMat( m, F3 ){[ 1 .. nN ]},
                                          List( Wb, w -> Concatenation( ListWithIdenticalEntries( nN, Zero( F3 ) ), w ) ) ) );
Cinv := C^-1;
for A in GMB do
    Ap := C * A * Cinv;
    for k in D do if not IsZero( Ap{[ 1 .. k ]}{[ k + 1 .. m ]} ) then Error( "ladder3: the flag is not invariant" ); fi; od;
od;
KT := First( [ 1 .. Length( D ) ], j -> m - D[j] <= FMAX ) - 1;   # level KT: rows 1 .. D[KT+1]
FTOP := m - D[ KT + 1 ];
Say( "#L composition series of M/N: dims ", D - nN, "; top level ", KT, " (rows 1..", D[ KT + 1 ], "), top fibre 3^", FTOP,
     ", expected ", EXPECT, " orbits (", Runtime() - tl0, " ms)" );
# the group: pc if soluble, else permutations
# (ladder3h.g) the group acting: AUTP = Aut(Q) of cand3h.g through phiA
if IsSolvableGroup( AUTP ) then iso := IsomorphismPcGroup( AUTP ); else iso := IdentityMapping( AUTP ); fi;
GG := Image( iso );
OrdOut := function( x ) if x < 10^19 then return x; fi; return Part3prime( x ); end;   # enum3.c: at most 19 digits, only the 3'-part is used
IsPcG := IsPcGroup( GG );
GensOf := function( H ) if IsPcG then return Pcgs( H ); else return GeneratorsOfGroup( H ); fi; end;
MatInvP := h -> ImmutableMatrix( F3, C * ImagesRepresentative( phiA, PreImagesRepresentative( iso, h^-1 ) ) * Cinv );   # g'^-1 in the basis B'
NormP := function( P )
    local piv;
    piv := PositionNonZero( List( P{[ 1 .. nN ]}, r -> r[1] ) );
    if piv > nN then Error( "ladder3: the nucleus part is zero" ); fi;
    return ImmutableMatrix( F3, P * P[piv][1]^-1 );
end;
LDigits := l -> Concatenation( "", Concatenation( List( l, x -> String( IntFFE( x ) ) ) ) );   # "" (not "[  ]") for an empty list
# all vectors of GF(3)^F in the order of NumberFFVector
AllVecs := function( F )
    local V;
    if F = 0 then return [ [] ]; fi;
    V := List( [ 0 .. 3^F - 1 ], function( n ) local v, i; v := []; for i in [ 1 .. F ] do v[F + 1 - i] := n mod 3; n := QuoInt( n, 3 ); od; return v * One( F3 ); end );
    return ImmutableMatrix( F3, V );
end;
# the affine map X -> L X + t (X = the rows a+1 .. b of p', a vector of length b-a) induced by G
# (= g'^-1 for an element fixing the truncation of Pk to the rows 1 .. a; Pk has b rows, the last b - a zero)
AffineOn := function( Pk, G, a, b )
    local Gb, img, t, L, j, E;
    Gb := G{[ 1 .. b ]}{[ 1 .. b ]};
    img := function( E ) local Q; Q := NormP( Gb * E ); if Q{[ 1 .. a ]} <> Pk{[ 1 .. a ]} then Error( "ladder3: not in the stabiliser" ); fi;
                         return List( Q{[ a + 1 .. b ]}, r -> r[1] ); end;
    t := img( Pk );
    L := [];
    for j in [ 1 .. b - a ] do
        E := MutableCopyMat( Pk ); E[ a + j ][ 1 ] := One( F3 );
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
# level 0: the normalised p'_N (the (3^nN - 1)/2 points of the projective space of N^*)
gens := GensOf( GG );
Ginv := List( gens, MatInvP );
nodes := [];
pts0 := List( Filtered( AllVecs( nN ), v -> not IsZero( v ) ), v -> NormP( TransposedMat( [ v ] ) ) );
pts0 := Set( List( pts0, p -> ImmutableMatrix( F3, p ) ) );
NP0 := Length( pts0 );
if NP0 <> ( 3^nN - 1 ) / 2 then Error( "ladder3: level 0 points" ); fi;
PosIn0 := function( x ) local i; i := PositionSorted( pts0, x ); if i > NP0 or pts0[i] <> x then Error( "ladder3: level 0 action" ); fi; return i; end;
perms0 := List( Ginv, G -> PermList( List( pts0, p -> PosIn0( NormP( G{[ 1 .. nN ]}{[ 1 .. nN ]} * p ) ) ) ) );
if fail in perms0 then Error( "ladder3: level 0 action" ); fi;
orbs := OrbitsDomain( GG, [ 1 .. Length( pts0 ) ], gens, perms0, OnPoints );
for o in orbs do
    St := Stabilizer( GG, o[1], gens, perms0, OnPoints );
    if Size( GG ) <> Size( St ) * Length( o ) then Error( "ladder3: orbit-stabiliser at level 0" ); fi;
    Add( nodes, rec( P := ImmutableMatrix( F3, Concatenation( pts0[ o[1] ], NullMat( m - nN, 1, F3 ) ) ), H := St ) );
od;
Say( "#L level 0: ", Length( nodes ), " nodes (", Runtime() - tl0, " ms)" );
# levels 1 .. KT
for j in [ 1 .. KT ] do
    a := D[j]; b := D[j + 1]; F := b - a; V := AllVecs( F );
    new := [];
    for nd in nodes do
        gH := GensOf( nd.H );
        perms := List( gH, h -> PermOfAffine( AffineOn( nd.P{[ 1 .. b ]}, MatInvP( h ), a, b ), V ) );
        if CHECKHOM and Length( gH ) > 0 and GroupHomomorphismByImages( nd.H, Group( perms ), gH, perms ) = fail then Error( "ladder3: not an action" ); fi;
        orbs := OrbitsDomain( nd.H, [ 1 .. 3^F ], gH, perms, OnPoints );
        for o in orbs do
            St := Stabilizer( nd.H, o[1], gH, perms, OnPoints );
            if Size( nd.H ) <> Size( St ) * Length( o ) then Error( "ladder3: orbit-stabiliser at level ", j ); fi;
            P := MutableCopyMat( nd.P );
            for i in [ 1 .. b - a ] do P[ a + i ] := [ V[ o[1] ][i] ]; od;
            Add( new, rec( P := ImmutableMatrix( F3, P ), H := St ) );
        od;
    od;
    nodes := new;
    Say( "#L level ", j, " (rows ", a + 1, "..", b, ", fibre 3^", F, "): ", Length( nodes ), " nodes (", Runtime() - tl0, " ms)" );
od;
# the top level: affine actions on the last FTOP coordinates
a := D[ KT + 1 ];
out := OutputTextFile( NODEFILE, false ); SetPrintFormattingStatus( out, false );
AppendTo( out, "L3 ", PORD, " ", PID, " ", m, " ", nN, " ", FTOP, " ", Number( [ KER3 ], IdFunc ), " ", EXPECT, " ", Length( nodes ), " ", OrdOut( Size( GG ) ),
          " 1\n" );   # (ladder3h.g) K3P = 1: the group acting is Aut(Q)
AppendTo( out, "C ", LDigits( Concatenation( List( Cinv, List ) ) ), "\n" );
AppendTo( out, "B ", LDigits( Concatenation( List( B, List ) ) ), "\n" );   # the basis B of M (pc coordinates), for setup9.g
MASS := 0; NTR := []; NCHI := 0;
for nd in nodes do
    gH := GensOf( nd.H );
    # chi(h) = the scalar of h on M/U: g'^-1 p' = p' x_h on the nucleus part (x_h = +-1), and g p = p x_h for h in Stab(U)
    piv := PositionNonZero( List( nd.P{[ 1 .. nN ]}, r -> r[1] ) );
    if not IsOne( nd.P[piv][1] ) then Error( "ladder3: pivot of the nucleus part" ); fi;
    ChiOf := h -> ( MatInvP( h ) * nd.P )[piv][1];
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
        if ForAny( trs, af -> af[1] <> IdentityMat( FTOP, F3 ) ) then Error( "ladder3: kernel element with non-trivial linear part" ); fi;
        if ForAny( GensOf( K ), h -> not IsOne( ChiOf( h ) ) ) then Error( "ladder3: translation with chi = -1" ); fi;
        chitr := List( GensOf( K ), ChiOf );
        Add( NTR, RankMat( Concatenation( [ ListWithIdenticalEntries( FTOP, Zero( F3 ) ) ], List( trs, af -> af[2] ) ) ) );
        if CHECKHOM then   # the linear parts: a homomorphism (pc relations / random words)
            for i in [ 1 .. 5 ] do
                w := List( [ 1 .. 4 ], k -> Random( [ 1 .. Length( gH ) ] ) );
                if AffineOn( nd.P, MatInvP( Product( List( w, k -> gH[k] ) ) ), a, m )[1] <> Product( Reversed( List( w, k -> afs[k][1] ) ) ) then Error( "ladder3: linear parts" ); fi;
            od;
        fi;
    fi;
    if FTOP = 0 or Length( gH ) = 0 then afs := []; trs := []; chitr := []; fi;
    chiH := List( gH, ChiOf );
    if CHECKHOM and Length( gH ) > 0 then   # chi is a homomorphism (random words)
        for i in [ 1 .. 5 ] do
            w := List( [ 1 .. 4 ], k -> Random( [ 1 .. Length( gH ) ] ) );
            if ChiOf( Product( List( w, k -> gH[k] ) ) ) <> Product( chiH{w} ) then Error( "ladder3: chi is not a homomorphism" ); fi;
        od;
    fi;
    if not ForAll( chiH, IsOne ) then NCHI := NCHI + 1; fi;
    AppendTo( out, "N ", LDigits( Concatenation( List( nd.P, List ) ) ), " ", Length( trs ) + Length( afs ), " ", OrdOut( Size( nd.H ) ),
              " x", LDigits( Concatenation( chitr, chiH{[ 1 .. Length( afs ) ]} ) ), "h", Number( [ ForAll( chiH, IsOne ) ], IdFunc ) + 2 * Number( [ not ForAll( chiH, IsOne ) ], IdFunc ), "\n" );
    for af in Concatenation( trs, afs ) do
        AppendTo( out, "G ", LDigits( Concatenation( List( af[1], List ) ) ), " ", LDigits( af[2] ), "\n" );
    od;
    MASS := MASS + Size( GG ) / Size( nd.H );
od;
CloseStream( out );
# mass check at level KT: the orbits partition the truncated points
NPTS := NP0 * 3^( a - nN );
if MASS <> NPTS then Error( "ladder3: mass check at level KT: ", MASS, " <> ", NPTS ); fi;
Say( "#L top: ", Length( nodes ), " nodes written to ", NODEFILE, ", mass check ok (", NPTS, " truncated points); chi non-trivial on H at ", NCHI,
     " nodes; dim T: ", Collected( NTR ),
     "; |H|: ", Collected( List( nodes, nd -> Size( nd.H ) ) ), " (", Runtime() - tl0, " ms)" );
if not IsBound( NOQUIT2 ) then QuitGap(); fi;
