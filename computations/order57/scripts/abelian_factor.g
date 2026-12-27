#############################################################################
##
##  abelian_factor.g   The twelve groups of order 5^7 left by Stage 2: direct
##                     products S = Z_0 x X with Z_0 <> 1 elementary abelian.
##
##  For these groups the enumeration of the Borel subgroups (the classes of
##  5'-subgroups of Aut(S)/O_5(Aut(S))) takes hours, and for 33964 the
##  processing of the Borel groups needs more than 4.5 GB.  They are decided
##  by Lemma l:centre5 and Proposition p:abfactor of the addendum (Section
##  "Twelve direct products with an abelian factor" of order57.tex): with V = Z(S) and
##  W = Z(S) meet Phi(S) < V, no saturated fusion system F on S has
##  O_5(F) = 1 if every essential subgroup E satisfies
##    (i)  K_E = O^{5'}(Aut_F(E)) centralizes V, or
##    (ii) N_S(E) is tame and some d in N_{Aut_F(E)}(Aut_S(E)) of order prime to
##         5 has [V,d] <= W and C_V(d) <= C_V(K_E).
##  This file checks the facts used in the proof:
##    1. the look-up tables: every t-closure K of GL_6(5) for t of Jordan type
##       (4,1,1) or (3,1,1,1), and every candidate H of GL_5(5) with Sylow
##       subgroup T = 5^2, satisfies (i) or (ii) on V = C(T) with W replaced
##       by [E,T] meet C(T) (which lies in Z(S) meet Phi(S) for a normal
##       abelian candidate E with C_E(T) = Z(S));
##    2. for each of the twelve groups, the kind of every candidate of Stage 1a
##       (FS76_Cheap), as in the proof:
##       (1) Aut_S(E) centralizes Z(E), so K_E centralizes Z(E) >= Z(S);
##       (2) E normal in S, |N_S(E):E| = 5, Z(E) elementary abelian, t a
##           transvection on Z(E), C_{Z(E)}(S) = Z(S), [Z(E),S] <= W;
##       (3) E normal in S, elementary abelian, C_E(S) = Z(S), with the
##           Jordan type of t one of the checked types (|N_S(E):E| = 5), or
##           |N_S(E):E| = 25 (the GL_5(5) table);
##       (4) E elementary abelian, not normal, |N_S(E):E| = 5, t a
##           transvection on E, Z(S) <= C_E(N_S(E)), [E,N_S(E)] <= W, and
##           R = N_S(E) a candidate of kind (1) or of kind (2) with
##           |R:Z(R)| = 25 (in the second case R is not essential if E is).
##    3. the facts behind the tameness of the subgroups N_S(E) for kind (4).
##
##  usage: gap -q -b -o 2g scripts/abelian_factor.g  (about 10 minutes on one core)
##  output: logs/abelian_factor.txt
##
if not IsBound( FS76_ORDER ) then
    Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order57/scripts/stage2.g" ) );
fi;

FS57AF_OUT := Concatenation( FS76_DIR, "/logs/abelian_factor.txt" );
FS57AF_Log := function( arg )
    local out;
    out := OutputTextFile( FS57AF_OUT, true ); SetPrintFormattingStatus( out, false );
    CallFuncList( PrintTo, Concatenation( [ out ], arg ) ); CloseStream( out );
    CallFuncList( Print, arg );
end;
PrintTo( FS57AF_OUT, "" );

FS57AF_F := GF(5);
# the fixed space { v : v g = v for all g in gens } (row vectors)
FS57AF_Fixed := function( gens, n )
    local M;
    if Length( gens ) = 0 then return IdentityMat( n, FS57AF_F ); fi;
    M := List( [ 1 .. n ], i -> Concatenation( List( gens, g -> ( g - IdentityMat( n, FS57AF_F ) )[i] ) ) );
    return NullspaceMat( M );
end;
FS57AF_Span := function( vecs )
    if Length( vecs ) = 0 or ForAll( vecs, IsZero ) then return []; fi;
    return BaseMat( vecs );
end;
FS57AF_In := function( A, B )
    if Length( A ) = 0 then return true; fi;
    if Length( B ) = 0 then return ForAll( A, IsZero ); fi;
    return RankMat( Concatenation( B, A ) ) = RankMat( B );
end;
FS57AF_Meet := function( A, B )
    if Length( A ) = 0 or Length( B ) = 0 then return []; fi;
    return SumIntersectionMat( A, B )[2];
