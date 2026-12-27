# extracted verbatim from scripts/stage1b.g (8 December 2026, 22:30 UTC) for the comparison in autrec.g
if not IsBound( FS39_PREFILTER_CHAR_AUTREC ) then FS39_PREFILTER_CHAR_AUTREC := true; fi;
FS39_CharacteristicSubgroupTestCands := function( cands, S )
    local Q, c, auts, a, X, X0, ar, img;
    Q := S;
    for c in cands do Q := Intersection( Q, c.E ); od;
    if Size( Q ) = 1 then return false; fi;
    # the generators: those of Aut(S) (acting on S), then those of Aut(E) for each candidate E (acting on E)
    auts := ShallowCopy( GeneratorsOfGroup( FS_AutHandle( S ).group ) );
    for c in cands do
        if IsBound( c.aut ) and IsRecord( c.aut ) then ar := c.aut; else ar := AutomorphismGroupPGroup( c.E ); fi;
        Append( auts, Concatenation( ar.glAutos, ar.agAutos ) );
    od;
    X := Q;
    repeat
        X0 := X;
        for a in auts do
            img := SubgroupNC( S, List( GeneratorsOfGroup( X ), x -> ImagesRepresentative( a, x ) ) );
            if not IsSubset( img, X ) then X := Intersection( X, img ); fi;
            if Size( X ) = 1 then return false; fi;
        od;
    until Size( X ) = Size( X0 );
    return true;
end;
