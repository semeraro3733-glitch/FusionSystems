# sc_nfy.g (14 Dec 2026, 13:38 UTC): for helper B's groups p9.119950 and p9.119975 (parent 2187#9107; systems in
# validation/p9_9107_sys/systems_<ID9>_seed1.g), what validation/r5c3_psu8/sc_s2.g and nfy1.g do for S_2 = p9.119983:
# (1) the strongly closed subgroups of each system (normal subgroups U of S with a(U meet P) = U meet P for the stored
# generators a of Aut_F(S) and of Aut_F(E), E the stored essential representatives; by Alperin's theorem these
# generate F); (2) if a strongly closed Q of order 3^8 with abelian invariants [3,3,3,3] and |Z(Q)| = 9 is the direct
# product of two normal subgroups Y1, Y2 = SmallGroup(81,9) of S, the constituent O^3(N_F(Y_i)/Y_i) on hyp(N_F(Y_i)/Y_i)
# as in nfy1.g (whose header has the argument: it is realizable whenever F is).  Code copied from those two scripts
# (the variable X renamed U).  Output validation/p9_9107_sys/sc_nfy_<ID9>.out.
#   run (in order39): gap -q -b -o 4g -c 'ID9 := 119950;' validation/p9_9107_sys/sc_nfy.g
Read( "scripts/stage2.g" );
SetInfoLevel( InfoFusionSystems, 0 );
OUTF := Concatenation( "validation/p9_9107_sys/sc_nfy_", String( ID9 ), ".out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUTF ], arg ) ); end;
PrintTo( OUTF, "" );
Read( Concatenation( "validation/p9_9107_sys/systems_", String( ID9 ), "_seed1.g" ) );
FS39_SYSTEMS := P9_SYSTEMS;
S0 := PcGroupCode( P9_CODE, 3^9 );
Out( "p9.", ID9, "\n" );
pcgs := Pcgs( S0 );
el := v -> PcElementByExponentsNC( pcgs, v );
NS := NormalSubgroups( S0 );
Out( "S: |Z(S)| = ", Size( Centre( S0 ) ), ", exponent ", Exponent( S0 ), ", |S'| = ", Size( DerivedSubgroup( S0 ) ),
     ", |Phi(S)| = ", Size( FrattiniSubgroup( S0 ) ), ", ", Length( NS ), " normal subgroups\n" );
for k in [ 1 .. Length( FS39_SYSTEMS ) ] do
    d := FS39_SYSTEMS[k].data;
    autS := List( d.autS, imgs -> GroupHomomorphismByImagesNC( S0, S0, AsList( pcgs ), List( imgs, el ) ) );
    ess := []; essA := [];
    for e in d.ess do
        gens := List( e.gens, el ); Pe := SubgroupNC( S0, gens ); Add( ess, Pe );
        Add( essA, List( e.auts, imgs -> GroupHomomorphismByImagesNC( Pe, Pe, gens, List( imgs, el ) ) ) );
    od;
    sc := Filtered( NS, U -> Size( U ) > 1 and Size( U ) < Size( S0 ) and ForAll( autS, a -> Image( a, U ) = U ) and
        ForAll( [ 1 .. Length( ess ) ], i -> ForAll( essA[i], a -> Image( a, Intersection( U, ess[i] ) ) = Intersection( U, ess[i] ) ) ) );
    Out( "system ", k, ": ", Length( ess ), " essential representatives of orders ", List( ess, Size ),
         " (S-classes ", List( ess, Pe -> Size( ConjugacyClassSubgroups( S0, Pe ) ) ), " conjugates)",
         "; proper non-trivial strongly closed subgroups: ", List( sc, Size ), "\n" );
    for Xs in sc do
        Out( "   X of order ", Size( Xs ), " (abelian invariants ", AbelianInvariants( Xs ), ", |Z(X)| = ", Size( Centre( Xs ) ),
             ", X = S'? ", Xs = DerivedSubgroup( S0 ), ", X >= Z(S)? ", IsSubset( Xs, Centre( S0 ) ),
             "); |E meet X| = ", List( ess, Pe -> Size( Intersection( Pe, Xs ) ) ), "\n" );
    od;
od;
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S0, r.data ) );
# Q: the strongly closed subgroup of order 3^8 of system 1 (sc_s2.out: the same subgroup for all 13 systems)
d1 := FS39_SYSTEMS[1].data;
autS1 := List( d1.autS, imgs -> GroupHomomorphismByImagesNC( S0, S0, AsList( pcgs ), List( imgs, el ) ) );
Q := Filtered( NS, U -> Size( U ) = 3^8 and ForAll( autS1, a -> Image( a, U ) = U ) );
Out( "normal subgroups of order 3^8 invariant under Aut_F(S) (system 1): ", Length( Q ), "\n" );
Q := Filtered( Q, U -> AbelianInvariants( U ) = [ 3, 3, 3, 3 ] and Size( Centre( U ) ) = 9 );
Out( "  of them with abelian invariants [3,3,3,3] and |Z| = 9: ", Length( Q ), "\n" );
if Length( Q ) = 0 then Out( "no such Q; no constituent analysis\nDONE\n" ); QUIT; fi;
Q := Q[1];
Ys := Filtered( NS, U -> Size( U ) = 81 and IsSubset( Q, U ) and IdGroup( U ) = [ 81, 9 ] );
pairs := Filtered( Combinations( [ 1 .. Length( Ys ) ], 2 ), c -> Size( Intersection( Ys[c[1]], Ys[c[2]] ) ) = 1 );
Out( Length( Ys ), " normal subgroups SmallGroup(81,9) of S in Q; ", Length( pairs ), " pairs with trivial intersection\n" );
if Length( pairs ) = 0 then Out( "no pair Y1, Y2; no constituent analysis\nDONE\n" ); QUIT; fi;
Y1 := Ys[ pairs[1][1] ]; Y2 := Ys[ pairs[1][2] ];
Out( "Q = Y1 x Y2: ", Size( ClosureGroup( Y1, Y2 ) ) = Size( Q ), "\n" );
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
