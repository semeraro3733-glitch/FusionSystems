# For the candidates at the Aut step rejected by the radical test: which single kind of extra
# characteristic subgroup lets the stability-kernel test catch them?
Read( FS39_AUTCANDS_FUNCS );
FS39_Kinds := [
  [ "Omega(E)", function( E, base ) return [ Omega( E, 3 ) ]; end ],
  [ "C_E(X)", function( E, base ) return List( base, X -> Centralizer( E, X ) ); end ],
  [ "[X,E]", function( E, base ) return List( base, X -> CommutatorSubgroup( X, E ) ); end ],
  [ "Omega(X)", function( E, base ) return List( base, X -> Omega( X, 3 ) ); end ],
  [ "Agemo(X)", function( E, base ) return List( base, X -> Agemo( X, 3 ) ); end ],
  [ "Z(X)", function( E, base ) return List( base, X -> Centre( X ) ); end ],
  [ "Z(E/K)", function( E, base ) local K, nat, L; L := [];
        for K in base do nat := NaturalHomomorphismByNormalSubgroup( E, K ); Add( L, PreImage( nat, Centre( Image( nat ) ) ) ); od;
        return L; end ] ];
FS39_TryKind := function( r, kind )
    local L, M, U, n, C;
    n := Size( r.E );
    L := ShallowCopy( r.chars );
    for U in kind[2]( r.E, r.chars ) do
        if Size( U ) > 1 and Size( U ) < n and not U in L then Add( L, U ); fi;
    od;
    M := FS39_CloseOnce( r.E, L );
    C := FS38_StabilityKernel( r.N, FS38_CoveringPairs( r.E, M ), r.E );
    return not IsSubset( r.E, C );
end;
out := FS39_PROF_OUT3; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[4][4][ p[2] ];
    desc := FS39_ParentDescendants( x );
    n := Minimum( p[3], Length( desc ) );
    tally := List( FS39_Kinds, k -> 0 ); times := List( FS39_Kinds, k -> 0 ); nrad := 0; shapes := [];
    for i in [ 1 .. n ] do
        for r in FS39_CollectAutCands( desc[i] ) do
            if FS39_AutOutcome( r ) <> "radical" then continue; fi;
            nrad := nrad + 1;
            Add( shapes, [ Size( r.E ), RankPGroup( r.E ), r.type ] );
            for k in [ 1 .. Length( FS39_Kinds ) ] do
                t := Runtime();
                if FS39_TryKind( r, FS39_Kinds[k] ) then tally[k] := tally[k] + 1; fi;
                times[k] := times[k] + Runtime() - t;
            od;
        od;
    od;
    AppendTo( out, "u", p[1], " parent ", p[2], ": ", n, " groups, ", nrad, " radical rejections; shapes ", Collected( shapes ), "\n" );
    for k in [ 1 .. Length( FS39_Kinds ) ] do
        AppendTo( out, "   ", FS39_Kinds[k][1], ": catches ", tally[k], ", ", times[k], " ms\n" );
    od;
od;
QUIT;
