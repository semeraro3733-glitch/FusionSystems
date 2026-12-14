# nfy1.g (14 Dec 2026): the "constituent" of each of the 13 stored systems F on S_2 = p9.119983.
# Q (order 3^8) is strongly closed in every F (sc_s2.out), Q = Y1 x Y2 with Y_i normal in S and Y_i = SmallGroup(81,9).
# For F = F_S(G) we have N_F(Y1) = F_S(N_G(Y1)), N_F(Y1)/Y1 = F_{S/Y1}(N_G(Y1)/Y1) and O^3(N_F(Y1)/Y1) is the fusion
# system of O^3(N_G(Y1)/Y1), so it is realizable whenever F is.  Here N := N_F(Y1)/Y1 is computed on S/Y1 (order 3^5):
# Aut_N(R/Y1) is the group induced on R/Y1 by the stabilizer of Y1 in Aut_F(R) (package AutF, R >= Y1), for
# representatives of all classes of subgroups of S/Y1; then hyp(N) = < [R, O^3(Aut_N(R))] >^S, and for T = hyp(N) the
# subsystem O^3(N) on T has Aut_{O^3(N)}(P) between LB = O^3(Aut_N(P)) Aut_T(P) and UB = Aut_N(P).  For P = V of
# order 9 (elementary abelian) and P = E0 of type 3^{1+2}_+ in T, up to T-conjugacy, the output gives whether LB
# and UB have a normal Sylow 3-subgroup (on P/Phi(P)); with T = Y these decide which of the seven systems on Y
# with O_3 = 1 = O^3 is O^3(N) (number of T-classes of essential V, essential E0).  Output validation/r5c3_psu8/nfy1.out.
Read( "scripts/stage2.g" );
SetInfoLevel( InfoFusionSystems, 0 );
OUTF := "validation/r5c3_psu8/nfy1.out";
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUTF ], arg ) ); end;
if not IsBound( OUTF0 ) then PrintTo( OUTF, "" ); fi;
S0 := PcGroupCode( 396404339464317693241067370986092901623816391433, 3^9 );
Read( "data/systems/p9.119983.g" );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
pcgs := Pcgs( S0 ); el := v -> PcElementByExponentsNC( pcgs, v );
NS := NormalSubgroups( S0 );
# Q: the strongly closed subgroup of order 3^8 of system 1 (sc_s2.out: the same subgroup for all 13 systems)
d1 := FS39_SYSTEMS[1].data;
autS1 := List( d1.autS, imgs -> GroupHomomorphismByImagesNC( S0, S0, AsList( pcgs ), List( imgs, el ) ) );
Q := Filtered( NS, U -> Size( U ) = 3^8 and ForAll( autS1, a -> Image( a, U ) = U ) );
Out( "normal subgroups of order 3^8 invariant under Aut_F(S) (system 1): ", Length( Q ), "\n" );
Q := Filtered( Q, U -> AbelianInvariants( U ) = [ 3, 3, 3, 3 ] and Size( Centre( U ) ) = 9 );
Out( "  of them with abelian invariants [3,3,3,3] and |Z| = 9: ", Length( Q ), "\n" );
Q := Q[1];
Ys := Filtered( NS, U -> Size( U ) = 81 and IsSubset( Q, U ) and IdGroup( U ) = [ 81, 9 ] );
pairs := Filtered( Combinations( [ 1 .. Length( Ys ) ], 2 ), c -> Size( Intersection( Ys[c[1]], Ys[c[2]] ) ) = 1 );
Out( Length( Ys ), " normal subgroups SmallGroup(81,9) of S in Q; ", Length( pairs ), " pairs with trivial intersection\n" );
Y1 := Ys[ pairs[1][1] ]; Y2 := Ys[ pairs[1][2] ];
OnSub := function( U, a ) return Image( a, U ); end;
PermOnElts := function( a, elts ) return PermList( List( elts, x -> Position( elts, Image( a, x ) ) ) ); end;
Is3Closed := G -> IsNormal( G, SylowSubgroup( G, 3 ) );
# O^p(G): the normal closure of the Sylow q-subgroups, q <> p (GAP has no PResidual)
OpRes := function( G, p )
    local qs;
    if Size( G ) = 1 then return G; fi;
    qs := Filtered( Set( Factors( Size( G ) ) ), q -> q <> p );
    if qs = [] then return TrivialSubgroup( G ); fi;
    return NormalClosure( G, Subgroup( G, Concatenation( List( qs, q -> GeneratorsOfGroup( SylowSubgroup( G, q ) ) ) ) ) );
