# The six systems on r3c5.39817 = Syl_3(Omega_7(3)) = Syl_3(Fi22) = Syl_3(2E6(2)) (30 November 2026), for the
# identification of the two that are not computed from permutation representations (realize.g):
# (a) the proper non-trivial strongly closed subgroups of each system (test as in validation/r2c8_3/strongly_closed.g:
#     N normal in S, Aut_F(S)-invariant, a(N cap E) <= N for the stored generators a of Aut_F(E), E essential);
# (b) the numbers of F-conjugacy classes of elements of orders 3 and 9 (S-classes merged under the stored generators of
#     Aut_F(S) and of Aut_F(E), E essential: by Alperin's theorem these give the F-classes of elements);
# (c) the numbers of conjugacy classes of elements of orders 3 and 9 of O7(3), Fi22, 2E6(2) and their extensions by 2,
#     from the character table library (for F = F_S(G) the F-classes of elements of S are the G-classes of 3-elements).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
LoadPackage( "ctbllib" );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
OUT := FS_Repo( "order39/validation/known_realize/classes.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );
fam := FS39_ReadFamily( "r3c5", 0 );
S := PcGroupCode( fam[39817].code, FS39_ORDER );
Read( Concatenation( FS39_DIR, "/data/systems/r3c5.39817.g" ) );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S, r.data ) );
Out( "r3c5.39817: |S| = ", Size( S ), ", |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), "\n" );
nS := NormalSubgroups( S );
Out( Length( nS ), " normal subgroups\n" );
SC := function( F )
    local res, N, ok, i, E, M;
    res := [];
    for N in nS do
        if Size( N ) = 1 or N = S then continue; fi;
        if not ForAll( F!.autSgens, a -> Image( a, N ) = N ) then continue; fi;
        ok := true;
        for i in [ 1 .. Length( F!.ess ) ] do
            E := F!.ess[i];
            M := Intersection( N, E );
            if Size( M ) = 1 then continue; fi;
            if not ForAll( F!.essauts[i], a -> IsSubset( N, Image( a, M ) ) ) then ok := false; break; fi;
        od;
        if ok then Add( res, N ); fi;
    od;
    return res;
end;
cls := ConjugacyClasses( S );
dict := NewDictionary( One( S ), true );
for i in [ 1 .. Length( cls ) ] do for x in AsList( cls[i] ) do AddDictionary( dict, x, i ); od; od;
ords := List( cls, c -> Order( Representative( c ) ) );
Out( Length( cls ), " S-classes of elements; of order 3: ", Number( ords, o -> o = 3 ), ", of order 9: ", Number( ords, o -> o = 9 ), "\n" );
FClasses := function( F )
    local parent, find, union, i, a, x, E, k, roots;
    parent := [ 1 .. Length( cls ) ];
    find := function( i ) while parent[i] <> i do parent[i] := parent[ parent[i] ]; i := parent[i]; od; return i; end;
    union := function( i, j ) i := find( i ); j := find( j ); if i <> j then parent[ Maximum( i, j ) ] := Minimum( i, j ); fi; end;
    for a in F!.autSgens do
        for i in [ 1 .. Length( cls ) ] do union( i, LookupDictionary( dict, Image( a, Representative( cls[i] ) ) ) ); od;
    od;
    for k in [ 1 .. Length( F!.ess ) ] do
        E := F!.ess[k];
        for x in AsList( E ) do
            for a in F!.essauts[k] do union( LookupDictionary( dict, x ), LookupDictionary( dict, Image( a, x ) ) ); od;
        od;
    od;
    roots := Set( List( [ 1 .. Length( cls ) ], find ) );
    return [ Number( roots, r -> ords[r] = 3 ), Number( roots, r -> ords[r] = 9 ) ];
end;
for i in [ 1 .. Length( stored ) ] do
    F := stored[i];
    sc := SC( F );
    Out( "#", i, ": |Out_F(S)| = ", OutFSOrder( F ), ", ", Length( F!.ess ), " stored essential subgroups; F-classes of elements of orders 3, 9: ",
         FClasses( F ), "; proper non-trivial strongly closed subgroups: ", List( sc, Size ), "\n" );
od;
for name in [ "O7(3)", "O7(3).2", "Fi22", "Fi22.2", "2E6(2)", "2E6(2).2" ] do
    t := CharacterTable( name );
    if t = fail then Out( name, ": no table\n" ); continue; fi;
    o := OrdersClassRepresentatives( t );
    Out( name, ": |G|_3 = 3^", Number( Factors( Size( t ) ), p -> p = 3 ), ", classes of elements of orders 3, 9: ",
         [ Number( o, x -> x = 3 ), Number( o, x -> x = 9 ) ], " (", ClassNames( t ){ Filtered( [ 1 .. Length( o ) ], i -> o[i] in [ 3, 9 ] ) }, ")\n" );
od;
Out( "DONE\n" );
QUIT;
