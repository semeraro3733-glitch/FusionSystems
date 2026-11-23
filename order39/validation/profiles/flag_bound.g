# the bound of the 3'-part of |Aut(E)| from the characteristic subgroups (FS38_CharList) on V = E/Phi(E)
FlagBoundDims := function( E, chars )
    local Fr, hom, pc, d, F, vec, span, L, changed, A, B, X, chain, cur, next, dims, sumsp, meet, canon;
    Fr := FrattiniSubgroup( E );
    hom := NaturalHomomorphismByNormalSubgroup( E, Fr );
    pc := Pcgs( Image( hom ) ); d := Length( pc ); F := GF( 3 );
    vec := g -> ExponentsOfPcElement( pc, Image( hom, g ) ) * One( F );
    span := function( C ) local v; v := Filtered( List( GeneratorsOfGroup( C ), vec ), w -> not IsZero( w ) ); if v = [] then return []; fi; return SemiEchelonMat( v ).vectors; end;
    sumsp := function( a, b ) local v; v := Concatenation( a, b ); if v = [] then return []; fi; return SemiEchelonMat( v ).vectors; end;
    meet := function( a, b ) if a = [] or b = [] then return []; fi; return SumIntersectionMat( a, b )[2]; end;
    L := List( chars, span );
    Add( L, [] ); Add( L, IdentityMat( d, F ) );
    canon := function( x ) if x = [] then return []; fi; return Filtered( TriangulizedMat( x ), r -> not IsZero( r ) ); end;
    L := List( L, canon );
    L := Set( L );
    changed := true;
    while changed do
        changed := false;
        for A in ShallowCopy( L ) do for B in ShallowCopy( L ) do
            for X in [ sumsp( A, B ), meet( A, B ) ] do
                X := canon( X );
                if not X in L then AddSet( L, X ); changed := true; fi;
            od;
        od; od;
        if Length( L ) > 200 then break; fi;
    od;
    # a maximal chain: from cur, the smallest element of L strictly containing it
    cur := []; dims := [];
    while Length( cur ) < d do
        next := Filtered( L, X -> Length( X ) > Length( cur ) and ( cur = [] or RankMat( Concatenation( X, cur ) ) = Length( X ) ) );
        next := First( List( Set( List( next, Length ) ), k -> First( next, X -> Length( X ) = k ) ), x -> true );
        Add( dims, Length( next ) - Length( cur ) );
        cur := next;
    od;
    return dims;
end;
OrdMod3 := q -> OrderMod( 3, q );
x := GRPS39_CLASS_MATRIX[4][4][17849];
desc := PqDescendants( SmallGroup( x[1], x[2] ) : StepSize := 9 - LogInt( x[1], 3 ) );
rec_ := [];
orig := AutomorphismGroupPGroup;
MakeReadWriteGlobal( "AutomorphismGroupPGroup" );
AutomorphismGroupPGroup := function( arg ) Add( rec_, [ CURRENT_S, arg[1] ] ); return CallFuncList( orig, arg ); end;
MakeReadOnlyGlobal( "AutomorphismGroupPGroup" );
for i in [ 1 .. 30 ] do CURRENT_S := Image( IsomorphismPcGroup( desc[i] ) ); FS39_CheapPlain( CURRENT_S ); od;
MakeReadWriteGlobal( "AutomorphismGroupPGroup" ); AutomorphismGroupPGroup := orig; MakeReadOnlyGlobal( "AutomorphismGroupPGroup" );
npre := 0; nfail := 0; bad := 0; tpre := 0; bytype := rec();
for pr in rec_ do
    S := pr[1]; cand := pr[2];
    N := Normalizer( S, cand );
    if Index( N, cand ) = 3 then type := "C3"; else type := FS38_SylowType( N / cand ); fi;
    if type = fail then continue; fi;
    r := FS38_RequiredDivisor( type );
    asize := orig( cand ).size;
    fails := asize = 3^LogInt( asize, 3 ) or asize mod r <> 0;
    t := Runtime();
    dims := FlagBoundDims( cand, FS38_CharList( cand ) );
    pre := ForAny( Set( Factors( r ) ), q -> q > 3 and Maximum( dims ) < OrdMod3( q ) );
    tpre := tpre + Runtime() - t;
    if pre then npre := npre + 1; fi;
    if fails then nfail := nfail + 1; fi;
    if pre and not fails then bad := bad + 1; fi;
    if not IsBound( bytype.( type ) ) then bytype.( type ) := [ 0, 0, 0 ]; fi;
    bytype.( type )[1] := bytype.( type )[1] + 1;
    if fails then bytype.( type )[2] := bytype.( type )[2] + 1; fi;
    if pre then bytype.( type )[3] := bytype.( type )[3] + 1; fi;
od;
Print( Length( rec_ ), " Aut computations; size test fails ", nfail, "; flag bound rejects ", npre, " (unsound cases: ", bad, "); bound time ", tpre, " ms\n" );
Print( "by type [ calls, size test fails, bound rejects ]: ", bytype, "\n" );
QUIT;
