#############################################################################
##
##  ps_reference.g   The fusion systems of Parker and Semeraro (the data
##                   files AllFusionSystemsFound/* of the repository
##                   chris1961parker/fusion-systems, MAGMA input) as fusion
##                   systems of this package, for the comparison with the
##                   output of the pipeline on the orders 7^3, 7^4, 7^5.
##
##  The data files are converted by scripts/ps_to_gap.py into lists of
##  records rec( code, autos ); see there.
##
##  The groups are given by MAGMA's "compact presentations"
##  PCGroup(\[ n, +-p_1, ..., +-p_n, c_1, c_2, ... ]): n pc generators of
##  relative orders p_i and one integer c for each non-trivial relation,
##       j = (c mod n) + 1,   y = c div n,   i = (y mod j) + 1,   w = y div j:
##  for i < j the relation is g_j^(g_i) = g_i^e_i g_(i+1)^e_(i+1) ... and for
##  i = j it is g_j^(p_j) = g_j^e_j g_(j+1)^e_(j+1) ..., where e_i, e_(i+1),
##  ... are the digits of w in base p (least significant first).  (This
##  format was reconstructed from the data; it reproduces consistent
##  presentations of groups of the right orders in which all the stored maps
##  are automorphisms, which is checked below.)
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;

FS76_PcGroupFromMagmaCompact := function( Q )
    local n, primes, F, gens, coll, c, j, y, i, w, k, e, rhs, p, G;
    n := Q[1]; primes := List( Q{[ 2 .. n + 1 ]}, AbsInt );
    if Length( Set( primes ) ) <> 1 then Error( "only p-groups are decoded" ); fi;
    p := primes[1];
    F := FreeGroup( IsSyllableWordsFamily, n );
    gens := GeneratorsOfGroup( F );
    coll := SingleCollector( F, primes );
    for c in Q{[ n + 2 .. Length( Q ) ]} do
        j := c mod n + 1; y := QuoInt( c, n ); i := y mod j + 1; w := QuoInt( y, j );
        rhs := One( F ); k := i;
        while w > 0 do
            e := w mod p;
            if k > n then Error( "exponent vector too long" ); fi;
            if e > 0 then rhs := rhs * gens[k]^e; fi;
            w := QuoInt( w, p ); k := k + 1;
        od;
        if i = j then SetPower( coll, j, rhs ); else SetConjugate( coll, j, i, rhs ); fi;
    od;
    G := GroupByRws( coll );          # tests the consistency of the presentation
    if Size( G ) <> Product( primes ) then Error( "inconsistent presentation" ); fi;
    return G;
end;

FS76_PSWord := function( gens, w )
    return Product( List( w, x -> gens[ x[1] ]^x[2] ), One( gens[1] ) );
end;

# the fusion system of a record of the converted data on the pc group S of its code
FS76_PSSystem := function( r )
    local S, pc, autos, a, gl, E, homs, h, imgs, A;
    S := FS76_PcGroupFromMagmaCompact( r.code );
    pc := FamilyPcgs( S );
    autos := [];
    for a in r.autos do
        gl := List( a.gens, w -> FS76_PSWord( pc, w ) );
        E := Subgroup( S, gl );
        # the pc generators E.1, E.2, ... of E in MAGMA: the stored generators in the order of their depths
        SortBy( gl, x -> DepthOfPcElement( pc, x ) );
        if Length( Set( gl, x -> DepthOfPcElement( pc, x ) ) ) <> Length( gl ) or Size( E ) <> PrimePGroup( S )^Length( gl ) then
            Error( "the stored generators are not an induced pc sequence" );
        fi;
        homs := [];
        for h in a.homs do
            imgs := List( h, w -> FS76_PSWord( gl, w ) );
            A := GroupHomomorphismByImages( E, E, gl, imgs );
            if A = fail or not IsBijective( A ) then Error( "a stored map is not an automorphism" ); fi;
            Add( homs, A );
        od;
        Add( autos, rec( E := E, homs := homs ) );
    od;
    if autos[1].E <> S then Error( "the first automizer is not that of S" ); fi;
    return FusionSystem( S, autos[1].homs, List( autos{[ 2 .. Length( autos ) ]}, a -> a.E ), List( autos{[ 2 .. Length( autos ) ]}, a -> a.homs ) );
end;

# the library number of a group S of order p^n (n <= 5) by an isomorphism test
# with the groups of the library which have the same invariants
FS76_LibraryNumberByIso := function( S )
    local inv, ids, id, G;
    inv := function( G )
        return [ Size( Center( G ) ), NilpotencyClassOfGroup( G ), RankPGroup( G ), Exponent( G ), Size( DerivedSubgroup( G ) ),
                 List( LowerCentralSeriesOfGroup( G ), Size ), List( UpperCentralSeriesOfGroup( G ), Size ),
                 Collected( List( ConjugacyClasses( G ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ),
                 Collected( List( MaximalSubgroups( G ), M -> [ IsAbelian( M ), Exponent( M ), Size( Center( M ) ), Size( DerivedSubgroup( M ) ) ] ) ) ];
    end;
    ids := Filtered( [ 1 .. NumberSmallGroups( Size( S ) ) ], id -> inv( SmallGroup( Size( S ), id ) ) = inv( S ) );
    if Length( ids ) = 1 then return rec( id := ids[1], candidates := ids, iso := fail ); fi;
    for id in ids do
        G := SmallGroup( Size( S ), id );
        if IsomorphismGroups( S, G ) <> fail then return rec( id := id, candidates := ids, iso := true ); fi;
    od;
    return rec( id := fail, candidates := ids, iso := false );
end;