end;
Constituent := function( F, Yn, tag )
    local nat, Sb, cls, rec1, hyp, Rb, R, A, B, eltsR, gensB, Bp, O3, c, Tb, reps, res, info, P, LB, UB, onFrat, fr, frE, nV, nE0;
    nat := NaturalHomomorphismByNormalSubgroup( S0, Yn ); Sb := Image( nat );
    # Aut_N(Rb) as a permutation group on the elements of Rb
    rec1 := function( Rb )
        local R, A, B, eltsR, gensB;
        R := PreImage( nat, Rb );
        A := AutF( F, R );
        B := Stabilizer( A, Yn, OnSub );
        eltsR := AsSSortedList( Rb );
        gensB := List( GeneratorsOfGroup( B ), b -> PermList( List( eltsR, x -> Position( eltsR, Image( nat, Image( b, PreImagesRepresentative( nat, x ) ) ) ) ) ) );
        return rec( Rb := Rb, elts := eltsR, B := Group( gensB, () ) );
    end;
    cls := List( ConjugacyClassesSubgroups( Sb ), Representative );
    hyp := TrivialSubgroup( Sb );
    for Rb in cls do
        if Size( Rb ) = 1 then continue; fi;
        c := rec1( Rb );
        O3 := OpRes( c.B, 3 );
        for P in GeneratorsOfGroup( O3 ) do
            hyp := ClosureGroup( hyp, List( c.elts, x -> x^-1 * c.elts[ Position( c.elts, x )^P ] ) );   # all x: [Rb, O3] exactly
        od;
    od;
    Tb := NormalClosure( Sb, hyp );
    info := Concatenation( tag, ": |S/Y| = ", String( Size( Sb ) ), ", ", String( Length( cls ) ), " subgroup classes; hyp(N_F(Y)/Y) of order ",
                           String( Size( Tb ) ) );
    if Size( Tb ) = 81 then Append( info, Concatenation( " = SmallGroup", String( IdGroup( Tb ) ) ) ); fi;
    Out( info, "\n" );
    if Size( Tb ) <> 81 then return fail; fi;
    nV := 0; nE0 := 0;
    for P in List( ConjugacyClassesSubgroups( Tb ), Representative ) do
        if not ( ( Size( P ) = 9 and IsElementaryAbelian( P ) ) or ( Size( P ) = 27 and IdGroup( P ) = [ 27, 3 ] ) ) then continue; fi;
        c := rec1( P );
        UB := c.B;
        LB := ClosureGroup( OpRes( UB, 3 ), List( GeneratorsOfGroup( Normalizer( Tb, P ) ), g -> PermList( List( c.elts, x -> Position( c.elts, x^g ) ) ) ) );
        # action on P/Phi(P) (for E0: on E0/Z(E0) of order 9)
        fr := FrattiniSubgroup( P );
        onFrat := function( G )
            local hom, Pb, eb;
            hom := NaturalHomomorphismByNormalSubgroup( P, fr ); Pb := Image( hom ); eb := AsSSortedList( Pb );
            return Group( List( GeneratorsOfGroup( G ), g -> PermList( List( eb, y -> Position( eb, Image( hom, c.elts[ Position( c.elts, PreImagesRepresentative( hom, y ) )^g ] ) ) ) ) ), () );
        end;
        Out( "   ", tag, " P of order ", Size( P ), " (", StructureDescription( P ), "): UB = Aut_N(P) of order ", Size( UB ), ", 3-closed ", Is3Closed( UB ),
             "; LB of order ", Size( LB ), ", 3-closed ", Is3Closed( LB ), "; on P/Phi(P): UB ", StructureDescription( onFrat( UB ) ),
             ", LB ", StructureDescription( onFrat( LB ) ), "\n" );
        if not Is3Closed( LB ) then if Size( P ) = 9 then nV := nV + 1; else nE0 := nE0 + 1; fi; fi;
        if Is3Closed( LB ) <> Is3Closed( UB ) then Out( "   ", tag, " WARNING: bounds differ\n" ); fi;
    od;
    Out( "   ", tag, " result: ", nV, " T-classes of V with essential automizer, ", nE0, " of E0\n" );
    return [ nV, nE0 ];
end;
results := [];
if not IsBound( KS ) then KS := [ 1 .. Length( stored ) ]; fi;
for k in KS do
    r1 := Constituent( stored[k], Y1, Concatenation( "system ", String( k ), " (Y1)" ) );
    r2 := Constituent( stored[k], Y2, Concatenation( "system ", String( k ), " (Y2)" ) );
    Add( results, [ k, r1, r2 ] );
    Out( "system ", k, ": ", FS39_SYSTEMS[k].desc{[ 1 .. Minimum( 40, Length( FS39_SYSTEMS[k].desc ) ) ]}, "...: constituents ", r1, " ", r2, "\n" );
od;
Out( "summary: ", results, "\nDONE\n" );
QUIT;
