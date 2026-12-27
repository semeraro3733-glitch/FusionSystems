
# The fusion systems F_Theta on the model group G = S(a,b,c), and their comparison with the stored systems on S by means of hom: G -> S.
# g(al,ga,ka,f): v(s) -> v(al s^f), u(t) -> u(al ga t^f), d(r) -> d(al^2 ga r^f), z -> z^ka, x(w) -> x(ga w^f), with
#   a^f = ka (ga/al)^2 a,  b^f = ka al^3 ga b,  c^f = (ga/al)^2 c.
Theta := function( nm, G, hom, best, S, stored )
    local g, a, b, c, x, v, u, d, z, U, tup, aut, allaut, pts, perm, Gam, pl, Lam, subs, reps, X, ee, el, F1, Fs, st, i, j, m, gens, opp, inn, autS, autE, res, iso, w, r, isg, gs, cen, hg, pp, y, hp, H, e2, P2, toaut, Th;
    g := GeneratorsOfGroup( G ); a := best.a; b := best.b; c := best.c; z := g[5];
    x := function( w ) local e; e := co( w ); return g[1]^e[1] * g[2]^e[2]; end; v := function( w ) local e; e := co( w ); return g[3]^e[1] * g[4]^e[2]; end;
    u := function( w ) local e; e := co( w ); return g[6]^e[1] * g[7]^e[2]; end; d := function( w ) local e; e := co( w ); return g[8]^e[1] * g[9]^e[2]; end;
    U := Filtered( F9l, y -> not IsZero( y ) );
    tup := Filtered( Cartesian( U, U, [ 1, -1 ], [ 1, 3 ] ), t -> t[3] * ( t[2] / t[1] )^2 * a = a^t[4] and t[3] * t[1]^3 * t[2] * b = b^t[4] and ( t[2] / t[1] )^2 * c = c^t[4] );
    aut := function( t )
        return GroupHomomorphismByImages( G, G, g, [ x( t[2] ), x( t[2] * om^t[4] ), v( t[1] ), v( t[1] * om^t[4] ), z^t[3], u( t[1] * t[2] ), u( t[1] * t[2] * om^t[4] ), d( t[1]^2 * t[2] ), d( t[1]^2 * t[2] * om^t[4] ) ] );
    end;
    allaut := List( tup, aut );
    # the group Gamma as a permutation group on F9 (for v), F9 (for x) and { 1, -1 } (for z)
    perm := t -> PermList( Concatenation( List( F9l, s -> Position( F9l, t[1] * s^t[4] ) ), List( F9l, s -> 9 + Position( F9l, t[2] * s^t[4] ) ), List( [ 1, -1 ], k -> 18 + Position( [ 1, -1 ], k * t[3] ) ) ) );
    pl := List( tup, perm ); Gam := Group( pl );
    Print( "#G ", nm, " |Gamma| ", Length( tup ), " (group: ", Size( Gam ) = Length( tup ), ", distinct ", Length( Set( pl ) ) = Length( tup ), "), all automorphisms: ", ForAll( allaut, y -> y <> fail and IsBijective( y ) ), "\n" );
    cen := List( Cartesian( [ 1, 2 ], [ om^0, om ] ), q -> GroupHomomorphismByImages( G, G, g, List( [ 1 .. 9 ], function( i ) if i = q[1] then return g[i] * d( q[2] ); fi; return g[i]; end ) ) );
    hg := Concatenation( cen, allaut );
    pp := Set( g ); i := 0;
    while i < Length( pp ) do i := i + 1; for y in hg do w := Image( y, pp[i] ); if not w in pp then Add( pp, w ); fi; od; od;
    hp := List( hg, y -> PermList( List( pp, q -> Position( pp, Image( y, q ) ) ) ) );
    H := Group( hp );
    e2 := GroupHomomorphismByImages( H, Gam, hp, Concatenation( List( cen, y -> () ), pl ) );
    if e2 = fail or Size( H ) <> 81 * Size( Gam ) then Error( "H" ); fi;
    P2 := SylowSubgroup( H, 2 );
    toaut := function( y ) return GroupHomomorphismByImages( G, G, g, List( g, q -> pp[ Position( pp, q )^y ] ) ); end;
    Lam := Subgroup( Gam, [ perm( [ om^-1, om^3, 1, 1 ] ) ] );
    m := NaturalHomomorphismByNormalSubgroup( Gam, Lam );
    subs := List( ConjugacyClassesSubgroups( Image( m ) ), Representative );
    subs := List( subs, X -> PreImage( m, X ) );
    if IsZero( b ) then subs := Filtered( subs, X -> ForAny( GeneratorsOfGroup( X ), y -> 19^y = 20 ) ); fi;
    ee := Subgroup( G, [ v( om^0 ), v( om ), d( om^0 ), d( om ), z ] );
    el := [ v( om^0 ), v( om ), d( om^0 ), d( om ), z ];
    opp := List( [ om^0, om ], t -> GroupHomomorphismByImages( ee, ee, el, [ v( om^0 ), v( om ), d( om^0 ) * v( t ), d( om ) * v( om * t ), z ] ) );
    inn := List( g, y -> ConjugatorAutomorphismNC( G, y ) );
    st := List( stored, y -> FS39_SystemFromData( S, y.data ) );
    res := [];
    for X in subs do
        Th := Intersection( P2, PreImage( e2, X ) ); if Size( Th ) <> Size( X ) then Error( "Th" ); fi;
        gens := List( GeneratorsOfGroup( Th ), toaut );
        # transport to S by hom
        isg := List( g, y -> Image( hom, y ) );
        autS := List( Concatenation( inn, gens ), y -> GroupHomomorphismByImagesNC( S, S, isg, List( g, q -> Image( hom, Image( y, q ) ) ) ) );
        autE := Concatenation( opp, List( g{ [ 3 .. 9 ] }, y -> ConjugatorAutomorphismNC( ee, y ) ), gens );
        gs := List( el, y -> Image( hom, y ) );
        autE := List( autE, y -> GroupHomomorphismByImagesNC( Subgroup( S, gs ), Subgroup( S, gs ), gs, List( el, q -> Image( hom, Image( y, q ) ) ) ) );
        F1 := FusionSystem( S, autS, [ Subgroup( S, gs ) ], [ autE ] );
        w := Filtered( [ 1 .. Length( st ) ], i -> IsIsomorphicFusionSystems( F1, st[i] ) );
        Add( res, w );
        Print( "#T ", nm, " |Theta/Lambda| ", Size( X ) / 8, " kappa = -1 occurs: ", ForAny( GeneratorsOfGroup( X ), y -> 19^y = 20 ), " Theta ", IdGroup( X ), " isomorphic to stored system(s) ", w, "\n" );
    od;
    Print( "#R ", nm, " (a,b,c) = (", LogF( a ), ",", LogF( b ), ",", LogF( c ), ") number of Theta ", Length( subs ), " number of stored systems ", Length( st ), " bijection ", Length( subs ) = Length( st ) and SortedList( Concatenation( res ) ) = [ 1 .. Length( st ) ], "\n" );
end;
