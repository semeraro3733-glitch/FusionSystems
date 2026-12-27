#############################################################################
##
##  noncyclic_tables.g   The look-up tables for GL_4(5) and GL_5(5) and
##                       T = 5^2 by direct construction (as
##                       ../order76/scripts/noncyclic_tables.g for GL_4(7)).
##
##  Proposition.  Let n be 4 or 5 and let H <= GL_n(5) = GL(V) have a Sylow
##  5-subgroup T of order 25 and a strongly 5-embedded subgroup.  Then the
##  perfect residuum Y of H is isomorphic to SL_2(25) or L_2(25),
##  V = [V,Y] + C_V(Y) with [V,Y] of dimension 4, the natural module
##  GF(25)^2 of SL_2(25) or the orthogonal module of L_2(25) = Omega_4^-(5),
##  and Y <= H <= N_{GL(V)}(Y) = N_{GL([V,Y])}(Y) x GL(C_V(Y)).
##
##  Proof.  T is not cyclic (an element of order 25 of GL_n(5) needs n >= 6),
##  so T = 5^2 and O_5(H) = 1.  Let Q = O_{5'}(H).  By the classification of
##  the groups with a strongly p-embedded subgroup [AKO, Proposition A.7]
##  L = O^{5'}(H/Q) is simple, one of L_2(25), Alt(10), 2F4(2)', Fi22 (the
##  groups of the list with Sylow 5-subgroups of order 25); the order of
##  GL_5(5) is 2^13 3^2 5^10 11 13 31 71, which leaves L = L_2(25), and
##  H/Q <= Aut(L), so (H/Q)/L is soluble.  Hence Y Q/Q = L, Y/R = L_2(25) for
##  R = Y meet Q = O_{5'}(Y), and T <= Y (Y is normal of index prime to 5 in
##  Y Q, which contains T).
##  (1) An element g of order 13 of Y has [V,g] of dimension 4 (the order of
##  5 modulo 13 is 4).  So Y has a composition factor W on V of dimension
##  4 or 5 on which g is not trivial, and the other factor (if any) has
##  dimension 1 and is trivial for the perfect group Y; the kernel of Y on
##  W is a normal 5-subgroup of Y, hence trivial.  So Y is faithful and
##  irreducible on W.
##  (2) R is central in Y.  By Clifford W restricted to R is a sum of e
##  homogeneous components permuted transitively by Y/R = L_2(25); e <= 5
##  and L_2(25) has no proper subgroup of index at most 5, so e = 1:
##  W restricted to R is the sum of m copies of an irreducible module U,
##  with K = End_R(U) = GF(5^a) and dim_K U = b, a b m = dim W.  If b = 1
##  then R is cyclic, Y/C_Y(R) is abelian and R is central.  Let b > 1.
##  As b divides |R|, b <> 5, so (a,b,m) is (1,2,2), (2,2,1) or (1,4,1),
##  dim W = 4, and the centralizer of R in GL(W) is GL_2(5), GF(25)^* or
##  GF(5)^*, of order not divisible by 25.  So T does not centralize R,
##  C_Y(R) R is a proper normal subgroup of Y, and as Y/R is simple,
##  C_Y(R) <= R and T acts faithfully on R.  For t in T of order 5 the
##  group R<t> is 5-soluble with O_5(R<t>) = 1, so by Theorem B of Hall and
##  Higman the minimal polynomial of t on W is (X-1)^r with r >= 5 - 1 = 4:
##  every non-trivial element of T has a single Jordan block of size 4 on W.
##  But the centralizer of such an element t in GL(W) is GF(5)[t]^*, whose
##  Sylow 5-subgroup { 1 + a u + b u^2 + c u^3 }, u = t - 1, is elementary
##  abelian of order 125 and contains only 100 elements with a single
##  Jordan block (a <> 0); a subgroup of order 25 meets the subgroup a = 0
##  non-trivially.  This contradiction shows b = 1.
##  (3) So Y is a perfect central extension of L_2(25) with a centre of order
##  prime to 5: Y = L_2(25) or SL_2(25) (the Schur multiplier of L_2(25) has
##  order 2).  The irreducible GF(5)Y-modules of dimension at most 5 are the
##  trivial module, the natural module of SL_2(25) (dimension 4 over GF(5))
##  and the module L(1) (x) L(1)^(5) of L_2(25) = Omega_4^-(5) (Steinberg's
##  tensor product theorem: the modules L(a) (x) L(b)^(5), 0 <= a, b <= 4, of
##  dimension (a+1)(b+1), are realized over GF(5) iff a = b, and otherwise
##  give an irreducible GF(5)Y-module of dimension 2(a+1)(b+1)).  So dim W = 4, and for n = 5 the
##  module V is an extension of W and the trivial module in one of the two
##  orders, which splits because H^1(Y,W) = 0 = H^1(Y,W^*) (for SL_2(25)
##  the central involution acts as -1 on W; for L_2(25) this is checked
##  below: the affine group W : Y has one class of complements, and W is
##  self-dual).  Y is characteristic in H.                                 []
##
##  The table lists, for each of the two classes of Y, the groups H between
##  Y and N(Y) with a strongly 5-embedded subgroup (all of them have one),
##  one for each class under N_{GL(V)}(T), T the Sylow 5-subgroup of Y.
##
##  Output: data/gl<n>_5x5_table.g with
##   GLTABLE_5x5_<n> := [ rec( Ttype := "5^2", residuum, Tmats, pairs, jordan, NT,
##                             cands := [ rec( size, index, NHT, irreducible, absirreducible, gens ) ] ) ]
##  (pairs: representatives of the orbits of N(T) on the generating pairs of T)
##
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order57/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order38/scripts/cyclic_closures.g" ) );
CC.p := FS76_P;

