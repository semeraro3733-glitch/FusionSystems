# unit check of the 1.2.11 tuple orbits: the union-find of 1.2.10 (Position in the Cartesian product) and of 1.2.11
# (mixed radix) on random data: lists of lengths ls, a set D with a permutation sig of its positions per generator,
# and for each generator i and position j a map act[i][j] from [1..ls[j]] to [1..ls[k]] (k the image position)
UFold := function( ls, gens )
    local tuples, uf, find, union, nt, tup, g, imgtup, j, k;
    tuples := Cartesian( List( ls, l -> [ 1 .. l ] ) );
    uf := [ 1 .. Length( tuples ) ];
    find := function( x ) while uf[x] <> x do uf[x] := uf[ uf[x] ]; x := uf[x]; od; return x; end;
    union := function( x, y ) x := find( x ); y := find( y ); if x <> y then uf[ Maximum( x, y ) ] := Minimum( x, y ); fi; end;
    for nt in [ 1 .. Length( tuples ) ] do
        tup := tuples[ nt ];
        for g in gens do
            imgtup := [];
            for j in [ 1 .. Length( ls ) ] do k := j^g.sig; imgtup[k] := g.act[j][ tup[j] ]; od;
            union( nt, Position( tuples, imgtup ) );
        od;
    od;
    tuples := Filtered( [ 1 .. Length( tuples ) ], nt -> find( nt ) = nt );
    return List( tuples, nt -> Cartesian( List( ls, l -> [ 1 .. l ] ) )[ nt ] );
end;
UFnew := function( ls, gens )
    local tuples, radix, uf, find, union, nt, tup, g, imgtup, j, k;
    tuples := Cartesian( List( ls, l -> [ 1 .. l ] ) );
    radix := List( [ 1 .. Length( ls ) ], j -> Product( ls{ [ j + 1 .. Length( ls ) ] } ) );
    uf := [ 1 .. Length( tuples ) ];
    find := function( x ) while uf[x] <> x do uf[x] := uf[ uf[x] ]; x := uf[x]; od; return x; end;
    union := function( x, y ) x := find( x ); y := find( y ); if x <> y then uf[ Maximum( x, y ) ] := Minimum( x, y ); fi; end;
    for nt in [ 1 .. Length( tuples ) ] do
        tup := tuples[ nt ];
        for g in gens do
            imgtup := [];
            for j in [ 1 .. Length( ls ) ] do k := j^g.sig; imgtup[k] := g.act[j][ tup[j] ]; od;
            union( nt, 1 + Sum( [ 1 .. Length( ls ) ], j -> ( imgtup[j] - 1 ) * radix[j] ) );
        od;
    od;
    return tuples{ Filtered( [ 1 .. Length( tuples ) ], nt -> find( nt ) = nt ) };
end;
nbad := 0; ntest := 0; nred := 0;
for trial in [ 1 .. 300 ] do
    d := Random( [ 1 .. 4 ] );
    # positions with equal lengths can be permuted; take a random permutation preserving the lengths
    ls := List( [ 1 .. d ], j -> Random( [ 1 .. 7 ] ) );
    if Random( [ true, false ] ) and d >= 2 then ls[2] := ls[1]; fi;
    gens := [];
    for i in [ 1 .. Random( [ 1 .. 3 ] ) ] do
        repeat sig := Random( SymmetricGroup( d ) ); until ForAll( [ 1 .. d ], j -> ls[ j^sig ] = ls[j] );
        Add( gens, rec( sig := sig, act := List( [ 1 .. d ], j -> ListPerm( Random( SymmetricGroup( ls[j] ) ), ls[j] ) ) ) );
    od;
    a := UFold( ls, gens ); b := UFnew( ls, gens );
    ntest := ntest + 1;
    if Product( ls ) > Length( b ) then nred := nred + 1; fi;
    if a <> b then nbad := nbad + 1; Print( "DIFFERENT for ls = ", ls, "\n" ); fi;
od;
Print( "uf_unit: ", ntest, " random cases, ", nred, " with a reduction, ", nbad, " differences\n" );
QUIT;