end;
# (i) or (ii) for T (generators Tgens), K (generators Kgens) and the group H
# containing K in which d is sought (d in N_H(T) of order prime to 5)
FS57AF_CheckK := function( Tgens, Kgens, Hgens, n )
    local V, ET, CET, CK, H, NT, x, img, CVd;
    V := FS57AF_Fixed( Tgens, n );
    ET := FS57AF_Span( Concatenation( List( Tgens, t -> List( IdentityMat( n, FS57AF_F ), v -> v * t - v ) ) ) );
    CET := FS57AF_Meet( ET, V );
    CK := FS57AF_Fixed( Kgens, n );
    if FS57AF_In( V, CK ) then return [ "(i)", Length( V ), Length( CK ) ]; fi;
    H := Group( Hgens );
    NT := Normalizer( H, Group( Tgens ) );
    for x in Elements( NT ) do
        if Order( x ) mod 5 = 0 then continue; fi;
        img := List( V, v -> v * x - v );
        if not FS57AF_In( img, CET ) then continue; fi;
        CVd := FS57AF_Meet( FS57AF_Fixed( [ x ], n ), V );
        if FS57AF_In( CVd, CK ) then return [ "(ii)", Length( V ), Length( CK ), Length( CET ), Order( x ) ]; fi;
    od;
    return [ "FAIL", Length( V ), Length( CK ), Length( CET ), Size( NT ) ];
end;

FS57AF_TablesOK := true;
FS57AF_CheckedTypes := [];
Read( Concatenation( FS57_TABLEDIR, "gl6_c5_table.g" ) );
for row in GLTABLE_C5_6 do
    if not row.jordan in [ [ 4, 1, 1 ], [ 3, 1, 1, 1 ] ] then continue; fi;
    t := row.Tmats[1] * One( FS57AF_F );
    FS57AF_Log( "GL_6(5), t of Jordan type ", row.jordan, ": ", Length( row.closures ), " t-closures\n" );
    ok := true;
    for c in row.closures do
        gens := List( c.gens, g -> g * One( FS57AF_F ) );
        r := FS57AF_CheckK( [ t ], gens, gens, 6 );
        FS57AF_Log( "    ", c.desc, " (order ", c.size, ", composition factors ", c.composition, "): ", r, "\n" );
        if r[1] = "FAIL" then ok := false; fi;
    od;
    if ok then Add( FS57AF_CheckedTypes, row.jordan ); else FS57AF_TablesOK := false; fi;
od;
Read( Concatenation( FS57_TABLEDIR, "gl5_5x5_table.g" ) );
for row in GLTABLE_5x5_5 do
    Tg := List( row.Tmats, m -> m * One( FS57AF_F ) );
    res := [];
    for c in row.cands do
        gens := List( c.gens, g -> g * One( FS57AF_F ) );
        K := NormalClosure( Group( gens ), Group( Tg ) );
        Add( res, FS57AF_CheckK( Tg, GeneratorsOfGroup( K ), gens, 5 ) );
    od;
    FS57AF_Log( "GL_5(5), T = 5^2, residuum ", row.residuum, ": ", Length( row.cands ), " candidates H, ", Collected( List( res, r -> r[1] ) ),
                " (dim C(T), dim C(K), dim [E,T] meet C(T)) = ", Set( List( res, r -> r{[2..4]} ) ), "\n" );
    if ForAny( res, r -> r[1] = "FAIL" ) then FS57AF_TablesOK := false; fi;
od;
FS57AF_Log( "tables: all closures and candidates satisfy (i) or (ii): ", FS57AF_TablesOK, "\n\n" );

# the Jordan type of the element g of S acting by conjugation on the elementary abelian group A
FS57AF_Jordan := function( A, g )
    local pcgs, mat, n, m, k, ranks, types, i, r;
    pcgs := Pcgs( A ); n := Length( pcgs );
    mat := List( pcgs, a -> ExponentsOfPcElement( pcgs, a^g ) * One( FS57AF_F ) );
    m := mat - IdentityMat( n, FS57AF_F );
    ranks := [ n ]; k := IdentityMat( n, FS57AF_F );
    for i in [ 1 .. n + 1 ] do k := k * m; Add( ranks, RankMat( k ) ); od;
    types := [];
    for i in [ 1 .. n ] do
        r := ( ranks[i] - ranks[i+1] ) - ( ranks[i+1] - ranks[i+2] );
        Append( types, ListWithIdenticalEntries( r, i ) );
    od;
    return Reversed( types );
end;