# the checks of step (3) of the proof
FS57_CheckNoncyclicProof := function()
    local p, F, a, Om, V, gens, G, N, cc, res;
    p := 5; F := GF( 5 ); res := true;
    # the complements of W in W : Omega_4^-(5)
    a := CC_Ambient( 4, p );
    Om := Omega( -1, 4, p );
    # the affine group on the 625 vectors
    V := Elements( F^4 );
    gens := List( GeneratorsOfGroup( Om ), m -> PermList( List( V, v -> Position( V, v * m ) ) ) );
    Append( gens, List( IdentityMat( 4, F ), b -> PermList( List( V, v -> Position( V, v + b ) ) ) ) );
    G := Group( gens );
    N := Subgroup( G, gens{[ Length( gens ) - 3 .. Length( gens ) ]} );
    if Size( G ) <> 625 * Size( Om ) or not IsNormal( G, N ) then Error( "affine group" ); fi;
    cc := ComplementClassesRepresentatives( G, N );
    Print( "classes of complements of W in W : Omega-(4,5): ", Length( cc ), "\n" );
    if Length( cc ) <> 1 then res := false; fi;
    return res;
end;

FS57_MakeNoncyclicTable := function( n )
    local p, F, a4, a, d, Ys, Y, N4, N, T, ints, H, tab, r, out, file, mats, M, t0, els, prs, emb, z, gensN, Yn, nat, Q, cl, U;
    p := FS76_P; F := FS76_F;
    if p <> 5 or not n in [ 4, 5 ] then Error( "the table is justified for p = 5 and n = 4, 5" ); fi;
    a4 := CC_Ambient( 4, p );
    a := CC_Ambient( n, p );
    d := CC_FieldData( p, 2 );
    # a 4x4 matrix as an nxn matrix (identity on the last coordinate)
    emb := function( m )
        local x;
        if n = 4 then return ImmutableMatrix( F, m ); fi;
        x := IdentityMat( n, F ); x{[ 1 .. 4 ]}{[ 1 .. 4 ]} := m;
        return ImmutableMatrix( F, x );
    end;
    Ys := [];
    Y := CC_PermGroup( a4, List( GeneratorsOfGroup( SL( 2, p^2 ) ), m -> CC_BlowUp( d, m ) ) );
    if Size( Y ) <> Size( SL( 2, p^2 ) ) then Error( "SL(2,p^2): wrong order" ); fi;
    Add( Ys, rec( name := Concatenation( "SL(2,", String( p^2 ), ")" ), grp := Y ) );
    Y := CC_PermGroup( a4, GeneratorsOfGroup( Omega( -1, 4, p ) ) );
    if Size( Y ) <> Size( SL( 2, p^2 ) ) / 2 then Error( "Omega-(4,p): wrong order" ); fi;
    Add( Ys, rec( name := Concatenation( "Omega-(4,", String( p ), ") = L2(", String( p^2 ), ")" ), grp := Y ) );
    tab := [];
    for Y in Ys do
        t0 := Runtime();
        # N(Y) in GL_4(5), and in GL_5(5) its product with GL(C_V(Y))
        N4 := Normalizer( a4.Gp, Y.grp );
        gensN := List( GeneratorsOfGroup( N4 ), x -> emb( CC_Mat( a4, x ) ) );
        if n = 5 then
            z := IdentityMat( n, F ); z[n][n] := Z( p );
            Add( gensN, ImmutableMatrix( F, z ) );
        fi;
        N := CC_PermGroup( a, gensN );
        Yn := CC_PermGroup( a, List( GeneratorsOfGroup( Y.grp ), x -> emb( CC_Mat( a4, x ) ) ) );
        SetSize( Yn, Size( Y.grp ) );
        if n = 5 then SetSize( N, 4 * Size( N4 ) ); fi;
        T := SylowSubgroup( Yn, p );
        if FS_PPart( Size( N ), p ) <> p^2 then Error( "|N(Y)|_p > p^2" ); fi;
        # the groups H between Y and N(Y) are the preimages of the subgroups
        # of Q = N(Y)/Y.  Two of them are conjugate under N(T) iff they are
        # conjugate under N(Y) (an element of N(T) conjugating H to H'
        # normalizes Y, the perfect residuum of both), i.e. iff the subgroups
        # of Q are conjugate in Q: one H for each class of subgroups of Q
        nat := NaturalHomomorphismByNormalSubgroup( N, Yn );
        Q := Image( nat );
        ints := List( ConjugacyClassesSubgroups( Q ), cl -> PreImage( nat, Representative( cl ) ) );
        Print( Y.name, ": |N(Y)| = ", Size( N ), ", |N(Y):Y| = ", Size( N ) / Size( Yn ), ", ", Length( ints ), " classes of groups between Y and N(Y)\n" );
        r := rec( T := T, NT := Normalizer( a.Gp, T ), cands := [], name := Y.name, Ksize := Size( Yn ) );
        Print( "   |N(T)| = ", Size( r.NT ), " (", Runtime() - t0, " ms)\n" );
        for H in ints do
            if FS_PPart( Size( H ), p ) <> p^2 then Error( "|H|_p <> p^2" ); fi;
            if not HasStronglyPEmbeddedSubgroup( H, p ) then Error( "a group between Y and N(Y) without a strongly p-embedded subgroup" ); fi;
            Add( r.cands, H );
        od;
        Print( "   ", Length( r.cands ), " candidates up to N(T) (", Runtime() - t0, " ms)\n" );
        Add( tab, r );
    od;
    # the two classes of T are not conjugate (different Jordan types)
    if RepresentativeAction( a.Gp, tab[1].T, tab[2].T ) <> fail then Error( "the two classes of T are conjugate" ); fi;
    ints := m -> List( m, row -> List( row, IntFFE ) );
    file := FS76_TablePath( Concatenation( "gl", String( n ), "_", FS76_PName, "x", FS76_PName, "_table.g" ) );
    out := OutputTextFile( file, false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, "# GL(", n, ",", p, ") look-up table for T = ", p, "^2: the subgroups H with Sylow ", p, "-subgroup T and a strongly ", p, "-embedded subgroup, one per N_{GL}(T)-class\n" );
    AppendTo( out, "GLTABLE_", FS76_PName, "x", FS76_PName, "_", n, " := [\n" );
    for r in tab do
        els := Filtered( Elements( r.T ), x -> not IsOne( x ) );
        prs := Filtered( Cartesian( els, els ), pr -> Size( Group( pr ) ) = p^2 );
        prs := List( Orbits( r.NT, prs, OnPairs ), o -> o[1] );
        Print( r.name, ": ", Length( prs ), " orbits of N(T) on the generating pairs of T\n" );
        AppendTo( out, "rec( Ttype := \"", p, "^2\", residuum := \"", r.name, "\", Tmats := ", List( GeneratorsOfGroup( r.T ), x -> ints( CC_Mat( a, x ) ) ),
                  ", pairs := ", List( prs, pr -> List( pr, x -> ints( CC_Mat( a, x ) ) ) ),
                  ", jordan := ", Collected( List( Filtered( Elements( r.T ), x -> not IsOne( x ) ), x -> CC_JordanType( CC_Mat( a, x ) ) ) ),
                  ", NT := ", Size( r.NT ), ",\n   cands := [\n" );
        SortBy( r.cands, Size );
        for H in r.cands do
            mats := CC_MatGens( a, H );
            M := GModuleByMats( mats, F );
            AppendTo( out, "     rec( size := ", Size( H ), ", index := ", Size( H ) / r.Ksize,
                      ", NHT := ", Size( Normalizer( H, r.T ) ), ", irreducible := ", MTX.IsIrreducible( M ),
                      ", absirreducible := ", MTX.IsAbsolutelyIrreducible( M ), ", gens := ", List( mats, ints ), " ),\n" );
        od;
        AppendTo( out, "   ] ),\n" );
    od;
    AppendTo( out, "];\n" );
    CloseStream( out );
    return tab;
end;
