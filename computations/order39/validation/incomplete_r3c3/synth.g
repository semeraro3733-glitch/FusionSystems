# Synthetic tests of FS39_QuadraticC9Excluded at r = 4, where the old enumeration of
# automizer candidates (in GL_1(3) x GL_4(3)) is feasible.
# P = C9 x 3^4 = <a> x <b1,b2,b3,b4>; T = <t1, t2> = 3^2 acts on U = <b1..b4> as the
# Sylow 3-subgroup of SL_2(9) on GF(9)^2 (b3 = i b1, b4 = i b2, i^2 = -1):
#   t1: b1 -> b1 b2, b3 -> b3 b4;  t2: b1 -> b1 b4, b3 -> b3 b2^-1  (b2, b4 fixed).
# negative test: t1: a -> a b1, t2: a -> a b3 (then (t1 - 1)^2 a = b2 on P/Phi(P));
# positive control: t1, t2 fix a (T quadratic on P/Phi(P); SL_2(9) on U is an automizer), once as Stage 2 runs it
# (p-class 2 route) and once through the general route.
SetInfoLevel( InfoFusionSystems, 1 );
P0 := AbelianGroup( IsPcGroup, [ 9, 3, 3, 3, 3 ] );
gens := IndependentGeneratorsOfAbelianGroup( P0 );
a := First( gens, x -> Order( x ) = 9 );
bs := Filtered( gens, x -> Order( x ) = 3 );
Print( "orders: ", List( gens, Order ), "\n" );
b1 := bs[1]; b2 := bs[2]; b3 := bs[3]; b4 := bs[4];
RunSynth := function( name, ima1, ima2 )
    local t1, t2, T, S, emb, P, N, t, r, n, res;
    t1 := GroupHomomorphismByImages( P0, P0, [ a, b1, b2, b3, b4 ], [ ima1, b1 * b2, b2, b3 * b4, b4 ] );
    t2 := GroupHomomorphismByImages( P0, P0, [ a, b1, b2, b3, b4 ], [ ima2, b1 * b4, b2, b3 * b2^-1, b4 ] );
    if t1 = fail or t2 = fail or not IsBijective( t1 ) or not IsBijective( t2 ) then Error( "not automorphisms" ); fi;
    T := Group( t1, t2 );
    Print( "# ", name, ": |T| = ", Size( T ), ", abelian ", IsAbelian( T ), ", exponent ", Exponent( T ), "\n" );
    S := SemidirectProduct( T, P0 );
    emb := Embedding( S, 2 );
    iso := IsomorphismPcGroup( S );
    S := Image( iso );
    P := Image( iso, Image( emb ) );
    Print( "  |S| = 3^", LogInt( Size( S ), 3 ), ", p-class ", PClassPGroup( S ), ", P normal ", IsNormal( S, P ), ", C_S(P) = P ", Centralizer( S, P ) = P, "\n" );
    Print( "  new rule (FS39_QuadraticC9Excluded): ", FS39_QuadraticC9Excluded( S, P ), "\n" );
    Print( "  transvection rule (section): ", FS39_Transvection32SectionExcluded( S, P ), "\n" );
    Print( "  e34 EabTest: ", FS39_EabTest( S, P ), "\n" );
    FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
    t := Runtime();
    r := ProtoEssentialAutomizerCandidates( S, P, rec( candidates := FS39_Stage2Candidates ) );
    if IsRecord( r ) then n := Concatenation( "closures ", String( Length( r.closures ) ), " extra ", String( Length( r.extra ) ) );
    else n := Length( r ); fi;
    Print( "  old enumeration: ", n, " automizer candidates, incomplete ", FS_Diagnostics.incomplete, " (", Runtime() - t, " ms)\n" );
    if IsList( r ) then
        for res in r do
            if IsGroup( res ) then Print( "    candidate of order ", Size( res ), "\n" ); fi;
        od;
    fi;
end;
RunSynth( "negative test (lemma applies)", a * b1, a * b3 );
RunSynth( "positive control (T fixes a)", a, a );
# S of the positive control has p-class 2, so Stage 2 takes the route of pclass2_a2.g; the same control through the
# general route (the one of the negative test), with that route switched off for this run only
FS39_PClass2A2Candidates := function( S, P ) return fail; end;
RunSynth( "positive control, general route (pclass2_a2.g switched off)", a, a );
QUIT;