FS57AF_Kind := function( S, E, ZS, W )
    local N, t, ZE, kind;
    N := Normalizer( S, E );
    if IsSubset( Centre( N ), Centre( E ) ) then return "1"; fi;
    if Index( N, E ) = 5 then t := First( GeneratorsOfGroup( N ), g -> not g in E ); fi;
    ZE := Centre( E );
    if IsNormal( S, E ) and Index( N, E ) = 5 and IsElementaryAbelian( ZE )
       and FS57AF_Jordan( ZE, t ) = Concatenation( [ 2 ], ListWithIdenticalEntries( RankPGroup( ZE ) - 2, 1 ) )
       and Centralizer( ZE, S ) = ZS and IsSubset( W, CommutatorSubgroup( ZE, S ) ) then
        return "2";
    fi;
    if IsNormal( S, E ) and IsElementaryAbelian( E ) and Centralizer( E, S ) = ZS then
        if Index( N, E ) = 5 and FS57AF_Jordan( E, t ) in FS57AF_CheckedTypes then return "3"; fi;
        if Index( N, E ) = 25 and RankPGroup( E ) = 5 then return "3"; fi;
    fi;
    if not IsNormal( S, E ) and IsElementaryAbelian( E ) and Index( N, E ) = 5 and FS57AF_Jordan( E, t ) = Concatenation( [ 2 ], ListWithIdenticalEntries( RankPGroup( E ) - 2, 1 ) )
       and IsSubset( Centralizer( E, N ), ZS ) and IsSubset( W, CommutatorSubgroup( E, N ) ) then
        return "4";
    fi;
    return "?";
end;

FS57AF_IDS := [ 33964, 33970, 33971, 34047, 34049, 34057, 34263, 34265, 34266, 34268, 34270, 34271 ];
FS57AF_AllOK := FS57AF_TablesOK;
for id in FS57AF_IDS do
    S := SmallGroup( 5^7, id );
    ZS := Centre( S ); W := Intersection( ZS, FrattiniSubgroup( S ) );
    cheap := FS76_Cheap( S );
    cands := List( cheap.cands, c -> c.E );
    fac := List( DirectFactorsOfGroup( S ), Size );
    FS57AF_Log( "SmallGroup(5^7,", id, "): direct factors of orders ", fac, "; Z(S) elementary abelian of order ", Size( ZS ), ": ", IsElementaryAbelian( ZS ),
                "; |W| = |Z(S) meet Phi(S)| = ", Size( W ), "; ", Length( cands ), " S-classes of candidates\n" );
    if not IsElementaryAbelian( ZS ) or W = ZS then FS57AF_AllOK := false; fi;
    kinds := List( cands, Q -> FS57AF_Kind( S, Q, ZS, W ) );
    for i in [ 1 .. Length( cands ) ] do
        Ecand := cands[i]; N := Normalizer( S, Ecand );
        line := Concatenation( "    candidate ", String( i ), ": order ", String( Size( Ecand ) ), ", abelian ", String( IsAbelian( Ecand ) ),
                               ", normal ", String( IsNormal( S, Ecand ) ), ", |N_S(E):E| = ", String( Index( N, Ecand ) ), ", kind (", kinds[i], ")" );
        if kinds[i] = "3" and Index( N, Ecand ) = 5 then
            Append( line, Concatenation( ", Jordan type ", String( FS57AF_Jordan( Ecand, First( GeneratorsOfGroup( N ), g -> not g in Ecand ) ) ) ) );
        fi;
        if kinds[i] = "4" then
            j := PositionProperty( cands, Q -> IsConjugate( S, Q, N ) );
            if j = fail then
                ok := false; Append( line, ": N_S(E) is not a candidate" );
            elif kinds[j] = "1" then
                # tameness of R = N_S(E): every candidate Q with |Q| >= |R| is abelian (R is not) or of kind (1)
                # with N_S(Q) normal in S and no non-abelian candidate of order >= |N_S(Q)|
                ok := not IsAbelian( N ) and ForAll( [ 1 .. Length( cands ) ], k -> Size( cands[k] ) < Size( N ) or IsAbelian( cands[k] ) or
                    ( kinds[k] = "1" and not IsAbelian( Normalizer( S, cands[k] ) ) and
                      ForAll( cands, Q2 -> Size( Q2 ) < Size( Normalizer( S, cands[k] ) ) or IsAbelian( Q2 ) ) ) );
                Append( line, Concatenation( ": N_S(E) = candidate ", String( j ), " of kind (1); tameness facts: ", String( ok ) ) );
            elif kinds[j] = "2" then
                ok := Index( N, Centre( N ) ) = 25 and IsNormal( S, N ) and Index( S, N ) = 5 and IsSubset( Ecand, Centre( N ) );
                Append( line, Concatenation( ": N_S(E) = candidate ", String( j ), " of kind (2), |R:Z(R)| = ", String( Index( N, Centre( N ) ) ),
                                             ", R maximal and normal in S: ", String( ok ) ) );
            else
                ok := false;
            fi;
            if not ok then FS57AF_AllOK := false; fi;
        fi;
        if kinds[i] = "?" then FS57AF_AllOK := false; fi;
        FS57AF_Log( line, "\n" );
    od;
od;
FS57AF_Log( "\nall facts verified: ", FS57AF_AllOK, "\n" );
QUIT;
