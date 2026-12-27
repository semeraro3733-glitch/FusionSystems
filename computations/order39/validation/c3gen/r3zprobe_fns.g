# CharList and MovTest of zmprobe.g (for scratch scripts)
# characteristic subgroups of E (a list; all characteristic in E)
CharList := function( E )
    local ZE, PhiE, DE, l, i, j, x, res;
    ZE := Centre( E ); PhiE := FrattiniSubgroup( E ); DE := DerivedSubgroup( E );
    l := [ ZE, PhiE, DE, PCentralSeries( E, 3 )[ Minimum( 3, Length( PCentralSeries( E, 3 ) ) ) ], Omega( ZE, 3, 1 ),
           Agemo( ZE, 3 ), UpperCentralSeries( E )[ Maximum( 1, Length( UpperCentralSeries( E ) ) - 2 ) ], Agemo( E, 3 ),
           Omega( E, 3, 1 ), Centralizer( E, PhiE ), Centralizer( E, DE ) ];
    Append( l, [ Intersection( ZE, PhiE ), Intersection( ZE, DE ), Intersection( l[7], PhiE ), Intersection( l[5], PhiE ),
                 Intersection( l[5], DE ), Intersection( ZE, Agemo( E, 3 ) ) ] );
    res := [];
    for x in l do if not ForAny( res, y -> y = x ) then Add( res, x ); fi; od;
    for i in [ 1 .. Length( res ) ] do for j in [ i + 1 .. Length( res ) ] do
        x := Intersection( res[i], res[j] );
        if not ForAny( res, y -> y = x ) then Add( res, x ); fi;
    od; od;
    return res;
end;

# Lemma Mov: the ascending chain X_{i+1} = product of the listed C with [C, N] <= X_i; true if it reaches a group >= Z
MovTest := function( E, NE, Zs )
    local cl, X, Y, C;
    cl := CharList( E );
    X := TrivialSubgroup( E );
    repeat
        Y := X;
        for C in cl do
            if IsSubset( Y, C ) then continue; fi;
            if IsSubset( X, CommutatorSubgroup( C, NE ) ) then Y := ClosureGroup( Y, C ); fi;
        od;
        if Y = X then break; fi;
        X := Y;
    until IsSubset( X, Zs );
    return IsSubset( X, Zs );
end;

