# A cheaper form of the characteristic-subgroup test before Stage 1b (q425), without automorphism groups:
# CanonicalSubgroups39( G ) closes { G } under operations that send characteristic subgroups of G to characteristic
# subgroups of G (centre, derived subgroup, Frattini subgroup, Omega_1 and agemo, the p-central series, centralizers,
# intersections and products).  If some W <> 1 is canonical in S, lies in every remaining candidate E and is canonical in
# each E, then W is characteristic in S and in each E, and the group is rejected exactly as by FS_CharacteristicSubgroupTest.
#
# This file compares the two tests on q425 survivors (INFILE: code lines idx;729;425;node;code), and reports the
# subgroup W found by the package test (its order, whether it is P_2(S), Z(S), ...) and the times.
CanonicalSubgroups39 := function( G )
    local p, L, unary, add, i, j, n0, X, Y, new, round;
    p := PrimePGroup( G );
    L := [];
    add := function( X )
        if Size( X ) > 1 and ForAll( L, Y -> Size( Y ) <> Size( X ) or Y <> X ) then Add( L, X ); fi;
    end;
    add( G );
    for X in PCentralSeries( G, p ) do add( X ); od;
    for X in LowerCentralSeries( G ) do add( X ); od;
    for X in UpperCentralSeries( G ) do add( X ); od;
    unary := X -> [ Centre( X ), DerivedSubgroup( X ), FrattiniSubgroup( X ), Omega( Centre( X ), p, 1 ),
                    Omega( X, p, 1 ), Agemo( X, p ), Centralizer( G, X ) ];
    for round in [ 1 .. 2 ] do
        n0 := Length( L );
        for i in [ 1 .. n0 ] do
            for X in unary( L[i] ) do add( X ); od;
        od;
        n0 := Length( L );
        for i in [ 1 .. n0 ] do
            for j in [ i + 1 .. n0 ] do
                add( Intersection( L[i], L[j] ) );
                if round = 1 then add( ClosureGroup( L[i], L[j] ) ); fi;
            od;
        od;
    od;
    return L;
end;

# W <> 1 canonical in S, inside every member of protos, canonical in every member: the subgroup W, or fail
FS39_CanonicalCharTest := function( protos, S )
    local Q, P, LS, LP, W;
    Q := S;
    for P in protos do Q := Intersection( Q, P ); od;
    if Size( Q ) = 1 then return fail; fi;
    LS := Filtered( CanonicalSubgroups39( S ), W -> IsSubset( Q, W ) );
    if LS = [] then return fail; fi;
    LP := List( protos, CanonicalSubgroups39 );
    for W in LS do
        if ForAll( LP, l -> ForAny( l, X -> Size( X ) = Size( W ) and X = W ) ) then return W; fi;
    od;
    return fail;
end;

# the package test, returning the subgroups W it accepts (all of them), for the report
FS39_CharSubgroupsFound := function( protos, S )
    local Q, P, W, gens, C, acts, subs;
    Q := S;
    for P in protos do Q := Intersection( Q, P ); od;
    if Size( Q ) = 1 then return []; fi;
    gens := GeneratorsOfGroup( FS_AutHandle( S ).group );
    C := FS_LargestInvariantSubgroup( Core( S, Q ), gens );
    if Size( C ) = 1 then return []; fi;
    acts := Filtered( List( gens, a -> FS_RestrictAut( a, C ) ), a -> not IsOne( a ) );
    if IsCyclic( C ) and IsPrimeInt( Size( C ) ) then subs := [ C ];
    else
        subs := SubgroupsSolvableGroup( C, rec( actions := acts ) );
        subs := Filtered( subs, W -> Size( W ) > 1 and ForAll( acts, a -> ImagesSet( a, W ) = W ) );
    fi;
    return Filtered( subs, W -> ForAll( protos, P -> FS_IsCharacteristicIn( P, W ) ) );
end;

if IsBound( INFILE ) then
OUT := OutputTextFile( OUTFILE, false ); SetPrintFormattingStatus( OUT, false );
for l in SplitString( StringFile( INFILE ), "\n" ) do
    w := SplitString( l, ";" );
    if Length( w ) < 5 then continue; fi;
    S := PcGroupCode( Int( w[5] ), 3^9 );
    r := FS38_Cheap( S );
    if r.status <> "survive" then AppendTo( OUT, w[1], ";1a reject\n" ); continue; fi;
    r := rec( status := r.status, inv := r.inv, cands := List( r.cands, function( c )
             local d;
             d := ShallowCopy( c );
             d.E := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
             return d;
         end ) );
    f := FS39_Pattern32Filter( S, r );
    if f <> fail then if f.status = "reject" then AppendTo( OUT, w[1], ";p32 reject\n" ); continue; fi; r := f.cheap; fi;
    g := FS39_E34Filter( S, r );
    if g <> fail then if g.status = "reject" then AppendTo( OUT, w[1], ";e34 reject\n" ); continue; fi; r := g.cheap; fi;
    protos := List( r.cands, c -> c.E );
    t0 := Runtime();
    Wc := FS39_CanonicalCharTest( protos, S );
    t1 := Runtime();
    h := FS_AutHandle( S );
    t2 := Runtime();
    c1 := FS_CharacteristicSubgroupTest( protos, S );
    t3 := Runtime();
    found := FS39_CharSubgroupsFound( protos, S );
    P2 := PCentralSeries( S, 3 )[3];
    Q := Intersection( protos );
    desc := List( found, W -> SubstitutionSublist( String( [ Size( W ), W = P2, W = Centre( S ), IsSubset( P2, W ), IsSubset( W, P2 ) ] ), " ", "" ) );
    AppendTo( OUT, w[1], ";cands ", List( protos, Size ), ";canon ", Wc <> fail, " ",
              SubstitutionSublist( String( Size( Q ) ), " ", "" ), " ", t1 - t0,
              ";aut ", t2 - t1, ";char1 ", c1, " ", t3 - t2, ";W found [order,=P2,=Z(S),<=P2,>=P2] ", desc, "\n" );
od;
CloseStream( OUT );
QUIT;
fi;
